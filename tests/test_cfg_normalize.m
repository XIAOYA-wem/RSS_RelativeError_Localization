function test_cfg_normalize()
%TEST_CFG_NORMALIZE normalize_cfg 函数的向后兼容性和验证测试。
%
%   测试内容：
%     1. cfg_default（旧风格）经 normalize_cfg 处理后应包含新字段
%     2. cfg_formal（新风格）经 normalize_cfg 处理后字段应正确
%     3. cfg_smoke 经 normalize_cfg 处理后应包含所有必要字段
%     4. 旧风格 cfg.sim.* 参数应正确映射到新字段
%     5. 新字段名（target_list, comm_range_list, profile）应存在且有默认值
%     6. 向后兼容别名：targets_list → target_list
%     7. smoke profile 标识正确

%% 测试最小旧风格配置（cfg_default 已移入 expired/，用手动 struct 替代）
cfg1 = struct();
cfg1.sim = struct('side', 15, 'n_targets', 3, 'n_anchors', 4);
cfg1.model = struct('P0', -55, 'beta', 2, 'd0', 1, 'sigma_db', 3);
cfg1.seed = 42;
cfg1 = normalize_cfg(cfg1);
assert(isfield(cfg1, 'area'), 'normalize_cfg 必须添加 area 字段');
assert(isfield(cfg1, 'graph'), 'normalize_cfg 必须添加 graph 字段');
assert(isfield(cfg1, 'model'), 'normalize_cfg 必须添加 model 字段');
assert(isfield(cfg1, 'dim'), 'normalize_cfg 必须添加 dim 字段');

%% 测试 cfg_formal（新风格配置）
cfg2 = cfg_formal();
cfg2b = normalize_cfg(cfg2);
assert(cfg2b.dim == 2, 'dim 必须为 2');
assert(isequal(cfg2b.area, [0 100; 0 100]), 'area 必须为 [0 100; 0 100]');

%% 测试 cfg_smoke
cfg3 = cfg_smoke();
cfg3 = normalize_cfg(cfg3);
assert(cfg3.dim == 2);
assert(isfield(cfg3, 'graph'));
assert(isfield(cfg3, 'model'));

%% 测试旧风格 cfg.sim.* 参数映射
cfg4 = struct();
cfg4.sim = struct('side', 50, 'n_targets', 5, 'n_anchors', 4);
cfg4 = normalize_cfg(cfg4);
assert(cfg4.area(1,2) == 50, '旧版 sim.side 必须映射到 area');
assert(cfg4.n_targets == 5, '旧版 sim.n_targets 必须正确映射');

%% 测试新字段名（target_list, comm_range_list, profile）
cfg5 = cfg_formal();
cfg5 = normalize_cfg(cfg5);
assert(isfield(cfg5.exp.formal, 'target_list'), '必须包含 target_list 字段');
assert(isfield(cfg5.exp.formal, 'comm_range_list'), '必须包含 comm_range_list 字段');
assert(isfield(cfg5.exp, 'profile'), '必须包含 profile 字段');
assert(isequal(cfg5.exp.formal.target_list, [5 10 15 20]), 'target_list 默认值');
assert(isequal(cfg5.exp.formal.comm_range_list, [20 30 40 50 60 70]), 'comm_range_list 默认值');
assert(strcmp(cfg5.exp.profile, 'formal'), 'profile 必须为 formal');

%% 测试向后兼容别名：旧字段名 targets_list → 新字段名 target_list
cfg6 = struct();
cfg6.exp = struct();
cfg6.exp.formal = struct('targets_list', [3 6 9]);
cfg6 = normalize_cfg(cfg6);
assert(isfield(cfg6.exp.formal, 'target_list'), '别名必须创建 target_list 字段');
assert(isequal(cfg6.exp.formal.target_list, [3 6 9]), '别名必须复制值');

%% 测试 smoke profile 标识
cfg7 = cfg_smoke();
assert(strcmp(cfg7.exp.profile, 'smoke'), 'smoke profile 标识');

fprintf('test_cfg_normalize passed.\n');
end
