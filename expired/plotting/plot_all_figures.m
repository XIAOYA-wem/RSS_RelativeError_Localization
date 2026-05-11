function plot_all_figures(cfg, stats)
%PLOT_ALL_FIGURES Plot baseline figures for the current stage.
%
% Modes:
%   1) plot_all_figures(cfg, statsStruct)                -> use in-memory stats
%   2) plot_all_figures(cfg)                             -> load latest result file
%   3) plot_all_figures(cfg, 'path/to/file.mat')         -> load specified file
%   4) plot_all_figures('path/to/file.mat')              -> load specified file
%
% Inputs:
%   cfg : struct | char/string (optional)
%       Plot/run configuration or result file path.
%   stats : struct | char/string (optional)
%       Precomputed stats struct or result file path.
% Outputs:
%   None.

resultRef = '';

if nargin < 1
    cfg = cfg_default();
elseif ischar(cfg) || isstring(cfg)
    resultRef = char(string(cfg));
    cfg = cfg_default();
elseif ~isstruct(cfg)
    cfg = cfg_default();
end

if nargin >= 2
    if isstruct(stats)
        % Mode 1: direct in-memory stats.
    elseif ischar(stats) || isstring(stats)
        resultRef = char(string(stats));
        stats = [];
    else
        stats = [];
    end
else
    stats = [];
end

hasSweepData = isstruct(stats) && (isfield(stats, 'anchors_list') || isfield(stats, 'sigma_list'));
if ~hasSweepData
    if strlength(string(resultRef)) == 0
        resultRef = find_latest_results_file(cfg);
    end

    loaded = load_results(resultRef, cfg);

    if isfield(loaded, 'cfg') && isstruct(loaded.cfg)
        cfg = loaded.cfg;
    end
    if isfield(loaded, 'stats') && isstruct(loaded.stats)
        stats = loaded.stats;
    else
        error('plot_all_figures:InvalidResultFile', 'Result file missing ''stats'' field: %s', resultRef);
    end

    srcPath = resultRef;
    if isfield(loaded, 'filepath')
        srcPath = loaded.filepath;
    end
    fprintf('Loaded results: %s\n', srcPath);
end

if isfield(stats, 'sample') && isfield(stats.sample, 'net')
    if isfield(stats.sample, 'sol')
        plot_topology(stats.sample.net, cfg, stats.sample.sol);
    else
        plot_topology(stats.sample.net, cfg);
    end
end

plot_cdf_comparison(stats, cfg);
if isfield(stats, 'anchors_list')
    plot_rmse_vs_anchors(stats, cfg);
elseif isfield(stats, 'sigma_list')
    plot_rmse_vs_sigma(stats, cfg);
else
    error('plot_all_figures:MissingSweepData', ...
        'stats must contain anchors_list or sigma_list for RMSE sweep plot.');
end
end

function filepath = find_latest_results_file(cfg)
resultsDir = '';
if isfield(cfg, 'io') && isstruct(cfg.io) && isfield(cfg.io, 'results_dir') && ~isempty(cfg.io.results_dir)
    resultsDir = char(string(cfg.io.results_dir));
end
if isempty(resultsDir)
    rootDir = fileparts(fileparts(mfilename('fullpath')));
    resultsDir = fullfile(rootDir, 'results');
end

files = dir(fullfile(resultsDir, '*.mat'));
if isempty(files)
    error('plot_all_figures:NoResultFiles', 'No .mat result files found in %s', resultsDir);
end

[~, idx] = max([files.datenum]);
filepath = fullfile(files(idx).folder, files(idx).name);
end
