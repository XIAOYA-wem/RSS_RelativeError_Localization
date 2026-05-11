function figPath = plot_formal_rmse_vs_targets(resultRef, cfg)
%PLOT_FORMAL_RMSE_VS_TARGETS Load formal exp2 result and plot RMSE vs targets.

if nargin < 1 || strlength(string(resultRef)) == 0
    error('plot_formal_rmse_vs_targets:MissingInput', 'resultRef is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default();
end

loaded = load_results(resultRef, cfg);
stats = loaded.stats;
tbl = stats.summary_table;

methods = unique(tbl.method, 'stable');
colors = lines(numel(methods));

figure('Name', 'Formal Exp2: RMSE vs Number of Targets');
hold on;
grid on;
for i = 1:numel(methods)
    m = methods(i);
    mask = tbl.method == m;
    x = tbl.n_targets(mask);
    y = tbl.rmse(mask);
    [x, idx] = sort(x);
    y = y(idx);
    plot(x, y, '-o', 'LineWidth', 1.4, 'Color', colors(i, :), 'DisplayName', char(m));
end
xlabel('Number of Targets');
ylabel('RMSE (m)');
title('Formal Experiment 2: RMSE vs Number of Targets');
legend('Location', 'best');
hold off;

[resultDir, baseName] = fileparts(loaded.filepath);
figPath = fullfile(resultDir, [baseName, '_rmse_vs_targets.png']);
saveas(gcf, figPath);
fprintf('Saved figure: %s\n', figPath);
end
