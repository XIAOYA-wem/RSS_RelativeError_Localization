# Legacy Experiments

These experiments predate the V1 refactoring. They are preserved for reference but should not be used for new results. Use the V1 core sweeps instead.

## Experiment List

| File | Description | V1 Replacement |
|------|-------------|---------------|
| `exp01_noncoop_sigma.m` | Noncoop methods vs sigma | `core/exp_core_sigma_sweep.m` |
| `exp02_noncoop_anchors.m` | Noncoop methods vs anchor count | `core/exp_core_anchor_count_sweep.m` |
| `exp03_coop_sigma.m` | Cooperative methods vs sigma | `core/exp_core_sigma_sweep.m` (includes coop) |
| `exp04_coop_density.m` | Cooperative methods vs density | `core/exp_core_target_count_sweep.m` |
| `exp05_ouyang2010_noncoop_sdp_single_scene.m` | Single-scene Ouyang demo | `run_smoke.m` |
| `exp06_ouyang2010_fig2_sigma.m` | Ouyang Fig 2 reproduction | `core/exp_core_sigma_sweep.m` |
| `exp07_ouyang2010_fig3_anchors.m` | Ouyang Fig 3 reproduction | `core/exp_core_anchor_count_sweep.m` |
| `exp08_formal_sigma_sweep.m` | Formal sigma sweep (pre-V1) | `core/exp_core_sigma_sweep.m` |
| `exp09_formal_targets_sweep.m` | Formal targets sweep (pre-V1) | `core/exp_core_target_count_sweep.m` |
| `exp10_formal_comm_range_sweep.m` | Formal range sweep (pre-V1) | `core/exp_core_comm_range_sweep.m` |
| `exp11_formal_anchor_deployment_sweep.m` | Anchor deployment sweep | `deployment/exp_anchor_layout_comparison.m` |

| `run_montecarlo_legacy.m` | Old noncoop-LS-only MC pipeline | `run_formal_experiment_pack(cfg_formal())` |

## Key Differences from V1

- Legacy experiments use `cfg.sim.*` fields; V1 uses `cfg.area`, `cfg.n_targets`, etc.
- Legacy experiments use 2-3 methods; V1 core sweeps run all 9 methods
- Legacy experiments have inconsistent table columns; V1 produces uniform 9-column tables
- Legacy experiments lack `graph_failure_rate` and `mean_err` in some sweeps

## Usage

These files are not maintained and are NOT on the default MATLAB path. They are preserved for historical reference only and should not be used for new results. Use the V1 core sweeps instead.

To run legacy experiments manually:
```matlab
addpath(fullfile(fileparts(mfilename('fullpath'))));  % add experiments/legacy/ to path
```
