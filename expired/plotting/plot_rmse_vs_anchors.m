function plot_rmse_vs_anchors(stats, cfg)
%PLOT_RMSE_VS_ANCHORS Plot RMSE versus anchor count.
%
% Inputs:
%   stats : struct
%       Statistics container with anchors_list/rmse_mean/rmse_std.
%   cfg : struct
%       Plot configuration (optional).
% Outputs:
%   None.

if nargin < 1 || ~isstruct(stats)
    error('plot_rmse_vs_anchors:InvalidInput', 'stats struct is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default(); %#ok<NASGU>
end

x = stats.anchors_list(:);
y = stats.rmse_mean(:);

figure('Name', 'RMSE vs Anchors');
hold on;
grid on;

if isfield(stats, 'rmse_std') && numel(stats.rmse_std) == numel(y)
    e = stats.rmse_std(:);
    errorbar(x, y, e, '-o', 'Color', [0.1, 0.35, 0.85], ...
        'MarkerFaceColor', [0.1, 0.35, 0.85], 'LineWidth', 1.2);
else
    plot(x, y, '-o', 'Color', [0.1, 0.35, 0.85], ...
        'MarkerFaceColor', [0.1, 0.35, 0.85], 'LineWidth', 1.2);
end

xlabel('Number of anchors');
ylabel('RMSE (m)');
title('Noncooperative LS Baseline: RMSE vs Anchors');
hold off;
end
