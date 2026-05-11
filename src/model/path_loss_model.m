function rss = path_loss_model(cfg, d)
%PATH_LOSS_MODEL 对数距离路径损耗模型（不含噪声）。
%
%   计算无噪声的期望 RSS 值：
%     rss = P0 - 10 * beta * log10(d / d0)
%
%   物理含义：
%     P0   — 参考距离 d0 处的接收信号强度（dBm）
%     beta — 路径损耗指数：
%              beta=2 自由空间传播
%              beta=2~4 城市环境
%              beta=4~6 室内/密集环境
%     d0   — 参考距离（通常 1m）
%     d    — 发射端与接收端之间的实际距离
%
%   信号强度随距离对数衰减：距离每增大 10 倍，RSS 下降 10*beta dB。
%
%   输入：
%     cfg — 配置结构体（需包含 model.P0, model.beta, model.d0, model.d_min）
%     d   — 距离值（标量或数组）
%
%   输出：
%     rss — 无噪声 RSS 值（dBm），与 d 同尺寸
%
%   用法：rss = path_loss_model(cfg, d);

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_formal();
end
if nargin < 2
    error('path_loss_model:MissingInput', '必须提供距离输入 d。');
end

P0 = cfg.model.P0;         % 参考 RSS（dBm）
beta = cfg.model.beta;      % 路径损耗指数
d0 = cfg.model.d0;          % 参考距离（m）
dMin = cfg.model.d_min;     % 距离下界（避免 log10(0)）

dSafe = max(d, dMin);   % 确保距离不小于下界
rss = P0 - 10 * beta * log10(dSafe ./ d0);
end
