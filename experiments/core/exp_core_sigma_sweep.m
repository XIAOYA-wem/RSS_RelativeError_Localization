function out = exp_core_sigma_sweep(cfg)
%EXP_CORE_SIGMA_SWEEP 核心实验1：RMSE vs 阴影噪声标准差 σ。
%
%   扫描 sigma_db（默认 [1,2,3,4,5,6]），对每个值运行 n_mc 次蒙特卡洛，
%   每次生成场景后运行所有正式方法，收集 RMSE、失败率、运行时间等指标。
%
%   论文对齐：此实验对应论文中的 "RMSE vs shadowing noise" 图表。
%
%   输出文件：
%     results/raw/{runId}.mat    — 原始数据
%     results/tables/{runId}_table.csv — 汇总表格
%
%   输入/输出：同其他核心实验

if nargin < 1 || ~isstruct(cfg), cfg = cfg_formal(); end
cfg = normalize_cfg(cfg);

%% 读取扫描参数
sigmaList = [1 2 3 4 5 6];
if isfield(cfg, 'exp') && isfield(cfg.exp, 'formal') && isfield(cfg.exp.formal, 'sigma_list')
    if ~isempty(cfg.exp.formal.sigma_list)
        sigmaList = cfg.exp.formal.sigma_list;
    end
end
nMc = cfg.exp.n_mc;
methods = cfg.exp.methods;
nMethods = numel(methods);
nSigma = numel(sigmaList);

%% 初始化结果立方体：(扫描点, 方法, MC试验)
validCube = nan(nSigma, nMethods, nMc);
rmseCube = nan(nSigma, nMethods, nMc);
meanCube = nan(nSigma, nMethods, nMc);
runtimeCube = nan(nSigma, nMethods, nMc);
failCube = nan(nSigma, nMethods, nMc);
graphFailCube = nan(nSigma, nMethods, nMc);

%% 蒙特卡洛主循环
for si = 1:nSigma
    fprintf('  sigma=%.1f (%d/%d)\n', sigmaList(si), si, nSigma);
    for k = 1:nMc
        cfgRun = cfg;
        cfgRun.model.sigma_db = sigmaList(si);   % 设置当前噪声值
        rng(cfg.seed + 1000 * si + k, 'twister'); % 可复现的随机种子

        %% 生成场景：网络 → 边 → RSS 测量
        net = generate_network(cfgRun);
        edges = build_edges(net, cfgRun);
        meas = generate_rss_measurements(net, edges, cfgRun);

        %% 运行所有方法（共享同一场景）
        rows = exp_formal_utils('run_methods', net, meas, edges, cfgRun, methods);

        %% 收集结果
        for mi = 1:nMethods
            validCube(si, mi, k) = rows(mi).valid_count;
            rmseCube(si, mi, k) = rows(mi).rmse;
            meanCube(si, mi, k) = rows(mi).mean_err;
            runtimeCube(si, mi, k) = rows(mi).runtime_sec;
            failCube(si, mi, k) = rows(mi).failure_rate;
            graphFailCube(si, mi, k) = rows(mi).graph_failure_rate;
        end
    end
end

%% 构建汇总表（MC 均值）
summaryTable = exp_formal_utils('build_summary_table', sigmaList, methods, validCube, rmseCube, meanCube, runtimeCube, failCube, graphFailCube, 'sigma_db');
summaryTable = exp_formal_utils('apply_method_labels', summaryTable);

%% 保存结果
cfg.name = 'formal_exp1_sigma';
runId = make_run_id(cfg);
resultsDir = fullfile(cfg.io.results_dir, 'raw');
ensure_dir(resultsDir);

stats = struct();
stats.experiment = 'exp_core_sigma_sweep';
stats.sweep_name = 'sigma_db';
stats.sweep_values = sigmaList;
stats.method_list = methods;
stats.n_mc = nMc;
stats.summary_table = summaryTable;
stats.rmse_cube = rmseCube;
stats.fail_cube = failCube;

timestamp = datestr(now, 'yyyymmdd_HHMMSS');
resultFile = fullfile(resultsDir, [runId, '.mat']);
save(resultFile, 'cfg', 'stats', 'runId', 'timestamp');

tablesDir = fullfile(cfg.io.results_dir, 'tables');
ensure_dir(tablesDir);
tableFile = fullfile(tablesDir, [runId, '_table.csv']);
writetable(summaryTable, tableFile);

out = struct();
out.cfg = cfg;
out.stats = stats;
out.result_file = resultFile;
out.table_file = tableFile;
out.timestamp = timestamp;
end
