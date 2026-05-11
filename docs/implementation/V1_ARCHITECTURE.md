# V1 Architecture Reference

> Generated: 2026-05-10
> Purpose: Complete architecture reference for future development. Documents module structure, data contracts, config system, dependency graph, and known issues.

---

## 1. Module Structure

```
RSS_RelativeError_Localization/
├── config/                     # Configuration system
│   ├── cfg_formal.m           # Paper-grade config (100x100m, 30 MC)
│   ├── cfg_smoke.m            # Quick validation config (10x10m, 1 MC)
│   ├── cfg_default.m          # Lightweight defaults (15x15m)
│   └── normalize_cfg.m        # Validation + defaults + backward compat
├── src/
│   ├── sim/                   # Simulation pipeline
│   │   ├── generate_network.m           # Orchestrator: positions → net
│   │   ├── generate_anchor_positions.m  # 5 anchor layouts
│   │   ├── generate_target_positions.m  # 4 target layouts
│   │   ├── build_edges.m               # AT/TT edge construction + connectivity
│   │   └── generate_rss_measurements.m  # RSS generation + distance inversion
│   ├── model/                 # RSS path loss model
│   │   ├── path_loss_model.m            # Noiseless: P0 - 10*beta*log10(d/d0)
│   │   ├── rss_from_distance.m          # Forward: noiseless + Gaussian noise
│   │   └── distance_from_rss.m          # Inverse: d0 * 10^((P0-rss)/(10*beta))
│   ├── solver/                # Localization algorithms
│   │   ├── baseline/          # LLS, WLS (closed-form)
│   │   ├── sdprss/            # Ouyang 2010 SDP-RSS
│   │   ├── tomic/             # Tomic 2015 SOCP/SDP
│   │   ├── ding/              # Ding 2022 MLE-SDP (BLOCKED)
│   │   └── lsre/              # Wang 2019 LSRE-SDP (core)
│   ├── metrics/               # Evaluation metrics
│   │   ├── evaluate_solution.m           # Full stats contract
│   │   ├── calc_rmse.m                   # RMSE with valid/fail counts
│   │   └── summarize_runs.m              # DEPRECATED (warning only)
│   ├── graph/                 # Empty placeholder (future graph algorithms)
│   ├── io/                    # File I/O utilities
│   ├── utils/                 # General utilities
│   │   ├── ensure_dir.m                 # mkdir -p equivalent
│   │   ├── set_seed.m                   # RNG seed setting
│   │   └── cvx_check.m                  # CVX availability check
│   └── plotting/              # Visualization
│       ├── plot_rmse_curve.m             # RMSE vs sweep variable
│       ├── plot_failure_rate_curve.m     # Failure rate vs sweep variable
│       ├── plot_runtime_curve.m          # Runtime vs sweep variable
│       ├── plot_topology.m              # Network topology visualization
│       ├── plot_connectivity_curve.m    # Failure rate vs sweep (alias)
│       ├── plot_cdf_comparison.m        # Multi-method CDF comparison
│       └── save_figure.m               # Figure export utility
├── experiments/               # Experiment scripts
│   ├── exp_formal_utils.m    # Shared utilities (dispatch, labels, tables)
│   ├── core/                  # 4 core parameter sweeps
│   ├── deployment/            # Layout comparison experiments
│   ├── algorithms/            # Algorithm head-to-head comparisons
│   ├── cooperation/           # Connectivity vs range experiments
│   ├── stability/             # CVX status and failure analysis
│   ├── demo/                  # Single-scene demos
│   └── legacy/                # Old experiments (exp01-exp11)
├── tests/                     # Unit tests
├── results/                   # Output directory
│   ├── raw/                   # .mat raw results
│   ├── tables/                # .csv summary tables
│   ├── figures/               # .fig/.png plots
│   ├── reports/               # Text reports
│   └── logs/                  # Test and experiment logs
├── plotting/                  # Legacy plotting (backward compat)
├── cvx/                       # CVX toolbox (not in git)
├── startup.m                  # MATLAB path initialization
├── run_smoke.m                # Quick smoke test
├── run_mc.m                   # Monte Carlo runner
└── plot_all.m                 # Plot all results
```

---

## 2. Data Contracts

### 2.1 `net` struct (Network)

Produced by: `generate_network(cfg)`

| Field | Type | Shape | Description |
|-------|------|-------|-------------|
| `anchor_pos` | double | 2 x Na | Anchor positions |
| `target_pos_true` | double | 2 x Nt | True target positions |
| `n_anchors` | int | scalar | Number of anchors |
| `n_targets` | int | scalar | Number of targets |
| `area` | double | 2x2 | Area bounds [xmin xmax; ymin ymax] |
| `anchor_layout` | char | string | Layout type used |
| `target_layout` | char | string | Layout type used |

### 2.2 `edges` struct (Graph)

Produced by: `build_edges(net, cfg)`

| Field | Type | Shape | Description |
|-------|------|-------|-------------|
| `at` | int | E_at x 2 | AT edges: [target_id, anchor_id] |
| `tt` | int | E_tt x 2 | TT edges: [target_i, target_j], i < j |
| `n_at` | int | scalar | Number of AT edges |
| `n_tt` | int | scalar | Number of TT edges |
| `mode` | char | string | Graph mode: 'range' or 'full' |
| `comm_range_at` | double | scalar | AT communication range |
| `comm_range_tt` | double | scalar | TT communication range |
| `connectivity` | struct | — | Connectivity statistics (see below) |

`edges.connectivity` subfields:
- `deg_at` — AT degree per target (1 x Nt)
- `deg_tt` — TT degree per target (1 x Nt)
- `deg_total` — Total degree per target (1 x Nt)
- `isolated_target_mask` — Targets with degree 0 (1 x Nt logical)
- `has_isolated_target` — Any isolated target? (scalar logical)
- `anchor_reachable` — Targets reachable from anchors via BFS (1 x Nt logical)
- `all_anchor_reachable` — All targets reachable? (scalar logical)
- `at_edge_count`, `tt_edge_count` — Edge counts (scalar int)

### 2.3 `meas` struct (Measurements)

Produced by: `generate_rss_measurements(net, edges, cfg)`

| Field | Type | Shape | Description |
|-------|------|-------|-------------|
| `rss_at` | double | Nt x Na | AT RSS matrix (full, for noncoop) |
| `rss_tt` | double | Nt x Nt | TT RSS matrix (NaN where no edge) |
| `d_tilde_at` | double | Nt x Na | AT estimated distances |
| `d_tilde_tt` | double | Nt x Nt | TT estimated distances (NaN where no edge) |
| `rss_at_vec` | double | E_at x 1 | AT RSS per edge (for coop) |
| `rss_tt_vec` | double | E_tt x 1 | TT RSS per edge (for coop) |
| `d_tilde_at_vec` | double | E_at x 1 | AT d_tilde per edge |
| `d_tilde_tt_vec` | double | E_tt x 1 | TT d_tilde per edge |
| `d_true_at_vec` | double | E_at x 1 | AT true distance per edge |
| `d_true_tt_vec` | double | E_tt x 1 | TT true distance per edge |
| `noise_at` | double | Nt x Na | AT noise (rss - rss_mean) |
| `noise_tt` | double | Nt x Nt | TT noise |
| `beta2_ouyang` | double | Nt x Na | Ouyang beta2 = d_tilde^2 transform |
| `edge_at_idx` | int | E_at x 2 | Edge indices (same as edges.at) |
| `edge_tt_idx` | int | E_tt x 2 | Edge indices (same as edges.tt) |
| `isolated_target_mask` | logical | 1 x Nt | From edges.connectivity |
| `has_isolated_target` | logical | scalar | From edges.connectivity |

### 2.4 `sol` struct (Solution)

Produced by: each solver function `solve_*(net, meas, cfg)`

| Field | Type | Shape | Description |
|-------|------|-------|-------------|
| `method` | char | string | Method identifier |
| `target_pos_est` | double | 2 x Nt | Estimated target positions |
| `valid` | logical | 1 x Nt | Per-target validity flag |
| `status` | char | string | Overall solver status |
| `runtime_sec` | double | scalar | Solver runtime |
| `cvx_status` | cell | 1 x Nt | Per-target CVX status (SDP/SOCP methods) |
| `target_status` | cell | 1 x Nt | Per-target status description |
| `fail_reason` | char | string | Failure reason (if status != 'ok') |
| `extra` | struct | — | Method-specific extra info |

### 2.5 `stats` struct (Evaluation)

Produced by: `evaluate_solution(sol, net, cfg, edges)`

| Field | Type | Shape | Description |
|-------|------|-------|-------------|
| `err_per_target` | double | 1 x Nt | Euclidean error per target |
| `valid_mask` | logical | 1 x Nt | Which targets are valid |
| `rmse_valid` | double | scalar | RMSE over valid targets |
| `mean_error_valid` | double | scalar | Mean error (valid only) |
| `median_error_valid` | double | scalar | Median error (valid only) |
| `max_error_valid` | double | scalar | Max error (valid only) |
| `success_rate` | double | scalar | valid_count / n_targets |
| `failure_rate` | double | scalar | fail_count / n_targets |
| `valid_count` | int | scalar | Number of valid targets |
| `fail_count` | int | scalar | Number of failed targets |
| `cvx_failure_rate` | double | scalar | CVX-related failures |
| `graph_failure_rate` | double | scalar | Graph-related failures |
| `n_edges_at` | int | scalar | AT edge count (from edges) |
| `n_edges_tt` | int | scalar | TT edge count (from edges) |
| `degree_at` | double | 1 x Nt | AT degree per target |
| `degree_tt` | double | 1 x Nt | TT degree per target |
| `anchor_reachable_mask` | logical | 1 x Nt | Targets with AT edge |
| `anchor_reachable_rate` | double | scalar | Fraction reachable |
| `has_isolated_target` | logical | scalar | Any fully isolated target? |
| `connectivity` | struct | — | Nested connectivity summary |
| `runtime_sec` | double | scalar | From sol.runtime_sec |
| `rmse` | double | scalar | Backward compat alias for rmse_valid |
| `mean_err` | double | scalar | Backward compat alias |

---

## 3. Config System

### 3.1 Config Hierarchy

```
cfg_formal()    — Paper-grade experiments (100x100m, 30 MC, 8 methods)
cfg_smoke()     — Quick validation (10x10m, 1 MC, 3 methods)
cfg_default()   — Lightweight defaults (15x15m, 20 MC, 3 methods)
```

All configs pass through `normalize_cfg()` which:
1. Applies backward compatibility aliases (old field names → new)
2. Fills missing fields with defaults
3. Validates required fields

### 3.2 Config Field Map

```
cfg.name                    — Config name string
cfg.seed                    — RNG seed (default: 7)
cfg.dim                     — Spatial dimension (always 2)
cfg.area                    — [xmin xmax; ymin ymax]
cfg.n_anchors               — Number of anchors
cfg.n_targets               — Number of targets
cfg.anchor_layout           — 'boundary_uniform'|'random_uniform'|'circle'|'clustered'|'grid'
cfg.target_layout           — 'random_uniform'|'clustered'|'edge_biased'|'outside_anchor_hull'

cfg.model.P0                — RSS at d0 (dBm). Formal: -40, Default: -55
cfg.model.beta              — Path loss exponent (default: 3.0)
cfg.model.d0                — Reference distance (default: 1.0 m)
cfg.model.sigma_db          — Shadowing std dev (dB)
cfg.model.d_min             — Minimum distance guard (default: 1e-3)

cfg.graph.mode              — 'range' or 'full'
cfg.graph.full_connect_noncoop — Force full AT connectivity for noncoop (default: true)
cfg.graph.comm_range_at     — AT communication range (m)
cfg.graph.comm_range_tt     — TT communication range (m)
cfg.graph.require_anchor_reachable — BFS reachability check (default: true)

cfg.cvx.solver              — 'sdpt3' or 'sedumi'
cfg.cvx.quiet               — Suppress CVX output (default: true)
cfg.cvx.accept_inaccurate   — Accept inaccurate CVX solutions (default: true)

cfg.exp.profile             — 'formal'|'smoke'|'quick'
cfg.exp.n_mc                — Monte Carlo repetitions
cfg.exp.methods             — Cell array of method names
cfg.exp.blocked_methods     — Cell array of blocked methods

cfg.exp.formal.sigma_list       — Sigma sweep values (dB)
cfg.exp.formal.anchor_list      — Anchor count sweep values
cfg.exp.formal.target_list      — Target count sweep values
cfg.exp.formal.comm_range_list  — Comm range sweep values (m)

cfg.io.results_dir          — Output directory (default: 'results')
cfg.io.save_raw             — Save .mat files (default: true)
cfg.io.save_tables          — Save .csv tables (default: true)
cfg.io.save_figures         — Save figures (default: true)

cfg.plot.*                   — Plotting parameters (line styles, labels, etc.)
```

### 3.3 Backward Compatibility Aliases

`normalize_cfg()` maps old field names to new ones:

| Old Field | New Field | Notes |
|-----------|-----------|-------|
| `cfg.exp.formal.targets_list` | `cfg.exp.formal.target_list` | Alias checked before defaults |
| `cfg.exp.formal.range_list` | `cfg.exp.formal.comm_range_list` | Alias checked before defaults |
| `cfg.sim.sigma_list` | `cfg.exp.formal.sigma_list` | Legacy compat |
| `cfg.sim.anchors_list` | `cfg.exp.formal.anchor_list` | Legacy compat |
| `cfg.sim.side` | `cfg.area` | Square area from side length |

---

## 4. Simulation Pipeline

### 4.1 Data Flow

```
cfg
 │
 ▼
generate_network(cfg) ──── net
 │                         │
 │                         ▼
 │                    build_edges(net, cfg) ──── edges
 │                         │
 │                         ▼
 └──────────────► generate_rss_measurements(net, edges, cfg) ──── meas
                                                           │
                                                           ▼
                                              solve_*(net, meas, cfg) ──── sol
                                                           │
                                                           ▼
                                              evaluate_solution(sol, net, cfg, edges) ──── stats
```

### 4.2 Function Details

**`generate_network(cfg)`** → `net`
- Calls `generate_anchor_positions(cfg)` for anchor placement
- Calls `generate_target_positions(cfg)` for target placement
- Returns `net` with positions + metadata

**`build_edges(net, cfg)`** → `edges`
- AT edges: full connectivity (`full_connect_noncoop=true`) or range-based
- TT edges: range-based (`comm_range_tt`) or full graph
- Connectivity: BFS from anchor-connected targets through TT edges
- Isolated target detection

**`generate_rss_measurements(net, edges, cfg)`** → `meas`
- Generates full AT/TT RSS matrices via `rss_from_distance()`
- Computes `d_tilde` via `distance_from_rss()`
- Applies `d_min` clamping to `d_tilde`
- Computes Ouyang `beta2 = d_tilde^2` transform
- Produces per-edge vectors for cooperative solvers
- Backward compat: `generate_rss_measurements(net, cfg)` auto-builds edges

---

## 5. Solver Architecture

### 5.1 Solver Contract

All solvers follow: `sol = solve_*(net, meas, cfg)`

Required output fields:
- `sol.target_pos_est` — 2 x Nt estimated positions
- `sol.valid` — 1 x Nt logical
- `sol.status` — 'ok', 'cvx_failed', etc.
- `sol.runtime_sec` — execution time

### 5.2 Solver Dispatch

`exp_formal_utils('run_methods', net, meas, edges, cfg, methods)` dispatches to individual solvers. The `dispatch_sol()` function in experiment scripts maps method name to solver function.

### 5.3 Formal Method List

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

Blocked: `noncoop_ding_mle_sdp` (BLOCKED_FORMULA_NOT_VERIFIED)

---

## 6. Experiment Architecture

### 6.1 Experiment Structure

Each experiment function:
1. Accepts optional `cfg` (defaults to `cfg_formal()`)
2. Runs Monte Carlo loop with `cfg.exp.n_mc` iterations
3. Collects results into cubes/tables
4. Saves to `results/raw/` and `results/tables/`
5. Returns output struct with cfg, summary_table, result_file

### 6.2 Shared Utilities (`exp_formal_utils.m`)

| Action | Purpose |
|--------|---------|
| `'run_methods'` | Dispatch solver for given method(s) |
| `'build_summary_table'` | Build uniform summary table from result cubes |
| `'method_label'` | Pretty-print method name |
| `'apply_method_labels'` | Replace method names with labels in table |
| `'formal_methods'` | Get formal method list (excludes blocked) |
| `'formal_cfg'` | Get formal config |

### 6.3 Summary Table Columns

All core sweeps produce tables with identical columns:

```
sweep_var, method, valid_count, total_targets, rmse, mean_err,
runtime_sec, failure_rate, graph_failure_rate
```

---

## 7. Dependency Graph

### 7.1 Config Dependencies

```
cfg_formal.m ──┐
cfg_smoke.m  ──┼──► normalize_cfg.m ──► cfg
cfg_default.m ─┘        │
                        ▼
                   (backward compat aliases)
```

### 7.2 Simulation Dependencies

```
generate_network.m
  ├── generate_anchor_positions.m
  └── generate_target_positions.m

build_edges.m
  └── normalize_cfg.m

generate_rss_measurements.m
  ├── rss_from_distance.m
  │     └── path_loss_model.m
  ├── distance_from_rss.m
  ├── path_loss_model.m
  └── build_edges.m (if called with 2 args)
```

### 7.3 Solver Dependencies

All solvers depend on:
- `meas` struct (RSS, d_tilde)
- `cfg` struct (model params, CVX settings)
- `net` struct (positions for cooperative methods)
- CVX toolbox (SDP/SOCP methods only)

Dependency chain for each solver type:

```
LLS/WLS (baseline):
  └── distance_from_rss.m

Ouyang SDP (sdprss):
  ├── distance_from_rss.m (for beta2)
  └── CVX + SDPT3

Tomic SOCP (tomic):
  ├── distance_from_rss.m (for d_tilde)
  └── CVX + SDPT3

Wang LSRE-SDP (lsre):
  ├── distance_from_rss.m (for d2 = d_tilde.^2)
  └── CVX + SDPT3
```

---

## 8. Known Issues and Technical Debt

### 8.1 Critical Issues

| Issue | File | Description |
|-------|------|-------------|
| `cfg_default.m` P0=-55 | `config/cfg_default.m:23` | Inconsistent with `normalize_cfg.m` default P0=-40. Solvers using `cfg_default()` directly will get different RSS values. |
| `distance_from_rss.m` no d_min | `src/model/distance_from_rss.m:24` | Does not clamp to `d_min`, unlike `path_loss_model.m` which uses `max(d, dMin)`. Asymmetric behavior. |

### 8.2 Medium Issues

| Issue | File | Description |
|-------|------|-------------|
| `startup.m` ensure_dir ordering | `startup.m:44-48` | Calls `ensure_dir()` after path setup, but `ensure_dir` is in `src/utils/` which is added on line 20. Works correctly now but fragile if path order changes. |
| `generate_rss_measurements.m` hardcoded Ouyang defaults | `src/sim/generate_rss_measurements.m:172` | `rss_to_beta2_ouyang()` defaults L0=40, gamma=3, d0=1 when no cfg.ouyang field. Should use cfg.model.P0/beta/d0. |
| `test_formal_experiment_pack_smoke.m` old field names | `tests/test_formal_experiment_pack_smoke.m` | Still uses `targets_list`/`range_list` instead of `target_list`/`comm_range_list`. |
| `build_circle_anchor_network.m` node_pos shape | `src/sim/build_circle_anchor_network.m` | `net.node_pos` may be 1x2 for single target vs Nt x 2 for multiple. |

### 8.3 Low Priority Issues

| Issue | File | Description |
|-------|------|-------------|
| Empty `src/graph/` directory | `src/graph/` | Placeholder for future graph algorithms. Added to startup.m path. |
| `sweep_anchors.m` stub | `config/sweep_anchors.m` | Unimplemented stub with TODO. |
| `sweep_network_scale.m` stub | `config/sweep_network_scale.m` | Unimplemented stub with TODO. |
| `sweep_sigma.m` old field | `config/sweep_sigma.m` | Writes to `cfg.sim.sigma_list` (old field). |
| `summarize_runs.m` deprecated | `src/metrics/summarize_runs.m` | Issues warning, returns empty. No callers. |
| `set_seed.m` TODO | `src/utils/set_seed.m` | TODO for stream selection. |
| `ensure_dir.m` TODO | `src/utils/ensure_dir.m` | TODO for behavior minimality. |
| `cvx_check.m` redundant checks | `src/utils/cvx_check.m` | Redundant type checks. |

---

## 9. Testing

### 9.1 Test Files

| Test | Purpose | Dependencies |
|------|---------|--------------|
| `test_cfg_normalize.m` | Config naming, backward compat | cfg_formal, cfg_smoke, normalize_cfg |
| `test_layout_generation.m` | All 5 anchor + 4 target layouts | generate_network |
| `test_edges.m` | Range/full graph, connectivity | build_edges |
| `test_rss_model.m` | Path loss, distance inversion | path_loss_model, rss_from_distance, distance_from_rss |
| `test_smoke.m` | Full V1 data path | generate_network, build_edges, generate_rss_measurements |
| `test_solvers_contract.m` | All 9 methods return correct fields | All solvers |
| `test_formal_experiment_pack_smoke.m` | Experiment pack smoke | run_formal_experiment_pack |

### 9.2 Running Tests

```matlab
% Individual test
run('tests/test_cfg_normalize.m')

% All tests
for t = {'test_cfg_normalize', 'test_layout_generation', 'test_edges', ...
         'test_rss_model', 'test_smoke', 'test_solvers_contract'}
    run(['tests/' t{1} '.m']);
end

% Smoke test (full pipeline)
run('run_smoke.m')
```

---

## 10. Adding New Methods

To add a new solver method:

1. **Implement solver**: Create `src/solver/<category>/solve_<name>.m`
   - Accept `(net, meas, cfg)`, return `sol` struct
   - Follow solver contract (Section 5.1)

2. **Register method**: Add to `exp_formal_utils.m` `'formal_methods'` action

3. **Add dispatch**: Add case to `dispatch_single()` in experiment scripts

4. **Update config**: Add to `cfg_formal.m` `cfg.exp.methods` cell

5. **Update docs**:
   - `V1_METHOD_REGISTRY.md` — add method entry
   - `FORMULA_AUDIT_v1.md` — add formula verification
   - This file (`V1_ARCHITECTURE.md`) — update solver section

6. **Run tests**:
   ```matlab
   run('tests/test_solvers_contract.m')  % Verify contract
   run('run_smoke.m')                    % Verify integration
   ```

---

## 11. Adding New Experiments

To add a new experiment:

1. **Create script**: `experiments/<category>/exp_<name>.m`
   - Accept optional `cfg`
   - Use `normalize_cfg(cfg)` at start
   - Use `exp_formal_utils('build_summary_table', ...)` for tables
   - Save results to `results/raw/` and `results/tables/`

2. **Update `startup.m`**: Add `addpath` for new category directory

3. **Update docs**:
   - `V1_EXPERIMENT_REGISTRY.md` — add experiment entry

4. **Quick-run test**: Run with `cfg_smoke()` to verify no errors

---

## 12. File Index

### Config
- `config/cfg_formal.m` — Paper-grade config
- `config/cfg_smoke.m` — Quick validation config
- `config/cfg_default.m` — Lightweight defaults
- `config/normalize_cfg.m` — Validation + backward compat

### Simulation
- `src/sim/generate_network.m` — Orchestrator
- `src/sim/generate_anchor_positions.m` — Anchor layouts
- `src/sim/generate_target_positions.m` — Target layouts
- `src/sim/build_edges.m` — Edge construction
- `src/sim/generate_rss_measurements.m` — RSS generation

### Model
- `src/model/path_loss_model.m` — Noiseless RSS
- `src/model/rss_from_distance.m` — Forward model
- `src/model/distance_from_rss.m` — Inverse model

### Solvers
- `src/solver/baseline/solve_noncoop_lls.m` — LLS
- `src/solver/baseline/solve_noncoop_wls.m` — WLS
- `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` — Ouyang noncoop
- `src/solver/sdprss/solve_coop_ouyang_sdprss.m` — Ouyang coop
- `src/solver/tomic/solve_noncoop_tomic_socp.m` — Tomic noncoop
- `src/solver/tomic/solve_coop_tomic_sdp.m` — Tomic coop
- `src/solver/ding/solve_noncoop_ding_mle_sdp.m` — Ding (BLOCKED)
- `src/solver/lsre/solve_noncoop_lsre_sdp.m` — Wang noncoop
- `src/solver/lsre/solve_coop_lsre_sdp.m` — Wang coop

### Metrics
- `src/metrics/evaluate_solution.m` — Full stats
- `src/metrics/calc_rmse.m` — RMSE calculation
- `src/metrics/summarize_runs.m` — DEPRECATED

### Experiments
- `experiments/exp_formal_utils.m` — Shared utilities
- `experiments/core/exp_core_sigma_sweep.m` — Sigma sweep
- `experiments/core/exp_core_anchor_count_sweep.m` — Anchor sweep
- `experiments/core/exp_core_target_count_sweep.m` — Target sweep
- `experiments/core/exp_core_comm_range_sweep.m` — Range sweep
- `experiments/deployment/exp_target_layout_comparison.m` — Target layouts
- `experiments/deployment/exp_anchor_layout_comparison.m` — Anchor layouts
- `experiments/algorithms/exp_noncoop_algorithm_comparison.m` — Noncoop comparison
- `experiments/algorithms/exp_coop_algorithm_comparison.m` — Coop comparison
- `experiments/cooperation/exp_connectivity_vs_range.m` — Connectivity analysis
- `experiments/stability/exp_cvx_status_statistics.m` — CVX status
- `experiments/stability/exp_failure_rate_summary.m` — Failure analysis
- `experiments/stability/exp_error_distribution_cdf.m` — Error CDF

### Plotting
- `src/plotting/plot_rmse_curve.m` — RMSE curves
- `src/plotting/plot_failure_rate_curve.m` — Failure rate curves
- `src/plotting/plot_runtime_curve.m` — Runtime curves
- `src/plotting/plot_topology.m` — Network topology
- `src/plotting/plot_connectivity_curve.m` — Connectivity curves
- `src/plotting/plot_cdf_comparison.m` — CDF comparison
- `src/plotting/save_figure.m` — Figure export

### Tests
- `tests/test_cfg_normalize.m` — Config tests
- `tests/test_layout_generation.m` — Layout tests
- `tests/test_edges.m` — Edge tests
- `tests/test_rss_model.m` — Model tests
- `tests/test_smoke.m` — Pipeline tests
- `tests/test_solvers_contract.m` — Solver contract tests
- `tests/test_formal_experiment_pack_smoke.m` — Experiment pack tests
