function figPath = plot_formal_rmse_vs_sigma(resultRef, cfg)
%PLOT_FORMAL_RMSE_VS_SIGMA Load formal exp1 result and plot RMSE vs sigma.

if nargin < 1 || strlength(string(resultRef)) == 0
    error('plot_formal_rmse_vs_sigma:MissingInput', 'resultRef is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default();
end

loaded = load_results(resultRef, cfg);
stats = loaded.stats;
tbl = stats.summary_table;

methods = unique(tbl.method, 'stable');
colors = lines(numel(methods));

figure('Name', 'Formal Exp1: RMSE vs Sigma');
hold on;
grid on;
for i = 1:numel(methods)
    m = methods(i);
    mask = tbl.method == m;
    x = tbl.sigma_db(mask);
    y = tbl.rmse(mask);
    [x, idx] = sort(x);
    y = y(idx);
    plot(x, y, '-o', 'LineWidth', 1.4, 'Color', colors(i, :), 'DisplayName', char(m));
end
xlabel('\sigma (dB)');
ylabel('RMSE (m)');
title('Formal Experiment 1: RMSE vs Shadowing Sigma');
legend('Location', 'best');
hold off;

[resultDir, baseName] = fileparts(loaded.filepath);
figPath = fullfile(resultDir, [baseName, '_rmse_vs_sigma.png']);
saveas(gcf, figPath);
fprintf('Saved figure: %s\n', figPath);
end
