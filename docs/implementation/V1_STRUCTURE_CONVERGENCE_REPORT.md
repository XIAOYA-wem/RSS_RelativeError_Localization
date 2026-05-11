# V1 Structure Convergence Report

> Generated: 2026-05-10
> Purpose: Verify that the structural convergence patch successfully isolated old code from V1.

---

## 1. Files Moved / Modified / Preserved

### Moved to Legacy

| File/Directory | From | To | Reason |
|---|---|---|---|
| 99 result files (.mat/.csv/.png/.md) | `results/` root | `results/legacy_pre_v1/root_results/` | Pre-V1 results, wrong params |
| `results/teacher_report_pack/` (9 files) | `results/teacher_report_pack/` | `results/legacy_pre_v1/teacher_report_pack/` | Old deliverable |
| `plotting/` (12 files) | `plotting/` | `legacy/plotting_pre_v1/` | Signature shadowing risk |
| `config/sweep_sigma.m` | `config/` | `config/legacy/` | Old sweep config |
| `config/sweep_anchors.m` | `config/` | `config/legacy/` | Empty placeholder |
| `config/sweep_network_scale.m` | `config/` | `config/legacy/` | Empty placeholder |
| `tests/test_noncoop_solver.m` | `tests/` | `tests/legacy/` | Old cfg/API |
| `tests/test_coop_solver.m` | `tests/` | `tests/legacy/` | Old cfg/API |
| `experiments/run_montecarlo.m` | `experiments/` | `experiments/legacy/run_montecarlo_legacy.m` | Old LS-only pipeline |

### Modified In-Place

| File | Change |
|---|---|
| `run_mc.m` | Replaced with deprecated stub (errors with V1 guidance) |
| `plot_all.m` | Replaced with deprecated stub (errors with V1 guidance) |
| `times.m` | Rewritten as V1 quick wrapper (cfg_formal, n_mc=1) |
| `experiments/run_montecarlo.m` | Replaced with deprecated stub |
| `startup.m` | Removed `experiments/legacy/` and `plotting/` from default path |
| `README.md` | Rewritten with V1 entry points and structure |
| `README_zh.md` | Rewritten with V1 entry points and structure |

### Preserved (No Change)

| File/Directory | Reason |
|---|---|
| `cfg_default.m` | Still used by backward-compat code; has V1 aliases |
| `src/solver/solve_noncoop_ls.m` | Thin wrapper → solve_noncoop_lls |
| `src/solver/solve_noncoop_sdp.m` | Thin wrapper → solve_noncoop_ouyang_sdprss |
| `experiments/legacy/exp01-exp11` | Already isolated, not on path |
| `results/logs/` (15 files) | V1 logs from 2026-05-10, kept |
| `results/raw/`, `results/tables/`, `results/figures/`, `results/reports/` | V1 result dirs, untouched |

### Created

| File | Purpose |
|---|---|
| `results/legacy_pre_v1/LEGACY_RESULTS_MANIFEST.md` | Documents archived results |
| `tests/legacy/README.md` | Documents legacy tests |
| `config/legacy/README.md` | Documents legacy configs |
| `docs/implementation/V1_ENTRYPOINTS.md` | Canonical entry point reference |
| `docs/implementation/V1_STRUCTURE_CONVERGENCE_REPORT.md` | This file |

---

## 2. Old Results Archive Summary

| Category | Count | Location |
|---|---|---|
| Root result files (.mat/.csv/.png/.md) | 99 | `results/legacy_pre_v1/root_results/` |
| Teacher report pack | 9 | `results/legacy_pre_v1/teacher_report_pack/` |
| Total archived | 108 | `results/legacy_pre_v1/` |

V1 results preserved:
- `results/raw/` — 8 files
- `results/tables/` — 9 files
- `results/logs/` — 15 files
- `results/figures/` — 0 files (empty)
- `results/reports/` — 0 files (empty)

---

## 3. Old Entry Point Processing

| Entry Point | Action | Behavior When Run |
|---|---|---|
| `run_mc.m` | DEPRECATED stub | `error()` with V1 guidance message |
| `plot_all.m` | DEPRECATED stub | `error()` with V1 guidance message |
| `times.m` | V1 quick wrapper | Runs `run_formal_experiment_pack(cfg_formal())` with n_mc=1 |
| `experiments/run_montecarlo.m` | DEPRECATED stub | `error()` with V1 guidance message |
| `experiments/legacy/run_montecarlo_legacy.m` | Preserved in legacy | Not on path, callable only with manual addpath |

---

## 4. MATLAB Path Analysis (After startup.m)

### Directories ON Default Path

```
. (root)
config/
src/, src/sim/, src/model/, src/solver/, src/solver/baseline/,
src/solver/sdprss/, src/solver/tomic/, src/solver/ding/, src/solver/lsre/,
src/graph/, src/metrics/, src/io/, src/utils/, src/plotting/,
experiments/, experiments/core/, experiments/deployment/, experiments/algorithms/,
experiments/cooperation/, experiments/stability/, experiments/demo/,
tests/,
cvx/cvx/
```

### Directories NOT on Default Path

```
experiments/legacy/
config/legacy/
tests/legacy/
legacy/plotting_pre_v1/
results/legacy_pre_v1/
```

---

## 5. Same-Name Function Shadowing — Resolved

### Before Convergence

| Function | `src/plotting/` (V1) | `plotting/` (old) | Shadow Risk |
|---|---|---|---|
| `plot_topology` | `plot_topology(net, cfg, sol)` — cfg_formal default | `plot_topology(net, cfg, sol)` — cfg_default default | LOW (same signature) |
| `plot_cdf_comparison` | `plot_cdf_comparison(errCell, methodLabels, cfg)` | `plot_cdf_comparison(stats, cfg)` | **HIGH** (different signatures) |

### After Convergence

| Function | Resolution | Status |
|---|---|---|
| `plot_topology` | `src/plotting/plot_topology.m` only | **RESOLVED** — no conflict |
| `plot_cdf_comparison` | `src/plotting/plot_cdf_comparison.m` only | **RESOLVED** — no conflict |
| `plot_rmse_curve` | `src/plotting/plot_rmse_curve.m` only | **RESOLVED** — no conflict |
| `plot_all_figures` | NOT on path (in `legacy/plotting_pre_v1/`) | **RESOLVED** — not callable by default |

### Static `which -all` Prediction

After `startup;`:
- `which plot_topology` → `src/plotting/plot_topology.m`
- `which plot_cdf_comparison` → `src/plotting/plot_cdf_comparison.m`
- `which plot_rmse_curve` → `src/plotting/plot_rmse_curve.m`
- `which plot_all_figures` → not found (in legacy, not on path)
- `which run_montecarlo` → `experiments/run_montecarlo.m` (deprecated stub)
- `which exp01_noncoop_sigma` → not found (in legacy, not on path)

---

## 6. Legacy Isolation Verification

| Legacy Directory | On Default Path? | Callable by Default? |
|---|---|---|
| `experiments/legacy/` | NO | NO |
| `config/legacy/` | NO | NO |
| `tests/legacy/` | NO | NO |
| `legacy/plotting_pre_v1/` | NO | NO |
| `results/legacy_pre_v1/` | N/A (data, not code) | N/A |

---

## 7. V1 Canonical Entry Points

| Entry | File | Purpose | For Thesis? |
|---|---|---|---|
| Init | `startup.m` | Path setup | Required |
| Smoke | `run_smoke.m` | Pipeline sanity check | No |
| Demo noncoop | `run_demo_noncoop.m` | 5 noncoop methods demo | No |
| Demo coop | `run_demo_coop.m` | 3 coop methods demo | No |
| Quick check | `times.m` | n_mc=1 pack validation | No |
| Formal | `experiments/run_formal_experiment_pack(cfg_formal())` | Full 4-experiment pack | **YES** |

---

## 8. No Longer Recommended Entry Points

| Entry | Status | Replacement |
|---|---|---|
| `run_mc.m` | DEPRECATED (errors) | `run_smoke.m` or formal pack |
| `plot_all.m` | DEPRECATED (errors) | `src/plotting/` functions |
| `experiments/run_montecarlo.m` | DEPRECATED (errors) | Formal pack |
| Old `times.m` (cfg_default) | Replaced | New `times.m` uses cfg_formal |

---

## 9. Test Suite

### V1 Recommended Tests (on path)

| Test | Purpose |
|---|---|
| `test_cfg_normalize.m` | Config normalization + backward compat |
| `test_layout_generation.m` | 5 anchor + 4 target layouts |
| `test_edges.m` | Edge building with graph modes |
| `test_rss_model.m` | RSS model monotonicity + inversion |
| `test_smoke.m` | Full V1 data pipeline |
| `test_solvers_contract.m` | All 9 solver output contracts |
| `test_formal_experiment_pack_smoke.m` | Experiment artifact generation |

### Legacy Tests (not on path)

| Test | Location | Replaced By |
|---|---|---|
| `test_noncoop_solver_legacy.m` | `tests/legacy/` | `test_solvers_contract.m` |
| `test_coop_solver_legacy.m` | `tests/legacy/` | `test_solvers_contract.m` |

---

## 10. Convergence Status

| Criterion | Status |
|---|---|
| V1 has unique recommended run path | **YES** |
| Old entry points produce clear deprecation errors | **YES** |
| No same-name function shadowing | **YES** (resolved) |
| Legacy not on default MATLAB path | **YES** |
| Old results archived separately | **YES** (`results/legacy_pre_v1/`) |
| V1 results write to structured subdirectories | **YES** (`results/raw/`, `tables/`, etc.) |
| README points to V1 entry points only | **YES** |
| V1 tests are clearly identified | **YES** |
| Old sweep configs removed from default path | **YES** |

**Conclusion**: Structure convergence is complete. The project is ready for formal readiness check and formal experiments.
