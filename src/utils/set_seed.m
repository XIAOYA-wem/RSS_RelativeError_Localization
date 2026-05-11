function set_seed(cfg)
%SET_SEED 设置确定性随机种子 — 确保实验可复现。
%
%   使用 Mersenne Twister 算法（'twister'）锁定随机数发生器。
%   相同种子产生相同的随机序列，保证蒙特卡洛实验可复现。
%
%   输入：
%     cfg — 配置结构体（可选，含 cfg.seed 字段）
%
%   用法：set_seed(cfg);

if nargin < 1 || ~isstruct(cfg) || ~isfield(cfg, 'seed') || isempty(cfg.seed)
    seed = 1;   % 默认种子
else
    seed = cfg.seed;
end

rng(seed, 'twister');   % 锁定随机数发生器
end
