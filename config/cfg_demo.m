function cfg = cfg_demo()
%CFG_DEMO 演示配置 — 100x100m 区域，少量节点，用于可视化展示。
%
%   继承 cfg_formal() 的参数，适配演示场景：
%     - 6 个锚节点 + 5 个目标节点（节点少，便于观察）
%     - 通信范围 50m（较宽松，保证连通性）
%     - MC 次数：1（演示不需要统计平均）
%     - 保存图片但不保存表格和报告
%
%   用法：cfg = cfg_demo();

%% 继承正式实验配置
cfg = cfg_formal();

%% 调整节点数量（少量节点便于可视化）
cfg.n_anchors = 6;     % 6 个锚节点
cfg.n_targets = 5;     % 5 个目标节点
cfg.sim.n_targets = 5;
cfg.sim.n_anchors = 6;

%% 通信范围（较宽松，确保网络连通）
cfg.graph.comm_range_at = 50;   % AT 通信范围 50m
cfg.graph.comm_range_tt = 50;   % TT 通信范围 50m

%% 演示实验参数
cfg.exp.n_mc = 1;       % 仅运行 1 次
cfg.exp.methods = {'noncoop_lls', 'noncoop_lsre_sdp', 'coop_lsre_sdp'};

%% 输出控制：保存图片用于展示，不保存表格和报告
cfg.io.save_figures = true;
cfg.io.save_tables = false;
cfg.io.save_reports = false;
end
