function test_graph_connectivity()
%TEST_GRAPH_CONNECTIVITY 图连通性模块测试。
%
%   测试三个场景：
%     1. full connected graph — 全部可达
%     2. partially disconnected graph — 部分不可达
%     3. isolated target graph — 孤立目标

%% ========== 场景 1：full connected graph ==========
nT = 4; nA = 3;
edges_at_full = [];   % 全连接 AT
for t = 1:nT
    for a = 1:nA
        edges_at_full(end+1, :) = [t, a]; %#ok<AGROW>
    end
end
edges_tt_full = [];   % 全连接 TT
for i = 1:nT
    for j = i+1:nT
        edges_tt_full(end+1, :) = [i, j]; %#ok<AGROW>
    end
end

stats1 = compute_connectivity_stats(nT, edges_at_full, edges_tt_full);
assert(stats1.graph_connected, 'full graph 应该连通');
assert(stats1.isolated_target_count == 0, 'full graph 不应有孤立目标');
assert(stats1.anchor_reachable_count == nT, 'full graph 所有目标应可达锚');
assert(stats1.anchor_reachable_rate == 1, 'full graph 可达率应为 1');
assert(isempty(stats1.graph_failure_reason), 'full graph 不应有失败原因');
fprintf('  [PASS] full connected graph\n');

%% ========== 场景 2：partially disconnected ==========
% 目标 1,2 连接锚，目标 3 通过 TT 连接目标 2，目标 4 完全断开
edges_at_partial = [1, 1; 2, 1];
edges_tt_partial = [2, 3];   % 目标 3 通过 TT 桥接

stats2 = compute_connectivity_stats(4, edges_at_partial, edges_tt_partial);
assert(~stats2.graph_connected, 'partial graph 不应连通');
assert(stats2.anchor_reachable_count == 3, 'partial graph 应有 3 个可达目标');
assert(stats2.isolated_target_count == 1, 'partial graph 应有 1 个孤立目标');
assert(~isempty(stats2.graph_failure_reason), 'partial graph 应有失败原因');
fprintf('  [PASS] partially disconnected graph\n');

%% ========== 场景 3：isolated target ==========
% 所有目标孤立：无边
edges_at_empty = zeros(0, 2);
edges_tt_empty = zeros(0, 2);

stats3 = compute_connectivity_stats(3, edges_at_empty, edges_tt_empty);
assert(~stats3.graph_connected, 'empty graph 不应连通');
assert(stats3.isolated_target_count == 3, 'empty graph 所有目标应孤立');
assert(stats3.anchor_reachable_count == 0, 'empty graph 无目标可达锚');
assert(stats3.anchor_reachable_rate == 0, 'empty graph 可达率应为 0');
assert(contains(stats3.graph_failure_reason, '孤立'), '失败原因应提及孤立');
fprintf('  [PASS] isolated target graph\n');

%% ========== 场景 4：TT 桥接成功 ==========
% 目标 1 直连锚，目标 2 通过 TT 连目标 1
edges_at_bridge = [1, 1];
edges_tt_bridge = [1, 2];

stats4 = compute_connectivity_stats(2, edges_at_bridge, edges_tt_bridge);
assert(stats4.graph_connected, 'bridge graph 应该连通');
assert(stats4.anchor_reachable_count == 2, 'bridge graph 两个目标都应可达');
fprintf('  [PASS] TT bridge graph\n');

fprintf('PASS: graph connectivity test passed\n');
end
