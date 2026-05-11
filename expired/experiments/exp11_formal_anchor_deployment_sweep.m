function out = exp11_formal_anchor_deployment_sweep(cfg)
%EXP11_FORMAL_ANCHOR_DEPLOYMENT_SWEEP [旧版] 正式实验4：锚节点部署策略扫描。
%
%   V1 版本已由 exp_anchor_layout_comparison.m 替代。
%   此旧版使用 cfg_default 配置和旧版 API。

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

cfg = local_defaults(cfg);
deploymentList = cfg.exp.formal.anchor_deployment_list;
nMc = cfg.exp.formal.n_mc;
methods = exp_formal_utils('default_methods');
nMethods = numel(methods);

%% 初始化结果立方体
validCube = nan(numel(deploymentList), nMethods, nMc);
rmseCube = nan(numel(deploymentList), nMethods, nMc);
meanCube = nan(numel(deploymentList), nMethods, nMc);
runtimeCube = nan(numel(deploymentList), nMethods, nMc);

%% 蒙特卡洛主循环（按部署策略扫描）
for i = 1:numel(deploymentList)
    mode = lower(char(string(deploymentList{i})));
    for k = 1:nMc
        cfgRun = cfg;
        rng(cfg.seed + 4000 * i + k, 'twister');
        net = generate_network(cfgRun);
        if strcmp(mode, 'irregular')
            net.anchor_pos = random_anchor_pos(cfgRun.sim.n_anchors, cfgRun.sim.side);
        end
        meas = generate_rss_measurements(net, cfgRun);
        rows = exp_formal_utils('run_methods', net, meas, cfgRun, methods);
        for m = 1:nMethods
            validCube(i, m, k) = rows(m).valid_count;
            rmseCube(i, m, k) = rows(m).rmse;
            meanCube(i, m, k) = rows(m).mean_err;
            runtimeCube(i, m, k) = rows(m).runtime_sec;
        end
    end
end

%% 构建汇总表
summaryTable = make_summary_table(deploymentList, methods, validCube, rmseCube, meanCube, runtimeCube);
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

stats = struct();
stats.experiment = 'exp11_formal_anchor_deployment_sweep';
stats.sweep_name = 'anchor_deployment';
stats.sweep_values = deploymentList;
stats.method_list = methods;
stats.method_label_list = cellfun(@(m) exp_formal_utils('method_label', m), methods, 'UniformOutput', false);
stats.n_mc = nMc;
stats.summary_table = summaryTable;
stats.valid_count_cube = validCube;
stats.rmse_cube = rmseCube;
stats.mean_err_cube = meanCube;
stats.runtime_sec_cube = runtimeCube;

resultFile = save_results(stats, '', cfg);
[resultDir, baseName] = fileparts(resultFile);

tableFile = fullfile(resultDir, [baseName, '_table.csv']);
writetable(summaryTable, tableFile);

summaryFile = fullfile(resultDir, [baseName, '_summary.md']);
write_summary_md(summaryFile, summaryTable);

figFile = plot_formal_rmse_vs_anchor_deployment(resultFile, cfg);

out = struct();
out.cfg = cfg;
out.stats = stats;
out.result_file = resultFile;
out.table_file = tableFile;
out.summary_file = summaryFile;
out.figure_file = figFile;
end

function cfg = local_defaults(cfg)
%LOCAL_DEFAULTS 设置本实验的默认参数。
if ~isfield(cfg, 'exp') || ~isstruct(cfg.exp)
    cfg.exp = struct();
end
if ~isfield(cfg.exp, 'formal') || ~isstruct(cfg.exp.formal)
    cfg.exp.formal = struct();
end
if ~isfield(cfg.exp.formal, 'n_mc') || isempty(cfg.exp.formal.n_mc)
    cfg.exp.formal.n_mc = 30;
end
if ~isfield(cfg.exp.formal, 'anchor_deployment_list') || isempty(cfg.exp.formal.anchor_deployment_list)
    cfg.exp.formal.anchor_deployment_list = {'regular', 'irregular'};
end

cfg.name = 'formal_exp4_anchor_deployment';
cfg.sim.n_targets = 12;
cfg.sim.n_anchors = 8;
cfg.model.sigma_db = 3;
cfg.comm.range = 0.45 * cfg.sim.side;
end

function anchorPos = random_anchor_pos(nAnchors, sideLen)
%RANDOM_ANCHOR_POS 生成随机锚节点位置。
anchorPos = rand(2, nAnchors) * sideLen;
end

function tbl = make_summary_table(depList, methods, validCube, rmseCube, meanCube, runtimeCube)
%MAKE_SUMMARY_TABLE 从结果立方体构建汇总表。
nX = numel(depList);
nM = numel(methods);
rows = nX * nM;

deployment = strings(rows, 1);
methodCol = strings(rows, 1);
validCount = zeros(rows, 1);
totalTargets = zeros(rows, 1);
rmseVal = nan(rows, 1);
meanVal = nan(rows, 1);
runtimeVal = nan(rows, 1);

r = 0;
for i = 1:nX
    for m = 1:nM
        r = r + 1;
        deployment(r) = string(depList{i});
        methodCol(r) = string(methods{m});
        vc = squeeze(validCube(i, m, :));
        rm = squeeze(rmseCube(i, m, :));
        me = squeeze(meanCube(i, m, :));
        rt = squeeze(runtimeCube(i, m, :));
        validCount(r) = round(mean(vc, 'omitnan'));
        finiteVc = vc(isfinite(vc));
        if isempty(finiteVc)
            totalTargets(r) = 0;
        else
            totalTargets(r) = max(finiteVc);
        end
        rmseVal(r) = mean(rm, 'omitnan');
        meanVal(r) = mean(me, 'omitnan');
        runtimeVal(r) = mean(rt, 'omitnan');
    end
end

tbl = table(deployment, methodCol, validCount, totalTargets, rmseVal, meanVal, runtimeVal, ...
    'VariableNames', {'anchor_deployment', 'method', 'valid_count', 'total_targets', 'rmse', 'mean_err', 'runtime_sec'});
end

function write_summary_md(filepath, tbl)
%WRITE_SUMMARY_MD 生成 Markdown 格式的实验汇总文件。
fid = fopen(filepath, 'w');
if fid < 0
    return;
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# 正式实验4汇总\n\n');
fprintf(fid, '- 扫描变量: `anchor_deployment`（`regular` vs `irregular`）\n');
fprintf(fid, '- 关注指标: 固定求解器设置下的几何敏感性\n\n');

fprintf(fid, '| anchor_deployment | method | valid_count | rmse | mean_err | runtime_sec |\n');
fprintf(fid, '|---|---|---:|---:|---:|---:|\n');
for i = 1:height(tbl)
    fprintf(fid, '| %s | %s | %d/%d | %.4f | %.4f | %.4f |\n', ...
        tbl.anchor_deployment(i), tbl.method(i), tbl.valid_count(i), tbl.total_targets(i), ...
        tbl.rmse(i), tbl.mean_err(i), tbl.runtime_sec(i));
end
end
