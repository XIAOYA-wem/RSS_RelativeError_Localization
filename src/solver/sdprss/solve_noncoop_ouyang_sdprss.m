function sol = solve_noncoop_ouyang_sdprss(net, meas, cfg)
%SOLVE_NONCOOP_OUYANG_SDPRSS Ouyang 2010 非协作 RSS-SDP 基线方法。
%
%   算法原理：
%     基于路径损耗到距离平方的变换，使用半定规划（SDP）松弛。
%     将非凸的距离约束 relaxation 为线性矩阵不等式（LMI）。
%
%   核心变换（Ouyang beta2）：
%     Li = -rss（路径损耗，正值）
%     beta2 = d0^2 * 10^((Li - L0) / (5*gamma))  其中 L0=-P0, gamma=beta
%     beta2 等价于距离估计的平方 d_tilde^2
%
%   SDP 建模：
%     变量：theta(2x1), X(2x2) 对称, t(m,1)
%     目标：min sum(t)
%     约束：[X, theta; theta', 1] >= 0  （半定约束）
%           trace(X) - 2*a_i'*theta + ||a_i||^2 <= beta2_i * t_i  （距离约束）
%           [lhs, betaVec_i; betaVec_i, t_i] >= 0  （Schur 补约束）
%
%   与 LSRE-SDP 的区别：使用比率型残差（beta2_ouyang），非相对误差准则。
%   来源：Ouyang et al., 2010。
%   适用场景：非协作、逐目标独立定位、2D、已知 P0/beta。
%
%   输入/输出：同 solve_noncoop_lls

if nargin < 3 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 提取 RSS 测量矩阵
nTargets = 0;
rss = [];
if isfield(meas, 'rss') && ~isempty(meas.rss)
    rss = meas.rss;
    nTargets = size(rss, 1);
elseif isfield(meas, 'rss_at') && ~isempty(meas.rss_at)
    rss = meas.rss_at;
    nTargets = size(rss, 1);
end

sol = init_sol('noncoop_ouyang_sdprss', nTargets);

%% 输入验证
if ~isfield(net, 'anchor_pos')
    sol.status = 'invalid_input:missing_anchor_pos';
    return;
end
if isempty(rss)
    sol.status = 'invalid_input:missing_rss';
    return;
end

anchorPos = net.anchor_pos;
nAnchors = size(anchorPos, 2);

%% CVX 工具箱检查
if ~cvx_check()
    sol.status = 'cvx_unavailable';
    sol.target_status(:) = {'CVX 不可用'};
    return;
end
cvx_solver(cfg.cvx.solver);

%% Ouyang 参数转换
P0 = cfg.model.P0; beta = cfg.model.beta; d0 = cfg.model.d0;
L0 = -P0;       % 参考距离处的路径损耗（正值）
gamma = beta;    % 路径损耗指数

%% 逐目标 SDP 定位
totalTic = tic;
for tIdx = 1:nTargets
    tTic = tic;
    rssRow = rss(tIdx, :).';
    validMask = isfinite(rssRow) & all(isfinite(anchorPos), 1).';

    if nnz(validMask) < 3
        sol.target_status{tIdx} = '有效锚节点不足（< 3）';
        sol.target_runtime_sec(tIdx) = toc(tTic);
        continue;
    end

    aUse = anchorPos(:, validMask);
    rssValid = rssRow(validMask);

    % beta2_ouyang = d_tilde^2（距离估计的平方）
    Li = -rssValid;   % 路径损耗
    beta2 = (d0 ^ 2) * 10 .^ ((Li - L0) ./ (5 * gamma));
    if any(~isfinite(beta2)) || any(beta2 < 0)
        sol.target_status{tIdx} = 'invalid_beta2';
        sol.target_runtime_sec(tIdx) = toc(tTic);
        continue;
    end

    betaVec = sqrt(max(beta2, 0));   % 距离估计（用于 Schur 补）
    k = sum(aUse .^ 2, 1).';        % 锚节点范数平方
    m = size(aUse, 2);

    try
        %% SDP 求解
        cvx_begin sdp quiet
            variable theta(2, 1)        % 目标位置
            variable X(2, 2) symmetric  % X = theta * theta'（松弛后）
            variable t(m, 1)            % 松弛变量
            minimize(sum(t))
            subject to
                t >= 0;
                for ii = 1:m
                    % ||theta - a_i||^2 = trace(X) - 2*a_i'*theta + ||a_i||^2
                    lhs = trace(X) - 2 * aUse(:, ii).' * theta + k(ii);
                    % Schur 补：[lhs, betaVec_i; betaVec_i, t_i] >= 0
                    % 等价于 lhs <= beta2_i * t_i（距离约束的凸松弛）
                    lhs <= beta2(ii) * t(ii);
                    [lhs, betaVec(ii); betaVec(ii), t(ii)] >= 0;
                end
                % 半定约束：[X, theta; theta', 1] >= 0
                [X, theta; theta.', 1] >= 0;
        cvx_end
        statusLocal = cvx_status;
        cvxOptval = cvx_optval;
    catch ME
        statusLocal = ['cvx_error:' ME.identifier];
        cvxOptval = nan;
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
end

function s = make_overall_status(sol)
if all(sol.valid)
    s = 'ok_all_targets_valid';
elseif any(sol.valid)
    s = 'ok_partial_targets_valid';
else
    s = 'failed_all_targets_invalid';
end
end
