function sol = solve_noncoop_tomic_socp(net, meas, cfg)
%SOLVE_NONCOOP_TOMIC_SOCP Tomic 2015 非协作 SOCP 基线方法。
%
%   算法原理：
%     最大似然（ML）→ 最小二乘（LS）近似 → SOCP 凸松弛。
%     将距离约束 ||x - a_i|| <= d_tilde_i 松弛为二阶锥约束，
%     并引入松弛变量 t_i 处理噪声。
%
%   SOCP 建模：
%     变量：x(2), t(m)
%     目标：min sum(t)
%     约束：||x - a_i|| <= d_tilde_i + t_i  （二阶锥约束）
%           t >= 0
%
%   与 SDP 方法的区别：SOCP 松弛比 SDP 松弛更紧，但计算量更小。
%
%   来源：Tomic et al., 2015。
%   适用场景：非协作、逐目标独立定位、2D。
%
%   输入/输出：同 solve_noncoop_lls

if nargin < 3 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 提取 RSS 测量矩阵
nTargets = 0;
rss = [];
if isfield(meas, 'rss') && ~isempty(meas.rss), rss = meas.rss; nTargets = size(rss, 1);
elseif isfield(meas, 'rss_at') && ~isempty(meas.rss_at), rss = meas.rss_at; nTargets = size(rss, 1);
end

sol = init_sol('noncoop_tomic_socp', nTargets);

if ~isfield(net, 'anchor_pos'), sol.status = 'invalid_input:missing_anchor_pos'; return; end
if isempty(rss), sol.status = 'invalid_input:missing_rss'; return; end

anchorPos = net.anchor_pos;
P0 = cfg.model.P0; beta_val = cfg.model.beta; d0 = cfg.model.d0;

if ~cvx_check()
    sol.status = 'cvx_unavailable';
    sol.target_status(:) = {'CVX 不可用'};
    return;
end
cvx_solver(cfg.cvx.solver);

totalTic = tic;
anchorFiniteMask = all(isfinite(anchorPos), 1);

%% 逐目标 SOCP 定位
for tIdx = 1:nTargets
    tTic = tic;
    rssRow = rss(tIdx, :).';
    validMask = isfinite(rssRow) & anchorFiniteMask.';

    if nnz(validMask) < 3
        sol.target_status{tIdx} = '有效锚节点不足（< 3）';
        sol.target_runtime_sec(tIdx) = toc(tTic);
        continue;
    end

    aUse = anchorPos(:, validMask);
    rssValid = rssRow(validMask);

    % 距离逆变换
    dTilde = d0 * 10 .^ ((P0 - rssValid) ./ (10 * beta_val));
    if any(~isfinite(dTilde)) || any(dTilde <= 0)
        sol.target_status{tIdx} = 'invalid_dtilde';
        sol.target_runtime_sec(tIdx) = toc(tTic);
        continue;
    end

    m = numel(dTilde);

    try
        %% SOCP 求解
        % min sum(t_i) s.t. ||x - a_i|| <= d_tilde_i + t_i, t_i >= 0
        cvx_begin quiet
            variable x(2)       % 目标位置
            variable t(m)       % 松弛变量（距离误差上界）
            minimize(sum(t))
            subject to
                for ii = 1:m
                    norm(x - aUse(:, ii)) <= dTilde(ii) + t(ii);   % 二阶锥约束
                end
                t >= 0;
        cvx_end
        statusLocal = cvx_status;
    catch ME
        statusLocal = ['cvx_error:' ME.identifier];
    end

    acceptInacc = cfg.cvx.accept_inaccurate;
    isSolved = strcmpi(statusLocal, 'Solved') || ...
               (acceptInacc && strcmpi(statusLocal, 'Inaccurate/Solved'));

    if isSolved && exist('x', 'var') && all(isfinite(x))
        sol.target_pos_est(:, tIdx) = x;
        sol.valid(tIdx) = true;
    end
    sol.target_status{tIdx} = statusLocal;
    sol.cvx_status{tIdx} = statusLocal;
    sol.target_runtime_sec(tIdx) = toc(tTic);
end

sol.runtime_sec = toc(totalTic);
sol.status = make_overall_status(sol);
end

function sol = init_sol(method, n)
sol = struct();
sol.method = method;
sol.target_pos_est = nan(2, max(n, 0));
sol.valid = false(1, max(n, 0));
sol.status = 'uninitialized';
sol.runtime_sec = 0;
sol.target_status = repmat({''}, 1, max(n, 0));
sol.target_runtime_sec = zeros(1, max(n, 0));
sol.cvx_status = repmat({''}, 1, max(n, 0));
sol.fail_reason = '';
sol.extra = struct();
end

function s = make_overall_status(sol)
if all(sol.valid), s = 'ok_all_targets_valid';
elseif any(sol.valid), s = 'ok_partial_targets_valid';
else, s = 'failed_all_targets_invalid';
end
end
