function test_smoke()
%TEST_SMOKE V1 数据通路冒烟测试（含契约断言）。
%
%   测试完整的数据流：网络生成 → 边构建 → RSS 测量生成，
%   并对每一步的输出结构进行契约检查（字段存在性、维度一致性等）。
%
%   此测试不运行任何求解器，仅验证数据流水线的自洽性。

cfg = cfg_smoke();
cfg = normalize_cfg(cfg);
rng(cfg.seed, 'twister');

%% 测试网络生成
net = generate_network(cfg);
assert(isstruct(net), 'generate_network 必须返回结构体');
assert(size(net.anchor_pos, 1) == cfg.dim, 'anchor_pos 必须是 dim x N 矩阵');
assert(size(net.target_pos_true, 1) == cfg.dim, 'target_pos_true 必须是 dim x N 矩阵');

%% 测试边构建
edges = build_edges(net, cfg);
assert(isstruct(edges), 'build_edges 必须返回结构体');
assert(isfield(edges, 'at') && size(edges.at, 2) == 2, 'edges.at 必须是 Ex2 矩阵');
assert(isfield(edges, 'tt') && size(edges.tt, 2) == 2, 'edges.tt 必须是 Ex2 矩阵');
assert(isfield(edges, 'n_at') && isfield(edges, 'n_tt'), 'edges 必须包含 n_at/n_tt 字段');
assert(isfield(edges, 'connectivity'), 'edges 必须包含 connectivity 字段');

%% 测试 RSS 测量生成
meas = generate_rss_measurements(net, edges, cfg);
assert(isstruct(meas), 'generate_rss_measurements 必须返回结构体');

nTargets = size(net.target_pos_true, 2);
nAnchors = size(net.anchor_pos, 2);

%% 检查完整矩阵维度
assert(isequal(size(meas.rss_at), [nTargets, nAnchors]), 'rss_at 维度不匹配');
assert(isequal(size(meas.rss_tt), [nTargets, nTargets]), 'rss_tt 维度不匹配');
assert(isequal(size(meas.d_tilde_at), [nTargets, nAnchors]), 'd_tilde_at 维度不匹配');

%% 检查逐边向量长度
assert(numel(meas.rss_at_vec) == edges.n_at, 'rss_at_vec 长度不匹配');
assert(numel(meas.d_tilde_at_vec) == edges.n_at, 'd_tilde_at_vec 长度不匹配');

%% 检查连通性信息
assert(islogical(meas.isolated_target_mask) && numel(meas.isolated_target_mask) == nTargets, ...
    'isolated_target_mask 必须是 1xNtargets 的逻辑数组');

%% 检查边索引一致性
for k = 1:meas.n_edges_at
    t = edges.at(k, 1);
    a = edges.at(k, 2);
    assert(meas.edge_at_idx(k, 1) == t && meas.edge_at_idx(k, 2) == a, ...
        'edge_at_idx 在第 %d 行不匹配', k);
end

fprintf('test_smoke passed: V1 数据通路自洽。\n');
end
