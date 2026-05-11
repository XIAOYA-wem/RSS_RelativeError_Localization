function pos = generate_target_positions(cfg)
%GENERATE_TARGET_POSITIONS 生成目标节点位置 — 支持多种部署策略。
%
%   支持的布局方式：
%     'random_uniform'      — 在区域内均匀随机分布（默认，最常用）
%     'clustered'           — 在区域中心附近聚类分布（1-3个簇）
%     'edge_biased'         — 偏向区域边缘分布（Beta分布，alpha<1）
%     'outside_anchor_hull' — 靠近区域边界分布（模拟锚节点凸包外的目标）
%
%   输入：
%     cfg — 配置结构体（需包含 n_targets, area, target_layout）
%
%   输出：
%     pos — 2 x n_targets 矩阵，每列是一个目标节点的 [x; y] 坐标
%
%   用法：pos = generate_target_positions(cfg);

%% 解析配置
cfg = normalize_cfg(cfg);
nTargets = cfg.n_targets;
area = cfg.area;
layout = cfg.target_layout;

xmin = area(1, 1); xmax = area(1, 2);
ymin = area(2, 1); ymax = area(2, 2);
xrange = xmax - xmin;
yrange = ymax - ymin;
cx = (xmin + xmax) / 2;   % 区域中心 x
cy = (ymin + ymax) / 2;   % 区域中心 y

switch layout
    case 'random_uniform'
        % 均匀随机分布：最基础的部署方式
        pos = [xmin + xrange * rand(1, nTargets); ...
               ymin + yrange * rand(1, nTargets)];

    case 'clustered'
        % 聚类分布：目标节点聚集在 1-3 个中心附近
        % 适用于测试非均匀分布对定位算法的影响
        nClusters = min(3, nTargets);
        clusterSpread = min(xrange, yrange) * 0.1;   % 聚类散布半径
        centers = [cx + linspace(-xrange*0.3, xrange*0.3, nClusters); ...
                   cy + zeros(1, nClusters)];
        pos = zeros(2, nTargets);
        for k = 1:nTargets
            cIdx = mod(k - 1, nClusters) + 1;   % 循环分配到各聚类
            pos(:, k) = centers(:, cIdx) + clusterSpread * randn(2, 1);
        end
        % 裁剪越界坐标
        pos(1, :) = max(xmin, min(xmax, pos(1, :)));
        pos(2, :) = max(ymin, min(ymax, pos(2, :)));

    case 'edge_biased'
        % 边缘偏向分布：使用 Beta 分布使节点偏向区域边缘
        % alpha < 1 时，Beta 分布呈 U 形，两端概率高
        alpha_param = 0.3;
        pos = [xmin + xrange * betarnd(alpha_param, alpha_param, 1, nTargets); ...
               ymin + yrange * betarnd(alpha_param, alpha_param, 1, nTargets)];

    case 'outside_anchor_hull'
        % 锚节点凸包外分布：目标节点靠近区域边界
        % 模拟目标节点分布在锚节点覆盖范围之外的极端情况
        margin = min(xrange, yrange) * 0.05;   % 边界内缩量
        pos = zeros(2, nTargets);
        for k = 1:nTargets
            side = randi(4);   % 随机选择一条边界
            switch side
                case 1  % 底边附近
                    pos(:, k) = [xmin + xrange * rand(); ymin + margin * rand()];
                case 2  % 右边附近
                    pos(:, k) = [xmax - margin * rand(); ymin + yrange * rand()];
                case 3  % 顶边附近
                    pos(:, k) = [xmin + xrange * rand(); ymax - margin * rand()];
                case 4  % 左边附近
                    pos(:, k) = [xmin + margin * rand(); ymin + yrange * rand()];
            end
        end

    otherwise
        error('generate_target_positions:UnknownLayout', ...
            '未知的目标节点布局方式: %s', layout);
end
end
