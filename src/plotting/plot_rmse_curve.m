function figPath = plot_rmse_curve(stats, cfg)
%PLOT_RMSE_CURVE 绘制 RMSE vs 扫描参数曲线 — 论文核心图表。
%
%   每条曲线代表一个方法，X 轴为扫描变量（sigma/anchors/targets/comm_range），
%   Y 轴为 RMSE（m）。用于直观比较各方法在不同条件下的定位精度。
%
%   输入：
%     stats — 实验结果结构体（需含 summary_table, sweep_name, experiment）
%     cfg   — 配置结构体（可选）
%
%   输出：
%     figPath — 保存的图片文件路径
%
%   用法：figPath = plot_rmse_curve(stats, cfg);

if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_formal();
end

tbl = stats.summary_table;
sweepName = stats.sweep_name;   % 扫描变量名（如 'sigma_db', 'n_anchors'）

methods = unique(tbl.method, 'stable');
nMethods = numel(methods);
colors = lines(nMethods);   % 自动生成区分色

%% 创建图形
fig = figure('Name', sprintf('RMSE vs %s', sweepName), 'Visible', 'off');
hold on; grid on;

%% 绘制每个方法的曲线
for i = 1:nMethods
    m = methods(i);
    mask = tbl.method == m;
    x = tbl.(sweepName)(mask);
    y = tbl.rmse(mask);
    [x, idx] = sort(x);
    y = y(idx);
    plot(x, y, '-o', 'LineWidth', 1.4, 'Color', colors(i, :), 'DisplayName', char(m));
end

xlabel(sweepName, 'Interpreter', 'none');
ylabel('RMSE (m)');
title(sprintf('RMSE vs %s', sweepName), 'Interpreter', 'none');
legend('Location', 'best');
hold off;

figPath = save_figure(fig, cfg, stats.experiment, sprintf('rmse_vs_%s', sweepName));
end
