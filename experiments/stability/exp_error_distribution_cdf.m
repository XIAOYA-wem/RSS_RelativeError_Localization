function out = exp_error_distribution_cdf(cfg)
%EXP_ERROR_DISTRIBUTION_CDF 定位误差分布 CDF 统计与绘图实验。
%
%   对每个方法运行 n_mc 次蒙特卡洛，收集所有有效目标的定位误差，
%   计算经验 CDF（累积分布函数），并绘制 CDF 对比图。
%
%   此实验用于分析各方法的误差分布特性，特别关注：
%     - 中位误差（median error）— 50% 分位数
%     - 90% 分位数（P90 error）— 90% 的目标误差小于此值
%     - 尾部行为 — 高误差目标的比例
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal()），默认使用 cfg_formal()
%
%   输出：
%     out.cfg            — 运行配置
%     out.summary_table  — 汇总表（method, n_samples, median_error, p90_error）
%     out.err_all        — cell 数组，每个方法的所有有效目标误差
%     out.result_file    — .mat 结果文件路径

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);

%% 初始化误差收集容器
errAll = cell(nMethods, 1);
for mi = 1:nMethods, errAll{mi} = []; end

%% 蒙特卡洛主循环
for k = 1:nMc
    fprintf('  MC %d/%d\n', k, nMc);
    rng(cfg.seed + 12000 + k, 'twister');
    net = generate_network(cfg);
    edges = build_edges(net, cfg);
    meas = generate_rss_measurements(net, edges, cfg);

    for mi = 1:nMethods
        try
            rows = exp_formal_utils('run_methods', net, meas, edges, cfg, methods(mi));
            sol = dispatch_sol(methods{mi}, net, meas, edges, cfg);
            stats = evaluate_solution(sol, net, cfg);
            % 收集所有有效目标的逐目标误差
            err = stats.err_per_target(stats.valid_mask);
            errAll{mi} = [errAll{mi}, err];
        catch
            % 跳过失败的 MC 试验
        end
    end
end

%% 获取方法标签
methodLabels = cell(nMethods, 1);
for mi = 1:nMethods
    methodLabels{mi} = exp_formal_utils('method_label', methods{mi});
end

%% 绘制 CDF 对比图
plot_cdf_comparison(errAll, methodLabels, cfg);

%% 计算汇总统计量
methodCol = strings(nMethods, 1);
medianErr = nan(nMethods, 1);   % 中位误差（50% 分位数）
p90Err = nan(nMethods, 1);      % 90% 分位数
nSamples = zeros(nMethods, 1);  % 有效样本数

for mi = 1:nMethods
    methodCol(mi) = string(methods{mi});
    e = errAll{mi};
    nSamples(mi) = numel(e);
    if ~isempty(e)
        eSorted = sort(e);
        medianErr(mi) = median(eSorted);
        idx90 = max(1, round(0.9 * numel(eSorted)));
        p90Err(mi) = eSorted(idx90);
    end
end

summaryTable = table(methodCol, nSamples, medianErr, p90Err, ...
    'VariableNames', {'method', 'n_samples', 'median_error', 'p90_error'});
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'stability_error_cdf';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'summaryTable', 'errAll', 'runId');

out = struct('cfg', cfg, 'summary_table', summaryTable, 'err_all', errAll, 'result_file', resultFile);
end

function sol = dispatch_single(method, net, meas, edges, cfg)
%DISPATCH_SINGLE 根据方法名称调度对应的求解器。
switch method
    case 'noncoop_lls', sol = solve_noncoop_lls(net, meas, cfg);
    case 'noncoop_wls', sol = solve_noncoop_wls(net, meas, cfg);
    case 'noncoop_ouyang_sdprss', sol = solve_noncoop_ouyang_sdprss(net, meas, cfg);
    case 'noncoop_tomic_socp', sol = solve_noncoop_tomic_socp(net, meas, cfg);
    case 'noncoop_ding_mle_sdp', sol = solve_noncoop_ding_mle_sdp(net, meas, cfg);
    case 'noncoop_lsre_sdp', sol = solve_noncoop_lsre_sdp(net, meas, cfg);
    case 'coop_ouyang_sdprss', sol = solve_coop_ouyang_sdprss(net, meas, cfg);
    case 'coop_tomic_sdp', sol = solve_coop_tomic_sdp(net, meas, cfg);
    case 'coop_lsre_sdp', sol = solve_coop_lsre_sdp(net, meas, cfg);
    otherwise, error('Unknown method: %s', method);
end
end

function sol = dispatch_sol(method, net, meas, edges, cfg)
%DISPATCH_SOL 包装 dispatch_single，提供统一接口。
sol = dispatch_single(method, net, meas, edges, cfg);
end
