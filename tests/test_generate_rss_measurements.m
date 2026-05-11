function test_generate_rss_measurements()
%TEST_GENERATE_RSS_MEASUREMENTS RSS 测量生成测试。
%
%   测试内容：
%     1. sigma_db = 0 时 d_tilde 接近真实距离
%     2. sigma_db > 0 时 d_tilde 仍为正
%     3. AT/TT 测量数量与 edges 对齐
%     4. 无 NaN/Inf（在合理范围内）

%% ========== 测试 1：sigma_db = 0 ==========
cfg = cfg_smoke();
cfg.model.sigma_db = 0;

net = generate_network(cfg);
edges = build_edges(net, cfg);
meas = generate_rss_measurements(net, edges, cfg);

% AT 测量数量对齐
assert(size(meas.rss_at, 1) == cfg.n_targets, 'rss_at 行数应等于 n_targets');
assert(size(meas.rss_at, 2) == cfg.n_anchors, 'rss_at 列数应等于 n_anchors');
assert(numel(meas.rss_at_vec) == edges.n_at, 'rss_at_vec 长度应等于 AT 边数');

% TT 测量数量对齐
assert(numel(meas.rss_tt_vec) == edges.n_tt, 'rss_tt_vec 长度应等于 TT 边数');

% sigma=0 时 d_tilde 应接近真实距离（对 AT 边）
if edges.n_at > 0
    maxErr = max(abs(meas.d_tilde_at_vec - meas.d_true_at_vec));
    assert(maxErr < 1e-6, sprintf('sigma=0 AT d_tilde 误差: %g', maxErr));
end

fprintf('  [PASS] sigma_db = 0\n');

%% ========== 测试 2：sigma_db > 0 ==========
cfg2 = cfg_smoke();
cfg2.model.sigma_db = 3;

net2 = generate_network(cfg2);
edges2 = build_edges(net2, cfg2);
meas2 = generate_rss_measurements(net2, edges2, cfg2);

% d_tilde 必须为正
assert(all(meas2.d_tilde_at_vec > 0), 'sigma>0 时 d_tilde_at_vec 必须全部为正');
if edges2.n_tt > 0
    assert(all(meas2.d_tilde_tt_vec > 0), 'sigma>0 时 d_tilde_tt_vec 必须全部为正');
end

% RSS 不应有 NaN（在 AT 矩阵中，有效边位置）
assert(all(isfinite(meas2.rss_at_vec)), 'rss_at_vec 不应有 NaN');

fprintf('  [PASS] sigma_db > 0\n');

%% ========== 测试 3：字段完整性 ==========
assert(isfield(meas, 'rss_at'), 'meas 必须包含 rss_at');
assert(isfield(meas, 'rss_tt'), 'meas 必须包含 rss_tt');
assert(isfield(meas, 'd_tilde_at'), 'meas 必须包含 d_tilde_at');
assert(isfield(meas, 'd_tilde_tt'), 'meas 必须包含 d_tilde_tt');
assert(isfield(meas, 'dist_true_at'), 'meas 必须包含 dist_true_at');
assert(isfield(meas, 'dist_true_tt'), 'meas 必须包含 dist_true_tt');
assert(isfield(meas, 'noise_at'), 'meas 必须包含 noise_at');
assert(isfield(meas, 'edge_at_idx'), 'meas 必须包含 edge_at_idx');
assert(isfield(meas, 'edge_tt_idx'), 'meas 必须包含 edge_tt_idx');

fprintf('  [PASS] field completeness\n');

fprintf('PASS: RSS measurement generation test passed\n');
end
