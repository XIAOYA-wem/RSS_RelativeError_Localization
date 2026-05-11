function stats = run_montecarlo_legacy(cfg, varargin)
%RUN_MONTECARLO_LEGACY [旧版] 非协作 LS 基线的最小蒙特卡洛流程。
%
%   此函数是旧版蒙特卡洛管线，仅运行 solve_noncoop_ls。
%   V1 版本请使用 experiments/run_formal_experiment_pack(cfg_formal())。
%
%   输入：
%     cfg — 配置结构体（可选），默认使用 cfg_default()
%     varargin — 名称-值对（可选）：
%       'save_results' (logical, 默认 true) — 是否保存结果
%       'results_dir'  (char/string, 可选)  — 结果保存目录
%
%   输出：
%     stats — 蒙特卡洛统计结构体，包含：
%       .method     — 'noncoop_ls'
%       .rmse_mean  — 每个扫描点的 RMSE 均值
%       .rmse_std   — 每个扫描点的 RMSE 标准差
%       .rmse_runs  — 每个扫描点的所有 MC 运行结果
%       .sample     — 第一次运行的采样数据（用于调试）
%       .rmse_table — 汇总表

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

%% 解析可选参数
saveFlag = true;
resultsDirOpt = '';

if ~isempty(varargin)
    if mod(numel(varargin), 2) ~= 0
        error('run_montecarlo:InvalidArgs', '可选参数必须是名称-值对。');
    end
    for i = 1:2:numel(varargin)
        key = lower(char(string(varargin{i})));
        val = varargin{i + 1};
        switch key
            case 'save_results'
                saveFlag = logical(val);
            case 'results_dir'
                resultsDirOpt = char(string(val));
            otherwise
                error('run_montecarlo:UnknownOption', '未知选项: %s', key);
        end
    end
end

if ~isempty(resultsDirOpt)
    if ~isfield(cfg, 'io') || ~isstruct(cfg.io)
        cfg.io = struct();
    end
    cfg.io.results_dir = resultsDirOpt;
end

set_seed(cfg);
nMc = cfg.sim.n_mc;

%% 确定扫描模式（sigma 或 anchors）
sweepMode = 'anchors';
if isfield(cfg, 'exp') && isstruct(cfg.exp) && isfield(cfg.exp, 'sweep') && ~isempty(cfg.exp.sweep)
    sweepMode = lower(char(string(cfg.exp.sweep)));
elseif isfield(cfg, 'sim') && isfield(cfg.sim, 'sigma_list') && ~isempty(cfg.sim.sigma_list)
    sweepMode = 'sigma';
end

if strcmp(sweepMode, 'sigma')
    sweepList = cfg.sim.sigma_list;
else
    sweepList = cfg.sim.anchors_list;
end

rmseMean = zeros(size(sweepList));
rmseStd = zeros(size(sweepList));
rmseRuns = cell(size(sweepList));

sample = struct();
sampleCaptured = false;

%% 蒙特卡洛主循环
for aIdx = 1:numel(sweepList)
    rmseThis = zeros(1, nMc);

    cfgRun = cfg;
    if strcmp(sweepMode, 'sigma')
        cfgRun.model.sigma_db = sweepList(aIdx);
    else
        cfgRun.sim.n_anchors = sweepList(aIdx);
    end

    for k = 1:nMc
        rng(cfg.seed + 1000 * aIdx + k, 'twister');

        net = generate_network(cfgRun);
        meas = generate_rss_measurements(net, cfgRun);
        sol = solve_noncoop_ls(net, meas, cfgRun);
        one = evaluate_solution(sol, net, cfgRun);
        rmseThis(k) = one.rmse;

        %% 捕获第一次运行的采样数据（用于调试和验证）
        if ~sampleCaptured
            sample.net = net;
            sample.meas = meas;
            sample.sol = sol;
            sample.stats = one;
            sampleCaptured = true;

            rssShow = meas.rss(1, 1:min(5, size(meas.rss, 2)));
            fprintf('RSS 采样值 (dBm): ');
            fprintf('%.2f ', rssShow);
            fprintf('\n');
        end
    end

    rmseRuns{aIdx} = rmseThis;
    rmseMean(aIdx) = mean(rmseThis);
    rmseStd(aIdx) = std(rmseThis);
end

%% 构建统计结果
stats = struct();
stats.method = 'noncoop_ls';
stats.rmse_mean = rmseMean;
stats.rmse_std = rmseStd;
stats.rmse_runs = rmseRuns;
stats.sample = sample;

if strcmp(sweepMode, 'sigma')
    stats.sweep = 'sigma';
    stats.sigma_list = sweepList;
    stats.rmse_table = table(sweepList(:), rmseMean(:), rmseStd(:), ...
        'VariableNames', {'sigma_db', 'rmse_mean', 'rmse_std'});
    fprintf('按 sigma (dB) 的 RMSE 均值:\n');
else
    stats.sweep = 'anchors';
    stats.anchors_list = sweepList;
    stats.rmse_table = table(sweepList(:), rmseMean(:), rmseStd(:), ...
        'VariableNames', {'n_anchors', 'rmse_mean', 'rmse_std'});
    fprintf('按锚节点数的 RMSE 均值:\n');
end
disp(stats.rmse_table);

%% 保存结果
if saveFlag
    run_id = make_run_id(cfg);
    savedPath = save_results(stats, run_id, cfg);
    fprintf('结果已保存: %s\n', savedPath);
end
end
