function sol = solve_coop_lsre_sdp(net, meas, cfg)
%SOLVE_COOP_LSRE_SDP 协作 LSRE-SDP 定位求解器（Wang 2019，论文核心贡献）。
%
%   算法原理：
%     将非协作 LSRE-SDP 扩展为联合定位，同时利用 AT 边和 TT 边。
%     所有目标在一个 SDP 中联合求解，通过目标间的相对距离约束
%     提高定位精度。
%
%   与非协作版本的区别：
%     - AT 边：锚-目标距离约束（同非协作）
%     - TT 边：目标-目标距离约束（新增）
%     - 嵌入矩阵 Z 从 3x3 扩展为 (2+N)x(2+N)
%
%   SDP 建模：
%     变量：Z(2+N, 2+N) 对称, u_at/v_at(eAt,1), u_tt/v_tt(eTt,1)
%     目标：min sum(u_at/d2_at + d2_at*v_at) + sum(u_tt/d2_tt + d2_tt*v_tt)
%     约束：AT/TT 边各自的 LSRE 约束
%           Z(1:2, 1:2) = I, Z >= 0
%     解提取：target_pos_est = Z(1:2, 3:end)
%
%   前置条件：图必须满足锚可达性（每个目标通过 AT+TT 路径可达至少一个锚）。
%
%   来源：Wang 2019。本项目的核心贡献方法。
%   适用场景：协作、2D、已知 P0/beta/d0。
%
%   输入/输出：同 solve_noncoop_lls

if nargin < 3 || ~isstruct(cfg)
    cfg = cfg_formal();
end
cfg = normalize_cfg(cfg);

nTargets = infer_n_targets(net, meas);
sol = init_sol(nTargets);

if ~isstruct(net) || ~isfield(net, 'anchor_pos')
    sol.status = 'invalid_input:missing_net_anchor_pos';
    return;
end
if size(net.anchor_pos, 1) ~= 2
    sol.status = 'invalid_input:anchor_pos_must_be_2xN';
    return;
end

%% 提取边数据
[atIdx, atRss] = extract_at_edges(meas, net);
[ttIdx, ttRss] = extract_tt_edges(meas, nTargets);

nAnchors = size(net.anchor_pos, 2);
if nTargets <= 0
    sol.status = 'invalid_input:empty_targets';
    return;
end

P0 = cfg.model.P0; beta = cfg.model.beta; d0 = cfg.model.d0;

%% 锚可达性检查（BFS）
% 每个目标必须通过 AT+TT 路径可达至少一个锚节点
[isReachable, ~] = check_anchor_reachable(nTargets, atIdx, ttIdx);
if ~isReachable
    sol.status = 'graph_not_anchor_reachable';
    sol.fail_reason = '至少一个目标不可达锚节点';
    return;
end

if ~cvx_check()
    sol.status = 'cvx_unavailable';
    return;
end

%% 距离逆变换
dTildeAt = d0 * 10 .^ ((P0 - atRss) ./ (10 * beta));
dTildeTt = d0 * 10 .^ ((P0 - ttRss) ./ (10 * beta));
if any(~isfinite(dTildeAt)) || any(dTildeAt <= 0) || ...
   (~isempty(dTildeTt) && (any(~isfinite(dTildeTt)) || any(dTildeTt <= 0)))
    sol.status = 'invalid_dtilde';
    return;
end

eAt = size(atIdx, 1);
eTt = size(ttIdx, 1);
if eAt == 0
    sol.status = 'graph_not_anchor_reachable';
    return;
end

d2At = dTildeAt .^ 2;   % AT 距离平方
d2Tt = dTildeTt .^ 2;   % TT 距离平方

cvx_solver(cfg.cvx.solver);
tic;
statusLocal = 'cvx_not_run';
try
    if eTt > 0
        %% 有 TT 边的完整协作 SDP
        cvx_begin sdp quiet
            variable Z(2 + nTargets, 2 + nTargets) symmetric
            variable u_at(eAt, 1)
            variable v_at(eAt, 1)
            variable u_tt(eTt, 1)
            variable v_tt(eTt, 1)

            % LSRE 目标函数：AT + TT
            minimize(sum(u_at ./ d2At + d2At .* v_at) + sum(u_tt ./ d2Tt + d2Tt .* v_tt))
            subject to
                %% AT 边约束
                for k = 1:eAt
                    tI = atIdx(k, 1);
                    aI = atIdx(k, 2);
                    qAt = [net.anchor_pos(:, aI); -unit_vec(nTargets, tI)];
                    u_at(k) == qAt.' * Z * qAt;
                    [v_at(k), 1; 1, u_at(k)] >= 0;
                end
                %% TT 边约束
                for k = 1:eTt
                    ii = ttIdx(k, 1);
                    jj = ttIdx(k, 2);
                    qTt = [zeros(2, 1); unit_vec(nTargets, ii) - unit_vec(nTargets, jj)];
                    u_tt(k) == qTt.' * Z * qTt;
                    [v_tt(k), 1; 1, u_tt(k)] >= 0;
                end
                Z(1:2, 1:2) == eye(2);
                Z >= 0;
        cvx_end
    else
        %% 无 TT 边时退化为非协作
        cvx_begin sdp quiet
            variable Z(2 + nTargets, 2 + nTargets) symmetric
            variable u_at(eAt, 1)
            variable v_at(eAt, 1)

            minimize(sum(u_at ./ d2At + d2At .* v_at))
            subject to
                for k = 1:eAt
                    tI = atIdx(k, 1);
                    aI = atIdx(k, 2);
                    qAt = [net.anchor_pos(:, aI); -unit_vec(nTargets, tI)];
                    u_at(k) == qAt.' * Z * qAt;
                    [v_at(k), 1; 1, u_at(k)] >= 0;
                end
                Z(1:2, 1:2) == eye(2);
                Z >= 0;
        cvx_end
    end
    statusLocal = cvx_status;
catch ME
    statusLocal = ['cvx_error:' ME.identifier];
end
sol.runtime_sec = toc;

acceptInacc = cfg.cvx.accept_inaccurate;
isSolved = strcmpi(statusLocal, 'Solved') || ...
           (acceptInacc && strcmpi(statusLocal, 'Inaccurate/Solved'));
if isSolved && exist('Z', 'var') && all(isfinite(Z(:)))
    sol.target_pos_est = Z(1:2, 3:end);   % 从嵌入矩阵提取所有目标位置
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

function nTargets = infer_n_targets(net, meas)
nTargets = 0;
if isstruct(meas) && isfield(meas, 'rss_at') && ~isempty(meas.rss_at)
    nTargets = size(meas.rss_at, 1);
elseif isstruct(meas) && isfield(meas, 'rss') && ~isempty(meas.rss)
    nTargets = size(meas.rss, 1);
elseif isstruct(net) && isfield(net, 'target_pos_true') && ~isempty(net.target_pos_true)
    nTargets = size(net.target_pos_true, 2);
end
end

function sol = init_sol(n)
sol = struct();
sol.method = 'coop_lsre_sdp';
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
%EXTRACT_AT_EDGES 提取 AT 边索引和 RSS 值
nAnchors = size(net.anchor_pos, 2);
nTargets = infer_n_targets(net, meas);

if isfield(meas, 'edge_at_idx') && ~isempty(meas.edge_at_idx)
    rawIdx = meas.edge_at_idx;
    if isfield(meas, 'rss_at') && numel(meas.rss_at) == nTargets * nAnchors
        rssMat = meas.rss_at;
    elseif isfield(meas, 'rss') && numel(meas.rss) == nTargets * nAnchors
        rssMat = meas.rss;
    else
        rssMat = meas.rss_at;
    end
    rawIdx = round(rawIdx);
    valid = rawIdx(:, 1) >= 1 & rawIdx(:, 1) <= nTargets & ...
            rawIdx(:, 2) >= 1 & rawIdx(:, 2) <= nAnchors;
    rawIdx = rawIdx(valid, :);
    if isempty(rawIdx)
        atIdx = zeros(0, 2); atRss = zeros(0, 1);
        return;
    end
    lin = sub2ind(size(rssMat), rawIdx(:, 1), rawIdx(:, 2));
    rssVals = rssMat(lin);
    finiteMask = isfinite(rssVals);
    atIdx = rawIdx(finiteMask, :);
    atRss = rssVals(finiteMask);
elseif isfield(meas, 'rss_at')
    rssMat = meas.rss_at;
    [ti, ai] = find(isfinite(rssMat));
    atIdx = [ti, ai];
    atRss = rssMat(sub2ind(size(rssMat), ti, ai));
else
    atIdx = zeros(0, 2); atRss = zeros(0, 1);
end
end

function [ttIdx, ttRss] = extract_tt_edges(meas, nTargets)
%EXTRACT_TT_EDGES 提取 TT 边索引和 RSS 值
if isfield(meas, 'edge_tt_idx') && ~isempty(meas.edge_tt_idx)
    rawIdx = round(meas.edge_tt_idx);
    valid = rawIdx(:, 1) >= 1 & rawIdx(:, 1) <= nTargets & ...
            rawIdx(:, 2) >= 1 & rawIdx(:, 2) <= nTargets & ...
            rawIdx(:, 1) < rawIdx(:, 2);
    rawIdx = rawIdx(valid, :);
    if isempty(rawIdx)
        ttIdx = zeros(0, 2); ttRss = zeros(0, 1);
        return;
    end
    if isfield(meas, 'rss_tt')
        rssMat = meas.rss_tt;
    else
        ttIdx = rawIdx; ttRss = zeros(size(rawIdx, 1), 1);
        return;
    end
    idxSorted = sort(rawIdx, 2);
    [idxUnique, ia] = unique(idxSorted, 'rows', 'stable'); %#ok<ASGLU>
    rssVals = nan(size(idxUnique, 1), 1);
    for k = 1:size(idxUnique, 1)
        ii = idxUnique(k, 1); jj = idxUnique(k, 2);
        v = rssMat(ii, jj);
        if ~isfinite(v), v = rssMat(jj, ii); end
        rssVals(k) = v;
    end
    finiteMask = isfinite(rssVals);
    ttIdx = idxUnique(finiteMask, :);
    ttRss = rssVals(finiteMask);
elseif isfield(meas, 'rss_tt')
    rssMat = meas.rss_tt;
    [ti, tj] = find(isfinite(rssMat) & triu(true(nTargets), 1));
    ttIdx = [ti, tj];
    ttRss = rssMat(sub2ind(size(rssMat), ti, tj));
else
    ttIdx = zeros(0, 2); ttRss = zeros(0, 1);
end
end

function [ok, reachableMask] = check_anchor_reachable(nTargets, atIdx, ttIdx)
%CHECK_ANCHOR_REACHABLE BFS 检查每个目标是否可达锚节点
adj = false(nTargets, nTargets);
for k = 1:size(ttIdx, 1)
    adj(ttIdx(k, 1), ttIdx(k, 2)) = true;
    adj(ttIdx(k, 2), ttIdx(k, 1)) = true;
end
seedMask = false(nTargets, 1);
if ~isempty(atIdx)
    seedMask(atIdx(:, 1)) = true;   % 直接连接锚的目标
end
reachableMask = seedMask;
queue = find(seedMask);
head = 1;
while head <= numel(queue)
    u = queue(head); head = head + 1;
    nei = find(adj(u, :)).';
    for vv = nei
        if ~reachableMask(vv)
            reachableMask(vv) = true;
            queue(end + 1, 1) = vv; %#ok<AGROW>
        end
    end
end
ok = all(reachableMask);
end

function e = unit_vec(n, idx)
%UNIT_VEC 单位向量：第 idx 个分量为 1，其余为 0
e = zeros(n, 1);
e(idx) = 1;
end
