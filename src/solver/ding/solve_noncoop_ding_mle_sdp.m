function sol = solve_noncoop_ding_mle_sdp(net, meas, cfg)
%SOLVE_NONCOOP_DING_MLE_SDP Ding 2022 非协作 MLE-SDP 基线方法。
%
%   算法原理：
%     基于最大似然估计（MLE）的 SDP 松弛方法。
%     使用距离归一化的平方误差作为目标函数。
%
%   SDP 建模：
%     变量：theta(2), X(2x2) 对称, t(m)
%     目标：min sum(t)
%     约束：[X, theta; theta', 1] >= 0  （半定约束）
%           [lhs, d_i; d_i, t_i] >= 0  （Schur 补）
%     其中 lhs = trace(X) - 2*a_i'*theta + ||a_i||^2 = ||theta - a_i||^2
%
%   ⚠ 已知公式问题：
%     Schur [lhs, d; d, t] >= 0 等价于 t >= d^2/lhs = d^2/||x-a||^2
%     目标 min sum(t) 最小化 sum(d^2/||x-a||^2)（逆比率）
%     但 Ding 2022 论文可能意图最小化 sum(||x-a||^2/d^2)（正比率）
%     需要反转 Schur 为 [t, d; d, lhs] >= 0
%
%   ⚠ 已封锁：此方法不参与正式实验。RMSE=277（10x10m 冒烟，期望 < 5）。
%   需要修正公式后才能使用。
%
%   来源：Ding et al., 2022。
%   适用场景：非协作、逐目标独立定位、2D。
%
%   输入/输出：同 solve_noncoop_lls

%% 硬阻断：公式有误，不参与正式实验
error('solve_noncoop_ding_mle_sdp:Blocked', ...
    ['此方法 Schur 补方向错误（最小化 d^2/||x-a||^2 而非 ||x-a||^2/d^2），' ...
     'RMSE=277（10x10m 场景）。已封锁，不参与正式实验。']);

if nargin < 3 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 提取 RSS 测量矩阵
nTargets = 0;
rss = [];
if isfield(meas, 'rss') && ~isempty(meas.rss), rss = meas.rss; nTargets = size(rss, 1);
elseif isfield(meas, 'rss_at') && ~isempty(meas.rss_at), rss = meas.rss_at; nTargets = size(rss, 1);
end

sol = init_sol('noncoop_ding_mle_sdp', nTargets);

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

%% 逐目标 SDP 定位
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
    dTilde = d0 * 10 .^ ((P0 - rssValid) ./ (10 * beta_val));

    if any(~isfinite(dTilde)) || any(dTilde <= 0)
        sol.target_status{tIdx} = 'invalid_dtilde';
        sol.target_runtime_sec(tIdx) = toc(tTic);
        continue;
    end

    m = numel(dTilde);
    d2 = dTilde .^ 2;
    dVec = sqrt(max(d2, 1e-12));   % 距离估计（用于 Schur 补）
    k = sum(aUse .^ 2, 1).';      % 锚节点范数平方

    try
        %% SDP 求解
        % Schur 补：[lhs, d_i; d_i, t_i] >= 0 => lhs <= d_i * t_i
        % 目标 min sum(t) => min sum(d^2/||x-a||^2)（逆比率）
        cvx_begin sdp quiet
            variable theta(2, 1)        % 目标位置
            variable X(2, 2) symmetric  % X = theta * theta'
            variable t(m, 1)            % 松弛变量
            minimize(sum(t))
            subject to
                for ii = 1:m
                    lhs = trace(X) - 2 * aUse(:, ii).' * theta + k(ii);
                    [lhs, dVec(ii); dVec(ii), t(ii)] >= 0;
                end
                t >= 0;
                [X, theta; theta.', 1] >= 0;
        cvx_end
        statusLocal = cvx_status;
    catch ME
        statusLocal = ['cvx_error:' ME.identifier];
    end

    acceptInacc = cfg.cvx.accept_inaccurate;
    isSolved = strcmpi(statusLocal, 'Solved') || ...
               (acceptInacc && strcmpi(statusLocal, 'Inaccurate/Solved'));

    thetaVal = nan(2, 1);
    if exist('theta', 'var') && all(isfinite(theta))
        thetaVal = theta;
    end

    if isSolved && all(isfinite(thetaVal))
        sol.target_pos_est(:, tIdx) = thetaVal;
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
% 公式检查备注
sol.extra.formula_note = '手动检查：Schur [lhs,d;d,t] 最小化 sum(d^2/||x-a||^2)，而非 sum(||x-a||^2/d^2)。需与 Ding 2022 论文验证。';
end

function s = make_overall_status(sol)
if all(sol.valid), s = 'ok_all_targets_valid';
elseif any(sol.valid), s = 'ok_partial_targets_valid';
else, s = 'failed_all_targets_invalid';
end
end
