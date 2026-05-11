%RUN_SMOKE V1 冒烟测试 — 快速验证整个数据流水线是否正常工作。
%
%   使用微型场景（4个锚节点、3个目标节点、1次蒙特卡洛）依次运行：
%     1. 网络生成（节点位置）
%     2. 边构建（AT边=锚-目标，TT边=目标-目标）
%     3. RSS 测量生成（含噪声的信号强度值）
%     4. Included methods 中的求解器方法（需要 CVX 工具箱）
%     5. 数据契约断言验证
%
%   用法：run_smoke
%
%   此脚本用于开发阶段快速验证，不用于正式实验。
%   正式实验请使用：run_formal_experiment_pack(cfg_formal())

%% 初始化路径并加载冒烟配置
startup;

cfg = cfg_smoke();           % 加载冒烟配置（10x10m, n_mc=1, 3种 Included methods）
cfg = normalize_cfg(cfg);    % 标准化配置（补全缺失字段、处理兼容别名）
rng(cfg.seed, 'twister');    % 设置随机种子以确保可复现

fprintf('=== V1 冒烟测试 ===\n');
fprintf('场景区域: %dx%d, 锚节点: %d, 目标节点: %d\n', ...
    cfg.area(1,2), cfg.area(2,2), cfg.n_anchors, cfg.n_targets);

%% 第1步：生成网络（节点位置）
% generate_network 在指定区域内随机放置锚节点和目标节点
net = generate_network(cfg);
assert(isstruct(net), 'generate_network 必须返回结构体');
assert(size(net.anchor_pos, 2) == cfg.n_anchors, '锚节点数量不匹配');
assert(size(net.target_pos_true, 2) == cfg.n_targets, '目标节点数量不匹配');
fprintf('[通过] generate_network: %d 个锚节点, %d 个目标节点\n', cfg.n_anchors, cfg.n_targets);

%% 第2步：构建通信边
% build_edges 根据通信范围或全连接模式生成 AT 边和 TT 边
% AT 边：锚节点-目标节点之间的测量链路
% TT 边：目标节点-目标节点之间的协作链路
edges = build_edges(net, cfg);
assert(isstruct(edges), 'build_edges 必须返回结构体');
assert(isfield(edges, 'at') && isfield(edges, 'tt'), 'edges 必须包含 .at 和 .tt 字段');
assert(size(edges.at, 2) == 2, 'edges.at 必须是 Ex2 矩阵');
fprintf('[通过] build_edges: %d 条 AT 边, %d 条 TT 边\n', edges.n_at, edges.n_tt);

%% 第3步：生成 RSS 测量值
% 基于路径损耗模型生成带高斯阴影噪声的 RSS 测量值
% 同时计算逆距离估计 d_tilde（从 RSS 反推的距离）
meas = generate_rss_measurements(net, edges, cfg);
assert(isstruct(meas), 'generate_rss_measurements 必须返回结构体');
assert(isfield(meas, 'rss_at') && isfield(meas, 'rss_tt'), 'meas 必须包含 rss_at 和 rss_tt');
assert(isfield(meas, 'd_tilde_at') && isfield(meas, 'd_tilde_tt'), 'meas 必须包含 d_tilde');
fprintf('[通过] generate_rss_measurements: d_tilde 范围 [%.2f, %.2f]\n', ...
    min(meas.d_tilde_at(:)), max(meas.d_tilde_at(:)));

%% 第4步：运行全部求解器
% 需要 CVX 工具箱才能运行 SDP/SOCP 类方法
if cvx_check()
    methods = cfg.exp.methods;  % 使用 cfg_smoke 中的 Included methods
    fprintf('\n--- 运行 %d 个方法 ---\n', numel(methods));
    rows = exp_formal_utils('run_methods', net, meas, edges, cfg, methods);
    for i = 1:numel(methods)
        fprintf('  %-30s  rmse=%.4f  有效=%d/%d  耗时=%.3fs  状态=%s\n', ...
            rows(i).method, rows(i).rmse, rows(i).valid_count, rows(i).total_targets, ...
            rows(i).runtime_sec, rows(i).status);
    end
    fprintf('[通过] 所有 Included methods 已完成\n');
else
    fprintf('[跳过] CVX 工具箱不可用，跳过求解器测试\n');
end

fprintf('\n=== V1 冒烟测试通过 ===\n');
