function figPath = plot_cdf_comparison(errCell, methodLabels, cfg)
%PLOT_CDF_COMPARISON 绘制多方法误差 CDF 对比图。
%
%   经验 CDF：F(x_i) = i / N，用于展示定位误差的分布特征。
%   左侧曲线表示误差小的方法性能更好。
%
%   输入：
%     errCell      — cell 数组，每个元素是一个方法的误差向量
%     methodLabels — cell 数组，方法名称标签
%     cfg          — 配置结构体（可选）
%
%   输出：
%     figPath — 保存的图片文件路径
%
%   用法：figPath = plot_cdf_comparison({err1, err2}, {'LLS', 'LSRE-SDP'}, cfg);

if nargin < 3 || ~isstruct(cfg)
    cfg = cfg_formal();
end

nMethods = numel(errCell);
colors = lines(nMethods);

%% 创建图形
fig = figure('Name', '误差 CDF 对比', 'Visible', 'off');
hold on; grid on;

%% 绘制每个方法的 CDF 曲线
for i = 1:nMethods
    err = errCell{i};
    err = err(isfinite(err));   % 过滤 NaN/Inf
    if isempty(err), continue; end
    err = sort(err);
    n = numel(err);
    cdf = (1:n) / n;   % 经验 CDF
    plot(err, cdf, '-', 'LineWidth', 1.6, 'Color', colors(i, :), ...
        'DisplayName', methodLabels{i});
end

xlabel('定位误差 (m)');
ylabel('CDF');
title('误差 CDF 对比');
legend('Location', 'southeast');
hold off;

figPath = save_figure(fig, cfg, 'cdf_comparison', 'error_cdf');
end
