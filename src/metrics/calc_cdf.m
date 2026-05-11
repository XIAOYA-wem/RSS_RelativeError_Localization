function [f, x] = calc_cdf(vals)
%CALC_CDF 计算经验累积分布函数（CDF）。
%
%   对输入样本排序后计算 F(x_i) = i / N。
%   这是经验 CDF 的无偏估计量。
%
%   输入：
%     vals — 样本向量（可包含 NaN/Inf，会被自动过滤）
%
%   输出：
%     x — 排序后的样本值（升序）
%     f — 对应的累积概率（0 ~ 1）
%
%   用法：[f, x] = calc_cdf(err_per_target);
%         plot(x, f);  % 绘制 CDF 曲线

if nargin < 1 || isempty(vals)
    f = [];
    x = [];
    return;
end

vals = vals(:);
vals = vals(isfinite(vals));   % 过滤 NaN 和 Inf
if isempty(vals)
    f = [];
    x = [];
    return;
end

x = sort(vals);        % 升序排序
n = numel(x);
f = (1:n)' / n;        % 经验 CDF：F(x_i) = i/N
end
