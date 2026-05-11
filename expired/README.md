# expired/ — V1 之前的过期代码

此目录包含项目从旧版架构迁移到 V1 框架之前的全部过期代码。

**已从 MATLAB 搜索路径中排除**，不会与 V1 代码产生同名函数冲突。

## 目录结构

| 子目录 | 内容 | 原始位置 |
|--------|------|----------|
| `experiments/` | 12 个旧版实验脚本 | `experiments/legacy/` |
| `config/` | 旧版配置扫描器 + cfg_default | `config/legacy/` + `config/` |
| `tests/` | 2 个旧版测试 | `tests/legacy/` |
| `plotting/` | 13 个旧版绘图函数 | `legacy/plotting_pre_v1/` |
| `sim/` | 圆形锚点网络生成器 | `src/sim/` |

## 保留在原位的弃用存根

以下文件仍在 MATLAB 路径上，但调用时会报错或警告：

- `src/solver/solve_noncoop_ls.m` — 薄包装，转发到 solve_noncoop_lls
- `src/solver/solve_noncoop_sdp.m` — 薄包装，转发到 solve_noncoop_ouyang_sdprss
- `src/metrics/summarize_runs.m` — 弃用存根（调用即警告）
- `experiments/run_montecarlo.m` — 弃用存根（调用即报错）

## 归档日期

2026-05-10
