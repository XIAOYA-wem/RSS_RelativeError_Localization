function stats = evaluate_solution(sol, net, cfg, edges)
%EVALUATE_SOLUTION 评估定位质量 — 按照 V1 统计契约计算所有指标。
%
%   核心指标：
%     .rmse_valid       — 仅在有效目标上计算的 RMSE（论文主要指标）
%     .mean_error_valid — 有效目标的平均定位误差
%     .failure_rate     — 失败率 = (总目标数 - 有效数) / 总目标数
%     .graph_failure_rate — 图连通性失败率（因边不足导致的失败）
%     .cvx_failure_rate — CVX 求解器失败率
%
%   为什么 RMSE 只在有效目标上计算：
%     1. NaN/Inf 估计值会污染统计结果
%     2. 负误差无物理意义
%     3. 结合 failure_rate 反映算法的精度和可靠性
%
%   输入：
%     sol   — 求解器输出结构体（需包含 .target_pos_est）
%     net   — 网络结构体（需包含 .target_pos_true）
%     cfg   — 配置结构体
%     edges — 边集合结构体（可选，用于连通性统计）
%
%   输出：
%     stats — 统计结构体，包含所有评估指标
%
%   用法：
%     stats = evaluate_solution(sol, net, cfg);
%     stats = evaluate_solution(sol, net, cfg, edges);

if nargin < 4, edges = struct(); end
if nargin < 3 || ~isstruct(cfg)
    cfg = cfg_formal();
end

posEst = sol.target_pos_est;       % 估计位置 2 x n_targets
posTrue = net.target_pos_true;     % 真实位置 2 x n_targets
nTargets = size(posTrue, 2);

if any(size(posEst) ~= size(posTrue))
    error('evaluate_solution:SizeMismatch', '估计位置与真实位置尺寸不匹配。');
end

%% ========== 逐目标定位误差 ==========
% 每个目标的欧几里得定位误差
diff = posEst - posTrue;
errPerTarget = sqrt(sum(diff .^ 2, 1));   % 1 x n_targets

%% ========== 有效目标掩码 ==========
% 有效条件：误差有限 且 估计坐标有限
% 如果 sol.valid 存在，则额外考虑求解器自身的有效性标记
validMask = isfinite(errPerTarget) & all(isfinite(posEst), 1);
if isfield(sol, 'valid') && ~isempty(sol.valid)
    validMask = validMask & logical(sol.valid(:).');
end

%% ========== 有效目标上的统计量 ==========
validErr = errPerTarget(validMask);
if isempty(validErr)
    rmseValid = nan;
    meanErr = nan;
    medianErr = nan;
    maxErr = nan;
else
    rmseValid = sqrt(mean(validErr .^ 2));   % RMSE = sqrt(mean(e_i^2))
    meanErr = mean(validErr);                 % 平均误差
    medianErr = median(validErr);             % 中位数误差（鲁棒性指标）
    maxErr = max(validErr);                   % 最大误差（最坏情况）
end

%% ========== 失败率分解 ==========
validCount = sum(validMask);
failCount = nTargets - validCount;
successRate = validCount / nTargets;
failureRate = failCount / nTargets;

% 输入无效失败（如距离为负或 NaN）
invalidInputCount = 0;
if isfield(sol, 'target_status') && iscell(sol.target_status)
    for t = 1:nTargets
        if ~validMask(t) && t <= numel(sol.target_status)
            if contains(sol.target_status{t}, 'invalid_input')
                invalidInputCount = invalidInputCount + 1;
            end
        end
    end
end
invalidInputRate = invalidInputCount / nTargets;

% CVX 求解器失败（求解过程出错、不可行、不精确等）
cvxFailCount = 0;
if isfield(sol, 'target_status') && iscell(sol.target_status)
    cvxKeywords = {'cvx_error', 'cvx_failed', 'cvx_unavailable', 'Inaccurate'};
    for t = 1:nTargets
        if ~validMask(t) && t <= numel(sol.target_status)
            s = sol.target_status{t};
            for kw = cvxKeywords
                if contains(s, kw{1})
                    cvxFailCount = cvxFailCount + 1;
                    break;
                end
            end
        end
    end
end
cvxFailureRate = cvxFailCount / nTargets;

% 图连通性失败（边不足、无有效锚节点等拓扑问题）
graphFailCount = 0;
if isfield(sol, 'target_status') && iscell(sol.target_status)
    graphKeywords = {'insufficient', 'graph_not', 'no_valid_anchor'};
    for t = 1:nTargets
        if ~validMask(t) && t <= numel(sol.target_status)
            s = sol.target_status{t};
            for kw = graphKeywords
                if contains(s, kw{1})
                    graphFailCount = graphFailCount + 1;
                    break;
                end
            end
        end
    end
end
graphFailureRate = graphFailCount / nTargets;

%% ========== 构建输出结构体 ==========
stats = struct();
stats.err_per_target = errPerTarget;         % 逐目标误差向量
stats.valid_mask = validMask;                % 有效目标掩码
stats.rmse_valid = rmseValid;                % 有效目标 RMSE
stats.mean_error_valid = meanErr;            % 有效目标平均误差
stats.median_error_valid = medianErr;        % 有效目标中位数误差
stats.max_error_valid = maxErr;              % 有效目标最大误差
stats.success_rate = successRate;            % 成功率
stats.failure_rate = failureRate;            % 总失败率
stats.valid_count = validCount;              % 有效目标数
stats.fail_count = failCount;                % 失败目标数
stats.cvx_failure_rate = cvxFailureRate;     % CVX 求解器失败率
stats.cvx_failure_count = cvxFailCount;
stats.graph_failure_rate = graphFailureRate; % 图连通性失败率
stats.graph_failure_count = graphFailCount;
stats.n_targets = nTargets;
stats.target_success_rate = successRate;
stats.invalid_input_rate = invalidInputRate; % 输入无效失败率

%% 运行时间（从 sol 中提取）
if isfield(sol, 'runtime_sec')
    stats.runtime_sec = sol.runtime_sec;
else
    stats.runtime_sec = nan;
end

%% 连通性统计（从 edges 中提取）
if isstruct(edges) && ~isempty(edges)
    if isfield(edges, 'n_at'), stats.n_edges_at = edges.n_at; else, stats.n_edges_at = nan; end
    if isfield(edges, 'n_tt'), stats.n_edges_tt = edges.n_tt; else, stats.n_edges_tt = nan; end

    % 计算每个目标的 AT 度数
    if isfield(edges, 'at') && ~isempty(edges.at)
        degAt = zeros(nTargets, 1);
        for e = 1:size(edges.at, 1)
            ti = edges.at(e, 1);
            if ti >= 1 && ti <= nTargets, degAt(ti) = degAt(ti) + 1; end
        end
        stats.degree_at = degAt(:).';
    else
        stats.degree_at = zeros(1, nTargets);
    end

    % 计算每个目标的 TT 度数
    if isfield(edges, 'tt') && ~isempty(edges.tt)
        degTt = zeros(nTargets, 1);
        for e = 1:size(edges.tt, 1)
            ii = edges.tt(e, 1); jj = edges.tt(e, 2);
            if ii >= 1 && ii <= nTargets, degTt(ii) = degTt(ii) + 1; end
            if jj >= 1 && jj <= nTargets, degTt(jj) = degTt(jj) + 1; end
        end
        stats.degree_tt = degTt(:).';
    else
        stats.degree_tt = zeros(1, nTargets);
    end

    % 锚可达性：目标至少有一条 AT 边
    stats.anchor_reachable_mask = stats.degree_at > 0;
    stats.anchor_reachable_rate = sum(stats.anchor_reachable_mask) / nTargets;
    stats.has_isolated_target = any(stats.degree_at == 0 & stats.degree_tt == 0);

    stats.connectivity = struct('n_edges_at', stats.n_edges_at, ...
        'n_edges_tt', stats.n_edges_tt, 'degree_at', stats.degree_at, ...
        'degree_tt', stats.degree_tt, 'anchor_reachable_mask', stats.anchor_reachable_mask, ...
        'anchor_reachable_rate', stats.anchor_reachable_rate, ...
        'has_isolated_target', stats.has_isolated_target);
else
    stats.n_edges_at = nan;
    stats.n_edges_tt = nan;
    stats.degree_at = nan(1, nTargets);
    stats.degree_tt = nan(1, nTargets);
    stats.anchor_reachable_mask = false(1, nTargets);
    stats.anchor_reachable_rate = nan;
    stats.has_isolated_target = nan;
    stats.connectivity = struct();
end

%% 向后兼容别名
stats.rmse = rmseValid;
stats.mean_err = meanErr;
stats.median_err = medianErr;
stats.max_err = maxErr;
end
