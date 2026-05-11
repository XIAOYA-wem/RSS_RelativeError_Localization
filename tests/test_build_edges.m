function test_build_edges()
%TEST_BUILD_EDGES 边构建函数测试。
%
%   测试内容：
%     1. full graph 下 AT/TT 边数量正确
%     2. range graph 下距离约束正确
%     3. AT 边列顺序：[target_id, anchor_id]
%     4. TT 边 i < j
%     5. 无重复边
%     6. 无 self-loop

%% ========== 测试 1：full graph ==========
cfg_f = cfg_smoke();
cfg_f.graph.mode = 'full';

net = generate_network(cfg_f);
edges = build_edges(net, cfg_f);

nT = cfg_f.n_targets;
nA = cfg_f.n_anchors;

% AT 边数量 = n_targets * n_anchors
assert(edges.n_at == nT * nA, ...
    sprintf('full graph AT 边数应为 %d，实际 %d', nT * nA, edges.n_at));

% TT 边数量 = n_targets * (n_targets - 1) / 2
expectedTt = nT * (nT - 1) / 2;
assert(edges.n_tt == expectedTt, ...
    sprintf('full graph TT 边数应为 %d，实际 %d', expectedTt, edges.n_tt));

% AT 列顺序：第一列 target_id，第二列 anchor_id
assert(all(edges.at(:, 1) >= 1 & edges.at(:, 1) <= nT), 'AT 第一列必须是 target_id');
assert(all(edges.at(:, 2) >= 1 & edges.at(:, 2) <= nA), 'AT 第二列必须是 anchor_id');

% TT i < j
assert(all(edges.tt(:, 1) < edges.tt(:, 2)), 'TT 边必须满足 i < j');

% 无重复 TT 边
if size(edges.tt, 1) > 1
    ttRows = sortrows(edges.tt);
    dups = all(diff(ttRows, 1, 1) == 0, 2);
    assert(~any(dups), 'TT 边不允许重复');
end

% 无 self-loop
assert(~any(edges.tt(:, 1) == edges.tt(:, 2)), 'TT 边不允许 self-loop');

fprintf('  [PASS] full graph\n');

%% ========== 测试 2：range graph ==========
cfg_r = cfg_smoke();
cfg_r.graph.mode = 'range';
cfg_r.graph.comm_range_at = 5;   % 小范围，减少边数
cfg_r.graph.comm_range_tt = 5;

net_r = generate_network(cfg_r);
edges_r = build_edges(net_r, cfg_r);

% AT 距离约束
if edges_r.n_at > 0
    for k = 1:edges_r.n_at
        tIdx = edges_r.at(k, 1);
        aIdx = edges_r.at(k, 2);
        d = norm(net_r.target_pos_true(:, tIdx) - net_r.anchor_pos(:, aIdx));
        assert(d <= cfg_r.graph.comm_range_at + 1e-6, ...
            sprintf('AT 边 %d 距离 %g 超出范围 %g', k, d, cfg_r.graph.comm_range_at));
    end
end

% TT 距离约束
if edges_r.n_tt > 0
    for k = 1:edges_r.n_tt
        iIdx = edges_r.tt(k, 1);
        jIdx = edges_r.tt(k, 2);
        d = norm(net_r.target_pos_true(:, iIdx) - net_r.target_pos_true(:, jIdx));
        assert(d <= cfg_r.graph.comm_range_tt + 1e-6, ...
            sprintf('TT 边 %d 距离 %g 超出范围 %g', k, d, cfg_r.graph.comm_range_tt));
    end
end

% TT i < j
if edges_r.n_tt > 0
    assert(all(edges_r.tt(:, 1) < edges_r.tt(:, 2)), 'range graph TT 边必须满足 i < j');
end

fprintf('  [PASS] range graph\n');

%% ========== 测试 3：连通性字段存在 ==========
assert(isfield(edges, 'connectivity'), 'edges 必须包含 connectivity 字段');
assert(isfield(edges.connectivity, 'deg_at'), 'connectivity 必须包含 deg_at');
assert(isfield(edges.connectivity, 'deg_tt'), 'connectivity 必须包含 deg_tt');
assert(isfield(edges.connectivity, 'isolated_target_mask'), 'connectivity 必须包含 isolated_target_mask');
assert(isfield(edges.connectivity, 'anchor_reachable'), 'connectivity 必须包含 anchor_reachable');

fprintf('  [PASS] connectivity fields\n');

fprintf('PASS: build_edges test passed\n');
end
