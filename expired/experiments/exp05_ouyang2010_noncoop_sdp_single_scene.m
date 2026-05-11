function out = exp05_ouyang2010_noncoop_sdp_single_scene()
%EXP05_OUYANG2010_NONCOOP_SDP_SINGLE_SCENE [旧版] 单场景 LS vs SDP 最小验证。
%
%   使用 Ouyang 2010 论文的参数设置，在单个场景上对比 LS 和 SDP 两种方法的定位精度。
%
%   实验边界：
%     - 仅非协作方法
%     - 仅 Ouyang 2010 SDP 基线
%     - 单目标、单场景
%     - 无蒙特卡洛扫描
%
%   输出：
%     out.true_pos      — 真实位置
%     out.ls_pos         — LS 估计位置
%     out.sdp_pos        — SDP 估计位置
%     out.ls_err         — LS 定位误差（米）
%     out.sdp_err        — SDP 定位误差（米）
%     out.cvx_status     — CVX 求解状态
%     out.sdp_runtime_sec — SDP 求解时间（秒）

cfg = cfg_default();
cfg.seed = 7;
cfg.sim.n_targets = 1;
cfg.sim.n_anchors = 6;
cfg.model.d0 = 1;
cfg.model.P0 = -40;  % L0 = 40 dB
cfg.model.beta = 3;  % gamma = 3
cfg.model.sigma_db = 3;

cfg.ouyang = struct();
cfg.ouyang.d0 = 1;
cfg.ouyang.L0 = 40;
cfg.ouyang.gamma = 3;

set_seed(cfg);
net = build_circle_anchor_network(cfg.sim.n_anchors, 20, [6; -4]);
meas = generate_rss_measurements(net, cfg);

%% 运行 LS 和 SDP 求解器
lsSol = solve_noncoop_ls(net, meas, cfg);
if cvx_check()
    sdpSol = solve_noncoop_sdp(net, meas, cfg, 1);
else
    sdpSol = struct();
    sdpSol.method = 'noncoop_ouyang2010_sdp_cvx';
    sdpSol.pos_est = [nan; nan];
    sdpSol.target_pos_est = [nan; nan];
    sdpSol.status = 'CVX_NOT_AVAILABLE';
    sdpSol.runtime_sec = nan;
end

%% 计算定位误差
truePos = net.target_pos_true(:, 1);
lsPos = lsSol.target_pos_est(:, 1);
sdpPos = sdpSol.pos_est;

lsErr = norm(lsPos - truePos);
sdpErr = norm(sdpPos - truePos);

fprintf('真实位置        : [%.4f, %.4f]\n', truePos(1), truePos(2));
fprintf('LS 估计         : [%.4f, %.4f]\n', lsPos(1), lsPos(2));
fprintf('SDP 估计        : [%.4f, %.4f]\n', sdpPos(1), sdpPos(2));
fprintf('LS 误差 (m)     : %.6f\n', lsErr);
if all(isfinite(sdpPos))
    fprintf('SDP 误差 (m)    : %.6f\n', sdpErr);
else
    fprintf('SDP 误差 (m)    : NaN\n');
end
fprintf('cvx_status      : %s\n', sdpSol.status);
if isfinite(sdpSol.runtime_sec)
    fprintf('SDP 运行时间 (s): %.4f\n', sdpSol.runtime_sec);
else
    fprintf('SDP 运行时间 (s): NaN\n');
end

plot_topology_ls_sdp_compare(net, lsPos, sdpPos, cfg);

out = struct();
out.true_pos = truePos;
out.ls_pos = lsPos;
out.sdp_pos = sdpPos;
out.ls_err = lsErr;
out.sdp_err = sdpErr;
out.cvx_status = sdpSol.status;
out.sdp_runtime_sec = sdpSol.runtime_sec;
out.cfg = cfg;
end
