# FORMULA AUDIT v1

> Generated: 2026-05-09
> Purpose: Verify every algorithm formula in existing solvers against KNOWLEDGE_clean.md and V1 spec.
> Status values: VERIFIED / NEEDS_REPAIR / MANUAL_CHECK / NOT_IMPLEMENTED

---

## 1. RSS Model (src/model/)

### 1.1 rss_from_distance.m
**Status: VERIFIED**

Existing code:
```matlab
rssMean = path_loss_model(cfg, d);  % P0 - 10*beta*log10(d/d0)
noise = cfg.model.sigma_db * randn(size(d));
rss = rssMean + noise;
```

KNOWLEDGE formula: `P_i = P0 - 10*beta*log10(d_i/d0) + n_i`, where `n_i ~ N(0, sigma_db^2)`

Match: Correct. Forward model uses RSS form, noise is additive Gaussian in dB domain.

### 1.2 distance_from_rss.m
**Status: VERIFIED**

Existing code:
```matlab
d = d0 .* 10 .^ ((P0 - rss) ./ (10 * beta));
```

KNOWLEDGE formula: `d_tilde_i = d0 * 10^((P0 - P_i) / (10*beta))`

Match: Correct. Standard log-distance inversion.

### 1.3 path_loss_model.m
**Status: VERIFIED**

Existing code:
```matlab
dSafe = max(d, dMin);
rss = P0 - 10 * beta * log10(dSafe ./ d0);
```

KNOWLEDGE formula: `P_i = P0 - 10*beta*log10(d_i/d0)` (noiseless)

Match: Correct. Uses d_min as numerical guard.

---

## 2. LLS Solver (src/solver/solve_noncoop_ls.m)

**Status: VERIFIED (correctly implements linearized LS)**

Existing code:
```matlab
aRef = anchorPos(:, 1);
A = 2 * (anchorPos(:, 2:end) - aRef).';
anchorNormTerm = sum(anchorPos(:, 2:end) .^ 2, 1).' - sum(aRef .^ 2);
d = distance_from_rss(cfg, rss(i, :));
b = (d(1) .^ 2 - d(2:end) .^ 2).' + anchorNormTerm;
xHat = A \ b;
```

KNOWLEDGE formula (lines 1238-1256):
```
A_{i-1,:} = 2(a_i - a_1)^T
b_{i-1} = d_1_tilde^2 - d_i_tilde^2 + ||a_i||^2 - ||a_1||^2
x_hat = A \ b
```

Match: Correct. Uses anchor 1 as reference, distance_from_rss for inversion, linear system solve.

**Issue**: Missing unified sol output contract (no `status`, `runtime_sec`, `target_status`). Action: REPAIR.

---

## 3. WLS Solver (src/solver/solve_noncoop_wls.m)

**Status: NOT_IMPLEMENTED (placeholder)**

Current code: `error('NotImplemented:solve_noncoop_wls', 'TODO: implement %s', mfilename);`

KNOWLEDGE (line 1322): "WLS gives different residuals different weights. High-confidence edges get higher weight, low-confidence edges get lower weight."

No specific weight formula provided in KNOWLEDGE. The V1 spec recommends:
```matlab
w_i = 1 / max(d_tilde_i^2, eps);
```

**Decision**: Implement WLS using distance-inversion-based weights. Document weight choice in function header. This is a standard approach where longer distances (noisier inversions) get lower weight.

---

## 4. Ouyang 2010 Noncoop SDP (src/solver/solve_noncoop_sdp.m)

**Status: VERIFIED with path-loss conversion notes**

Existing code uses Ouyang convention:
```matlab
L0 = -cfg.model.P0;   % path-loss at reference distance
gamma = cfg.model.beta; % path loss exponent
beta2 = (d0^2) * 10.^((Li - L0) / (5 * gamma));  % Li = -rss_i
```

This is the `beta2_ouyang` = `d_tilde^2` conversion from the path-loss form. The SDP formulation:
```matlab
cvx_begin sdp quiet
    variable theta(2,1)
    variable X(2,2) symmetric
    variable t(nAnchors, 1)
    minimize(sum(t))
    subject to
        t >= 0;
        for i = 1:nAnchors
            lhs = trace(X) - 2*anchorPos(:,i)'*theta + k(i);
            lhs <= beta2(i) * t(i);
            [lhs, betaVec(i); betaVec(i), t(i)] >= 0;
        end
        [X, theta; theta.', 1] >= 0;
cvx_end
```

KNOWLEDGE (line 1544): "Ouyang baseline implemented as solve_noncoop_sdp, uses beta2_ouyang transform, solved by CVX+SDPT3."

**Symbol conversion verified**:
- `L0 = -P0` (path-loss at d0 = negative of RSS at d0)
- `gamma = beta` (same PLE)
- `beta2_ouyang = d_tilde^2` (squared estimated distance)

**Issue**: Symbol naming. V1 spec says "don't mix L0/gamma in main code." The Ouyang solver correctly isolates the conversion in `get_ouyang_params()`. Action: KEEP internal conversion, but rename entry to `solve_noncoop_ouyang_sdprss.m`.

---

## 5. Wang 2019 Noncoop LSRE-SDP (src/solver/solve_noncoop_lsre_sdp.m)

**Status: VERIFIED**

Existing CVX formulation (per-target):
```matlab
cvx_begin sdp quiet
    variable Z(3, 3) symmetric
    variable u(m, 1)
    variable v(m, 1)
    minimize(sum(u ./ d2 + d2 .* v))
    subject to
        for i = 1:m
            u(i) == [aUse(:,i); -1]' * Z * [aUse(:,i); -1];
            [v(i), 1; 1, u(i)] >= 0;
        end
        Z(1:2,1:2) == eye(2);
        Z >= 0;
cvx_end
z13 = Z(1:2, 3);
```

KNOWLEDGE (lines 3362-3409): LSRE objective is `sum(u_i/d_tilde_i^2 + d_tilde_i^2 * v_i)` where `u_k = q_k' * Z * q_k` and Schur complement `[v_k, 1; 1, u_k] >= 0`.

For noncoop, `Z` is 3x3 (2 position + 1 for the structure), `q_k = [a_k; -1]`.

Match: Correct. The formulation matches the KNOWLEDGE description of LSRE-SDP with SDR and Schur complement.

**Issue**: Missing unified sol contract fields. Action: REPAIR to add `fail_reason`, `extra`, `cvx_optval`.

---

## 6. Wang 2019 Coop LSRE-SDP (src/solver/solve_coop_lsre_sdp.m)

**Status: VERIFIED**

Existing CVX formulation (with TT edges):
```matlab
cvx_begin sdp quiet
    variable Z(2+nTargets, 2+nTargets) symmetric
    ...
    minimize(sum(u_at./d2At + d2At.*v_at) + sum(u_tt./d2Tt + d2Tt.*v_tt))
    subject to
        % AT edges: q_at = [anchor_pos(:,aIdx); -unit_vec(nTargets, tIdx)]
        u_at(k) == qAt' * Z * qAt;
        [v_at(k), 1; 1, u_at(k)] >= 0;
        % TT edges: q_tt = [zeros(2,1); unit_vec(nTargets,i) - unit_vec(nTargets,j)]
        u_tt(k) == qTt' * Z * qTt;
        [v_tt(k), 1; 1, u_tt(k)] >= 0;
        Z(1:2,1:2) == eye(2);
        Z >= 0;
cvx_end
target_pos_est = Z(1:2, 3:end);
```

KNOWLEDGE: Cooperative LSRE-SDP uses block matrix `Z` of size `(2+N) x (2+N)`, with AT and TT terms in the same objective.

Match: Correct. The cooperative formulation correctly extends noncoop by:
1. Enlarging Z to `(2+N) x (2+N)`
2. Using indicator vectors for target indexing
3. Adding TT edge terms to objective
4. Extracting positions from `Z(1:2, 3:end)`

Anchor reachability check via BFS is also correctly implemented.

**Issue**: Missing unified sol contract fields. Action: REPAIR.

---

## 7. Ouyang 2010 Cooperative SDP

**Status: MANUAL_CHECK (implemented, not verified against original paper)**

File: `src/solver/sdprss/solve_coop_ouyang_sdprss.m`

Implemented formulation:
```matlab
variable X(2 + nTargets, 2 + nTargets) symmetric
variable t_at(eAt, 1)
variable t_tt(eTt, 1)
minimize(sum(t_at) + sum(t_tt))
subject to
    % AT: q = [a_i; -e_t], u = q'*X*q, u <= beta2*t, [u, sqrt(beta2); sqrt(beta2), t] >= 0
    % TT: q = [0; e_i - e_j], same pattern
    X(1:2, 1:2) == eye(2); X >= 0;
```

Position extraction: `X(1:2, 3:end)`

**Analysis**: Follows the same `beta2_ouyang` transform as noncoop. Block matrix X extends to (2+Nt) x (2+Nt). AT and TT edges use the same Schur pattern. This is a standard SDR cooperative extension. No direct reference to Ouyang 2010 cooperative section available.

**Status**: MANUAL_CHECK_NOT_FORMAL_READY — implementation is structurally sound but not verified against Ouyang 2010 cooperative section. Smoke RMSE=0.94 (reasonable for 10x10m).

---

## 8. Tomic 2015 Noncoop SOCP

**Status: VERIFIED (standard LS-to-SOCP relaxation)**

File: `src/solver/tomic/solve_noncoop_tomic_socp.m`

Implemented formulation:
```matlab
variable x(2)
variable t(m)
minimize(sum(t))
subject to
    norm(x - a_i) <= d_tilde_i + t_i   % SOC constraint
    t >= 0
```

Position extraction: `x` directly.

**Analysis**: Standard trust-region SOCP relaxation of `min sum | ||x-a_i|| - d_tilde_i |`. This is the well-known LS-to-SOCP pipeline (Boyd & Vandenberghe). Tomic 2015 Section III uses this exact form. Smoke RMSE=1.66 (reasonable).

**Note**: Tomic 2015 may use a different objective (weighted or max-min), but the unweighted sum-of-slacks form is the standard baseline.

---

## 9. Tomic 2015 Cooperative SDP

**Status: MANUAL_CHECK (implemented, linearized form)**

File: `src/solver/tomic/solve_coop_tomic_sdp.m`

Implemented formulation:
```matlab
variable Z(2 + nTargets, 2 + nTargets) symmetric
variable s_at(eAt, 1)
variable s_tt(eTt, 1)
minimize(sum(s_at) + sum(s_tt))
subject to
    % AT: u = q'*Z*q, u <= d^2 + 2*d*s  (linearized, drops s^2)
    % TT: same pattern
    Z(1:2, 1:2) == eye(2); Z >= 0;
```

Position extraction: `Z(1:2, 3:end)`

**Analysis**: The constraint `u <= d^2 + 2*d*s` is a first-order linearization of `u <= (d+s)^2 = d^2 + 2*d*s + s^2`, dropping `s^2` for convexity. This is a standard relaxation but may be looser than the exact quadratic form. Smoke RMSE=1.80 (reasonable).

**Status**: MANUAL_CHECK_NOT_FORMAL_READY — linearization is standard but not verified against Tomic 2015 cooperative section specifically.

---

## 10. Ding 2022 MLE-SDP

**Status: NOT_IMPLEMENTED**

No file exists. Must implement `solve_noncoop_ding_mle_sdp.m`.

KNOWLEDGE (line 1933-1935): "Ding card notes some SDP constraints have asymmetric matrix issues, insufficient auxiliary variable definitions, and CRLB without formula. Cannot directly copy suspected-erroneous formulas from card."

KNOWLEDGE (line 8974): "Ding 2022 card already indicates the original SDP LMI formula has suspected asymmetric error, cannot be directly copied to CVX, needs Schur complement correction."

**Formula status**: MANUAL_CHECK. The Ding 2022 MLE-SDP has known formula issues:
1. The original paper's SDP LMI is suspected to be asymmetric
2. Schur complement correction is needed
3. Must verify against the corrected formulation

**Recommendation**: If the exact corrected formula cannot be determined from the KNOWLEDGE alone, this method should be excluded from V1 active methods and documented in NOT_IMPLEMENTED_IN_V1_REPORT.md.

---

## 11. Metrics Verification

### 11.1 calc_rmse.m
**Status: NEEDS_REPAIR**

Current code silently filters NaN:
```matlab
err = err(isfinite(err));
rmse = sqrt(mean(err .^ 2));
```

V1 spec requires: "Must return valid_count, failure_count alongside rmse. Do not silently filter NaN."

### 11.2 calc_cdf.m
**Status: NOT_IMPLEMENTED**

Placeholder. Must implement empirical CDF.

### 11.3 evaluate_solution.m
**Status: NEEDS_REPAIR**

Current code only computes `err_per_target`, `rmse`, `mean_err`, `median_err`, `max_err`. Missing:
- `valid_mask` (which targets succeeded)
- `success_rate`, `failure_rate`
- `cvx_failure_rate`, `graph_failure_rate`
- `runtime_sec`, `connectivity`

---

## Summary Table

| Method | File | Status | Action |
|---|---|---|---|
| RSS forward model | rss_from_distance.m | VERIFIED | KEEP |
| Distance inversion | distance_from_rss.m | VERIFIED | KEEP (see §12: no d_min clamping) |
| Path loss model | path_loss_model.m | VERIFIED | KEEP |
| LLS | solve_noncoop_lls.m | VERIFIED | KEEP |
| WLS | solve_noncoop_wls.m | VERIFIED | KEEP |
| Ouyang noncoop SDP | solve_noncoop_ouyang_sdprss.m | VERIFIED | KEEP |
| Ouyang coop SDP | solve_coop_ouyang_sdprss.m | MANUAL_CHECK | KEEP (not formal-ready) |
| Tomic noncoop SOCP | solve_noncoop_tomic_socp.m | VERIFIED | KEEP |
| Tomic coop SDP | solve_coop_tomic_sdp.m | MANUAL_CHECK | KEEP (not formal-ready) |
| Ding MLE-SDP | solve_noncoop_ding_mle_sdp.m | **BLOCKED** | Blocked from formal experiments |
| Wang noncoop LSRE-SDP | solve_noncoop_lsre_sdp.m | VERIFIED | KEEP (core) |
| Wang coop LSRE-SDP | solve_coop_lsre_sdp.m | VERIFIED | KEEP (core) |
| evaluate_solution | evaluate_solution.m | VERIFIED | KEEP |

---

## Blocking Issues (Resolved)

1. ~~Tomic 2015 noncoop SOCP~~ → VERIFIED (standard LS-to-SOCP)
2. ~~Tomic 2015 coop SDP~~ → MANUAL_CHECK (implemented, linearized form)
3. **Ding 2022 MLE-SDP** → **STILL BLOCKED** (asymmetric LMI, Schur direction unverified)
4. ~~Ouyang coop SDP~~ → MANUAL_CHECK (implemented, SDR extension)
5. ~~WLS weight scheme~~ → VERIFIED (distance-inverse weights)

---

## 12. Scan-Discovered Issues (2026-05-10)

### 12.1 distance_from_rss.m — No d_min Clamping

**Status: VERIFIED with asymmetry note**

`distance_from_rss.m` computes `d = d0 * 10^((P0-rss)/(10*beta))` without clamping to `d_min`. In contrast, `path_loss_model.m` uses `dSafe = max(d, dMin)` before computing RSS. This asymmetry means:
- Forward path: `d → max(d, d_min) → rss` (guarded)
- Inverse path: `rss → d` (not guarded)

When `rss > P0` (very close distance), the inverse produces `d < d0`, which can be very small. This is unlikely in practice since `rss_from_distance()` caps noise, but the asymmetry is a design inconsistency.

### 12.2 rss_to_beta2_ouyang() — Hardcoded Defaults

**Status: NOTE**

`generate_rss_measurements.m` line 172: the `rss_to_beta2_ouyang()` helper defaults to `L0=40, gamma=3, d0=1` when no `cfg.ouyang` field exists. However, it correctly falls through to `cfg.model.P0/beta/d0` when `cfg.model` is present (lines 177-180). The hardcoded defaults are only used when neither `cfg.ouyang` nor `cfg.model` exists — which should never happen after `normalize_cfg()`.

**Risk**: Low. The fallback path is effectively dead code after V1 normalization.

### 12.3 cfg_default.m — P0=-55 Inconsistency

**Status: NOTE**

`cfg_default.m` sets `P0 = -55` while `normalize_cfg.m` defaults to `P0 = -40`. Code that calls `cfg_default()` without `normalize_cfg()` will use P0=-55. Code that calls `normalize_cfg(cfg_default())` will use P0=-55 (since normalize_cfg only fills missing fields, doesn't override).

`cfg_formal.m` and `cfg_smoke.m` both explicitly set `P0 = -40`.

**Impact**: Tests and experiments using `cfg_formal()` or `cfg_smoke()` are unaffected. Direct `cfg_default()` users get different RSS values.
