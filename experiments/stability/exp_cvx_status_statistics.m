function out = exp_cvx_status_statistics(cfg)
%EXP_CVX_STATUS_STATISTICS CVX 求解器状态分布统计实验。
%
%   对每个方法运行 n_mc 次蒙特卡洛，记录每次的 CVX 求解器状态，
%   统计各状态（Solved / Inaccurate / failed / other）的出现次数。
%
%   此实验用于评估凸优化方法的数值稳定性和求解质量。
%   如果某方法频繁出现 'Inaccurate' 状态，说明该方法的 SDP/SOCP 松弛
%   在当前参数下数值条件较差。
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal()），默认使用 cfg_formal()
%
%   输出：
%     out.cfg            — 运行配置
%     out.summary_table  — 汇总表（method, solved, inaccurate, failed, other）
%     out.result_file    — .mat 结果文件路径（含详细状态日志 statusLog）
%     out.table_file     — .csv 表格文件路径

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);

%% 初始化状态日志：(方法数, MC次数) 的 cell 数组
statusLog = cell(nMethods, nMc);

%% 蒙特卡洛主循环
for k = 1:nMc
    fprintf('  MC %d/%d\n', k, nMc);
    rng(cfg.seed + 10000 + k, 'twister');
    net = generate_network(cfg);
    edges = build_edges(net, cfg);
    meas = generate_rss_measurements(net, edges, cfg);

    for mi = 1:nMethods
        try
            [sol, ~] = dispatch_single(methods{mi}, net, meas, edges, cfg);
            if isfield(sol, 'cvx_status') && iscell(sol.cvx_status)
                % 多目标问题：cvx_status 为 cell 数组，去重合并
                statusLog{mi, k} = strjoin(sol.cvx_status(cellfun(@(x) ~isempty(x), sol.cvx_status)), '|');
            elseif isfield(sol, 'cvx_status')
                statusLog{mi, k} = char(string(sol.cvx_status));
            else
                statusLog{mi, k} = sol.status;
            end
        catch ME
            statusLog{mi, k} = ['error:' ME.identifier];
        end
    end
end

%% 统计各状态出现次数
methodCol = strings(nMethods, 1);
solvedCount = zeros(nMethods, 1);     % 成功求解次数
inaccCount = zeros(nMethods, 1);      % 不精确求解次数
failedCount = zeros(nMethods, 1);     % 求解失败次数
otherCount = zeros(nMethods, 1);      % 其他状态次数

for mi = 1:nMethods
    methodCol(mi) = string(methods{mi});
    for k = 1:nMc
        s = statusLog{mi, k};
        if contains(s, 'Solved') && ~contains(s, 'Inaccurate')
            solvedCount(mi) = solvedCount(mi) + 1;
        elseif contains(s, 'Inaccurate')
            inaccCount(mi) = inaccCount(mi) + 1;
        elseif contains(s, 'error') || contains(s, 'failed') || contains(s, 'cvx_error')
            failedCount(mi) = failedCount(mi) + 1;
        else
            otherCount(mi) = otherCount(mi) + 1;
        end
    end
end

%% 构建汇总表
summaryTable = table(methodCol, solvedCount, inaccCount, failedCount, otherCount, ...
    'VariableNames', {'method', 'solved', 'inaccurate', 'failed', 'other'});
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'stability_cvx_status';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'summaryTable', 'statusLog', 'runId');

tablesDir = fullfile(cfg.io.results_dir, 'tables');
ensure_dir(tablesDir);
tableFile = fullfile(tablesDir, [runId, '_table.csv']);
writetable(summaryTable, tableFile);

out = struct('cfg', cfg, 'summary_table', summaryTable, 'result_file', resultFile, 'table_file', tableFile);
end

function [sol, runtime] = dispatch_single(method, net, meas, edges, cfg)
%DISPATCH_SINGLE 通过 exp_formal_utils 运行单个方法并返回求解结果和运行时间。
rows = exp_formal_utils('run_methods', net, meas, edges, cfg, {method});
sol = struct('status', rows(1).status, 'cvx_status', rows(1).cvx_status);
runtime = rows(1).runtime_sec;
end
