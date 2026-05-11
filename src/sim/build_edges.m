function edges = build_edges(net, cfg)
%BUILD_EDGES 构建通信边 — 根据图配置生成 AT 边和 TT 边集合。
%
%   AT 边（Anchor-Target）：锚节点与目标节点之间的测量链路
%     - 非协作定位的核心输入
%     - 每条边对应一个 RSS 测量值
%
%   TT 边（Target-Target）：目标节点之间的协作链路
%     - 协作定位的额外信息来源
%     - 通过目标节点间的相对距离约束提高定位精度
%
%   输入：
%     net — 网络结构体（来自 generate_network）
%     cfg — 配置结构体（需包含 graph.mode, graph.comm_range_at/tt）
%
%   输出：
%     edges — 边集合结构体，包含：
%       .at       — n_at x 2 矩阵，每行 [target_id, anchor_id]
%       .tt       — n_tt x 2 矩阵，每行 [target_i, target_j]（i < j）
%       .n_at     — AT 边数量
%       .n_tt     — TT 边数量
%       .mode     — 图构建模式（'full' 或 'range'）
%       .connectivity — 连通性统计（度数、孤立节点、锚可达性）
%
%   用法：edges = build_edges(net, cfg);

%% 参数默认值
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_formal();
end
cfg = normalize_cfg(cfg);

anchorPos = net.anchor_pos;
targetPos = net.target_pos_true;
nAnchors = size(anchorPos, 2);
nTargets = size(targetPos, 2);

graphMode = cfg.graph.mode;
commRangeAt = cfg.graph.comm_range_at;   % AT 通信范围（m）
commRangeTt = cfg.graph.comm_range_tt;   % TT 通信范围（m）

%% ========== AT 边（锚-目标） ==========
% 'full' 模式或非协作全连接模式：所有锚-目标对都有边
% 'range' 模式：仅在通信范围内的锚-目标对有边
if strcmp(graphMode, 'full') || (isfield(cfg.graph, 'full_connect_noncoop') && cfg.graph.full_connect_noncoop)
    atMask = true(nTargets, nAnchors);   % 全连接
else
    atDist = pdist2(targetPos', anchorPos');   % nTargets x nAnchors 距离矩阵
    atMask = atDist <= commRangeAt;            % 在通信范围内
end
[atTargetIdx, atAnchorIdx] = find(atMask);
edgeAtIdx = [atTargetIdx, atAnchorIdx];   % n_at x 2

%% ========== TT 边（目标-目标） ==========
% 仅在 nTargets > 1 时构建
% 使用 triu 确保每对目标只出现一次（i < j）
ttMask = false(nTargets, nTargets);
if nTargets > 1
    if strcmp(graphMode, 'full')
        ttMask = triu(true(nTargets), 1);   % 全连接（上三角）
    else
        ttDist = pdist2(targetPos', targetPos');   % nTargets x nTargets 距离矩阵
        ttMask = triu(ttDist <= commRangeTt, 1);   % 在通信范围内的上三角
    end
end
[ti, tj] = find(ttMask);
edgeTtIdx = [ti, tj];   % n_tt x 2

%% ========== 连通性统计 ==========
% AT 度数：每个目标节点连接了多少个锚节点
degAt = zeros(1, nTargets);
if ~isempty(edgeAtIdx)
    degAt = accumarray(edgeAtIdx(:, 1), 1, [nTargets, 1], @sum, 0).';
end

% TT 度数：标节点连接了多少个其他目标节点
degTt = zeros(1, nTargets);
if ~isempty(edgeTtIdx)
    degTt = accumarray([edgeTtIdx(:, 1); edgeTtIdx(:, 2)], 1, [nTargets, 1], @sum, 0).';
end

% 总度数和孤立节点检测
degTotal = degAt + degTt;
isolatedMask = (degTotal == 0);   % 孤立节点：没有任何边连接

%% ========== 锚可达性分析（BFS 广度优先搜索） ==========
% 通过 AT + TT 图的 BFS 判断每个目标节点是否能间接到达锚节点
% 直接连接锚的节点 → 通过 TT 边传递 → 间接可达锚
anchorReachable = false(1, nTargets);
if ~isempty(edgeAtIdx)
    anchorReachable(edgeAtIdx(:, 1)) = true;   % 直接连接锚的节点
end
if ~isempty(edgeTtIdx)
    % 构建邻接矩阵
    adj = false(nTargets, nTargets);
    for k = 1:size(edgeTtIdx, 1)
        adj(edgeTtIdx(k, 1), edgeTtIdx(k, 2)) = true;
        adj(edgeTtIdx(k, 2), edgeTtIdx(k, 1)) = true;
    end
    % BFS：从已可达锚的节点出发，沿 TT 边传播
    queue = find(anchorReachable);
    head = 1;
    while head <= numel(queue)
        u = queue(head);
        head = head + 1;
        nei = find(adj(u, :));
        for v = nei
            if ~anchorReachable(v)
                anchorReachable(v) = true;
                queue(end + 1) = v; %#ok<AGROW>
            end
        end
    end
end

%% ========== 输出结构体 ==========
edges = struct();
edges.at = edgeAtIdx;           % AT 边索引
edges.tt = edgeTtIdx;           % TT 边索引
edges.n_at = size(edgeAtIdx, 1);
edges.n_tt = size(edgeTtIdx, 1);
edges.mode = graphMode;
edges.comm_range_at = commRangeAt;
edges.comm_range_tt = commRangeTt;

% 连通性详细信息
edges.connectivity = struct();
edges.connectivity.deg_at = degAt;                          % 每个目标的 AT 度数
edges.connectivity.deg_tt = degTt;                          % 每个目标的 TT 度数
edges.connectivity.deg_total = degTotal;                    % 每个目标的总度数
edges.connectivity.isolated_target_mask = isolatedMask;     % 孤立目标节点掩码
edges.connectivity.has_isolated_target = any(isolatedMask); % 是否存在孤立节点
edges.connectivity.anchor_reachable = anchorReachable;      % 每个目标是否可达锚
edges.connectivity.all_anchor_reachable = all(anchorReachable); % 所有目标是否都可达锚
edges.connectivity.at_edge_count = edges.n_at;
edges.connectivity.tt_edge_count = edges.n_tt;

%% 向后兼容别名
edges.edge_at_idx = edgeAtIdx;
edges.edge_tt_idx = edgeTtIdx;
edges.n_targets = nTargets;
edges.n_anchors = nAnchors;
edges.n_edges_at = edges.n_at;
edges.n_edges_tt = edges.n_tt;
edges.deg_at = degAt;
edges.deg_tt = degTt;
edges.deg_total = degTotal;
edges.isolated_target_mask = isolatedMask;
edges.has_isolated_target = any(isolatedMask);
edges.meta = struct();
edges.meta.name = 'edges';
edges.meta.tt_mode = graphMode;
edges.meta.at_range = commRangeAt;
edges.meta.tt_range = commRangeTt;
end
