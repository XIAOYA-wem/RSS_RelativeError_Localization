function figPath = plot_topology(net, cfg, sol)
%PLOT_TOPOLOGY 绘制网络拓扑图 — 锚节点、目标节点、通信边。
%
%   图形元素：
%     红色三角 — 锚节点
%     蓝色圆圈 — 目标节点（真实位置）
%     灰色虚线圆 — 锚节点通信范围（前4个锚）
%     灰色实线 — AT 边（锚-目标）
%     绿色实线 — TT 边（目标-目标）
%     绿色叉号 — 估计位置（如果提供 sol）
%     绿色虚线 — 真实位置到估计位置的误差线
%
%   输入：
%     net — 网络结构体（含 anchor_pos, target_pos_true）
%     cfg — 配置结构体
%     sol — 解结构体（可选，含 target_pos_est）
%
%   输出：
%     figPath — 保存的图片文件路径
%
%   用法：
%     plot_topology(net, cfg);             % 仅绘制节点和边
%     plot_topology(net, cfg, sol);        % 叠加估计位置

if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_formal();
end
cfg = normalize_cfg(cfg);

anchorPos = net.anchor_pos;
targetPos = net.target_pos_true;
nAnchors = size(anchorPos, 2);
nTargets = size(targetPos, 2);

%% 创建图形
fig = figure('Name', '网络拓扑', 'Visible', 'off');
hold on; grid on; axis equal;

%% 绘制通信范围圆（前4个锚节点）
if isfield(cfg, 'graph') && isfield(cfg.graph, 'comm_range_at')
    for a = 1:min(nAnchors, 4)
        theta = linspace(0, 2*pi, 60);
        plot(anchorPos(1,a) + cfg.graph.comm_range_at*cos(theta), ...
             anchorPos(2,a) + cfg.graph.comm_range_at*sin(theta), ...
             ':', 'Color', [0.7 0.7 0.7], 'HandleVisibility', 'off');
    end
end

%% 构建边用于可视化
edges = build_edges(net, cfg);

%% 绘制 AT 边（灰色）
for k = 1:edges.n_at
    t = edges.at(k, 1);
    a = edges.at(k, 2);
    plot([anchorPos(1,a), targetPos(1,t)], [anchorPos(2,a), targetPos(2,t)], ...
        '-', 'Color', [0.8 0.8 0.8], 'HandleVisibility', 'off');
end

%% 绘制 TT 边（绿色）
for k = 1:edges.n_tt
    i = edges.tt(k, 1);
    j = edges.tt(k, 2);
    plot([targetPos(1,i), targetPos(1,j)], [targetPos(2,i), targetPos(2,j)], ...
        '-', 'Color', [0.6 0.85 0.6], 'HandleVisibility', 'off');
end

%% 绘制节点
plot(anchorPos(1,:), anchorPos(2,:), 'r^', 'MarkerSize', 10, ...
    'MarkerFaceColor', 'r', 'DisplayName', sprintf('锚节点 (%d)', nAnchors));
plot(targetPos(1,:), targetPos(2,:), 'bo', 'MarkerSize', 8, ...
    'MarkerFaceColor', [0.3 0.6 1], 'DisplayName', sprintf('目标节点 (%d)', nTargets));

%% 叠加估计位置（如果提供）
if nargin >= 3 && isstruct(sol) && isfield(sol, 'target_pos_est')
    estPos = sol.target_pos_est;
    plot(estPos(1,:), estPos(2,:), 'gx', 'MarkerSize', 8, ...
        'LineWidth', 2, 'DisplayName', '估计位置');
    % 绘制误差线（真实位置 → 估计位置）
    for i = 1:nTargets
        plot([targetPos(1,i), estPos(1,i)], [targetPos(2,i), estPos(2,i)], ...
            'g--', 'HandleVisibility', 'off');
    end
end

xlim([cfg.area(1,1), cfg.area(1,2)]);
ylim([cfg.area(2,1), cfg.area(2,2)]);
xlabel('X (m)'); ylabel('Y (m)');
title('网络拓扑');
legend('Location', 'best');
hold off;

figPath = save_figure(fig, cfg, 'topology', 'topology');
end
