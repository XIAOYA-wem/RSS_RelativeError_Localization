function test_noncoop_solver_legacy()
%TEST_NONCOOP_SOLVER_LEGACY [旧版] 非协作求解器的最小契约测试。
%   使用旧版 cfg_default（15x15m, P0=-55, beta=2）和旧版 API 签名。
%   V1 版本的求解器测试请使用 test_solvers_contract.m。
%
%   测试内容：
%     1. LS 求解器返回 target_pos_est 和 valid 字段，且维度正确
%     2. LSRE-SDP 求解器（如果 CVX 可用）返回同样格式的输出

cfg = cfg_default();
set_seed(cfg);

net = generate_network(cfg);
meas = generate_rss_measurements(net, cfg);
nTargets = size(meas.rss, 1);

%% 测试 LS 求解器的输出契约
solLs = solve_noncoop_ls(net, meas, cfg);
assert(isfield(solLs, 'target_pos_est'), 'LS 必须返回 target_pos_est 字段。');
assert(isfield(solLs, 'valid'), 'LS 必须返回 valid 字段。');
assert(isequal(size(solLs.target_pos_est), [2, nTargets]), ...
    'LS 的 target_pos_est 必须是 2xNtargets 矩阵。');
assert(isequal(size(solLs.valid), [1, nTargets]), ...
    'LS 的 valid 必须是 1xNtargets 向量。');

if ~cvx_check()
    fprintf('test_noncoop_solver: 跳过 LSRE-SDP 检查（CVX 不可用）。\n');
    return;
end

%% 测试 LSRE-SDP 求解器的输出契约
solLsre = solve_noncoop_lsre_sdp(net, meas, cfg);
assert(isfield(solLsre, 'target_pos_est'), 'LSRE-SDP 必须返回 target_pos_est 字段。');
assert(isfield(solLsre, 'valid'), 'LSRE-SDP 必须返回 valid 字段。');
assert(isequal(size(solLsre.target_pos_est), [2, nTargets]), ...
    'LSRE-SDP 的 target_pos_est 必须是 2xNtargets 矩阵。');
assert(isequal(size(solLsre.valid), [1, nTargets]), ...
    'LSRE-SDP 的 valid 必须是 1xNtargets 向量。');

fprintf('test_noncoop_solver passed.\n');
end
