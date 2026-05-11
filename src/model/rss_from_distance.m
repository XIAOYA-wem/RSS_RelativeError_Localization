function rss = rss_from_distance(cfg, d)
%RSS_FROM_DISTANCE 距离转 RSS — 带加性对数正态阴影噪声。
%
%   在无噪声路径损耗模型基础上叠加高斯阴影噪声：
%     rss = P0 - 10*beta*log10(d/d0) + sigma*randn()
%
%   阴影噪声在 dB 域服从零均值高斯分布，模拟实际环境中
%   由障碍物、多径效应等引起的信号随机波动。
%
%   输入：
%     cfg — 配置结构体（需包含 model.P0, model.beta, model.d0, model.sigma_db）
%     d   — 距离值（标量或数组）
%
%   输出：
%     rss — 含噪声的 RSS 测量值（dBm），与 d 同尺寸
%
%   用法：rss = rss_from_distance(cfg, d);

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_formal();
end

rssMean = path_loss_model(cfg, d);              % 无噪声期望 RSS
noise = cfg.model.sigma_db * randn(size(d));    % dB 域高斯噪声
rss = rssMean + noise;
end
