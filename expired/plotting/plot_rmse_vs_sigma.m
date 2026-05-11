function plot_rmse_vs_sigma(stats, cfg)
%PLOT_RMSE_VS_SIGMA Plot RMSE versus RSS shadowing sigma.
%
% Inputs:
%   stats : struct
%       Statistics container with sigma_list/rmse_mean/rmse_std.
%   cfg : struct
%       Plot configuration (optional).
% Outputs:
%   None.

if nargin < 1 || ~isstruct(stats)
    error('plot_rmse_vs_sigma:InvalidInput', 'stats struct is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default(); %#ok<NASGU>
end
if ~isfield(stats, 'sigma_list')
    error('plot_rmse_vs_sigma:MissingSigmaList', 'stats.sigma_list is required.');
end

x = stats.sigma_list(:);
y = stats.rmse_mean(:);

figure('Name', 'RMSE vs Sigma');
hold on;
grid on;

if isfield(stats, 'rmse_std') && numel(stats.rmse_std) == numel(y)
    e = stats.rmse_std(:);
    errorbar(x, y, e, '-o', 'Color', [0.85, 0.35, 0.1], ...
        'MarkerFaceColor', [0.85, 0.35, 0.1], 'LineWidth', 1.2);
else
    plot(x, y, '-o', 'Color', [0.85, 0.35, 0.1], ...
        'MarkerFaceColor', [0.85, 0.35, 0.1], 'LineWidth', 1.2);
end

xlabel('\sigma (dB)');
ylabel('RMSE (m)');
title('Noncooperative LS Baseline: RMSE vs Sigma');
hold off;
end
