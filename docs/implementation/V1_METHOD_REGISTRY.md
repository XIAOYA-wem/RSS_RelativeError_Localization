# V1 Method Registry

## Overview

9 solver methods implementing 5 localization algorithms in cooperative and noncooperative variants.

## Noncooperative Methods (6)

### 1. LLS — Linearized Least Squares
- **File**: `src/solver/baseline/solve_noncoop_lls.m`
- **Source**: Classical linearization (Foy 1976)
- **Formulation**: Linearize `||x-a_i||^2 = d_i^2` around reference anchor, solve via OLS
- **Complexity**: O(m) closed-form
- **Status**: OK

### 2. WLS — Weighted Least Squares
- **File**: `src/solver/baseline/solve_noncoop_wls.m`
- **Source**: Classical weighted linearization
- **Formulation**: Same as LLS with inverse-variance weighting
- **Complexity**: O(m) closed-form
- **Status**: OK

### 3. Ouyang SDP-RSS (noncoop)
- **File**: `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m`
- **Source**: Ouyang 2010
- **Formulation**: SDP relaxation with `beta2 = d_tilde^2`, Schur complement `[lhs, sqrt(beta2); sqrt(beta2), t] >= 0`
- **Convention**: L0 = -P0, gamma = beta
- **Complexity**: O(m^3) SDP
- **Status**: VERIFIED

### 4. Tomic SOCP (noncoop)
- **File**: `src/solver/tomic/solve_noncoop_tomic_socp.m`
- **Source**: Tomic 2015
- **Formulation**: SOCP relaxation of `||x - a_i|| <= d_tilde_i + s_i`, minimize `sum(s_i)`
- **Complexity**: O(m^3) SOCP
- **Status**: VERIFIED (standard LS-to-SOCP relaxation)

### 5. Ding MLE-SDP (noncoop) — BLOCKED
- **File**: `src/solver/ding/solve_noncoop_ding_mle_sdp.m`
- **Source**: Ding 2022
- **Formulation**: SDP with theta/X/t pattern, Schur `[lhs, d; d, t] >= 0` minimizing `sum(t)`
- **Objective**: `sum(d_i^2 / ||x-a_i||^2)` — the inverse ratio
- **Status**: **BLOCKED_FORMULA_NOT_VERIFIED**
- **Reason**: Ding 2022 original paper has known asymmetric LMI formula error (FORMULA_AUDIT_v1.md §10). Current Schur direction unverified. RMSE=277 on 10x10m smoke test (expected <5). Cannot enter formal experiments until formula corrected and verified against authoritative source.

### 6. Wang LSRE-SDP (noncoop)
- **File**: `src/solver/lsre/solve_noncoop_lsre_sdp.m`
- **Source**: Wang 2019 (core contribution)
- **Formulation**: `min sum(u_i/d_i^2 + d_i^2*v_i)` s.t. `u_i*v_i >= 1`, SDP relaxation
- **Key**: Relative error criterion, Schur complement for hyperbolic constraint
- **Complexity**: O(m^3) SDP
- **Status**: OK

## Cooperative Methods (3)

### 7. Ouyang SDP-RSS (coop)
- **File**: `src/solver/sdprss/solve_coop_ouyang_sdprss.m`
- **Source**: Ouyang 2010 cooperative extension
- **Formulation**: Joint SDP with AT + TT edges, `beta2 = d_tilde^2` for both edge types
- **Matrix**: `X(2+Nt, 2+Nt)` with per-edge Schur constraints, `X(1:2,1:2)==I`
- **Status**: MANUAL_CHECK (SDR extension not verified against Ouyang 2010 cooperative section)

### 8. Tomic SDP (coop)
- **File**: `src/solver/tomic/solve_coop_tomic_sdp.m`
- **Source**: Tomic 2015 cooperative extension
- **Formulation**: Joint SDP with linearized distance constraints for AT + TT edges
- **Status**: MANUAL_CHECK (linearization `u <= d^2 + 2*d*s` drops `s^2` for convexity)

### 9. Wang LSRE-SDP (coop)
- **File**: `src/solver/lsre/solve_coop_lsre_sdp.m`
- **Source**: Wang 2019 cooperative extension (core contribution)
- **Formulation**: Joint LSRE objective with AT + TT edges, shared SDP matrix
- **Status**: OK

## Common Properties

- All methods accept `(net, meas, cfg)` and return `sol` struct
- All use CVX toolbox for SDP/SOCP relaxation
- All support `cfg.cvx.accept_inaccurate` for relaxed convergence
- Output contract: `sol.target_pos_est`, `sol.valid`, `sol.status`, `sol.runtime_sec`
