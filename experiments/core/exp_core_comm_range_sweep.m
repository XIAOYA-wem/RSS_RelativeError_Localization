function out = exp_core_comm_range_sweep(cfg)
%EXP_CORE_COMM_RANGE_SWEEP 核心实验4：RMSE vs 通信范围。
%
%   扫描通信范围（默认 [20,30,40,50,60,70] m），分析通信范围对定位精度的影响。
%   通信范围越大，AT 和 TT 边越丰富，但噪声也随距离增大。
%   此实验特别能体现协作方法的增益：范围越大，TT 边越多，协作优势越明显。
%
%   论文对齐：此实验对应论文中的 "RMSE vs communication range" 图表。
%
%   输入/输出：同 exp_core_sigma_sweep

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 读取扫描参数
rangeList = [20 30 40 50 60 70];
if isfield(cfg, 'exp') && isfield(cfg.exp, 'formal') && isfield(cfg.exp.formal, 'comm_range_list')
    if ~isempty(cfg.exp.formal.comm_range_list)
        rangeList = cfg.exp.formal.comm_range_list;
    end
end
nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);
nVals = numel(rangeList);

%% 初始化结果立方体
validCube = nan(nVals, nMethods, nMc);
rmseCube = nan(nVals, nMethods, nMc);
meanCube = nan(nVals, nMethods, nMc);
runtimeCube = nan(nVals, nMethods, nMc);
failCube = nan(nVals, nMethods, nMc);
graphFailCube = nan(nVals, nMethods, nMc);

%% 蒙特卡洛主循环
for ri = 1:nVals
    fprintf('  comm_range=%d (%d/%d)\n', rangeList(ri), ri, nVals);
    for k = 1:nMc
        cfgRun = cfg;
        cfgRun.graph.comm_range_at = rangeList(ri);   % AT 通信范围
        cfgRun.graph.comm_range_tt = rangeList(ri);   % TT 通信范围
        rng(cfg.seed + 4000 * ri + k, 'twister');

        net = generate_network(cfgRun);
        edges = build_edges(net, cfgRun);
        meas = generate_rss_measurements(net, edges, cfgRun);
        rows = exp_formal_utils('run_methods', net, meas, edges, cfgRun, methods);

        for mi = 1:nMethods
            validCube(ri, mi, k) = rows(mi).valid_count;
            rmseCube(ri, mi, k) = rows(mi).rmse;
            meanCube(ri, mi, k) = rows(mi).mean_err;
            runtimeCube(ri, mi, k) = rows(mi).runtime_sec;
            failCube(ri, mi, k) = rows(mi).failure_rate;
            graphFailCube(ri, mi, k) = rows(mi).graph_failure_rate;
        end
    end
end

%% 构建汇总表
summaryTable = exp_formal_utils('build_summary_table', rangeList, methods, validCube, rmseCube, meanCube, runtimeCube, failCube, graphFailCube, 'comm_range');
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'formal_exp4_comm_range';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);

stats = struct();
stats.experiment = 'exp_core_comm_range_sweep';
stats.sweep_name = 'comm_range';
stats.sweep_values = rangeList;
stats.method_list = methods;
stats.n_mc = nMc;
stats.summary_table = summaryTable;
stats.rmse_cube = rmseCube;
stats.fail_cube = failCube;
stats.graph_fail_cube = graphFailCube;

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
