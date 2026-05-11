function figPath = plot_formal_rmse_vs_comm_range(resultRef, cfg)
%PLOT_FORMAL_RMSE_VS_COMM_RANGE Load formal exp3 result and plot RMSE vs comm range.

if nargin < 1 || strlength(string(resultRef)) == 0
    error('plot_formal_rmse_vs_comm_range:MissingInput', 'resultRef is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default();
end

loaded = load_results(resultRef, cfg);
stats = loaded.stats;
tbl = stats.summary_table;

methods = unique(tbl.method, 'stable');
colors = lines(numel(methods));

figure('Name', 'Formal Exp3: RMSE vs Communication Range');
tiledlayout(2, 1);

nexttile;
hold on;
grid on;
for i = 1:numel(methods)
    m = methods(i);
    mask = tbl.method == m;
    x = tbl.comm_range(mask);
    y = tbl.rmse(mask);
    [x, idx] = sort(x);
    y = y(idx);
    plot(x, y, '-o', 'LineWidth', 1.4, 'Color', colors(i, :), 'DisplayName', char(m));
end
xlabel('Communication Range');
ylabel('RMSE (m)');
title('Formal Experiment 3: RMSE vs Communication Range');
legend('Location', 'best');
hold off;

nexttile;
maskCoop = tbl.method == "Coop-LSRE-SDP";
xEdge = tbl.comm_range(maskCoop);
yEdge = tbl.n_edges_tt_mean(maskCoop);
yIso = tbl.isolated_target_rate(maskCoop);
[xEdge, idx] = sort(xEdge);
yEdge = yEdge(idx);
yIso = yIso(idx);
yyaxis left;
plot(xEdge, yEdge, '-s', 'LineWidth', 1.4, 'Color', [0.2, 0.55, 0.8]);
ylabel('Mean TT Edge Count');
yyaxis right;
plot(xEdge, yIso, '-d', 'LineWidth', 1.4, 'Color', [0.85, 0.33, 0.1]);
ylabel('Isolated Target Rate');
xlabel('Communication Range');
grid on;
title('Cooperative Connectivity Statistics');

[resultDir, baseName] = fileparts(loaded.filepath);
figPath = fullfile(resultDir, [baseName, '_rmse_vs_comm_range.png']);
saveas(gcf, figPath);
fprintf('Saved figure: %s\n', figPath);
end
