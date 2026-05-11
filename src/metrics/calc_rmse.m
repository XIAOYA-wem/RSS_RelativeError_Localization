function [rmse, validCount, failCount] = calc_rmse(err)
%CALC_RMSE 计算 RMSE — 显式报告有效/失败样本数。
%
%   不会静默过滤 NaN，而是返回有效样本数供调用方判断。
%   仅对有限且非负的误差值计算 RMSE。
%
%   输入：
%     err — 误差向量（可包含 NaN/Inf）
%
%   输出：
%     rmse       — 均方根误差（无有效样本时返回 NaN）
%     validCount — 有效样本数（有限且非负）
%     failCount  — 失败样本数（NaN/Inf/负值）
%
%   用法：[rmse, validCount, failCount] = calc_rmse(err);

if nargin < 1 || isempty(err)
    rmse = nan;
    validCount = 0;
    failCount = 0;
    return;
end

err = err(:);
total = numel(err);
validMask = isfinite(err) & err >= 0;   % 有效：有限且非负
validCount = sum(validMask);
failCount = total - validCount;

if validCount == 0
    rmse = nan;
    return;
end

rmse = sqrt(mean(err(validMask) .^ 2));
end
