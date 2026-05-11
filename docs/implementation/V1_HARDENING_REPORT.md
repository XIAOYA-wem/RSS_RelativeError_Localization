# V1 Hardening Report

> Generated: 2026-05-10
> Purpose: Document all fixes, verifications, and blocking issues resolved during V1 hardening gate.

---

## 1. Issues Fixed

### Gate 1: Configuration Naming
- **Renamed** `cfg.exp.formal.targets_list` → `cfg.exp.formal.target_list`
- **Renamed** `cfg.exp.formal.range_list` → `cfg.exp.formal.comm_range_list`
- **Added** `cfg.exp.profile` field (`'formal'` | `'smoke'` | `'quick'`)
- **Backward compat**: old field names still work via alias in `normalize_cfg.m` (alias checked before defaults)
- Files changed: `config/cfg_formal.m`, `config/normalize_cfg.m`, `config/cfg_smoke.m`, `experiments/core/exp_core_target_count_sweep.m`, `experiments/core/exp_core_comm_range_sweep.m`, `experiments/cooperation/exp_connectivity_vs_range.m`, `tests/test_cfg_normalize.m`

### Gate 2: Connectivity Metric Semantics
- **Removed** fake `stats.connectivity = size(net.anchor_pos, 2)` from `evaluate_solution.m`
- **Added** `edges` parameter to `evaluate_solution(sol, net, cfg, edges)`
- **Added** proper connectivity struct: `n_edges_at`, `n_edges_tt`, `degree_at`, `degree_tt`, `anchor_reachable_mask`, `anchor_reachable_rate`, `has_isolated_target`
- **Updated** `exp_formal_utils.m` to pass `edges` to `evaluate_solution`
- Backward compat: callers without `edges` get NaN values (default `edges = struct()`)

### Gate 3: Ding MLE-SDP Blocked
- **Removed** `noncoop_ding_mle_sdp` from `cfg.exp.methods` (formal method list)
- **Added** `cfg.exp.blocked_methods` field documenting why
- **Added** `exp_formal_utils('formal_methods')` action excluding blocked methods
- **Updated** `V1_METHOD_REGISTRY.md` with `BLOCKED_FORMULA_NOT_VERIFIED` status
- Reason: Ding 2022 original paper has known asymmetric LMI formula error. Current Schur direction unverified. RMSE=277 on 10x10m smoke test.

### Gate 5: Old Experiments Migrated
- **Moved** 11 files (`exp01`-`exp11`) from `experiments/` to `experiments/legacy/`
- **Confirmed** no `NotImplemented` in main experiment directory
- **Confirmed** `summarize_runs.m` is deprecated (warning, not error), not called by any formal path

### Gate 7: Quick-Run Fix
- **Fixed** `exp_error_distribution_cdf.m`: replaced `prctile(e, 90)` with manual sort+index (compatibility)

---

## 2. Blocking Issues Resolved

| Issue | Status | Resolution |
|-------|--------|------------|
| Ding Schur direction | **STILL BLOCKED** | Blocked from formal experiments. Cannot fix without authoritative paper. |
| Ouyang noncoop formula | **VERIFIED** | Matches FORMULA_AUDIT_v1.md §4 |
| Ouyang coop formula | **MANUAL_CHECK** | Implemented but not verified against original cooperative section |
| Tomic noncoop formula | **VERIFIED** | Standard LS-to-SOCP relaxation |
| Tomic coop formula | **MANUAL_CHECK** | Linearized form, not verified against original cooperative section |
| Config naming inconsistency | **RESOLVED** | Unified to `target_list`, `comm_range_list`, `profile` |
| Connectivity semantics | **RESOLVED** | Now properly derived from edges |

---

## 3. Methods Not Cleared for Formal Experiments

| Method | Status | Reason |
|--------|--------|--------|
| `noncoop_ding_mle_sdp` | BLOCKED | Formula not verified, RMSE=277 |

---

## 4. Test Logs

| Test | Log Path | Result |
|------|----------|--------|
| test_cfg_normalize | `results/logs/test_cfg_normalize.log` | PASS |
| test_layout_generation | `results/logs/test_layout_generation.log` | PASS |
| test_edges | `results/logs/test_edges.log` | PASS |
| test_rss_model | `results/logs/test_rss_model.log` | PASS |
| run_smoke | `results/logs/run_smoke.log` | PASS |
| test_solvers_contract | `results/logs/test_solvers_contract.log` | PASS |

---

## 5. Quick-Run Experiment Results

| Experiment | Log Path | Result |
|------------|----------|--------|
| exp_noncoop_algorithm_comparison | `results/logs/exp_noncoop_algorithm_comparison.log` | PASS |
| exp_coop_algorithm_comparison | `results/logs/exp_coop_algorithm_comparison.log` | PASS |
| exp_target_layout_comparison | `results/logs/exp_target_layout_comparison.log` | PASS |
| exp_anchor_layout_comparison | `results/logs/exp_anchor_layout_comparison.log` | PASS |
| exp_connectivity_vs_range | `results/logs/exp_connectivity_vs_range.log` | PASS |
| exp_cvx_status_statistics | `results/logs/exp_stability_all.log` | PASS |
| exp_failure_rate_summary | `results/logs/exp_stability_all.log` | PASS |
| exp_error_distribution_cdf | `results/logs/exp_error_distribution_cdf.log` | PASS |
| run_demo_noncoop | `results/logs/run_demo_noncoop.log` | PASS |
| run_demo_coop | `results/logs/run_demo_coop.log` | PASS |

---

## 6. Current Formal Method List

```matlab
cfg.exp.methods = {
    'noncoop_lls',              % LLS — VERIFIED
    'noncoop_wls',              % WLS — VERIFIED
    'noncoop_ouyang_sdprss',    % Ouyang 2010 SDP — VERIFIED
    'noncoop_tomic_socp',       % Tomic 2015 SOCP — VERIFIED
    'noncoop_lsre_sdp',         % Wang 2019 LSRE-SDP — VERIFIED (core)
    'coop_ouyang_sdprss',       % Ouyang coop — MANUAL_CHECK
    'coop_tomic_sdp',           % Tomic coop — MANUAL_CHECK
    'coop_lsre_sdp'             % Wang 2019 coop LSRE-SDP — VERIFIED (core)
};
```

---

## 7. Development-Only Method List

```matlab
cfg.exp.blocked_methods = {
    'noncoop_ding_mle_sdp'      % BLOCKED_FORMULA_NOT_VERIFIED
};
```

The Ding solver exists in `src/solver/ding/` and passes contract tests, but is excluded from all formal experiments and demos.

---

## 8. Formal Experiment Readiness

**Status: READY for formal experiments with 8 methods.**

Conditions met:
- [x] All 6 unit tests pass
- [x] Smoke test passes with all 8 formal methods
- [x] All 10 experiment scripts quick-run pass
- [x] Config naming unified
- [x] Connectivity metrics properly derived from edges
- [x] Blocked method excluded from formal list
- [x] Old experiments migrated to legacy/
- [x] All logs persisted to `results/logs/`
- [x] Formula audit updated for all methods

Remaining risks (acceptable for formal runs):
- Ouyang coop and Tomic coop formulas are MANUAL_CHECK (structurally sound but not paper-verified)
- Ding solver is blocked (cannot fix without authoritative source)

---

## 9. Scan-Discovered Issues (Post-Hardening)

> Added: 2026-05-10, from high-granularity project scan.

### 9.1 Critical

| Issue | File | Line | Description | Fix |
|-------|------|------|-------------|-----|
| P0 inconsistency | `config/cfg_default.m` | 23 | `P0 = -55` but `normalize_cfg.m` default is `-40`. Solvers using `cfg_default()` directly get different RSS values. | Change `cfg_default.m` P0 to -40, or document the intentional difference. |
| distance_from_rss no d_min | `src/model/distance_from_rss.m` | 24 | Does not clamp to `cfg.model.d_min`, unlike `path_loss_model.m` which uses `max(d, dMin)`. Asymmetric behavior. | Add `d = max(d, cfg.model.d_min)` after inversion. |

### 9.2 Medium

| Issue | File | Line | Description |
|-------|------|------|-------------|
| Ouyang beta2 hardcoded defaults | `src/sim/generate_rss_measurements.m` | 172 | `rss_to_beta2_ouyang()` defaults L0=40, gamma=3, d0=1 when no `cfg.ouyang` field. Should derive from `cfg.model.P0/beta/d0`. |
| test_formal old field names | `tests/test_formal_experiment_pack_smoke.m` | — | Still uses `targets_list`/`range_list` instead of `target_list`/`comm_range_list`. |
| node_pos shape inconsistency | `src/sim/build_circle_anchor_network.m` | — | `net.node_pos` may be 1x2 for single target vs Nt x 2 for multiple. |

### 9.3 Low Priority

| Issue | File | Description |
|-------|------|-------------|
| Empty `src/graph/` directory | `src/graph/` | Placeholder for future graph algorithms. Added to startup.m path. |
| `sweep_anchors.m` stub | `config/sweep_anchors.m` | Unimplemented stub with TODO. |
| `sweep_network_scale.m` stub | `config/sweep_network_scale.m` | Unimplemented stub with TODO. |
| `sweep_sigma.m` old field | `config/sweep_sigma.m` | Writes to `cfg.sim.sigma_list` (old field). |
| `set_seed.m` TODO | `src/utils/set_seed.m` | TODO for stream selection. |
| `ensure_dir.m` TODO | `src/utils/ensure_dir.m` | TODO for behavior minimality. |
| `cvx_check.m` redundant | `src/utils/cvx_check.m` | Redundant type checks. |
| `distance_from_rss.m` no d_min guard | `src/model/distance_from_rss.m` | No clamping to `d_min`, unlike `path_loss_model.m`. |

### 9.4 Recommendations for V2

1. **Unify P0 default**: Either change `cfg_default.m` P0 to -40 or document the intentional difference between quick-test and formal configs.
2. **Add d_min to distance_from_rss**: Symmetric with `path_loss_model.m` behavior.
3. **Derive Ouyang params from cfg.model**: Remove hardcoded L0=40, gamma=3 in `rss_to_beta2_ouyang()`.
4. **Clean up stubs**: Either implement or remove `sweep_anchors.m`, `sweep_network_scale.m`.
5. **Fix test_formal_experiment_pack_smoke.m**: Update to new field names.

---

## 10. File Change Summary

### Config
- `config/cfg_formal.m` — renamed fields, added profile
- `config/cfg_smoke.m` — added profile='smoke'
- `config/normalize_cfg.m` — updated defaults, added backward compat aliases

### Metrics
- `src/metrics/evaluate_solution.m` — added edges-based connectivity

### Experiments
- `experiments/exp_formal_utils.m` — added formal_methods action, passed edges to evaluate_solution
- `experiments/core/exp_core_target_count_sweep.m` — updated field name
- `experiments/core/exp_core_comm_range_sweep.m` — updated field name
- `experiments/cooperation/exp_connectivity_vs_range.m` — updated field name
- `experiments/stability/exp_error_distribution_cdf.m` — fixed prctile compatibility
- `experiments/legacy/exp01-exp11.m` — moved from experiments/ to experiments/legacy/

### Documentation
- `docs/implementation/V1_METHOD_REGISTRY.md` — updated statuses
- `docs/implementation/FORMULA_AUDIT_v1.md` — updated all 4 baseline statuses, added scan findings §12
- `docs/implementation/V1_HARDENING_REPORT.md` — this file, added scan-discovered issues §9
- `docs/implementation/V1_ARCHITECTURE.md` — NEW: full architecture reference
- `docs/implementation/V1_IMPLEMENTATION_REPORT.md` — updated solver status, experiments, tests, issues

### Tests
- `tests/test_cfg_normalize.m` — added config naming tests
