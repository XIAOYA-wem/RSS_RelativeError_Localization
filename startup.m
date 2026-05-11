%STARTUP 项目初始化脚本 — 将所有子目录加入 MATLAB 搜索路径。
%
%   在运行任何实验、测试或演示之前，必须先执行此脚本。
%   它会自动将 src/、config/、experiments/、tests/ 等目录加入路径，
%   并确保 results/ 下的输出目录存在。
%
%   用法：startup
%
%   注意：所有 V1 之前的过期代码已统一归档至 expired/ 目录，
%   此脚本不会将 expired/ 加入路径，以避免旧版代码与 V1 代码产生冲突。

%% 获取项目根目录
rootDir = fileparts(mfilename('fullpath'));
addpath(rootDir);
addpath(fullfile(rootDir, 'config'));

%% 核心源代码路径
% src/ 包含仿真、模型、求解器、指标、IO、绘图、工具等所有核心模块
addpath(fullfile(rootDir, 'src'));
addpath(fullfile(rootDir, 'src', 'sim'));       % 仿真场景生成（网络、节点、边、RSS测量）
addpath(fullfile(rootDir, 'src', 'model'));     % 信号传播模型（路径损耗、距离-RSS转换）
addpath(fullfile(rootDir, 'src', 'solver'));    % 求解器根目录（含薄包装函数）
addpath(fullfile(rootDir, 'src', 'solver', 'baseline')); % 基线方法（LLS、WLS）
addpath(fullfile(rootDir, 'src', 'solver', 'sdprss'));   % Ouyang SDP-RSS 方法
addpath(fullfile(rootDir, 'src', 'solver', 'tomic'));    % Tomic SOCP/SDP 方法
addpath(fullfile(rootDir, 'src', 'solver', 'ding'));     % Ding MLE-SDP 方法
addpath(fullfile(rootDir, 'src', 'solver', 'lsre'));     % Wang LSRE-SDP 方法（论文核心）
addpath(fullfile(rootDir, 'src', 'graph'));     % 图结构相关函数
addpath(fullfile(rootDir, 'src', 'metrics'));   % 评估指标（RMSE、失败率、CDF等）
addpath(fullfile(rootDir, 'src', 'io'));        % 输入输出（保存/加载结果、生成运行ID）
addpath(fullfile(rootDir, 'src', 'utils'));     % 工具函数（随机种子、目录创建、CVX检查）
addpath(fullfile(rootDir, 'src', 'plotting'));  % 绘图函数（RMSE曲线、CDF对比、拓扑图等）

%% 实验脚本路径
addpath(fullfile(rootDir, 'experiments'));              % 实验根目录（含 run_formal_experiment_pack）
addpath(fullfile(rootDir, 'experiments', 'core'));      % 4个核心正式实验（sigma/anchor/target/comm_range扫描）
addpath(fullfile(rootDir, 'experiments', 'deployment')); % 部署方式实验（锚节点/目标节点布局对比）
addpath(fullfile(rootDir, 'experiments', 'algorithms')); % 算法对比实验
addpath(fullfile(rootDir, 'experiments', 'cooperation')); % 协作相关实验
addpath(fullfile(rootDir, 'experiments', 'stability'));   % 稳定性实验（CVX状态、误差分布、失败率）
addpath(fullfile(rootDir, 'experiments', 'demo'));        % 演示实验

%% 测试路径
addpath(fullfile(rootDir, 'tests'));

%% CVX 凸优化工具箱
% CVX 是第三方依赖，提供 SDP/SOCP 求解能力（SDPT3 求解器）
% 如果 cvx/ 目录存在则自动加入路径
cvxDir = fullfile(rootDir, 'cvx', 'cvx');
if exist(cvxDir, 'dir')
    addpath(cvxDir);
end

%% 确保实验输出目录存在
% results/raw/     — .mat 原始数据文件
% results/tables/  — .csv 汇总表格
% results/figures/ — 生成的图片
% results/reports/ — 实验报告
ensure_dir(fullfile(rootDir, 'results'));
ensure_dir(fullfile(rootDir, 'results', 'raw'));
ensure_dir(fullfile(rootDir, 'results', 'tables'));
ensure_dir(fullfile(rootDir, 'results', 'figures'));
ensure_dir(fullfile(rootDir, 'results', 'reports'));
