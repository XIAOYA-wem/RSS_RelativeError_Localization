function d = distance_from_rss(cfg, rss)
%DISTANCE_FROM_RSS RSS 转距离 — 路径损耗模型的逆变换。
%
%   从 RSS 测量值反推距离（距离估计）：
%     d = d0 * 10^((P0 - rss) / (10*beta))
%
%   推导过程：
%     rss = P0 - 10*beta*log10(d/d0)
%     => P0 - rss = 10*beta*log10(d/d0)
%     => log10(d/d0) = (P0 - rss) / (10*beta)
%     => d = d0 * 10^((P0 - rss) / (10*beta))
%
%   注意：由于阴影噪声的存在，d_tilde 是真实距离的有偏估计。
%   在高噪声环境下，估计误差可能较大。
%
%   输入：
%     cfg — 配置结构体（需包含 model.P0, model.beta, model.d0）
%     rss — RSS 测量值（dBm，标量或数组）
%
%   输出：
%     d — 估计距离（m），与 rss 同尺寸
%
%   用法：d = distance_from_rss(cfg, rss);

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_formal();
end
if nargin < 2
    error('distance_from_rss:MissingInput', '必须提供 RSS 输入。');
end

P0 = cfg.model.P0;
beta = cfg.model.beta;
d0 = cfg.model.d0;

d = d0 .* 10 .^ ((P0 - rss) ./ (10 * beta));
end
