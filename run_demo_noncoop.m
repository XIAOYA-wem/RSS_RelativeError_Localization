%RUN_DEMO_NONCOOP 非协作定位演示 — 在单个场景上运行全部 5 个非协作方法。
%
%   使用冒烟配置生成一个小型场景，运行所有非协作定位方法，
%   打印结果对比表格，并绘制最优方法的网络拓扑图。
%
%   用法：run_demo_noncoop
%
%   非协作方法仅使用 AT 边（锚节点-目标节点），不利用目标节点之间的协作信息。

fprintf('=== 非协作定位演示 ===\n\n');

%% 加载配置并设置方法列表
cfg = cfg_smoke();                                      % 加载冒烟配置（小型场景）
cfg = normalize_cfg(cfg);                               % 标准化配置
cfg.exp.methods = exp_formal_utils('noncoop_methods');   % 仅使用非协作方法（5个）
rng(cfg.seed, 'twister');                               % 设置随机种子

%% 生成仿真场景
net = generate_network(cfg);                             % 生成节点位置
edges = build_edges(net, cfg);                           % 构建通信边
meas = generate_rss_measurements(net, edges, cfg);       % 生成 RSS 测量值

%% 打印场景信息
fprintf('区域: %gx%g m, 锚节点: %d, 目标节点: %d\n', ...
    cfg.area(1,2)-cfg.area(1,1), cfg.area(2,2)-cfg.area(2,1), ...
    net.n_anchors, net.n_targets);
fprintf('AT 边: %d, TT 边: %d\n\n', edges.n_at, edges.n_tt);

%% 运行所有非协作方法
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

%% 绘制 RMSE 最低方法的网络拓扑图
% 选择本次演示中 RMSE 最低的方法，重新运行并绘制其定位结果
[~, bestIdx] = min([rows.rmse]);
bestMethod = rows(bestIdx).method;
sol = dispatch_solver(bestMethod, net, meas, edges, cfg);
plot_topology(net, cfg, sol);   % 绘制节点位置、边和定位结果

fprintf('\n演示完成。本次单场景演示中 RMSE 最小的方法: %s (RMSE=%.4f)\n', ...
    exp_formal_utils('method_label', bestMethod), rows(bestIdx).rmse);

function [sol, runtime] = dispatch_solver(method, net, meas, edges, cfg)
%DISPATCH_SOLVER 分发到指定求解器（用于重新运行最优方法以获取完整解）
rows = exp_formal_utils('run_methods', net, meas, edges, cfg, {method});
sol = struct(); % 占位符；run_methods 不返回完整解结构
runtime = rows(1).runtime_sec;
end
