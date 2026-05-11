function figPath = plot_failure_rate_curve(stats, cfg)
%PLOT_FAILURE_RATE_CURVE 绘制失败率 vs 扫描参数曲线。
%
%   失败率 = (总目标数 - 有效定位数) / 总目标数
%   用于展示各方法在不同条件下的鲁棒性。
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
