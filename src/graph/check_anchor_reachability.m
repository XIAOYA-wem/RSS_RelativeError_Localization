function [reachableMask, allReachable] = check_anchor_reachability(nTargets, edges_at, edges_tt)
%CHECK_ANCHOR_REACHABILITY 检查每个目标节点是否可通过 AT+TT 路径到达锚节点。
%
%   使用 BFS 从直接连接锚节点的目标出发，沿 TT 边传播可达性。
%
%   输入：
%     nTargets  — 目标节点数量
%     edges_at  — n_at x 2 矩阵 [target_id, anchor_id]
%     edges_tt  — n_tt x 2 矩阵 [target_i, target_j]（i < j）
%
%   输出：
%     reachableMask — 1 x nTargets 逻辑向量，true 表示可达锚节点
%     allReachable  — 标量，true 表示所有目标都可达

reachableMask = false(1, nTargets);

% 直接连接锚节点的目标
if ~isempty(edges_at)
    directTargets = unique(edges_at(:, 1));
    directTargets = directTargets(directTargets >= 1 & directTargets <= nTargets);
    reachableMask(directTargets) = true;
end

% 构建 TT 邻接表
adj = build_adjacency_from_edges(nTargets, edges_tt);

% BFS 传播
queue = find(reachableMask);
head = 1;
while head <= numel(queue)
    u = queue(head);
    head = head + 1;
    neighbors = find(adj(u, :));
    for v = neighbors
        if ~reachableMask(v)
            reachableMask(v) = true;
            queue(end + 1) = v; %#ok<AGROW>
        end
    end
end

allReachable = all(reachableMask);
end
