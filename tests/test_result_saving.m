function test_result_saving()
%TEST_RESULT_SAVING 结果保存功能测试。
%
%   测试内容：
%     1. 构造 mock raw_results 和 summary tables
%     2. 保存到临时目录
%     3. 检查文件存在
%     4. 清理临时目录

cfg = cfg_smoke();
cfg.io.results_dir = fullfile('results', 'test_gate1');

%% 构造 mock 数据
rawResults = struct();
rawResults.method_status = struct('method', {'LLS', 'LSRE'}, 'status', {'ok', 'ok'}, 'rmse', {1.2, 0.8});
rawResults.runtime_table = struct('method', {'LLS', 'LSRE'}, 'runtime_sec', {0.1, 2.5});
rawResults.connectivity_table = struct('n_at', {12, 12}, 'n_tt', {3, 3}, 'isolated', {0, 0});

summaryTable = struct('method', {'LLS', 'LSRE'}, 'rmse', {1.2, 0.8}, 'failure_rate', {0, 0});

%% 保存
runTag = 'test_gate1_run';
outPath = save_experiment_results(cfg, rawResults, summaryTable, runTag);

%% 检查文件存在
assert(exist(fullfile(outPath, 'config_used.mat'), 'file') == 2, 'config_used.mat 不存在');
assert(exist(fullfile(outPath, 'raw_results.mat'), 'file') == 2, 'raw_results.mat 不存在');
assert(exist(fullfile(outPath, 'summary_table.csv'), 'file') == 2, 'summary_table.csv 不存在');
assert(exist(fullfile(outPath, 'method_status_table.csv'), 'file') == 2, 'method_status_table.csv 不存在');
assert(exist(fullfile(outPath, 'runtime_table.csv'), 'file') == 2, 'runtime_table.csv 不存在');
assert(exist(fullfile(outPath, 'connectivity_table.csv'), 'file') == 2, 'connectivity_table.csv 不存在');

%% 检查 config 可加载
loaded = load(fullfile(outPath, 'config_used.mat'));
assert(isfield(loaded, 'cfg'), 'config_used.mat 应包含 cfg');

%% 清理
try rmdir(outPath, 's'); catch; end

fprintf('PASS: result saving test passed\n');
end
