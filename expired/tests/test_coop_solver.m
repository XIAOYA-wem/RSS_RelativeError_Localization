function test_coop_solver_legacy()
%TEST_COOP_SOLVER_LEGACY [旧版] 协作 LSRE-SDP 求解器的防护栏测试。
%   使用旧版 cfg_default（15x15m, P0=-55, beta=2）和旧版 API 签名。
%   V1 版本的求解器测试请使用 test_solvers_contract.m。
%
%   测试内容：
%     1. 正常路径：协作求解器返回正确的输出格式
%     2. 不可达图防护栏：当图不连通时应返回 'graph_not_anchor_reachable'
%     3. CVX 不可用防护栏：当 CVX 不可用时应返回 'cvx_unavailable'

cfg = cfg_default();
set_seed(cfg);

net = generate_network(cfg);
meas = generate_rss_measurements(net, cfg);
nTargets = size(net.target_pos_true, 2);

%% 正常路径契约检查
sol = solve_coop_lsre_sdp(net, meas, cfg);
assert(isfield(sol, 'method'), '协作求解器必须返回 method 字段。');
assert(isfield(sol, 'target_pos_est'), '协作求解器必须返回 target_pos_est 字段。');
assert(isfield(sol, 'valid'), '协作求解器必须返回 valid 字段。');
assert(isfield(sol, 'status'), '协作求解器必须返回 status 字段。');
assert(isfield(sol, 'runtime_sec'), '协作求解器必须返回 runtime_sec 字段。');
assert(isequal(size(sol.target_pos_est), [2, nTargets]), ...
    '协作求解器的 target_pos_est 必须是 2xNtargets 矩阵。');
assert(isequal(size(sol.valid), [1, nTargets]), ...
    '协作求解器的 valid 必须是 1xNtargets 向量。');

%% 不可达图防护栏测试：移除所有 AT 边使图不连通
measUnreach = meas;
measUnreach.edge_at_idx = zeros(0, 2);
measUnreach.rss_at(:) = nan;
solUnreach = solve_coop_lsre_sdp(net, measUnreach, cfg);
assert(strcmp(solUnreach.status, 'graph_not_anchor_reachable'), ...
    '不连通图必须返回 graph_not_anchor_reachable 状态。');
assert(all(~solUnreach.valid), '不连通图必须返回全 false 的 valid。');
assert(all(isnan(solUnreach.target_pos_est(:))), ...
    '不连通图必须返回 NaN 的 target_pos_est。');

%% CVX 不可用防护栏测试
solNoCvx = run_with_forced_no_cvx(net, meas, cfg);
assert(strcmp(solNoCvx.status, 'cvx_unavailable') || strcmp(solNoCvx.status, 'graph_not_anchor_reachable'), ...
    'CVX 不可用时必须返回 cvx_unavailable（或图不连通时返回 graph_not_anchor_reachable）。');

if ~cvx_check()
    fprintf('test_coop_solver passed（CVX 不可用环境）。\n');
    return;
end

if strcmp(sol.status, 'graph_not_anchor_reachable')
    assert(~any(sol.valid), '不连通图不应将任何目标标记为有效。');
    fprintf('test_coop_solver passed（图不可达路径）。\n');
    return;
end

%% 正常求解路径验证
isSolved = strcmp(sol.status, 'ok_all_targets_valid');
isInaccurate = strcmp(sol.status, 'Inaccurate/Solved');
assert(isSolved || isInaccurate, '可连通图应返回已求解状态。');
assert(all(sol.valid), '已求解的协作运行应将所有目标标记为有效。');

fprintf('test_coop_solver passed.\n');
end

function sol = run_with_forced_no_cvx(net, meas, cfg)
%RUN_WITH_FORCED_NO_CVX 通过创建临时 cvx_check.m 存根模拟 CVX 不可用的情况。
tempDir = tempname;
mkdir(tempDir);
cleanup = onCleanup(@() cleanup_temp_dir(tempDir));

stubPath = fullfile(tempDir, 'cvx_check.m');
fid = fopen(stubPath, 'w');
assert(fid >= 0, '无法创建临时 cvx_check.m 存根文件。');
fprintf(fid, 'function tf = cvx_check()\n');
fprintf(fid, 'tf = false;\n');
fprintf(fid, 'end\n');
fclose(fid);

addpath(tempDir, '-begin');
clear solve_coop_lsre_sdp cvx_check;
sol = solve_coop_lsre_sdp(net, meas, cfg);
clear solve_coop_lsre_sdp cvx_check;
end

function cleanup_temp_dir(tempDir)
%CLEANUP_TEMP_DIR 清理临时目录。
if exist(tempDir, 'dir') ~= 7
    return;
end
if exist(tempDir, 'dir') == 7
    try
        rmpath(tempDir);
    catch
    end
end
delete(fullfile(tempDir, 'cvx_check.m'));
rmdir(tempDir);
end
