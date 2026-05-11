# FORMAL_METHODS

**审计日期**：2026-05-10

---

## Included in formal experiments

| Method ID | Solver file | Category | CVX? | Status | Notes |
|---|---|---|---|---|---|
| `noncoop_lls` | `src/solver/baseline/solve_noncoop_lls.m` | Non-coop baseline | No | OK | Linear least squares, anchor differencing |
| `noncoop_wls` | `src/solver/baseline/solve_noncoop_wls.m` | Non-coop baseline | No | OK | Weighted LS, weight = 1/d^2 |
| `noncoop_ouyang_sdprss` | `src/solver/sdprss/solve_noncoop_ouyang_sdprss.m` | Non-coop traditional | Yes (SDP) | OK | Ouyang 2010 SDP-RSS relaxation |
| `noncoop_tomic_socp` | `src/solver/tomic/solve_noncoop_tomic_socp.m` | Non-coop traditional | Yes (SOCP) | OK | Tomic 2015 SOCP relaxation |
| `noncoop_lsre_sdp` | `src/solver/lsre/solve_noncoop_lsre_sdp.m` | Non-coop core | Yes (SDP) | OK | **论文主方法** — LSRE-SDP, Schur complement [v,1;1,u]>=0 |
| `coop_lsre_sdp` | `src/solver/lsre/solve_coop_lsre_sdp.m` | Coop core | Yes (SDP) | OK | **论文主方法** — 协作 LSRE-SDP, AT+TT 联合优化 |

---

## Excluded from formal experiments

| Method ID | Solver file | Reason | Future work? |
|---|---|---|---|
| `noncoop_ding_mle_sdp` | `src/solver/ding/solve_noncoop_ding_mle_sdp.m` | Schur complement direction error: minimizes d^2/||x-a||^2 instead of ||x-a||^2/d^2. Produces RMSE=277 on 10x10m smoke test. | No — formula defect, not a V2 feature |
| `coop_ouyang_sdprss` | `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | Cooperative extension derived from non-coop structure, not verified against Ouyang 2010 paper | Possible — if verified against paper |
| `coop_tomic_sdp` | `src/solver/tomic/solve_coop_tomic_sdp.m` | Cooperative linearized SDP form not verified against Tomic 2015 paper | Possible — if verified against paper |

---

## Backward-compatibility wrappers (not methods)

| Function | File | Forwards to | Not in cfg.exp.methods |
|---|---|---|---|
| `solve_noncoop_ls` | `src/solver/solve_noncoop_ls.m` | `solve_noncoop_lls` | Correct |
| `solve_noncoop_sdp` | `src/solver/solve_noncoop_sdp.m` | `solve_noncoop_ouyang_sdprss` | Correct |

---

## Method dispatch path

```
cfg.exp.methods (6 methods)
    → exp_formal_utils('run_methods', ...)
        → dispatch_solver(method, ...)
            → solve_*(net, meas, edges, cfg)
                → evaluate_solution(sol, net, cfg, edges)
```

All 6 formal methods share the same input signature `(net, meas, cfg)` or `(net, meas, edges, cfg)` and produce structurally compatible output (`method`, `target_pos_est`, `valid`, `status`, `runtime_sec`).

---

## Formal experiment suite

| Experiment | Sweep variable | Default values | File |
|---|---|---|---|
| Exp 1 | Shadowing noise σ | [1,2,3,4,5,6] dB | `experiments/core/exp_core_sigma_sweep.m` |
| Exp 2 | Anchor count | [4,6,8,12,16] | `experiments/core/exp_core_anchor_count_sweep.m` |
| Exp 3 | Target count | [5,10,15,20] | `experiments/core/exp_core_target_count_sweep.m` |
| Exp 4 | Communication range | [20,30,40,50,60,70] m | `experiments/core/exp_core_comm_range_sweep.m` |

Each experiment runs n_mc=30 Monte Carlo trials per sweep point, per method.
