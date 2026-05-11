function stats = exp04_coop_density(cfg)
%EXP04_COOP_DENSITY [旧版] 协作数据通路检查：不同节点密度下的边和测量统计。
%
%   不调用求解器，仅检查不同目标节点数量下协作边（AT/TT）的数量和孤立目标情况。
%
%   输入：
%     cfg — 配置结构体，默认使用 cfg_default()
%   输出：
%     stats — 统计结构体，包含：
%       .targets_list         — 目标节点数量列表
%       .n_edges_at           — 每个数量下的 AT 边数
%       .n_edges_tt           — 每个数量下的 TT 边数
%       .has_isolated_target  — 是否存在孤立目标
%       .table                — 汇总表

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

if isfield(cfg, 'sim') && isfield(cfg.sim, 'targets_list') && ~isempty(cfg.sim.targets_list)
    targetList = cfg.sim.targets_list;
else
    targetList = unique(max(3, round([0.5, 1.0, 1.5] * cfg.sim.n_targets)));
end

n = numel(targetList);
nAt = zeros(1, n);
nTt = zeros(1, n);
iso = false(1, n);

for i = 1:n
    cfgRun = cfg;
    cfgRun.sim.n_targets = targetList(i);
    net = generate_network(cfgRun);
    meas = generate_rss_measurements(net, cfgRun);
    nAt(i) = meas.n_edges_at;
    nTt(i) = meas.n_edges_tt;
    iso(i) = meas.has_isolated_target;
end

stats = struct();
stats.exp = 'exp04_coop_density';
stats.targets_list = targetList;
stats.n_edges_at = nAt;
stats.n_edges_tt = nTt;
stats.has_isolated_target = iso;
stats.table = table(targetList(:), nAt(:), nTt(:), iso(:), ...
    'VariableNames', {'n_targets', 'n_edges_at', 'n_edges_tt', 'has_isolated_target'});
end
