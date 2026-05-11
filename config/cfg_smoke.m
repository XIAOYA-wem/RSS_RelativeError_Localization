function cfg = cfg_smoke()
%CFG_SMOKE 冒烟测试配置 — 微型场景，快速验证流水线，不用于论文结果。
%
%   继承 cfg_formal() 的大部分参数，但缩小场景规模：
%     - 区域：10m x 10m（而非 100m x 100m）
%     - 节点：4 锚 + 3 目标（而非 8 锚 + 12 目标）
%     - MC 次数：1（而非 30）
%     - 方法：仅 3 个代表性方法（而非全部 6 个）
%
%   用法：cfg = cfg_smoke();

%% 继承正式实验配置
cfg = cfg_formal();

%% 缩小场景规模
cfg.n_anchors = 4;           % 4 个锚节点
cfg.n_targets = 3;           % 3 个目标节点
cfg.area = [0 10; 0 10];     % 10m x 10m 小区域

%% 更新向后兼容别名
cfg.sim.side = 10;
cfg.sim.n_targets = 3;
cfg.sim.n_anchors = 4;

%% RSS 模型（保持与正式实验一致）
cfg.model.sigma_db = 3.0;

%% 缩小通信范围（适配小场景）
cfg.graph.comm_range_at = 15;   % AT 通信范围 15m
cfg.graph.comm_range_tt = 15;   % TT 通信范围 15m

%% 冒烟测试实验参数
cfg.exp.n_mc = 1;               % 仅运行 1 次蒙特卡洛
cfg.exp.profile = 'smoke';      % 标记为冒烟模式

%% 仅使用 3 个代表性方法：LLS（最快基线）、LSRE-SDP 非协作、LSRE-SDP 协作
cfg.exp.methods = {'noncoop_lls', 'noncoop_lsre_sdp', 'coop_lsre_sdp'};

%% 禁用图片和报告保存（冒烟测试不需要）
cfg.io.save_figures = false;
cfg.io.save_reports = false;
end
