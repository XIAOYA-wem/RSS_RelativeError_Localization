function test_evaluate_solution_failure_handling()
%TEST_EVALUATE_SOLUTION_FAILURE_HANDLING evaluate_solution 失败样本处理测试。
%
%   测试内容：
%     1. 构造一个 valid sol
%     2. 构造一个 cvx_failed sol
%     3. 构造一个 nan_output sol
%     4. 检查 evaluate_solution 不报错
%     5. 检查失败样本状态被保留
%     6. 检查 RMSE / valid 逻辑合理

cfg = cfg_smoke();
net = generate_network(cfg);
edges = build_edges(net, cfg);
nT = cfg.n_targets;

%% ========== 测试 1：valid sol ==========
sol_ok = struct();
sol_ok.method = 'test_ok';
sol_ok.target_pos_est = net.target_pos_true + randn(2, nT) * 0.5;
sol_ok.valid = true(1, nT);
sol_ok.status = 'ok_all_targets_valid';
sol_ok.runtime_sec = 1.0;
sol_ok.target_status = repmat({'ok'}, 1, nT);
sol_ok.target_runtime_sec = ones(1, nT);
sol_ok.cvx_status = repmat({'Solved'}, 1, nT);
sol_ok.fail_reason = '';
sol_ok.extra = struct();

stats_ok = evaluate_solution(sol_ok, net, cfg, edges);
assert(isfinite(stats_ok.rmse_valid), 'valid sol 应有有限 RMSE');
assert(stats_ok.failure_rate == 0, 'valid sol 失败率应为 0');
assert(stats_ok.valid_count == nT, 'valid sol 有效数应等于 nT');
fprintf('  [PASS] valid sol\n');

%% ========== 测试 2：cvx_failed sol ==========
sol_cvx = struct();
sol_cvx.method = 'test_cvx';
sol_cvx.target_pos_est = nan(2, nT);
sol_cvx.valid = false(1, nT);
sol_cvx.status = 'failed_all_targets_invalid';
sol_cvx.runtime_sec = 0.5;
sol_cvx.target_status = repmat({'cvx_error:SolverFailed'}, 1, nT);
sol_cvx.target_runtime_sec = zeros(1, nT);
sol_cvx.cvx_status = repmat({'Failed'}, 1, nT);
sol_cvx.fail_reason = 'cvx_error:SolverFailed';
sol_cvx.extra = struct();

stats_cvx = evaluate_solution(sol_cvx, net, cfg, edges);
assert(stats_cvx.failure_rate == 1, 'cvx_failed sol 失败率应为 1');
assert(stats_cvx.valid_count == 0, 'cvx_failed sol 有效数应为 0');
assert(stats_cvx.cvx_failure_rate > 0, 'cvx_failed sol cvx_failure_rate 应 > 0');
fprintf('  [PASS] cvx_failed sol\n');

%% ========== 测试 3：nan_output sol ==========
sol_nan = struct();
sol_nan.method = 'test_nan';
sol_nan.target_pos_est = nan(2, nT);
sol_nan.target_pos_est(:, 1) = net.target_pos_true(:, 1) + 0.1;  % 第一个目标有效
sol_nan.valid = true(1, nT);   % solver 认为全有效，但位置是 NaN
sol_nan.status = 'ok_all_targets_valid';
sol_nan.runtime_sec = 0.8;
sol_nan.target_status = repmat({'ok'}, 1, nT);
sol_nan.target_runtime_sec = ones(1, nT);
sol_nan.cvx_status = repmat({'Solved'}, 1, nT);
sol_nan.fail_reason = '';
sol_nan.extra = struct();

stats_nan = evaluate_solution(sol_nan, net, cfg, edges);
% evaluate_solution 应检测到 NaN 估计并标记为无效
assert(stats_nan.failure_rate > 0, 'nan_output sol 应有非零失败率（NaN 检测）');
assert(any(~stats_nan.valid_mask), 'nan_output sol 应有无效目标');
fprintf('  [PASS] nan_output sol\n');

%% ========== 测试 4：部分失败 ==========
sol_partial = struct();
sol_partial.method = 'test_partial';
sol_partial.target_pos_est = nan(2, nT);
sol_partial.target_pos_est(:, 1) = net.target_pos_true(:, 1);
sol_partial.target_pos_est(:, 2) = net.target_pos_true(:, 2);
sol_partial.valid = false(1, nT);
sol_partial.valid(1:2) = true;
sol_partial.status = 'ok_partial_targets_valid';
sol_partial.runtime_sec = 1.2;
sol_partial.target_status = [{'ok'}, {'ok'}, repmat({'cvx_error'}, 1, nT-2)];
sol_partial.target_runtime_sec = ones(1, nT);
sol_partial.cvx_status = repmat({'Solved'}, 1, nT);
sol_partial.fail_reason = '';
sol_partial.extra = struct();

stats_partial = evaluate_solution(sol_partial, net, cfg, edges);
assert(stats_partial.valid_count == 2, 'partial sol 有效数应为 2');
assert(stats_partial.failure_rate == (nT - 2) / nT, 'partial sol 失败率计算错误');
assert(isfinite(stats_partial.rmse_valid), 'partial sol 应有有限 RMSE');
fprintf('  [PASS] partial failure sol\n');

%% ========== 测试 5：失败样本不丢失 ==========
% 检查 err_per_target 对所有目标都有值（包括失败的）
assert(numel(stats_partial.err_per_target) == nT, 'err_per_target 长度应等于 nT');
assert(numel(stats_partial.valid_mask) == nT, 'valid_mask 长度应等于 nT');
fprintf('  [PASS] failure samples preserved\n');

fprintf('PASS: evaluate_solution failure handling test passed\n');
end
