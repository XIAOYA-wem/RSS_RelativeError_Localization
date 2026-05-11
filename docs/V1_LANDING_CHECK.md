# V1 Landing Check 报告

**检查日期**：2026-05-10
**Gate**：1 — 项目落地完整性检查
**结论**：V1 项目已形成可跑正式实验的完整闭环，Gate 1 通过

---

## 1. 本轮修改文件列表

### 新增文件（12 个）

| 文件 | 类型 | 说明 |
|------|------|------|
| `src/graph/build_adjacency_from_edges.m` | 模块 | 从 TT 边构建邻接矩阵 |
| `src/graph/check_anchor_reachability.m` | 模块 | BFS 锚可达性检查 |
| `src/graph/compute_connectivity_stats.m` | 模块 | 图连通性统计 |
| `src/io/save_experiment_results.m` | 模块 | 统一实验结果保存函数 |
| `tests/test_rss_roundtrip.m` | 测试 | RSS 模型往返精度 |
| `tests/test_network_layouts.m` | 测试 | 节点部署布局 |
| `tests/test_build_edges.m` | 测试 | 边构建 |
| `tests/test_graph_connectivity.m` | 测试 | 图连通性 |
| `tests/test_generate_rss_measurements.m` | 测试 | RSS 测量生成 |
| `tests/test_evaluate_solution_failure_handling.m` | 测试 | 失败样本处理 |
| `tests/test_result_saving.m` | 测试 | 结果保存 |
| `tests/run_gate1_tests.m` | 测试入口 | Gate 1 统一测试入口 |
| `docs/V1_LANDING_CHECK.md` | 文档 | 本报告 |

### 修改文件（1 个）

| 文件 | 修改内容 |
|------|----------|
| `config/normalize_cfg.m` | 新增 `cfg.cvx.precision` 默认值 |

---

## 2. cfg_formal 字段完整性检查

### 2.1 已存在的字段

| 语义字段 | 实际字段名 | cfg_formal 值 | normalize_cfg 默认值 | 状态 |
|----------|-----------|--------------|---------------------|------|
| `cfg.dim` | `cfg.dim` | 2 | 2 | OK |
| `cfg.area` | `cfg.area` | [0 100; 0 100] | [0 100; 0 100] | OK |
| `cfg.model.P0` | `cfg.model.P0` | -40 | -40 | OK |
| `cfg.model.beta` | `cfg.model.beta` | 4.0 | 4.0 | OK |
| `cfg.model.d0` | `cfg.model.d0` | 1.0 | 1.0 | OK |
| `cfg.model.d_min` | `cfg.model.d_min` | 1e-3 | 1e-3 | OK |
| `cfg.model.sigma_db` | `cfg.model.sigma_db` | 3.0 | 3.0 | OK |
| `cfg.graph.mode` | `cfg.graph.mode` | 'range' | 'range' | OK |
| `cfg.graph.comm_range_at` | `cfg.graph.comm_range_at` | 45 | 0.45*side | OK |
| `cfg.graph.comm_range_tt` | `cfg.graph.comm_range_tt` | 45 | 0.45*side | OK |
| `cfg.n_anchors` | `cfg.n_anchors` | 8 | 8 | OK |
| `cfg.n_targets` | `cfg.n_targets` | 12 | 12 | OK |
| `cfg.exp.n_mc` | `cfg.exp.n_mc` | 30 | 30 | OK |
| `cfg.exp.methods` | `cfg.exp.methods` | 6 种方法 | — | OK |
| `cfg.cvx.solver` | `cfg.cvx.solver` | 'sdpt3' | 'sdpt3' | OK |
| `cfg.cvx.quiet` | `cfg.cvx.quiet` | true | true | OK |
| `cfg.cvx.precision` | `cfg.cvx.precision` | — | 'default' | **本轮新增** |
| `cfg.io.results_dir` | `cfg.io.results_dir` | 'results' | 'results' | OK |
| `cfg.io.save_raw` | `cfg.io.save_raw` | true | true | OK |
| `cfg.io.save_figures` | `cfg.io.save_figures` | true | true | OK |
| `cfg.io.save_tables` | `cfg.io.save_tables` | true | true | OK |

### 2.2 字段名映射说明

| 语义字段 | 用户预期 | 项目实际 | 说明 |
|----------|---------|---------|------|
| layout.anchor_layout | `cfg.layout.anchor_layout` | `cfg.anchor_layout` | 顶层字段，不嵌套 |
| layout.target_layout | `cfg.layout.target_layout` | `cfg.target_layout` | 顶层字段，不嵌套 |
| exp.seed | `cfg.exp.seed` | `cfg.seed` | 顶层字段，不在 exp 下 |

**决策**：不改名。normalize_cfg 已处理这些字段，向后兼容完整。

---

## 3. RSS 模型闭环检查

### 3.1 函数存在性

| 函数 | 文件 | 状态 |
|------|------|------|
| `path_loss_model` | `src/model/path_loss_model.m` | OK |
| `rss_from_distance` | `src/model/rss_from_distance.m` | OK |
| `distance_from_rss` | `src/model/distance_from_rss.m` | OK |

### 3.2 公式验证

| 公式 | 实现 | 状态 |
|------|------|------|
| `rss = P0 - 10*beta*log10(d/d0)` | `path_loss_model.m` 第 40 行 | OK |
| `rss = rss_mean + sigma*randn()` | `rss_from_distance.m` 第 24 行 | OK |
| `d_tilde = d0 * 10^((P0-rss)/(10*beta))` | `distance_from_rss.m` 第 36 行 | OK |

### 3.3 测试结果

`test_rss_roundtrip` — sigma=0 时往返误差 < 1e-10，无 NaN/Inf，d_back 全部 > 0。

---

## 4. 节点生成布局支持

### 4.1 Anchor layouts

| Layout | 实现文件 | cfg_formal 默认 | 状态 |
|--------|---------|----------------|------|
| `boundary_uniform` | `generate_anchor_positions.m` | **默认** | OK |
| `random_uniform` | `generate_anchor_positions.m` | — | OK |
| `circle` | `generate_anchor_positions.m` | — | OK |
| `clustered` | `generate_anchor_positions.m` | — | OK |
| `grid` | `generate_anchor_positions.m` | — | OK |

### 4.2 Target layouts

| Layout | 实现文件 | cfg_formal 默认 | 状态 |
|--------|---------|----------------|------|
| `random_uniform` | `generate_target_positions.m` | **默认** | OK |
| `clustered` | `generate_target_positions.m` | — | OK |
| `edge_biased` | `generate_target_positions.m` | — | OK |
| `outside_anchor_hull` | `generate_target_positions.m` | — | OK |

### 4.3 测试结果

`test_network_layouts` — 全部 5 种 anchor layout 和 4 种 target layout 通过维度、NaN/Inf、区域边界检查。

---

## 5. build_edges 测试结果

| 检查项 | 结果 |
|--------|------|
| full graph AT 边数 = n_targets * n_anchors | PASS |
| full graph TT 边数 = n_targets*(n_targets-1)/2 | PASS |
| AT 列顺序 [target_id, anchor_id] | PASS |
| TT i < j | PASS |
| 无重复 TT 边 | PASS |
| 无 self-loop | PASS |
| range graph 距离约束 | PASS |
| connectivity 字段存在 | PASS |

---

## 6. 图连通性测试结果

### 6.1 新增模块

| 函数 | 文件 | 说明 |
|------|------|------|
| `build_adjacency_from_edges` | `src/graph/build_adjacency_from_edges.m` | TT 边 → 邻接矩阵 |
| `check_anchor_reachability` | `src/graph/check_anchor_reachability.m` | BFS 锚可达性 |
| `compute_connectivity_stats` | `src/graph/compute_connectivity_stats.m` | 完整连通性统计 |

### 6.2 compute_connectivity_stats 输出

| 字段 | 类型 | 说明 |
|------|------|------|
| `n_at_edges` | scalar | AT 边数量 |
| `n_tt_edges` | scalar | TT 边数量 |
| `isolated_target_count` | scalar | 孤立目标数量 |
| `anchor_reachable_count` | scalar | 可达锚的目标数量 |
| `anchor_reachable_rate` | scalar | 锚可达率 |
| `graph_connected` | logical | 图是否全连通 |
| `avg_target_degree` | scalar | 平均目标度数 |
| `graph_failure_reason` | char | 可读失败原因 |

### 6.3 测试场景

| 场景 | 结果 |
|------|------|
| full connected graph | PASS — 连通，无孤立，全部可达 |
| partially disconnected | PASS — 正确识别 1 个孤立目标 |
| isolated target graph | PASS — 3 个孤立，可达率为 0 |
| TT bridge graph | PASS — TT 桥接成功，2 个目标可达 |

---

## 7. RSS 测量生成测试结果

| 检查项 | 结果 |
|--------|------|
| sigma=0 时 d_tilde 接近真实距离 | PASS（误差 < 1e-6） |
| sigma>0 时 d_tilde 全部为正 | PASS |
| AT 测量数量与 edges 对齐 | PASS |
| TT 测量数量与 edges 对齐 | PASS |
| 字段完整性 | PASS |

---

## 8. evaluate_solution 失败样本处理检查

| 检查项 | 结果 |
|--------|------|
| valid sol 正确计算 RMSE | PASS |
| cvx_failed sol 正确统计失败率 | PASS |
| nan_output sol 检测 NaN 估计 | PASS |
| 部分失败 sol 正确统计 | PASS |
| 失败样本不丢失（err_per_target 完整） | PASS |

**关键设计**：`evaluate_solution` 使用 `validMask = isfinite(errPerTarget) & all(isfinite(posEst), 1)` 自动检测 NaN/Inf 估计，即使 `sol.valid` 声称有效也会被覆盖。

---

## 9. 结果保存检查

### 9.1 现有保存函数

| 函数 | 文件 | 说明 |
|------|------|------|
| `save_results` | `src/io/save_results.m` | 保存单个 .mat 文件 |
| `load_results` | `src/io/load_results.m` | 加载 .mat 文件 |
| `make_run_id` | `src/io/make_run_id.m` | 生成运行 ID |
| `save_experiment_results` | `src/io/save_experiment_results.m` | **本轮新增** — 统一保存 |

### 9.2 save_experiment_results 保存内容

| 文件 | 内容 |
|------|------|
| `config_used.mat` | 实验配置 |
| `raw_results.mat` | 原始结果 |
| `summary_table.csv` | 汇总表 |
| `method_status_table.csv` | 方法状态表 |
| `runtime_table.csv` | 运行时间表 |
| `connectivity_table.csv` | 连通性表 |

### 9.3 测试结果

`test_result_saving` — 全部 6 个文件正确生成，config 可加载，临时文件已清理。

---

## 10. Gate 2 Smoke Test 就绪评估

| 检查项 | 状态 | 说明 |
|--------|------|------|
| cfg_formal 字段完整 | PASS | 所有语义字段存在 |
| cfg_smoke 可用于快速测试 | PASS | 10x10m, 4 锚 3 目标, n_mc=1 |
| RSS 模型闭环 | PASS | 往返精度 < 1e-10 |
| 节点生成完整 | PASS | 5+4 种布局 |
| 边构建正确 | PASS | AT/TT 约定一致 |
| 图连通性模块完整 | PASS | 3 个新函数 |
| RSS 测量生成正确 | PASS | sigma=0 精确恢复 |
| evaluate_solution 鲁棒 | PASS | 失败样本不丢失 |
| 结果保存完整 | PASS | 6 种文件 |
| Solver 输出契约一致 | PASS | Gate 0.5 已通过 |
| cfg_formal 方法列表正确 | PASS | 6 正式 + 3 封锁 |
| Ding MLE-SDP 硬阻断 | PASS | error() 阻断有效 |
| 无 V2 内容混入 | PASS | Gate 0 审计已确认 |

**结论：可以进入 Gate 2 Smoke Test。**

---

## 11. 阻塞问题

**无阻塞问题。**

---

## 12. 非阻塞问题

| # | 问题 | 影响 | 建议 |
|---|------|------|------|
| 1 | `cfg.layout.*` 字段不存在，使用 `cfg.anchor_layout` / `cfg.target_layout` | 低 — 仅文档层面 | 在报告中说明即可，不改名 |
| 2 | `cfg.exp.seed` 不存在，使用 `cfg.seed` | 低 — 仅文档层面 | 在报告中说明即可，不改名 |
| 3 | `cfg.cvx.precision` 为 'default'，未映射到 CVX 内部精度参数 | 低 — 当前不使用 | 后续可扩展为 cvx_precision() 调用 |
| 4 | `summarize_runs.m` 仍为弃用存根 | 无 — 不影响正式管线 | 保留，不删除 |
| 5 | 协作求解器的 `target_status` 对所有目标赋相同值 | 低 — 联合优化语义正确 | 后续可改为逐目标细化 |
| 6 | `save_experiment_results` 未被正式实验脚本调用 | 无 — 函数已就绪 | 后续集成到 `run_formal_experiment_pack` |

---

## 13. 后续建议

1. **Gate 2 Smoke Test**：运行 `run_smoke()` 验证完整流水线（generate → edges → rss → solve → evaluate）
2. **Gate 3 Monte Carlo**：运行 `run_formal_experiment_pack(cfg_formal())` 验证正式实验
3. **集成 save_experiment_results**：在 `run_formal_experiment_pack` 中调用统一保存函数
4. **cfg.cvx.precision 扩展**：如需高精度模式，可映射到 `cvx_precision('high')`
