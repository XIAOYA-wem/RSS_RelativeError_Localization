function out = exp_formal_utils(action, varargin)
%EXP_FORMAL_UTILS 正式实验的共享工具函数（方法调度、标签、汇总表构建）。
%
%   此文件是所有正式实验的核心调度中心，提供以下功能：
%     - 方法列表管理（默认方法、正式方法、非协作方法、协作方法）
%     - 在单个场景上运行所有指定方法并收集指标
%     - 方法内部名称到论文标签的映射
%     - 统一的汇总表构建器
%
%   用法：
%     out = exp_formal_utils('run_methods', net, meas, edges, cfg, methodList)
%     out = exp_formal_utils('default_methods')
%     out = exp_formal_utils('formal_methods')
%     out = exp_formal_utils('noncoop_methods')
%     out = exp_formal_utils('coop_methods')
%     out = exp_formal_utils('method_label', methodId)
%     out = exp_formal_utils('apply_method_labels', tableIn)
%     out = exp_formal_utils('build_summary_table', xList, methods, ...)
%     out = exp_formal_utils('is_coop', methodId)

switch lower(char(string(action)))
    case 'default_methods'
        % 所有已实现的方法列表（包括被阻断的方法，用于测试）
        out = {'noncoop_lls', 'noncoop_wls', 'noncoop_ouyang_sdprss', ...
               'noncoop_tomic_socp', 'noncoop_ding_mle_sdp', 'noncoop_lsre_sdp', ...
               'coop_ouyang_sdprss', 'coop_tomic_sdp', 'coop_lsre_sdp'};
    case 'formal_methods'
        % 正式实验中使用的方法（排除被阻断和需要人工检查的方法）
        out = {'noncoop_lls', 'noncoop_wls', 'noncoop_ouyang_sdprss', ...
               'noncoop_tomic_socp', 'noncoop_lsre_sdp', ...
               'coop_lsre_sdp'};
    case 'noncoop_methods'
        % 仅非协作方法列表（只使用 AT 边）
        out = {'noncoop_lls', 'noncoop_wls', 'noncoop_ouyang_sdprss', ...
               'noncoop_tomic_socp', 'noncoop_lsre_sdp'};
    case 'coop_methods'
        % 仅协作方法列表（同时使用 AT + TT 边）
        out = {'coop_ouyang_sdprss', 'coop_tomic_sdp', 'coop_lsre_sdp'};
    case 'run_methods'
        % 在单个场景上运行所有指定方法
        out = run_methods(varargin{:});
    case 'method_label'
        % 获取方法的论文标签（如 'noncoop_lsre_sdp' → 'LSRE-SDP'）
        out = method_label(varargin{1});
    case 'apply_method_labels'
        % 将汇总表中的 method 列替换为论文标签
        out = apply_method_labels(varargin{1});
    case 'build_summary_table'
        % 从结果立方体构建统一格式的汇总表
        out = build_summary_table(varargin{:});
    case 'is_coop'
        % 判断方法是否为协作方法（以 'coop_' 开头）
        out = startsWith(varargin{1}, 'coop_');
    otherwise
        error('exp_formal_utils:UnknownAction', 'Unknown action: %s', char(string(action)));
end
end

function rows = run_methods(net, meas, edges, cfg, methodList)
%RUN_METHODS 在单个场景上运行所有指定方法，返回每个方法的指标行。
%
%   签名：run_methods(net, meas, edges, cfg, methodList)
%   为保持向后兼容，也支持：run_methods(net, meas, cfg, methodList)
%   此时边信息从 meas 中提取。
%
%   输出 rows(i) 结构体包含以下字段：
%     .method          — 方法内部名称（字符串）
%     .valid_count     — 成功定位的目标节点数
%     .total_targets   — 总目标节点数
%     .rmse            — 有效目标的均方根误差（米）
%     .mean_err        — 有效目标的平均误差（米）
%     .median_err      — 有效目标的中位误差（米）
%     .runtime_sec     — 算法运行时间（秒）
%     .status          — 求解状态字符串
%     .cvx_status      — CVX 求解器状态（仅凸优化方法有此字段）
%     .failure_rate    — 总失败率（= 1 - valid_count / total_targets）
%     .graph_failure_rate — 图连通性导致的失败率

if nargin == 4
    % 向后兼容：run_methods(net, meas, cfg, methodList)
    methodList = cfg;
    cfg = edges;
    if isfield(meas, 'edge_at_idx')
        % 从 meas 中提取边索引信息
        edges = struct();
        edges.at = meas.edge_at_idx;
        edges.tt = meas.edge_tt_idx;
        edges.n_at = meas.n_edges_at;
        edges.n_tt = meas.n_edges_tt;
    else
        edges = build_edges(net, cfg);
    end
end

nTargets = size(net.target_pos_true, 2);
rows = repmat(struct( ...
    'method', '', ...
    'valid_count', 0, ...
    'total_targets', nTargets, ...
    'rmse', nan, ...
    'mean_err', nan, ...
    'median_err', nan, ...
    'runtime_sec', nan, ...
    'status', '', ...
    'cvx_status', '', ...
    'failure_rate', nan, ...
    'graph_failure_rate', nan), 1, numel(methodList));

for i = 1:numel(methodList)
    m = lower(char(string(methodList{i})));
    try
        %% 调度求解器并评估结果
        [sol, runtime] = dispatch_solver(m, net, meas, edges, cfg);
        stats = evaluate_solution(sol, net, cfg, edges);

        %% 收集各项指标
        rows(i).method = m;
        rows(i).valid_count = stats.valid_count;
        rows(i).total_targets = nTargets;
        rows(i).rmse = stats.rmse_valid;
        rows(i).mean_err = stats.mean_error_valid;
        rows(i).median_err = stats.median_error_valid;
        rows(i).runtime_sec = runtime;
        rows(i).status = pick_status(sol);
        rows(i).failure_rate = stats.failure_rate;
        rows(i).graph_failure_rate = stats.graph_failure_rate;
        if isfield(sol, 'cvx_status')
            rows(i).cvx_status = format_cvx_status(sol.cvx_status);
        end
    catch ME
        %% 求解器异常时填充默认值（全部标记为失败）
        rows(i).method = m;
        rows(i).valid_count = 0;
        rows(i).total_targets = nTargets;
        rows(i).rmse = nan;
        rows(i).mean_err = nan;
        rows(i).median_err = nan;
        rows(i).runtime_sec = nan;
        rows(i).status = ['error:' ME.identifier];
        rows(i).failure_rate = 1;
        rows(i).graph_failure_rate = nan;
    end
end
end

function [sol, runtime] = dispatch_solver(method, net, meas, edges, cfg)
%DISPATCH_SOLVER 根据方法名称路由到对应的求解器函数。
%
%   每个 case 调用对应的 solve_* 函数，并使用 tic/toc 计时。
%   如果求解器内部已经记录了 runtime_sec，则优先使用求解器的计时结果。

switch method
    case 'noncoop_lls'
        t0 = tic;
        sol = solve_noncoop_lls(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'noncoop_wls'
        t0 = tic;
        sol = solve_noncoop_wls(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'noncoop_ouyang_sdprss'
        t0 = tic;
        sol = solve_noncoop_ouyang_sdprss(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'noncoop_tomic_socp'
        t0 = tic;
        sol = solve_noncoop_tomic_socp(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'noncoop_ding_mle_sdp'
        t0 = tic;
        sol = solve_noncoop_ding_mle_sdp(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'noncoop_lsre_sdp'
        t0 = tic;
        sol = solve_noncoop_lsre_sdp(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'coop_ouyang_sdprss'
        t0 = tic;
        sol = solve_coop_ouyang_sdprss(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'coop_tomic_sdp'
        t0 = tic;
        sol = solve_coop_tomic_sdp(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    case 'coop_lsre_sdp'
        t0 = tic;
        sol = solve_coop_lsre_sdp(net, meas, cfg);
        runtime = toc(t0);
        if isfield(sol, 'runtime_sec') && sol.runtime_sec > 0
            runtime = sol.runtime_sec;
        end

    otherwise
        error('exp_formal_utils:UnknownMethod', 'Unknown method: %s', method);
end
end

function status = pick_status(sol)
%PICK_STATUS 从求解结果中提取状态字符串。
status = 'unknown';
if isfield(sol, 'status') && ~isempty(sol.status)
    status = char(string(sol.status));
end
end

function s = format_cvx_status(cvxStatus)
%FORMAT_CVX_STATUS 格式化 CVX 求解器状态。
%   对于多目标问题，cvx_status 可能是 cell 数组，需要去重合并。
if iscell(cvxStatus)
    uniqueStatuses = unique(cvxStatus(cellfun(@(x) ~isempty(x), cvxStatus)));
    if isempty(uniqueStatuses)
        s = 'none';
    else
        s = strjoin(uniqueStatuses, '|');
    end
else
    s = char(string(cvxStatus));
end
end

function label = method_label(methodId)
%METHOD_LABEL 将方法内部名称映射为论文中使用的简短标签。
%
%   映射表：
%     'noncoop_lls'          → 'LLS'
%     'noncoop_wls'          → 'WLS'
%     'noncoop_ouyang_sdprss' → 'Ouyang-SDP'
%     'noncoop_tomic_socp'   → 'Tomic-SOCP'
%     'noncoop_ding_mle_sdp' → 'Ding-MLE-SDP'
%     'noncoop_lsre_sdp'     → 'LSRE-SDP'
%     'coop_ouyang_sdprss'   → 'Coop-Ouyang-SDP'
%     'coop_tomic_sdp'       → 'Coop-Tomic-SDP'
%     'coop_lsre_sdp'        → 'Coop-LSRE-SDP'

m = lower(char(string(methodId)));
switch m
    case 'noncoop_lls',          label = 'LLS';
    case 'noncoop_wls',          label = 'WLS';
    case 'noncoop_ouyang_sdprss', label = 'Ouyang-SDP';
    case 'noncoop_tomic_socp',   label = 'Tomic-SOCP';
    case 'noncoop_ding_mle_sdp', label = 'Ding-MLE-SDP';
    case 'noncoop_lsre_sdp',     label = 'LSRE-SDP';
    case 'coop_ouyang_sdprss',   label = 'Coop-Ouyang-SDP';
    case 'coop_tomic_sdp',       label = 'Coop-Tomic-SDP';
    case 'coop_lsre_sdp',        label = 'Coop-LSRE-SDP';
    otherwise, label = char(string(methodId));
end
end

function tbl = apply_method_labels(tbl)
%APPLY_METHOD_LABELS 将汇总表中的 method 列替换为论文标签。
%   如果输入不是 table 或没有 method 列，则不做任何修改。
if ~istable(tbl) || ~ismember('method', tbl.Properties.VariableNames)
    return;
end
labels = strings(height(tbl), 1);
for i = 1:height(tbl)
    labels(i) = string(method_label(tbl.method{i}));
end
tbl.method = labels;
end

function tbl = build_summary_table(xList, methods, validCube, rmseCube, meanCube, runtimeCube, failCube, graphFailCube, sweepName)
%BUILD_SUMMARY_TABLE 从结果立方体构建统一格式的汇总表。
%
%   所有核心实验（sigma/anchor/target/comm_range 扫描）共用此函数构建汇总表。
%   结果立方体维度：(扫描点数 x 方法数 x MC次数)
%   对 MC 维度取均值，输出每个 (扫描值, 方法) 组合的一行汇总。
%
%   输出列：sweepName, method, valid_count, total_targets, rmse,
%           mean_err, runtime_sec, failure_rate, graph_failure_rate

nX = numel(xList); nM = numel(methods);
rows = nX * nM;
sweepVal = zeros(rows, 1);
methodCol = strings(rows, 1);
vcOut = zeros(rows, 1); ttOut = zeros(rows, 1);
rmseOut = nan(rows, 1); meanOut = nan(rows, 1);
rtOut = nan(rows, 1); flOut = nan(rows, 1); gfOut = nan(rows, 1);

r = 0;
for i = 1:nX
    for mi = 1:nM
        r = r + 1;
        sweepVal(r) = xList(i);
        methodCol(r) = string(methods{mi});
        % 提取当前 (扫描值, 方法) 的所有 MC 试验结果
        vc = squeeze(validCube(i, mi, :));
        rm = squeeze(rmseCube(i, mi, :));
        me = squeeze(meanCube(i, mi, :));
        rt = squeeze(runtimeCube(i, mi, :));
        fl = squeeze(failCube(i, mi, :));
        gf = squeeze(graphFailCube(i, mi, :));
        % 对 MC 维度计算均值
        vcOut(r) = round(mean(vc, 'omitnan'));
        fv = vc(isfinite(vc)); ttOut(r) = max(fv);  % total_targets 取最大有效值
        rmseOut(r) = mean(rm, 'omitnan');
        meanOut(r) = mean(me, 'omitnan');
        rtOut(r) = mean(rt, 'omitnan');
        flOut(r) = mean(fl, 'omitnan');
        gfOut(r) = mean(gf, 'omitnan');
    end
end

tbl = table(sweepVal, methodCol, vcOut, ttOut, rmseOut, meanOut, rtOut, flOut, gfOut, ...
    'VariableNames', {sweepName, 'method', 'valid_count', 'total_targets', ...
    'rmse', 'mean_err', 'runtime_sec', 'failure_rate', 'graph_failure_rate'});
end
