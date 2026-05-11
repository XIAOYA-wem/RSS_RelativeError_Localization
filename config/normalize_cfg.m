function cfg = normalize_cfg(cfg)
%NORMALIZE_CFG 配置标准化 — 验证并补全 V1 配置结构体的缺失字段。
%
%   功能：
%     1. 向后兼容旧版 cfg.sim.* 字段，映射到 V1 顶层字段
%     2. 为缺失的 V1 字段填充默认值
%     3. 对非法值抛出明确错误
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal/cfg_smoke/cfg_default 或用户自定义）
%
%   输出：
%     cfg — 标准化后的完整配置结构体
%
%   用法：cfg = normalize_cfg(cfg);
%         cfg = normalize_cfg();  % 无参数时返回 cfg_formal() 的标准化结果

%% 无参数时使用正式实验配置
if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_formal();
    return;
end

%% ========== 向后兼容：旧版 cfg.sim.* → 新版顶层字段 ==========

% 仿真区域：cfg.sim.side → cfg.area
if ~isfield(cfg, 'area') || isempty(cfg.area)
    if isfield(cfg, 'sim') && isstruct(cfg.sim) && isfield(cfg.sim, 'side') && ~isempty(cfg.sim.side)
        side = cfg.sim.side;
        cfg.area = [0 side; 0 side];
    else
        cfg.area = [0 100; 0 100];   % 默认 100m x 100m
    end
end

% 维度
if ~isfield(cfg, 'dim') || isempty(cfg.dim)
    cfg.dim = 2;   % 默认 2D 定位
end

% 锚节点数量：cfg.sim.n_anchors → cfg.n_anchors
if ~isfield(cfg, 'n_anchors') || isempty(cfg.n_anchors)
    if isfield(cfg, 'sim') && isstruct(cfg.sim) && isfield(cfg.sim, 'n_anchors') && ~isempty(cfg.sim.n_anchors)
        cfg.n_anchors = cfg.sim.n_anchors;
    else
        cfg.n_anchors = 8;   % 默认 8 个锚节点
    end
end

% 目标节点数量：cfg.sim.n_targets → cfg.n_targets
if ~isfield(cfg, 'n_targets') || isempty(cfg.n_targets)
    if isfield(cfg, 'sim') && isstruct(cfg.sim) && isfield(cfg.sim, 'n_targets') && ~isempty(cfg.sim.n_targets)
        cfg.n_targets = cfg.sim.n_targets;
    else
        cfg.n_targets = 12;   % 默认 12 个目标节点
    end
end

% 随机种子
if ~isfield(cfg, 'seed') || isempty(cfg.seed)
    cfg.seed = 7;
end

%% ========== 节点部署策略验证 ==========
if ~isfield(cfg, 'anchor_layout') || isempty(cfg.anchor_layout)
    cfg.anchor_layout = 'boundary_uniform';
end
if ~isfield(cfg, 'target_layout') || isempty(cfg.target_layout)
    cfg.target_layout = 'random_uniform';
end

% 验证锚节点布局是否合法
valid_anchor_layouts = {'boundary_uniform', 'random_uniform', 'circle', 'clustered', 'grid'};
if ~ismember(cfg.anchor_layout, valid_anchor_layouts)
    error('normalize_cfg:InvalidLayout', ...
        '未知的锚节点布局: %s。合法值: %s', cfg.anchor_layout, strjoin(valid_anchor_layouts, ', '));
end

% 验证目标节点布局是否合法
valid_target_layouts = {'random_uniform', 'clustered', 'edge_biased', 'outside_anchor_hull'};
if ~ismember(cfg.target_layout, valid_target_layouts)
    error('normalize_cfg:InvalidLayout', ...
        '未知的目标节点布局: %s。合法值: %s', cfg.target_layout, strjoin(valid_target_layouts, ', '));
end

%% ========== RSS 模型参数默认值 ==========
if ~isfield(cfg, 'model') || ~isstruct(cfg.model)
    cfg.model = struct();
end
if ~isfield(cfg.model, 'P0') || isempty(cfg.model.P0)
    cfg.model.P0 = -40;       % 默认参考 RSS（dBm）
end
if ~isfield(cfg.model, 'beta') || isempty(cfg.model.beta)
    cfg.model.beta = 4.0;     % 默认路径损耗指数
end
if ~isfield(cfg.model, 'd0') || isempty(cfg.model.d0)
    cfg.model.d0 = 1.0;       % 默认参考距离（m）
end
if ~isfield(cfg.model, 'sigma_db') || isempty(cfg.model.sigma_db)
    cfg.model.sigma_db = 3.0; % 默认阴影噪声标准差（dB）
end
if ~isfield(cfg.model, 'd_min') || isempty(cfg.model.d_min)
    cfg.model.d_min = 1e-3;   % 默认距离下界
end

%% ========== 模型参数合法性验证 ==========
assert(isscalar(cfg.model.P0) && isfinite(cfg.model.P0), ...
    'cfg.model.P0 必须是有限标量（参考 RSS 值）。');
assert(isscalar(cfg.model.beta) && isfinite(cfg.model.beta) && cfg.model.beta > 0, ...
    'cfg.model.beta 必须是正有限标量（路径损耗指数）。');
assert(isscalar(cfg.model.d0) && isfinite(cfg.model.d0) && cfg.model.d0 > 0, ...
    'cfg.model.d0 必须是正有限标量（参考距离）。');
assert(isscalar(cfg.model.sigma_db) && cfg.model.sigma_db >= 0, ...
    'cfg.model.sigma_db 必须是非负标量（噪声标准差）。');
assert(isscalar(cfg.model.d_min) && cfg.model.d_min > 0, ...
    'cfg.model.d_min 必须是正标量（距离下界）。');

%% ========== 通信图参数默认值 ==========
if ~isfield(cfg, 'graph') || ~isstruct(cfg.graph)
    cfg.graph = struct();
end
if ~isfield(cfg.graph, 'mode') || isempty(cfg.graph.mode)
    cfg.graph.mode = 'range';   % 默认按通信范围建边
end
if ~isfield(cfg.graph, 'full_connect_noncoop') || isempty(cfg.graph.full_connect_noncoop)
    cfg.graph.full_connect_noncoop = true;   % 非协作模式默认全连接
end

% 通信范围默认值：区域边长的 45%
side = cfg.area(1, 2) - cfg.area(1, 1);
if ~isfield(cfg.graph, 'comm_range_at') || isempty(cfg.graph.comm_range_at)
    cfg.graph.comm_range_at = 0.45 * side;   % AT 通信范围
end
if ~isfield(cfg.graph, 'comm_range_tt') || isempty(cfg.graph.comm_range_tt)
    cfg.graph.comm_range_tt = 0.45 * side;   % TT 通信范围
end
if ~isfield(cfg.graph, 'require_anchor_reachable') || isempty(cfg.graph.require_anchor_reachable)
    cfg.graph.require_anchor_reachable = true;
end

% 验证图模式是否合法
valid_graph_modes = {'full', 'range'};
if ~ismember(cfg.graph.mode, valid_graph_modes)
    error('normalize_cfg:InvalidGraphMode', ...
        '未知的图模式: %s。合法值: %s', cfg.graph.mode, strjoin(valid_graph_modes, ', '));
end

%% ========== CVX 求解器默认值 ==========
if ~isfield(cfg, 'cvx') || ~isstruct(cfg.cvx)
    cfg.cvx = struct();
end
if ~isfield(cfg.cvx, 'solver') || isempty(cfg.cvx.solver)
    cfg.cvx.solver = 'sdpt3';            % 默认 SDPT3 求解器
end
if ~isfield(cfg.cvx, 'quiet') || isempty(cfg.cvx.quiet)
    cfg.cvx.quiet = true;                 % 默认静默模式
end
if ~isfield(cfg.cvx, 'accept_inaccurate') || isempty(cfg.cvx.accept_inaccurate)
    cfg.cvx.accept_inaccurate = true;     % 默认接受不精确解
end
if ~isfield(cfg.cvx, 'precision') || isempty(cfg.cvx.precision)
    cfg.cvx.precision = 'default';        % CVX 求解精度（'default' / 'high'）
end

%% ========== 输出控制默认值 ==========
if ~isfield(cfg, 'io') || ~isstruct(cfg.io)
    cfg.io = struct();
end
if ~isfield(cfg.io, 'results_dir') || isempty(cfg.io.results_dir)
    cfg.io.results_dir = 'results';
end
if ~isfield(cfg.io, 'save_raw') || isempty(cfg.io.save_raw)
    cfg.io.save_raw = true;
end
if ~isfield(cfg.io, 'save_tables') || isempty(cfg.io.save_tables)
    cfg.io.save_tables = true;
end
if ~isfield(cfg.io, 'save_figures') || isempty(cfg.io.save_figures)
    cfg.io.save_figures = true;
end
if ~isfield(cfg.io, 'save_reports') || isempty(cfg.io.save_reports)
    cfg.io.save_reports = true;
end

%% ========== 实验参数默认值 ==========
if ~isfield(cfg, 'exp') || ~isstruct(cfg.exp)
    cfg.exp = struct();
end
if ~isfield(cfg.exp, 'n_mc') || isempty(cfg.exp.n_mc)
    cfg.exp.n_mc = 30;            % 默认 30 次蒙特卡洛
end
if ~isfield(cfg.exp, 'profile') || isempty(cfg.exp.profile)
    cfg.exp.profile = 'formal';   % 默认正式实验模式
end

%% ========== 核心扫描参数默认值 ==========
if ~isfield(cfg.exp, 'formal') || ~isstruct(cfg.exp.formal)
    cfg.exp.formal = struct();
end

% 向后兼容旧版字段名
if isfield(cfg.exp.formal, 'targets_list') && ~isfield(cfg.exp.formal, 'target_list')
    cfg.exp.formal.target_list = cfg.exp.formal.targets_list;
end
if isfield(cfg.exp.formal, 'range_list') && ~isfield(cfg.exp.formal, 'comm_range_list')
    cfg.exp.formal.comm_range_list = cfg.exp.formal.range_list;
end

% 设置默认扫描参数
if ~isfield(cfg.exp.formal, 'sigma_list') || isempty(cfg.exp.formal.sigma_list)
    cfg.exp.formal.sigma_list = [1 2 3 4 5 6];       % 噪声标准差扫描
end
if ~isfield(cfg.exp.formal, 'anchor_list') || isempty(cfg.exp.formal.anchor_list)
    cfg.exp.formal.anchor_list = [4 6 8 12 16];      % 锚节点数量扫描
end
if ~isfield(cfg.exp.formal, 'target_list') || isempty(cfg.exp.formal.target_list)
    cfg.exp.formal.target_list = [5 10 15 20];       % 目标节点数量扫描
end
if ~isfield(cfg.exp.formal, 'comm_range_list') || isempty(cfg.exp.formal.comm_range_list)
    cfg.exp.formal.comm_range_list = [20 30 40 50 60 70];  % 通信范围扫描（m）
end

%% ========== 向后兼容别名（同步旧字段） ==========
% 确保 cfg.sim.* 与 V1 顶层字段保持一致
if ~isfield(cfg, 'sim') || ~isstruct(cfg.sim)
    cfg.sim = struct();
end
cfg.sim.side = side;
cfg.sim.n_targets = cfg.n_targets;
cfg.sim.n_anchors = cfg.n_anchors;
cfg.sim.n_mc = cfg.exp.n_mc;
if ~isfield(cfg.sim, 'sigma_list')
    cfg.sim.sigma_list = [];
end
if ~isfield(cfg.sim, 'anchors_list')
    cfg.sim.anchors_list = [];
end

end
