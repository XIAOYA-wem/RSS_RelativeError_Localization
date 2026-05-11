function plot_topology(net, cfg, sol)
%PLOT_TOPOLOGY Plot anchors, true targets, and optional estimates.
%
% Inputs:
%   net : struct
%       Network container.
%   cfg : struct
%       Plot configuration.
%   sol : struct (optional)
%       Solution container with target_pos_est.
% Outputs:
%   None.

if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default();
end

hasSol = (nargin >= 3) && isstruct(sol) && isfield(sol, 'target_pos_est');

figure('Name', 'Topology');
hold on;
axis equal;
grid on;

scatter(net.anchor_pos(1, :), net.anchor_pos(2, :), 70, '^', ...
    'MarkerFaceColor', [0.85, 0.1, 0.1], 'MarkerEdgeColor', 'k');
scatter(net.target_pos_true(1, :), net.target_pos_true(2, :), 20, 'o', ...
    'MarkerFaceColor', [0.1, 0.35, 0.9], 'MarkerEdgeColor', 'none');

if hasSol
    est = sol.target_pos_est;
    scatter(est(1, :), est(2, :), 25, 'x', 'MarkerEdgeColor', [0.1, 0.6, 0.2], 'LineWidth', 1.2);

    if isfield(cfg, 'plot') && isfield(cfg.plot, 'show_error_lines') && cfg.plot.show_error_lines
        for i = 1:size(est, 2)
            plot([net.target_pos_true(1, i), est(1, i)], ...
                [net.target_pos_true(2, i), est(2, i)], '-', ...
                'Color', [0.2, 0.2, 0.2, 0.35]);
        end
    end
    legend('Anchors', 'Targets (true)', 'Targets (LS est)', 'Location', 'best');
else
    legend('Anchors', 'Targets (true)', 'Location', 'best');
end

xlabel('x (m)');
ylabel('y (m)');
title('Noncooperative Baseline Topology');
hold off;
end
