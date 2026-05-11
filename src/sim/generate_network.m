function net = generate_network(cfg)
%GENERATE_NETWORK 生成网络 — 在仿真区域内放置锚节点和目标节点。
%
%   委托 generate_anchor_positions 和 generate_target_positions 生成位置。
%   注意：此函数不生成 RSS 测量值，也不构建通信边。
%
%   输入：
%     cfg — 配置结构体（需包含 area, n_anchors, n_targets, anchor_layout, target_layout）
%
%   输出：
%     net — 网络结构体，包含：
%       .anchor_pos      — 2 x n_anchors 锚节点坐标矩阵
%       .target_pos_true — 2 x n_targets 目标节点真实坐标矩阵
%       .area            — 仿真区域 [xmin xmax; ymin ymax]
%       .dim             — 维度（2）
%       .n_anchors       — 锚节点数量
%       .n_targets       — 目标节点数量
%       .anchor_layout   — 锚节点部署策略名称
%       .target_layout   — 目标节点部署策略名称
%
%   用法：net = generate_network(cfg);

%% 参数默认值
if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_formal();
end
cfg = normalize_cfg(cfg);

%% 生成锚节点和目标节点位置
anchorPos = generate_anchor_positions(cfg);   % 2 x n_anchors
targetPos = generate_target_positions(cfg);   % 2 x n_targets

%% 构建网络结构体
net = struct();
net.anchor_pos = anchorPos;           % 锚节点坐标
net.target_pos_true = targetPos;      % 目标节点真实坐标（定位算法不知道这个值）
net.area = cfg.area;                  % 仿真区域
net.dim = cfg.dim;                    % 维度
net.n_anchors = size(anchorPos, 2);   % 锚节点数量
net.n_targets = size(targetPos, 2);   % 目标节点数量
net.anchor_layout = cfg.anchor_layout;
net.target_layout = cfg.target_layout;

%% 元信息（用于日志和结果记录）
net.meta = struct();
net.meta.n_anchors = size(anchorPos, 2);
net.meta.n_targets = size(targetPos, 2);
net.meta.area = cfg.area;

%% 向后兼容：旧代码使用 net.node_pos（n_targets x 2 格式）
net.node_pos = targetPos.';
end
