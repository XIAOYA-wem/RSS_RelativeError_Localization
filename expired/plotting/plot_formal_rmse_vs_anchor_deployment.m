function figPath = plot_formal_rmse_vs_anchor_deployment(resultRef, cfg)
%PLOT_FORMAL_RMSE_VS_ANCHOR_DEPLOYMENT Load formal exp4 result and plot RMSE vs deployment.

if nargin < 1 || strlength(string(resultRef)) == 0
    error('plot_formal_rmse_vs_anchor_deployment:MissingInput', 'resultRef is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default();
end

loaded = load_results(resultRef, cfg);
tbl = loaded.stats.summary_table;

methods = unique(tbl.method, 'stable');
depCats = categories(categorical(tbl.anchor_deployment));

figure('Name', 'Formal Exp4: RMSE vs Anchor Deployment');
t = tiledlayout(1, 2);
title(t, 'Formal Experiment 4: Anchor Deployment Sensitivity');

nexttile;
hold on;
grid on;
for i = 1:numel(methods)
    m = methods(i);
    y = nan(1, numel(depCats));
    for j = 1:numel(depCats)
        mask = tbl.method == m & tbl.anchor_deployment == depCats{j};
        if any(mask)
            y(j) = tbl.rmse(find(mask, 1, 'first'));
        end
    end
    plot(1:numel(depCats), y, '-o', 'LineWidth', 1.4, 'DisplayName', char(m));
end
xticks(1:numel(depCats));
xticklabels(depCats);
xlabel('Anchor Deployment');
ylabel('RMSE (m)');
legend('Location', 'best');
hold off;

nexttile;
hold on;
grid on;
for i = 1:numel(methods)
    m = methods(i);
    y = nan(1, numel(depCats));
    for j = 1:numel(depCats)
        mask = tbl.method == m & tbl.anchor_deployment == depCats{j};
        if any(mask)
            y(j) = tbl.runtime_sec(find(mask, 1, 'first'));
        end
    end
    plot(1:numel(depCats), y, '-s', 'LineWidth', 1.4, 'DisplayName', char(m));
end
xticks(1:numel(depCats));
xticklabels(depCats);
xlabel('Anchor Deployment');
ylabel('Runtime (sec)');
legend('Location', 'best');
hold off;

[resultDir, baseName] = fileparts(loaded.filepath);
figPath = fullfile(resultDir, [baseName, '_rmse_vs_anchor_deployment.png']);
saveas(gcf, figPath);
fprintf('Saved figure: %s\n', figPath);
end
