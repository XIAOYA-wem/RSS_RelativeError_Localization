function stats = exp03_coop_sigma(cfg)
%EXP03_COOP_SIGMA [旧版] 协作数据通路检查：不同 sigma 值下的边和测量统计。
%
%   不调用求解器，仅检查不同噪声水平下协作边（AT/TT）的数量和孤立目标情况。
%
%   输入：
%     cfg — 配置结构体，默认使用 cfg_default()
%   输出：
%     stats — 统计结构体，包含：
%       .sigma_list           — sigma 值列表
%       .n_edges_at           — 每个 sigma 下的 AT 边数
%       .n_edges_tt           — 每个 sigma 下的 TT 边数
%       .has_isolated_target  — 是否存在孤立目标
%       .table                — 汇总表

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

sigmaList = cfg.sim.sigma_list;
if isempty(sigmaList)
    sigmaList = cfg.model.sigma_db;
end

n = numel(sigmaList);
nAt = zeros(1, n);
nTt = zeros(1, n);
iso = false(1, n);

for i = 1:n
    cfgRun = cfg;
    cfgRun.model.sigma_db = sigmaList(i);
    net = generate_network(cfgRun);
    meas = generate_rss_measurements(net, cfgRun);
    nAt(i) = meas.n_edges_at;
    nTt(i) = meas.n_edges_tt;
    iso(i) = meas.has_isolated_target;
end

stats = struct();
stats.exp = 'exp03_coop_sigma';
stats.sigma_list = sigmaList;
stats.n_edges_at = nAt;
stats.n_edges_tt = nTt;
stats.has_isolated_target = iso;
stats.table = table(sigmaList(:), nAt(:), nTt(:), iso(:), ...
    'VariableNames', {'sigma_db', 'n_edges_at', 'n_edges_tt', 'has_isolated_target'});
end
