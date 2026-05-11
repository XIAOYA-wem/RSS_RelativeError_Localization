function data = load_results(filepath, cfg)
%LOAD_RESULTS 加载实验结果 .mat 文件 — 用于绘图和结果回放。
%
%   支持两种输入方式：
%     1. 完整文件路径：'results/raw/20260510_140625_exp1_s7.mat'
%     2. 仅 run_id：'20260510_140625_exp1_s7'（自动拼接 results_dir）
%
%   输入：
%     filepath — 文件路径或 run_id
%     cfg      — 配置结构体（可选，用于解析 run_id）
%
%   输出：
%     data — 加载的结构体，包含 cfg/stats/run_id/timestamp/filepath
%
%   用法：data = load_results('results/raw/exp1_s7.mat');
%         data = load_results('20260510_140625_exp1_s7', cfg);

if nargin < 1 || strlength(string(filepath)) == 0
    error('load_results:InvalidInput', '必须提供结果文件路径。');
end

if nargin < 2 || ~isstruct(cfg)
    cfg = cfg_formal();
end

inputRef = char(string(filepath));
[pathPart, namePart, extPart] = fileparts(inputRef);

%% 如果输入仅是 run_id（无路径），自动拼接 results 目录
if isempty(pathPart)
    resultsDir = '';
    if isfield(cfg, 'io') && isstruct(cfg.io) && isfield(cfg.io, 'results_dir') && ~isempty(cfg.io.results_dir)
        resultsDir = char(string(cfg.io.results_dir));
    end
    if isempty(resultsDir)
        rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
        resultsDir = fullfile(rootDir, 'results');
    end

    if isempty(extPart)
        inputRef = fullfile(resultsDir, sprintf('%s.mat', namePart));
    else
        inputRef = fullfile(resultsDir, [namePart, extPart]);
    end
end

%% 加载文件
if ~exist(inputRef, 'file')
    error('load_results:FileNotFound', '结果文件不存在: %s', inputRef);
end

loaded = load(inputRef);
loaded.filepath = inputRef;   % 附加文件路径信息

data = loaded;
end
