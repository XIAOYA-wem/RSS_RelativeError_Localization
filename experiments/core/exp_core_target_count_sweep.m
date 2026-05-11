function out = exp_core_target_count_sweep(cfg)
%EXP_CORE_TARGET_COUNT_SWEEP 核心实验3：RMSE vs 目标节点数量。
%
%   扫描目标节点数（默认 [5,10,15,20]），分析目标密度对定位精度的影响。
%   目标节点越多，TT 边越丰富，协作方法的优势越明显。
%
%   论文对齐：此实验对应论文中的 "RMSE vs number of targets" 图表。
%
%   输入/输出：同 exp_core_sigma_sweep

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 读取扫描参数
targetList = [5 10 15 20];
if isfield(cfg, 'exp') && isfield(cfg.exp, 'formal') && isfield(cfg.exp.formal, 'target_list')
    if ~isempty(cfg.exp.formal.target_list)
        targetList = cfg.exp.formal.target_list;
    end
end
nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);
nVals = numel(targetList);

%% 初始化结果立方体
validCube = nan(nVals, nMethods, nMc);
rmseCube = nan(nVals, nMethods, nMc);
meanCube = nan(nVals, nMethods, nMc);
runtimeCube = nan(nVals, nMethods, nMc);
failCube = nan(nVals, nMethods, nMc);
graphFailCube = nan(nVals, nMethods, nMc);

%% 蒙特卡洛主循环
for ti = 1:nVals
    fprintf('  n_targets=%d (%d/%d)\n', targetList(ti), ti, nVals);
    for k = 1:nMc
        cfgRun = cfg;
        cfgRun.n_targets = targetList(ti);
        cfgRun.sim.n_targets = targetList(ti);
        rng(cfg.seed + 3000 * ti + k, 'twister');

        net = generate_network(cfgRun);
        edges = build_edges(net, cfgRun);
        meas = generate_rss_measurements(net, edges, cfgRun);
        rows = exp_formal_utils('run_methods', net, meas, edges, cfgRun, methods);

        for mi = 1:nMethods
            validCube(ti, mi, k) = rows(mi).valid_count;
            rmseCube(ti, mi, k) = rows(mi).rmse;
            meanCube(ti, mi, k) = rows(mi).mean_err;
            runtimeCube(ti, mi, k) = rows(mi).runtime_sec;
            failCube(ti, mi, k) = rows(mi).failure_rate;
            graphFailCube(ti, mi, k) = rows(mi).graph_failure_rate;
        end
    end
end

%% 构建汇总表
summaryTable = exp_formal_utils('build_summary_table', targetList, methods, validCube, rmseCube, meanCube, runtimeCube, failCube, graphFailCube, 'n_targets');
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'formal_exp3_targets';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);

stats = struct();
stats.experiment = 'exp_core_target_count_sweep';
stats.sweep_name = 'n_targets';
stats.sweep_values = targetList;
stats.method_list = methods;
stats.n_mc = nMc;
stats.summary_table = summaryTable;
stats.rmse_cube = rmseCube;

timestamp = datestr(now, 'yyyymmdd_HHMMSS');
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'stats', 'runId', 'timestamp');

tablesDir = fullfile(cfg.io.results_dir, 'tables');
ensure_dir(tablesDir);
tableFile = fullfile(tablesDir, [runId, '_table.csv']);
writetable(summaryTable, tableFile);

out = struct();
out.cfg = cfg;
out.stats = stats;
out.result_file = resultFile;
out.table_file = tableFile;
out.timestamp = timestamp;
end
