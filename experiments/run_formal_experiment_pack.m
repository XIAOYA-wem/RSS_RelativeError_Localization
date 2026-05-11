function pack = run_formal_experiment_pack(cfg)
%RUN_FORMAL_EXPERIMENT_PACK 运行 4 组正式论文级对比实验。
%
%   依次运行以下实验：
%     实验1：RMSE vs 阴影噪声标准差 σ（sigma 扫描）
%     实验2：RMSE vs 锚节点数量（锚节点数扫描）
%     实验3：RMSE vs 目标节点数量（目标节点数扫描）
%     实验4：RMSE vs 通信范围（通信范围扫描）
%
%   每次运行在 results/formal/ 下创建独立 pack 目录：
%     results/formal/<pack_run_id>/
%       manifest.md         — 运行清单
%       config_used.mat     — 配置快照
%       exp1_sigma/         — 实验1 结果（raw/ tables/ figures/ logs/）
%       exp2_anchors/       — 实验2 结果
%       exp3_targets/       — 实验3 结果
%       exp4_comm_range/    — 实验4 结果
%
%   单独运行 core 实验时仍保存到默认 results/ 目录，不受 pack 影响。
%
%   输入：
%     cfg — 配置结构体（来自 cfg_formal()）
%
%   输出：
%     pack — 实验包结构体，含 4 个子实验结果和 pack 目录路径
%
%   用法：
%     cfg = cfg_formal();
%     pack = run_formal_experiment_pack(cfg);

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_formal();
end
cfg = normalize_cfg(cfg);

%% ========== 创建 pack 目录 ==========
packRunId = sprintf('%s_formal_pack_s%d', datestr(now, 'yyyymmdd_HHMMSS'), cfg.seed);
packDir = fullfile(cfg.io.results_dir, 'formal', packRunId);
ensure_dir(packDir);

fprintf('=== 正式实验包 ===\n');
fprintf('pack 目录: %s\n', packDir);

%% ========== 保存 config_used.mat ==========
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
save(fullfile(packDir, 'config_used.mat'), 'cfg', 'packRunId', 'timestamp');

%% ========== 实验1：RMSE vs 噪声标准差 ==========
fprintf('\n[1/4] 噪声标准差扫描\n');
cfg1 = cfg;
cfg1.io.results_dir = fullfile(packDir, 'exp1_sigma');
out1 = exp_core_sigma_sweep(cfg1);
auto_save_figures(out1.stats, out1.cfg, 'exp1_sigma');

%% ========== 实验2：RMSE vs 锚节点数量 ==========
fprintf('\n[2/4] 锚节点数量扫描\n');
cfg2 = cfg;
cfg2.io.results_dir = fullfile(packDir, 'exp2_anchors');
out2 = exp_core_anchor_count_sweep(cfg2);
auto_save_figures(out2.stats, out2.cfg, 'exp2_anchors');

%% ========== 实验3：RMSE vs 目标节点数量 ==========
fprintf('\n[3/4] 目标节点数量扫描\n');
cfg3 = cfg;
cfg3.io.results_dir = fullfile(packDir, 'exp3_targets');
out3 = exp_core_target_count_sweep(cfg3);
auto_save_figures(out3.stats, out3.cfg, 'exp3_targets');

%% ========== 实验4：RMSE vs 通信范围 ==========
fprintf('\n[4/4] 通信范围扫描\n');
cfg4 = cfg;
cfg4.io.results_dir = fullfile(packDir, 'exp4_comm_range');
out4 = exp_core_comm_range_sweep(cfg4);
auto_save_figures(out4.stats, out4.cfg, 'exp4_comm_range');

%% ========== 汇总实验包 ==========
pack = struct();
pack.pack_run_id = packRunId;
pack.pack_dir = packDir;
pack.timestamp = timestamp;
pack.cfg = cfg;
pack.exp1 = out1;
pack.exp2 = out2;
pack.exp3 = out3;
pack.exp4 = out4;

%% ========== 生成 manifest.md ==========
write_manifest(packDir, pack, cfg);

fprintf('\n实验包已完成: %s\n', packDir);
end

%% ========== 辅助函数 ==========

function auto_save_figures(stats, cfg, expName)
%AUTO_SAVE_FIGURES 自动保存 RMSE、失败率、运行时间图表。
%   绘图失败不影响实验结果，仅输出 warning。
try
    plot_rmse_curve(stats, cfg);
catch ME
    warning('run_formal_experiment_pack:PlotFailed', ...
        '%s RMSE 图保存失败: %s', expName, ME.message);
end
try
    plot_failure_rate_curve(stats, cfg);
catch ME
    warning('run_formal_experiment_pack:PlotFailed', ...
        '%s 失败率图保存失败: %s', expName, ME.message);
end
try
    plot_runtime_curve(stats, cfg);
catch ME
    warning('run_formal_experiment_pack:PlotFailed', ...
        '%s 运行时间图保存失败: %s', expName, ME.message);
end
end

function write_manifest(packDir, pack, cfg)
%WRITE_MANIFEST 生成 pack 目录的 manifest.md 文件。
manifestPath = fullfile(packDir, 'manifest.md');
fid = fopen(manifestPath, 'w');
if fid < 0, return; end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# 正式实验包 Manifest\n\n');
fprintf(fid, '- **pack_run_id**: %s\n', pack.pack_run_id);
fprintf(fid, '- **timestamp**: %s\n', pack.timestamp);
fprintf(fid, '- **seed**: %d\n', cfg.seed);
fprintf(fid, '- **n_mc**: %d\n', cfg.exp.n_mc);
fprintf(fid, '- **area**: [%g %g; %g %g]\n', cfg.area(1,1), cfg.area(1,2), cfg.area(2,1), cfg.area(2,2));
fprintf(fid, '- **n_anchors**: %d\n', cfg.n_anchors);
fprintf(fid, '- **n_targets**: %d\n', cfg.n_targets);
fprintf(fid, '- **dim**: %d\n', cfg.dim);

fprintf(fid, '\n## 方法列表\n\n');
fprintf(fid, 'Included methods:\n');
for i = 1:numel(cfg.exp.methods)
    fprintf(fid, '- %s\n', cfg.exp.methods{i});
end
fprintf(fid, '\nBlocked methods: NO（blocked methods 未包含在正式实验中）\n');

fprintf(fid, '\n## CVX 配置\n\n');
fprintf(fid, '- **solver**: %s\n', cfg.cvx.solver);
fprintf(fid, '- **accept_inaccurate**: %s\n', string(cfg.cvx.accept_inaccurate));
if isfield(cfg.cvx, 'precision')
    fprintf(fid, '- **precision**: %s\n', cfg.cvx.precision);
end

fprintf(fid, '\n## 实验列表\n\n');
fprintf(fid, '| # | 实验 | 扫描变量 | 扫描值 | 输出目录 |\n');
fprintf(fid, '|---|------|---------|--------|----------|\n');
fprintf(fid, '| 1 | RMSE vs 噪声标准差 | sigma_db | %s | exp1_sigma/ |\n', mat2str(cfg.exp.formal.sigma_list));
fprintf(fid, '| 2 | RMSE vs 锚节点数 | n_anchors | %s | exp2_anchors/ |\n', mat2str(cfg.exp.formal.anchor_list));
fprintf(fid, '| 3 | RMSE vs 目标数 | n_targets | %s | exp3_targets/ |\n', mat2str(cfg.exp.formal.target_list));
fprintf(fid, '| 4 | RMSE vs 通信范围 | comm_range | %s | exp4_comm_range/ |\n', mat2str(cfg.exp.formal.comm_range_list));

fprintf(fid, '\n## 每个实验输出\n\n');
exps = {'exp1_sigma', 'exp2_anchors', 'exp3_targets', 'exp4_comm_range'};
for i = 1:4
    fprintf(fid, '### %s\n\n', exps{i});
    fprintf(fid, '- raw: `%s/raw/`\n', exps{i});
    fprintf(fid, '- tables: `%s/tables/`\n', exps{i});
    fprintf(fid, '- figures: `%s/figures/`\n', exps{i});
    fprintf(fid, '- logs: `%s/logs/`\n', exps{i});
    fprintf(fid, '\n');
end

fprintf(fid, '---\n\n');
fprintf(fid, '本目录为正式实验结果，可用于论文图表整理。\n');
end
