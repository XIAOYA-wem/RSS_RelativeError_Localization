# Migration Notes: V0 → V1

## Entry Points

| Old Entry | V1 Replacement | Notes |
|-----------|---------------|-------|
| `run_mc.m` | `run_smoke.m` (quick) / `experiments/run_formal_experiment_pack.m` (full) | V1 uses config-driven pipeline |
| `experiments/run_montecarlo.m` | `experiments/run_formal_experiment_pack.m` | Runs all 4 core sweeps |
| `experiments/exp01_noncoop_sigma.m` | `experiments/core/exp_core_sigma_sweep.m` | Sigma sweep with 9 methods |
| `experiments/exp02_noncoop_anchors.m` | `experiments/core/exp_core_anchor_count_sweep.m` | Anchor count sweep |
| `experiments/exp03_coop_sigma.m` | `experiments/core/exp_core_sigma_sweep.m` | Coop methods included in unified sweep |
| `experiments/exp04_coop_density.m` | `experiments/core/exp_core_target_count_sweep.m` | Target count sweep |
| `experiments/exp05_*` | Single-scene demo — use `run_smoke.m` | |
| `experiments/exp06_*` | `experiments/core/exp_core_sigma_sweep.m` | Ouyang Fig 2 reproduction |
| `experiments/exp07_*` | `experiments/core/exp_core_anchor_count_sweep.m` | Ouyang Fig 3 reproduction |
| `experiments/exp08_formal_sigma_sweep.m` | `experiments/core/exp_core_sigma_sweep.m` | V1 core sweep |
| `experiments/exp09_formal_targets_sweep.m` | `experiments/core/exp_core_target_count_sweep.m` | V1 core sweep |
| `experiments/exp10_formal_comm_range_sweep.m` | `experiments/core/exp_core_comm_range_sweep.m` | V1 core sweep |
| `experiments/exp11_formal_anchor_deployment_sweep.m` | `experiments/deployment/exp_anchor_layout_comparison.m` | V1 layout sweep |

## Config Migration

| Old Config | V1 Config | Key Changes |
|------------|-----------|-------------|
| `cfg.sim.side` | `cfg.area = [0 side; 0 side]` | Explicit area bounds |
| `cfg.sim.n_targets` | `cfg.n_targets` | Top-level field |
| `cfg.sim.n_anchors` | `cfg.n_anchors` | Top-level field |
| `cfg.sim.n_mc` | `cfg.exp.n_mc` | Under exp namespace |
| `cfg.sim.sigma_list` | `cfg.exp.formal.sigma_list` | Under exp.formal namespace |

Backward compatibility is maintained via `normalize_cfg.m` which maps old `cfg.sim.*` fields to new locations.

## API Changes

### Solver Interface
- Old: `sol = solver_function(meas, cfg)`
- New: `sol = solver_function(net, meas, cfg)` — `net` provides anchor/target positions

### Data Pipeline
- Old: measurements embedded in config or generated inline
- New: `generate_network(cfg)` → `build_edges(net, cfg)` → `generate_rss_measurements(net, edges, cfg)`

### Stats
- Old: `calc_rmse(sol, net)` returning scalar
- New: `evaluate_solution(sol, net, cfg)` returning full stats struct with `rmse_valid`, `failure_rate`, `err_per_target`, etc.
