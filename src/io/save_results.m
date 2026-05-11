function filepath = save_results(stats, run_id, cfg)
%SAVE_RESULTS 保存蒙特卡洛实验结果到 .mat 文件。
%
%   保存内容：cfg（配置）、stats（统计结果）、run_id（运行标识）、timestamp（时间戳）
%
%   文件命名规则：{run_id}.mat
%   run_id 格式：YYYYMMDD_HHMMSS_{实验名}_s{种子}
%
%   输入：
%     stats  — 统计结构体（来自 run_montecarlo 或核心实验）
%     run_id — 运行标识（空则自动生成）
%     cfg    — 配置结构体
%
%   输出：
%     filepath — 保存的 .mat 文件绝对路径
%
%   用法：filepath = save_results(stats, 'exp1_sigma_s7', cfg);

if nargin < 1 || ~isstruct(stats)
    error('save_results:InvalidStats', '必须提供 stats 结构体。');
end
if nargin < 2 || strlength(string(run_id)) == 0
    run_id = make_run_id(cfg);   % 自动生成运行 ID
end
if nargin < 3 || ~isstruct(cfg)
    cfg = cfg_formal();
end

%% 确定保存目录
resultsDir = '';
if isfield(cfg, 'io') && isstruct(cfg.io) && isfield(cfg.io, 'results_dir') && ~isempty(cfg.io.results_dir)
    resultsDir = char(string(cfg.io.results_dir));
end
if isempty(resultsDir)
    rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    resultsDir = fullfile(rootDir, 'results');
end

ensure_dir(resultsDir);

%% 保存文件
run_id = char(string(run_id));
timestamp = datetime('now', 'TimeZone', 'local', 'Format', 'yyyy-MM-dd HH:mm:ss Z');
filename = sprintf('%s.mat', run_id);
filepath = fullfile(resultsDir, filename);

save(filepath, 'cfg', 'stats', 'run_id', 'timestamp');
end
