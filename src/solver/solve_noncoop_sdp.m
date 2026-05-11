function sol = solve_noncoop_sdp(net, meas, cfg, target_idx)
%SOLVE_NONCOOP_SDP 向后兼容薄包装 — 转发到 solve_noncoop_ouyang_sdprss。
%
%   旧版代码使用 solve_noncoop_sdp 作为函数名，V1 重命名为 solve_noncoop_ouyang_sdprss。
%   此包装器支持单目标提取，确保旧调用仍然有效。
%
%   输入：
%     net, meas, cfg — 同 solve_noncoop_ouyang_sdprss
%     target_idx     — 目标索引（默认 1，用于单目标兼容）
%
%   输出：
%     sol — 单目标解结构体（含 pos_est, status 等）
%
%   用法：sol = solve_noncoop_sdp(net, meas, cfg, 2);  % 提取第2个目标

if nargin < 4, target_idx = 1; end
if nargin < 3, cfg = cfg_formal(); end

%% 推断目标数量
if isfield(meas, 'rss') && ~isempty(meas.rss)
    nTargets = size(meas.rss, 1);
elseif isfield(meas, 'rss_at')
    nTargets = size(meas.rss_at, 1);
else
    nTargets = 1;
end

if target_idx < 1 || target_idx > nTargets
    sol = struct(); sol.status = 'invalid_target_idx'; return;
end

%% 运行完整求解器（处理所有目标），提取单目标结果
solFull = solve_noncoop_ouyang_sdprss(net, meas, cfg);
sol = struct();
sol.method = solFull.method;
sol.pos_est = solFull.target_pos_est(:, target_idx);
sol.target_pos_est = solFull.target_pos_est(:, target_idx);
sol.status = solFull.target_status{target_idx};
sol.runtime_sec = solFull.target_runtime_sec(target_idx);
sol.target_idx = target_idx;
end
