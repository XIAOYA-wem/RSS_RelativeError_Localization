function test_formal_experiment_pack_smoke()
%TEST_FORMAL_EXPERIMENT_PACK_SMOKE 正式实验包的冒烟测试。
%
%   以 n_mc=1 和最少的扫描值运行每个核心实验，验证：
%     1. 实验能正常运行并产生结果文件
%     2. 汇总表结构正确（包含必要的列）
%
%   此测试需要 CVX 工具箱可用。如果 CVX 不可用，则跳过测试。

if ~cvx_check()
    fprintf('test_formal_experiment_pack_smoke: 跳过（CVX 不可用）。\n');
    return;
end

cfg = cfg_smoke();
cfg = normalize_cfg(cfg);

%% 使用少量非协作方法以加速测试
cfg.exp.methods = {'noncoop_lls', 'noncoop_wls', 'noncoop_lsre_sdp'};
cfg.exp.n_mc = 1;

%% 测试 sigma 扫描（2 个值）
fprintf('  测试 sigma 扫描...\n');
cfg1 = cfg;
cfg1.exp.formal.sigma_list = [2, 4];
out1 = exp_core_sigma_sweep(cfg1);
assert(isfield(out1, 'result_file') && exist(out1.result_file, 'file') == 2, 'sigma 扫描结果文件缺失');
assert(isfield(out1, 'table_file') && exist(out1.table_file, 'file') == 2, 'sigma 扫描表格文件缺失');

%% 测试锚节点数扫描（2 个值）
fprintf('  测试锚节点数扫描...\n');
cfg2 = cfg;
cfg2.exp.formal.anchor_list = [4, 6];
out2 = exp_core_anchor_count_sweep(cfg2);
assert(isfield(out2, 'result_file') && exist(out2.result_file, 'file') == 2, '锚节点扫描结果文件缺失');

%% 测试目标节点数扫描（2 个值）
fprintf('  测试目标节点数扫描...\n');
cfg3 = cfg;
cfg3.exp.formal.targets_list = [3, 5];
out3 = exp_core_target_count_sweep(cfg3);
assert(isfield(out3, 'result_file') && exist(out3.result_file, 'file') == 2, '目标节点扫描结果文件缺失');

%% 测试通信范围扫描（2 个值）
fprintf('  测试通信范围扫描...\n');
cfg4 = cfg;
cfg4.exp.formal.range_list = [30, 50];
out4 = exp_core_comm_range_sweep(cfg4);
assert(isfield(out4, 'result_file') && exist(out4.result_file, 'file') == 2, '通信范围扫描结果文件缺失');

%% 验证汇总表结构
tbl1 = out1.stats.summary_table;
assert(istable(tbl1), 'summary_table 必须是 table 类型');
assert(ismember('method', tbl1.Properties.VariableNames), '表格必须包含 method 列');
assert(ismember('sigma_db', tbl1.Properties.VariableNames), '表格必须包含 sigma_db 列');
assert(ismember('rmse', tbl1.Properties.VariableNames), '表格必须包含 rmse 列');

fprintf('test_formal_experiment_pack_smoke passed.\n');
end
