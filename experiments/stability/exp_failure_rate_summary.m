function out = exp_failure_rate_summary(cfg)
%EXP_FAILURE_RATE_SUMMARY 定位失败率分解统计实验。
%
%   对每个方法运行 n_mc 次蒙特卡洛，将失败率分解为：
%     - 总失败率 (total_failure_rate) = 1 - valid_count / total_targets
%     - 图连通性失败率 (graph_failure_rate) — 因为目标节点无法通过
%       TT 边到达锚节点而导致的失败
%     - 其他失败率 (other_failure_rate) — 包括 CVX 求解失败、数值不稳定等
%
%   此实验用于分析定位失败的主要原因，帮助诊断算法瓶颈。
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal()），默认使用 cfg_formal()
%
%   输出：
%     out.cfg            — 运行配置
%     out.summary_table  — 汇总表（method, mean_valid_count, total/graph/other failure_rate）
%     out.result_file    — .mat 结果文件路径
%     out.table_file     — .csv 表格文件路径

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);

%% 初始化结果矩阵：(方法数, MC次数)
validVec = nan(nMethods, nMc);
failVec = nan(nMethods, nMc);
graphFailVec = nan(nMethods, nMc);
cvxFailVec = nan(nMethods, nMc);

%% 蒙特卡洛主循环
for k = 1:nMc
    fprintf('  MC %d/%d\n', k, nMc);
    rng(cfg.seed + 11000 + k, 'twister');
    net = generate_network(cfg);
    edges = build_edges(net, cfg);
    meas = generate_rss_measurements(net, edges, cfg);
    rows = exp_formal_utils('run_methods', net, meas, edges, cfg, methods);

    for mi = 1:nMethods
        validVec(mi, k) = rows(mi).valid_count;
        failVec(mi, k) = rows(mi).failure_rate;
        graphFailVec(mi, k) = rows(mi).graph_failure_rate;
    end
end

%% 计算 MC 均值并分解失败率
methodCol = strings(nMethods, 1);
totalFail = nan(nMethods, 1);
graphFail = nan(nMethods, 1);
otherFail = nan(nMethods, 1);
meanValid = nan(nMethods, 1);

for mi = 1:nMethods
    methodCol(mi) = string(methods{mi});
    totalFail(mi) = mean(failVec(mi, :), 'omitnan');
    graphFail(mi) = mean(graphFailVec(mi, :), 'omitnan');
    otherFail(mi) = max(totalFail(mi) - graphFail(mi), 0);  % 其他失败 = 总失败 - 图连通失败
    meanValid(mi) = mean(validVec(mi, :), 'omitnan');
end

%% 构建汇总表
summaryTable = table(methodCol, meanValid, totalFail, graphFail, otherFail, ...
    'VariableNames', {'method', 'mean_valid_count', 'total_failure_rate', ...
    'graph_failure_rate', 'other_failure_rate'});
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'stability_failure';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'summaryTable', 'runId');

tablesDir = fullfile(cfg.io.results_dir, 'tables');
ensure_dir(tablesDir);
tableFile = fullfile(tablesDir, [runId, '_table.csv']);
writetable(summaryTable, tableFile);

out = struct('cfg', cfg, 'summary_table', summaryTable, 'result_file', resultFile, 'table_file', tableFile);
end
