function sol = normalize_solution(sol, nTargets)
%NORMALIZE_SOLUTION 确保 solver 输出符合 V1 输出契约。
%
%   补全缺失字段、规范化字段类型，保证下游统计函数可稳定运行。
%
%   输出契约字段（必需）：
%     method           — 方法标识字符串
%     target_pos_est   — 2 x n_targets 估计位置矩阵
%     valid            — 1 x n_targets 逻辑向量
%     status           — 总体状态字符串
%     runtime_sec      — 总运行时间（标量）
%     target_status    — 1 x n_targets cell 数组（逐目标状态）
%     target_runtime_sec — 1 x n_targets 双精度向量（逐目标运行时间）
%     cvx_status       — 1 x n_targets cell 数组（逐目标 CVX 状态）
%     fail_reason      — 失败原因字符串
%     extra            — 扩展信息结构体
%
%   输入：
%     sol       — solver 原始输出结构体
%     nTargets  — 目标数量（可选，默认从 target_pos_est 推断）
%
%   输出：
%     sol       — 规范化后的结构体

if nargin < 2 || isempty(nTargets)
    if isfield(sol, 'target_pos_est') && ~isempty(sol.target_pos_est)
        nTargets = size(sol.target_pos_est, 2);
    else
        nTargets = 0;
    end
end
nTargets = max(nTargets, 0);

%% 必需字段补全
if ~isfield(sol, 'method') || isempty(sol.method)
    sol.method = 'unknown';
end

if ~isfield(sol, 'target_pos_est')
    sol.target_pos_est = nan(2, nTargets);
end

if ~isfield(sol, 'valid')
    sol.valid = false(1, nTargets);
end
sol.valid = logical(sol.valid(:).');
if numel(sol.valid) < nTargets
    sol.valid(end+1:nTargets) = false;
end

if ~isfield(sol, 'status') || isempty(sol.status)
    if all(sol.valid)
        sol.status = 'ok_all_targets_valid';
    elseif any(sol.valid)
        sol.status = 'ok_partial_targets_valid';
    else
        sol.status = 'failed_all_targets_invalid';
    end
end

if ~isfield(sol, 'runtime_sec') || isempty(sol.runtime_sec)
    sol.runtime_sec = 0;
end

%% 逐目标字段补全
if ~isfield(sol, 'target_status') || isempty(sol.target_status)
    sol.target_status = repmat({sol.status}, 1, nTargets);
elseif ischar(sol.target_status)
    sol.target_status = repmat({sol.target_status}, 1, nTargets);
end
if numel(sol.target_status) < nTargets
    sol.target_status(end+1:nTargets) = {''};
end

if ~isfield(sol, 'target_runtime_sec') || isempty(sol.target_runtime_sec)
    sol.target_runtime_sec = zeros(1, nTargets);
end
if numel(sol.target_runtime_sec) < nTargets
    sol.target_runtime_sec(end+1:nTargets) = 0;
end

if ~isfield(sol, 'cvx_status') || isempty(sol.cvx_status)
    sol.cvx_status = repmat({''}, 1, nTargets);
elseif ischar(sol.cvx_status)
    sol.cvx_status = repmat({sol.cvx_status}, 1, nTargets);
end
if numel(sol.cvx_status) < nTargets
    sol.cvx_status(end+1:nTargets) = {''};
end

%% 其他字段补全
if ~isfield(sol, 'fail_reason')
    sol.fail_reason = '';
end

if ~isfield(sol, 'extra')
    sol.extra = struct();
end

%% NaN/Inf 检测：将非有限估计标记为无效
if isfield(sol, 'target_pos_est') && ~isempty(sol.target_pos_est)
    for t = 1:min(nTargets, size(sol.target_pos_est, 2))
        if any(~isfinite(sol.target_pos_est(:, t)))
            sol.valid(t) = false;
            if isempty(sol.target_status{t})
                sol.target_status{t} = 'nan_estimate';
            end
        end
    end
end
end
