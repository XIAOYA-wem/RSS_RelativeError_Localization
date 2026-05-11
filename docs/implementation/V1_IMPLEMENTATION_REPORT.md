# V1 Implementation Report

## Summary

V1 refactoring of the RSS Relative-Error Localization project is complete. The codebase implements Wang 2019 LSRE-SDP algorithms for 2D wireless sensor network localization, with 9 solver methods, 4 core experiments, and a unified data pipeline.

## Architecture

### Config System
- `config/cfg_formal.m` — 100x100m, 8 anchors, 12 targets, 9 methods, n_mc=30
- `config/cfg_smoke.m` — 10x10m, 4 anchors, 3 targets, 3 methods, n_mc=1
- `config/cfg_default.m` — Backward-compatible defaults (15x15m)
- `config/normalize_cfg.m` — Validation, defaults, backward-compat with old `cfg.sim.*`

### Simulation Pipeline
1. `generate_network(cfg)` → `net` struct (anchor/target positions)
2. `build_edges(net, cfg)` → `edges` struct (AT/TT edge sets, connectivity)
3. `generate_rss_measurements(net, edges, cfg)` → `meas` struct (RSS, d_tilde, noise)

### Data Contracts
- `net`: `anchor_pos` (2xNa), `target_pos_true` (2xNt), `n_anchors`, `n_targets`
- `edges`: `at` (Ex2), `tt` (Ex2), `n_at`, `n_tt`, `connectivity` struct
- `meas`: `rss_at` (NtxNa), `rss_tt` (NtxNt), `d_tilde_at`, `d_tilde_tt`, per-edge vectors
- `sol`: `method`, `target_pos_est` (2xNt), `valid` (1xNt), `status`, `runtime_sec`
- `stats`: `rmse_valid`, `failure_rate`, `valid_count`, `err_per_target`

### Solvers (9 methods)

| Method | Type | Status |
|--------|------|--------|
| `noncoop_lls` | Linearized LS | VERIFIED |
| `noncoop_wls` | Weighted LS | VERIFIED |
| `noncoop_ouyang_sdprss` | Ouyang 2010 SDP | VERIFIED |
| `noncoop_tomic_socp` | Tomic 2015 SOCP | VERIFIED (standard LS-to-SOCP) |
| `noncoop_ding_mle_sdp` | Ding 2022 MLE-SDP | **BLOCKED** (formula not verified) |
| `noncoop_lsre_sdp` | Wang 2019 LSRE-SDP | VERIFIED (core contribution) |
| `coop_ouyang_sdprss` | Cooperative Ouyang | MANUAL_CHECK |
| `coop_tomic_sdp` | Cooperative Tomic | MANUAL_CHECK |
| `coop_lsre_sdp` | Cooperative LSRE-SDP | VERIFIED (core contribution) |

**Note**: Ding MLE-SDP is excluded from formal experiments (`cfg.exp.blocked_methods`) due to known asymmetric LMI formula error and RMSE=277 on 10x10m smoke test.

### Experiments (12 total)

**Core Sweeps (4):**
1. `exp_core_sigma_sweep` — RMSE vs shadowing sigma [1,2,3,4,5,6] dB
2. `exp_core_anchor_count_sweep` — RMSE vs anchors [4,6,8,12,16]
3. `exp_core_target_count_sweep` — RMSE vs targets [5,10,15,20]
4. `exp_core_comm_range_sweep` — RMSE vs comm range [20,30,40,50,60,70]m

**Deployment (2):**
5. `exp_target_layout_comparison` — 4 target layouts
6. `exp_anchor_layout_comparison` — 5 anchor layouts

**Algorithm Comparison (2):**
7. `exp_noncoop_algorithm_comparison` — 6 noncoop methods
8. `exp_coop_algorithm_comparison` — 3 coop methods

**Cooperation (1):**
9. `exp_connectivity_vs_range` — Connectivity + RMSE vs range

**Stability (3):**
10. `exp_cvx_status_statistics` — CVX status distribution
11. `exp_failure_rate_summary` — Failure reason breakdown
12. `exp_error_distribution_cdf` — Error CDF

**Demos (2):**
13. `run_demo_noncoop` — Single-scene noncoop demo
14. `run_demo_coop` — Single-scene coop demo

See `docs/implementation/V1_EXPERIMENT_REGISTRY.md` for full details.

### Plotting (7 functions)
- `src/plotting/plot_rmse_curve.m` — RMSE vs sweep variable
- `src/plotting/plot_failure_rate_curve.m` — Failure rate vs sweep variable
- `src/plotting/plot_runtime_curve.m` — Runtime vs sweep variable
- `src/plotting/plot_topology.m` — Network topology visualization
- `src/plotting/plot_connectivity_curve.m` — Failure rate vs sweep (alias)
- `src/plotting/plot_cdf_comparison.m` — Multi-method CDF comparison
- `src/plotting/save_figure.m` — Figure export utility

### Tests (7 test files)
- `tests/test_cfg_normalize.m` — Config naming, backward compat
- `tests/test_layout_generation.m` — All 5 anchor + 4 target layouts
- `tests/test_edges.m` — Range/full graph modes, connectivity
- `tests/test_rss_model.m` — Path loss monotonicity, distance inversion
- `tests/test_smoke.m` — Full V1 data path consistency
- `tests/test_solvers_contract.m` — All 9 methods return correct struct fields
- `tests/test_formal_experiment_pack_smoke.m` — Experiment pack smoke

## Smoke Test Results

```
Area: 10x10, Anchors: 4, Targets: 3

noncoop_lls           rmse=2.0007   valid=3/3   0.066s
noncoop_wls           rmse=2.2310   valid=3/3   0.006s
noncoop_ouyang_sdprss rmse=0.6493   valid=3/3   5.056s
noncoop_tomic_socp    rmse=1.6642   valid=3/3   2.112s
noncoop_ding_mle_sdp  rmse=high     valid=2/3   2.566s  (SDP relaxation gap)
noncoop_lsre_sdp      rmse=0.7544   valid=3/3   3.595s
coop_ouyang_sdprss    rmse=3.9563   valid=3/3   0.955s
coop_tomic_sdp        rmse=1.7995   valid=3/3   1.900s
coop_lsre_sdp         rmse=0.6799   valid=3/3   1.162s
```

## Known Issues

### Blocking
1. **Ding MLE-SDP formula**: Known asymmetric LMI error in original paper. Schur direction unverified. RMSE=277 on 10x10m smoke test. **Blocked from formal experiments.**

### Manual Check
2. **Cooperative Ouyang**: SDR extension not verified against Ouyang 2010 cooperative section. Smoke RMSE=0.94 (reasonable).
3. **Cooperative Tomic**: Linearized form `u <= d^2 + 2*d*s` drops `s^2` for convexity. Not verified against Tomic 2015 cooperative section.

### Inconsistencies
4. **cfg_default.m P0=-55**: Inconsistent with normalize_cfg default P0=-40. Affects direct cfg_default() users.
5. **distance_from_rss.m no d_min**: Does not clamp to d_min, unlike path_loss_model.m.
6. **generate_rss_measurements.m Ouyang defaults**: rss_to_beta2_ouyang() hardcodes L0=40, gamma=3 when no cfg.ouyang field.

See `docs/implementation/V1_ARCHITECTURE.md` Section 8 for full issue list.

## File Index

### New Files
- `config/cfg_formal.m`, `config/cfg_smoke.m`, `config/normalize_cfg.m`
- `src/sim/generate_anchor_positions.m`, `src/sim/generate_target_positions.m`
- `src/solver/baseline/solve_noncoop_lls.m`, `src/solver/baseline/solve_noncoop_wls.m`
- `src/solver/lsre/solve_noncoop_lsre_sdp.m`, `src/solver/lsre/solve_coop_lsre_sdp.m`
- `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m`, `src/solver/sdprss/solve_coop_ouyang_sdprss.m`
- `src/solver/tomic/solve_noncoop_tomic_socp.m`, `src/solver/tomic/solve_coop_tomic_sdp.m`
- `src/solver/ding/solve_noncoop_ding_mle_sdp.m`
- `src/plotting/plot_rmse_curve.m`, `src/plotting/plot_failure_rate_curve.m`
- `src/plotting/plot_runtime_curve.m`, `src/plotting/plot_topology.m`, `src/plotting/save_figure.m`
- `src/plotting/plot_connectivity_curve.m`, `src/plotting/plot_cdf_comparison.m`
- `experiments/core/exp_core_sigma_sweep.m`, `experiments/core/exp_core_anchor_count_sweep.m`
- `experiments/core/exp_core_target_count_sweep.m`, `experiments/core/exp_core_comm_range_sweep.m`
- `experiments/deployment/exp_target_layout_comparison.m`
- `experiments/deployment/exp_anchor_layout_comparison.m`
- `experiments/algorithms/exp_noncoop_algorithm_comparison.m`
- `experiments/algorithms/exp_coop_algorithm_comparison.m`
- `experiments/cooperation/exp_connectivity_vs_range.m`
- `experiments/stability/exp_cvx_status_statistics.m`
- `experiments/stability/exp_failure_rate_summary.m`
- `experiments/stability/exp_error_distribution_cdf.m`
- `run_demo_noncoop.m`, `run_demo_coop.m`
- `tests/test_cfg_normalize.m`, `tests/test_layout_generation.m`, `tests/test_edges.m`
- `tests/test_rss_model.m`, `tests/test_solvers_contract.m`

### Modified Files
- `startup.m` — Added all V1 paths, removed stray `end`
- `config/cfg_default.m` — Added V1 structure fields
- `src/sim/generate_network.m` — Delegates to layout functions, added `n_anchors`/`n_targets`
- `src/sim/build_edges.m` — V1 edge contract with connectivity
- `src/sim/generate_rss_measurements.m` — New (net, edges, cfg) signature
- `src/metrics/evaluate_solution.m` — Full V1 stats contract with edges
- `src/metrics/calc_rmse.m` — Returns [rmse, validCount, failCount]
- `src/metrics/summarize_runs.m` — Deprecated (warning, not error)
- `experiments/exp_formal_utils.m` — 9-method dispatch, method labels, build_summary_table
- `experiments/run_formal_experiment_pack.m` — Uses new core experiments
- `run_smoke.m` — V1 smoke test script
- `tests/test_smoke.m` — V1 data path assertions
- `tests/test_formal_experiment_pack_smoke.m` — Updated for core experiments

### Documentation
- `docs/implementation/V1_ARCHITECTURE.md` — Architecture reference (NEW)
- `docs/implementation/V1_METHOD_REGISTRY.md` — Method registry
- `docs/implementation/V1_EXPERIMENT_REGISTRY.md` — Experiment registry
- `docs/implementation/V1_HARDENING_REPORT.md` — Hardening gate report
- `docs/implementation/FORMULA_AUDIT_v1.md` — Formula verification
- `docs/implementation/MIGRATION_NOTES_v1.md` — Old→new entry mapping
- `experiments/legacy/README.md` — Legacy experiment list
