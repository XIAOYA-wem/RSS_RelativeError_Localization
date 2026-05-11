function plot_ouyang_fig2_sigma(stats)
%PLOT_OUYANG_FIG2_SIGMA Plot RMSE vs sigma for LS and SDP.
%
% Inputs:
%   stats : struct
%       Must contain sigma_list, rmse_ls, rmse_sdp.
% Outputs:
%   None.

if nargin < 1 || ~isstruct(stats)
    error('plot_ouyang_fig2_sigma:InvalidInput', 'stats struct is required.');
end

x = stats.sigma_list(:);
yLs = stats.rmse_ls(:);
ySdp = stats.rmse_sdp(:);

figure('Name', 'Ouyang2010 Fig2 Style: RMSE vs Sigma');
hold on;
grid on;
plot(x, yLs, '-o', 'Color', [0.1, 0.45, 0.85], 'LineWidth', 1.4, ...
    'MarkerFaceColor', [0.1, 0.45, 0.85]);
plot(x, ySdp, '-s', 'Color', [0.9, 0.45, 0.1], 'LineWidth', 1.4, ...
    'MarkerFaceColor', [0.9, 0.45, 0.1]);
xlabel('\sigma (dB)');
ylabel('RMSE (m)');
title('Ouyang 2010 Noncooperative: RMSE vs \sigma');
legend('LS', 'SDP/CVX', 'Location', 'northwest');
hold off;
end
