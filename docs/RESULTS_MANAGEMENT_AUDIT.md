# RESULTS_MANAGEMENT_AUDIT

**审计日期**：2026-05-10
**审计类型**：只读审计，不修改任何代码
**审计范围**：全部实验入口、保存逻辑、输出目录结构

---

## 1. 审计结论

**当前结果管理是否足以直接跑正式实验？**
是。4 个 core 实验的保存逻辑完整，每次运行生成 .mat + .csv，包含 config snapshot、seed、sweep 参数、方法列表、MC 次数。可以跑正式实验并拿到可用结果。

**是否存在覆盖风险？**
低。run_id 包含时间戳（秒级），同一秒内重复运行同一实验才会覆盖。实践中几乎不会发生。

**是否存在 demo/smoke/formal 混杂风险？**
是。所有结果（formal / demo / smoke / test）都写入同一个 `results/raw/` 和 `results/tables/` 目录，仅靠 run_id 中的 name 字段区分。demo 的 topology 图也保存在 `results/figures/` 下。

**是否建议先做最小整理再跑正式实验？**
建议做低风险的最小整理（见第 8 节），但不阻塞正式实验。当前体系可以先跑，后续再整理。

---

## 2. 当前结果目录结构

```
results/
├── raw/                          ← .mat 原始数据（所有实验混在一起）
├── tables/                       ← .csv 汇总表（所有实验混在一起）
├── figures/                      ← .png 图片（demo topology 图在此）
├── logs/                         ← 目录存在但为空
├── reports/                      ← 目录存在但为空
├── legacy_pre_v1/                ← V1 之前的历史结果（已归档）
│   ├── root_results/
│   └── teacher_report_pack/
├── formal_experiment_pack_summary.md  ← pack 运行后生成的索引
└── .gitkeep
```

根目录下不存在 `figures/`、`outputs/`、`logs/` 目录。

---

## 3. 当前保存逻辑

### 3.1 保存相关函数

| 函数 | 文件 | 功能 |
|------|------|------|
| `make_run_id` | `src/io/make_run_id.m` | 生成 run_id：`{timestamp}_{name}_s{seed}` |
| `save_results` | `src/io/save_results.m` | 保存单个 .mat 文件（cfg + stats + run_id + timestamp） |
| `load_results` | `src/io/load_results.m` | 加载 .mat 文件 |
| `save_experiment_results` | `src/io/save_experiment_results.m` | 统一保存（config + raw + 4 种 CSV）— Gate 1 新增，**尚未被任何实验调用** |
| `save_figure` | `src/plotting/save_figure.m` | 保存图片到 `results/figures/{exp}_{plot}_{timestamp}.png` |
| `ensure_dir` | `src/utils/ensure_dir.m` | 确保目录存在 |

### 3.2 保存逻辑分布

每个 core 实验内部自行保存，逻辑完全相同：
```matlab
cfg.name = 'formal_exp1_sigma';       % 设置实验名
runId = make_run_id(cfg);              % 生成 run_id
resultsDir = fullfile(cfg.io.results_dir, 'raw');   % results/raw/
tablesDir = fullfile(cfg.io.results_dir, 'tables'); % results/tables/
save(resultFile, 'cfg', 'stats', 'runId');           % 保存 .mat
writetable(summaryTable, tableFile);                 % 保存 .csv
```

**关键发现**：保存逻辑在 4 个 core 实验 + 4 个辅助实验中**完全重复**，没有使用 `save_experiment_results`。

---

## 4. 四个 core 实验输出检查

### 4.1 输出内容矩阵

| 输出项 | exp1_sigma | exp2_anchor | exp3_target | exp4_comm_range |
|--------|-----------|-------------|-------------|-----------------|
| .mat 原始数据 | YES | YES | YES | YES |
| .csv 汇总表 | YES | YES | YES | YES |
| config snapshot（.mat 内） | YES | YES | YES | YES |
| run_id（.mat 内） | YES | YES | YES | YES |
| seed（cfg 内） | YES | YES | YES | YES |
| n_mc（stats 内） | YES | YES | YES | YES |
| method_list（stats 内） | YES | YES | YES | YES |
| sweep_values（stats 内） | YES | YES | YES | YES |
| rmse_cube（stats 内） | YES | YES | YES | YES |
| fail_cube（stats 内） | YES | YES | YES | YES |
| config_used.mat（独立文件） | **NO** | **NO** | **NO** | **NO** |
| method_status_table.csv | **NO** | **NO** | **NO** | **NO** |
| runtime_table.csv | **NO** | **NO** | **NO** | **NO** |
| connectivity_table.csv | **NO** | **NO** | **NO** | **NO** |
| RMSE figure（自动保存） | **NO** | **NO** | **NO** | **NO** |
| experiment_summary.md | **NO** | **NO** | **NO** | **NO** |
| git commit hash | **NO** | **NO** | **NO** | **NO** |
| MATLAB/CVX 版本 | **NO** | **NO** | **NO** | **NO** |
| timestamp（.mat 内） | **NO** | **NO** | **NO** | **NO** |

**说明**：
- config snapshot 保存在 .mat 文件的 `cfg` 变量中，不是独立文件
- run_id 包含时间戳，但 .mat 内没有额外的 `timestamp` 字段
- 图片需要手动调用 `plot_rmse_curve(stats, cfg)` 后才会保存，实验脚本不会自动画图
- `save_experiment_results` 函数已实现但未被任何实验调用

### 4.2 各实验 run_id 命名

| 实验 | cfg.name | run_id 示例 |
|------|----------|-------------|
| exp1_sigma | `formal_exp1_sigma` | `20260510_183000_formal_exp1_sigma_s7` |
| exp2_anchor | `formal_exp2_anchors` | `20260510_183500_formal_exp2_anchors_s7` |
| exp3_target | `formal_exp3_targets` | `20260510_184000_formal_exp3_targets_s7` |
| exp4_comm_range | `formal_exp4_comm_range` | `20260510_184500_formal_exp4_comm_range_s7` |

---

## 5. 多次运行管理检查

| 检查项 | 状态 | 说明 |
|--------|------|------|
| run_id | YES | `{timestamp}_{name}_s{seed}`，秒级时间戳 |
| timestamp | 部分 | run_id 内嵌时间戳，但 .mat 内无独立 timestamp 字段 |
| config snapshot | YES | .mat 内保存完整 cfg |
| manifest | **NO** | 无运行清单，只有 pack 级别的 summary.md |
| 多次运行区分 | YES | 不同秒的运行生成不同 run_id |
| 覆盖保护 | 低风险 | 同一秒内重复运行才会覆盖 |

---

## 6. 覆盖与混杂风险

### 6.1 风险清单

| # | 风险 | 严重度 | 说明 |
|---|------|--------|------|
| 1 | formal / demo / smoke 结果混在同一目录 | 中 | `results/raw/` 下无法一眼区分来源 |
| 2 | 图片混杂 | 中 | demo 的 topology 图和 formal 的 RMSE 图都在 `results/figures/` |
| 3 | 无 manifest | 低 | 无法快速知道"这次运行包含了什么" |
| 4 | 无独立 config_used.mat | 低 | config 在 .mat 内，需要 load 才能查看 |
| 5 | 图片不自动保存 | 低 | 需手动调用 `plot_rmse_curve` |
| 6 | 无 git commit hash | 低 | 无法追溯代码版本 |
| 7 | 无 MATLAB/CVX 版本记录 | 低 | 无法复现环境 |
| 8 | 无 runtime/connectivity CSV | 低 | 这些数据在 .mat 内有，但没有独立 CSV |
| 9 | logs/ 目录为空 | 低 | 无求解器日志 |
| 10 | 辅助实验保存逻辑与 core 重复 | 低 | 代码重复，但功能正确 |

### 6.2 非风险项

- 覆盖风险：run_id 含秒级时间戳，实际不会覆盖
- seed 丢失风险：seed 在 cfg 内，已保存
- 方法列表丢失风险：method_list 在 stats 内，已保存
- MC 次数丢失风险：n_mc 在 stats 内，已保存

---

## 7. 建议的新目录结构

基于当前项目实际情况，建议如下（不强制实施）：

```
results/
├── formal/
│   └── {run_id}/                    ← 每次 pack 运行一个目录
│       ├── manifest.md              ← 运行清单（实验列表、seed、方法、MC）
│       ├── config_used.mat          ← 配置快照
│       ├── exp1_sigma/
│       │   ├── raw.mat
│       │   ├── summary_table.csv
│       │   ├── figures/
│       │   └── logs/
│       ├── exp2_anchors/
│       │   ├── raw.mat
│       │   ├── summary_table.csv
│       │   ├── figures/
│       │   └── logs/
│       ├── exp3_targets/
│       │   └── ...
│       └── exp4_comm_range/
│           └── ...
├── demo/
│   └── {run_id}/
│       ├── raw.mat
│       └── figures/
├── smoke/
│   └── {run_id}/
│       └── ...
├── test/
│   └── ...
└── discarded/                       ← 废弃/调试结果
```

**但这需要改动所有实验脚本的保存路径，风险中等。** 如果不想改，当前扁平结构也能工作。

---

## 8. 最小施工方案

### A. 低风险（建议在跑正式实验前完成）

| # | 改动 | 涉及文件 | 说明 |
|---|------|----------|------|
| 1 | 4 个 core 实验末尾自动调用 `plot_rmse_curve` | `experiments/core/exp_core_*.m` | 每个实验末尾加 2 行画图代码 |
| 2 | 4 个 core 实验末尾自动保存 manifest | `experiments/core/exp_core_*.m` | 每个实验末尾写一个小 .md 文件 |
| 3 | `run_formal_experiment_pack` 保存 pack 级 config | `experiments/run_formal_experiment_pack.m` | 在 pack 目录下保存 `config_used.mat` |
| 4 | .mat 内增加 timestamp 字段 | 4 个 core 实验 | `save(resultFile, 'cfg', 'stats', 'runId', 'timestamp')` |

### B. 中风险（可在正式实验后做）

| # | 改动 | 涉及文件 | 说明 |
|---|------|----------|------|
| 5 | 统一使用 `save_experiment_results` | 4 个 core 实验 + 辅助实验 | 减少代码重复，但需要调整返回值 |
| 6 | demo/smoke 结果保存到子目录 | `run_smoke.m`, `run_demo_*.m` | 设置 `cfg.io.results_dir = 'results/smoke'` |
| 7 | 图片按实验分目录 | `src/plotting/save_figure.m` | `results/figures/{exp_name}/` 而非扁平 |

### C. 高风险（不建议现在做）

| # | 改动 | 原因 |
|---|------|------|
| 8 | 重构所有实验入口的目录传参 | 改动面太大 |
| 9 | 重写结果汇总逻辑 | `build_summary_table` 已被所有实验使用 |
| 10 | 修改 raw_results 数据结构 | 会破坏已有 .mat 文件的兼容性 |

---

## 9. 不建议改动项

| 文件/模块 | 原因 |
|-----------|------|
| `exp_formal_utils.m` 的 `run_methods` | 所有实验的核心调度，改动影响面大 |
| `exp_formal_utils.m` 的 `build_summary_table` | 所有实验的汇总表构建器 |
| `evaluate_solution.m` | 指标计算核心 |
| 所有 solver 文件 | 算法核心，不在本次范围 |
| `cfg_formal.m` 的方法列表 | 已冻结 |
| `cfg_smoke.m` 的方法列表 | 已修复 |
| `make_run_id.m` | 当前格式足够用 |
| `results/legacy_pre_v1/` | 历史归档，不动 |

---

## 10. 下一步建议

**可以直接跑正式实验。** 当前保存体系功能完整，每次运行有唯一的 run_id，config 和 seed 都已保存。

建议在跑正式实验的同时做以下低风险改动（不影响实验逻辑）：

1. 4 个 core 实验末尾自动调用 `plot_rmse_curve` 保存图片
2. .mat 内增加 `timestamp` 字段
3. `run_formal_experiment_pack` 保存 pack 级 config_used.mat

这些改动可以在第一次正式实验跑完后、第二次跑之前插入，不影响第一次的结果。
