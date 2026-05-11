function test_rss_model()
%TEST_RSS_MODEL RSS 路径损耗模型和距离反演的单元测试。
%
%   测试内容：
%     1. 路径损耗模型在参考距离 d0 处的 RSS 值应等于 P0
%     2. RSS 应随距离增大而单调递减
%     3. 距离反演公式应能精确恢复原始距离（无噪声情况）
%     4. 测量生成后，反演距离应接近真实距离（在噪声容限内）
%     5. 所有反演距离应为正值

cfg = cfg_formal();
cfg = normalize_cfg(cfg);

%% 测试参考距离处的 RSS 值
d0 = cfg.model.d0;
P0 = cfg.model.P0;
beta = cfg.model.beta;

rss_at_d0 = P0 - 10 * beta * log10(d0 / d0);  % 应等于 P0
assert(abs(rss_at_d0 - P0) < 1e-10, 'd0 处的 RSS 必须等于 P0');

%% 测试路径损耗单调性（RSS 应随距离增大而减小）
dTest = [1, 5, 10, 50, 100];
rssTest = P0 - 10 * beta * log10(dTest / d0);
assert(all(diff(rssTest) < 0), 'RSS 必须随距离增大而单调递减');

%% 测试距离反演公式：d = d0 * 10^((P0 - rss) / (10*beta))
d_tilde = d0 * 10.^((P0 - rssTest) ./ (10 * beta));
assert(max(abs(d_tilde - dTest)) < 1e-6, '距离反演必须能恢复原始距离');

%% 测试测量生成
rng(cfg.seed, 'twister');
net = generate_network(cfg);
edges = build_edges(net, cfg);
meas = generate_rss_measurements(net, edges, cfg);

% 反演距离应接近真实距离（含噪声容限）
atErrors = abs(meas.d_tilde_at - meas.dist_true_at);
meanErr = mean(atErrors(:));
fprintf('  AT 边平均 |d_tilde - d_true|: %.4f m\n', meanErr);
% 在 sigma=3dB, beta=4 条件下，小区域的平均误差约 8m
assert(meanErr < 50, '距离反演误差过大');

% 所有反演距离必须为正值
assert(all(meas.d_tilde_at(:) > 0), 'd_tilde_at 必须为正值');

fprintf('test_rss_model passed.\n');
end
