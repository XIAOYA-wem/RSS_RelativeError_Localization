function test_layout_generation()
%TEST_LAYOUT_GENERATION 锚节点和目标节点布局生成的单元测试。
%
%   测试所有布局策略是否能正确生成指定数量的节点，
%   并验证节点位置是否在区域内。

cfg = cfg_formal();
cfg = normalize_cfg(cfg);

%% 测试锚节点布局
layouts = {'boundary_uniform', 'random_uniform', 'circle', 'clustered', 'grid'};
for i = 1:numel(layouts)
    cfg.anchor_layout = layouts{i};
    pos = generate_anchor_positions(cfg);
    assert(size(pos, 1) == 2, '锚节点位置必须是 2D');
    assert(size(pos, 2) == cfg.n_anchors, '锚节点数量不匹配：%s', layouts{i});
    % 所有锚节点必须在区域范围内
    assert(all(pos(1,:) >= cfg.area(1,1) & pos(1,:) <= cfg.area(1,2)), ...
        '锚节点超出 x 范围：%s', layouts{i});
    assert(all(pos(2,:) >= cfg.area(2,1) & pos(2,:) <= cfg.area(2,2)), ...
        '锚节点超出 y 范围：%s', layouts{i});
    fprintf('  锚节点布局 %-20s: OK\n', layouts{i});
end

%% 测试目标节点布局
tgtLayouts = {'random_uniform', 'clustered', 'edge_biased', 'outside_anchor_hull'};
for i = 1:numel(tgtLayouts)
    cfg.target_layout = tgtLayouts{i};
    cfg.anchor_layout = 'boundary_uniform';
    net = generate_network(cfg);
    pos = net.target_pos_true;
    assert(size(pos, 1) == 2, '目标节点位置必须是 2D');
    assert(size(pos, 2) == cfg.n_targets, '目标节点数量不匹配：%s', tgtLayouts{i});
    fprintf('  目标节点布局 %-25s: OK\n', tgtLayouts{i});
end

%% 测试完整网络生成
net = generate_network(cfg);
assert(isstruct(net), 'generate_network 必须返回结构体');
assert(isfield(net, 'anchor_pos'), 'net 必须包含 anchor_pos 字段');
assert(isfield(net, 'target_pos_true'), 'net 必须包含 target_pos_true 字段');
assert(isfield(net, 'n_anchors'), 'net 必须包含 n_anchors 字段');
assert(isfield(net, 'n_targets'), 'net 必须包含 n_targets 字段');

fprintf('test_layout_generation passed.\n');
end
