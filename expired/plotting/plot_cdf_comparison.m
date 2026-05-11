function plot_cdf_comparison(stats, cfg)
%PLOT_CDF_COMPARISON Plot empirical CDF of baseline localization errors.
%
% Inputs:
%   stats : struct
%       Statistics container. Supports:
%       - stats.sample.stats.err_per_target
%       - or stats.err_per_target
%   cfg : struct
%       Plot configuration.
% Outputs:
%   None.

if nargin < 1 || ~isstruct(stats)
    error('plot_cdf_comparison:InvalidInput', 'stats struct is required.');
end
if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_default();
end

if isfield(stats, 'sample') && isfield(stats.sample, 'stats') && isfield(stats.sample.stats, 'err_per_target')
    err = stats.sample.stats.err_per_target(:);
elseif isfield(stats, 'err_per_target')
    err = stats.err_per_target(:);
else
    error('plot_cdf_comparison:MissingErrorData', 'No error samples found in stats.');
end

err = err(isfinite(err));
err = sort(err(:));
n = numel(err);
x = err;
f = (1:n)' ./ n;

figure('Name', 'Error CDF');
hold on;
grid on;
plot(x, f, '-', 'Color', [0.1, 0.55, 0.2], 'LineWidth', 1.4);
xlabel('Localization error (m)');
ylabel('CDF');
title('Noncooperative LS Baseline: Error CDF');
legend('LS baseline', 'Location', 'southeast');
hold off;
end
