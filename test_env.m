%TEST_ENV 环境检测脚本 — 验证 MATLAB 环境是否满足项目运行要求。
%
%   检查以下内容：
%     1. MATLAB 版本
%     2. CVX 凸优化工具箱是否可用
%     3. 基本矩阵运算是否正常
%
%   用法：test_env

disp('=== MATLAB 环境检测 ===');

%% 显示 MATLAB 版本
disp(['MATLAB 版本: ', version]);

%% 测试基本矩阵运算
a = rand(3);
disp('随机 3x3 矩阵:');
disp(a);

%% 检测 CVX 工具箱
disp('--- CVX 工具箱检测 ---');
if exist('cvx_begin', 'file')
    disp('CVX 工具箱: 可用');
else
    disp('CVX 工具箱: 不可用（SDP/SOCP 方法将无法运行）');
end

disp('=== 环境检测完成 ===');
