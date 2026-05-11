# Legacy Tests

These tests predate the V1 refactoring. They use old config defaults (15x15m, P0=-55, beta=2) and old API signatures. They are preserved for reference but are not on the default MATLAB path.

## V1 Recommended Tests

| Test | Purpose |
|---|---|
| `test_cfg_normalize.m` | Config normalization and backward compatibility |
| `test_layout_generation.m` | Anchor and target layout generation |
| `test_edges.m` | Edge building with different graph modes |
| `test_rss_model.m` | RSS path loss model and distance inversion |
| `test_smoke.m` | Full V1 data pipeline smoke test |
| `test_solvers_contract.m` | All 9 solver methods output contract |
| `test_formal_experiment_pack_smoke.m` | Formal experiment pack artifact generation |

## Legacy Tests (this directory)

| Test | Replaced By |
|---|---|
| `test_noncoop_solver_legacy.m` | `test_solvers_contract.m` |
| `test_coop_solver_legacy.m` | `test_solvers_contract.m` |
