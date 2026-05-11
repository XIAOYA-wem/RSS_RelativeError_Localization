%RUN_DEMO_COOP 协作定位演示 — 在单个场景上运行 Included 协作方法。
%
%   使用冒烟配置生成一个小型场景，运行 Included 协作定位方法，
%   打印结果对比表格。
%
%   用法：run_demo_coop
%
%   协作方法同时利用 AT 边（锚-目标）和 TT 边（目标-目标），
%   通过目标节点之间的相对信息提高定位精度。

fprintf('=== 协作定位演示 ===\n\n');

%% 加载配置并设置方法列表
cfg = cfg_smoke();                                    % 加载冒烟配置（小型场景）
cfg = normalize_cfg(cfg);                             % 标准化配置
cfg.exp.methods = {'coop_lsre_sdp'};    % 仅使用 Included 协作方法
rng(cfg.seed, 'twister');                             % 设置随机种子

%% 生成仿真场景
net = generate_network(cfg);                           % 生成节点位置
edges = build_edges(net, cfg);                         % 构建通信边（含 TT 边）
meas = generate_rss_measurements(net, edges, cfg);     % 生成 RSS 测量值

%% 打印场景信息
fprintf('区域: %gx%g m, 锚节点: %d, 目标节点: %d\n', ...
    cfg.area(1,2)-cfg.area(1,1), cfg.area(2,2)-cfg.area(2,1), ...
    net.n_anchors, net.n_targets);
fprintf('AT 边: %d, TT 边: %d\n\n', edges.n_at, edges.n_tt);

%% 运行所有协作方法
rows = exp_formal_utils('run_methods', net, meas, edges, cfg, cfg.exp.methods);

%% 打印结果对比表格
fprintf('%-25s %8s %8s %8s %8s\n', '方法', 'RMSE', '有效数', '失败率', '耗时(s)');
fprintf('%s\n', repmat('-', 1, 65));
for i = 1:numel(rows)
    r = rows(i);
    label = exp_formal_utils('method_label', r.method);   % 获取方法的显示标签
    fprintf('%-25s %8.4f %5d/%d %7.1f%% %8.3f\n', ...
        label, r.rmse, r.valid_count, r.total_targets, r.failure_rate*100, r.runtime_sec);
end

fprintf('\n演示完成。\n');
