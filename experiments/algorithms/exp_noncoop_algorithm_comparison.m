function out = exp_noncoop_algorithm_comparison(cfg)
%EXP_NONCOOP_ALGORITHM_COMPARISON 非协作方法的横向对比实验。
%
%   对 5 种非协作方法（LLS, WLS, Ouyang-SDP, Tomic-SOCP, LSRE-SDP）
%   在相同场景下进行蒙特卡洛对比，收集 RMSE、平均误差、运行时间、失败率等指标。
%   所有方法仅使用 AT 边（锚节点-目标节点），不使用 TT 边。
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal()），默认使用 cfg_formal()
%
%   输出：
%     out.cfg            — 运行配置
%     out.summary_table  — 汇总表（方法 × 指标）
%     out.result_file    — .mat 结果文件路径
%     out.table_file     — .csv 表格文件路径

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 获取非协作方法列表
methods = exp_formal_utils('noncoop_methods');
nMc = cfg.exp.n_mc;
nMethods = numel(methods);

%% 初始化结果矩阵：(方法数, MC次数)
validVec = nan(nMethods, nMc);
rmseVec = nan(nMethods, nMc);
meanVec = nan(nMethods, nMc);
runtimeVec = nan(nMethods, nMc);
failVec = nan(nMethods, nMc);

%% 蒙特卡洛主循环
for k = 1:nMc
    fprintf('  MC %d/%d\n', k, nMc);
    rng(cfg.seed + 7000 + k, 'twister');
    net = generate_network(cfg);
    edges = build_edges(net, cfg);
    meas = generate_rss_measurements(net, edges, cfg);
    rows = exp_formal_utils('run_methods', net, meas, edges, cfg, methods);

    for mi = 1:nMethods
        validVec(mi, k) = rows(mi).valid_count;
        rmseVec(mi, k) = rows(mi).rmse;
        meanVec(mi, k) = rows(mi).mean_err;
        runtimeVec(mi, k) = rows(mi).runtime_sec;
        failVec(mi, k) = rows(mi).failure_rate;
    end
end

%% 构建汇总表（MC 均值）
nTargets = cfg.n_targets;
methodCol = strings(nMethods, 1);
rmseMean = nan(nMethods, 1); meanErrMean = nan(nMethods, 1);
rtMean = nan(nMethods, 1); failMean = nan(nMethods, 1);
vcMean = zeros(nMethods, 1);

for mi = 1:nMethods
    methodCol(mi) = string(methods{mi});
    rmseMean(mi) = mean(rmseVec(mi, :), 'omitnan');
    meanErrMean(mi) = mean(meanVec(mi, :), 'omitnan');
    rtMean(mi) = mean(runtimeVec(mi, :), 'omitnan');
    failMean(mi) = mean(failVec(mi, :), 'omitnan');
    vcMean(mi) = round(mean(validVec(mi, :), 'omitnan'));
end

summaryTable = table(methodCol, vcMean, repmat(nTargets, nMethods, 1), ...
    rmseMean, meanErrMean, rtMean, failMean, ...
    'VariableNames', {'method', 'valid_count', 'total_targets', ...
    'rmse', 'mean_err', 'runtime_sec', 'failure_rate'});
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'algorithm_noncoop';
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
