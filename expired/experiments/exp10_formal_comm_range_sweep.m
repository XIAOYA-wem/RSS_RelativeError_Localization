function out = exp10_formal_comm_range_sweep(cfg)
%EXP10_FORMAL_COMM_RANGE_SWEEP [旧版] 正式实验3：RMSE vs 通信范围。
%
%   V1 版本已由 exp_core_comm_range_sweep.m 替代。
%   此旧版使用 cfg_default 配置和旧版 API。

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

cfg = local_defaults(cfg);
rangeList = cfg.exp.formal.comm_range_list(:).';
nMc = cfg.exp.formal.n_mc;
methods = {'noncoop_lsre_sdp', 'coop_lsre_sdp'};
nMethods = numel(methods);

%% 初始化结果立方体
validCube = nan(numel(rangeList), nMethods, nMc);
rmseCube = nan(numel(rangeList), nMethods, nMc);
meanCube = nan(numel(rangeList), nMethods, nMc);
runtimeCube = nan(numel(rangeList), nMethods, nMc);
ttEdges = nan(numel(rangeList), nMc);       % TT 边数统计
isolated = false(numel(rangeList), nMc);     % 孤立目标标记

%% 蒙特卡洛主循环
for i = 1:numel(rangeList)
    for k = 1:nMc
        cfgRun = cfg;
        cfgRun.comm.range = rangeList(i);
        rng(cfg.seed + 3000 * i + k, 'twister');

        net = generate_network(cfgRun);
        meas = generate_rss_measurements(net, cfgRun);
        rows = exp_formal_utils('run_methods', net, meas, cfgRun, methods);

        ttEdges(i, k) = meas.n_edges_tt;
        isolated(i, k) = logical(meas.has_isolated_target);

        for m = 1:nMethods
            validCube(i, m, k) = rows(m).valid_count;
            rmseCube(i, m, k) = rows(m).rmse;
            meanCube(i, m, k) = rows(m).mean_err;
            runtimeCube(i, m, k) = rows(m).runtime_sec;
        end
    end
end

%% 构建汇总表
summaryTable = make_summary_table(rangeList, methods, validCube, rmseCube, meanCube, runtimeCube, ttEdges, isolated);
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

stats = struct();
stats.experiment = 'exp10_formal_comm_range_sweep';
stats.sweep_name = 'comm_range';
stats.sweep_values = rangeList;
stats.method_list = methods;
stats.method_label_list = cellfun(@(m) exp_formal_utils('method_label', m), methods, 'UniformOutput', false);
stats.n_mc = nMc;
stats.summary_table = summaryTable;
stats.valid_count_cube = validCube;
stats.rmse_cube = rmseCube;
stats.mean_err_cube = meanCube;
stats.runtime_sec_cube = runtimeCube;
stats.n_edges_tt = ttEdges;
stats.has_isolated_target = isolated;

resultFile = save_results(stats, '', cfg);
[resultDir, baseName] = fileparts(resultFile);

tableFile = fullfile(resultDir, [baseName, '_table.csv']);
writetable(summaryTable, tableFile);

summaryFile = fullfile(resultDir, [baseName, '_summary.md']);
write_summary_md(summaryFile, summaryTable);

figFile = plot_formal_rmse_vs_comm_range(resultFile, cfg);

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
if ~isfield(cfg.exp.formal, 'comm_range_list') || isempty(cfg.exp.formal.comm_range_list)
    cfg.exp.formal.comm_range_list = [2.5, 4.5, 6.5];
end

cfg.name = 'formal_exp3_comm_range';
cfg.sim.n_targets = 16;
cfg.sim.n_anchors = 8;
cfg.model.sigma_db = 3;
end

function tbl = make_summary_table(xList, methods, validCube, rmseCube, meanCube, runtimeCube, ttEdges, isolated)
%MAKE_SUMMARY_TABLE 从结果立方体构建汇总表（含连通性指标）。
nX = numel(xList);
nM = numel(methods);
rows = nX * nM;

sweepVal = zeros(rows, 1);
methodCol = strings(rows, 1);
validCount = zeros(rows, 1);
totalTargets = zeros(rows, 1);
rmseVal = nan(rows, 1);
meanVal = nan(rows, 1);
runtimeVal = nan(rows, 1);
ttEdgesMean = nan(rows, 1);
isolatedRate = nan(rows, 1);

r = 0;
for i = 1:nX
    ttMean = mean(ttEdges(i, :), 'omitnan');
    isoRate = mean(double(isolated(i, :)), 'omitnan');
    for m = 1:nM
        r = r + 1;
        sweepVal(r) = xList(i);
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
        ttEdgesMean(r) = ttMean;
        isolatedRate(r) = isoRate;
    end
end

tbl = table(sweepVal, methodCol, validCount, totalTargets, rmseVal, meanVal, runtimeVal, ttEdgesMean, isolatedRate, ...
    'VariableNames', {'comm_range', 'method', 'valid_count', 'total_targets', 'rmse', 'mean_err', 'runtime_sec', ...
    'n_edges_tt_mean', 'isolated_target_rate'});
end

function write_summary_md(filepath, tbl)
%WRITE_SUMMARY_MD 生成 Markdown 格式的实验汇总文件。
fid = fopen(filepath, 'w');
if fid < 0
    return;
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# 正式实验3汇总\n\n');
fprintf(fid, '- 扫描变量: `communication_range`\n');
fprintf(fid, '- 方法: `Noncoop-LSRE-SDP`, `Coop-LSRE-SDP`\n\n');

fprintf(fid, '| comm_range | method | valid_count | rmse | mean_err | runtime_sec | n_edges_tt_mean | isolated_target_rate |\n');
fprintf(fid, '|---:|---|---:|---:|---:|---:|---:|---:|\n');
for i = 1:height(tbl)
    fprintf(fid, '| %.3f | %s | %d/%d | %.4f | %.4f | %.4f | %.2f | %.3f |\n', ...
        tbl.comm_range(i), tbl.method(i), tbl.valid_count(i), tbl.total_targets(i), ...
        tbl.rmse(i), tbl.mean_err(i), tbl.runtime_sec(i), tbl.n_edges_tt_mean(i), tbl.isolated_target_rate(i));
end
end
