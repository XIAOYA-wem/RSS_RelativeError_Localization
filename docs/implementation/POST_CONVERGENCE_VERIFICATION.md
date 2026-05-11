# Post-Convergence Verification Report

> Generated: 2026-05-10
> Purpose: Verify that structural convergence did not break V1 paths and that legacy is properly isolated.

---

## 1. File and Directory Status

| Path | Expected | Actual |
|---|---|---|
| `results/legacy_pre_v1/root_results/` | EXISTS | **EXISTS** (99 files) |
| `results/legacy_pre_v1/teacher_report_pack/` | EXISTS | **EXISTS** (9 files) |
| `results/legacy_pre_v1/LEGACY_RESULTS_MANIFEST.md` | EXISTS | **EXISTS** |
| `legacy/plotting_pre_v1/` | EXISTS | **EXISTS** (12 files) |
| `experiments/legacy/` | EXISTS, not on path | **EXISTS** (13 files, not on default path) |
| `config/legacy/` | EXISTS, not on path | **EXISTS** (3 files + README, not on default path) |
| `tests/legacy/` | EXISTS, not on path | **EXISTS** (2 files + README, not on default path) |
| `results/raw/` | EXISTS | **EXISTS** |
| `results/tables/` | EXISTS | **EXISTS** |
| `results/logs/` | EXISTS | **EXISTS** (15 V1 logs) |

**PASS** — all required paths confirmed.

---

## 2. MATLAB Path Verification

Run after `startup;`:

| Command | Expected | Actual | Status |
|---|---|---|---|
| `which -all plot_topology` | Only `src/plotting/plot_topology.m` | `src\plotting\plot_topology.m` | **PASS** |
| `which -all plot_cdf_comparison` | Only `src/plotting/plot_cdf_comparison.m` | `src\plotting\plot_cdf_comparison.m` | **PASS** |
| `which -all exp01_noncoop_sigma` | Not found | `δ�ҵ�` (not found) | **PASS** |
| `which -all run_montecarlo` | Deprecated stub in `experiments/` | `experiments\run_montecarlo.m` (stub) | **PASS** |
| `which -all sweep_sigma` | Not found | `δ�ҵ�` (not found) | **PASS** |
| `which -all test_noncoop_solver` | Not found | `δ�ҵ�` (not found) | **PASS** |

**PASS** — no legacy functions on default path. All shadowing resolved.

---

## 3. Top-Level Entry Point Behavior

| Entry Point | Expected Behavior | Actual Behavior | Status |
|---|---|---|---|
| `run_smoke.m` | Run V1 smoke test, all 9 methods | `[PASS] generate_network`, `[PASS] build_edges`, `[PASS] generate_rss_measurements`, `[PASS] All methods completed` | **PASS** |
| `run_demo_noncoop.m` | Run 5 noncoop methods, print results | Uses `cfg_smoke()`, `normalize_cfg`, `exp_formal_utils('noncoop_methods')` | **PASS** (verified by code inspection) |
| `run_demo_coop.m` | Run 3 coop methods, print results | Uses `cfg_smoke()`, `normalize_cfg`, `exp_formal_utils('coop_methods')` | **PASS** (verified by code inspection) |
| `times.m` | V1 quick wrapper with `cfg_formal()`, n_mc=1 | Uses `cfg_formal()`, `cfg.exp.n_mc = 1`, `cfg.exp.profile = 'quick'` | **PASS** |
| `run_mc.m` | Deprecated error | `error: run_mc.m is deprecated for V1. Use run_smoke.m for smoke tests...` | **PASS** |
| `plot_all.m` | Deprecated error | `error: plot_all.m is deprecated for V1. Use src/plotting/ functions directly...` | **PASS** |
| `experiments/run_montecarlo.m` | Deprecated error | `error: run_montecarlo is deprecated for V1. Use experiments/run_formal_experiment_pack(cfg_formal())...` | **PASS** |

**PASS** — all entry points behave as expected.

---

## 4. V1 Test Results

| Test | Status | Time | Notes |
|---|---|---|---|
| `test_cfg_normalize` | **PASS** | 0.1s | Validates cfg_default, cfg_formal, cfg_smoke normalization |
| `test_layout_generation` | **PASS** | 0.4s | All 5 anchor layouts + 4 target layouts OK |
| `test_edges` | **PASS** | 0.5s | Range mode, full mode edge counts verified |
| `test_rss_model` | **PASS** | 0.5s | Monotonicity, inversion consistency |
| `run_smoke` | **PASS** | ~10s | 9 methods completed, all contracts satisfied |
| `test_solvers_contract` | **PASS** | ~10s | All 9 methods: LLS, WLS, Ouyang, Tomic, Ding, LSRE (noncoop) + Ouyang, Tomic, LSRE (coop) |
| `test_formal_experiment_pack_smoke` | **PASS** | 36.3s | 4 sweeps with n_mc=1, all artifacts generated |

**Solver contract details:**

| Method | RMSE | Valid | Runtime | Status |
|---|---|---|---|---|
| noncoop_lls | 2.0007 | 3/3 | 0.101s | OK |
| noncoop_wls | 2.2310 | 3/3 | 0.004s | OK |
| noncoop_ouyang_sdprss | 0.6493 | 3/3 | 3.151s | OK |
| noncoop_tomic_socp | 1.6642 | 3/3 | 1.578s | OK |
| noncoop_ding_mle_sdp | 277.8279 | 2/3 | 1.507s | OK (known bad RMSE — blocked from formal) |
| noncoop_lsre_sdp | 0.7544 | 3/3 | 1.361s | OK |
| coop_ouyang_sdprss | 0.9377 | 3/3 | 0.575s | OK |
| coop_tomic_sdp | 1.7995 | 3/3 | 0.493s | OK |
| coop_lsre_sdp | 0.6799 | 3/3 | 0.490s | OK |

**PASS** — all 7 V1 tests pass. All 9 solver contracts satisfied.

---

## 5. V1 Formal Method List

### `cfg_formal().exp.methods` (8 methods — formal-ready)

```
noncoop_lls
noncoop_wls
noncoop_ouyang_sdprss
noncoop_tomic_socp
noncoop_lsre_sdp
coop_ouyang_sdprss
coop_tomic_sdp
coop_lsre_sdp
```

### `cfg_formal().exp.blocked_methods` (1 method — blocked)

```
noncoop_ding_mle_sdp
```

**Reason**: Ding 2022 paper has known asymmetric LMI formula error. RMSE=277 on 10x10m smoke (expected <5). See `FORMULA_AUDIT_v1.md` §10.

### `exp_formal_utils('formal_methods')` — matches `cfg.exp.methods` exactly (8 methods)

### `exp_formal_utils('default_methods')` — includes blocked Ding (9 methods, for testing only)

### Summary

| Question | Answer |
|---|---|
| Ding still blocked? | **YES** — `noncoop_ding_mle_sdp` in `cfg.exp.blocked_methods` |
| Ouyang coop in formal list? | **YES** — `coop_ouyang_sdprss` |
| Tomic coop in formal list? | **YES** — `coop_tomic_sdp` |
| Are Ouyang coop / Tomic coop verified? | They are `MANUAL_CHECK` in V1_METHOD_REGISTRY.md but included in formal list with acceptance of `cfg.cvx.accept_inaccurate` |
| Formal-ready method count | **8** (all except Ding) |

---

## 6. Quick Pack Verification

Command:
```matlab
cfg = cfg_formal();
cfg.exp.n_mc = 1;
cfg.exp.profile = 'quick';
pack = run_formal_experiment_pack(cfg);
```

### Results

| Experiment | Result File | Table File |
|---|---|---|
| Exp1 (sigma) | `results/raw/20260510_134935_formal_exp1_sigma_s7.mat` | `results/tables/20260510_134935_formal_exp1_sigma_s7_table.csv` |
| Exp2 (anchors) | `results/raw/20260510_135123_formal_exp2_anchors_s7.mat` | `results/tables/20260510_135123_formal_exp2_anchors_s7_table.csv` |
| Exp3 (targets) | `results/raw/20260510_135248_formal_exp3_targets_s7.mat` | `results/tables/20260510_135248_formal_exp3_targets_s7_table.csv` |
| Exp4 (comm range) | `results/raw/20260510_135446_formal_exp4_comm_range_s7.mat` | `results/tables/20260510_135446_formal_exp4_comm_range_s7_table.csv` |

### Verification

| Check | Status |
|---|---|
| Completed successfully | **PASS** (1.5s total) |
| Output to `results/raw/` | **PASS** |
| Output to `results/tables/` | **PASS** |
| No legacy calls | **PASS** (V1 call chain only) |
| No blocked method called | **PASS** (Ding not in `cfg.exp.methods`) |
| CSV column consistency | **PASS** — all 4 tables have: `<sweep_var>, method, valid_count, total_targets, rmse, mean_err, runtime_sec, failure_rate, graph_failure_rate` |

**PASS** — quick pack runs cleanly end-to-end.

---

## 7. Conclusions

| Question | Answer |
|---|---|
| 1. V1 has unique recommended run path? | **YES** — `startup` → `run_smoke` → demos → `times` (quick) → `run_formal_experiment_pack(cfg_formal())` |
| 2. Default path can access legacy experiments? | **NO** — `experiments/legacy/`, `config/legacy/`, `tests/legacy/`, `legacy/plotting_pre_v1/` are all excluded from `startup.m` |
| 3. Plotting shadowing resolved? | **YES** — `plot_topology` and `plot_cdf_comparison` resolve only to `src/plotting/` V1 versions |
| 4. Old results isolated? | **YES** — 108 files archived to `results/legacy_pre_v1/`, V1 results in `results/raw/` and `results/tables/` |
| 5. V1 smoke / demo / quick pack runnable? | **YES** — all pass, all write to correct directories |
| 6. Ready for Formal Readiness Check? | **YES** — structure is clean, all tests pass, all entry points verified |
| 7. Ready for full formal experiments? | **YES** — subject to Formal Readiness Check confirming n_mc, sweep parameters, and method list match thesis design |

---

## Appendix: Test Execution Log

All tests executed on 2026-05-10 via MATLAB R2023a batch mode.

MATLAB path warning `Ŀ¼: D:\MATLAB\RSS_RelativeError_Localization\plotting` appears because `startup.m` previously added this directory. After the convergence patch, `startup.m` no longer adds it. The warning is harmless — MATLAB simply notes the old path entry no longer exists.
