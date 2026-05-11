%TIMES V1 快速实验包装器（n_mc=1）— 用于快速验证实验流程是否通畅。
%
%   使用 cfg_formal() 配置但将蒙特卡洛次数设为 1，运行完整的 4 组核心实验：
%     实验1：RMSE vs 噪声标准差 σ
%     实验2：RMSE vs 锚节点数量
%     实验3：RMSE vs 目标节点数量
%     实验4：RMSE vs 通信范围
%
%   用法：times
%
%   注意：这不是正式论文实验！仅用于快速检查流程。
%   正式实验请使用：
%     cfg = cfg_formal();
%     pack = run_formal_experiment_pack(cfg);

%% 初始化并配置快速实验
startup;
cfg = cfg_formal();           % 加载正式实验配置（100x100m, 6个方法）
cfg.exp.n_mc = 1;             % 覆盖为 1 次蒙特卡洛（快速验证）
cfg.exp.profile = 'quick';    % 标记为快速模式

fprintf('=== V1 快速实验包 (n_mc=1) ===\n');
fprintf('注意：这是快速验证，不是正式论文实验。\n');
fprintf('正式实验请使用：run_formal_experiment_pack(cfg_formal())\n\n');

%% 运行完整实验包
pack = run_formal_experiment_pack(cfg);
