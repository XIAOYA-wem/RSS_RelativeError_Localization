# CODEX_IMPLEMENTATION_PROMPT_v1.md

# RSS Relative-Error Localization V1 — Codex 编码施工提示词

> 用途：把本文档整体粘贴给 Codex / coding agent，用于指导其在现有 MATLAB/CVX 项目中实施 V1 重构与补全。  
> 项目主题：本科毕业设计《基于相对误差准则的 RSS 定位算法设计》  
> 技术栈：MATLAB + CVX + Monte Carlo 仿真  
> 重要原则：**先读现有工程，再改代码；不允许凭空发明接口；不允许把未实现功能伪装成已实现。**

---

## 0. 你的角色

你现在是一个谨慎的 MATLAB/CVX 工程重构代理，任务是在现有项目中落地 V1 实现。

你必须同时扮演三种角色：

1. **算法实现工程师**：实现 RSS 定位算法、SDP/SOCP/CVX 求解器、baseline、实验脚本。
2. **项目重构工程师**：整理目录、统一配置、统一数据结构、消除占位和混乱命名。
3. **毕业设计验收工程师**：保证代码、实验、图表、文档能够支撑毕业论文，而不是只写几个能跑的函数。

你必须非常保守地读项目，不能自己瞎猜现有结构。

---

## 1. 绝对禁止事项

### 1.1 禁止直接大规模乱改

不要一上来全项目重写。必须先：

```text
1. 扫描目录结构；
2. 阅读现有 README / docs / config / src / experiments / tests；
3. 找到现有函数签名；
4. 确认哪些文件已经实现，哪些只是占位；
5. 制定分阶段 patch。
```

### 1.2 禁止凭空发明接口

如果你需要新增字段、函数、脚本，必须先检查是否已有类似文件。

例如：

```text
如果已有 cfg_default.m，不要另起一个完全无关的配置系统。
如果已有 solve_noncoop_lsre_sdp.m，不要新建一个名字完全不同的主 solver 然后废弃旧入口。
如果已有 run_formal_experiment_pack.m，不要无视它另写一套无法兼容的实验入口。
```

### 1.3 禁止把 V2 / 展望内容混入 V1

V1 不实现：

```text
unknown P0
unknown beta / unknown PLE
NLOS
anchor uncertainty
real field test
真实硬件采集
distributed localization
mixed SDP-SOCP for unknown transmit powers
FCUP / SOCP-U
Shi 2020 unknown P0 LSRE-SDP
ANLS-SDP
Three-Step-SOCP
完整 CRLB 实现
深度学习 / fingerprint
攻击 / 安全定位
```

这些内容只允许出现在文档的 “V2 / future work / thesis discussion” 中，不允许进入 V1 正式代码路径。

### 1.4 禁止隐藏失败

不得只输出 RMSE 而忽略失败样本。

所有正式实验必须同时输出：

```text
RMSE(valid samples)
success rate
failure rate
CVX status distribution
graph failure rate
runtime
connectivity statistics
```

如果某个方法失败率很高，不能把失败样本静默过滤后假装算法效果很好。

### 1.5 禁止让占位函数进入正式实验

如果发现现有函数只是：

```matlab
error('NotImplemented')
```

或者只返回空结果 / NaN / TODO，那么它不能进入正式实验，除非你本轮真正实现它并添加测试。

---

## 2. V1 总目标

V1 要落地的是一个完整的 RSS 定位算法实验平台，而不是单独一个 solver。

一句话目标：

> 在 100m × 100m 二维静态 WSN 场景下，构建可配置的 RSS 定位仿真实验系统，实现传统低复杂度方法、传统凸松弛方法和 LSRE-SDP 主方法，并通过噪声、锚点数量、目标数量、通信半径、节点分布、算法类别、协作边和运行时间等实验，系统验证相对误差准则在 RSS 乘性误差定位中的优势。

---

## 3. V1 必做范围

### 3.1 场景范围

V1 固定为：

```text
2D static WSN
100m × 100m square area
known anchor positions
unknown target/source positions
known P0
known beta / PLE
known d0
log-normal shadowing RSS model
centralized MATLAB/CVX processing
Monte Carlo simulation only
```

正式实验区域必须使用：

```matlab
cfg.area = [0 100; 0 100];   % [xmin xmax; ymin ymax], unit: meter
cfg.dim = 2;
```

可以保留 smoke test 小场景，但 smoke test 不能代表论文正式实验。

### 3.2 RSS 模型

主线统一使用 RSS 形式，不使用 path-loss 形式作为主接口。

前向模型：

```matlab
rss_mean = P0 - 10 * beta * log10(d / d0);
rss = rss_mean + sigma_db * randn(size(rss_mean));
```

距离反演：

```matlab
d_tilde = d0 * 10.^((P0 - rss) ./ (10 * beta));
```

必须区分：

```text
P0    = reference RSS at d0, unit dBm, known in V1
beta  = path loss exponent / PLE, known in V1
d0    = reference distance, unit meter
d_min = numerical lower bound to avoid log10(0), not a physical model parameter
```

主线代码中不要混用 `L0`、`gamma`。如果 baseline 文献使用 path-loss 符号，必须在 baseline 内部清楚转换，不能污染主线接口。

### 3.3 节点分布

V1 必须支持以下 target layouts：

```text
random_uniform
clustered
edge_biased
outside_anchor_hull
```

含义：

1. `random_uniform`：未知节点在 `[0,100]×[0,100]` 内均匀随机分布。
2. `clustered`：未知节点围绕一个或多个中心聚集，用于测试协作 TT 边收益。
3. `edge_biased`：未知节点更容易靠近区域边缘，用于测试边界几何退化。
4. `outside_anchor_hull`：未知节点位于锚点凸包边缘或弱包围区域，用于测试差几何场景。

V1 必须支持以下 anchor layouts：

```text
boundary_uniform
random_uniform
circle
clustered
grid
```

含义：

1. `boundary_uniform`：主场景默认，锚点沿区域边界均匀放置。
2. `random_uniform`：锚点在区域内均匀随机。
3. `circle`：锚点沿圆周放置，用于 Ouyang / 传统 SDP baseline 复现与对照。
4. `clustered`：锚点聚集在局部区域，制造差几何条件。
5. `grid`：规则网格部署，作为规则布局对照。

### 3.4 通信边

V1 必须支持：

```text
non-cooperative mode
cooperative mode
full graph
range graph
```

边类型：

```text
AT edge = target-anchor RSS measurement edge
TT edge = target-target RSS measurement edge
```

统一边表约定：

```matlab
edges.at(k,:) = [target_id, anchor_id];       % target-anchor edge
edges.tt(k,:) = [target_i, target_j];         % target-target edge, require target_i < target_j
```

注意：`edge_at_idx` 的列顺序必须是 `[target_id, anchor_id]`。不要写反。

非协作默认：

```text
每个 target 与所有 anchor 有 AT 测量，除非显式设置 range graph。
```

协作必须支持：

```text
AT edges
TT edges
full graph
range graph using communication range
connectivity statistics
anchor reachability check
```

通信半径只用于生成边；solver 只能依赖边集合，不应直接依赖通信半径。

---

## 4. V1 必做算法

V1 不再只做 LS + Ouyang + LSRE。V1 要实现一套完整对比体系。

### 4.1 主线算法，必须做

```text
noncoop_lsre_sdp
coop_lsre_sdp
```

来源：Wang 2019 LSRE-SDP 主线。

含义：

1. `noncoop_lsre_sdp`：非协作 LSRE-SDP，每个 target 只用 AT RSS 独立定位。
2. `coop_lsre_sdp`：协作 LSRE-SDP，联合使用 AT RSS 和 TT RSS 同时定位多个 target。

### 4.2 传统低复杂度 baseline，必须做

```text
noncoop_lls
noncoop_wls
```

说明：

1. `noncoop_lls`：线性化最小二乘 / linearized LS baseline。
2. `noncoop_wls`：加权最小二乘 baseline，不能继续占位，必须真正实现。

WLS 至少应实现一个合理版本，例如使用距离反演值构造权重：

```matlab
w_i = 1 / max(d_tilde_i^2, eps);
```

或者使用 RSS 距离反演误差近似方差。无论使用哪种权重，必须在函数注释和文档中说明。

### 4.3 传统凸松弛 baseline，必须做

```text
noncoop_ouyang_sdprss
coop_ouyang_sdprss
noncoop_tomic_socp
coop_tomic_sdp
noncoop_ding_mle_sdp
```

说明：

1. `noncoop_ouyang_sdprss`：Ouyang 2010 非协作 RSS-SDP / SDPRSS baseline。
2. `coop_ouyang_sdprss`：Ouyang 2010 协作 RSS-SDP / SDPRSS baseline。
3. `noncoop_tomic_socp`：Tomic 2015 非协作 SOCP convex relaxation baseline。
4. `coop_tomic_sdp`：Tomic 2015 协作 SDP convex relaxation baseline。
5. `noncoop_ding_mle_sdp`：Ding 2022 非协作 MLE/Taylor-SDP baseline。

如果现有项目中只有其中部分实现，必须补齐缺失方法，或者在本轮明确输出 `NOT_IMPLEMENTED_IN_V1_REPORT.md` 并停止把它列入 V1 实验。不要把未实现方法静默混入实验。

但当前目标是：**V1 做这些方法**。

### 4.4 V1 不实现的算法

以下算法不要写进 V1 正式 solver：

```text
shi2020_unknown_p0_lsre_sdp
anls_sdp
three_step_socp
fcup
socp_u
mixed_sdp_socp
unknown_beta_estimation
nlos_robust_localization
anchor_uncertainty_localization
```

如需要占位，请只写入 V2 文档，不要创建会被正式实验调用的假函数。

---

## 5. 推荐目录结构

在不破坏现有可运行入口的前提下，逐步整理为：

```text
RSS_RelativeError_Localization/
├── startup.m
├── run_smoke.m
├── run_demo_noncoop.m
├── run_demo_coop.m
├── run_experiment_pack.m
├── config/
│   ├── cfg_default.m
│   ├── cfg_formal.m
│   ├── cfg_smoke.m
│   ├── cfg_demo.m
│   └── normalize_cfg.m
├── src/
│   ├── model/
│   │   ├── rss_from_distance.m
│   │   ├── distance_from_rss.m
│   │   └── path_loss_model.m
│   ├── sim/
│   │   ├── generate_network.m
│   │   ├── generate_anchor_positions.m
│   │   ├── generate_target_positions.m
│   │   ├── build_edges.m
│   │   └── generate_rss_measurements.m
│   ├── graph/
│   │   ├── check_anchor_reachability.m
│   │   ├── compute_connectivity_stats.m
│   │   └── build_adjacency_from_edges.m
│   ├── solver/
│   │   ├── baseline/
│   │   │   ├── solve_noncoop_lls.m
│   │   │   └── solve_noncoop_wls.m
│   │   ├── sdprss/
│   │   │   ├── solve_noncoop_ouyang_sdprss.m
│   │   │   └── solve_coop_ouyang_sdprss.m
│   │   ├── tomic/
│   │   │   ├── solve_noncoop_tomic_socp.m
│   │   │   └── solve_coop_tomic_sdp.m
│   │   ├── ding/
│   │   │   └── solve_noncoop_ding_mle_sdp.m
│   │   └── lsre/
│   │       ├── solve_noncoop_lsre_sdp.m
│   │       └── solve_coop_lsre_sdp.m
│   ├── metrics/
│   │   ├── evaluate_solution.m
│   │   ├── calc_rmse.m
│   │   ├── calc_cdf.m
│   │   ├── summarize_method_results.m
│   │   └── summarize_experiment_results.m
│   ├── plotting/
│   │   ├── plot_topology.m
│   │   ├── plot_rmse_curve.m
│   │   ├── plot_runtime_curve.m
│   │   ├── plot_failure_rate_curve.m
│   │   ├── plot_connectivity_curve.m
│   │   └── plot_cdf_comparison.m
│   └── utils/
│       ├── set_seed.m
│       ├── ensure_dir.m
│       ├── cvx_check.m
│       └── make_run_id.m
├── experiments/
│   ├── core/
│   ├── deployment/
│   ├── algorithms/
│   ├── cooperation/
│   ├── stability/
│   └── demo/
├── tests/
├── docs/
└── results/
    ├── raw/
    ├── tables/
    ├── figures/
    └── reports/
```

如果现有项目结构不同，不要强行一次移动所有文件。优先保证旧入口仍可跑，然后逐步添加 wrapper 或迁移说明。


---

## 5A. 旧代码、旧实验与旧结果处理规则（必须执行）

> 本节非常重要。V1 重构不是简单新增文件。Codex 必须清理旧代码入口、旧实验脚本、旧结果目录和占位函数的地位，否则项目会继续保持“新旧混杂、主线不清”的状态。

### 5A.1 总原则

旧代码处理只允许使用以下动作标签：

```text
KEEP            保留为正式 V1 入口或正式依赖
REPAIR          原地修正，使其满足 V1 契约
WRAP            保留旧入口，但内部转调新实现，用于兼容
RENAME          改名为更准确的新入口，同时保留 wrapper
MIGRATE         迁移到新目录并更新调用路径
LEGACY          移入 legacy/ 或 experiments/legacy/，不再进入正式实验
ARCHIVE_RESULT  旧结果归档，不作为 V1 论文证据
DELETE_GENERATED 仅删除可再生成的旧中间结果或空占位输出
V2              本版本不实现，写入 V2 notes
MANUAL_CHECK    需要人工核对公式、符号或实验意义
```

禁止动作：

```text
1. 不准直接删除源代码文件，除非它是空文件、明显重复生成物，且已在报告中说明。
2. 不准把旧实验结果继续当作 V1 论文结果。
3. 不准让旧 exp01/exp02 这类脚本继续被正式实验包调用，除非已经重构并更名。
4. 不准保留一个名字看起来正式但实际只是 TODO / NotImplemented 的函数。
5. 不准同时存在两套互相矛盾的主入口。
```

### 5A.2 必须先生成旧工程审计表

在改代码前，Codex 必须创建或更新：

```text
docs/implementation/LEGACY_AUDIT_v1.md
```

该文件必须包含表格：

```markdown
| 文件/模块 | 当前作用 | 当前问题 | V1 动作 | 新位置/新入口 | 是否进入正式实验 | 备注 |
|---|---|---|---|---|---|---|
```

如果某个文件的作用无法确认，标记 `MANUAL_CHECK`，不要猜。

### 5A.3 顶层脚本处理

按以下规则处理现有顶层脚本：

```text
startup.m
  动作：REPAIR / KEEP
  要求：必须添加新目录路径：config, src/model, src/sim, src/graph, src/solver/*, src/metrics, src/plotting, src/utils, experiments/*。
  要求：不得强依赖本地绝对路径。

run_smoke.m
  动作：REPAIR / KEEP
  要求：作为 V1 快速验收入口。
  要求：只跑小规模 smoke，不跑大规模 Monte Carlo。

run_mc.m
  动作：WRAP or LEGACY
  要求：如果保留，则转调新的 run_experiment_pack 或 exp_core_sigma_sweep 小规模版本。
  禁止：继续只跑旧 noncoop LS 管道却声称是 V1 MC。

plot_all.m
  动作：WRAP
  要求：转调新的 plotting/report 入口，只读取 V1 results/raw 下带 run_id 的结果。

run_experiment_pack.m
  动作：NEW or REPAIR
  要求：作为 V1 正式实验总入口。
  要求：可选择运行 core/deployment/algorithms/cooperation/stability 分组。

times.m
  动作：LEGACY or WRAP
  说明：如果只是旧的最小验收快捷脚本，不应作为 V1 正式入口。

test_env.m
  动作：KEEP / REPAIR
  要求：只检查 MATLAB/CVX/path，不做算法实验。
```

### 5A.4 config 旧文件处理

```text
config/cfg_default.m
  动作：REPAIR
  要求：保持轻量默认配置，但必须能被 normalize_cfg(cfg) 转成 V1 规范字段。
  要求：不要再把 15×15 小场景作为 formal 默认。

config/cfg_formal.m
  动作：NEW
  要求：V1 正式配置，100×100，所有字段有注释，用户可修改。

config/cfg_smoke.m
  动作：NEW
  要求：小规模快速测试配置，不作为论文实验。

config/cfg_demo.m
  动作：NEW
  要求：100×100，小规模，可视化友好。

config/sweep_sigma.m
config/sweep_anchors.m
config/sweep_network_scale.m
  动作：REPAIR or LEGACY
  要求：如果保留，必须输出 V1 规范 cfg 列表。
  禁止：继续输出旧 cfg.sim.* 且不经 normalize_cfg。
```

### 5A.5 src/sim 旧文件处理

```text
src/sim/generate_network.m
  动作：REPAIR
  要求：成为统一网络生成入口。
  要求：内部调用 generate_anchor_positions 和 generate_target_positions。
  要求：支持 boundary_uniform/random_uniform/circle/clustered/grid anchor layout。
  要求：支持 random_uniform/clustered/edge_biased/outside_anchor_hull target layout。

src/sim/generate_anchor_positions.m
  动作：NEW if missing

src/sim/generate_target_positions.m
  动作：NEW if missing

src/sim/build_edges.m
  动作：REPAIR or MIGRATE to src/graph/build_edges.m
  要求：独立建边，不生成 RSS。
  要求：edges.at=[target_id, anchor_id]，edges.tt=[target_i,target_j] 且 i<j。

src/sim/generate_rss_measurements.m
  动作：REPAIR
  要求：只对已有 net + edges 生成 RSS，不隐式重建边。
  要求：可兼容旧调用，但新核心路径必须是 generate_rss_measurements(net, edges, cfg)。

src/sim/build_circle_anchor_network.m
  动作：KEEP as helper / LEGACY wrapper
  要求：如果用于 Ouyang baseline，必须明确它是 circle layout 辅助，不是主网络生成入口。
```

### 5A.6 src/model 旧文件处理

```text
src/model/path_loss_model.m
  动作：REPAIR / KEEP
  要求：如果保留，必须明确输出的是 path-loss 还是 RSS mean。
  要求：不得让主线代码混用 path_loss 和 RSS。

src/model/rss_from_distance.m
  动作：REPAIR / KEEP
  要求：主线前向 RSS 模型权威函数。

src/model/distance_from_rss.m
  动作：REPAIR / KEEP
  要求：主线距离反演权威函数。
```

必须增加测试验证：距离越大，RSS 越小；RSS 越大，反演距离越小。

### 5A.7 src/solver 旧文件处理

```text
src/solver/solve_noncoop_ls.m
  动作：RENAME/WRAP
  新建议：src/solver/baseline/solve_noncoop_lls.m
  说明：如果原实现是线性化 LS，则图表和文档中标为 LLS / Linearized LS。

src/solver/solve_noncoop_wls.m
  动作：REPAIR
  说明：当前若为占位，必须真正实现；否则不得进入 V1 实验。

src/solver/solve_noncoop_sdp.m
  动作：RENAME/WRAP
  新建议：src/solver/sdprss/solve_noncoop_ouyang_sdprss.m
  说明：必须核对 RSS/path-loss 转换。

src/solver/solve_noncoop_lsre_sdp.m
  动作：MIGRATE/REPAIR
  新建议：src/solver/lsre/solve_noncoop_lsre_sdp.m
  要求：保留旧入口 wrapper，转调新核心。

src/solver/solve_coop_lsre_sdp.m
  动作：MIGRATE/REPAIR
  新建议：src/solver/lsre/solve_coop_lsre_sdp.m
  要求：保留旧入口 wrapper，转调新核心。

新增 V1 solver：
  src/solver/sdprss/solve_coop_ouyang_sdprss.m
  src/solver/tomic/solve_noncoop_tomic_socp.m
  src/solver/tomic/solve_coop_tomic_sdp.m
  src/solver/ding/solve_noncoop_ding_mle_sdp.m
```

如果 Tomic/Ding/Ouyang 的公式无法从现有知识库和文献卡片中可靠复原，Codex 必须：

```text
1. 标记 MANUAL_CHECK；
2. 不得伪造公式；
3. 不得把该方法加入 active method list；
4. 在 NOT_IMPLEMENTED_IN_V1_REPORT.md 说明阻塞点。
```

### 5A.8 metrics 旧文件处理

```text
src/metrics/evaluate_solution.m
  动作：REPAIR
  要求：统一输出 err_per_target, valid_mask, rmse_valid, success_rate, failure_rate。

src/metrics/calc_rmse.m
  动作：REPAIR
  要求：可以计算 valid RMSE，但必须返回有效样本数和失败样本数。
  禁止：静默过滤 NaN 后只返回一个 RMSE。

src/metrics/calc_cdf.m
  动作：REPAIR
  说明：V1 要做 CDF，所以不能继续占位。

src/metrics/summarize_runs.m
  动作：RENAME/REPAIR or LEGACY
  新建议：summarize_method_results.m / summarize_experiment_results.m
```

### 5A.9 plotting 旧文件处理

旧 plotting 脚本不要直接删除，但必须分流：

```text
plot_topology.m
  动作：REPAIR / KEEP
  要求：支持 AT/TT 边、真实点、估计点、误差连线。

plot_rmse_vs_sigma.m / plot_rmse_vs_anchors.m / old formal plot scripts
  动作：WRAP or LEGACY
  要求：如果保留，转调通用 plot_rmse_curve.m。

plot_ouyang_fig2_sigma.m / plot_ouyang_fig3_anchors.m
  动作：LEGACY baseline reproduction
  说明：可以作为 Ouyang 复现材料，但不得混入 V1 主线图表命名。

plot_cdf_comparison.m
  动作：REPAIR
  要求：读取 V1 error distribution 数据。
```

### 5A.10 旧 experiments 处理

旧实验质量不稳定，不能直接当作 V1 正式实验。必须按以下规则迁移：

```text
experiments/run_montecarlo.m
  动作：LEGACY or WRAP
  说明：如果只支持旧 noncoop LS，不作为 V1 正式 MC 管道。

experiments/exp01_noncoop_sigma.m
  动作：LEGACY or MIGRATE
  新归属：experiments/core/exp_core_sigma_sweep.m

experiments/exp02_noncoop_anchors.m
  动作：LEGACY or MIGRATE
  新归属：experiments/core/exp_core_anchor_count_sweep.m

experiments/exp03_coop_sigma.m
  动作：LEGACY or MIGRATE
  新归属：experiments/core/exp_core_sigma_sweep.m 或 algorithms/cooperation 相关实验

experiments/exp04_coop_density.m
  动作：LEGACY or MIGRATE
  新归属：experiments/cooperation/exp_connectivity_vs_range.m

experiments/exp05_ouyang2010_noncoop_sdp_single_scene.m
  动作：LEGACY baseline verification
  说明：保留为 Ouyang 单场景核对，不作为正式主实验。

experiments/exp06_ouyang2010_fig2_sigma.m
experiments/exp07_ouyang2010_fig3_anchors.m
  动作：LEGACY baseline reproduction
  说明：可用于论文相关工作/复现附录，不作为 V1 主实验入口。

experiments/exp08_formal_sigma_sweep.m
  动作：MIGRATE
  新归属：experiments/core/exp_core_sigma_sweep.m

experiments/exp09_formal_targets_sweep.m
  动作：MIGRATE
  新归属：experiments/core/exp_core_target_count_sweep.m

experiments/exp10_formal_comm_range_sweep.m
  动作：MIGRATE
  新归属：experiments/core/exp_core_comm_range_sweep.m 或 cooperation/exp_connectivity_vs_range.m

experiments/exp11_formal_anchor_deployment_sweep.m
  动作：MIGRATE
  新归属：experiments/deployment/exp_anchor_layout_comparison.m

experiments/run_formal_experiment_pack.m
  动作：WRAP / REPAIR
  要求：保留为兼容入口，但内部调用新的 run_experiment_pack.m 或分组实验入口。

experiments/exp_formal_utils.m
  动作：REPAIR / SPLIT
  要求：通用函数迁入 src/utils 或 experiments/common，不要继续堆成大杂烩。
```

旧实验迁移后，必须在：

```text
experiments/legacy/README.md
```

说明：

```text
1. 哪些旧实验被移入 legacy；
2. 它们原来做什么；
3. 对应的新 V1 实验是什么；
4. 是否仍可运行；
5. 是否可作为论文证据。
```

### 5A.11 旧 results 处理

旧 results 不可靠，不允许继续作为 V1 论文结果。

必须执行：

```text
1. 创建 results/legacy_pre_v1/。
2. 将旧 .mat / .csv / .png / summary.md / teacher_report_pack 等迁入 legacy_pre_v1，除非用户明确要求保留原位。
3. 创建 results/legacy_pre_v1/README.md，说明这些结果来自 V1 重构前，不能作为最终论文数据。
4. V1 新结果统一写入 results/raw, results/tables, results/figures, results/reports。
5. 所有新结果必须带 run_id、cfg snapshot、timestamp、method list、experiment name。
```

禁止：

```text
1. 新旧结果混在 results/ 根目录。
2. 覆盖旧结果但不记录。
3. 用旧结果生成 V1 summary。
```

### 5A.12 docs 旧文档处理

```text
docs/development/*
  动作：KEEP but mark pre-v1 if outdated
  要求：不要删除；如果内容与 V1 冲突，在 docs/implementation/MIGRATION_NOTES_v1.md 中说明。

新增文档：
  docs/implementation/LEGACY_AUDIT_v1.md
  docs/implementation/MIGRATION_NOTES_v1.md
  docs/implementation/V1_METHOD_REGISTRY.md
  docs/implementation/V1_EXPERIMENT_REGISTRY.md
  docs/implementation/NOT_IMPLEMENTED_IN_V1_REPORT.md  # 仅当有 V1 方法无法可靠实现时创建
```

### 5A.13 旧测试处理

```text
tests/test_smoke.m
  动作：REPAIR
  要求：覆盖 V1 smoke chain。

tests/test_noncoop_solver.m
  动作：REPAIR
  要求：覆盖 LLS/WLS/LSRE/Ouyang/Tomic/Ding 的输出契约；公式未核对的方法不得假通过。

tests/test_coop_solver.m
  动作：REPAIR
  要求：覆盖 coop LSRE、coop Ouyang、coop Tomic 的输出契约和图不可达处理。

tests/test_formal_experiment_pack_smoke.m
  动作：REPAIR
  要求：转为 V1 experiment pack smoke，不跑大 MC。
```

新增测试必须覆盖：

```text
1. RSS 单调性和距离反演；
2. layout 输出维度与范围；
3. edges.at / edges.tt 列顺序；
4. graph anchor reachability；
5. RMSE + failure rate 同时输出；
6. old wrapper 能转调新 core。
```

### 5A.14 迁移完成的验收条件

旧代码与旧实验处理完成后，必须满足：

```text
1. README 或 docs 中不存在“旧实验就是正式 V1 实验”的表述。
2. 正式 experiment pack 不调用 experiments/legacy 下任何脚本。
3. 正式 method list 不包含 NotImplemented 方法。
4. results 根目录不混放旧结果和新结果。
5. 旧顶层入口要么还能作为 wrapper 运行，要么在 MIGRATION_NOTES_v1.md 中明确说明替代入口。
6. LEGACY_AUDIT_v1.md 每个旧文件都有处理动作。
```

---

## 6. 配置系统要求

### 6.1 必须新增或修正 `cfg_formal.m`

正式配置必须采用 100×100 场景，并且所有关键参数都有注释，方便用户修改。

建议内容：

```matlab
function cfg = cfg_formal()
%CFG_FORMAL Formal experiment configuration for RSS LSRE-SDP localization.
% This configuration is used for thesis-level experiments.
% Users can modify node numbers, layouts, noise level, communication range,
% algorithm list, and Monte Carlo count here.

%% Reproducibility
cfg.seed = 7;                         % Random seed for repeatable Monte Carlo runs
cfg.exp.n_mc = 30;                    % Number of Monte Carlo trials; increase for final thesis figures

%% Simulation area
cfg.dim = 2;                          % V1 only supports 2D static localization
cfg.area = [0 100; 0 100];            % [xmin xmax; ymin ymax], unit: meter

%% Network size
cfg.n_anchors = 8;                    % Number of known anchor nodes
cfg.n_targets = 12;                   % Number of unknown target/source nodes

%% Node deployment
cfg.anchor_layout = 'boundary_uniform'; % 'boundary_uniform' | 'random_uniform' | 'circle' | 'clustered' | 'grid'
cfg.target_layout = 'random_uniform';   % 'random_uniform' | 'clustered' | 'edge_biased' | 'outside_anchor_hull'

%% RSS model
cfg.model.P0 = -40;                   % Reference RSS at d0, unit: dBm
cfg.model.beta = 4.0;                 % Path loss exponent / PLE
cfg.model.d0 = 1.0;                   % Reference distance, unit: meter
cfg.model.sigma_db = 3.0;             % RSS shadowing noise std, unit: dB
cfg.model.d_min = 1e-3;               % Numerical lower bound for log10(d/d0)

%% Graph / communication
cfg.graph.mode = 'range';             % 'full' or 'range'
cfg.graph.full_connect_noncoop = true;% Noncoop mode uses all AT links by default
cfg.graph.comm_range_at = 45;         % Anchor-target communication range, unit: meter
cfg.graph.comm_range_tt = 45;         % Target-target communication range, unit: meter
cfg.graph.require_anchor_reachable = true; % Require every target to connect to anchors through graph

%% Algorithm list
cfg.exp.methods = { ...
    'noncoop_lls', ...
    'noncoop_wls', ...
    'noncoop_ouyang_sdprss', ...
    'noncoop_tomic_socp', ...
    'noncoop_ding_mle_sdp', ...
    'noncoop_lsre_sdp', ...
    'coop_ouyang_sdprss', ...
    'coop_tomic_sdp', ...
    'coop_lsre_sdp' ...
};

%% CVX
cfg.cvx.solver = 'sdpt3';             % CVX solver
cfg.cvx.quiet = true;                 % Suppress CVX output during Monte Carlo
cfg.cvx.accept_inaccurate = true;     % Accept Inaccurate/Solved as usable, but record it

%% Output
cfg.io.results_dir = 'results';       % Root output folder
cfg.io.save_raw = true;               % Save raw .mat result
cfg.io.save_tables = true;            % Save CSV summary tables
cfg.io.save_figures = true;           % Save figures
cfg.io.save_reports = true;           % Save markdown reports
end
```

### 6.2 必须实现或修正 `normalize_cfg.m`

所有核心函数入口应调用：

```matlab
cfg = normalize_cfg(cfg);
```

它要做：

```text
1. 兼容旧 cfg.sim.side / cfg.sim.n_targets / cfg.sim.n_anchors 等字段；
2. 补齐缺失默认值；
3. 检查 area、dim、P0、beta、d0、sigma_db 合法性；
4. 检查 layout 字符串是否合法；
5. 检查 graph mode 合法；
6. 检查 CVX 配置存在；
7. 不要静默吞掉错误，应给出明确 error message。
```

---

## 7. 数据结构契约

### 7.1 `net`

`net` 只保存真实几何，不保存测量、不保存估计。

必须字段：

```matlab
net.anchor_pos          % 2 × n_anchors
net.target_pos_true     % 2 × n_targets
net.area                % [xmin xmax; ymin ymax]
net.dim                 % 2
net.anchor_layout
net.target_layout
net.meta
```

可以保留旧字段作为兼容 alias，但新代码不要依赖：

```matlab
net.node_pos            % legacy alias if existing
```

### 7.2 `edges`

`edges` 是权威拓扑。

必须字段：

```matlab
edges.at                % E_at × 2, [target_id, anchor_id]
edges.tt                % E_tt × 2, [target_i, target_j], target_i < target_j
edges.n_at
edges.n_tt
edges.mode
edges.comm_range_at
edges.comm_range_tt
edges.connectivity
```

### 7.3 `meas`

`meas` 保存每条边上的 RSS 和派生距离。

必须字段：

```matlab
meas.rss_at             % E_at × 1
meas.rss_tt             % E_tt × 1
meas.d_tilde_at         % E_at × 1, derived from RSS
meas.d_tilde_tt         % E_tt × 1, derived from RSS
meas.d_true_at          % E_at × 1, simulation truth only
meas.d_true_tt          % E_tt × 1, simulation truth only
meas.noise_at           % E_at × 1
meas.noise_tt           % E_tt × 1
```

Compatibility aliases allowed:

```matlab
meas.edge_at_idx = edges.at;
meas.edge_tt_idx = edges.tt;
```

But solver should prefer `edges`, not `meas.edge_*`.

### 7.4 `sol`

Solver output must have:

```matlab
sol.method
sol.target_pos_est       % 2 × n_targets
sol.valid                % 1 × n_targets logical
sol.status               % project-level status
sol.target_status        % per target status when applicable
sol.cvx_status           % raw CVX status string or cell array
sol.cvx_optval
sol.runtime_sec
sol.target_runtime_sec
sol.fail_reason
sol.extra
```

Do not mix project status and raw CVX status.

### 7.5 `stats`

Metrics output must have:

```matlab
stats.err_per_target
stats.valid_mask
stats.rmse_valid
stats.mean_error_valid
stats.median_error_valid
stats.max_error_valid
stats.success_rate
stats.target_success_rate
stats.cvx_failure_rate
stats.graph_failure_rate
stats.invalid_input_rate
stats.runtime_sec
stats.connectivity
```

---

## 8. 场景与测量函数要求

### 8.1 `generate_network(cfg)`

职责：生成锚点和 target 的真实位置。

不得生成 RSS。
不得生成估计值。

必须支持：

```text
boundary_uniform anchors
random_uniform anchors
circle anchors
clustered anchors
grid anchors
random_uniform targets
clustered targets
edge_biased targets
outside_anchor_hull targets
```

建议拆成：

```matlab
generate_anchor_positions(cfg)
generate_target_positions(cfg)
```

### 8.2 `build_edges(net, cfg)`

职责：根据场景和通信模式生成 AT / TT 边。

必须支持：

```text
full graph
range graph
noncoop full AT by default
coop AT + TT
```

必须输出 connectivity statistics。

### 8.3 `generate_rss_measurements(net, edges, cfg)`

职责：只给已有边生成 RSS 测量。

不得隐式重新建边。

流程：

```text
1. 根据 net 和 edges 计算 d_true；
2. 使用 RSS model 生成 rss_mean；
3. 加 dB Gaussian noise；
4. 使用 distance_from_rss 计算 d_tilde；
5. 检查 d_tilde 是否 finite / positive；
6. 保存 rss、d_true、d_tilde、noise。
```

---

## 9. Solver 实现要求

### 9.1 通用要求

所有 solver 必须：

```text
1. 调用 normalize_cfg；
2. 检查输入字段；
3. 不使用真实距离 d_true 进行定位；
4. 只使用 RSS 或 d_tilde；
5. 返回统一 sol 结构；
6. 捕获 CVX 不可用、CVX failed、invalid input、invalid d_tilde；
7. 记录 runtime；
8. 不在正式实验中直接 print 大量日志；
9. 不 silent fail。
```

### 9.2 非协作 LSRE-SDP

输入：

```text
net.anchor_pos
edges.at for each target
meas.rss_at or meas.d_tilde_at
cfg.model.P0 / beta / d0
```

流程：

```text
1. 对每个 target 单独取 AT 边；
2. 如果可见 anchor 数不足，标记 target failure；
3. RSS 距离反演得到 d_tilde；
4. 构造 LSRE-SDP；
5. CVX 求解；
6. 提取 target_pos_est；
7. 记录 target_status、target_runtime_sec、cvx_status。
```

### 9.3 协作 LSRE-SDP

输入：

```text
net.anchor_pos
edges.at
edges.tt
meas.rss_at
meas.rss_tt
cfg.model.P0 / beta / d0
```

流程：

```text
1. 检查 anchor reachability；
2. 对所有 AT / TT 边计算 d_tilde；
3. 构造联合变量；
4. 为 AT 边构造 LSRE 项；
5. 为 TT 边构造 LSRE 项；
6. 使用 SDP/SDR/Schur complement；
7. CVX 求解；
8. 提取所有 target 估计坐标；
9. 记录 CVX status、runtime、failure reason。
```

### 9.4 Baseline solver

每个 baseline 必须有明确文件头注释：

```text
算法来源
适用场景
是否非协作 / 协作
输入字段
输出字段
与 LSRE-SDP 的区别
限制
```

不要把 baseline 写成不可解释的黑盒。

---

## 10. V1 实验脚本

请按以下分类创建或重构实验脚本。

### 10.1 Core experiments

```text
experiments/core/exp_core_sigma_sweep.m
experiments/core/exp_core_anchor_count_sweep.m
experiments/core/exp_core_target_count_sweep.m
experiments/core/exp_core_comm_range_sweep.m
```

#### `exp_core_sigma_sweep.m`

扫描：

```matlab
sigma_list = [1 2 3 4 5 6];
```

方法：

```text
noncoop_lls
noncoop_wls
noncoop_ouyang_sdprss
noncoop_tomic_socp
noncoop_ding_mle_sdp
noncoop_lsre_sdp
coop_ouyang_sdprss
coop_tomic_sdp
coop_lsre_sdp
```

输出：

```text
RMSE vs sigma
runtime vs sigma
failure_rate vs sigma
CVX status table
```

#### `exp_core_anchor_count_sweep.m`

扫描：

```matlab
anchor_list = [4 6 8 12 16];
```

输出：

```text
RMSE vs n_anchors
runtime vs n_anchors
success_rate vs n_anchors
```

#### `exp_core_target_count_sweep.m`

扫描：

```matlab
target_list = [5 10 15 20];
```

重点：协作方法规模变化。

#### `exp_core_comm_range_sweep.m`

扫描：

```matlab
comm_range_list = [20 30 40 50 60 70];
```

输出：

```text
RMSE vs communication range
runtime vs communication range
AT edge count
TT edge count
anchor reachable rate
graph failure rate
```

### 10.2 Deployment experiments

```text
experiments/deployment/exp_target_layout_comparison.m
experiments/deployment/exp_anchor_layout_comparison.m
experiments/deployment/exp_bad_geometry_cases.m
```

Target layout list:

```matlab
target_layout_list = {'random_uniform','clustered','edge_biased','outside_anchor_hull'};
```

Anchor layout list:

```matlab
anchor_layout_list = {'boundary_uniform','random_uniform','circle','clustered','grid'};
```

### 10.3 Algorithm comparison experiments

```text
experiments/algorithms/exp_noncoop_algorithm_comparison.m
experiments/algorithms/exp_coop_algorithm_comparison.m
experiments/algorithms/exp_noncoop_vs_coop.m
experiments/algorithms/exp_runtime_comparison.m
```

### 10.4 Cooperation experiments

```text
experiments/cooperation/exp_tt_edge_ablation.m
experiments/cooperation/exp_connectivity_vs_range.m
experiments/cooperation/exp_graph_failure_analysis.m
```

### 10.5 Stability experiments

```text
experiments/stability/exp_cvx_status_statistics.m
experiments/stability/exp_failure_rate_summary.m
experiments/stability/exp_error_distribution_cdf.m
```

`calc_cdf.m` must be implemented for V1 if CDF experiment is included.

### 10.6 Demo scripts

```text
run_demo_noncoop.m
run_demo_coop.m
```

Demo scripts must generate topology figures and print concise summaries.

---

## 11. Results output requirements

Use structured results folder:

```text
results/
├── raw/
├── tables/
├── figures/
└── reports/
```

Every experiment must save:

```text
raw .mat result
CSV summary table
Markdown report
figures if plotting enabled
```

Tables must include at least:

```text
experiment_name
method
sweep_variable
sweep_value
n_mc
rmse_valid
mean_error_valid
median_error_valid
success_rate
cvx_failure_rate
graph_failure_rate
runtime_mean
runtime_median
cvx_status_counts
```

Do not overwrite results silently. Use run_id or timestamp.

---

## 12. Plotting requirements

Must support:

```text
RMSE curves
runtime curves
failure rate curves
connectivity curves
CDF curves
topology visualization
```

Topology plot must show:

```text
anchors
target true positions
target estimated positions
AT edges
TT edges
error lines
legend
title with scenario parameters
```

---

## 13. Tests and smoke checks

V1 must include tests for:

```text
cfg normalization
anchor layout generation
target layout generation
edge generation
RSS forward model
distance_from_rss inverse consistency
connectivity / anchor reachability
noncoop solver output contract
coop solver output contract
baseline solver output contract
metrics do not hide failure
experiment smoke run
```

Recommended test files:

```text
tests/test_cfg_normalize.m
tests/test_layout_generation.m
tests/test_edges.m
tests/test_rss_model.m
tests/test_solvers_contract.m
tests/test_metrics_failure_handling.m
tests/test_experiment_pack_smoke.m
```

Smoke run must be small and fast. It is allowed to use reduced area / small n_mc for tests.

---

## 14. Implementation order

Do not implement in random order. Follow this order:

```text
Phase 1: Inspect existing project
Phase 2: Create LEGACY_AUDIT_v1.md and classify every old code / experiment / result file
Phase 3: Move or wrap old files according to KEEP / REPAIR / WRAP / MIGRATE / LEGACY / ARCHIVE_RESULT actions
Phase 4: Fix / add config system
Phase 5: Implement layouts and network generation
Phase 6: Implement edges and connectivity
Phase 7: Implement RSS model and measurement generation
Phase 8: Standardize sol / stats output contracts
Phase 9: Implement / repair noncoop LLS and WLS
Phase 10: Implement / repair LSRE-SDP solvers
Phase 11: Implement / repair Ouyang baseline
Phase 12: Implement Tomic and Ding baselines
Phase 13: Implement metrics and CDF
Phase 14: Implement core experiments
Phase 15: Implement deployment / algorithm / cooperation / stability experiments
Phase 16: Implement plotting and result reports
Phase 17: Run smoke tests, not large formal experiments
Phase 18: Produce implementation summary, migration summary, and unresolved issues list
```

After each phase, run minimal tests relevant to that phase.

Do not run large Monte Carlo experiments unless explicitly requested.

---

## 15. What to report after coding

At the end of your coding pass, produce a concise report:

```text
1. Files changed
2. Files added
3. Old files kept / wrapped / migrated / moved to legacy
4. Old experiments migrated or archived
5. Old results archived and new results directory status
6. Algorithms implemented
7. Experiments implemented
8. Tests added / updated
9. Smoke test results
10. Known limitations
11. Anything intentionally deferred to V2
12. Any formulas or implementation details that need human verification
```

If a method could not be implemented reliably due to missing formula details, do not fake it. State it explicitly and remove it from active experiment lists until implemented.

---

## 16. Human verification checkpoints

Before marking V1 complete, ask for human verification on:

```text
1. Ouyang RSS/path-loss symbol conversion
2. Tomic SOCP/SDP exact formulation
3. Ding MLE-SDP exact formulation
4. WLS weight choice
5. LSRE-SDP Schur complement constraints
6. CVX acceptance rule for Inaccurate/Solved
7. Formal n_mc value for thesis final runs
8. Whether P0=-40, beta=4 should fully replace old P0=-55, beta=2 defaults
```

Do not silently choose controversial formulas.

---

## 17. Final reminder

The project is not a collection of isolated MATLAB scripts. It must read as one coherent graduation design implementation:

```text
WSN scenario
→ node deployment
→ RSS measurement
→ multiplicative error
→ relative error criterion
→ LSRE-SDP
→ traditional baselines
→ noncoop/coop comparison
→ Monte Carlo experiments
→ RMSE/runtime/failure/connectivity figures
→ thesis support
```

When in doubt, prefer explicitness, comments, and small verifiable steps over clever but opaque code.
