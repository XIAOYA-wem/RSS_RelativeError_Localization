function meas = generate_rss_measurements(net, edges, cfg)
%GENERATE_RSS_MEASUREMENTS 生成 RSS 测量值 — 基于路径损耗模型为已有边生成带噪声的信号强度。
%
%   信号模型：rss = P0 - 10*beta*log10(d/d0) + sigma*randn()
%     P0   — 参考距离 d0 处的 RSS 值（dBm）
%     beta — 路径损耗指数（越大衰减越快）
%     d0   — 参考距离（m）
%     sigma — 对数正态阴影噪声标准差（dB）
%
%   距离逆变换（从 RSS 估计距离）：
%     d_tilde = d0 * 10^((P0 - rss) / (10*beta))
%
%   注意：此函数不构建边，边必须通过 build_edges() 预先构建。
%   向后兼容：支持 meas = generate_rss_measurements(net, cfg) 调用方式。
%
%   输入：
%     net   — 网络结构体（来自 generate_network）
%     edges — 边集合结构体（来自 build_edges）
%     cfg   — 配置结构体（需包含 model.P0, model.beta, model.d0, model.sigma_db）
%
%   输出：
%     meas — 测量值结构体，包含：
%       .rss_at      — n_targets x n_anchors AT RSS 全矩阵
%       .rss_tt      — n_targets x n_targets TT RSS 全矩阵（仅边上有值）
%       .d_tilde_at  — n_targets x n_anchors AT 逆距离估计
%       .d_tilde_tt  — n_targets x n_targets TT 逆距离估计
%       .rss_at_vec  — n_at x 1 AT RSS 向量（按边索引）
%       .rss_tt_vec  — n_tt x 1 TT RSS 向量（按边索引）
%       .noise_at    — AT 噪声分量
%       .noise_tt    — TT 噪声分量
%       .beta2_ouyang — Ouyang 方法所需的 beta2 变换
%
%   用法：meas = generate_rss_measurements(net, edges, cfg);

%% 参数处理（向后兼容）
if nargin < 2
    error('generate_rss_measurements:NotEnoughArgs', '至少需要 (net, cfg) 两个参数。');
end

% 向后兼容：generate_rss_measurements(net, cfg) — 无 edges 参数
if ~isstruct(edges) || ~isfield(edges, 'at')
    cfg = edges;
    edges = build_edges(net, cfg);   % 内部自动构建边
else
    if nargin < 3 || ~isstruct(cfg)
        cfg = cfg_formal();
    end
end
cfg = normalize_cfg(cfg);

anchorPos = net.anchor_pos;
targetPos = net.target_pos_true;
nTargets = size(targetPos, 2);
nAnchors = size(anchorPos, 2);

%% ========== 计算 AT 真实距离 ==========
% distAt(i,j) = 目标 i 与锚 j 之间的欧几里得距离
distAt = zeros(nTargets, nAnchors);
for i = 1:nTargets
    delta = anchorPos - targetPos(:, i);
    distAt(i, :) = sqrt(sum(delta .^ 2, 1));
end

%% ========== 生成 AT RSS 测量值 =%
% rssMeanAt：无噪声的期望 RSS 值
% rssAt：含高斯阴影噪声的实际 RSS 测量值
rssMeanAt = path_loss_model(cfg, distAt);
rssAt = rss_from_distance(cfg, distAt);

%% ========== 计算 TT 真实距离和 RSS ==========
% 构建完整的 n_targets x n_targets 矩阵（对角线为自身，距离=0）
distTt = nan(nTargets, nTargets);
rssMeanTt = nan(nTargets, nTargets);
rssTt = nan(nTargets, nTargets);
for i = 1:nTargets
    distTt(i, i) = 0;
    rssMeanTt(i, i) = path_loss_model(cfg, cfg.model.d_min);   % 自身距离用 d_min
    rssTt(i, i) = rssMeanTt(i, i);
end
if nTargets > 1
    for i = 1:nTargets
        for j = i + 1:nTargets
            d = norm(targetPos(:, i) - targetPos(:, j));   % 目标 i-j 距离
            rMean = path_loss_model(cfg, d);
            r = rss_from_distance(cfg, d);
            distTt(i, j) = d; distTt(j, i) = d;               % 对称
            rssMeanTt(i, j) = rMean; rssMeanTt(j, i) = rMean;
            rssTt(i, j) = r; rssTt(j, i) = r;
        end
    end
end

%% ========== 掩码 TT RSS：仅保留存在的边 ==========
% 将不存在的 TT 边设为 NaN（非协作求解器不会使用这些值）
ttKeep = false(nTargets, nTargets);
if isfield(edges, 'tt') && ~isempty(edges.tt)
    idx = edges.tt;
    lin1 = sub2ind([nTargets, nTargets], idx(:, 1), idx(:, 2));
    lin2 = sub2ind([nTargets, nTargets], idx(:, 2), idx(:, 1));
    ttKeep(lin1) = true;
    ttKeep(lin2) = true;
end
ttKeep(1:nTargets + 1:end) = true;   % 保留对角线（自身）
distTt(~ttKeep) = nan;
rssMeanTt(~ttKeep) = nan;
rssTt(~ttKeep) = nan;

%% ========== 距离逆变换（d_tilde） ==========
% 从 RSS 测量值反推距离：d_tilde = d0 * 10^((P0 - rss) / (10*beta))
% rssAtSafe = min(rssAt, P0) 防止 RSS > P0 导负距离
P0 = cfg.model.P0;
beta = cfg.model.beta;
d0 = cfg.model.d0;
dMin = cfg.model.d_min;

rssAtSafe = min(rssAt, P0);   % 截断异常大的 RSS 值
d_tilde_at = d0 .* 10 .^ ((P0 - rssAtSafe) ./ (10 * beta));
d_tilde_at = max(d_tilde_at, dMin);   % 确保距离不小于下界

% TT 逆距离（仅对存在的边计算）
d_tilde_tt = nan(nTargets, nTargets);
if ~isempty(edges.tt)
    for k = 1:size(edges.tt, 1)
        i = edges.tt(k, 1);
        j = edges.tt(k, 2);
        rij = rssTt(i, j);
        if isfinite(rij)
            dval = d0 * 10 ^ ((P0 - min(rij, P0)) / (10 * beta));
            d_tilde_tt(i, j) = max(dval, dMin);
            d_tilde_tt(j, i) = d_tilde_tt(i, j);   % 对称
        end
    end
end

%% ========== 噪声分量 ==========
% 噪声 = 实际 RSS - 期望 RSS（dB 域的加性高斯噪声）
noiseAt = rssAt - rssMeanAt;
noiseTt = rssTt - rssMeanTt;

%% ========== Ouyang beta2 变换 ==========
% Ouyang 2010 方法需要的特殊距离-信号变换
beta2Ouyang = rss_to_beta2_ouyang(cfg, rssAt);

%% ========== 构建输出结构体 ==========
meas = struct();

%% 按边索引的 RSS 向量（协作求解器使用）
% AT 边向量
meas.rss_at_vec = zeros(edges.n_at, 1);
meas.d_tilde_at_vec = zeros(edges.n_at, 1);
meas.d_true_at_vec = zeros(edges.n_at, 1);
for k = 1:edges.n_at
    t = edges.at(k, 1);   % 目标索引
    a = edges.at(k, 2);   % 锚索引
    meas.rss_at_vec(k) = rssAt(t, a);
    meas.d_tilde_at_vec(k) = d_tilde_at(t, a);
    meas.d_true_at_vec(k) = distAt(t, a);
end

% TT 边向量
meas.rss_tt_vec = zeros(edges.n_tt, 1);
meas.d_tilde_tt_vec = zeros(edges.n_tt, 1);
meas.d_true_tt_vec = zeros(edges.n_tt, 1);
for k = 1:edges.n_tt
    i = edges.tt(k, 1);
    j = edges.tt(k, 2);
    meas.rss_tt_vec(k) = rssTt(i, j);
    meas.d_tilde_tt_vec(k) = d_tilde_tt(i, j);
    meas.d_true_tt_vec(k) = distTt(i, j);
end

%% 全矩阵格式（非协作求解器和向后兼容使用）
meas.rss = rssAt;
meas.rss_at = rssAt;
meas.rss_tt = rssTt;
meas.rss_mean = rssMeanAt;
meas.rss_mean_at = rssMeanAt;
meas.rss_mean_tt = rssMeanTt;
meas.dist_true = distAt;
meas.dist_true_at = distAt;
meas.dist_true_tt = distTt;
meas.d_tilde_at = d_tilde_at;
meas.d_tilde_tt = d_tilde_tt;
meas.noise_at = noiseAt;
meas.noise_tt = noiseTt;
meas.beta2_ouyang = beta2Ouyang;

%% 边索引引用
meas.edge_at_idx = edges.at;
meas.edge_tt_idx = edges.tt;
meas.n_edges_at = edges.n_at;
meas.n_edges_tt = edges.n_tt;
meas.n_targets = nTargets;
meas.n_anchors = nAnchors;

%% 连通性信息（从 edges 继承）
if isfield(edges, 'connectivity')
    meas.isolated_target_mask = edges.connectivity.isolated_target_mask;
    meas.has_isolated_target = edges.connectivity.has_isolated_target;
else
    meas.isolated_target_mask = false(1, nTargets);
    meas.has_isolated_target = false;
end

%% 元信息
meas.meta = struct();
meas.meta.name = 'rss_measurements';
meas.meta.types = {'anchor-target', 'target-target'};
end

function beta2 = rss_to_beta2_ouyang(cfg, rss)
%RSS_TO_BETA2_OUYANG Ouyang 2010 方法的 beta2 变换。
%
%   将 RSS 测量值转换为 Ouyang SDP-RSS 方法所需的 beta2 参数：
%     beta2 = d0^2 * 10^((Li - L0) / (5*gamma))
%   其中 Li = -rss（路径损耗），L0 = -P0，gamma = beta

L0 = 40; gamma = 3; d0 = 1;
if isfield(cfg, 'ouyang') && isstruct(cfg.ouyang)
    if isfield(cfg.ouyang, 'L0'), L0 = cfg.ouyang.L0; end
    if isfield(cfg.ouyang, 'gamma'), gamma = cfg.ouyang.gamma; end
    if isfield(cfg.ouyang, 'd0'), d0 = cfg.ouyang.d0; end
elseif isfield(cfg, 'model') && isstruct(cfg.model)
    if isfield(cfg.model, 'P0'), L0 = -cfg.model.P0; end
    if isfield(cfg.model, 'beta'), gamma = cfg.model.beta; end
    if isfield(cfg.model, 'd0'), d0 = cfg.model.d0; end
end
Li = -rss;   % 路径损耗（正值）
beta2 = (d0 ^ 2) * 10 .^ ((Li - L0) ./ (5 * gamma));
end
