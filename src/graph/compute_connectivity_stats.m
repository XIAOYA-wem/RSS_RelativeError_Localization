function stats = compute_connectivity_stats(nTargets, edges_at, edges_tt)
%COMPUTE_CONNECTIVITY_STATS 计算图连通性统计信息。
%
%   输入：
%     nTargets  — 目标节点数量
%     edges_at  — n_at x 2 矩阵 [target_id, anchor_id]
%     edges_tt  — n_tt x 2 矩阵 [target_i, target_j]（i < j）
%
%   输出：
%     stats — 结构体，包含：
%       .n_at_edges             — AT 边数量
%       .n_tt_edges             — TT 边数量
%       .isolated_target_count  — 孤立目标数量（无任何边）
%       .anchor_reachable_count — 可达锚节点的目标数量
%       .anchor_reachable_rate  — 锚可达率
%       .graph_connected        — 图是否全连通
%       .avg_target_degree      — 平均目标度数
%       .graph_failure_reason   — 失败原因描述

stats = struct();
stats.n_at_edges = size(edges_at, 1);
stats.n_tt_edges = size(edges_tt, 1);

%% AT 度数
degAt = zeros(1, nTargets);
if ~isempty(edges_at)
    for k = 1:size(edges_at, 1)
        t = edges_at(k, 1);
        if t >= 1 && t <= nTargets, degAt(t) = degAt(t) + 1; end
    end
end

%% TT 度数
degTt = zeros(1, nTargets);
if ~isempty(edges_tt)
    for k = 1:size(edges_tt, 1)
        i = edges_tt(k, 1); j = edges_tt(k, 2);
        if i >= 1 && i <= nTargets, degTt(i) = degTt(i) + 1; end
        if j >= 1 && j <= nTargets, degTt(j) = degTt(j) + 1; end
    end
end

degTotal = degAt + degTt;
stats.avg_target_degree = mean(degTotal);

%% 孤立目标
isolatedMask = (degTotal == 0);
stats.isolated_target_count = sum(isolatedMask);

%% 锚可达性
[reachableMask, allReachable] = check_anchor_reachability(nTargets, edges_at, edges_tt);
stats.anchor_reachable_count = sum(reachableMask);
stats.anchor_reachable_rate = stats.anchor_reachable_count / max(nTargets, 1);

%% 图连通性判断
if nTargets == 0
    stats.graph_connected = true;
    stats.graph_failure_reason = '';
elseif stats.isolated_target_count > 0
    stats.graph_connected = false;
    stats.graph_failure_reason = sprintf('%d 个目标完全孤立（无任何边）', stats.isolated_target_count);
elseif ~allReachable
    unreachableCount = nTargets - stats.anchor_reachable_count;
    stats.graph_connected = false;
    stats.graph_failure_reason = sprintf('%d 个目标不可达锚节点（缺少 AT 路径或 TT 桥接）', unreachableCount);
elseif stats.n_at_edges == 0
    stats.graph_connected = false;
    stats.graph_failure_reason = '无 AT 边，无法定位';
else
    stats.graph_connected = true;
    stats.graph_failure_reason = '';
end
end
