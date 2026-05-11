# RESULTS_MANAGEMENT_IMPLEMENTATION

**实施日期**：2026-05-10
**实施范围**：正式实验结果目录体系最小施工
**实施结论**：完成。正式实验结果现在保存到独立 pack 目录，旧结果不受影响。

---

## 1. 修改文件列表

| 文件 | 修改内容 |
|------|----------|
| `experiments/run_formal_experiment_pack.m` | 重写：创建 pack 目录、保存 config_used.mat、生成 manifest.md、自动保存图表 |
| `experiments/core/exp_core_sigma_sweep.m` | .mat 增加 timestamp 字段，out 增加 timestamp 字段 |
| `experiments/core/exp_core_anchor_count_sweep.m` | 同上 |
| `experiments/core/exp_core_target_count_sweep.m` | 同上 |
| `experiments/core/exp_core_comm_range_sweep.m` | 同上 |

**新增文件**：无（仅修改现有文件）

---

## 2. 新结果目录结构

```
results/
├── formal/                              ← 新增：正式实验专用目录
│   └── yyyymmdd_HHMMSS_formal_pack_s7/
│       ├── manifest.md                  ← 运行清单
│       ├── config_used.mat              ← 配置快照
│       ├── exp1_sigma/
│       │   ├── raw/                     ← .mat 原始数据
│       │   ├── tables/                  ← .csv 汇总表
│       │   ├── figures/                 ← .png 图表（自动保存）
│       │   └── logs/                    ← 预留
│       ├── exp2_anchors/
│       │   ├── raw/
│       │   ├── tables/
│       │   ├── figures/
│       │   └── logs/
│       ├── exp3_targets/
│       │   └── ...
│       └── exp4_comm_range/
│           └── ...
├── raw/                                 ← 旧目录，未修改
├── tables/                              ← 旧目录，未修改
├── figures/                             ← 旧目录，未修改
├── legacy_pre_v1/                       ← 旧目录，未修改
└── ...
```

---

## 3. 是否保持单独 core 实验原行为

**是。** 单独运行时 `cfg.io.results_dir` 保持默认值 `'results'`，结果保存到 `results/raw/` 和 `results/tables/`。通过 pack 运行时 `cfg.io.results_dir` 被设置为 pack 子目录，结果保存到对应位置。

实现方式：core 实验函数从 `cfg.io.results_dir` 读取保存路径，不做任何硬编码路径判断。

---

## 4. 是否保持旧 results 不动

**是。** 未删除、未移动、未修改 `results/raw/`、`results/tables/`、`results/figures/`、`results/legacy_pre_v1/` 中的任何文件。

---

## 5. manifest.md 字段说明

| 字段 | 来源 | 示例 |
|------|------|------|
| pack_run_id | `sprintf('%s_formal_pack_s%d', timestamp, seed)` | `20260510_183000_formal_pack_s7` |
| timestamp | `datestr(now, 'yyyymmdd_HHMMSS')` | `20260510_183000` |
| seed | `cfg.seed` | `7` |
| n_mc | `cfg.exp.n_mc` | `30` |
| area | `cfg.area` | `[0 100; 0 100]` |
| n_anchors | `cfg.n_anchors` | `8` |
| n_targets | `cfg.n_targets` | `12` |
| dim | `cfg.dim` | `2` |
| 方法列表 | `cfg.exp.methods` | 6 个 Included methods |
| Blocked methods | 硬编码 | `NO` |
| CVX 配置 | `cfg.cvx.*` | solver, accept_inaccurate, precision |
| 实验列表 | 4 个实验的扫描变量和值 | 表格形式 |
| 每个实验输出 | 子目录结构说明 | raw/ tables/ figures/ logs/ |

---

## 6. config_used.mat 字段说明

| 变量 | 内容 |
|------|------|
| `cfg` | 完整配置结构体（含 model, graph, exp, cvx, io 等） |
| `packRunId` | pack 运行标识字符串 |
| `timestamp` | 保存时间戳 |

---

## 7. 自动保存 figure 是否完成

**是。** `run_formal_experiment_pack` 在每个 core 实验结束后自动调用：
- `plot_rmse_curve(stats, cfg)` — RMSE vs 扫描变量
- `plot_failure_rate_curve(stats, cfg)` — 失败率 vs 扫描变量
- `plot_runtime_curve(stats, cfg)` — 运行时间 vs 扫描变量

这些绘图函数内部调用 `save_figure(fig, cfg, ...)`，自动使用 `cfg.io.results_dir/figures/` 作为保存目录。

绘图失败不影响实验结果，仅输出 warning。

---

## 8. timestamp 是否已写入 .mat

**是。** 4 个 core 实验的 save 调用已改为：

```matlab
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
save(resultFile, 'cfg', 'stats', 'runId', 'timestamp');
```

---

## 9. 是否有任何高风险改动

**无。** 本次改动：

- 未修改任何 solver
- 未修改 evaluate_solution
- 未修改 exp_formal_utils 的 run_methods / build_summary_table
- 未修改 raw_results / stats 数据结构
- 未修改 cfg_formal 方法列表
- 未恢复 blocked method
- 未删除旧文件
- 仅通过 `cfg.io.results_dir` 参数传递控制保存路径

---

## 10. 用户操作指南

### 运行正式实验

```matlab
startup;
cfg = cfg_formal();
pack = run_formal_experiment_pack(cfg);
```

结果保存到 `results/formal/<pack_run_id>/`。

### 单独运行某个 core 实验

```matlab
startup;
cfg = cfg_formal();
out = exp_core_sigma_sweep(cfg);  % 结果保存到 results/raw/ 和 results/tables/
```

行为与修改前完全一致。

### 查看结果

```
results/formal/<pack_run_id>/
├── manifest.md          ← 用文本编辑器打开查看实验配置
├── config_used.mat      ← MATLAB load 查看完整配置
├── exp1_sigma/
│   ├── raw/             ← .mat 文件，load 后可用 stats.rmse_cube 分析
│   ├── tables/          ← .csv 文件，Excel 可直接打开
│   └── figures/         ← .png 文件，论文图表
└── ...
```
