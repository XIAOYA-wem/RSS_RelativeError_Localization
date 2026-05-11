function run_gate1_tests()
%RUN_GATE1_TESTS V1 Gate 1 落地完整性检查测试入口。
%
%   依次运行所有 Gate 1 测试，全部通过时打印确认信息。
%
%   测试清单：
%     1. test_rss_roundtrip              — RSS 模型往返精度
%     2. test_network_layouts            — 节点部署布局
%     3. test_build_edges                — 边构建
%     4. test_graph_connectivity         — 图连通性
%     5. test_generate_rss_measurements  — RSS 测量生成
%     6. test_evaluate_solution_failure_handling — 失败样本处理
%     7. test_result_saving              — 结果保存
%     8. test_solver_output_contract     — Solver 输出契约（Gate 0.5）
%     9. test_cfg_normalize              — 配置标准化
%
%   用法：run_gate1_tests

fprintf('\n========== V1 Gate 1: 落地完整性检查 ==========\n\n');

tests = {
    'test_rss_roundtrip', ...
    'test_network_layouts', ...
    'test_build_edges', ...
    'test_graph_connectivity', ...
    'test_generate_rss_measurements', ...
    'test_evaluate_solution_failure_handling', ...
    'test_result_saving', ...
    'test_solver_output_contract', ...
    'test_cfg_normalize' ...
};

nPass = 0;
nFail = 0;
failList = {};

for i = 1:numel(tests)
    testName = tests{i};
    fprintf('\n--- [%d/%d] %s ---\n', i, numel(tests), testName);
    try
        eval(testName);
        nPass = nPass + 1;
    catch ME
        nFail = nFail + 1;
        failList{end+1} = testName; %#ok<AGROW>
        fprintf('  [FAIL] %s: %s\n', testName, ME.message);
    end
end

fprintf('\n========== 结果汇总 ==========\n');
fprintf('通过: %d / %d\n', nPass, numel(tests));
if nFail > 0
    fprintf('失败: %d\n', nFail);
    for i = 1:numel(failList)
        fprintf('  - %s\n', failList{i});
    end
    error('run_gate1_tests:Failed', 'V1 Gate 1 测试未全部通过。');
else
    fprintf('\nPASS: V1 Gate 1 landing checks passed\n');
end
end
