function cfg = cfg_default()
%CFG_DEFAULT 默认配置 — 轻量级默认值，用于快速测试。
%
%   注意：此配置使用旧版参数（15x15m, P0=-55, beta=2），仅用于向后兼容。
%   正式论文实验请使用 cfg_formal()。
%   返回的 cfg 需要通过 normalize_cfg() 处理以补全 V1 字段。
%
%   用法：cfg = cfg_default();

cfg = struct();
cfg.name = 'default';
cfg.seed = 7;           % 随机种子

%% V1 核心字段
cfg.dim = 2;                        % 2D 定位
cfg.area = [0 15; 0 15];            % 旧版小区域（15m x 15m）
cfg.n_anchors = 12;                 % 锚节点数量
cfg.n_targets = 50;                 % 目标节点数量

%% 节点部署策略
cfg.anchor_layout = 'boundary_uniform';   % 锚节点边界均匀分布
cfg.target_layout = 'random_uniform';     % 目标节点随机均匀分布

%% RSS 路径损耗模型（旧版参数）
cfg.model = struct();
cfg.model.P0 = -55;           % 旧版参考 RSS（dBm）
cfg.model.beta = 2.0;         % 旧版路径损耗指数
cfg.model.d0 = 1.0;           % 参考距离（m）
cfg.model.sigma_db = 3.0;     % 阴影噪声标准差（dB）
cfg.model.d_min = 1e-3;       % 距离下界

%% 通信图参数
cfg.graph = struct();
cfg.graph.mode = 'range';                   % 按通信范围建边
cfg.graph.full_connect_noncoop = true;      % 非协作模式下全连接
cfg.graph.comm_range_at = inf;              % AT 通信范围（inf = 全连接）
cfg.graph.comm_range_tt = 7.5;              % TT 通信范围（m）
cfg.graph.require_anchor_reachable = true;  % 要求目标可达锚节点

%% CVX 求解器设置
cfg.cvx = struct();
cfg.cvx.solver = 'sdpt3';             % SDPT3 求解器
cfg.cvx.quiet = true;                 % 静默模式
cfg.cvx.accept_inaccurate = true;     % 接受不精确解

%% 输出控制
cfg.io = struct();
cfg.io.results_dir = 'results';
cfg.io.save_raw = true;
cfg.io.save_tables = true;
cfg.io.save_figures = true;
cfg.io.save_reports = true;

%% 实验参数
cfg.exp = struct();
cfg.exp.sweep = 'anchors';    % 默认扫描变量
cfg.exp.n_mc = 20;            % 蒙特卡洛次数
cfg.exp.methods = {'noncoop_lls', 'noncoop_lsre_sdp', 'coop_lsre_sdp'};

%% 绘图默认设置
cfg.plot = struct();
cfg.plot.show_error_lines = true;         % 是否显示误差线
cfg.plot.error_line_style = '--';         % 误差线样式（虚线）
cfg.plot.error_line_color = 'r';          % 误差线颜色（红色）
cfg.plot.error_line_width = 1.5;          % 误差线宽度
cfg.plot.show_legend = true;              % 是否显示图例
cfg.plot.legend_location = 'best';        % 图例位置（自动最佳）
cfg.plot.legend_font_size = 12;           % 图例字号
cfg.plot.xlabel = 'Localization Error (m)';    % X 轴标签
cfg.plot.ylabel = 'Cumulative Probability';    % Y 轴标签
cfg.plot.title = 'Localization Error CDF';     % 图标题
cfg.plot.grid = true;                         % 是否显示网格
cfg.plot.cdf_line_width = 2.0;                % CDF 曲线宽度
cfg.plot.cdf_line_color = 'b';                % CDF 曲线颜色（蓝色）
cfg.plot.cdf_bins = 50;                       % CDF 分箱数

%% 向后兼容别名（旧代码读取 cfg.sim.* 字段）
cfg.sim = struct();
cfg.sim.side = 15;
cfg.sim.n_targets = cfg.n_targets;
cfg.sim.n_anchors = cfg.n_anchors;
cfg.sim.n_mc = cfg.exp.n_mc;
cfg.sim.anchors_list = [4, 8, 12, 16, 20];
cfg.sim.sigma_list = [];
end
