function sol = solve_noncoop_lls(net, meas, cfg)
%SOLVE_NONCOOP_LLS 非协作线性最小二乘（LLS）定位求解器。
%
%   算法原理：
%     对距离方程 d_i^2 = ||x - a_i||^2 进行锚节点差分线性化，
%     消去二次项 x^T*x，得到线性方程组 A*x = b，用最小二乘求解。
%
%   数学推导：
%     d_i^2 = ||x||^2 - 2*a_i^T*x + ||a_i||^2
%     d_1^2 - d_i^2 = 2*(a_i - a_1)^T*x + (||a_1||^2 - ||a_i||^2)
%     => A = 2*(a_2..a_m - a_1)^T, b = (d_1^2 - d_2..m^2) + (||a_2..m||^2 - ||a_1||^2)
%
%   与 LSRE-SDP 的区别：使用绝对距离平方误差，而非相对误差准则。
%   局限性：距离平方会放大噪声；需要至少 3 个锚节点。
%
%   来源：RSS 定位的经典线性化方法。
%   适用场景：非协作、2D、已知 P0/beta/d0。
%
%   输入：
%     net  — 网络结构体（含 anchor_pos）
%     meas — 测量结构体（含 rss 或 rss_at）
%     cfg  — 配置结构体
%
%   输出：
%     sol — 解结构体（含 target_pos_est, valid, status 等）
%
%   用法：sol = solve_noncoop_lls(net, meas, cfg);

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

sol = init_sol('noncoop_lls', nTargets);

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
if nAnchors < 3
    sol.status = 'insufficient_anchors';
    sol.target_status(:) = {'锚节点不足（< 3）'};
    return;
end

P0 = cfg.model.P0; beta = cfg.model.beta; d0 = cfg.model.d0;
aRef = anchorPos(:, 1);   % 参考锚节点（第1个）
A = 2 * (anchorPos(:, 2:end) - aRef).';
anchorNormTerm = sum(anchorPos(:, 2:end) .^ 2, 1).' - sum(aRef .^ 2);

%% 逐目标定位
totalTic = tic;
for i = 1:nTargets
    tTic = tic;
    rssRow = rss(i, :).';
    validMask = isfinite(rssRow) & all(isfinite(anchorPos), 1).';

    if nnz(validMask) < 3
        sol.target_status{i} = '有效锚节点不足（< 3）';
        sol.target_runtime_sec(i) = toc(tTic);
        continue;
    end

    % 距离逆变换：d = d0 * 10^((P0 - rss) / (10*beta))
    d = d0 * 10 .^ ((P0 - rssRow(validMask)) ./ (10 * beta));

    % 仅使用有效锚节点重构线性方程组
    aValid = anchorPos(:, validMask);
    aRefV = aValid(:, 1);   % 有效锚节点中的参考锚
    AV = 2 * (aValid(:, 2:end) - aRefV).';
    bV = (d(1) .^ 2 - d(2:end) .^ 2) + ...
         (sum(aValid(:, 2:end) .^ 2, 1).' - sum(aRefV .^ 2));

    % 最小二乘求解：x = A \ b
    xHat = AV \ bV;
    if all(isfinite(xHat))
        sol.target_pos_est(:, i) = xHat;
        sol.valid(i) = true;
        sol.target_status{i} = 'ok';
    else
        sol.target_status{i} = 'singular_system';   % 方程组奇异
    end
    sol.target_runtime_sec(i) = toc(tTic);
end

sol.runtime_sec = toc(totalTic);
sol.status = make_overall_status(sol);
end

function sol = init_sol(method, n)
%INIT_SOL 初始化解结构体
sol = struct();
sol.method = method;
sol.target_pos_est = nan(2, max(n, 0));
sol.valid = false(1, max(n, 0));
sol.status = 'uninitialized';
sol.runtime_sec = 0;
sol.target_status = repmat({''}, 1, max(n, 0));
sol.target_runtime_sec = zeros(1, max(n, 0));
sol.fail_reason = '';
sol.extra = struct();
end

function s = make_overall_status(sol)
%MAKE_OVERALL_STATUS 根据各目标状态生成总体状态
if all(sol.valid)
    s = 'ok_all_targets_valid';
elseif any(sol.valid)
    s = 'ok_partial_targets_valid';
else
    s = 'failed_all_targets_invalid';
end
end
