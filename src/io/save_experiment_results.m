function outPath = save_experiment_results(cfg, rawResults, summaryTable, runTag)
%SAVE_EXPERIMENT_RESULTS 保存实验结果 — 统一保存函数。
%
%   保存内容：
%     config_used.mat        — 实验配置
%     raw_results.mat        — 原始逐方法逐MC结果
%     summary_table.csv      — 汇总表（RMSE、成功率等）
%     method_status_table.csv — 方法状态表
%     runtime_table.csv      — 运行时间表
%     connectivity_table.csv — 连通性统计表
%
%   输入：
%     cfg          — 配置结构体
%     rawResults   — 原始结果结构体（可为空 struct）
%     summaryTable — 汇总表（table 或 struct，可为空）
%     runTag       — 运行标签（可选，默认自动生成）
%
%   输出：
%     outPath — 保存目录路径

if nargin < 4 || isempty(runTag)
    runTag = make_run_id(cfg);
end
if nargin < 3, summaryTable = struct(); end
if nargin < 2, rawResults = struct(); end

%% 确定保存目录
resultsDir = 'results';
if isfield(cfg, 'io') && isstruct(cfg.io) && isfield(cfg.io, 'results_dir')
    resultsDir = cfg.io.results_dir;
end
outPath = fullfile(resultsDir, runTag);
ensure_dir(outPath);

%% 保存配置
try
    save(fullfile(outPath, 'config_used.mat'), 'cfg');
catch ME
    warning('save_experiment_results:SaveFailed', '保存 config 失败: %s', ME.message);
end

%% 保存原始结果
try
    save(fullfile(outPath, 'raw_results.mat'), 'rawResults');
catch ME
    warning('save_experiment_results:SaveFailed', '保存 raw_results 失败: %s', ME.message);
end

%% 保存汇总表
saveTableSafe(summaryTable, fullfile(outPath, 'summary_table.csv'));

%% 保存方法状态表
if isfield(rawResults, 'method_status')
    saveTableSafe(rawResults.method_status, fullfile(outPath, 'method_status_table.csv'));
end

%% 保存运行时间表
if isfield(rawResults, 'runtime_table')
    saveTableSafe(rawResults.runtime_table, fullfile(outPath, 'runtime_table.csv'));
end

%% 保存连通性表
if isfield(rawResults, 'connectivity_table')
    saveTableSafe(rawResults.connectivity_table, fullfile(outPath, 'connectivity_table.csv'));
end
end

function saveTableSafe(tbl, filepath)
%SAVETABLESAFE 安全保存表格 — 字段缺失时填 NaN 并记录 warning。
try
    if isempty(tbl)
        return;
    end
    if istable(tbl)
        writetable(tbl, filepath);
    elseif isstruct(tbl)
        % struct → table（字段缺失时填 NaN）
        fnames = fieldnames(tbl);
        for i = 1:numel(fnames)
            v = tbl.(fnames{i});
            if isempty(v)
                tbl.(fnames{i}) = NaN;
            end
        end
        T = struct2table(tbl);
        writetable(T, filepath);
    end
catch ME
    warning('save_experiment_results:TableSaveFailed', ...
        '保存表格失败 (%s): %s', filepath, ME.message);
end
end
