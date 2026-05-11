function pos = generate_anchor_positions(cfg)
%GENERATE_ANCHOR_POSITIONS 生成锚节点位置 — 支持多种部署策略。
%
%   支持的布局方式：
%     'boundary_uniform' — 在矩形区域的四条边界上均匀分布（推荐）
%     'random_uniform'   — 在区域内均匀随机分布
%     'circle'           — 在区域内接圆上等角度分布
%     'clustered'        — 在区域中心附近聚类分布（1-2个簇）
%     'grid'             — 在区域内按网格均匀分布
%
%   输入：
%     cfg — 配置结构体（需包含 n_anchors, area, anchor_layout）
%
%   输出：
%     pos — 2 x n_anchors 矩阵，每列是一个锚节点的 [x; y] 坐标
%
%   用法：pos = generate_anchor_positions(cfg);

%% 解析配置
cfg = normalize_cfg(cfg);
nAnchors = cfg.n_anchors;
area = cfg.area;
layout = cfg.anchor_layout;

xmin = area(1, 1); xmax = area(1, 2);
ymin = area(2, 1); ymax = area(2, 2);
xrange = xmax - xmin;
yrange = ymax - ymin;
cx = (xmin + xmax) / 2;   % 区域中心 x 坐标
cy = (ymin + ymax) / 2;   % 区域中心 y 坐标

switch layout
    case 'boundary_uniform'
        % 在矩形边界上均匀分布，每个锚节点占据等长的边界段
        pos = boundary_uniform(nAnchors, xmin, xmax, ymin, ymax);

    case 'random_uniform'
        % 在区域内均匀随机分布
        pos = [xmin + xrange * rand(1, nAnchors); ...
               ymin + yrange * rand(1, nAnchors)];

    case 'circle'
        % 在区域内接圆上等角度分布，半径取区域短边的 80%
        radius = min(xrange, yrange) / 2 * 0.8;
        angles = 2 * pi * (0:nAnchors - 1) / nAnchors;
        pos = [cx + radius * cos(angles); cy + radius * sin(angles)];

    case 'clustered'
        % 在区域中心附近形成 1-2 个聚类
        % 适用于测试聚类部署对定位精度的影响
        nClusters = min(2, nAnchors);
        clusterSpread = min(xrange, yrange) * 0.15;   % 聚类散布半径
        clusterCenters = [cx + [-xrange*0.15, xrange*0.15]; cy + [0, 0]];
        clusterCenters = clusterCenters(:, 1:nClusters);
        pos = zeros(2, nAnchors);
        for k = 1:nAnchors
            cIdx = mod(k - 1, nClusters) + 1;   % 循环分配到各聚类
            pos(:, k) = clusterCenters(:, cIdx) + clusterSpread * randn(2, 1);
        end
        % 将越界坐标裁剪到区域内
        pos(1, :) = max(xmin, min(xmax, pos(1, :)));
        pos(2, :) = max(ymin, min(ymax, pos(2, :)));

    case 'grid'
        % 按均匀网格分布，多余节点被截断
        nSide = ceil(sqrt(nAnchors));
        [gx, gy] = meshgrid(linspace(xmin, xmax, nSide), linspace(ymin, ymax, nSide));
        gridPos = [gx(:)'; gy(:)'];
        pos = gridPos(:, 1:nAnchors);

    otherwise
        error('generate_anchor_positions:UnknownLayout', ...
            '未知的锚节点布局方式: %s', layout);
end
end

function pos = boundary_uniform(nAnchors, xmin, xmax, ymin, ymax)
%BOUNDARY_UNIFORM 在矩形边界上均匀分布锚节点。
%
%   将矩形周长等分为 nAnchors 段，每段中点放置一个锚节点。
%   遍历顺序：底边 → 右边 → 顶边 → 左边。

xrange = xmax - xmin;
yrange = ymax - ymin;
perim = 2 * (xrange + yrange);       % 矩形周长
segLen = perim / nAnchors;            % 每段长度

pos = zeros(2, nAnchors);
for k = 1:nAnchors
    s = (k - 0.5) * segLen;   % 当前段的中点位置（沿周长）
    if s <= xrange
        % 底边（y = ymin）
        pos(:, k) = [xmin + s; ymin];
    elseif s <= xrange + yrange
        % 右边（x = xmax）
        pos(:, k) = [xmax; ymin + (s - xrange)];
    elseif s <= 2 * xrange + yrange
        % 顶边（y = ymax）
        pos(:, k) = [xmax - (s - xrange - yrange); ymax];
    else
        % 左边（x = xmin）
        pos(:, k) = [xmin; ymax - (s - 2 * xrange - yrange)];
    end
end
end
