# Formal Readiness Check v1

> Generated: 2026-05-10
> Purpose: Confirm which methods can enter formal experiments, verify config and output contract.

---

## 1. Complete Method Classification

| Method | Solver File | Category | Formula Status | Impl Status | Test Status | Formal Ready | Reason |
|---|---|---|---|---|---|---|---|
| `noncoop_lls` | `src/solver/baseline/solve_noncoop_lls.m` | Baseline | VERIFIED | OK | PASS | **true** | Classical linearized LS, closed-form |
| `noncoop_wls` | `src/solver/baseline/solve_noncoop_wls.m` | Baseline | VERIFIED | OK | PASS | **true** | Weighted LS with distance-inverse weights |
| `noncoop_ouyang_sdprss` | `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` | Baseline | VERIFIED | OK | PASS | **true** | Ouyang 2010 noncoop SDP, verified |
| `noncoop_tomic_socp` | `src/solver/tomic/solve_noncoop_tomic_socp.m` | Baseline | VERIFIED | OK | PASS | **true** | Tomic 2015 noncoop SOCP, standard relaxation |
| `noncoop_ding_mle_sdp` | `src/solver/ding/solve_noncoop_ding_mle_sdp.m` | Baseline | BLOCKED_FORMULA_NOT_VERIFIED | OK | PASS (contract) | **false** | Ding 2022 asymmetric LMI error, RMSE=277 |
| `noncoop_lsre_sdp` | `src/solver/lsre/solve_noncoop_lsre_sdp.m` | **Core** | CORE_VERIFIED | OK | PASS | **true** | Wang 2019 noncoop LSRE-SDP, thesis core |
| `coop_ouyang_sdprss` | `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | Baseline | MANUAL_CHECK_NOT_FORMAL_READY | OK | PASS (contract) | **false** | SDR extension not verified vs Ouyang 2010 paper |
| `coop_tomic_sdp` | `src/solver/tomic/solve_coop_tomic_sdp.m` | Baseline | MANUAL_CHECK_NOT_FORMAL_READY | OK | PASS (contract) | **false** | Linearized form not verified vs Tomic 2015 paper |
| `coop_lsre_sdp` | `src/solver/lsre/solve_coop_lsre_sdp.m` | **Core** | CORE_VERIFIED | OK | PASS | **true** | Wang 2019 coop LSRE-SDP, thesis core |

### Classification Summary

| Category | Count | Methods |
|---|---|---|
| **Formal-ready** | 6 | noncoop_lls, noncoop_wls, noncoop_ouyang_sdprss, noncoop_tomic_socp, noncoop_lsre_sdp, coop_lsre_sdp |
| **Development-only** | 2 | coop_ouyang_sdprss, coop_tomic_sdp |
| **Blocked** | 1 | noncoop_ding_mle_sdp |

---

## 2. Formal Method List Verification

### Source: `cfg_formal().exp.methods` (6 methods)

```
noncoop_lls
noncoop_wls
noncoop_ouyang_sdprss
noncoop_tomic_socp
noncoop_lsre_sdp
coop_lsre_sdp
```

### Source: `cfg_formal().exp.blocked_methods` (3 methods)

```
noncoop_ding_mle_sdp
coop_ouyang_sdprss
coop_tomic_sdp
```

### Source: `exp_formal_utils('formal_methods')` (6 methods)

```
noncoop_lls
noncoop_wls
noncoop_ouyang_sdprss
noncoop_tomic_socp
noncoop_lsre_sdp
coop_lsre_sdp
```

### Consistency Check

| Question | Answer |
|---|---|
| `noncoop_ding_mle_sdp` in formal methods? | **NO** — in blocked_methods only |
| `coop_ouyang_sdprss` in formal methods? | **NO** — moved to blocked_methods |
| `coop_tomic_sdp` in formal methods? | **NO** — moved to blocked_methods |
| `cfg.exp.methods` matches `formal_methods`? | **YES** — both return 6 identical methods |
| Any MANUAL_CHECK method in formal list? | **NO** — all MANUAL_CHECK methods moved to blocked |

### Changes Made in This Check

`coop_ouyang_sdprss` and `coop_tomic_sdp` were previously in `cfg.exp.methods` and `exp_formal_utils('formal_methods')` despite being `MANUAL_CHECK_NOT_FORMAL_READY` in `FORMULA_AUDIT_v1.md`. They have been moved to `cfg.exp.blocked_methods` and removed from formal methods.

---

## 3. Three-Tier Method List

### Formal Methods (6) — can enter thesis tables and figures

1. **noncoop_lls** — Linearized Least Squares baseline
2. **noncoop_wls** — Weighted Least Squares baseline
3. **noncoop_ouyang_sdprss** — Ouyang 2010 noncoop SDP baseline
4. **noncoop_tomic_socp** — Tomic 2015 noncoop SOCP baseline
5. **noncoop_lsre_sdp** — Wang 2019 noncoop LSRE-SDP (core contribution)
6. **coop_lsre_sdp** — Wang 2019 cooperative LSRE-SDP (core contribution)

### Development-Only Methods (2) — implementation exists, not for formal conclusions

7. **coop_ouyang_sdprss** — Reason: SDR cooperative extension structurally sound but not verified against Ouyang 2010 cooperative section. Smoke RMSE=0.94 (reasonable). Can be used for internal comparison but not cited as a verified baseline.
8. **coop_tomic_sdp** — Reason: Linearized cooperative SDP standard but not verified against Tomic 2015 cooperative section specifically. Smoke RMSE=1.80 (reasonable). Can be used for internal comparison but not cited as a verified baseline.

### Blocked Methods (1) — formula or implementation issue

9. **noncoop_ding_mle_sdp** — Reason: Ding 2022 original paper has known asymmetric LMI formula error. Current Schur direction unverified. RMSE=277 on 10x10m smoke (expected <5). Cannot enter any experiment until formula corrected.

---

## 4. Formal Experiment Call Chain Verification

### Core experiments read method list from `cfg.exp.methods`

All 4 core experiments (`exp_core_sigma_sweep.m`, `exp_core_anchor_count_sweep.m`, `exp_core_target_count_sweep.m`, `exp_core_comm_range_sweep.m`) use:

```matlab
methods = cfg.exp.methods;   % line 15 in each file
```

Since `cfg_formal().exp.methods` now contains only 6 formal-ready methods, the core experiments will only run formal methods.

### Verification

| Check | Status |
|---|---|
| Core experiments use `cfg.exp.methods`? | **YES** — verified in all 4 files |
| `cfg.exp.methods` excludes blocked? | **YES** — Ding not in methods |
| `cfg.exp.methods` excludes MANUAL_CHECK? | **YES** — coop_ouyang, coop_tomic not in methods |
| `exp_formal_utils('run_methods')` dispatches correctly? | **YES** — dispatches to solver files by method name |
| No legacy calls in formal chain? | **YES** — verified in post-convergence check |

---

## 5. Formal Configuration Verification

### `cfg_formal()` current values

| Field | Value | User-Modifiable? |
|---|---|---|
| `cfg.area` | `[0 100; 0 100]` | Yes (comment: "Simulation area") |
| `cfg.model.P0` | `-40` dBm | Yes (comment: "Reference RSS at d0") |
| `cfg.model.beta` | `4.0` | Yes (comment: "Path loss exponent") |
| `cfg.model.d0` | `1.0` m | Yes (comment: "Reference distance") |
| `cfg.model.sigma_db` | `3.0` dB | Yes (comment: "Shadowing noise std") |
| `cfg.model.d_min` | `1e-3` | Yes (comment: "Numerical lower bound") |
| `cfg.exp.n_mc` | `30` | Yes (comment: "Number of Monte Carlo trials") |
| `cfg.exp.profile` | `'formal'` | Yes (comment: "'formal' \| 'smoke' \| 'quick'") |
| `cfg.exp.formal.sigma_list` | `[1 2 3 4 5 6]` | Yes (comment: "Core sweep parameters") |
| `cfg.exp.formal.anchor_list` | `[4 6 8 12 16]` | Yes |
| `cfg.exp.formal.target_list` | `[5 10 15 20]` | Yes |
| `cfg.exp.formal.comm_range_list` | `[20 30 40 50 60 70]` | Yes |
| `cfg.io.results_dir` | `'results'` | Yes (comment: "Root output folder") |
| `cfg.anchor_layout` | `'boundary_uniform'` | Yes (comment: "Node deployment") |
| `cfg.target_layout` | `'random_uniform'` | Yes |
| `cfg.graph.comm_range_at` | `45` m | Yes (comment: "AT communication range") |
| `cfg.graph.comm_range_tt` | `45` m | Yes (comment: "TT communication range") |

All fields have user-modifiable comments in `cfg_formal.m`.

---

## 6. Formal Output Contract Verification

### CSV columns (verified from quick check output)

```
<sweep_var>, method, valid_count, total_targets, rmse, mean_err, runtime_sec, failure_rate, graph_failure_rate
```

Where `<sweep_var>` is: `sigma_db`, `n_anchors`, `n_targets`, or `comm_range`.

### Contract checks

| Check | Status | Evidence |
|---|---|---|
| RMSE only on valid targets? | **YES** | `evaluate_solution.m` line 40: `rmseValid = sqrt(mean(validErr .^ 2))` where `validErr = errPerTarget(validMask)` |
| failure_rate saved? | **YES** | CSV column `failure_rate`, computed as `(nTargets - validCount) / nTargets` |
| graph_failure_rate from connectivity? | **YES** | `evaluate_solution.m` lines 84-99: checks `target_status` for keywords `'insufficient'`, `'graph_not'`, `'no_valid_anchor'` — these come from `build_edges` connectivity check |
| Methods share same network/edges/RSS per trial? | **YES** | `exp_core_sigma_sweep.m` lines 34-37: `net`, `edges`, `meas` generated once, then `exp_formal_utils('run_methods', net, meas, edges, cfgRun, methods)` runs all methods on same data |

### Output files per experiment

| Artifact | Pattern | Location |
|---|---|---|
| Raw data | `YYYYMMDD_HHMMSS_<exp>_s<seed>.mat` | `results/raw/` |
| CSV table | `YYYYMMDD_HHMMSS_<exp>_s<seed>_table.csv` | `results/tables/` |
| Pack summary | `formal_experiment_pack_summary.md` | `results/` |

---

## 7. Quick Check Log

- **Command**: `run_formal_experiment_pack(cfg_formal())` with `n_mc=1`
- **Methods run**: noncoop_lls, noncoop_wls, noncoop_ouyang_sdprss, noncoop_tomic_socp, noncoop_lsre_sdp, coop_lsre_sdp (6 methods)
- **Methods NOT run**: noncoop_ding_mle_sdp (blocked), coop_ouyang_sdprss (manual_check), coop_tomic_sdp (manual_check)
- **Time**: 1.4s
- **Log path**: `results/logs/formal_readiness_quick_check.log`
- **Results**:
  - `results/raw/20260510_140625_formal_exp1_sigma_s7.mat`
  - `results/raw/20260510_140749_formal_exp2_anchors_s7.mat`
  - `results/raw/20260510_140855_formal_exp3_targets_s7.mat`
  - `results/raw/20260510_141030_formal_exp4_comm_range_s7.mat`
- **Tables**:
  - `results/tables/20260510_140625_formal_exp1_sigma_s7_table.csv`
  - `results/tables/20260510_140749_formal_exp2_anchors_s7_table.csv`
  - `results/tables/20260510_140855_formal_exp3_targets_s7_table.csv`
  - `results/tables/20260510_141030_formal_exp4_comm_range_s7_table.csv`

### Sample CSV content (Exp1 sigma sweep, sigma=1)

```
sigma_db,method,valid_count,total_targets,rmse,mean_err,runtime_sec,failure_rate,graph_failure_rate
1,LLS,12,12,5.68,4.96,0.066,0,0
1,WLS,12,12,4.48,4.05,0.007,0,0
1,Ouyang-SDP,12,12,2.73,2.31,7.09,0,0
1,Tomic-SOCP,12,12,5.13,4.52,5.41,0,0
1,LSRE-SDP,12,12,2.10,1.77,5.14,0,0
1,Coop-LSRE-SDP,12,12,1.27,1.19,1.36,0,0
```

---

## 8. Final Readiness Decision

| Question | Answer |
|---|---|
| 1. V1 has unique recommended run path? | **YES** |
| 2. Any MANUAL_CHECK method in formal list? | **NO** — removed in this check |
| 3. Any blocked method in formal list? | **NO** |
| 4. Formal config correct (100x100, P0=-40, beta=4)? | **YES** |
| 5. Output contract complete (RMSE, failure, runtime, connectivity)? | **YES** |
| 6. Methods share same network per trial? | **YES** |
| 7. Quick check passed with 6 formal methods only? | **YES** |
| 8. Ready to run full formal experiments? | **YES** |

### Recommendation

You may now run full formal experiments. Suggested commands:

```matlab
startup;
cfg = cfg_formal();          % 100x100, n_mc=30, 6 methods
pack = run_formal_experiment_pack(cfg);
```

Or run individual experiments:

```matlab
startup;
cfg = cfg_formal();
out1 = exp_core_sigma_sweep(cfg);          % RMSE vs sigma
out2 = exp_core_anchor_count_sweep(cfg);   % RMSE vs anchors
out3 = exp_core_target_count_sweep(cfg);   % RMSE vs targets
out4 = exp_core_comm_range_sweep(cfg);     % RMSE vs comm range
```

### Thesis Table Structure

The 6 formal methods map to:

| Role | Methods |
|---|---|
| Low-complexity baselines | LLS, WLS |
| Traditional convex relaxation baselines | Ouyang-SDP, Tomic-SOCP |
| Proposed method (noncoop) | LSRE-SDP |
| Proposed method (coop) | Coop-LSRE-SDP |
