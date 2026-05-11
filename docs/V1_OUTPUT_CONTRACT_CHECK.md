# V1 输出契约检查报告

**检查日期**：2026-05-10
**Gate**：0.5 — 统一 Solver 输出契约
**结论**：全部 6 种正式方法输出结构一致，Gate 0.5 通过

---

## 1. 输出契约定义

所有 solver 必须返回以下 10 个字段：

| # | 字段名 | 类型 | 尺寸 | 说明 |
|---|--------|------|------|------|
| 1 | `method` | char | 1 x L | 方法标识字符串 |
| 2 | `target_pos_est` | double | 2 x n | 估计位置矩阵 |
| 3 | `valid` | logical | 1 x n | 逐目标有效性标记 |
| 4 | `status` | char | 1 x L | 总体状态字符串 |
| 5 | `runtime_sec` | double | 1 x 1 | 总运行时间 |
| 6 | `target_status` | cell | 1 x n | 逐目标状态字符串 |
| 7 | `target_runtime_sec` | double | 1 x n | 逐目标运行时间 |
| 8 | `cvx_status` | cell | 1 x n | 逐目标 CVX 求解状态 |
| 9 | `fail_reason` | char | 1 x L | 失败原因 |
| 10 | `extra` | struct | 1 x 1 | 扩展信息 |

---

## 2. 逐方法字段检查

### 2.1 非协作方法（4 种 CVX + 2 种基线）

| 字段 | noncoop_lls | noncoop_wls | noncoop_ouyang_sdprss | noncoop_tomic_socp | noncoop_lsre_sdp |
|------|-------------|-------------|----------------------|-------------------|-----------------|
| `method` | OK | OK | OK | OK | OK |
| `target_pos_est` | OK | OK | OK | OK | OK |
| `valid` | OK | OK | OK | OK | OK |
| `status` | OK | OK | OK | OK | OK |
| `runtime_sec` | OK | OK | OK | OK | OK |
| `target_status` | OK | OK | OK | OK | OK |
| `target_runtime_sec` | OK | OK | OK | OK | OK |
| `cvx_status` | N/A | N/A | OK | OK | OK |
| `fail_reason` | OK | OK | OK | OK | OK |
| `extra` | OK | OK | OK | OK | OK |

非协作方法输出结构完全一致。

### 2.2 协作方法（修复前 vs 修复后）

| 字段 | coop_lsre_sdp | coop_ouyang_sdprss | coop_tomic_sdp |
|------|---------------|-------------------|----------------|
| `method` | OK | OK | OK |
| `target_pos_est` | OK | OK | OK |
| `valid` | OK | OK | OK |
| `status` | OK | OK | OK |
| `runtime_sec` | OK | OK | OK |
| `target_status` | **修复前缺失 → 修复后 OK** | **修复前缺失 → 修复后 OK** | **修复前缺失 → 修复后 OK** |
| `target_runtime_sec` | **修复前缺失 → 修复后 OK** | **修复前缺失 → 修复后 OK** | **修复前缺失 → 修复后 OK** |
| `cvx_status` | **修复前缺失 → 修复后 OK** | **修复前缺失 → 修复后 OK** | **修复前缺失 → 修复后 OK** |
| `fail_reason` | OK | OK | OK |
| `extra` | OK | OK | OK |

---

## 3. 修复文件清单

| 文件 | 修改内容 |
|------|----------|
| `src/solver/lsre/solve_coop_lsre_sdp.m` | `init_sol` 新增 3 字段；CVX 求解后赋值 `cvx_status`、`target_status`、`target_runtime_sec` |
| `src/solver/sdprss/solve_coop_ouyang_sdprss.m` | 同上 |
| `src/solver/tomic/solve_coop_tomic_sdp.m` | 同上 |
| `src/metrics/normalize_solution.m` | **新建** — 确保 solver 输出符合契约 |
| `tests/test_solver_output_contract.m` | **新建** — 契约验证测试 |

---

## 4. 协作求解器修复细节

### 4.1 init_sol 补全

3 个协作求解器的 `init_sol` 函数新增：

```matlab
sol.target_status = repmat({''}, 1, max(n, 0));
sol.target_runtime_sec = zeros(1, max(n, 0));
sol.cvx_status = repmat({''}, 1, max(n, 0));
```

### 4.2 CVX 求解后赋值

协作求解器为联合优化（所有目标在单个 SDP 中求解），因此：

```matlab
sol.cvx_status = repmat({statusLocal}, 1, nTargets);     % 所有目标共享同一 CVX 状态
sol.target_status = repmat({sol.status}, 1, nTargets);    % 所有目标共享同一总体状态
sol.target_runtime_sec = repmat(sol.runtime_sec, 1, nTargets); % 所有目标共享总运行时间
```

### 4.3 早期返回路径

`init_sol` 已初始化所有字段为默认值（空字符串 / 零），早期返回路径无需额外处理。

---

## 5. normalize_solution.m 功能

| 功能 | 说明 |
|------|------|
| 缺失字段补全 | 为缺失的 10 个契约字段提供默认值 |
| char → cell 转换 | `cvx_status`、`target_status` 若为 char 则转为 cell 数组 |
| 尺寸对齐 | 确保所有 cell/向量字段长度 = nTargets |
| NaN/Inf 检测 | 将非有限估计值的目标标记为 `valid = false` |

---

## 6. cfg_formal.m 验证

| 检查项 | 结果 |
|--------|------|
| 正式方法数量 = 6 | OK |
| 封锁方法数量 = 3 | OK |
| 封锁方法不在正式列表中 | OK |
| Ding MLE-SDP 硬阻断（error()） | OK |

正式方法列表：
1. `noncoop_lls` — 线性最小二乘基线
2. `noncoop_wls` — 加权最小二乘基线
3. `noncoop_ouyang_sdprss` — Ouyang 2010 SDP-RSS 基线
4. `noncoop_tomic_socp` — Tomic 2015 SOCP 基线
5. `noncoop_lsre_sdp` — LSRE-SDP 非协作（论文核心）
6. `coop_lsre_sdp` — LSRE-SDP 协作（论文核心）

封锁方法列表：
1. `noncoop_ding_mle_sdp` — 公式错误，硬阻断
2. `coop_ouyang_sdprss` — 协作扩展未验证
3. `coop_tomic_sdp` — 协作形式未验证

---

## 7. 对下游的影响

| 下游模块 | 影响 |
|----------|------|
| `evaluate_solution.m` | 现在可正确统计协作方法的 `cvx_failure_rate` 和逐目标状态 |
| `exp_formal_utils.m` 的 `run_methods` | 无变化，已使用 `sol.status`、`sol.valid` |
| 结果汇总表 | 协作方法的运行时间统计现在可正确提取 |
| 调试诊断 | 协作方法现在有逐目标状态信息 |

---

## 8. Gate 0.5 评估

| 检查项 | 状态 |
|--------|------|
| 6 种正式方法输出结构一致 | PASS |
| 3 种协作方法已补全缺失字段 | PASS |
| normalize_solution.m 存在且功能正确 | PASS |
| test_solver_output_contract.m 存在 | PASS |
| cfg_formal 方法列表正确 | PASS |
| Ding MLE-SDP 硬阻断有效 | PASS |
| 无公式变更 | PASS（仅添加状态/时间字段） |
| 无 CVX 约束变更 | PASS |

**Gate 0.5 通过。** 所有 solver 输出现在符合统一契约，可进入正式实验。
