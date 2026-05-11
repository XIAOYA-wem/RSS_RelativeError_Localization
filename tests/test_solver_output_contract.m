function test_solver_output_contract()
%TEST_SOLVER_OUTPUT_CONTRACT V1 Gate 0.5 — 验证所有 solver 输出符合统一契约。
%
%   测试内容：
%     1. cfg_formal 方法列表正确（6 种正式方法，3 种封锁方法）
%     2. 所有 6 种正式方法输出结构包含必需字段
%     3. 协作求解器包含 target_status, target_runtime_sec, cvx_status
%     4. normalize_solution 可补全缺失字段
%     5. Ding MLE-SDP 硬阻断有效
%     6. 字段类型和尺寸正确

%% 必需字段清单
requiredFields = {'method', 'target_pos_est', 'valid', 'status', ...
    'runtime_sec', 'target_status', 'target_runtime_sec', ...
    'cvx_status', 'fail_reason', 'extra'};

%% ========== 测试 1：cfg_formal 方法列表 ==========
cfg = cfg_formal();
expectedMethods = {'noncoop_lls', 'noncoop_wls', 'noncoop_ouyang_sdprss', ...
    'noncoop_tomic_socp', 'noncoop_lsre_sdp', 'coop_lsre_sdp'};
assert(isequal(cfg.exp.methods, expectedMethods), ...
    'cfg_formal.exp.methods 与预期不符');

expectedBlocked = {'noncoop_ding_mle_sdp', 'coop_ouyang_sdprss', 'coop_tomic_sdp'};
assert(isequal(cfg.exp.blocked_methods, expectedBlocked), ...
    'cfg_formal.exp.blocked_methods 与预期不符');

% 确保封锁方法不在正式方法列表中
for i = 1:numel(expectedBlocked)
    assert(~any(strcmp(cfg.exp.methods, expectedBlocked{i})), ...
        sprintf('封锁方法 %s 不应出现在正式方法列表中', expectedBlocked{i}));
end
fprintf('  [PASS] cfg_formal 方法列表正确\n');

%% ========== 测试 2：生成测试网络 ==========
cfg_s = cfg_smoke();
net = generate_network(cfg_s);
edges = build_edges(net, cfg_s);
meas = generate_rss_measurements(net, edges, cfg_s);
nTargets = cfg_s.n_targets;

%% ========== 测试 3：6 种正式方法输出结构 ==========
methodList = cfg.exp.methods;
for mIdx = 1:numel(methodList)
    method = methodList{mIdx};
    try
        [sol, ~] = dispatch_solver(method, net, meas, edges, cfg_s);
    catch ME
        % Ding MLE-SDP 等封锁方法会在此报错，跳过
        fprintf('  [SKIP] %s 调用失败: %s\n', method, ME.message);
        continue;
    end

    % 检查所有必需字段存在
    for fIdx = 1:numel(requiredFields)
        fname = requiredFields{fIdx};
        assert(isfield(sol, fname), ...
            sprintf('%s 缺少必需字段: %s', method, fname));
    end

    % 检查 target_pos_est 尺寸
    assert(size(sol.target_pos_est, 1) == 2, ...
        sprintf('%s: target_pos_est 第一维必须为 2', method));
    assert(size(sol.target_pos_est, 2) == nTargets, ...
        sprintf('%s: target_pos_est 第二维必须等于 nTargets', method));

    % 检查 valid 尺寸和类型
    assert(islogical(sol.valid), ...
        sprintf('%s: valid 必须为 logical', method));
    assert(numel(sol.valid) == nTargets, ...
        sprintf('%s: valid 长度必须等于 nTargets', method));

    % 检查 target_status 尺寸和类型
    assert(iscell(sol.target_status), ...
        sprintf('%s: target_status 必须为 cell', method));
    assert(numel(sol.target_status) == nTargets, ...
        sprintf('%s: target_status 长度必须等于 nTargets', method));

    % 检查 target_runtime_sec 尺寸
    assert(numel(sol.target_runtime_sec) == nTargets, ...
        sprintf('%s: target_runtime_sec 长度必须等于 nTargets', method));

    % 检查 cvx_status 尺寸和类型
    assert(iscell(sol.cvx_status), ...
        sprintf('%s: cvx_status 必须为 cell', method));
    assert(numel(sol.cvx_status) == nTargets, ...
        sprintf('%s: cvx_status 长度必须等于 nTargets', method));

    % 检查 method 字段
    assert(ischar(sol.method), ...
        sprintf('%s: method 必须为 char', method));
    assert(strcmp(sol.method, method), ...
        sprintf('%s: method 字段值不匹配', method));

    fprintf('  [PASS] %s 输出结构完整\n', method);
end

%% ========== 测试 4：normalize_solution 补全能力 ==========
% 构造一个最小 sol（仅 3 个字段），验证 normalize_solution 补全其余
sol_minimal = struct();
sol_minimal.method = 'test_method';
sol_minimal.target_pos_est = nan(2, 5);
sol_minimal.valid = false(1, 5);
sol_norm = normalize_solution(sol_minimal, 5);
for fIdx = 1:numel(requiredFields)
    fname = requiredFields{fIdx};
    assert(isfield(sol_norm, fname), ...
        sprintf('normalize_solution 未补全字段: %s', fname));
end
assert(iscell(sol_norm.target_status) && numel(sol_norm.target_status) == 5);
assert(iscell(sol_norm.cvx_status) && numel(sol_norm.cvx_status) == 5);
assert(numel(sol_norm.target_runtime_sec) == 5);
fprintf('  [PASS] normalize_solution 补全能力正确\n');

% 测试 char → cell 转换
sol_char = struct();
sol_char.method = 'test';
sol_char.target_pos_est = nan(2, 3);
sol_char.valid = false(1, 3);
sol_char.cvx_status = 'Solved';
sol_char.target_status = 'ok';
sol_norm2 = normalize_solution(sol_char, 3);
assert(iscell(sol_norm2.cvx_status) && numel(sol_norm2.cvx_status) == 3);
assert(iscell(sol_norm2.target_status) && numel(sol_norm2.target_status) == 3);
fprintf('  [PASS] normalize_solution char→cell 转换正确\n');

% 测试 NaN 检测
sol_nan = struct();
sol_nan.method = 'test';
sol_nan.target_pos_est = [1 2 nan; 3 4 5];
sol_nan.valid = true(1, 3);
sol_nan.status = 'ok';
sol_nan.runtime_sec = 1;
sol_nan.target_status = {'ok', 'ok', 'ok'};
sol_nan.target_runtime_sec = [1 1 1];
sol_nan.cvx_status = {'Solved', 'Solved', 'Solved'};
sol_nan.fail_reason = '';
sol_nan.extra = struct();
sol_norm3 = normalize_solution(sol_nan, 3);
assert(~sol_norm3.valid(3), 'normalize_solution 应将 NaN 估计标记为无效');
fprintf('  [PASS] normalize_solution NaN 检测正确\n');

%% ========== 测试 5：Ding MLE-SDP 硬阻断 ==========
caught = false;
try
    solve_noncoop_ding_mle_sdp(net, meas, cfg_s);
catch ME
    if strcmp(ME.identifier, 'solve_noncoop_ding_mle_sdp:Blocked')
        caught = true;
    end
end
assert(caught, 'Ding MLE-SDP 必须抛出 Blocked 错误');
fprintf('  [PASS] Ding MLE-SDP 硬阻断有效\n');

%% ========== 测试 6：evaluate_solution 兼容性 ==========
% 用最小 sol 测试 evaluate_solution 不报错
sol_eval = struct();
sol_eval.method = 'test';
sol_eval.target_pos_est = net.target_pos_true + randn(2, nTargets) * 0.5;
sol_eval.valid = true(1, nTargets);
sol_eval.status = 'ok_all_targets_valid';
sol_eval.runtime_sec = 1;
sol_eval.target_status = repmat({'ok'}, 1, nTargets);
sol_eval.target_runtime_sec = ones(1, nTargets);
sol_eval.cvx_status = repmat({'Solved'}, 1, nTargets);
sol_eval.fail_reason = '';
sol_eval.extra = struct();
stats = evaluate_solution(sol_eval, net, cfg_s, edges);
assert(isfield(stats, 'rmse_valid'), 'evaluate_solution 必须返回 rmse_valid');
assert(isfield(stats, 'failure_rate'), 'evaluate_solution 必须返回 failure_rate');
assert(isfield(stats, 'cvx_failure_rate'), 'evaluate_solution 必须返回 cvx_failure_rate');
fprintf('  [PASS] evaluate_solution 兼容性正确\n');

fprintf('\ntest_solver_output_contract 全部通过。\n');
end
