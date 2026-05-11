function sol = solve_noncoop_ls(net, meas, cfg)
%SOLVE_NONCOOP_LS 向后兼容薄包装 — 转发到 solve_noncoop_lls。
%
%   旧版代码使用 solve_noncoop_ls 作为函数名，V1 重命名为 solve_noncoop_lls。
%   此包装器确保旧调用仍然有效。
%
%   用法：sol = solve_noncoop_ls(net, meas, cfg);
%   等价于：sol = solve_noncoop_lls(net, meas, cfg);

if nargin < 3, cfg = cfg_formal(); end
sol = solve_noncoop_lls(net, meas, cfg);
end
