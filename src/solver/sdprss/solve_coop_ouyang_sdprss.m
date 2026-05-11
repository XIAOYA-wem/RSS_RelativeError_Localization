function sol = solve_coop_ouyang_sdprss(net, meas, cfg)
%SOLVE_COOP_OUYANG_SDPRSS Ouyang 2010 协作 RSS-SDP 基线方法。
%
%   算法原理：
%     将非协作 Ouyang SDP 扩展为联合定位，同时利用 AT 边和 TT 边。
%     使用相同的 beta2_ouyang 变换处理 AT 和 TT 距离。
%     所有目标在一个 SDP 中联合求解。
%
%   SDP 建模：
%     变量：X(2+N, 2+N) 对称, t_at(eAt,1), t_tt(eTt,1)
%     目标：min sum(t_at) + sum(t_tt)
%     约束：AT 边和 TT 边各自的距离 Schur 补约束
%           X(1:2, 1:2) = I, X >= 0
%     解提取：target_pos_est = X(1:2, 3:end)
%
%   手动检查标记：协作扩展形式从非协作结构推导，未与 Ouyang 2010 论文
%   的协作部分逐字验证。
%
%   来源：Ouyang 2010 协作扩展。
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

P0 = cfg.model.P0; beta = cfg.model.beta; d0 = cfg.model.d0;
L0 = -P0; gamma = beta;

%% 提取 AT 和 TT 边数据
[atIdx, atRss] = extract_at_edges(meas, net);
[ttIdx, ttRss] = extract_tt_edges(meas, nTargets);

if nTargets <= 0
    sol.status = 'invalid_input:empty_targets';
    return;
end

if ~cvx_check()
    sol.status = 'cvx_unavailable';
    return;
end

%% 计算 Ouyang beta2 变换（距离平方估计）
beta2At = (d0 ^ 2) * 10 .^ ((-atRss - L0) ./ (5 * gamma));
beta2Tt = zeros(0, 1);
if ~isempty(ttRss)
    beta2Tt = (d0 ^ 2) * 10 .^ ((-ttRss - L0) ./ (5 * gamma));
end

eAt = size(atIdx, 1);
eTt = size(ttIdx, 1);
nAnchors = size(net.anchor_pos, 2);

if eAt == 0
    sol.status = 'graph_not_anchor_reachable';
    return;
end

cvx_solver(cfg.cvx.solver);
tic;
statusLocal = 'cvx_not_run';

try
    %% 联合 SDP 求解
    cvx_begin sdp quiet
        variable X(2 + nTargets, 2 + nTargets) symmetric   % 位置嵌入矩阵
        variable t_at(eAt, 1)                               % AT 松弛变量
        variable t_tt(max(eTt, 1), 1)                       % TT 松弛变量

        obj = sum(t_at);
        if eTt > 0
            obj = obj + sum(t_tt(1:eTt));
        end
        minimize(obj)

        subject to
            t_at >= 0;
            if eTt > 0, t_tt(1:eTt) >= 0; end

            %% AT 边约束：||x_t - a_i||^2 <= beta2 * t_at
            for k = 1:eAt
                tI = atIdx(k, 1);   % 目标索引
                aI = atIdx(k, 2);   % 锚索引
                ai = net.anchor_pos(:, aI);
                ei = zeros(nTargets, 1); ei(tI) = 1;
                q = [ai; -ei];   % 位置嵌入向量
                u_k = q' * X * q;
                u_k <= beta2At(k) * t_at(k);
                [u_k, sqrt(beta2At(k)); sqrt(beta2At(k)), t_at(k)] >= 0;
            end

            %% TT 边约束：||x_i - x_j||^2 <= beta2 * t_tt
            for k = 1:eTt
                ii = ttIdx(k, 1); jj = ttIdx(k, 2);
                ei = zeros(nTargets, 1); ei(ii) = 1;
                ej = zeros(nTargets, 1); ej(jj) = 1;
                q = [zeros(2, 1); ei - ej];   % 目标差向量
                u_k = q' * X * q;
                u_k <= beta2Tt(k) * t_tt(k);
                [u_k, sqrt(beta2Tt(k)); sqrt(beta2Tt(k)), t_tt(k)] >= 0;
            end

            %% 位置嵌入约束
            X(1:2, 1:2) == eye(2);   % 左上角为单位矩阵
            X >= 0;                    % 半定约束
    cvx_end
    statusLocal = cvx_status;
catch ME
    statusLocal = ['cvx_error:' ME.identifier];
end
sol.runtime_sec = toc;

acceptInacc = cfg.cvx.accept_inaccurate;
isSolved = strcmpi(statusLocal, 'Solved') || ...
           (acceptInacc && strcmpi(statusLocal, 'Inaccurate/Solved'));

if isSolved && exist('X', 'var') && all(isfinite(X(:)))
    sol.target_pos_est = X(1:2, 3:end);   % 从嵌入矩阵提取位置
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
%INFER_N_TARGETS 从 net/meas 推断目标数量
n = 0;
if isfield(meas, 'rss_at') && ~isempty(meas.rss_at), n = size(meas.rss_at, 1);
elseif isfield(meas, 'rss') && ~isempty(meas.rss), n = size(meas.rss, 1);
elseif isfield(net, 'target_pos_true'), n = size(net.target_pos_true, 2);
end
end

function sol = init_sol(n)
sol = struct();
sol.method = 'coop_ouyang_sdprss';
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
%EXTRACT_TT_EDGES 提取 TT 边索引和 RSS 值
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
