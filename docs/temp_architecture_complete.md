# RSS Relative-Error Localization — 完整项目架构与实现文档

> 生成日期: 2026-05-08 | 项目根: `D:\MATLAB\RSS_RelativeError_Localization`

---

## 一、项目总览

本项目实现无线传感器网络中基于 RSS (Received Signal Strength) 的定位算法。核心方法来源于 **Wang et al. 2019** 的 LSRE-SDP (Least Squares Relative Error - Semidefinite Programming)，同时包含 **Ouyang 2010** 的 SDP 基线。支持**非协作**（仅锚点→目标）和**协作**（锚点↔目标 + 目标↔目标）两种模式。

技术栈: MATLAB R2023a + CVX (SDP求解器SDPT3)

---

## 二、完整目录树

```
RSS_RelativeError_Localization/
├── .gitignore
├── LICENSE
├── README.md                           # 英文项目说明
├── README_zh.md                        # 中文项目说明
├── startup.m                           # 环境初始化(路径添加)
├── run_mc.m                            # 蒙特卡洛入口
├── run_smoke.m                         # 冒烟回归测试入口
├── plot_all.m                          # 全量绘图入口
├── times.m                             # 正式实验快捷脚本(最小验收)
├── test_env.m                          # MATLAB环境验证脚本
│
├── config/
│   ├── cfg_default.m                   # 默认配置生成器
│   ├── sweep_sigma.m                   # sigma扫描配置
│   ├── sweep_anchors.m                 # 锚节点扫描配置(占位)
│   └── sweep_network_scale.m           # 网络规模扫描配置(占位)
│
├── src/
│   ├── sim/                            # 网络仿真
│   │   ├── generate_network.m          # 网络拓扑生成(正方形区域+锚模板)
│   │   ├── build_circle_anchor_network.m # 圆形锚点网络(单目标,Ouyang基线)
│   │   ├── build_edges.m              # 协作边构建(AT + TT)
│   │   └── generate_rss_measurements.m # RSS测量生成(含噪声)
│   ├── model/                          # 路径损耗模型
│   │   ├── path_loss_model.m           # 对数距离路径损耗(无噪)
│   │   ├── rss_from_distance.m         # 距离→RSS(加噪声)
│   │   └── distance_from_rss.m         # RSS→距离(反演)
│   ├── solver/                         # 定位求解器
│   │   ├── solve_noncoop_ls.m          # 线性化最小二乘
│   │   ├── solve_noncoop_sdp.m         # Ouyang 2010 SDP(单目标CVX)
│   │   ├── solve_noncoop_lsre_sdp.m    # Wang 2019 LSRE-SDP非协作(逐目标CVX)
│   │   ├── solve_coop_lsre_sdp.m       # Wang 2019 LSRE-SDP协作(全局CVX)
│   │   └── solve_noncoop_wls.m         # WLS占位(未实现)
│   ├── metrics/                        # 评估指标
│   │   ├── evaluate_solution.m         # 解质量评估(RMSE/mean/median/max)
│   │   ├── calc_rmse.m                 # RMSE计算器
│   │   ├── calc_cdf.m                  # CDF计算(未实现)
│   │   └── summarize_runs.m            # MC运行汇总(未实现)
│   ├── io/                             # 持久化
│   │   ├── save_results.m              # 保存结果到results/
│   │   ├── load_results.m              # 从results/加载结果
│   │   └── make_run_id.m               # 生成时间戳run_id
│   └── utils/                          # 工具
│       ├── cvx_check.m                 # 检测CVX可用性
│       ├── set_seed.m                  # 设置随机种子
│       └── ensure_dir.m                # 确保目录存在
│
├── experiments/                        # 实验脚本
│   ├── run_montecarlo.m                # 通用MC管道(非协LS基线)
│   ├── exp01_noncoop_sigma.m           # 非协sigma扫描
│   ├── exp02_noncoop_anchors.m         # 非协锚点扫描(未实现)
│   ├── exp03_coop_sigma.m              # 协作数据路径sigma检查
│   ├── exp04_coop_density.m            # 协作数据路径密度检查
│   ├── exp05_ouyang2010_noncoop_sdp_single_scene.m  # 单场景LS vs SDP
│   ├── exp06_ouyang2010_fig2_sigma.m   # Ouyang Fig.2复现: RMSE vs sigma
│   ├── exp07_ouyang2010_fig3_anchors.m # Ouyang Fig.3复现: RMSE vs anchors
│   ├── exp08_formal_sigma_sweep.m      # 正式实验1: sigma扫描
│   ├── exp09_formal_targets_sweep.m    # 正式实验2: 目标数扫描
│   ├── exp10_formal_comm_range_sweep.m # 正式实验3: 通信距离扫描
│   ├── exp11_formal_anchor_deployment_sweep.m # 正式实验4: 锚点部署扫描
│   ├── run_formal_experiment_pack.m    # 正式4实验包运行器
│   └── exp_formal_utils.m              # 正式实验工具函数
│
├── plotting/                           # 可视化
│   ├── plot_all_figures.m              # 全量绘图调度器
│   ├── plot_topology.m                 # 拓扑图(锚+目标+估计)
│   ├── plot_topology_ls_sdp_compare.m  # LS vs SDP单场景对比
│   ├── plot_rmse_vs_sigma.m            # RMSE vs sigma(非协基线)
│   ├── plot_rmse_vs_anchors.m          # RMSE vs anchors(非协基线)
│   ├── plot_cdf_comparison.m           # 误差CDF比较
│   ├── plot_ouyang_fig2_sigma.m        # Ouyang Fig.2风格: RMSE vs sigma
│   ├── plot_ouyang_fig3_anchors.m      # Ouyang Fig.3风格: RMSE vs anchors
│   ├── plot_formal_rmse_vs_sigma.m     # 正式Exp1绘图
│   ├── plot_formal_rmse_vs_targets.m   # 正式Exp2绘图
│   ├── plot_formal_rmse_vs_comm_range.m # 正式Exp3绘图(含连通统计)
│   └── plot_formal_rmse_vs_anchor_deployment.m # 正式Exp4绘图(RMSE+Runtime)
│
├── tests/                              # 测试
│   ├── test_smoke.m                    # 协作数据路径一致性
│   ├── test_noncoop_solver.m           # 非协求解器合约
│   ├── test_coop_solver.m              # 协作求解器合约(含不可达/CVX缺失)
│   └── test_formal_experiment_pack_smoke.m # 正式实验包烟雾测试
│
├── docs/
│   └── development/                    # 开发文档
│       ├── README.md                   # 文档目录(英文)
│       ├── 索引.md                     # 文档目录(中文)
│       ├── 项目状态.md                 # 项目状态仪表板
│       ├── 环境配置.md                 # 环境配置与执行日志
│       ├── 架构数据流.md               # 架构规范与接口合约
│       ├── 架构决策.md                 # 架构决策记录(ADR)
│       ├── 开发路线图.md               # 开发路线图
│       ├── 正式实验包.md               # 正式实验用户指南
│       └── 论文对齐_王2019.md           # 论文-实现对齐文档
│
├── results/                            # 实验输出(生成)
│   ├── .gitkeep
│   ├── *.mat                           # 完整cfg+stats包
│   ├── *_table.csv                     # 方法比较表
│   ├── *_summary.md                    # 文本总结
│   ├── *_rmse_vs_*.png                 # RMSE图
│   ├── formal_experiment_pack_summary.md
│   └── teacher_report_pack/            # 教师报告包
│
├── references/                         # 参考文献(占位)
│   ├── .gitkeep
│   ├── README.md
│   └── README_zh.md
│
└── cvx/                                # CVX凸优化框架(本地安装)
    └── cvx/
        ├── sdpt3/                      # SDPT3求解器
        ├── doc/html/                   # CVX文档
        └── ... (大量CVX内部文件)
```

---

## 三、顶层入口脚本

### 3.1 `startup.m` — 环境初始化
- 功能: 将项目所需的所有子目录添加到MATLAB路径
- 路径包括: root, config/, src/, src/sim/, src/model/, src/solver/, src/metrics/, src/io/, src/utils/, experiments/, plotting/, tests/
- 确保 `results/` 目录存在

### 3.2 `run_mc.m` — 蒙特卡洛入口
- 调用 `startup` 初始化
- 调用 `run_montecarlo` 执行非协作LS基线的MC仿真

### 3.3 `run_smoke.m` — 冒烟回归测试
- 调用 `startup` → `cfg_default()` → `set_seed()`
- 执行完整协作数据路径: `generate_network` → `build_edges` → `generate_rss_measurements`
- 验证边计数与测量结构一致性
- 条件执行协作SDP求解器(CVX可用时), 并验证结果
- 调用 `test_smoke` 和 `test_coop_solver`

### 3.4 `plot_all.m` — 全量绘图
- 调用 `startup` 和 `plot_all_figures`
- 支持自动加载最新 `results/*.mat` 文件

### 3.5 `times.m` — 正式实验快捷脚本
- 设置最小验收参数: n_mc=1, sigma_list=[1 3 5], targets_list=[8 12 16], comm_range_list=[2.5 4.5 6.5]
- 调用 `run_formal_experiment_pack`

---

## 四、配置系统

### 4.1 `cfg_default.m` — 默认配置
```matlab
cfg.seed = 7;
cfg.sim.side = 15;           % 仿真区域边长(m)
cfg.sim.n_targets = 50;      % 目标数
cfg.sim.n_anchors = 12;      % 锚节点数
cfg.sim.anchors_list = [4 8 12 16 20];  % 锚点扫描列表
cfg.sim.sigma_list = [];     % 噪声扫描列表
cfg.sim.n_mc = 20;           % MC次数

cfg.model.P0 = -55;          % 参考距离RSS (dBm)
cfg.model.beta = 2.0;        % 路径损耗指数
cfg.model.d0 = 1.0;          % 参考距离 (m)
cfg.model.sigma_db = 3.0;    % 阴影衰落标准差 (dB)
cfg.model.d_min = 1e-3;      % 最小距离保护

cfg.plot.*                    % 绘图默认参数(CDF样式/颜色/字体等)
cfg.exp.sweep = 'anchors';   % 默认扫描模式
```

### 4.2 扫描配置
- `sweep_sigma.m`: 设置 `cfg.name='sweep_sigma'`, `sigma_list=[1:6]`
- `sweep_anchors.m`: 占位
- `sweep_network_scale.m`: 占位

---

## 五、src/ 源码详解

### 5.1 sim/ — 网络仿真层

#### `generate_network(cfg)`
- 生成非协作网络拓扑
- 锚节点: 通过 `anchor_template(nAnchors, side)` 按模板放置在正方形边界
  - 支持 nAnchors = 4,8,12,16,20 的预定义模板
  - 其他值使用均匀边界分布 fallback
- 目标节点: `rand(2, nTargets) * side` 随机均匀采样
- 输出 `net` 结构体: `anchor_pos(2×Na)`, `target_pos_true(2×Nt)`, `meta`

#### `build_circle_anchor_network(nAnchors, radius, targetPos)`
- 用于 Ouyang 2010 基线复现
- 锚节点均匀分布在大圆上 (radius=20m)
- 目标节点在圆内随机或指定位置

#### `build_edges(net, cfg)`
- 构建协作边集 (AT + TT)
- 锚点-目标边: 默认全连接 (`atRange = inf`), 可配置有限范围 `cfg.coop.at_range`
- 目标-目标边: 默认有限通信范围 `ttRange = 0.5 * side`, 通过 `cfg.coop.tt_range` 或 `cfg.comm.range` 配置
- 支持 `tt_mode = 'all'` 全连接模式 (`cfg.coop.all_to_all = true`)
- 计算各节点的 AT度、TT度、总度, 检测孤立目标
- 输出 `meas` 结构体: `edge_at_idx(Ex2)`, `edge_tt_idx(Ex2)`, 度统计, 孤立掩码

#### `generate_rss_measurements(net, cfg)`
- 生成协作 RSS 测量
- 调用 `build_edges` 获取边集
- 逐目标计算 AT RSS:
  - 真距 → `path_loss_model`(无噪RSS) → `rss_from_distance`(加高斯噪声)
  - 同时计算 `beta2_ouyang` (Ouyang 2010 兼容)
- 逐目标对计算 TT RSS (仅保留 `edge_tt_idx` 中有边的条目, 其余为 NaN)
- 输出 `meas` 结构体 (继承 edges 字段 + RSS 矩阵):
  - `rss_at(Nt×Na)`, `rss_tt(Nt×Nt)`
  - `rss_mean_at`, `dist_true_at`, `rss_mean_tt`, `dist_true_tt`
  - 向后兼容别名: `rss`, `rss_mean`, `dist_true`, `beta2_ouyang`, `edge_idx`

### 5.2 model/ — 路径损耗模型

#### `path_loss_model(cfg, d)`
- 对数距离模型 (无噪声):
  ```
  RSS = P0 - 10·β·log10(d / d0)
  ```
- d 被钳制到 `d_min` 避免 log(0)

#### `rss_from_distance(cfg, d)`
- 在 `path_loss_model` 基础上添加高斯噪声:
  ```
  RSS = RSS_mean + sigma_db · randn()
  ```

#### `distance_from_rss(cfg, rss)`
- 反向模型 (已知参数估计距离):
  ```
  d = d0 · 10^((P0 - RSS) / (10 · β))
  ```

### 5.3 solver/ — 定位求解器

#### `solve_noncoop_ls(net, meas, cfg)`
- **方法**: 线性化最小二乘 (Least Squares)
- **算法**: 标准两步LS (选第1个锚点为参考, 差分消去二次项, 解线性方程组)
- 对每个目标独立求解 `A * x = b`, 其中 A 由锚点差分量构建
- 要求至少3个锚点
- 输出: `target_pos_est(2×Nt)`, `valid(1×Nt)`

#### `solve_noncoop_sdp(net, meas, cfg, target_idx)`
- **方法**: Ouyang 2010 SDP 基线
- **适用范围**: 单目标, 非协作
- **数学公式**: 最小化 `sum(t)` 满足:
  - `trace(X) - 2ai'θ + ||ai||² ≤ β²_t`
  - `[trace(X) - 2ai'θ + ||ai||², β_i; β_i, t_i] ⪰ 0`
  - `[X, θ; θ', 1] ⪰ 0`
- 使用 CVX + SDPT3 求解
- 使用 Ouyang 参数约定: L0=40, gamma=3, d0=1
- 通过 `beta2_ouyang` 变换: `β² = d0² · 10^((Li - L0)/(5·γ))`
- 输出: `pos_est(2×1)`, `target_pos_est(2×1)`, `status`, `runtime_sec`

#### `solve_noncoop_lsre_sdp(net, meas, cfg)`
- **方法**: Wang 2019 LSRE-SDP (非协作, 已知 P0/β)
- **适用范围**: 多目标, 逐目标独立CVX求解
- **数学公式**: 最小化 `Σ(u_i/d²_i + d²_i·v_i)` 满足:
  - `u_i = [ai; -1]' Z [ai; -1]`  (锚点约束)
  - `[v_i, 1; 1, u_i] ⪰ 0`  (SOCP松弛)
  - `Z(1:2, 1:2) = I₂`  (锚定)
  - `Z ⪰ 0`  (半正定)
- 对每个目标:
  1. 过滤有效锚点 (≥3个)
  2. 计算 `d_tilde = d0 · 10^((P0-RSS)/(10·β))`
  3. 求解 3×3 SDP 得到 Z, 提取 `z13 = Z(1:2, 3)` 作为位置估计
- 鲁棒的参数验证 (P0/β/d0 非空/标量/正数)
- CVX 不可用时返回 `cvx_unavailable` 状态
- 输出: `target_pos_est(2×Nt)`, `valid(1×Nt)`, `target_status{1×Nt}`, `target_runtime_sec`

#### `solve_coop_lsre_sdp(net, meas, cfg)`
- **方法**: Wang 2019 LSRE-SDP (协作, 已知 P0/β)
- **适用范围**: 多目标, 全局CVX联合求解
- **数学公式**: 最小化 `Σ(u_at/d²_at + d²_at·v_at) + Σ(u_tt/d²_tt + d²_tt·v_tt)` 满足:
  - AT约束: `u_at(k) = [ai; -ei]' Z [ai; -ei]`  (ei为单位向量)
  - TT约束: `u_tt(k) = [0; 0; ei - ej]' Z [0; 0; ei - ej]`
  - `[v_at(k), 1; 1, u_at(k)] ⪰ 0`, `[v_tt(k), 1; 1, u_tt(k)] ⪰ 0`
  - `Z(1:2, 1:2) = I₂`, `Z ⪰ 0`
- Z 的大小为 `(2+Nt)×(2+Nt)`, 求解复杂度 O((2+Nt)²)
- **完整的输入验证流程**:
  1. 检查 net.anchor_pos 存在且为2×N
  2. 检查 meas 包含 edge_at_idx / edge_tt_idx / rss_at / rss_tt
  3. 推断 nTargets (优先级: rss_at → rss → target_pos_true)
  4. 验证模型参数 (P0/β/d0)
  5. 过滤边 (无效索引/NaN RSS)
  6. **锚点可达性检查** (`check_anchor_reachable`): BFS从种子目标沿TT图传播
  7. CVX可用性检查
- **失败语义**:
  - `graph_not_anchor_reachable`: 至少一个目标不与任何锚点连通 → 全返回 NaN + false
  - `cvx_unavailable`: CVX不可用
  - `invalid_input:*`: 各种缺失/无效输入
  - `invalid_cfg:*`: 配置参数无效
  - `invalid_dtilde`: 距离估计非法
- 从 `Z(1:2, 3:end)` 提取所有目标位置
- 输出: `target_pos_est(2×Nt)`, `valid(1×Nt)`, `status`, `runtime_sec`

#### `solve_noncoop_wls(net, meas, cfg)`
- **状态**: 占位符, 调用即抛错 `NotImplemented`

### 5.4 metrics/ — 评估指标

#### `evaluate_solution(sol, net, cfg)`
- 逐目标计算误差: `||pos_est - pos_true||`
- 输出: `err_per_target`, `rmse`, `mean_err`, `median_err`, `max_err`
- 要求 `sol.target_pos_est` 与 `net.target_pos_true` 尺寸匹配

#### `calc_rmse(err)`
- 标准 RMSE: `sqrt(mean(err²))`
- 自动过滤 NaN/Inf

#### `calc_cdf(vals, cfg)` — 未实现
#### `summarize_runs(stats, cfg)` — 未实现

### 5.5 io/ — 数据持久化

#### `save_results(stats, run_id, cfg)`
- 保存 `{cfg, stats, run_id, timestamp}` 到 `results/` 下的 `.mat` 文件
- 自动解析结果目录路径

#### `load_results(filepath, cfg)`
- 从 `.mat` 文件加载结果
- 支持传入 run_id 字符串(自动拼接路径和扩展名)
- 支持通过 `cfg.io.results_dir` 自定义目录

#### `make_run_id(cfg)`
- 生成时间戳ID: `YYYYMMDD_HHMMSS_<name>_s<seed>`
- 示例: `20260416_071432_formal_exp1_sigma_s7`

### 5.6 utils/ — 工具函数

#### `cvx_check()`
- 检查 CVX 是否存在: 检测 `cvx_begin` 或 `cvx_setup` 文件
- 返回 logical

#### `set_seed(cfg)`
- 设置全局随机种子: `rng(seed, 'twister')`
- 默认 seed=1

#### `ensure_dir(dirpath)`
- 目录不存在则创建

---

## 六、experiments/ — 实验层

### 6.1 核心MC管线

#### `run_montecarlo(cfg)`
- 通用蒙特卡洛运行器
- 支持两种扫描模式:
  - `sigma` 模式: 遍历 `cfg.sim.sigma_list`
  - `anchors` 模式: 遍历 `cfg.sim.anchors_list`
- 针对每个参数值运行 `n_mc` 次:
  1. `rng(cfg.seed + 1000*aIdx + k, 'twister')` 确定性种子
  2. `generate_network` → `generate_rss_measurements` → `solve_noncoop_ls` → `evaluate_solution`
  3. 记录每次 RMSE
- 保留首次运行的 sample 用于展示
- 输出结果表 `rmse_table`, 保存到 results/

### 6.2 早期实验

| 实验 | 文件 | 功能 |
|------|------|------|
| Exp01 | `exp01_noncoop_sigma.m` | 非协 sigma 扫描 + 绘图 |
| Exp02 | `exp02_noncoop_anchors.m` | 非协锚点扫描 (未实现) |
| Exp03 | `exp03_coop_sigma.m` | 协作数据路径 sigma 统计 (无边计数/孤立) |
| Exp04 | `exp04_coop_density.m` | 协作数据路径密度统计 |
| Exp05 | `exp05_ouyang2010_noncoop_sdp_single_scene.m` | 单场景 LS vs SDP 对比 |
| Exp06 | `exp06_ouyang2010_fig2_sigma.m` | Ouyang Fig.2复现: RMSE vs σ |
| Exp07 | `exp07_ouyang2010_fig3_anchors.m` | Ouyang Fig.3复现: RMSE vs N_anchors |

### 6.3 正式实验包 (Formal Experiment Pack)

#### `run_formal_experiment_pack(cfg)`
- 执行全部4个正式实验并汇总

#### `exp_formal_utils(action, varargin)`
- 提供统一的方法管理:
  - `'default_methods'` → `{'noncoop_ls', 'noncoop_sdp', 'noncoop_lsre_sdp', 'coop_lsre_sdp'}`
  - `'run_methods'` → 对给定 net/meas/cfg 运行所有方法, 返回结果行数组
  - `'method_label'` → 方法ID到展示标签映射
  - `'apply_method_labels'` → 替换表的方法列
- `run_methods` 内部:
  - 对 `noncoop_sdp` 使用 `solve_noncoop_sdp_all_targets` 逐目标组装
  - 其他方法直接调用对应 solver
  - 仅对 valid 子集计算 RMSE/mean_err
  - 统一捕获异常

#### 四个正式实验

| Exp# | 文件 | 扫描参数 | 方法 | 固定参数 |
|------|------|----------|------|----------|
| 1 | `exp08_formal_sigma_sweep.m` | σ = [1,3,5] dB | 全部4种 | Nt=12, Na=8, R=0.45*side |
| 2 | `exp09_formal_targets_sweep.m` | Nt = [8,12,16] | 全部4种 | Na=8, σ=3, R=0.45*side |
| 3 | `exp10_formal_comm_range_sweep.m` | R = [2.5,4.5,6.5] | Noncoop/Coop-LSRE-SDP | Nt=16, Na=8, σ=3 |
| 4 | `exp11_formal_anchor_deployment_sweep.m` | {regular, irregular} | 全部4种 | Nt=12, Na=8, σ=3, R=0.45*side |

**每个实验的统一输出** (保存到 `results/`):
1. `.mat` — 完整 cfg + stats (含 3D 数据立方: validCube/rmseCube/meanCube/runtimeCube)
2. `*_table.csv` — 方法比较表 (method, valid_count, total_targets, rmse, mean_err, runtime_sec)
3. `*_summary.md` — 文本总结 (最佳RMSE、配置、观察)
4. `*_rmse_vs_*.png` — RMSE vs 扫描参数图

**Exp3特别输出**: 额外包含 `n_edges_tt_mean` 和 `isolated_target_rate`, 并生成双面板图(上:RMSE vs R, 下:连通统计)

**Exp4特别输出**: 双面板图 (左:RMSE, 右:Runtime)

---

## 七、plotting/ — 可视化层

### 7.1 通用绘图

| 函数 | 功能 |
|------|------|
| `plot_all_figures(cfg, stats)` | 调度器: 从文件/stats绘制全部图(拓扑+CDF+RMSE) |
| `plot_topology(net, cfg, sol)` | 锚点(红三角)+目标(蓝圈)+估计(绿x)+误差线 |
| `plot_topology_ls_sdp_compare(net, pos_ls, pos_sdp, cfg)` | LS vs SDP 单场景对比 |
| `plot_cdf_comparison(stats, cfg)` | 定位误差经验CDF |
| `plot_rmse_vs_sigma(stats, cfg)` | 非协基线: RMSE vs σ |
| `plot_rmse_vs_anchors(stats, cfg)` | 非协基线: RMSE vs anchors |

### 7.2 Ouyang 2010 风格绘图

| 函数 | 功能 |
|------|------|
| `plot_ouyang_fig2_sigma(stats)` | LS vs SDP: RMSE vs σ |
| `plot_ouyang_fig3_anchors(stats)` | LS vs SDP: RMSE vs anchors |

### 7.3 正式实验绘图

| 函数 | 加载文件 | 输出 |
|------|----------|------|
| `plot_formal_rmse_vs_sigma(resultRef, cfg)` | Exp1结果 | RMSE vs σ (多方法曲线) |
| `plot_formal_rmse_vs_targets(resultRef, cfg)` | Exp2结果 | RMSE vs Ntargets |
| `plot_formal_rmse_vs_comm_range(resultRef, cfg)` | Exp3结果 | 双面板: RMSE vs R + 连通统计 |
| `plot_formal_rmse_vs_anchor_deployment(resultRef, cfg)` | Exp4结果 | 双面板: RMSE + Runtime |
- 所有正式绘图加载 `results/*.mat`, 按方法分组渲染

---

## 八、tests/ — 测试层

### `test_smoke()`
- **验证目标**: 协作数据路径自洽
- 检查 `generate_network` → `build_edges` → `generate_rss_measurements` 的输出结构完整性
- 验证: edge_at_idx 为 Ex2, edge_tt_idx 为 Ex2, RSS尺寸, 边计数一致, 孤立掩码, TT边RSS双向有值

### `test_noncoop_solver()`
- **验证目标**: 非协求解器的输出合约
- 检查 `solve_noncoop_ls` 和 `solve_noncoop_lsre_sdp` 的 target_pos_est 尺寸、valid 字段
- CVX不可用时跳过 LSRE-SDP 测试

### `test_coop_solver()`
- **验证目标**: 协作求解器的合约全覆盖
- **正常路径**: 验证 method/target_pos_est/valid/status/runtime_sec 字段
- **不可达图**: 清空 AT边 → 验证返回 `graph_not_anchor_reachable` + NaN + all(false)
- **无CVX**: 通过临时 stub 替换 `cvx_check` 为返回 false → 验证返回 `cvx_unavailable`
- **求解路径**: 验证 `ok_all_targets_valid` 或 `Inaccurate/Solved` 状态 + all(valid)

### `test_formal_experiment_pack_smoke()`
- **验证目标**: 正式实验包工件生成
- 用 n_mc=1 运行全部4个实验
- 验证每个实验生成 .mat, table.csv, summary.md, rmse_vs_*.png

---

## 九、数据流架构

### 9.1 非协作流程
```
cfg → generate_network(cfg) → net
net + cfg → generate_rss_measurements(net, cfg) → meas
net + meas + cfg → solve_noncoop_ls / solve_noncoop_lsre_sdp → sol
sol + net + cfg → evaluate_solution(sol, net, cfg) → stats
```

### 9.2 协作流程
```
cfg → generate_network(cfg) → net
net + cfg → build_edges(net, cfg) → [内部调用]
net + cfg → generate_rss_measurements(net, cfg) → meas (含edge_at/tt_idx + rss_at/tt)
net + meas + cfg → solve_coop_lsre_sdp(net, meas, cfg) → sol
sol + net + cfg → evaluate_solution(sol, net, cfg) → stats
```

### 9.3 核心数据结构

**net 结构体**:
```
net.anchor_pos:      2 × Nanchors  (锚点坐标)
net.target_pos_true: 2 × Ntargets  (真实目标坐标)
net.node_pos:        Ntargets × 2  (目标坐标转置, 向后兼容)
net.meta:            struct (名称/尺寸/参数)
```

**meas 结构体** (测量容器):
```
meas.edge_at_idx:           Nedges_at × 2   [targetIdx, anchorIdx]
meas.edge_tt_idx:           Nedges_tt × 2   [targetI, targetJ] (i<j)
meas.rss_at:                Ntargets × Nanchors
meas.rss_tt:                Ntargets × Ntargets  (无边为NaN)
meas.n_edges_at:            scalar
meas.n_edges_tt:            scalar
meas.isolated_target_mask:  1 × Ntargets logical
meas.has_isolated_target:   logical
--- 向下兼容别名 ---
meas.rss              → meas.rss_at
meas.rss_mean         → meas.rss_mean_at
meas.dist_true        → meas.dist_true_at
meas.beta2_ouyang     → 用于Ouyang SDP的变换值
meas.edge_idx         → meas.edge_at_idx
```

**sol 结构体** (求解器输出):
```
sol.method:          'noncoop_ls' / 'noncoop_lsre_sdp_wang2019_knownP0beta_cvx'
                     / 'coop_lsre_sdp_wang2019_knownP0beta_cvx'
sol.target_pos_est:  2 × Ntargets
sol.valid:           1 × Ntargets logical
sol.status:          'ok_all_targets_valid' / 'graph_not_anchor_reachable'
                     / 'cvx_unavailable' / 'invalid_input:...' / ...
sol.runtime_sec:     scalar
```

**stats 结构体** (评估结果):
```
stats.err_per_target:  1 × Ntargets
stats.rmse:            scalar
stats.mean_err:        scalar
stats.median_err:      scalar
stats.max_err:         scalar
```

---

## 十、关键架构决策 (ADR)

| ID | 决策 | 状态 |
|----|------|------|
| D-001 | startup.m / run_mc.m / plot_all.m 为稳定顶层入口 | Active |
| D-002 | 先完成非协作端到端路径再扩展协作方法 | Completed |
| D-003 | save_results/load_results 为标准I/O路径 | Active |
| D-004 | 包含 Ouyang 2010 SDP 基线作为文献参照 | Completed |
| D-005 | 不实现未知发射功率分支(已知参数only) | Active |
| D-006 | 文档必须反映当前可运行代码状态 | Active |
| D-007 | 正式实验打包期间冻结求解器代码 | Active |
| D-008 | 构建含4项实验+统一指标和工件的正式包 | Completed |
| D-009 | 正式实验绘图必须从 results/*.mat 加载 | Active |
| D-010 | 添加正式实验包烟雾测试以防止静默破坏 | Completed |

---

## 十一、当前实现状态

### 已完成
- 非协作: LS, Ouyang2010 SDP, Wang2019 LSRE-SDP (known P0/β)
- 协作: LSRE-SDP (global CVX) + 锚点可达性验证
- 测试: 覆盖协作数据路径、求解器合约、不可达图、CVX缺失、实验包工件
- 正式实验: 4项实验, 统一工件生成

### 未实现(有意)
- 未知发射功率 LSRE-SDP 分支
- 部分/块协作求解(不连通子图)
- 加权最小二乘 (WLS) — 仅有占位符
- CDF计算器, MC汇总器

### 已知限制
- 全局SDP: 复杂度 O((2+Nt)²), 大规模网络性能受限
- AT/TT 边使用相同模型参数 {P0, β, d0}
- 实验默认 n_mc=30 (论文级), 更大统计规模待扩展

---

## 十二、关键数值公式总结

### 路径损耗模型 (前向)
```
RSS_mean = P0 - 10·β·log10(d / d0)
RSS      = RSS_mean + σ·N(0,1)
```

### 距离反演 (已知参数)
```
d_tilde = d0 · 10^((P0 - RSS) / (10·β))
```
AT 和 TT 边使用相同公式。

### Ouyang 2010 β² 变换
```
L0 = 40 (或 -P0), γ = 3 (或 β)
Li = -RSS
β² = d0² · 10^((Li - L0) / (5·γ))
```

### LSRE-SDP 优化目标
```
min Σ(u_i/d̃²_i + d̃²_i·v_i)  s.t.  Z ⪰ 0
```
其中 u, v 为辅助变量, Z 为 SDP 决策矩阵 (非协: 3×3, 协作: (2+Nt)×(2+Nt))
```

---

*此文档覆盖项目全部 55+ 个源文件 (含 .m 函数/脚本) 及 8 个文档文件。未列出 cvx/ 内部文件 (CVX 框架自带)。*
