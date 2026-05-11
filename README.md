# RSS Relative-Error Localization (MATLAB)

[![MATLAB R2023a](https://img.shields.io/badge/MATLAB-R2023a-blue.svg)](https://www.mathworks.com/products/matlab.html)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

This project implements and evaluates RSS (Received Signal Strength) based localization algorithms for wireless sensor networks. It features both noncooperative and cooperative localization methods using Least Squares Relative Error Semidefinite Programming (LSRE-SDP) with known channel parameters.

## Quick Start

1. Clone the repository and open in MATLAB.

2. Run the startup script:
   ```matlab
   startup;
   ```

3. Run the smoke test to verify everything works:
   ```matlab
   run_smoke;
   ```

4. Try a demo:
   ```matlab
   run_demo_noncoop;   % 5 noncooperative methods
   run_demo_coop;      % 3 cooperative methods
   ```

5. Quick experiment validation (n_mc=1, not for thesis):
   ```matlab
   times;
   ```

6. Formal experiments (thesis-grade):
   ```matlab
   cfg = cfg_formal();
   pack = run_formal_experiment_pack(cfg);
   ```

## Entry Points

| Entry Point | Purpose | Generates Results? | For Thesis? |
|---|---|---|---|
| `startup.m` | Initialize MATLAB paths | No | Required |
| `run_smoke.m` | Quick pipeline sanity check | No | No |
| `run_demo_noncoop.m` | Noncooperative methods demo | No | No |
| `run_demo_coop.m` | Cooperative methods demo | No | No |
| `times.m` | Quick experiment pack (n_mc=1) | Yes (quick only) | No |
| `run_formal_experiment_pack(cfg_formal())` | Full formal experiments | Yes | **YES** |

**Deprecated**: `run_mc.m`, `plot_all.m` — these produce errors pointing to V1 replacements.

See [docs/implementation/V1_ENTRYPOINTS.md](docs/implementation/V1_ENTRYPOINTS.md) for details.

## Implemented Algorithms

### Noncooperative (6 methods)
| Method | File | Source |
|---|---|---|
| LLS | `src/solver/baseline/solve_noncoop_lls.m` | Classical linearized LS |
| WLS | `src/solver/baseline/solve_noncoop_wls.m` | Weighted LS |
| Ouyang-SDP | `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` | Ouyang 2010 |
| Tomic-SOCP | `src/solver/tomic/solve_noncoop_tomic_socp.m` | Tomic 2015 |
| Ding-MLE-SDP | `src/solver/ding/solve_noncoop_ding_mle_sdp.m` | Ding 2022 (blocked) |
| LSRE-SDP | `src/solver/lsre/solve_noncoop_lsre_sdp.m` | Wang 2019 |

### Cooperative (3 methods)
| Method | File | Source |
|---|---|---|
| Coop-Ouyang-SDP | `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | Ouyang 2010 |
| Coop-Tomic-SDP | `src/solver/tomic/solve_coop_tomic_sdp.m` | Tomic 2015 |
| Coop-LSRE-SDP | `src/solver/lsre/solve_coop_lsre_sdp.m` | Wang 2019 |

**Note**: `noncoop_ding_mle_sdp` is blocked in formal experiments due to unverified formula. See `cfg_formal.m` comments.

## Formal Experiment Package

Four paper-grade experiments with unified artifact generation:

1. **Sigma sweep** — RMSE vs shadowing noise
2. **Anchor count sweep** — RMSE vs number of anchors
3. **Target count sweep** — RMSE vs number of targets
4. **Communication range sweep** — RMSE vs TT communication range

### One-Command Execution

```matlab
startup;
cfg = cfg_formal();    % 100x100m, P0=-40, beta=4, n_mc=30
pack = run_formal_experiment_pack(cfg);
```

### Output Structure

```
results/
├── raw/       ← .mat result files
├── tables/    ← .csv summary tables
├── figures/   ← .png plots
├── reports/   ← .md text reports
└── logs/      ← execution logs
```

## Project Structure

```
RSS_RelativeError_Localization/
├── startup.m                   # Path initialization
├── run_smoke.m                 # Smoke test
├── run_demo_noncoop.m          # Noncoop demo
├── run_demo_coop.m             # Coop demo
├── times.m                     # Quick experiment wrapper
├── config/
│   ├── cfg_formal.m            # Formal 100x100 config
│   ├── cfg_smoke.m             # Small smoke config
│   ├── cfg_demo.m              # Demo config
│   ├── cfg_default.m           # Lightweight defaults (legacy compat)
│   └── normalize_cfg.m         # Config validation
├── src/
│   ├── model/                  # RSS path-loss model
│   ├── sim/                    # Network simulation
│   ├── solver/                 # Localization solvers (9 methods)
│   ├── graph/                  # Graph utilities
│   ├── metrics/                # Evaluation metrics
│   ├── io/                     # Result I/O
│   ├── plotting/               # V1 plotting functions
│   └── utils/                  # Utilities
├── experiments/
│   ├── run_formal_experiment_pack.m
│   ├── exp_formal_utils.m
│   ├── core/                   # 4 core sweep experiments
│   ├── algorithms/             # Algorithm comparison
│   ├── deployment/             # Layout comparison
│   ├── cooperation/            # Connectivity experiments
│   ├── stability/              # CVX/failure analysis
│   └── legacy/                 # Pre-V1 experiments (not on path)
├── tests/                      # V1 test suite
├── results/                    # Experiment outputs
│   ├── raw/, tables/, figures/, reports/, logs/
│   └── legacy_pre_v1/          # Archived pre-V1 results
└── docs/
    └── implementation/         # V1 implementation docs
```

## Environment Requirements

- **MATLAB R2023a** or later
- **CVX** — Required for SDP/SOCP solvers. If unavailable, those solvers return clear status values instead of crashing.

## Tests

Run all V1 tests:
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

## License

MIT License. See [LICENSE](LICENSE).
