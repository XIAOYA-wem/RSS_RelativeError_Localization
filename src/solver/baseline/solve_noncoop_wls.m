function sol = solve_noncoop_wls(net, meas, cfg)
%SOLVE_NONCOOP_WLS 非协作加权最小二乘（WLS）定位求解器。
%
%   算法原理：
%     与 LLS 相同的锚节点差分线性化，但引入距离加权：
%     w_i = 1 / max(d_tilde_i^2, eps)
%     距离越远（噪声越大）的锚节点权重越低，减少噪声影响。
%
%   加权最小二乘解：x = (A'WA)^{-1} A'Wb
%
%   与 LLS 的区别：加权机制降低了远距离噪声锚的影响。
%   局限性：权重选择是启发式的；仍使用距离平方误差。
%
%   来源：RSS 定位的标准 WLS 方法。
%   适用场景：非协作、2D、已知 P0/beta/d0。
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

sol = init_sol('noncoop_wls', nTargets);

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

    aValid = anchorPos(:, validMask);
    rssValid = rssRow(validMask);
    d = d0 * 10 .^ ((P0 - rssValid) ./ (10 * beta));   % 距离估计

    % WLS：以第1个锚为参考，线性化
    aRefV = aValid(:, 1);
    AV = 2 * (aValid(:, 2:end) - aRefV).';
    bV = (d(1) .^ 2 - d(2:end) .^ 2) + ...
         (sum(aValid(:, 2:end) .^ 2, 1).' - sum(aRefV .^ 2));

    % 权重：w_i = 1 / max(d_i^2, eps)
    % 距离越远，噪声越大，权重越低
    m = size(AV, 1);
    w = zeros(m, 1);
    for k = 1:m
        idx = k + 1;   % 原始锚索引（参考锚为1）
        w(k) = 1 / max(d(idx) .^ 2, 1e-6);
    end
    W = diag(w);

    % 加权最小二乘：x = (A'WA)^{-1} A'Wb
    xHat = (AV' * W * AV) \ (AV' * W * bV);
    if all(isfinite(xHat))
        sol.target_pos_est(:, i) = xHat;
        sol.valid(i) = true;
        sol.target_status{i} = 'ok';
    else
        sol.target_status{i} = 'singular_system';
    end
    sol.target_runtime_sec(i) = toc(tTic);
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
