# V1 Experiment Registry

## Core Sweeps (4)

All core sweeps are in `experiments/core/` and produce tables with uniform columns:
`sweep_var, method, valid_count, total_targets, rmse, mean_err, runtime_sec, failure_rate, graph_failure_rate`

### 1. Sigma Sweep
- **File**: `experiments/core/exp_core_sigma_sweep.m`
- **Sweep**: `sigma_db ∈ [1, 2, 3, 4, 5, 6]` dB
- **Config field**: `cfg.exp.formal.sigma_list`
- **Methods**: All 9
- **Config**: `cfg_formal()` (100x100m, 8 anchors, 12 targets, n_mc=30)
- **Output**: `results/raw/formal_exp1_sigma_*.mat`, `results/tables/formal_exp1_sigma_*_table.csv`

### 2. Anchor Count Sweep
- **File**: `experiments/core/exp_core_anchor_count_sweep.m`
- **Sweep**: `n_anchors ∈ [4, 6, 8, 12, 16]`
- **Config field**: `cfg.exp.formal.anchor_list`
- **Methods**: All 9
- **Output**: `results/raw/formal_exp2_anchors_*.mat`

### 3. Target Count Sweep
- **File**: `experiments/core/exp_core_target_count_sweep.m`
- **Sweep**: `n_targets ∈ [5, 10, 15, 20]`
- **Config field**: `cfg.exp.formal.target_list`
- **Methods**: All 9
- **Output**: `results/raw/formal_exp3_targets_*.mat`

### 4. Communication Range Sweep
- **File**: `experiments/core/exp_core_comm_range_sweep.m`
- **Sweep**: `comm_range ∈ [20, 30, 40, 50, 60, 70]` m
- **Config field**: `cfg.exp.formal.comm_range_list`
- **Methods**: All 9
- **Output**: `results/raw/formal_exp4_comm_range_*.mat`

## Deployment Experiments (2)

### 5. Target Layout Comparison
- **File**: `experiments/deployment/exp_target_layout_comparison.m`
- **Sweep**: 4 target layouts (`random_uniform`, `clustered`, `edge_biased`, `outside_anchor_hull`)
- **Methods**: All 9

### 6. Anchor Layout Comparison
- **File**: `experiments/deployment/exp_anchor_layout_comparison.m`
- **Sweep**: 5 anchor layouts (`boundary_uniform`, `random_uniform`, `circle`, `clustered`, `grid`)
- **Methods**: All 9

## Algorithm Comparison Experiments (2)

### 7. Noncoop Algorithm Comparison
- **File**: `experiments/algorithms/exp_noncoop_algorithm_comparison.m`
- **Methods**: 6 noncooperative methods
- **Purpose**: Head-to-head comparison under standard conditions

### 8. Coop Algorithm Comparison
- **File**: `experiments/algorithms/exp_coop_algorithm_comparison.m`
- **Methods**: 3 cooperative methods
- **Purpose**: Head-to-head comparison under standard conditions

## Cooperation Experiments (1)

### 9. Connectivity vs Range
- **File**: `experiments/cooperation/exp_connectivity_vs_range.m`
- **Sweep**: Communication range with connectivity statistics
- **Purpose**: Quantify cooperation benefit as connectivity varies

## Stability Experiments (3)

### 10. CVX Status Statistics
- **File**: `experiments/stability/exp_cvx_status_statistics.m`
- **Purpose**: Distribution of CVX solver status across methods and conditions

### 11. Failure Rate Summary
- **File**: `experiments/stability/exp_failure_rate_summary.m`
- **Purpose**: Failure reason breakdown (CVX vs graph vs invalid input)

### 12. Error Distribution CDF
- **File**: `experiments/stability/exp_error_distribution_cdf.m`
- **Purpose**: CDF of per-target localization error

## Legacy Experiments (7)

Located in `experiments/`. See `experiments/legacy/README.md` for migration mapping.

## Orchestration

- **Full pack**: `experiments/run_formal_experiment_pack.m` runs all 4 core sweeps
- **Smoke test**: `run_smoke.m` runs all 9 methods on a single small scene
- **Config**: `cfg_formal()` for paper-grade, `cfg_smoke()` for quick validation
