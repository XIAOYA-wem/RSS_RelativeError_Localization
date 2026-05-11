function tf = cvx_check()
%CVX_CHECK 检查 CVX 凸优化工具箱是否可用。
%
%   检查 MATLAB 路径上是否存在 cvx_begin 和 cvx_setup 函数。
%   SDP/SOCP 类求解器需要 CVX 工具箱才能运行。
%
%   输出：
%     tf — 逻辑值，true 表示 CVX 可用
%
%   用法：
%     if cvx_check()
%         % 运行 SDP 求解器
%     else
%         fprintf('CVX 不可用\n');
%     end

tf = false;

%% 检查 cvx_begin 是否存在（.m 文件或 .mex 文件）
if exist('cvx_begin', 'file') == 2 || exist('cvx_begin', 'file') == 6
    tf = true;
    return;
end

%% 检查 cvx_setup 是否存在（备用检测）
if exist('cvx_setup', 'file') == 2 || exist('cvx_setup', 'file') == 6
    tf = true;
end
end
