function sol = solve_noncoop_lsre_sdp(net, meas, cfg)
%SOLVE_NONCOOP_LSRE_SDP 非协作 LSRE-SDP 定位求解器（Wang 2019，论文核心贡献）。
%
%   算法原理：
%     最小二乘相对误差（LSRE）+ 半定规划松弛（SDP）。
%     与基线方法的关键区别：使用相对误差准则匹配乘性噪声结构，
%     而非绝对距离平方误差。
%
%   核心思想：
%     RSS 噪声在 dB 域是加性的，对应到距离域是乘性的。
%     因此相对误差 (d_tilde - d) / d 比绝对误差 d_tilde - d
%     更能反映噪声结构。LSRE 目标函数：
%       min sum( u_i/d_i^2 + d_i^2 * v_i )
%     其中 u_i = ||x - a_i||^2, v_i >= 1/u_i（Schur 补约束）
%
%   SDP 建模（单目标）：
%     变量：Z(3,3) 对称, u(m,1), v(m,1)
%     目标：min sum(u/d2 + d2*v)
%     约束：u_i = [a_i; -1]' * Z * [a_i; -1]
%           [v_i, 1; 1, u_i] >= 0  （倒数 Schur 补）
%           Z(1:2, 1:2) = I, Z >= 0
%     解提取：pos = Z(1:2, 3)
%
%   来源：Wang 2019。本项目的核心贡献方法。
%   适用场景：非协作、逐目标独立定位、2D、已知 P0/beta/d0。
%
%   输入/输出：同 solve_noncoop_lls

if nargin < 3 || ~isstruct(cfg)
    cfg = cfg_formal();
end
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

sol = init_sol(nTargets);

%% 输入验证
if ~isstruct(net) || ~isfield(net, 'anchor_pos')
    sol.status = 'invalid_input:missing_net_anchor_pos';
    return;
end
if isempty(rss)
    sol.status = 'invalid_input:missing_rss';
    return;
end

anchorPos = net.anchor_pos;
if size(anchorPos, 1) ~= 2
    sol.status = 'invalid_input:anchor_pos_must_be_2xN';
    return;
end

P0 = cfg.model.P0; beta = cfg.model.beta; d0 = cfg.model.d0;

%% CVX 工具箱检查
if ~cvx_check()
    sol.status = 'cvx_unavailable';
    sol.target_status(:) = {'CVX 不可用'};
    return;
end
cvx_solver(cfg.cvx.solver);

%% 逐目标 SDP 定位
totalTic = tic;
anchorFiniteMask = all(isfinite(anchorPos), 1);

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
    pUse = rssRow(validMask);

    % 距离逆变换
    dTilde = d0 * 10 .^ ((P0 - pUse) ./ (10 * beta));
    if any(~isfinite(dTilde)) || any(dTilde <= 0)
        sol.target_status{tIdx} = 'invalid_dtilde';
        sol.target_runtime_sec(tIdx) = toc(tTic);
        continue;
    end

    m = numel(dTilde);
    d2 = dTilde .^ 2;   % 距离估计的平方
    z13 = nan(2, 1);
    cvxOptval = nan;
    statusLocal = 'cvx_not_run';

    try
        %% SDP 求解
        cvx_begin sdp quiet
            variable Z(3, 3) symmetric   % 位置嵌入矩阵 [1; x]' * [1; x]
            variable u(m, 1)             % u_i = ||x - a_i||^2
            variable v(m, 1)             % v_i >= 1/u_i（通过 Schur 补）
            minimize(sum(u ./ d2 + d2 .* v))   % LSRE 目标函数
            subject to
                for ii = 1:m
                    % u_i = [a_i; -1]' * Z * [a_i; -1] = ||x - a_i||^2
                    u(ii) == [aUse(:, ii); -1].' * Z * [aUse(:, ii); -1];
                    % Schur 补：[v_i, 1; 1, u_i] >= 0 <=> v_i >= 1/u_i
                    [v(ii), 1; 1, u(ii)] >= 0;
                end
                Z(1:2, 1:2) == eye(2);   % 左上角为单位矩阵
                Z >= 0;                    % 半定约束
        cvx_end
        statusLocal = cvx_status;
        cvxOptval = cvx_optval;
        if exist('Z', 'var') && all(isfinite(Z(:)))
            z13 = Z(1:2, 3);   % 从嵌入矩阵提取位置
        end
    catch ME
        statusLocal = ['cvx_error:' ME.identifier];
    end

    acceptInacc = cfg.cvx.accept_inaccurate;
    isSolved = strcmpi(statusLocal, 'Solved') || ...
               (acceptInacc && strcmpi(statusLocal, 'Inaccurate/Solved'));
    if isSolved && all(isfinite(z13))
        sol.target_pos_est(:, tIdx) = z13;
        sol.valid(tIdx) = true;
    end
    sol.target_status{tIdx} = statusLocal;
    sol.target_runtime_sec(tIdx) = toc(tTic);
    sol.cvx_status{tIdx} = statusLocal;
end

sol.runtime_sec = toc(totalTic);
sol.status = make_overall_status(sol);
end

function sol = init_sol(n)
sol = struct();
sol.method = 'noncoop_lsre_sdp';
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
