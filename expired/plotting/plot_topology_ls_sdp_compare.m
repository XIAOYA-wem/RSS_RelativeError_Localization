function plot_topology_ls_sdp_compare(net, pos_ls, pos_sdp, cfg)
%PLOT_TOPOLOGY_LS_SDP_COMPARE Plot single-scene LS vs SDP estimates.
%
% Inputs:
%   net : struct
%       Must contain anchor_pos and target_pos_true.
%   pos_ls : 2x1
%       LS estimate.
%   pos_sdp : 2x1
%       SDP estimate.
%   cfg : struct (optional)
%       Plot settings.
% Outputs:
%   None.

if nargin < 4 || ~isstruct(cfg)
    cfg = cfg_default();
end

figure('Name', 'Single-Scene LS vs SDP');
hold on;
axis equal;
grid on;

scatter(net.anchor_pos(1, :), net.anchor_pos(2, :), 80, '^', ...
    'MarkerFaceColor', [0.85, 0.10, 0.10], 'MarkerEdgeColor', 'k');
scatter(net.target_pos_true(1, :), net.target_pos_true(2, :), 90, 'o', ...
    'MarkerFaceColor', [0.10, 0.35, 0.90], 'MarkerEdgeColor', 'none');
scatter(pos_ls(1), pos_ls(2), 80, 'x', ...
    'MarkerEdgeColor', [0.10, 0.65, 0.20], 'LineWidth', 1.8);
scatter(pos_sdp(1), pos_sdp(2), 80, 'd', ...
    'MarkerFaceColor', [0.95, 0.65, 0.10], 'MarkerEdgeColor', 'k');

if isfield(cfg, 'plot') && isfield(cfg.plot, 'show_error_lines') && cfg.plot.show_error_lines
    pTrue = net.target_pos_true(:, 1);
    plot([pTrue(1), pos_ls(1)], [pTrue(2), pos_ls(2)], '-', 'Color', [0.15, 0.6, 0.2, 0.5]);
    plot([pTrue(1), pos_sdp(1)], [pTrue(2), pos_sdp(2)], '-', 'Color', [0.9, 0.55, 0.05, 0.5]);
end

xlabel('x (m)');
ylabel('y (m)');
title('Ouyang 2010 Noncooperative Single Scene: LS vs SDP');
legend('Anchors', 'True target', 'LS estimate', 'SDP estimate', 'Location', 'best');
hold off;
end
