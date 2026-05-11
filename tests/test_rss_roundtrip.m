function test_rss_roundtrip()
%TEST_RSS_ROUNDTRIP RSS 模型往返精度测试。
%
%   测试内容：
%     1. sigma_db = 0 时 d_tilde 应精确恢复真实距离
%     2. 无 NaN / Inf
%     3. d_tilde 全部 > 0
%     4. 距离反演公式正确性

cfg = cfg_smoke();
cfg.model.sigma_db = 0;   % 无噪声，测试确定性往返

d = [1 2 5 10 20 50];

%% 距离 → RSS → 距离
rss = rss_from_distance(cfg, d);
d_back = distance_from_rss(cfg, rss);

%% 检查无 NaN
assert(all(~isnan(d_back)), 'd_back 不应包含 NaN');

%% 检查无 Inf
assert(all(isfinite(d_back)), 'd_back 不应包含 Inf');

%% 检查全部为正
assert(all(d_back > 0), 'd_back 必须全部 > 0');

%% 检查往返精度（sigma=0 时应精确到数值精度）
maxErr = max(abs(d_back - d));
assert(maxErr < 1e-10, sprintf('往返误差过大: %g（期望 < 1e-10）', maxErr));

%% 额外测试：path_loss_model 确定性
rss_pl = path_loss_model(cfg, d);
rss_rss = rss_from_distance(cfg, d);   % sigma=0 时应等于 path_loss_model
maxErr2 = max(abs(rss_rss - rss_pl));
assert(maxErr2 < 1e-12, sprintf('sigma=0 时 rss_from_distance 应等于 path_loss_model，误差: %g', maxErr2));

fprintf('PASS: RSS roundtrip test passed\n');
end
