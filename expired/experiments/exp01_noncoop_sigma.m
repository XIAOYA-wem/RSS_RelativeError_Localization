function stats = exp01_noncoop_sigma(cfg)
%EXP01_NONCOOP_SIGMA [旧版] 非协作基线实验：RMSE vs 阴影噪声标准差。
%
%   使用旧版蒙特卡洛流程，扫描 sigma 值并绘制 RMSE 曲线。
%
%   输入：
%     cfg — 配置结构体（可选），默认使用 cfg_default()
%   输出：
%     stats — 实验统计结构体

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

cfg = sweep_sigma(cfg);
stats = run_montecarlo(cfg);
plot_rmse_vs_sigma(stats, cfg);
end
