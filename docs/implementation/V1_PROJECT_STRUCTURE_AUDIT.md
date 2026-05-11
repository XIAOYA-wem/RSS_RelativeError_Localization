# V1 Project Structure / Entry Point Audit

> Generated: 2026-05-10
> Purpose: Determine whether V1 has converged into a clean, unambiguous run system, or remains a hybrid of old and new code.
> Scope: Structure audit and path checks only. No code changes. No formal experiments run.

---

## 1. Top-Level Entry Points

| File | Current Role | V1 Recommended? | Legacy? | Wrapper? | Action Needed |
|---|---|---|---|---|---|
| `startup.m` | Adds all MATLAB paths + ensures results/ subdirs | **YES** | No | No | KEEP_CANONICAL (already updated with V1 paths) |
| `run_smoke.m` | V1 smoke test: cfg_smoke → normalize_cfg → full 9-method pipeline | **YES** | No | No | KEEP_CANONICAL |
| `run_mc.m` | Calls `run_montecarlo` (old noncoop-LS-only pipeline) | No | **YES** | Yes (→ run_montecarlo) | MOVE_TO_LEGACY or DEPRECATE_WITH_WARNING |
| `times.m` | Calls `run_formal_experiment_pack(cfg)` with old cfg_default | No | Partial | Yes (→ run_formal_experiment_pack) | DEPRECATE_WITH_WARNING (cfg_default uses 15x15, P0=-55, beta=2) |
| `test_env.m` | Prints MATLAB version, rand test | No | No | No | KEEP_CANONICAL (add CVX check per LEGACY_AUDIT) |
| `run_demo_noncoop.m` | V1 demo: cfg_smoke → 5 noncoop methods → topology plot | **YES** | No | No | KEEP_CANONICAL |
| `run_demo_coop.m` | V1 demo: cfg_smoke → 3 coop methods → summary | **YES** | No | No | KEEP_CANONICAL |
| `plot_all.m` | Calls `plot_all_figures` | No | Partial | Yes (→ plot_all_figures) | DEPRECATE_WITH_WARNING |

### Answers

1. **Smoke test**: Run `run_smoke.m` — uses V1 pipeline (cfg_smoke, normalize_cfg, all 9 methods via exp_formal_utils).
2. **Demo**: Run `run_demo_noncoop.m` or `run_demo_coop.m` — V1 demos with cfg_smoke and topology plots.
3. **Quick experiment**: Run `experiments/run_formal_experiment_pack(cfg)` with `cfg = cfg_formal(); cfg.exp.n_mc = 1;` — or use `times.m` after fixing its cfg.
4. **Formal experiment**: Run `experiments/run_formal_experiment_pack(cfg)` with `cfg = cfg_formal()`.
5. **Should NOT be recommended**: `run_mc.m` (old noncoop-LS-only), `times.m` (wrong cfg defaults), `plot_all.m` (old plotting path).

---

## 2. Formal Experiment Entry Point

### 2.1 `experiments/run_formal_experiment_pack.m` — V1 Recommended Entry

**Call chain:**
```
run_formal_experiment_pack(cfg)
  → cfg_formal() + normalize_cfg(cfg)
  → exp_core_sigma_sweep(cfg)
  → exp_core_anchor_count_sweep(cfg)
  → exp_core_target_count_sweep(cfg)
  → exp_core_comm_range_sweep(cfg)
```

Each core experiment internally calls:
```
generate_network(cfg) → build_edges(net, cfg) → generate_rss_measurements(net, edges, cfg)
  → exp_formal_utils('run_methods', net, meas, edges, cfg, methods)
    → dispatch_solver() → {solve_noncoop_lls, solve_noncoop_wls, solve_noncoop_ouyang_sdprss,
                            solve_noncoop_tomic_socp, solve_noncoop_lsre_sdp,
                            solve_coop_ouyang_sdprss, solve_coop_tomic_sdp, solve_coop_lsre_sdp}
```

**Verified: No call to any legacy experiment (exp01-exp11).**

### 2.2 `experiments/run_montecarlo.m` — Old Logic

**Call chain:**
```
run_montecarlo(cfg)
  → cfg_default()                          ← old 15x15, P0=-55, beta=2
  → generate_rss_measurements(net, cfg)    ← 2-arg old signature (internally calls build_edges)
  → solve_noncoop_ls(net, meas, cfg)       ← old wrapper → solve_noncoop_lls
  → evaluate_solution(sol, net, cfg)       ← old 3-arg signature
```

Only runs `noncoop_ls`. Does NOT use V1 methods, V1 edges struct, or V1 config.

### 2.3 `run_mc.m` — Old Wrapper

Calls `startup; run_montecarlo;` — inherits all old-logic problems from `run_montecarlo.m`.

### 2.4 `times.m` — Partially Old

```matlab
cfg = cfg_default();          ← 15x15, P0=-55, beta=2
cfg.exp.formal.n_mc = 1;
pack = run_formal_experiment_pack(cfg);   ← calls V1 pack, but with old cfg
```

The `run_formal_experiment_pack` will pass through `normalize_cfg`, which will map `cfg.sim.side=15` to `cfg.area=[0 15; 0 15]`. So this runs the V1 experiment pack on a 15x15 area with old model parameters — NOT representative of formal experiments.

### Answers

1. **V1 formal experiment entry**: `experiments/run_formal_experiment_pack.m` — calls all 4 core sweeps with 9 methods.
2. **`run_montecarlo.m`**: Yes, old logic. Only runs noncoop_ls with old cfg and old API.
3. **`run_mc.m`**: Yes, calls old `run_montecarlo`.
4. **`times.m`**: Has V1 call chain but uses `cfg_default()` (15x15, P0=-55, beta=2). Misleading as a "quick formal" entry.
5. **No V1 entry calls exp01-exp11**: Verified via grep. All legacy experiments only referenced from `experiments/legacy/` and docs.

---

## 3. Legacy Experiment Isolation

### 3.1 exp01-exp11 Location

**All 11 legacy experiments are in `experiments/legacy/`:**

```
experiments/legacy/exp01_noncoop_sigma.m
experiments/legacy/exp02_noncoop_anchors.m
experiments/legacy/exp03_coop_sigma.m
experiments/legacy/exp04_coop_density.m
experiments/legacy/exp05_ouyang2010_noncoop_sdp_single_scene.m
experiments/legacy/exp06_ouyang2010_fig2_sigma.m
experiments/legacy/exp07_ouyang2010_fig3_anchors.m
experiments/legacy/exp08_formal_sigma_sweep.m
experiments/legacy/exp09_formal_targets_sweep.m
experiments/legacy/exp10_formal_comm_range_sweep.m
experiments/legacy/exp11_formal_anchor_deployment_sweep.m
```

**No legacy experiments remain in `experiments/` root.** The root only contains:
- `run_formal_experiment_pack.m` (V1)
- `run_montecarlo.m` (old, but not exp01-11)
- `exp_formal_utils.m` (V1)

### 3.2 V1 Does Not Call Legacy

Grep confirmed: the string patterns `exp01` through `exp11` appear only in:
- `experiments/legacy/` files themselves
- `experiments/legacy/README.md`
- Documentation files

No V1 experiment (`experiments/core/`, `experiments/algorithms/`, etc.) references any legacy experiment.

### 3.3 `experiments/legacy/README.md` — Exists and Documents

The README clearly states:
- "These experiments predate the V1 refactoring."
- "preserved for reference but should not be used for new results."
- Maps each legacy experiment to its V1 replacement.

### 3.4 Path Risk

**However**, `startup.m` line 31 adds `experiments/legacy/` to the MATLAB path:
```matlab
addpath(fullfile(rootDir, 'experiments', 'legacy'));
```

This means legacy experiments are callable by name. If someone runs `exp01_noncoop_sigma` from the MATLAB command window, it will execute. This is a soft risk (no V1 code calls them), but not a hard isolation.

### Answers

1. **All exp01-11 moved to `experiments/legacy/`**: YES.
2. **V1 experiments do not call legacy**: YES, verified by grep.
3. **No legacy scripts in `experiments/` root**: CORRECT.
4. **Legacy README exists**: YES, clearly marks old experiments as non-V1 and maps to replacements.

---

## 4. MATLAB Path and Same-Name Function Shadowing

### 4.1 `startup.m` Path Order

```
addpath: config/, src/, src/sim/, src/model/, src/solver/, src/solver/baseline/,
         src/solver/sdprss/, src/solver/tomic/, src/solver/ding/, src/solver/lsre/,
         src/graph/, src/metrics/, src/io/, src/utils/, src/plotting/,
         experiments/, experiments/core/, experiments/deployment/, experiments/algorithms/,
         experiments/cooperation/, experiments/stability/, experiments/demo/,
         experiments/legacy/,
         plotting/,    ← ROOT plotting (old)
         tests/,
         cvx/cvx/
```

### 4.2 Same-Name Conflict: `plot_topology.m`

| Location | Signature | Default cfg | Line count |
|---|---|---|---|
| `src/plotting/plot_topology.m` | `plot_topology(net, cfg, sol)` | `cfg_formal()` | V1 |
| `plotting/plot_topology.m` | `plot_topology(net, cfg, sol)` | `cfg_default()` | Old |

**MATLAB resolution**: `src/plotting/` is added before `plotting/` (line 21 vs line 34), so `src/plotting/plot_topology.m` wins.

**But**: `plotting/plot_topology.m` calls `cfg_default()` (15x15, P0=-55, beta=2) if no cfg passed. If someone explicitly calls `plot_topology(net)` without cfg, they get the old version's defaults — but MATLAB will resolve to the `src/plotting/` version which calls `cfg_formal()`. The old file is shadowed and unreachable.

### 4.3 Same-Name Conflict: `plot_cdf_comparison.m`

| Location | Signature | Purpose |
|---|---|---|
| `src/plotting/plot_cdf_comparison.m` | `plot_cdf_comparison(errCell, methodLabels, cfg)` | V1: multi-method CDF |
| `plotting/plot_cdf_comparison.m` | `plot_cdf_comparison(stats, cfg)` | Old: single stats struct |

**Different signatures!** MATLAB resolves to `src/plotting/` version. If old code calls `plot_cdf_comparison(stats, cfg)` expecting the old 2-arg form, it will hit the V1 version and pass `stats` as `errCell` — **silent type mismatch or error**.

### 4.4 No Conflict: `plot_rmse_curve.m`

Only exists in `src/plotting/`. No shadowing.

### 4.5 No Conflict: `plot_all_figures.m`

Only exists in `plotting/` (root). No `src/plotting/` version. Not shadowed.

### Answers

1. **`startup.m` adds**: config, src/*, src/solver/*, src/plotting, experiments/*, experiments/legacy, plotting (root), tests, cvx.
2. **Both `src/plotting/` and `plotting/` on path**: YES.
3. **MATLAB priority**: `src/plotting/` wins (added first, line 21 vs line 34).
4. **Shadowing risk**:
   - `plot_topology.m`: Old version is shadowed (unreachable). Low risk.
   - `plot_cdf_comparison.m`: Old version is shadowed but has **different signature**. If old code calls with `(stats, cfg)`, it will fail or produce wrong results when routed to the V1 version expecting `(errCell, methodLabels, cfg)`. **Medium risk.**
   - `plot_rmse_curve.m`: Only in `src/plotting/`. No conflict.
   - `plot_all_figures.m`: Only in `plotting/`. No conflict.

---

## 5. Solver Old/New Mixing

### 5.1 Old Solver Files in `src/solver/`

| File | Role | Calls |
|---|---|---|
| `src/solver/solve_noncoop_ls.m` | **Wrapper** → `solve_noncoop_lls` | `sol = solve_noncoop_lls(net, meas, cfg)` |
| `src/solver/solve_noncoop_sdp.m` | **Wrapper** → `solve_noncoop_ouyang_sdprss` | `solFull = solve_noncoop_ouyang_sdprss(net, meas, cfg)` |

Both are thin wrappers. They delegate to the new V1 implementations.

### 5.2 Who Calls Old Solver Names?

| Old Name | Called By |
|---|---|
| `solve_noncoop_ls` | `experiments/run_montecarlo.m` (line 84), `tests/test_noncoop_solver.m` (line 16), legacy experiments |
| `solve_noncoop_sdp` | Legacy experiments only (`exp05`, `exp06`, `exp07`) |

`run_montecarlo.m` and `test_noncoop_solver.m` still call the old name `solve_noncoop_ls`.

### 5.3 V1 Method → Solver File Mapping

| Method ID | Solver File | Status |
|---|---|---|
| `noncoop_lls` | `src/solver/baseline/solve_noncoop_lls.m` | OK |
| `noncoop_wls` | `src/solver/baseline/solve_noncoop_wls.m` | OK |
| `noncoop_ouyang_sdprss` | `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` | VERIFIED |
| `noncoop_tomic_socp` | `src/solver/tomic/solve_noncoop_tomic_socp.m` | VERIFIED |
| `noncoop_ding_mle_sdp` | `src/solver/ding/solve_noncoop_ding_mle_sdp.m` | **BLOCKED** (formula unverified) |
| `noncoop_lsre_sdp` | `src/solver/lsre/solve_noncoop_lsre_sdp.m` | OK |
| `coop_ouyang_sdprss` | `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | MANUAL_CHECK |
| `coop_tomic_sdp` | `src/solver/tomic/solve_coop_tomic_sdp.m` | MANUAL_CHECK |
| `coop_lsre_sdp` | `src/solver/lsre/solve_coop_lsre_sdp.m` | OK |

### 5.4 Duplicate Implementations?

- `solve_noncoop_ls.m` → wrapper → `solve_noncoop_lls.m`: **Not a duplicate**, just a wrapper.
- `solve_noncoop_sdp.m` → wrapper → `solve_noncoop_ouyang_sdprss.m`: **Not a duplicate**, just a wrapper.
- No algorithm has two independent implementations.

### Answers

1. **`solve_noncoop_ls.m` called by V1 experiments?**: NO. Only called by `run_montecarlo.m` (old) and `test_noncoop_solver.m`.
2. **`solve_noncoop_sdp.m` called by V1 experiments?**: NO. Only called by legacy experiments.
3. **They are wrappers**, not independent implementations.
4. **V1 method registry**: 9 methods mapped to 9 files in `src/solver/{baseline,sdprss,tomic,ding,lsre}/`.
5. **No duplicate implementations**: Each algorithm has exactly one implementation file (old names are wrappers).

---

## 6. Config Old/New Mixing

### 6.1 Config File Roles

| File | Role | V1 Config? | Used By |
|---|---|---|---|
| `cfg_default.m` | Lightweight defaults: 15x15, P0=-55, beta=2 | **Old** (has backward-compat aliases) | `run_montecarlo.m`, `times.m`, `test_noncoop_solver.m`, `test_coop_solver.m` |
| `cfg_formal.m` | Paper-grade: 100x100, P0=-40, beta=4, 9 methods | **V1 canonical** | `run_formal_experiment_pack.m`, core experiments, `run_smoke.m` (via cfg_smoke) |
| `cfg_smoke.m` | Small fast: 10x10, 4 anchors, 3 targets | **V1** | `run_smoke.m`, demos, V1 tests |
| `cfg_demo.m` | 100x100 small-scale, visual | **V1** | `run_demo_*.m` (indirectly via cfg_smoke) |
| `normalize_cfg.m` | Validates + fills defaults, backward-compat mapping | **V1 infrastructure** | All V1 functions |
| `sweep_sigma.m` | Sets `cfg.sim.sigma_list = [1:6]` | **Old** | Not called by any V1 code |
| `sweep_anchors.m` | Placeholder (empty) | **Old** | Not called by anything |
| `sweep_network_scale.m` | Placeholder (empty) | **Old** | Not called by anything |

### 6.2 Config Call Chain for V1 Formal Experiments

```
cfg_formal()
  → cfg.area = [0 100; 0 100], P0=-40, beta=4, 8 methods, n_mc=30
  → cfg.sim.* = backward-compat aliases
normalize_cfg(cfg)
  → validates all V1 fields
  → fills missing defaults
  → syncs cfg.sim.* aliases
exp_core_*_sweep(cfg)
  → reads cfg.exp.formal.sigma_list / anchor_list / target_list / comm_range_list
```

### 6.3 `cfg_default.m` Still Used by Old Code

`run_montecarlo.m` line 15: `cfg = cfg_default();` — gets 15x15, P0=-55, beta=2.
`times.m` line 2: `cfg = cfg_default();` — same problem.
`test_noncoop_solver.m` line 9: `cfg = cfg_default();` — old config for test.
`test_coop_solver.m` line 9: `cfg = cfg_default();` — old config for test.

### Answers

1. **V1 recommended user config**: `cfg_formal.m` for experiments, `cfg_smoke.m` for testing.
2. **`cfg_default.m` status**: Old defaults (15x15, P0=-55, beta=2) with backward-compat V1 aliases. Still called by old code (`run_montecarlo`, `times`, old tests). Not called by V1 core experiments.
3. **`sweep_sigma/anchors/network_scale.m`**: No longer necessary. V1 uses `cfg.exp.formal.sigma_list` etc. directly. `sweep_anchors` and `sweep_network_scale` are empty placeholders.
4. **`cfg_formal.m` 100x100**: YES. Contains all V1 fields with comments. User-modifiable.
5. **Old config fields in formal experiments**: No. V1 core experiments read from `cfg.exp.formal.*` and `cfg.model.*`, not `cfg.sim.*`. The `cfg.sim.*` fields exist only as backward-compat aliases in `normalize_cfg`.

---

## 7. Results Isolation

### 7.1 Current `results/` Structure

```
results/
├── *.mat, *.png, *.csv, *.md     ← 90+ files from 2026-04-12 to 2026-04-16 (OLD)
├── formal_experiment_pack_summary.md  ← OLD
├── baseline_stage_summary.md          ← OLD
├── ouyang2010_core_summary.md         ← OLD
├── teacher_report_pack/               ← OLD
├── logs/                              ← OLD
├── raw/                               ← V1 (8 files from 2026-05-10)
├── tables/                            ← V1 (9 files from 2026-05-10)
├── figures/                           ← V1 (empty)
└── reports/                           ← V1 (empty)
```

### 7.2 Old vs New Results

**Old results** (2026-04-12 to 2026-04-16):
- 90+ files directly in `results/` root
- Includes `formal_exp1_sigma`, `formal_exp2_targets`, `formal_exp3_comm_range`, `formal_exp4_anchor_deployment` — multiple timestamped versions
- `teacher_report_pack/` — old deliverable
- `baseline_stage_summary.md`, `ouyang2010_core_summary.md` — old stage reports

**New V1 results** (2026-05-10):
- `results/raw/` — 8 .mat files (formal_exp1, algorithm_noncoop, algorithm_coop, deployment_*, cooperation_*, stability_*)
- `results/tables/` — 9 .csv files
- `results/figures/` — empty
- `results/reports/` — empty

### 7.3 `results/legacy_pre_v1/` — Does NOT Exist

The V1 prompt (CODEX_IMPLEMENTATION_PROMPT_v1.md §5A.11) required creating `results/legacy_pre_v1/` and moving old results there. This has **not been done**.

### 7.4 Results Write Path

V1 core experiments save to:
```matlab
resultsDir = fullfile(cfg.io.results_dir, 'raw');   % results/raw/
tablesDir = fullfile(cfg.io.results_dir, 'tables');  % results/tables/
```

Old `run_montecarlo` saves to:
```matlab
save_results(stats, run_id, cfg);  % saves to results/ root
```

### Answers

1. **V1 new results directories**: `results/raw/`, `results/tables/`, `results/figures/`, `results/reports/`.
2. **Old results**: 90+ files in `results/` root from 2026-04-12 to 2026-04-16. Plus `teacher_report_pack/`, `logs/`, old summaries.
3. **`teacher_report_pack`**: Yes, old deliverable. Contains old-format results.
4. **Old results isolated?**: **NO.** Old results sit in `results/` root alongside the new subdirectories. No `legacy_pre_v1/` directory created.
5. **Formal experiments write to**: `results/raw/` and `results/tables/` (V1 structured path).
6. **Quick/smoke results polluting formal?**: Low risk. V1 experiments always write to `results/raw/` with timestamps. But old `run_montecarlo` writes to `results/` root, which could cause confusion.

---

## 8. Tests Old/New Mixing

### 8.1 Test File Classification

| File | Uses V1 API? | Uses Old API? | Status |
|---|---|---|---|
| `test_smoke.m` | cfg_smoke, normalize_cfg, build_edges, 3-arg generate_rss | — | **V1** |
| `test_cfg_normalize.m` | normalize_cfg, cfg_formal, cfg_default | — | **V1** |
| `test_layout_generation.m` | cfg_formal, normalize_cfg, generate_anchor/target_positions | — | **V1** |
| `test_edges.m` | cfg_smoke, normalize_cfg, build_edges | — | **V1** |
| `test_rss_model.m` | cfg_formal, normalize_cfg | — | **V1** |
| `test_solvers_contract.m` | cfg_smoke, normalize_cfg, 3-arg generate_rss, exp_formal_utils | — | **V1** |
| `test_formal_experiment_pack_smoke.m` | cfg_smoke, normalize_cfg, exp_core_*_sweep | — | **V1** |
| `test_noncoop_solver.m` | — | cfg_default, 2-arg generate_rss, solve_noncoop_ls, solve_noncoop_lsre_sdp (old name) | **MIXED** |
| `test_coop_solver.m` | — | cfg_default, 2-arg generate_rss, solve_coop_lsre_sdp (old name) | **MIXED** |

### 8.2 `run_smoke.m` Test Coverage

`run_smoke.m` itself is a V1 pipeline test (not a test runner). It:
- Uses `cfg_smoke()` → `normalize_cfg()`
- Runs `generate_network` → `build_edges` → `generate_rss_measurements(net, edges, cfg)`
- Runs all 9 methods via `exp_formal_utils('run_methods', ...)`
- Prints per-method RMSE, valid count, runtime, status

It does NOT call `test_smoke.m`, `test_noncoop_solver.m`, etc. Those are separate test functions.

### 8.3 Old Test Issues

`test_noncoop_solver.m`:
- Line 9: `cfg = cfg_default()` — 15x15, P0=-55, beta=2
- Line 13: `generate_rss_measurements(net, cfg)` — 2-arg old signature
- Line 16: `solve_noncoop_ls(net, meas, cfg)` — old wrapper name
- Line 29: `solve_noncoop_lsre_sdp(net, meas, cfg)` — calls `src/solver/lsre/solve_noncoop_lsre_sdp.m` directly (OK, this is the V1 file)

`test_coop_solver.m`:
- Line 9: `cfg = cfg_default()` — 15x15, P0=-55, beta=2
- Line 13: `generate_rss_measurements(net, cfg)` — 2-arg old signature
- Line 17: `solve_coop_lsre_sdp(net, meas, cfg)` — calls `src/solver/lsre/solve_coop_lsre_sdp.m` directly (OK)

### Answers

1. **V1 recommended tests**: `test_smoke`, `test_cfg_normalize`, `test_layout_generation`, `test_edges`, `test_rss_model`, `test_solvers_contract`, `test_formal_experiment_pack_smoke`.
2. **Old/mixed tests**: `test_noncoop_solver`, `test_coop_solver` — use old cfg_default, old 2-arg generate_rss, old solver names.
3. **Old tests still runnable?**: Yes, they still work because old wrappers and backward-compat signatures exist. But they test with old parameters (15x15, P0=-55).
4. **`run_smoke.m` calls which tests?**: None. It's a standalone pipeline smoke test, not a test runner.
5. **Coverage gap**: V1 tests (`test_solvers_contract`) cover all 9 methods via `exp_formal_utils`. Old tests (`test_noncoop_solver`, `test_coop_solver`) only cover `noncoop_ls`/`noncoop_lsre_sdp`/`coop_lsre_sdp` with old config. The V1 tests are a superset.

---

## 9. File Processing Recommendations

| Category | Current Problem | Recommended Action |
|---|---|---|
| `run_mc.m` | Calls old `run_montecarlo` (noncoop-LS-only, old cfg) | **MOVE_TO_LEGACY** or **DEPRECATE_WITH_WARNING** |
| `times.m` | Uses `cfg_default()` (15x15, P0=-55) then calls V1 pack — misleading | **DEPRECATE_WITH_WARNING** — fix cfg to cfg_formal or move to legacy |
| `plot_all.m` | Calls old `plot_all_figures` from `plotting/` | **DEPRECATE_WITH_WARNING** |
| `experiments/run_montecarlo.m` | Old noncoop-LS-only pipeline, old API | **MOVE_TO_LEGACY** |
| `experiments/legacy/` | All exp01-11, properly documented | **KEEP_CANONICAL** (already isolated) |
| `plotting/` (root dir) | Old plotting scripts, shadowed by `src/plotting/` | **MOVE_TO_LEGACY** — move entire dir to `plotting_legacy/` or `experiments/legacy/plotting/` |
| `src/plotting/` | V1 plotting functions | **KEEP_CANONICAL** |
| `src/solver/solve_noncoop_ls.m` | Wrapper → solve_noncoop_lls | **KEEP_WRAPPER** — thin wrapper, no harm |
| `src/solver/solve_noncoop_sdp.m` | Wrapper → solve_noncoop_ouyang_sdprss | **KEEP_WRAPPER** — thin wrapper, no harm |
| `config/sweep_sigma.m` | Old sweep config, not used by V1 | **MOVE_TO_LEGACY** |
| `config/sweep_anchors.m` | Empty placeholder | **DELETE_AFTER_CONFIRMATION** |
| `config/sweep_network_scale.m` | Empty placeholder | **DELETE_AFTER_CONFIRMATION** |
| `cfg_default.m` | Old defaults (15x15, P0=-55), still called by old code | **KEEP_WRAPPER** — add deprecation warning, recommend cfg_formal |
| `test_noncoop_solver.m` | Uses old cfg_default, old 2-arg generate_rss, old solver name | **RENAME** to `test_noncoop_solver_legacy.m` or update to V1 API |
| `test_coop_solver.m` | Uses old cfg_default, old 2-arg generate_rss | **RENAME** to `test_coop_solver_legacy.m` or update to V1 API |
| `results/*.mat/csv/png/md` (root) | 90+ old files from 2026-04, not isolated | **MOVE_TO_LEGACY** — create `results/legacy_pre_v1/` and move all old files |
| `results/teacher_report_pack/` | Old deliverable | **MOVE_TO_LEGACY** (into `results/legacy_pre_v1/`) |
| `results/logs/` | Old logs | **MOVE_TO_LEGACY** |
| `src/graph/` | Empty directory | **KEEP_CANONICAL** — V1 defines it in path, future expansion point |
| `experiments/demo/` | Empty directory | **KEEP_CANONICAL** — demos are at root level (run_demo_*.m) |

---

## 10. Structural Risk Assessment

### 10.1 Does V1 have a unique recommended run path?

**YES, but with caveats.** The V1 run path is clear:

```
startup.m
  → run_smoke.m (smoke test)
  → run_demo_noncoop.m / run_demo_coop.m (demo)
  → experiments/run_formal_experiment_pack(cfg_formal()) (formal experiments)
```

**Caveat**: Old entry points (`run_mc.m`, `times.m`, `plot_all.m`) still exist and look official. A new user could easily run `run_mc` thinking it's the MC entry and get old noncoop-LS-only results with wrong parameters.

### 10.2 Can formal experiments be polluted by old code?

**LOW RISK for the V1 formal path.** `run_formal_experiment_pack` → `exp_core_*_sweep` → `exp_formal_utils('run_methods')` → dispatch to new solver files. No call chain reaches legacy code.

**MEDIUM RISK for the project overall.** If someone runs `times.m` or manually calls `run_montecarlo`, they get old-logic results. If those results end up in `results/` root alongside V1 results, confusion is possible.

### 10.3 MATLAB path shadowing risk?

**LOW-MEDIUM RISK.**
- `src/plotting/plot_topology.m` shadows `plotting/plot_topology.m` — old version unreachable (safe).
- `src/plotting/plot_cdf_comparison.m` shadows `plotting/plot_cdf_comparison.m` — **different signatures**. Old callers passing `(stats, cfg)` will hit the V1 version expecting `(errCell, methodLabels, cfg)` — will error or produce wrong results.
- `experiments/legacy/` on path — legacy experiment names are callable but not called by V1 code.

### 10.4 Can old results be mistaken for V1 results?

**YES.** The `results/` root contains 90+ files from 2026-04-12 to 2026-04-16 with names like `formal_exp1_sigma_s7.mat`. The V1 results are in `results/raw/` and `results/tables/`. Without clear labeling, someone could load an old `formal_exp1_sigma_s7.mat` from the root thinking it's current.

The `results/legacy_pre_v1/` directory (required by V1 prompt §5A.11) has **not been created**.

### 10.5 Should structure convergence happen before formal experiments?

**YES.** The following structural issues should be resolved before running formal experiments for thesis results:

1. **Old results not isolated**: 90+ files in `results/` root need to move to `results/legacy_pre_v1/`.
2. **Old entry points still visible**: `run_mc.m`, `times.m`, `plot_all.m` should be deprecated or moved.
3. **Old `plotting/` directory shadows `src/plotting/`**: Signature mismatch on `plot_cdf_comparison` is a latent bug.
4. **Old tests use wrong config**: `test_noncoop_solver.m` and `test_coop_solver.m` use `cfg_default` (15x15, P0=-55).
5. **Sweep config files are dead code**: `sweep_sigma.m`, `sweep_anchors.m`, `sweep_network_scale.m` serve no purpose.
6. **`run_montecarlo.m` is misleading**: Looks like a V1 MC entry but is old noncoop-LS-only.

None of these issues block V1 experiments from running correctly (the V1 call chain is clean), but they create confusion and potential for user error.

---

## Summary

| Question | Answer |
|---|---|
| Does V1 have a unique recommended run path? | **YES** — `run_smoke` → demos → `run_formal_experiment_pack(cfg_formal())`. But old entry points still exist and look official. |
| Can formal experiments be polluted by old code? | **LOW** — V1 call chain is clean. Old code not reachable from V1 experiments. |
| Is there MATLAB path shadowing? | **YES** — `plot_cdf_comparison.m` has different signatures in `src/plotting/` vs `plotting/`. Old callers will fail silently. |
| Can old results be mistaken for V1 results? | **YES** — 90+ old files in `results/` root. `legacy_pre_v1/` not created. |
| Should structure convergence happen first? | **YES** — 6 structural issues identified above should be resolved before running formal experiments for thesis results. |
