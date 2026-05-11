function figPath = save_figure(fig, cfg, experimentName, plotName)
%SAVE_FIGURE 保存图片到 results/figures/ 目录。
%
%   文件命名规则：{实验名}_{图表名}_{时间戳}.png
%   自动创建目录（如果不存在）。
%
%   输入：
%     fig           — 图形句柄
%     cfg           — 配置结构体（含 io.results_dir）
%     experimentName — 实验名称（如 'formal_exp1_sigma'）
%     plotName       — 图表名称（如 'rmse_vs_sigma_db'）
%
%   输出：
%     figPath — 保存的图片文件路径
%
%   用法：figPath = save_figure(fig, cfg, 'exp1', 'rmse_vs_sigma');

if nargin < 4, plotName = 'plot'; end
if nargin < 3, experimentName = 'experiment'; end

%% 确定保存目录
figuresDir = 'results/figures';
if isstruct(cfg) && isfield(cfg, 'io') && isfield(cfg.io, 'results_dir')
    figuresDir = fullfile(cfg.io.results_dir, 'figures');
end
ensure_dir(figuresDir);

%% 生成文件名并保存
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
figPath = fullfile(figuresDir, sprintf('%s_%s_%s.png', experimentName, plotName, timestamp));
saveas(fig, figPath);
fprintf('图片已保存: %s\n', figPath);
end
