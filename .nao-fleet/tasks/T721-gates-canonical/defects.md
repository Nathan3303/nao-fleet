# 缺陷台账 · T721

## DEF-721-01 · canonical 值 `未跑`/`未适用` 无法解析

| 字段 | 内容 |
| :--- | :--- |
| 缺陷 ID | DEF-721-01 |
| 标题 | canonical「门禁结果」行值 `未跑`/`未适用` 被丢弃并回退启发式 |
| 严重度 / 优先级 | 严重 / P1 |
| 发现版本 | `cdea0a6`（QA 初验报告 `3b4bfea`） |
| 状态 | **Closed**（Fixed 已复验） |
| 修复提交 | `0429780` |
| 复验 HEAD | `0429780` |
| 关联 AC | AC1 / AC2 / AC3 |

### 复现（修复前 `cdea0a6`）

1. `qa-verify.md` 写 `- 门禁结果：repro=未跑`（或 `docs-build=未适用`）。
2. 跑 `workbench acceptance <任务>` / `--json`。
3. 实际：中文值段被丢弃，回退启发式（`repro` 缺文件 → `❌`/`missing`；`docs-build` → `未核（人工）`/`unverified`，`line/raw=null`）。
4. 预期：文本 `未核（未跑）`；JSON `status=not_run, value=null, source=canonical, line=<真实行号>, raw=<原段>`。

### 根因

`.agents/scripts/fleet/lib/workbench.sh:170` 段正则值捕获 `[A-Za-z0-9_-]+` 排除中文，`na|n-a|未跑|未适用` 分支对中文不可达；`tests/t4/cases/94-workbench.sh` 未覆盖中文值。

### 修复

`0429780`：`workbench.sh` 值捕获改为 `[^[:space:]=]+`（支持中文 `未跑`/`未适用`，非法中文值走 invalid 不回退，保留原段 raw）；`case 94` 增 T989/T990 夹具与文本+JSON 断言并纳入变异。仅改 2 文件（`workbench.sh` + `case 94`），未动文档/qa-verify。

### 复验证据（HEAD=0429780）

- T909 `check=0 · docs-build=未适用 · repro=未跑 · regression-test=0`：
  - 文本：`gates：check ✅ · docs-build 未核（未跑） · repro 未核（未跑） · regression-test ✅`
  - JSON：`repro={status:not_run,value:null,source:canonical,file:qa-verify.md,line:2,raw:repro=未跑}`；`docs-build` 同形 `raw=docs-build=未适用`。
- T910 `repro=未跑`：文本 `repro 未核（未跑）`；JSON `not_run/canonical/line=2/raw=repro=未跑`。
- T912 `check=0 · repro=失败`：文本 `repro 未核（格式无效）`；JSON `status=invalid,source=canonical,value=null,line=2,raw=repro=失败`（不回退），`check` 正常 ✅。
- T903 `repro=na` / T908 `repro=NA`：仍 `未核（未跑）`/`not_run`。
- `--case 94`：RESULT PASS · PASS=681 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0。
- 其它门禁：`check` rc=0（roles=7 files=131）· `check:agents` rc=0 · case 95 PASS 151 · 62 PASS 196 · 06 PASS 399（NOTE=2 白名单）· docs build/check:links rc=0 · user-view-check rc=0（38 文件）；无 canonical 基线 T906/T907 与 `cdea0a6^` 逐字 IDENTICAL。

### 生命周期

New（初验）→ Open → Fixed（`0429780`）→ Verify（QA 独立复验通过）→ **Closed**
