function plot_ouyang_fig3_anchors(stats)
%PLOT_OUYANG_FIG3_ANCHORS Plot RMSE vs anchor count for LS and SDP.
%
% Inputs:
%   stats : struct
%       Must contain anchors_list, rmse_ls, rmse_sdp.
% Outputs:
%   None.

if nargin < 1 || ~isstruct(stats)
    error('plot_ouyang_fig3_anchors:InvalidInput', 'stats struct is required.');
end

x = stats.anchors_list(:);
yLs = stats.rmse_ls(:);
ySdp = stats.rmse_sdp(:);

figure('Name', 'Ouyang2010 Fig3 Style: RMSE vs Anchors');
hold on;
grid on;
plot(x, yLs, '-o', 'Color', [0.1, 0.45, 0.85], 'LineWidth', 1.4, ...
    'MarkerFaceColor', [0.1, 0.45, 0.85]);
plot(x, ySdp, '-s', 'Color', [0.9, 0.45, 0.1], 'LineWidth', 1.4, ...
    'MarkerFaceColor', [0.9, 0.45, 0.1]);
xlabel('Number of anchors');
ylabel('RMSE (m)');
title('Ouyang 2010 Noncooperative: RMSE vs Anchors');
legend('LS', 'SDP/CVX', 'Location', 'northeast');
hold off;
end
