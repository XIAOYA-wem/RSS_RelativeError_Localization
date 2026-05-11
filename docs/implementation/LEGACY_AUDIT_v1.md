# LEGACY AUDIT v1

> Generated: 2026-05-09
> Purpose: Classify every existing project file with a V1 action tag before any code changes.
> Action tags: KEEP / REPAIR / WRAP / RENAME / MIGRATE / LEGACY / ARCHIVE_RESULT / DELETE_GENERATED / V2 / MANUAL_CHECK

---

## Action Tag Legend

| Tag | Meaning |
|---|---|
| KEEP | Already satisfies V1 contract, no change needed |
| REPAIR | Exists but needs fixes to meet V1 contract |
| WRAP | Keep old entry point, internal call routes to new implementation |
| RENAME | Rename to clearer V1 name, keep wrapper at old path |
| MIGRATE | Move to new directory with updated imports |
| LEGACY | Move to legacy/, not used in formal V1 experiments |
| ARCHIVE_RESULT | Move old outputs to results/legacy_pre_v1/ |
| DELETE_GENERATED | Remove only regenerable intermediate artifacts |
| V2 | Not implemented in V1, documented in V2 notes |
| MANUAL_CHECK | Requires human verification of formula or semantics |

---

## 1. Top-Level Scripts

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| startup.m | Add MATLAB paths, ensure results/ | Missing new V1 subdirs: src/graph, src/solver/baseline, src/solver/sdprss, src/solver/tomic, src/solver/ding, src/solver/lsre, src/plotting | REPAIR | Same path | Yes (infra) | Must add all V1 paths |
| run_smoke.m | Smoke test runner | Uses cfg_default with 15x15 area; acceptable for smoke | REPAIR | Same path | No | Update to use cfg_smoke once created |
| run_mc.m | Delegates to run_montecarlo | Only runs noncoop LS; not V1 pipeline | WRAP | Same path | No | Wrap to call new experiment entry or keep as legacy quick-test |
| run_smoke.m | Smoke test entry | Works but uses old default cfg | KEEP | Same path | No | Smoke can use small cfg |
| plot_all.m | Delegates to plot_all_figures | Thin wrapper | WRAP | Same path | No | Route to new plotting entry |
| test_env.m | MATLAB version check | Very minimal, no CVX check | REPAIR | Same path | No | Add CVX and path checks |
| times.m | Calls run_formal_experiment_pack | Uses old cfg defaults | WRAP | Same path | No | Wrap to V1 experiment pack |

## 2. Config Files

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| config/cfg_default.m | Default config | Uses cfg.sim.side=15, P0=-55, beta=2; old field naming (cfg.sim.*) | REPAIR | Same path | Yes | Must add V1 fields (cfg.area, cfg.dim, cfg.model.P0=-40, cfg.model.beta=4, layouts, graph, cvx, io); keep backward compat aliases |
| config/sweep_sigma.m | Sigma sweep config | Uses cfg.sim.sigma_list | REPAIR | Same path | No | Update to output V1 cfg |
| config/sweep_anchors.m | Anchor sweep config | Placeholder (empty struct) | LEGACY | experiments/legacy/ | No | Not used in V1 |
| config/sweep_network_scale.m | Network scale sweep | Placeholder (empty struct) | LEGACY | experiments/legacy/ | No | Not used in V1 |
| config/cfg_formal.m | Does not exist | N/A | NEW | config/cfg_formal.m | Yes | V1 formal 100x100 config |
| config/cfg_smoke.m | Does not exist | N/A | NEW | config/cfg_smoke.m | No | Small fast test config |
| config/cfg_demo.m | Does not exist | N/A | NEW | config/cfg_demo.m | No | 100x100 small-scale, visual |
| config/normalize_cfg.m | Does not exist | N/A | NEW | config/normalize_cfg.m | Yes (infra) | Config normalization & validation |

## 3. Source: src/sim/

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| src/sim/generate_network.m | Network geometry generator | Only supports boundary_uniform anchors (hardcoded templates for 4/8/12/16/20), random_uniform targets, uses cfg.sim.side=15 | REPAIR | Same path | Yes | Must support 5 anchor layouts + 4 target layouts; use cfg.area=[0 100;0 100]; delegate to generate_anchor_positions + generate_target_positions |
| src/sim/generate_anchor_positions.m | Does not exist | N/A | NEW | src/sim/generate_anchor_positions.m | Yes | Supports boundary_uniform, random_uniform, circle, clustered, grid |
| src/sim/generate_target_positions.m | Does not exist | N/A | NEW | src/sim/generate_target_positions.m | Yes | Supports random_uniform, clustered, edge_biased, outside_anchor_hull |
| src/sim/build_edges.m | Edge builder | Uses cfg.coop.* naming (old); outputs meas struct (not edges struct) | REPAIR | Same path | Yes | Must output edges struct per V1 contract; use cfg.graph.* naming |
| src/sim/generate_rss_measurements.m | RSS generator | Calls build_edges internally; generates both AT and TT RSS in full matrices | REPAIR | Same path | Yes | Must accept (net, edges, cfg) signature; separate edge building from RSS generation |
| src/sim/build_circle_anchor_network.m | Circle layout helper | Single-target only, used for Ouyang baseline | KEEP | Same path | No | Helper for circle anchor layout |

## 4. Source: src/model/

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| src/model/rss_from_distance.m | Forward RSS model | Correct formula: rss_mean + sigma_db*randn | KEEP | Same path | Yes | |
| src/model/distance_from_rss.m | Distance inversion | Correct formula: d0*10^((P0-rss)/(10*beta)) | KEEP | Same path | Yes | |
| src/model/path_loss_model.m | Noiseless RSS | Correct formula: P0 - 10*beta*log10(d/d0) | KEEP | Same path | Yes | |

## 5. Source: src/solver/

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| src/solver/solve_noncoop_ls.m | Linearized LS solver | Working but no unified sol output (missing status, runtime, valid per target) | REPAIR | MIGRATE to src/solver/baseline/solve_noncoop_lls.m + WRAP at old path | Yes | Rename to LLS; add unified sol contract |
| src/solver/solve_noncoop_wls.m | WLS solver | PLACEHOLDER: error('NotImplemented') | REPAIR | MIGRATE to src/solver/baseline/solve_noncoop_wls.m + WRAP | Yes | Must implement WLS with distance-based weights |
| src/solver/solve_noncoop_sdp.m | Ouyang 2010 noncoop SDP | Working, single-target CVX; uses path-loss convention (L0, gamma) | REPAIR | MIGRATE to src/solver/sdprss/solve_noncoop_ouyang_sdprss.m + WRAP | Yes | Rename per V1; unify sol output; verify RSS/path-loss conversion |
| src/solver/solve_noncoop_lsre_sdp.m | Wang 2019 noncoop LSRE-SDP | Working, per-target CVX | REPAIR | MIGRATE to src/solver/lsre/solve_noncoop_lsre_sdp.m + WRAP | Yes | Add unified sol contract fields |
| src/solver/solve_coop_lsre_sdp.m | Wang 2019 coop LSRE-SDP | Working, global CVX with anchor reachability check | REPAIR | MIGRATE to src/solver/lsre/solve_coop_lsre_sdp.m + WRAP | Yes | Add unified sol contract fields |
| src/solver/sdprss/solve_coop_ouyang_sdprss.m | Does not exist | N/A | NEW | src/solver/sdprss/solve_coop_ouyang_sdprss.m | Yes | Ouyang 2010 cooperative SDP baseline |
| src/solver/tomic/solve_noncoop_tomic_socp.m | Does not exist | N/A | NEW | src/solver/tomic/solve_noncoop_tomic_socp.m | MANUAL_CHECK | Tomic 2015 noncoop SOCP; formula needs human verification |
| src/solver/tomic/solve_coop_tomic_sdp.m | Does not exist | N/A | NEW | src/solver/tomic/solve_coop_tomic_sdp.m | MANUAL_CHECK | Tomic 2015 coop SDP; formula needs human verification |
| src/solver/ding/solve_noncoop_ding_mle_sdp.m | Does not exist | N/A | NEW | src/solver/ding/solve_noncoop_ding_mle_sdp.m | MANUAL_CHECK | Ding 2022 MLE-SDP; formula has known issues per KNOWLEDGE (asymmetric LMI) |

## 6. Source: src/metrics/

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| src/metrics/evaluate_solution.m | Evaluate localization quality | Missing valid_mask, failure_rate, success_rate, cvx_failure_rate, graph_failure_rate | REPAIR | Same path | Yes | Must output full stats contract per V1 |
| src/metrics/calc_rmse.m | RMSE calculator | Silently filters NaN; doesn't report valid count or failure count | REPAIR | Same path | Yes | Must return valid_count, failure_count alongside rmse |
| src/metrics/calc_cdf.m | CDF calculator | PLACEHOLDER: error('NotImplemented') | REPAIR | Same path | Yes | Must implement empirical CDF |
| src/metrics/summarize_runs.m | MC run summarizer | PLACEHOLDER: error('NotImplemented') | REPAIR/RENAME | src/metrics/summarize_method_results.m + src/metrics/summarize_experiment_results.m | Yes | Must implement aggregation |

## 7. Source: src/utils/

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| src/utils/cvx_check.m | CVX availability check | Working | KEEP | Same path | Yes (infra) | |
| src/utils/set_seed.m | Random seed setter | Working | KEEP | Same path | Yes (infra) | |
| src/utils/ensure_dir.m | Directory creator | Working | KEEP | Same path | Yes (infra) | |
| src/utils/make_run_id.m | Run ID generator | Currently in src/io/ | MIGRATE | src/utils/make_run_id.m | Yes (infra) | Move from src/io/ |

## 8. Source: src/io/

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| src/io/make_run_id.m | Run ID generator | Working | MIGRATE | src/utils/make_run_id.m | Yes | Keep wrapper at old path |
| src/io/save_results.m | Result saver | Working but saves flat to results/ | REPAIR | Same path | Yes | Must save to results/raw/ with structured subdirs |
| src/io/load_results.m | Result loader | Working | REPAIR | Same path | Yes | Must support new results/ structure |

## 9. Tests

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| tests/test_smoke.m | Coop data path smoke | Uses cfg_default (15x15); works | REPAIR | Same path | No | Update to use cfg_smoke |
| tests/test_noncoop_solver.m | Noncoop solver contract | Tests LS and LSRE-SDP only | REPAIR | Same path | No | Must add LLS/WLS/Ouyang/Tomic/Ding contract tests |
| tests/test_coop_solver.m | Coop solver contract | Tests coop LSRE-SDP only | REPAIR | Same path | No | Must add coop Ouyang/Tomic contract tests |
| tests/test_formal_experiment_pack_smoke.m | Experiment pack smoke | Uses old cfg with n_mc=1 | REPAIR | Same path | No | Update to V1 experiment pack |
| tests/test_cfg_normalize.m | Does not exist | N/A | NEW | tests/test_cfg_normalize.m | No | Test normalize_cfg |
| tests/test_layout_generation.m | Does not exist | N/A | NEW | tests/test_layout_generation.m | No | Test anchor/target layouts |
| tests/test_edges.m | Does not exist | N/A | NEW | tests/test_edges.m | No | Test edge generation |
| tests/test_rss_model.m | Does not exist | N/A | NEW | tests/test_rss_model.m | No | Test RSS monotonicity + inversion |
| tests/test_solvers_contract.m | Does not exist | N/A | NEW | tests/test_solvers_contract.m | No | Unified solver output contract test |
| tests/test_metrics_failure_handling.m | Does not exist | N/A | NEW | tests/test_metrics_failure_handling.m | No | Verify failure not hidden |

## 10. Experiments

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| experiments/exp01_noncoop_sigma.m | Noncoop sigma sweep | Uses old cfg/sweep_sigma/run_montecarlo pipeline | LEGACY | experiments/legacy/ | No | Replaced by exp_core_sigma_sweep |
| experiments/exp02_noncoop_anchors.m | Noncoop anchor sweep | Similar old pipeline | LEGACY | experiments/legacy/ | No | Replaced by exp_core_anchor_count_sweep |
| experiments/exp03_coop_sigma.m | Coop sigma sweep | Old pipeline | LEGACY | experiments/legacy/ | No | Replaced by core experiments |
| experiments/exp04_coop_density.m | Coop density sweep | Old pipeline | LEGACY | experiments/legacy/ | No | Replaced by cooperation experiments |
| experiments/exp05_ouyang2010_noncoop_sdp_single_scene.m | Ouyang single scene | Baseline verification | LEGACY | experiments/legacy/ | No | Keep as baseline verification |
| experiments/exp06_ouyang2010_fig2_sigma.m | Ouyang fig2 reproduction | Baseline reproduction | LEGACY | experiments/legacy/ | No | Ouyang reproduction material |
| experiments/exp07_ouyang2010_fig3_anchors.m | Ouyang fig3 reproduction | Baseline reproduction | LEGACY | experiments/legacy/ | No | Ouyang reproduction material |
| experiments/exp08_formal_sigma_sweep.m | Formal sigma sweep | Uses old method list (4 methods); old cfg.sim.* naming | MIGRATE | experiments/core/exp_core_sigma_sweep.m | Yes | Expand to 9 V1 methods; use V1 cfg |
| experiments/exp09_formal_targets_sweep.m | Formal targets sweep | Similar to exp08 | MIGRATE | experiments/core/exp_core_target_count_sweep.m | Yes | |
| experiments/exp10_formal_comm_range_sweep.m | Formal comm range sweep | Similar | MIGRATE | experiments/core/exp_core_comm_range_sweep.m | Yes | |
| experiments/exp11_formal_anchor_deployment_sweep.m | Formal anchor deployment | Similar | MIGRATE | experiments/deployment/exp_anchor_layout_comparison.m | Yes | |
| experiments/exp_formal_utils.m | Shared experiment helpers | Only supports 4 methods; needs 9 | REPAIR | Same or experiments/common/ | Yes | Add all V1 method dispatchers |
| experiments/run_formal_experiment_pack.m | Experiment pack runner | Calls exp08-11 | WRAP | Same path | Yes | Route to new V1 experiment pack |
| experiments/run_montecarlo.m | MC pipeline (noncoop LS only) | Only runs LS; old cfg naming | LEGACY | experiments/legacy/ | No | Replaced by new MC infrastructure |
| experiments/core/ | Does not exist | N/A | NEW | experiments/core/ | Yes | Core experiment scripts |
| experiments/deployment/ | Does not exist | N/A | NEW | experiments/deployment/ | Yes | Deployment experiment scripts |
| experiments/algorithms/ | Does not exist | N/A | NEW | experiments/algorithms/ | Yes | Algorithm comparison scripts |
| experiments/cooperation/ | Does not exist | N/A | NEW | experiments/cooperation/ | Yes | Cooperation experiment scripts |
| experiments/stability/ | Does not exist | N/A | NEW | experiments/stability/ | Yes | Stability experiment scripts |
| experiments/demo/ | Does not exist | N/A | NEW | experiments/demo/ | No | Demo scripts |
| experiments/legacy/ | Does not exist | N/A | NEW | experiments/legacy/ | No | Archived old experiments |

## 11. Plotting

| File | Current Role | Issues | V1 Action | New Location/Entry | In Formal Exp? | Notes |
|---|---|---|---|---|---|---|
| plotting/plot_topology.m | Topology plot | Working but only shows anchors + targets + optional LS est | REPAIR | src/plotting/plot_topology.m | No | Must show AT/TT edges, error lines, legend |
| plotting/plot_rmse_vs_sigma.m | RMSE vs sigma | Old pipeline | WRAP | Route to plot_rmse_curve.m | Yes | |
| plotting/plot_rmse_vs_anchors.m | RMSE vs anchors | Old pipeline | WRAP | Route to plot_rmse_curve.m | Yes | |
| plotting/plot_formal_rmse_vs_sigma.m | Formal RMSE vs sigma | Works with exp08 output | WRAP | Route to plot_rmse_curve.m | Yes | |
| plotting/plot_formal_rmse_vs_targets.m | Formal RMSE vs targets | Similar | WRAP | Route to plot_rmse_curve.m | Yes | |
| plotting/plot_formal_rmse_vs_comm_range.m | Formal RMSE vs comm range | Similar | WRAP | Route to plot_rmse_curve.m | Yes | |
| plotting/plot_formal_rmse_vs_anchor_deployment.m | Formal RMSE vs deployment | Similar | WRAP | Route to plot_rmse_curve.m | Yes | |
| plotting/plot_cdf_comparison.m | CDF comparison | May be placeholder or incomplete | REPAIR | src/plotting/plot_cdf_comparison.m | Yes | Must read V1 error data |
| plotting/plot_ouyang_fig2_sigma.m | Ouyang fig2 | Baseline reproduction | LEGACY | plotting/legacy/ | No | Ouyang reproduction |
| plotting/plot_ouyang_fig3_anchors.m | Ouyang fig3 | Baseline reproduction | LEGACY | plotting/legacy/ | No | Ouyang reproduction |
| plotting/plot_all_figures.m | Plot all | Wrapper | WRAP | Same path | No | Route to new plotting |
| plotting/plot_topology_ls_sdp_compare.m | LS vs SDP topology | Old comparison | LEGACY | plotting/legacy/ | No | |
| src/plotting/ | Does not exist | N/A | NEW | src/plotting/ | Yes | V1 unified plotting functions |

## 12. Results

| File/Dir | Current Role | Issues | V1 Action | Notes |
|---|---|---|---|---|
| results/*.mat (79 files) | Old experiment outputs | Pre-V1; cannot be used as thesis evidence | ARCHIVE_RESULT | Move to results/legacy_pre_v1/ |
| results/*.csv, *.png, *.md | Old experiment outputs | Same | ARCHIVE_RESULT | Move to results/legacy_pre_v1/ |
| results/teacher_report_pack/ | Teacher report | Pre-V1 | ARCHIVE_RESULT | Move to results/legacy_pre_v1/teacher_report_pack/ |
| results/raw/ | Does not exist | N/A | NEW | V1 raw .mat results |
| results/tables/ | Does not exist | N/A | NEW | V1 CSV tables |
| results/figures/ | Does not exist | N/A | NEW | V1 figures |
| results/reports/ | Does not exist | N/A | NEW | V1 markdown reports |

## 13. Documentation

| File | Current Role | Issues | V1 Action | Notes |
|---|---|---|---|---|
| docs/development/* | Development docs | Pre-V1; may conflict with V1 | KEEP but mark pre-v1 if outdated | Do not delete; add migration notes |
| docs/KNOWLEDGE_clean.md | Knowledge base | Theoretical background | KEEP | Reference only, not coding instructions |
| docs/CODEX_IMPLEMENTATION_PROMPT_v1.md | V1 implementation spec | Authoritative | KEEP | |
| docs/implementation/LEGACY_AUDIT_v1.md | This file | N/A | KEEP | |
| docs/implementation/FORMULA_AUDIT_v1.md | Does not exist | N/A | NEW | Formula verification |
| docs/implementation/MIGRATION_NOTES_v1.md | Does not exist | N/A | NEW | Migration documentation |
| docs/implementation/V1_METHOD_REGISTRY.md | Does not exist | N/A | NEW | Method registry |
| docs/implementation/V1_EXPERIMENT_REGISTRY.md | Does not exist | N/A | NEW | Experiment registry |
| docs/implementation/NOT_IMPLEMENTED_IN_V1_REPORT.md | Does not exist | N/A | NEW (conditional) | Only if V1 methods cannot be reliably implemented |

---

## Summary Statistics

| Category | Count |
|---|---|
| KEEP | 7 |
| REPAIR | 22 |
| WRAP | 10 |
| MIGRATE | 6 |
| LEGACY | 14 |
| NEW | 28+ |
| ARCHIVE_RESULT | ~80 files |
| MANUAL_CHECK | 3 (Tomic SOCP, Tomic SDP, Ding MLE-SDP) |
| V2 | N/A (documented in V1 scope exclusions) |

---

## Blocking Issues for Phase 3 (FORMULA_AUDIT)

1. **Tomic 2015 SOCP**: KNOWLEDGE confirms the ML->LS->SOCP pipeline exists but does not provide the exact CVX-ready formulation. Must verify against Tomic 2015 paper card or original paper.
2. **Tomic 2015 coop SDP**: Similar issue. KNOWLEDGE confirms existence but exact SDP constraints need verification.
3. **Ding 2022 MLE-SDP**: KNOWLEDGE explicitly warns about asymmetric LMI issues in the original paper. Cannot implement without formula correction.
4. **Ouyang coop SDP**: The noncoop version exists. The cooperative extension needs derivation from the Ouyang 2010 framework.
5. **WLS weight choice**: No authoritative formula in KNOWLEDGE; must choose and document a reasonable weight scheme.
