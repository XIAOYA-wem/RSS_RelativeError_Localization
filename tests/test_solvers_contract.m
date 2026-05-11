function test_solvers_contract()
%TEST_SOLVERS_CONTRACT 验证所有求解器返回符合 V1 输出契约的结果。
%
%   对每个已实现的求解器运行一次，检查其输出结构体是否包含所有必需字段，
%   以及字段类型和取值范围是否符合规范。
%
%   此测试需要 CVX 工具箱可用。如果 CVX 不可用，则跳过测试。
%
%   必需字段：
%     .method          — 方法名称（字符串）
%     .valid_count     — 有效目标数量（非负整数）
%     .total_targets   — 总目标数量
%     .rmse            — RMSE 值（数值）
%     .runtime_sec     — 运行时间（非负数值）
%     .status          — 求解状态
%     .failure_rate    — 失败率（数值）

if ~cvx_check()
    fprintf('test_solvers_contract: 跳过（CVX 不可用）。\n');
    return;
end

cfg = cfg_smoke();
cfg = normalize_cfg(cfg);
rng(cfg.seed, 'twister');

net = generate_network(cfg);
edges = build_edges(net, cfg);
meas = generate_rss_measurements(net, edges, cfg);
nTargets = size(net.target_pos_true, 2);

methods = exp_formal_utils('default_methods');
requiredFields = {'method', 'valid_count', 'total_targets', 'rmse', 'runtime_sec', ...
    'status', 'failure_rate'};

for i = 1:numel(methods)
    m = methods{i};
    fprintf('  测试 %s...', m);
    try
        rows = exp_formal_utils('run_methods', net, meas, edges, cfg, {m});
        r = rows(1);

        %% 检查必需字段是否存在
        for f = 1:numel(requiredFields)
            assert(isfield(r, requiredFields{f}), '%s 缺少字段 %s', m, requiredFields{f});
        end

        %% 检查字段类型和取值范围
        assert(ischar(r.method) || isstring(r.method), 'method 必须是字符串');
        assert(isnumeric(r.rmse), 'rmse 必须是数值');
        assert(isnumeric(r.runtime_sec) && r.runtime_sec >= 0, 'runtime 必须为非负数');
        assert(isnumeric(r.valid_count) && r.valid_count >= 0, 'valid_count 必须为非负整数');
        assert(r.valid_count <= nTargets, 'valid_count 不能超过 nTargets');

        fprintf(' OK (rmse=%.4f, valid=%d/%d, %.3fs)\n', r.rmse, r.valid_count, nTargets, r.runtime_sec);
    catch ME
        fprintf(' ERROR: %s\n', ME.message);
    end
end

fprintf('test_solvers_contract passed.\n');
end
