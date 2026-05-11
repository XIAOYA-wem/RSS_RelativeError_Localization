function test_edges()
%TEST_EDGES 边构建功能的单元测试。
%
%   测试不同图模式下的边构建：
%     1. range 模式（大范围）— 应产生较多边
%     2. range 模式（小范围）— 应产生较少边
%     3. full 模式 — 应产生所有可能的 AT 和 TT 边
%     4. 向后兼容性字段检查

cfg = cfg_smoke();
cfg = normalize_cfg(cfg);
rng(cfg.seed, 'twister');
net = generate_network(cfg);

%% 测试 range 模式（大范围，确保连通性）
cfg.graph.mode = 'range';
cfg.graph.comm_range_at = 100;  % 大范围以确保连通
cfg.graph.comm_range_tt = 100;
edges = build_edges(net, cfg);
assert(edges.n_at > 0, '必须有 AT 边');
assert(isfield(edges, 'connectivity'), '必须有 connectivity 字段');
assert(isfield(edges.connectivity, 'anchor_reachable'), '必须有 anchor_reachable 字段');
fprintf('  range 模式（大范围）：%d AT, %d TT 边\n', edges.n_at, edges.n_tt);

%% 测试小范围（应产生较少边）
cfg.graph.comm_range_at = 5;
cfg.graph.comm_range_tt = 5;
edges2 = build_edges(net, cfg);
assert(edges2.n_at <= edges.n_at, '小范围应产生更少的 AT 边');
fprintf('  range 模式（小范围）：%d AT, %d TT 边\n', edges2.n_at, edges2.n_tt);

%% 测试 full 模式（全连接）
cfg.graph.mode = 'full';
edges3 = build_edges(net, cfg);
nTargets = size(net.target_pos_true, 2);
nAnchors = size(net.anchor_pos, 2);
expectedAt = nTargets * nAnchors;
expectedTt = nTargets * (nTargets - 1) / 2;
assert(edges3.n_at == expectedAt, 'full 模式必须包含所有 AT 边');
assert(edges3.n_tt == expectedTt, 'full 模式必须包含所有 TT 边');
fprintf('  full 模式：%d AT, %d TT 边（预期 %d, %d）\n', ...
    edges3.n_at, edges3.n_tt, expectedAt, expectedTt);

%% 测试向后兼容性字段
assert(isfield(edges, 'edge_at_idx'), '必须有 edge_at_idx 别名');
assert(isfield(edges, 'edge_tt_idx'), '必须有 edge_tt_idx 别名');
assert(isfield(edges, 'n_edges_at'), '必须有 n_edges_at 别名');
assert(isfield(edges, 'n_edges_tt'), '必须有 n_edges_tt 别名');

fprintf('test_edges passed.\n');
end
