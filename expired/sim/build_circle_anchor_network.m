function net = build_circle_anchor_network(nAnchors, radius, targetPos)
%BUILD_CIRCLE_ANCHOR_NETWORK 构建圆形锚节点网络 — 单目标场景，用于算法验证。
%
%   在半径为 radius 的圆上均匀放置 nAnchors 个锚节点，
%   圆心处放置 1 个目标节点（或用户指定位置）。
%   常用于单场景快速测试和论文 Figure 复现。
%
%   输入：
%     nAnchors  — 锚节点数量（默认 6）
%     radius    — 圆的半径，单位 m（默认 20）
%     targetPos — 目标位置 2x1（可选，默认在圆内随机采样）
%
%   输出：
%     net — 网络结构体，包含：
%       .anchor_pos      — 2 x nAnchors 锚节点坐标
%       .target_pos_true — 2x1 目标节点坐标
%       .meta.name       — 'circle_anchor_single_target'
%
%   用法：
%     net = build_circle_anchor_network(6, 20);           % 默认随机目标
%     net = build_circle_anchor_network(6, 20, [5; 5]);   % 指定目标位置

%% 参数默认值
if nargin < 1 || isempty(nAnchors)
    nAnchors = 6;
end
if nargin < 2 || isempty(radius)
    radius = 20;
end
if nargin < 3
    targetPos = [];
end

%% 在圆上等角度放置锚节点
ang = 2 * pi * (0:nAnchors - 1) / nAnchors;
anchorPos = [radius * cos(ang); radius * sin(ang)];

%% 目标位置：默认在半径 0.6*radius 的圆内随机采样
if isempty(targetPos)
    rr = 0.6 * radius * sqrt(rand(1, 1));   % sqrt(rand) 保证均匀面积分布
    aa = 2 * pi * rand(1, 1);
    targetPos = [rr * cos(aa); rr * sin(aa)];
end

%% 构建网络结构体
net = struct();
net.anchor_pos = anchorPos;
net.target_pos_true = targetPos(:);
net.node_pos = targetPos(:).';   % 向后兼容
net.meta = struct();
net.meta.name = 'circle_anchor_single_target';
net.meta.n_targets = 1;
net.meta.n_anchors = nAnchors;
net.meta.radius = radius;
end
