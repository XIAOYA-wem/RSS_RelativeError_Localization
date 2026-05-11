function out = exp07_ouyang2010_fig3_anchors(cfg)
%EXP07_OUYANG2010_FIG3_ANCHORS [旧版] Ouyang 2010 论文 Fig.3 风格实验：RMSE vs 锚节点数。
%
%   复现 Ouyang 2010 论文的 Fig.3 实验，使用圆形锚节点布局和单目标，
%   对比 LS 和 SDP 两种方法在不同锚节点数量下的 RMSE。
%
%   输入：
%     cfg — 配置结构体（可选），可覆盖：
%       cfg.exp.n_mc          — 蒙特卡洛次数（默认 15）
%       cfg.sim.anchors_list  — 锚节点数扫描列表（默认 3:20）
%
%   输出：
%     out.stats        — 实验统计（含 rmse_ls, rmse_sdp, cvx_solved_rate）
%     out.cfg          — 运行配置
%     out.result_file  — 结果文件路径

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end
if ~cvx_check()
    error('exp07_ouyang2010_fig3_anchors:NoCVX', 'CVX 不可用。');
end

cfg = apply_ouyang_defaults(cfg);
cfg.name = 'ouyang2010_fig3_anchors';
cfg.exp.sweep = 'anchors';
cfg.model.sigma_db = 4;
cfg.sim.anchors_list = 3:20;
if ~isfield(cfg, 'exp') || ~isfield(cfg.exp, 'n_mc') || isempty(cfg.exp.n_mc)
    cfg.exp.n_mc = 15;
end

anchorsList = cfg.sim.anchors_list(:).';
nMc = cfg.exp.n_mc;
rmseLs = zeros(size(anchorsList));
rmseSdp = zeros(size(anchorsList));
cvxSolvedRate = zeros(size(anchorsList));

for i = 1:numel(anchorsList)
    cfgRun = cfg;
    cfgRun.sim.n_anchors = anchorsList(i);
    errLs = zeros(1, nMc);
    errSdp = nan(1, nMc);
    solved = 0;

    for k = 1:nMc
        rng(cfg.seed + 1000 * i + k, 'twister');
        net = build_circle_anchor_network(cfgRun.sim.n_anchors, 20, []);
        meas = generate_rss_measurements(net, cfgRun);

        lsSol = solve_noncoop_ls(net, meas, cfgRun);
        sdpSol = solve_noncoop_sdp(net, meas, cfgRun, 1);

        pTrue = net.target_pos_true(:, 1);
        pLs = lsSol.target_pos_est(:, 1);
        errLs(k) = norm(pLs - pTrue);
        if strcmpi(sdpSol.status, 'Solved')
            errSdp(k) = norm(sdpSol.pos_est - pTrue);
            solved = solved + 1;
        end
    end

    rmseLs(i) = calc_rmse(errLs);
    rmseSdp(i) = calc_rmse(errSdp(isfinite(errSdp)));
    cvxSolvedRate(i) = solved / nMc;
end

stats = struct();
stats.figure = 'fig3_anchors';
stats.method_ls = 'noncoop_ls';
stats.method_sdp = 'noncoop_ouyang2010_sdp_cvx';
stats.n_mc = nMc;
stats.sigma_db = cfg.model.sigma_db;
stats.anchors_list = anchorsList;
stats.rmse_ls = rmseLs;
stats.rmse_sdp = rmseSdp;
stats.cvx_solved_rate = cvxSolvedRate;

plot_ouyang_fig3_anchors(stats);
resultFile = save_results(stats, sprintf('%s_s%d', cfg.name, cfg.seed), cfg);
fprintf('Fig3 风格结果已保存: %s\n', resultFile);

out = struct();
out.stats = stats;
out.cfg = cfg;
out.result_file = resultFile;
end

function cfg = apply_ouyang_defaults(cfg)
%APPLY_OUYANG_DEFAULTS 应用 Ouyang 2010 论文的默认参数。
cfg.sim.n_targets = 1;
cfg.model.d0 = 1;
cfg.model.P0 = -40;
cfg.model.beta = 3;

cfg.ouyang = struct();
cfg.ouyang.d0 = 1;
cfg.ouyang.L0 = 40;
cfg.ouyang.gamma = 3;
end
