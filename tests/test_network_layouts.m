function test_network_layouts()
%TEST_NETWORK_LAYOUTS 节点部署布局测试。
%
%   测试内容：
%     1. 遍历所有支持的 anchor layouts
%     2. 遍历所有支持的 target layouts
%     3. 检查输出维度
%     4. 检查无 NaN/Inf
%     5. 检查普通布局位置在 cfg.area 内
%     6. 检查节点数量正确

cfg = cfg_smoke();
area = cfg.area;
nAnchors = cfg.n_anchors;
nTargets = cfg.n_targets;

%% 支持的 anchor layouts
anchorLayouts = {'boundary_uniform', 'random_uniform', 'circle', 'clustered', 'grid'};

for i = 1:numel(anchorLayouts)
    cfg_a = cfg;
    cfg_a.anchor_layout = anchorLayouts{i};
    pos = generate_anchor_positions(cfg_a);

    % 维度检查
    assert(size(pos, 1) == 2, sprintf('anchor %s: pos 维度必须为 2 x n', anchorLayouts{i}));
    assert(size(pos, 2) == nAnchors, sprintf('anchor %s: 锚节点数量不匹配', anchorLayouts{i}));

    % 无 NaN/Inf
    assert(all(isfinite(pos(:))), sprintf('anchor %s: 不应有 NaN/Inf', anchorLayouts{i}));

    % 在区域内（grid 和 circle 可能在边界上）
    if ~strcmp(anchorLayouts{i}, 'grid')
        assert(all(pos(1, :) >= area(1,1) - 1e-6 & pos(1, :) <= area(1,2) + 1e-6), ...
            sprintf('anchor %s: x 坐标超出区域', anchorLayouts{i}));
        assert(all(pos(2, :) >= area(2,1) - 1e-6 & pos(2, :) <= area(2,2) + 1e-6), ...
            sprintf('anchor %s: y 坐标超出区域', anchorLayouts{i}));
    end

    fprintf('  [PASS] anchor layout: %s\n', anchorLayouts{i});
end

%% 支持的 target layouts
targetLayouts = {'random_uniform', 'clustered', 'edge_biased', 'outside_anchor_hull'};

for i = 1:numel(targetLayouts)
    cfg_t = cfg;
    cfg_t.target_layout = targetLayouts{i};
    pos = generate_target_positions(cfg_t);

    % 维度检查
    assert(size(pos, 1) == 2, sprintf('target %s: pos 维度必须为 2 x n', targetLayouts{i}));
    assert(size(pos, 2) == nTargets, sprintf('target %s: 目标数量不匹配', targetLayouts{i}));

    % 无 NaN/Inf
    assert(all(isfinite(pos(:))), sprintf('target %s: 不应有 NaN/Inf', targetLayouts{i}));

    % 在区域内（outside_anchor_hull 可能非常靠近边界，但仍在内部）
    assert(all(pos(1, :) >= area(1,1) - 1e-6 & pos(1, :) <= area(1,2) + 1e-6), ...
        sprintf('target %s: x 坐标超出区域', targetLayouts{i}));
    assert(all(pos(2, :) >= area(2,1) - 1e-6 & pos(2, :) <= area(2,2) + 1e-6), ...
        sprintf('target %s: y 坐标超出区域', targetLayouts{i}));

    fprintf('  [PASS] target layout: %s\n', targetLayouts{i});
end

%% 测试 generate_network 完整流程
net = generate_network(cfg);
assert(size(net.anchor_pos, 2) == nAnchors, 'generate_network: 锚节点数量不匹配');
assert(size(net.target_pos_true, 2) == nTargets, 'generate_network: 目标数量不匹配');
assert(all(isfinite(net.anchor_pos(:))), 'generate_network: 锚节点位置有 NaN/Inf');
assert(all(isfinite(net.target_pos_true(:))), 'generate_network: 目标位置有 NaN/Inf');

fprintf('PASS: network layout test passed\n');
end
