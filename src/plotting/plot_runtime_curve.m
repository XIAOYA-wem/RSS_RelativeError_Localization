function figPath = plot_runtime_curve(stats, cfg)
%PLOT_RUNTIME_CURVE 绘制运行时间 vs 扫描参数曲线（对数坐标）。
%
%   Y 轴使用对数坐标，因为不同方法的运行时间可能相差数个数量级。
%   用于比较各方法的计算复杂度。
%
%   输入/输出：同 plot_rmse_curve

if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_formal();
end

tbl = stats.summary_table;
sweepName = stats.sweep_name;

methods = unique(tbl.method, 'stable');
nMethods = numel(methods);
colors = lines(nMethods);

fig = figure('Name', sprintf('运行时间 vs %s', sweepName), 'Visible', 'off');
hold on; grid on;

for i = 1:nMethods
    m = methods(i);
    mask = tbl.method == m;
    x = tbl.(sweepName)(mask);
    y = tbl.runtime_sec(mask);
    [x, idx] = sort(x);
    y = y(idx);
    plot(x, y, '-o', 'LineWidth', 1.4, 'Color', colors(i, :), 'DisplayName', char(m));
end

xlabel(sweepName, 'Interpreter', 'none');
ylabel('运行时间 (s)');
title(sprintf('运行时间 vs %s', sweepName), 'Interpreter', 'none');
legend('Location', 'best');
set(gca, 'YScale', 'log');   % 对数坐标
hold off;

figPath = save_figure(fig, cfg, stats.experiment, sprintf('runtime_vs_%s', sweepName));
end
