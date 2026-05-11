function adj = build_adjacency_from_edges(nNodes, edges_tt)
%BUILD_ADJACENCY_FROM_EDGES 从 TT 边列表构建邻接矩阵。
%
%   输入：
%     nNodes    — 节点数量
%     edges_tt  — n_tt x 2 矩阵，每行 [node_i, node_j]（i < j）
%
%   输出：
%     adj — nNodes x nNodes 逻辑邻接矩阵（对称）

adj = false(nNodes, nNodes);
if isempty(edges_tt), return; end

for k = 1:size(edges_tt, 1)
    i = edges_tt(k, 1);
    j = edges_tt(k, 2);
    if i >= 1 && i <= nNodes && j >= 1 && j <= nNodes
        adj(i, j) = true;
        adj(j, i) = true;
    end
end
end
