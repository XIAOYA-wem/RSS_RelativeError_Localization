# V1 冻结验收审计报告

**审计日期**：2026-05-10
**审计范围**：V1 正式实验管线全链路
**审计结论**：V1 基本满足冻结条件，存在 2 项必须修复项和 3 项建议修复项

---

## 1. 项目目录总览

```
RSS_RelativeError_Localization/
├── startup.m                          ← 路径初始化
├── run_smoke.m                        ← 冒烟测试入口
├── run_demo_noncoop.m                 ← 非协作演示
├── run_demo_coop.m                    ← 协作演示
├── test_env.m                         ← 环境检查
├── times.m                            ← 快速验证（n_mc=1）
├── config/                            ← 配置系统（4 文件）
├── src/
│   ├── model/     (3 文件)            ← 路径损耗模型
│   ├── sim/       (5 文件)            ← 仿真场景生成
│   ├── solver/    (11 文件)           ← 定位求解器
│   ├── metrics/   (4 文件)            ← 评估指标
│   ├── plotting/  (7 文件)            ← 绘图函数
│   ├── io/        (3 文件)            ← 输入输出
│   ├── utils/     (3 文件)            ← 工具函数
│   └── graph/     (不存在)            ← 图连通性（功能嵌入 build_edges.m）
├── experiments/   (15 文件)           ← 实验脚本
├── tests/         (7 文件)            ← 测试
├── docs/          (26 文件)           ← 文档
├── results/                           ← 实验结果输出
├── cvx/                               ← 第三方 CVX 工具箱
├── expired/       (31 文件)           ← V1 之前过期代码（已排除路径）
└── references/                        ← 参考文献
```

**活跃 .m 文件总计**：约 58 个（不含 expired/ 和 cvx/）

---

## 2. 正式入口脚本检查

| 入口脚本 | 存在 | 可调用 | 说明 |
|----------|------|--------|------|
| `startup.m` | YES | YES | 路径初始化，排除 expired/ |
| `run_smoke.m` | YES | YES | 最小场景冒烟测试 |
| `run_demo_noncoop.m` | YES | YES | 5 种非协作方法演示 |
| `run_demo_coop.m` | YES | YES | 3 种协作方法演示 |
| `experiments/run_formal_experiment_pack.m` | YES | YES | 正式实验包入口（4 组核心实验） |

**注意**：根目录没有 `run_formal_experiment_pack.m` 的快捷入口，需要调用 `experiments/run_formal_experiment_pack(cfg_formal())`。

---

## 3. 配置文件检查

| 文件 | 存在 | 状态 | 说明 |
|------|------|------|------|
| `config/cfg_formal.m` | YES | 正常 | 正式实验配置（100×100m, P0=-40, beta=4, 6 种方法） |
| `config/cfg_smoke.m` | YES | 正常 | 冒烟测试配置（10×10m） |
| `config/cfg_demo.m` | YES | 正常 | 演示配置（6 锚点 + 5 目标） |
| `config/normalize_cfg.m` | YES | 正常 | 配置规范化（向后兼容映射） |
| `config/cfg_default.m` | NO | 已移入 expired/ | 旧版默认配置，V1 不使用 |

**cfg_formal.m 方法列表**（6 种正式方法）：
```matlab
cfg.exp.methods = {
    'noncoop_lls',            % 线性最小二乘基线
    'noncoop_wls',            % 加权最小二乘基线
    'noncoop_ouyang_sdprss',  % Ouyang 2010 SDP-RSS 基线
    'noncoop_tomic_socp',     % Tomic 2015 SOCP 基线
    'noncoop_lsre_sdp',       % LSRE-SDP 非协作（论文核心）
    'coop_lsre_sdp'           % LSRE-SDP 协作（论文核心）
};
```

**被阻断的方法**（3 种，不参与正式实验）：
- `noncoop_ding_mle_sdp` — 公式错误，RMSE=277
- `coop_ouyang_sdprss` — 协作扩展未经验证
- `coop_tomic_sdp` — 协作线性化形式未经验证

---

## 4. 模型模块检查（src/model/）

| 文件 | 存在 | 功能 | 状态 |
|------|------|------|------|
| `path_loss_model.m` | YES | 对数距离路径损耗模型 | 正常 |
| `rss_from_distance.m` | YES | 距离 → RSS（含阴影噪声） | 正常 |
| `distance_from_rss.m` | YES | RSS → 距离反演 | 正常 |

**V1 模型假设**：已知 P0、已知 beta、已知 d0、log-normal shadowing。全部满足。

---

## 5. 仿真模块检查（src/sim/）

| 文件 | 存在 | 功能 | 状态 |
|------|------|------|------|
| `generate_network.m` | YES | 网络生成入口 | 正常 |
| `generate_anchor_positions.m` | YES | 锚节点布局（5 种策略） | 正常 |
| `generate_target_positions.m` | YES | 目标节点布局（4 种策略） | 正常 |
| `build_edges.m` | YES | 边构建 + BFS 连通性分析 | 正常 |
| `generate_rss_measurements.m` | YES | RSS 测量生成 | 正常 |
| `build_circle_anchor_network.m` | NO | 已移入 expired/sim/ | 旧版专用 |

**说明**：`src/graph/` 目录不存在。图连通性功能（BFS 锚节点可达性分析、连通性统计）嵌入在 `build_edges.m` 和 `evaluate_solution.m` 中。这不是问题，只是目录组织方式与预期不同。

---

## 6. 图连通性模块检查

| 预期文件 | 实际位置 | 状态 |
|----------|----------|------|
| `check_anchor_reachability.m` | 嵌入 `solve_coop_lsre_sdp.m`（内联 BFS） | 功能存在 |
| `compute_connectivity_stats.m` | 嵌入 `build_edges.m`（.connectivity 字段） | 功能存在 |
| `build_adjacency_from_edges.m` | 不存在 | 未实现，不需要 |

图连通性功能完整，只是没有独立为 `src/graph/` 模块。

---

## 7. Solver 方法清单

### 7.1 正式实验中的 6 种方法

| # | Method ID | 文件路径 | 函数名 | 实现 | CVX | 可进入正式实验 |
|---|-----------|----------|--------|------|-----|----------------|
| 1 | `noncoop_lls` | `src/solver/baseline/solve_noncoop_lls.m` | `solve_noncoop_lls` | 真实 | 否 | YES |
| 2 | `noncoop_wls` | `src/solver/baseline/solve_noncoop_wls.m` | `solve_noncoop_wls` | 真实 | 否 | YES |
| 3 | `noncoop_ouyang_sdprss` | `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` | `solve_noncoop_ouyang_sdprss` | 真实 | 是 | YES |
| 4 | `noncoop_tomic_socp` | `src/solver/tomic/solve_noncoop_tomic_socp.m` | `solve_noncoop_tomic_socp` | 真实 | 是 | YES |
| 5 | `noncoop_lsre_sdp` | `src/solver/lsre/solve_noncoop_lsre_sdp.m` | `solve_noncoop_lsre_sdp` | 真实 | 是 | YES |
| 6 | `coop_lsre_sdp` | `src/solver/lsre/solve_coop_lsre_sdp.m` | `solve_coop_lsre_sdp` | 真实 | 是 | YES |

### 7.2 被阻断的 3 种方法

| # | Method ID | 文件路径 | 函数名 | 实现 | 阻断原因 | 可进入正式实验 |
|---|-----------|----------|--------|------|----------|----------------|
| 7 | `noncoop_ding_mle_sdp` | `src/solver/ding/solve_noncoop_ding_mle_sdp.m` | `solve_noncoop_ding_mle_sdp` | 真实但有缺陷 | Schur 补方向错误，RMSE=277 | **NO** |
| 8 | `coop_ouyang_sdprss` | `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | `solve_coop_ouyang_sdprss` | 真实 | 协作扩展未经论文验证 | **NO** |
| 9 | `coop_tomic_sdp` | `src/solver/tomic/solve_coop_tomic_sdp.m` | `solve_coop_tomic_sdp` | 真实 | 协作线性化形式未经验证 | **NO** |

### 7.3 向后兼容薄包装

| # | Method ID | 文件路径 | 函数名 | 类型 | 说明 |
|---|-----------|----------|--------|------|------|
| 10 | `noncoop_ls` | `src/solver/solve_noncoop_ls.m` | `solve_noncoop_ls` | 薄包装 | 转发到 `solve_noncoop_lls` |
| 11 | `noncoop_sdp` | `src/solver/solve_noncoop_sdp.m` | `solve_noncoop_sdp` | 薄包装 | 转发到 `solve_noncoop_ouyang_sdprss` |

---

## 8. 输出结构一致性分析

### 非协作求解器（6 个）输出字段

| 字段 | lls | wls | ouyang | tomic | ding | lsre |
|------|-----|-----|--------|-------|------|------|
| `method` | YES | YES | YES | YES | YES | YES |
| `target_pos_est` | YES | YES | YES | YES | YES | YES |
| `valid` | YES | YES | YES | YES | YES | YES |
| `status` | YES | YES | YES | YES | YES | YES |
| `runtime_sec` | YES | YES | YES | YES | YES | YES |
| `target_status` | YES | YES | YES | YES | YES | YES |
| `target_runtime_sec` | YES | YES | YES | YES | YES | YES |
| `cvx_status` | N/A | N/A | YES | YES | YES | YES |
| `fail_reason` | YES | YES | YES | YES | YES | YES |
| `extra` | YES | YES | YES | YES | YES | YES |

非协作求解器输出结构完全一致。

### 协作求解器（3 个）输出字段

| 字段 | coop_ouyang | coop_tomic | coop_lsre |
|------|-------------|------------|-----------|
| `method` | YES | YES | YES |
| `target_pos_est` | YES | YES | YES |
| `valid` | YES | YES | YES |
| `status` | YES | YES | YES |
| `runtime_sec` | YES | YES | YES |
| `target_status` | **NO** | **NO** | **NO** |
| `target_runtime_sec` | **NO** | **NO** | **NO** |
| `cvx_status` | **NO** | **NO** | **NO** |
| `fail_reason` | YES | YES | YES |
| `extra` | YES | YES | YES |

**所有 3 个协作求解器缺少 `target_status`、`target_runtime_sec`、`cvx_status` 三个字段。**

**影响评估**：`evaluate_solution.m` 和 `exp_formal_utils.m` 中的 `run_methods` 不依赖这三个缺失字段。它们使用 `sol.status`、`sol.valid`、`sol.target_pos_est` 和 `sol.runtime_sec`，这些字段都存在。因此**不影响正式实验运行**，但会影响调试时的逐目标诊断。

---

## 9. 占位函数清单

| 文件 | 类型 | 说明 |
|------|------|------|
| `src/metrics/summarize_runs.m` | 弃用存根 | 调用即 warning，返回空。替代：`exp_formal_utils('build_summary_table')` |
| `experiments/run_montecarlo.m` | 弃用存根 | 调用即 error。替代：`run_formal_experiment_pack(cfg_formal())` |
| `src/solver/solve_noncoop_ls.m` | 薄包装 | 转发到 `solve_noncoop_lls` |
| `src/solver/solve_noncoop_sdp.m` | 薄包装 | 转发到 `solve_noncoop_ouyang_sdprss`，输出结构不一致 |

---

## 10. V2 / Future Work 内容清单

**扫描结果：项目中不存在任何 V2 禁止内容。**

以下关键词在活跃代码（排除 expired/ 和 cvx/）中零匹配：

| 关键词 | 匹配数 | 说明 |
|--------|--------|------|
| unknown_p0 / unknown P0 | 0 | — |
| unknown_beta / unknown PLE | 0 | — |
| nlos / NLOS | 0 | — |
| anchor_uncertainty | 0 | — |
| real_experiment / hardware | 0 | — |
| distributed (定位上下文) | 0 | 仅 CVX 第三方库的许可证文本 |
| mixed_sdp_socp | 0 | — |
| crlb / CRLB | 0 | — |
| fingerprint | 0 | — |
| deep_learning / neural | 0 | — |
| security / attack / malicious | 0 | — |
| fcup / FCUP | 0 | — |
| socp_u / SOCP_U | 0 | — |

**结论**：V1 代码路径干净，无 V2 内容混入。

---

## 11. 当前项目是否满足 V1 冻结条件

**结论：基本满足，但有 2 项必须修复。**

| V1 要求 | 满足 | 说明 |
|---------|------|------|
| 2D static WSN | YES | 100×100m 方形区域 |
| Known anchor positions | YES | 5 种布局策略 |
| Known P0 | YES | cfg.model.P0 = -40 |
| Known beta / PLE | YES | cfg.model.beta = 4.0 |
| Known d0 | YES | cfg.model.d0 = 1 |
| Log-normal shadowing | YES | rss_from_distance.m |
| Centralized MATLAB/CVX | YES | SDPT3 求解器 |
| Monte Carlo only | YES | n_mc = 30 |
| Non-coop + coop | YES | 5 noncoop + 1 coop 正式方法 |
| LSRE-SDP as main method | YES | noncoop_lsre_sdp + coop_lsre_sdp |
| Traditional baselines | YES | LLS, WLS, Ouyang-SDP, Tomic-SOCP |
| No forbidden V2 content | YES | 全部 13 个关键词零匹配 |

---

## 12. 必须修复项

### M0：src/ 中 20 个文件引用已移除的 cfg_default()

**问题**：`cfg_default.m` 已移入 `expired/config/`，但 `src/` 下 20 个文件仍有 `cfg = cfg_default()` 作为默认参数回退。如果在不提供 cfg 的情况下单独调用这些函数，会报 "Undefined function 'cfg_default'" 错误。

**影响**：正式管线中 cfg 始终由调用者提供，不影响正式实验。但影响独立调用和调试。

**修复**：将所有 `cfg_default()` 替换为 `cfg_formal()`。已在本轮修复。

### M1：Ding MLE-SDP 缺少硬阻断

**问题**：`solve_noncoop_ding_mle_sdp.m` 有公式错误（Schur 补方向反），RMSE=277（10×10m 场景），但函数体内没有 `error()` 或 `return` 阻断。虽然 `cfg_formal.m` 的方法列表不包含它，但如果有人手动调用会静默返回错误结果。

**建议修复**：在函数开头添加：
```matlab
error('solve_noncoop_ding_mle_sdp:Blocked', ...
    '此方法公式有误（Schur 补方向错误），不参与正式实验。');
```

### M2：协作求解器输出结构缺字段

**问题**：所有 3 个协作求解器缺少 `target_status`、`target_runtime_sec`、`cvx_status` 字段。虽然不影响正式实验运行（`evaluate_solution` 和 `run_methods` 不依赖这些字段），但违反了输出契约一致性。

**影响**：低。不影响正式实验结果。

**建议修复**：在协作求解器中补充这三个字段（对于联合求解，`target_status` 可设为统一状态的 cell 数组，`cvx_status` 直接赋值）。

---

## 13. 建议修复项

### S1：根目录缺少正式实验快捷入口

**问题**：`run_formal_experiment_pack.m` 仅在 `experiments/` 下，根目录没有快捷入口。

**建议**：在根目录创建 `run_formal_experiment_pack.m` 包装器，或在 `run_smoke.m` 注释中明确说明正式实验入口位置。

### S2：cooperation 扩展实验与核心实验功能重叠

**问题**：`experiments/cooperation/exp_connectivity_vs_range.m` 与 `exp_core_comm_range_sweep.m` 扫描同一变量（通信范围），功能重叠。

**建议**：保留两者。`exp_connectivity_vs_range` 额外输出连通性统计（AT/TT 边数），有独立价值。

### S3：`solve_noncoop_sdp.m` 薄包装输出不一致

**问题**：此包装器缺少 `valid`、`fail_reason`、`extra` 字段，添加了非标准的 `pos_est`、`target_idx` 字段。

**影响**：仅影响旧版实验代码（已移入 expired/），不影响正式管线。

**建议**：不修复。此包装器仅为向后兼容保留。

---

## 14. 不建议继续扩展项

| 项目 | 原因 |
|------|------|
| 修复 Ding MLE-SDP 公式 | 论文中仅作为参考方法提及，阻断即可 |
| 验证 coop_ouyang_sdprss 协作公式 | 非论文核心贡献，阻断即可 |
| 验证 coop_tomic_sdp 协作公式 | 非论文核心贡献，阻断即可 |
| 添加 CRLB | V2 内容，不在 V1 范围 |
| 添加 NLOS 处理 | V2 内容 |
| 添加未知 P0/beta 估计 | V2 内容 |
| 添加真实硬件实验 | V2 内容 |
| 重构 src/graph/ 独立模块 | 当前嵌入方案可工作，不值得在冻结阶段改动 |

---

## 附录：正式实验调用链

```
cfg_formal()                              config/cfg_formal.m
    ↓
run_formal_experiment_pack(cfg)           experiments/run_formal_experiment_pack.m
    ↓
exp_core_sigma_sweep(cfg)                 experiments/core/exp_core_sigma_sweep.m
exp_core_anchor_count_sweep(cfg)          experiments/core/exp_core_anchor_count_sweep.m
exp_core_target_count_sweep(cfg)          experiments/core/exp_core_target_count_sweep.m
exp_core_comm_range_sweep(cfg)            experiments/core/exp_core_comm_range_sweep.m
    ↓ (每个实验内部)
generate_network(cfg)                     src/sim/generate_network.m
build_edges(net, cfg)                     src/sim/build_edges.m
generate_rss_measurements(net, edges, cfg) src/sim/generate_rss_measurements.m
    ↓
exp_formal_utils('run_methods', ...)      experiments/exp_formal_utils.m
    ↓ (对 cfg.exp.methods 中的每个方法)
dispatch_solver(method, ...)              experiments/exp_formal_utils.m
    ↓
solve_noncoop_lls / solve_noncoop_wls / solve_noncoop_ouyang_sdprss /
solve_noncoop_tomic_socp / solve_noncoop_lsre_sdp / solve_coop_lsre_sdp
    ↓
evaluate_solution(sol, net, cfg, edges)   src/metrics/evaluate_solution.m
    ↓
结果收集 → 汇总表 → .mat + .csv 保存
```
