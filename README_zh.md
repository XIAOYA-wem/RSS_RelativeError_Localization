# RSS 相对误差定位 (MATLAB)

[![MATLAB R2023a](https://img.shields.io/badge/MATLAB-R2023a-blue.svg)](https://www.mathworks.com/products/matlab.html)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

本项目实现并评估了无线传感器网络中基于 RSS（接收信号强度）的定位算法，包括非协作和协作定位方法，使用已知信道参数的最小二乘相对误差半定规划（LSRE-SDP）。

## 快速开始

1. 克隆仓库并在 MATLAB 中打开。

2. 运行启动脚本：
   ```matlab
   startup;
   ```

3. 运行冒烟测试验证环境：
   ```matlab
   run_smoke;
   ```

4. 运行演示：
   ```matlab
   run_demo_noncoop;   % 5 种非协作方法
   run_demo_coop;      % 3 种协作方法
   ```

5. 快速实验验证（n_mc=1，非论文级）：
   ```matlab
   times;
   ```

6. 正式实验（论文级）：
   ```matlab
   cfg = cfg_formal();
   pack = run_formal_experiment_pack(cfg);
   ```

## 入口文件

| 入口文件 | 用途 | 生成结果？ | 论文可用？ |
|---|---|---|---|
| `startup.m` | 初始化 MATLAB 路径 | 否 | 必需 |
| `run_smoke.m` | 快速管道验证 | 否 | 否 |
| `run_demo_noncoop.m` | 非协作方法演示 | 否 | 否 |
| `run_demo_coop.m` | 协作方法演示 | 否 | 否 |
| `times.m` | 快速实验包（n_mc=1） | 是（仅快速验证） | 否 |
| `run_formal_experiment_pack(cfg_formal())` | 完整正式实验 | 是 | **是** |

**已弃用**：`run_mc.m`、`plot_all.m` — 运行时会报错并提示 V1 替代入口。

详见 [docs/implementation/V1_ENTRYPOINTS.md](docs/implementation/V1_ENTRYPOINTS.md)。

## 已实现算法

### 非协作（6 种方法）
| 方法 | 文件 | 来源 |
|---|---|---|
| LLS | `src/solver/baseline/solve_noncoop_lls.m` | 经典线性化最小二乘 |
| WLS | `src/solver/baseline/solve_noncoop_wls.m` | 加权最小二乘 |
| Ouyang-SDP | `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` | Ouyang 2010 |
| Tomic-SOCP | `src/solver/tomic/solve_noncoop_tomic_socp.m` | Tomic 2015 |
| Ding-MLE-SDP | `src/solver/ding/solve_noncoop_ding_mle_sdp.m` | Ding 2022（已阻止） |
| LSRE-SDP | `src/solver/lsre/solve_noncoop_lsre_sdp.m` | Wang 2019 |

### 协作（3 种方法）
| 方法 | 文件 | 来源 |
|---|---|---|
| Coop-Ouyang-SDP | `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | Ouyang 2010 |
| Coop-Tomic-SDP | `src/solver/tomic/solve_coop_tomic_sdp.m` | Tomic 2015 |
| Coop-LSRE-SDP | `src/solver/lsre/solve_coop_lsre_sdp.m` | Wang 2019 |

**注意**：`noncoop_ding_mle_sdp` 因公式未验证而在正式实验中被阻止。详见 `cfg_formal.m` 注释。

## 正式实验包

四个论文级实验，统一生成工件：

1. **噪声扫描** — RMSE vs 阴影噪声标准差
2. **锚点数扫描** — RMSE vs 锚点数量
3. **目标数扫描** — RMSE vs 目标数量
4. **通信距离扫描** — RMSE vs 目标间通信距离

### 一键执行

```matlab
startup;
cfg = cfg_formal();    % 100x100m, P0=-40, beta=4, n_mc=30
pack = run_formal_experiment_pack(cfg);
```

### 输出目录结构

```
results/
├── raw/       ← .mat 结果文件
├── tables/    ← .csv 汇总表
├── figures/   ← .png 图表
├── reports/   ← .md 文本报告
└── logs/      ← 执行日志
```

## 项目结构

```
RSS_RelativeError_Localization/
├── startup.m                   # 路径初始化
├── run_smoke.m                 # 冒烟测试
├── run_demo_noncoop.m          # 非协作演示
├── run_demo_coop.m             # 协作演示
├── times.m                     # 快速实验包装器
├── config/
│   ├── cfg_formal.m            # 正式 100x100 配置
│   ├── cfg_smoke.m             # 小规模冒烟配置
│   ├── cfg_demo.m              # 演示配置
│   ├── cfg_default.m           # 轻量默认配置（旧兼容）
│   └── normalize_cfg.m         # 配置验证
├── src/
│   ├── model/                  # RSS 路径损耗模型
│   ├── sim/                    # 网络仿真
│   ├── solver/                 # 定位求解器（9 种方法）
│   ├── graph/                  # 图工具
│   ├── metrics/                # 评估指标
│   ├── io/                    # 结果 I/O
│   ├── plotting/               # V1 绑图函数
│   └── utils/                  # 工具函数
├── experiments/
│   ├── run_formal_experiment_pack.m
│   ├── exp_formal_utils.m
│   ├── core/                   # 4 个核心扫描实验
│   ├── algorithms/             # 算法对比
│   ├── deployment/             # 布局对比
│   ├── cooperation/            # 连通性实验
│   ├── stability/              # CVX/失败率分析
│   └── legacy/                 # V1 前旧实验（不在默认路径上）
├── tests/                      # V1 测试套件
├── results/                    # 实验输出
│   ├── raw/, tables/, figures/, reports/, logs/
│   └── legacy_pre_v1/          # 归档的 V1 前旧结果
└── docs/
    └── implementation/         # V1 实现文档
```

## 环境要求

- **MATLAB R2023a** 或更高版本
- **CVX** — SDP/SOCP 求解器所需。如不可用，求解器返回清晰状态值而非崩溃。

## 测试

运行所有 V1 测试：
```matlab
startup;
test_cfg_normalize;
test_layout_generation;
test_edges;
test_rss_model;
test_smoke;
test_solvers_contract;
test_formal_experiment_pack_smoke;
```

## 许可证

MIT 许可证。详见 [LICENSE](LICENSE)。
