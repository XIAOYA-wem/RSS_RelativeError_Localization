function cfg = cfg_formal()
%CFG_FORMAL 正式实验配置 — 用于论文级别的完整蒙特卡洛仿真实验。
%
%   场景参数：100m x 100m 区域，论文级默认值。
%   用户可修改节点数量、部署方式、噪声水平、通信范围、算法列表和蒙特卡洛次数。
%
%   返回的 cfg 结构体包含以下字段组：
%     cfg.area        — 仿真区域 [xmin xmax; ymin ymax]
%     cfg.model       — RSS 路径损耗模型参数
%     cfg.graph       — 通信图构建参数
%     cfg.exp         — 实验控制参数（方法列表、MC次数、扫描参数）
%     cfg.cvx         — CVX 凸优化求解器设置
%     cfg.io          — 输出文件控制
%     cfg.sim         — 向后兼容别名（旧代码读取 cfg.sim.*）
%
%   用法：cfg = cfg_formal();

%% 随机种子 — 确保实验可复现
cfg.seed = 7;

%% 仿真区域
cfg.dim = 2;                  % 维度（2D 平面定位）
cfg.area = [0 100; 0 100];   % 仿真区域：100m x 100m，原点在 (0,0)

%% 网络规模
cfg.n_anchors = 8;    % 锚节点数量（已知位置的参考节点）
cfg.n_targets = 12;   % 目标节点数量（待定位的未知节点）

%% 节点部署策略
% 'boundary_uniform'：锚节点均匀分布在区域边界上（四条边）
% 'random_uniform'  ：目标节点在区域内均匀随机分布
cfg.anchor_layout = 'boundary_uniform';
cfg.target_layout = 'random_uniform';

%% RSS 路径损耗模型参数
% 模型：rss = P0 - 10*beta*log10(d/d0) + sigma*randn()
% 其中 d 为真实距离，d0 为参考距离
cfg.model.P0 = -40;           % 参考距离 d0 处的 RSS 值（单位：dBm）
cfg.model.beta = 4.0;         % 路径损耗指数（越大信号衰减越快）
cfg.model.d0 = 1.0;           % 参考距离（单位：m）
cfg.model.sigma_db = 3.0;     % 对数正态阴影噪声标准差（单位：dB）
cfg.model.d_min = 1e-3;       % 距离下界（避免 log10(0) 数值问题）

%% 通信图参数
% 'full' 模式：所有节点对之间都有边
% 'range' 模式：仅在通信范围内的节点对之间有边
cfg.graph.mode = 'range';
cfg.graph.full_connect_noncoop = true;  % 非协作模式下是否全连接（仅AT边）
cfg.graph.comm_range_at = 45;           % AT 边（锚-目标）通信范围（单位：m）
cfg.graph.comm_range_tt = 45;           % TT 边（目标-目标）通信范围（单位：m）
cfg.graph.require_anchor_reachable = true;  % 是否要求每个目标至少可达一个锚节点

%% 算法列表 — 仅包含正式就绪的方法
% 以下方法已从正式实验中排除：
%   - noncoop_ding_mle_sdp: 已封锁（Ding 2022 论文公式存在非对称 LMI 错误，RMSE=277）
%   - coop_ouyang_sdprss:   人工检查中（SDR 协作扩展未与 Ouyang 2010 论文验证）
%   - coop_tomic_sdp:       人工检查中（线性化协作形式未与 Tomic 2015 论文验证）
% 详见 FORMULA_AUDIT_v1.md 和 V1_METHOD_REGISTRY.md
cfg.exp.methods = { ...
    'noncoop_lls', ...            % 线性最小二乘基线
    'noncoop_wls', ...            % 加权最小二乘基线
    'noncoop_ouyang_sdprss', ...  % Ouyang 2010 SDP-RSS 非协作基线
    'noncoop_tomic_socp', ...     % Tomic 2015 SOCP 非协作基线
    'noncoop_lsre_sdp', ...       % Wang 2019 LSRE-SDP 非协作（论文核心）
    'coop_lsre_sdp' ...           % Wang 2019 LSRE-SDP 协作（论文核心）
};

% 已封锁的方法（不参与正式实验，仅保留在列表中用于记录）
cfg.exp.blocked_methods = { ...
    'noncoop_ding_mle_sdp', ...   % Ding 2022 MLE-SDP（公式错误）
    'coop_ouyang_sdprss', ...     % Ouyang SDP-RSS 协作扩展（未验证）
    'coop_tomic_sdp' ...          % Tomic SDP 协作扩展（未验证）
};

%% 蒙特卡洛实验次数
% 每个扫描点重复运行 n_mc 次，取平均值以消除随机性影响
cfg.exp.n_mc = 30;

%% 实验配置文件标识
% 'formal' — 正式实验（完整参数扫描）
% 'smoke'  — 冒烟测试（微型场景快速验证）
% 'quick'  — 快速检查（n_mc=1 流程验证）
cfg.exp.profile = 'formal';

%% 核心扫描参数列表
% 实验1：RMSE vs 噪声标准差 σ
cfg.exp.formal.sigma_list = [1 2 3 4 5 6];
% 实验2：RMSE vs 锚节点数量
cfg.exp.formal.anchor_list = [4 6 8 12 16];
% 实验3：RMSE vs 目标节点数量
cfg.exp.formal.target_list = [5 10 15 20];
% 实验4：RMSE vs 通信范围（单位：m）
cfg.exp.formal.comm_range_list = [20 30 40 50 60 70];

%% CVX 凸优化求解器设置
cfg.cvx.solver = 'sdpt3';            % 求解器后端（SDPT3 用于 SDP/SOCP）
cfg.cvx.quiet = true;                 % 抑制 CVX 求解过程输出
cfg.cvx.accept_inaccurate = true;     % 接受不够精确但仍合理的解

%% 输出控制
cfg.io.results_dir = 'results';  % 结果根目录
cfg.io.save_raw = true;          % 是否保存 .mat 原始数据
cfg.io.save_tables = true;       % 是否保存 .csv 汇总表格
cfg.io.save_figures = true;      % 是否保存图片
cfg.io.save_reports = true;      % 是否保存实验报告

%% 向后兼容别名（旧代码读取 cfg.sim.* 字段）
cfg.sim.side = 100;
cfg.sim.n_targets = cfg.n_targets;
cfg.sim.n_anchors = cfg.n_anchors;
cfg.sim.n_mc = cfg.exp.n_mc;
cfg.sim.sigma_list = [];
cfg.sim.anchors_list = [];
end
