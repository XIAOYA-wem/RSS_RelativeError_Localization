function out = exp_target_layout_comparison(cfg)
%EXP_TARGET_LAYOUT_COMPARISON 目标节点部署布局对定位精度的影响实验。
%
%   比较 4 种目标节点部署策略下的定位精度：
%     1. random_uniform       — 区域内随机均匀分布（默认策略）
%     2. clustered            — 聚集分布
%     3. edge_biased          — 偏向区域边缘分布
%     4. outside_anchor_hull  — 在锚节点凸包外分布
%
%   此实验用于分析目标节点空间分布对定位精度的影响。
%   通常聚集分布和边缘分布更具挑战性，因为目标节点可能远离锚节点。
%
%   输入/输出：同其他核心实验

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 目标节点布局策略列表
layoutList = {'random_uniform', 'clustered', 'edge_biased', 'outside_anchor_hull'};
nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);
nLayouts = numel(layoutList);

%% 初始化结果立方体
validCube = nan(nLayouts, nMethods, nMc);
rmseCube = nan(nLayouts, nMethods, nMc);
meanCube = nan(nLayouts, nMethods, nMc);
runtimeCube = nan(nLayouts, nMethods, nMc);
failCube = nan(nLayouts, nMethods, nMc);
graphFailCube = nan(nLayouts, nMethods, nMc);

%% 蒙特卡洛主循环（按布局策略扫描）
for li = 1:nLayouts
    fprintf('  layout=%s (%d/%d)\n', layoutList{li}, li, nLayouts);
    for k = 1:nMc
        cfgRun = cfg;
        cfgRun.target_layout = layoutList{li};
        rng(cfg.seed + 5000 * li + k, 'twister');

        net = generate_network(cfgRun);
        edges = build_edges(net, cfgRun);
        meas = generate_rss_measurements(net, edges, cfgRun);
        rows = exp_formal_utils('run_methods', net, meas, edges, cfgRun, methods);

        for mi = 1:nMethods
            validCube(li, mi, k) = rows(mi).valid_count;
            rmseCube(li, mi, k) = rows(mi).rmse;
            meanCube(li, mi, k) = rows(mi).mean_err;
            runtimeCube(li, mi, k) = rows(mi).runtime_sec;
            failCube(li, mi, k) = rows(mi).failure_rate;
            graphFailCube(li, mi, k) = rows(mi).graph_failure_rate;
        end
    end
end

%% 构建汇总表（使用布局索引作为扫描变量）
summaryTable = exp_formal_utils('build_summary_table', 1:nLayouts, methods, ...
    validCube, rmseCube, meanCube, runtimeCube, failCube, graphFailCube, 'layout_idx');
summaryTable.layout = layoutList(summaryTable.layout_idx).';
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'deployment_target_layout';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'summaryTable', 'runId');

tablesDir = fullfile(cfg.io.results_dir, 'tables');
ensure_dir(tablesDir);
tableFile = fullfile(tablesDir, [runId, '_table.csv']);
writetable(summaryTable, tableFile);

out = struct('cfg', cfg, 'summary_table', summaryTable, 'result_file', resultFile, 'table_file', tableFile);
end
