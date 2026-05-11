function out = exp_connectivity_vs_range(cfg)
%EXP_CONNECTIVITY_VS_RANGE 网络连通性与通信范围的关系实验。
%
%   扫描通信范围，同时记录每个范围值下的 AT/TT 边数量和定位精度。
%   此实验用于分析网络连通性如何随通信范围变化，以及连通性与定位精度的关系。
%
%   与 exp_core_comm_range_sweep 的区别：此实验额外输出连通性统计（AT/TT 边数），
%   用于绘制连通性-通信范围曲线。
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal()），默认使用 cfg_formal()
%
%   输出：
%     out.cfg            — 运行配置
%     out.summary_table  — 定位精度汇总表
%     out.conn_stats     — 连通性统计表（comm_range, mean_at_edges, mean_tt_edges）
%     out.result_file    — .mat 结果文件路径
%     out.table_file     — .csv 表格文件路径

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 读取通信范围扫描列表
rangeList = cfg.exp.formal.comm_range_list;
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
edgeCountAt = nan(nVals, nMc);   % 每个 (range, MC) 的 AT 边数
edgeCountTt = nan(nVals, nMc);   % 每个 (range, MC) 的 TT 边数

%% 蒙特卡洛主循环
for ri = 1:nVals
    fprintf('  comm_range=%d (%d/%d)\n', rangeList(ri), ri, nVals);
    for k = 1:nMc
        cfgRun = cfg;
        cfgRun.graph.comm_range_at = rangeList(ri);
        cfgRun.graph.comm_range_tt = rangeList(ri);
        rng(cfg.seed + 9000 * ri + k, 'twister');

        net = generate_network(cfgRun);
        edges = build_edges(net, cfgRun);
        meas = generate_rss_measurements(net, edges, cfgRun);

        %% 记录边数量（连通性指标）
        edgeCountAt(ri, k) = edges.n_at;
        edgeCountTt(ri, k) = edges.n_tt;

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

%% 构建定位精度汇总表
summaryTable = exp_formal_utils('build_summary_table', rangeList, methods, ...
    validCube, rmseCube, meanCube, runtimeCube, failCube, graphFailCube, 'comm_range');
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 构建连通性统计表（每个通信范围值的平均 AT/TT 边数）
connStats = table(rangeList(:), ...
    mean(edgeCountAt, 2), mean(edgeCountTt, 2), ...
    'VariableNames', {'comm_range', 'mean_at_edges', 'mean_tt_edges'});

%% 保存结果
cfg.name = 'cooperation_connectivity';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'summaryTable', 'connStats', 'runId');

tablesDir = fullfile(cfg.io.results_dir, 'tables');
ensure_dir(tablesDir);
tableFile = fullfile(tablesDir, [runId, '_table.csv']);
writetable(summaryTable, tableFile);
connFile = fullfile(tablesDir, [runId, '_connectivity.csv']);
writetable(connStats, connFile);

out = struct('cfg', cfg, 'summary_table', summaryTable, 'conn_stats', connStats, ...
    'result_file', resultFile, 'table_file', tableFile);
end
