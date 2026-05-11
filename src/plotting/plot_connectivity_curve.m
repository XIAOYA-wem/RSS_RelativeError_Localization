function figPath = plot_connectivity_curve(stats, cfg)
%PLOT_CONNECTIVITY_CURVE 绘制失败率（连通性代理指标）vs 扫描参数曲线。
%
%   使用失败率作为网络连通性的代理指标：
%   连通性差 → 更多目标无法定位 → 失败率高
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

fig = figure('Name', sprintf('失败率 vs %s', sweepName), 'Visible', 'off');
hold on; grid on;

for i = 1:nMethods
    m = methods(i);
    mask = tbl.method == m;
    x = tbl.(sweepName)(mask);
    y = tbl.failure_rate(mask);
    [x, idx] = sort(x);
    y = y(idx);
    plot(x, y, '-o', 'LineWidth', 1.4, 'Color', colors(i, :), 'DisplayName', char(m));
end

xlabel(sweepName, 'Interpreter', 'none');
ylabel('失败率');
title(sprintf('失败率 vs %s', sweepName), 'Interpreter', 'none');
legend('Location', 'best');
hold off;

figPath = save_figure(fig, cfg, stats.experiment, sprintf('failure_vs_%s', sweepName));
end
