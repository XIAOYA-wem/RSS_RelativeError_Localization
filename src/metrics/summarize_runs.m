function stats = summarize_runs(stats, cfg)
%SUMMARIZE_RUNS 已废弃 — 不再使用。
%
%   核心实验通过 exp_formal_utils('build_summary_table') 构建汇总表。
%   此函数仅为向后兼容而保留，正式代码不会调用它。
%
%   替代方案：exp_formal_utils('build_summary_table', ...)

warning('summarize_runs:Deprecated', ...
    'summarize_runs 已废弃。请使用 exp_formal_utils(''build_summary_table'') 代替。');
if nargin < 1, stats = struct(); end
end
