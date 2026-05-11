function sol = solve_coop_tomic_sdp(net, meas, cfg)
%SOLVE_COOP_TOMIC_SDP Tomic 2015 协作 SDP 基线方法。
%
%   算法原理：
%     将非协作 LS 目标函数扩展为包含 TT 边的联合目标，
%     然后应用 SDR（半定松弛）将非凸问题转化为 SDP。
%     所有目标在一个 SDP 中联合求解。
%
%   SDP 建模：
%     变量：Z(2+N, 2+N) 对称, s_at(eAt,1), s_tt(eTt,1)
%     目标：min sum(s_at) + sum(s_tt)
%     约束：AT/TT 边的线性化距离约束
%           Z(1:2, 1:2) = I, Z >= 0
%     解提取：target_pos_est = Z(1:2, 3:end)
%
%   手动检查标记：协作线性化 SDP 形式未与 Tomic 2015 论文的
%   协作部分逐字验证。
%
%   来源：Tomic et al., 2015 协作扩展。
%
%   输入/输出：同 solve_noncoop_lls

if nargin < 3 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

nTargets = infer_n_targets(net, meas);
sol = init_sol(nTargets);

if ~isstruct(net) || ~isfield(net, 'anchor_pos')
    sol.status = 'invalid_input:missing_net_anchor_pos';
    return;
end

P0 = cfg.model.P0; beta_val = cfg.model.beta; d0 = cfg.model.d0;

%% 提取 AT 和 TT 边数据
[atIdx, atRss] = extract_at_edges(meas, net);
[ttIdx, ttRss] = extract_tt_edges(meas, nTargets);

if nTargets <= 0, sol.status = 'invalid_input:empty_targets'; return; end
if ~cvx_check(), sol.status = 'cvx_unavailable'; return; end

%% 距离逆变换
dTildeAt = d0 * 10 .^ ((P0 - atRss) ./ (10 * beta_val));
dTildeTt = zeros(0, 1);
if ~isempty(ttRss)
    dTildeTt = d0 * 10 .^ ((P0 - ttRss) ./ (10 * beta_val));
end

eAt = size(atIdx, 1);
eTt = size(ttIdx, 1);
if eAt == 0, sol.status = 'graph_not_anchor_reachable'; return; end

cvx_solver(cfg.cvx.solver);
tic;
statusLocal = 'cvx_not_run';

try
    %% 联合 SDP 求解
    cvx_begin sdp quiet
        variable Z(2 + nTargets, 2 + nTargets) symmetric   % 位置嵌入矩阵
        variable s_at(eAt, 1)                               % AT 松弛变量
        variable s_tt(max(eTt, 1), 1)                       % TT 松弛变量

        obj = sum(s_at);
        if eTt > 0, obj = obj + sum(s_tt(1:eTt)); end
        minimize(obj)

        subject to
            s_at >= 0;
            if eTt > 0, s_tt(1:eTt) >= 0; end

            %% AT 边约束（线性化）
            % ||x_t - a_i||^2 <= (d_tilde + s)^2 线性化为 u_k <= d^2 + 2*d*s
            for k = 1:eAt
                tI = atIdx(k, 1); aI = atIdx(k, 2);
                ei = zeros(nTargets, 1); ei(tI) = 1;
                q = [net.anchor_pos(:, aI); -ei];
                u_k = q' * Z * q;
                u_k <= dTildeAt(k)^2 + 2*dTildeAt(k)*s_at(k);
            end

            %% TT 边约束（线性化）
            for k = 1:eTt
                ii = ttIdx(k, 1); jj = ttIdx(k, 2);
                ei = zeros(nTargets, 1); ei(ii) = 1;
                ej = zeros(nTargets, 1); ej(jj) = 1;
                q = [zeros(2, 1); ei - ej];
                u_k = q' * Z * q;
                u_k <= dTildeTt(k)^2 + 2*dTildeTt(k)*s_tt(k);
            end

            %% 位置嵌入约束
            Z(1:2, 1:2) == eye(2);
            Z >= 0;
    cvx_end
    statusLocal = cvx_status;
catch ME
    statusLocal = ['cvx_error:' ME.identifier];
end
sol.runtime_sec = toc;

acceptInacc = cfg.cvx.accept_inaccurate;
isSolved = strcmpi(statusLocal, 'Solved') || ...
           (acceptInacc && strcmpi(statusLocal, 'Inaccurate/Solved'));

if isSolved && exist('Z', 'var') && all(isfinite(Z(:)))
    sol.target_pos_est = Z(1:2, 3:end);   % 从嵌入矩阵提取位置
    sol.valid = true(1, nTargets);
    sol.status = 'ok_all_targets_valid';
else
    sol.status = statusLocal;
    sol.fail_reason = statusLocal;
end
sol.cvx_status = repmat({statusLocal}, 1, nTargets);
sol.target_status = repmat({sol.status}, 1, nTargets);
sol.target_runtime_sec = repmat(sol.runtime_sec, 1, nTargets);
end

%% ========== 辅助函数 ==========

function n = infer_n_targets(net, meas)
n = 0;
if isfield(meas, 'rss_at') && ~isempty(meas.rss_at), n = size(meas.rss_at, 1);
elseif isfield(meas, 'rss') && ~isempty(meas.rss), n = size(meas.rss, 1);
elseif isfield(net, 'target_pos_true'), n = size(net.target_pos_true, 2);
end
end

function sol = init_sol(n)
sol = struct();
sol.method = 'coop_tomic_sdp';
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

function [atIdx, atRss] = extract_at_edges(meas, net)
nAnchors = size(net.anchor_pos, 2);
if isfield(meas, 'edge_at_idx') && ~isempty(meas.edge_at_idx)
    rawIdx = round(meas.edge_at_idx);
    rssMat = meas.rss_at;
    valid = rawIdx(:, 1) >= 1 & rawIdx(:, 1) <= size(rssMat, 1) & ...
            rawIdx(:, 2) >= 1 & rawIdx(:, 2) <= nAnchors;
    rawIdx = rawIdx(valid, :);
    lin = sub2ind(size(rssMat), rawIdx(:, 1), rawIdx(:, 2));
    rssVals = rssMat(lin);
    fm = isfinite(rssVals);
    atIdx = rawIdx(fm, :); atRss = rssVals(fm);
else
    atIdx = zeros(0, 2); atRss = zeros(0, 1);
end
end

function [ttIdx, ttRss] = extract_tt_edges(meas, nTargets)
if isfield(meas, 'edge_tt_idx') && ~isempty(meas.edge_tt_idx)
    rawIdx = round(meas.edge_tt_idx);
    rssMat = meas.rss_tt;
    valid = rawIdx(:, 1) >= 1 & rawIdx(:, 1) <= nTargets & ...
            rawIdx(:, 2) >= 1 & rawIdx(:, 2) <= nTargets & ...
            rawIdx(:, 1) < rawIdx(:, 2);
    rawIdx = rawIdx(valid, :);
    rssVals = zeros(size(rawIdx, 1), 1);
    for k = 1:size(rawIdx, 1)
        v = rssMat(rawIdx(k,1), rawIdx(k,2));
        if ~isfinite(v), v = rssMat(rawIdx(k,2), rawIdx(k,1)); end
        rssVals(k) = v;
    end
    fm = isfinite(rssVals);
    ttIdx = rawIdx(fm, :); ttRss = rssVals(fm);
else
    ttIdx = zeros(0, 2); ttRss = zeros(0, 1);
end
end
