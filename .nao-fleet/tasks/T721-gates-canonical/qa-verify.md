# QA 独立验收报告 · T721（QA 门禁标准行 + workbench acceptance gates 可核解析）

- 任务：T721 · Issue #558 · PR #559（Draft）· 分支 `feat/558-t721`
- 初验被测提交：`cdea0a6`（8 files changed, 427 insertions(+), 34 deletions(-)）
- **复验被测提交：`0429780`**（修复 DEF-721-01：仅 `.agents/scripts/fleet/lib/workbench.sh` + `tests/t4/cases/94-workbench.sh`，2 files changed, 50 insertions(+), 2 deletions(-)）
- 环境：Linux 7.3.8-4-omarchy · GNU bash 5.3.20(1)-release · node v24.22.3 · git 2.56.1
- 角色：qa（独立验收；未改功能代码）
- 门禁结果：`- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0`

## ① 跑了什么命令（逐字）

```bash
git show --stat 0429780
git diff --name-only 3b4bfea 0429780 -- .agents/checklists/qa.md apps/document README.md .nao-fleet/tasks/T721-gates-canonical/qa-verify.md

export NAO_SKILLS="$PWD" NAO_FLEET="$PWD"
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --case 94
bash tests/t4/run.sh --case 95
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 06
npm run docs:build
(cd apps/document && npm run check:links)
node apps/user-view-check/check.mjs

bash /tmp/t721-qa-fixture.sh        # QA 独立夹具 T901–T911 + JSON + D9 + 基线 diff（复验重跑）
# T912 非法中文值补充夹具：- 门禁结果：check=0 · repro=失败
git archive cdea0a6^ .agents/scripts | tar -x -C /tmp/t721-baseline   # 无 canonical 基线对比
```

## ② 实测数字（复验 HEAD=0429780）

| 项 | 结果 |
| :--- | :--- |
| 修复 diff 范围 | 仅 `workbench.sh` + `case 94`（2 files, +50 −2）；文档/`qa-verify.md` 未动（`git diff --name-only 3b4bfea 0429780 -- …` 空） |
| `check` | rc=0 · `check: OK · roles=7 · files=131` |
| `npm run check:agents` | rc=0 |
| `--case 94` | **RESULT: PASS** · PASS=681 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（白名单 0） |
| `--case 95` | **RESULT: PASS** · PASS=151 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（白名单 0） |
| `--case 62` | **RESULT: PASS** · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（白名单 0） |
| `--case 06` | **RESULT: PASS** · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2） |
| 文档站 `build` | rc=0（`build complete in 4.34s`） |
| 文档站 `check:links` | rc=0（扫描 121 个文件 · html 39 · 校验 311 个资源属性 · 外链 0 处） |
| `user-view-check` | rc=0（扫描 38 个文件，零裸写机制路径） |
| 基线抽检（无 canonical） | T906 与 cdea0a6^ **逐字 IDENTICAL**；T907（普通叙述防误命中）**逐字 IDENTICAL** |
| 独立夹具 T901–T912 | 全部 rc=0，无崩溃；中文值/非法中文值已符合文档 |

### 复验：中文值/非法中文值/英文 na（独立夹具）

- T909 `- 门禁结果：check=0 · docs-build=未适用 · repro=未跑 · regression-test=0`
  - 文本：`gates：check ✅ · docs-build 未核（未跑） · repro 未核（未跑） · regression-test ✅`
  - JSON `repro`：`status=not_run, value=null, source=canonical, file=qa-verify.md, line=2, raw=repro=未跑`
  - JSON `docs-build`：`status=not_run, value=null, source=canonical, file=qa-verify.md, line=2, raw=docs-build=未适用`
- T910 `- 门禁结果：repro=未跑`
  - 文本：`repro 未核（未跑）`；JSON：`status=not_run, value=null, source=canonical, line=2, raw=repro=未跑`
- T912 `- 门禁结果：check=0 · repro=失败`
  - 文本：`gates：check ✅ · docs-build 未核（人工） · repro 未核（格式无效） · regression-test 未核（人工）`
  - JSON `repro`：`status=invalid, value=null, source=canonical, file=qa-verify.md, line=2, raw=repro=失败`（不回退）
- T903 `repro=na` / T908 `repro=NA`：仍为 `未核（未跑）` / `not_run`（英文 na 不回归）
- 其余：T901 全 0、T902 check=2 ❌、T904 check=abc invalid、T905 缺 repro 回退 ✅、T906 旧口径、T907 叙述防误命中、T908 重复取首/多行取首/未知忽略；D9 讨论三 gate JSON 均符合预期。
- 变异：`case 94` 内含去 canonical 判定（含新增 T989 中文夹具断言）与去 repro 回退两组变异断言，PASS=681；初验另独立复跑同两组变异均已证必红。

## 缺陷（闭环）

### DEF-721-01 · canonical 值 `未跑`/`未适用` 无法解析 —— **Closed / Fixed（HEAD=0429780 复验通过）**

- 初验发现：`cdea0a6` 的 `workbench.sh:170` 值捕获 `[A-Za-z0-9_-]+` 排除中文，`未跑`/`未适用` 被回退为启发式；初验报告 commit `3b4bfea`。
- 修复：`0429780` 将值捕获改为 `[^[:space:]=]+`（支持中文 `未跑`/`未适用`，非法中文值走 invalid 不回退，raw 保留原段）；`case 94` 增 T989/T990 夹具及文本+JSON 断言。
- 复验证据：见上节 T909/T910/T912 与 `--case 94` PASS=681；缺陷已闭环（详见 `defects.md`）。

## 逐 AC 结论（复验 HEAD=0429780）

| AC | 结论 | 依据 |
| :--- | :--- | :--- |
| **AC1** | **PASS** | canonical 全 0 → 全 ✅；`check=2` → ❌；`repro=na` 及中文 `未跑`/`未适用` → `未核（未跑）`；非法值 `check=abc`/`repro=失败` → `未核（格式无效）` 不崩且其它 gate 正常；缺项回退启发式；无 canonical 与 `cdea0a6^` 逐字一致；普通叙述不误命中；重复 gate/多行/变体符合规则；`--case 94` PASS 681。 |
| **AC2** | **PASS** | `acceptance --json` 合法单对象含 `gates_evidence` 六字段；canonical 真实 line/value 整数（或 not_run/invalid null）/raw 原段；`repro=未跑`/`docs-build=未适用` 为 `not_run/canonical/line=2/raw`；非法中文 `repro=失败` 为 `invalid/canonical` 不回退；heuristic `value=null`、无证据 `none/unverified`、缺产物 `missing`；与文本状态一致；旧 `schema:1` 键与语义不变；`--case 95`/`62` 不回归。 |
| **AC3** | **PASS** | 文档与实现已逐字一致（`未跑`/`未适用` 现已被实现支持）；检查表 `qa.md`、参考页 `/reference/workbench`、`05-task-runtime`、README 的 canonical 格式/映射/回退规则/`gates_evidence` 字段表齐全；用户视角 `$NAO_SKILLS`；`user-view-check` rc=0（38 文件）；文档站 `build` rc=0 / `check:links` rc=0（121 文件）。 |
| **AC4** | **PASS** | `check` rc=0（roles=7 files=131）· `check:agents` rc=0 · case 94/95/62/06 全 PASS（SKIP=0 DEGRADE=0，case 06 NOTE=2 白名单）· 文档站 build/check:links rc=0 · user-view-check rc=0 · 变异 ≥2 组 · functions.txt 375 守恒（case 06 三向守恒 PASS）；全量归发版前未跑。 |
| **AC5** | **PASS（归档行待 PM 合前提交）** | 既有 acceptance/draft/stale/release 抽检不回归（case 94/95 PASS，基线无 canonical 逐字一致）；PR #559 正文含「文档同步」与 `Closes #558`；`task-archive.md` 暂未含 T721 归档行，按派单由 PM 合前提交。 |

## ③ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：按任务约定归发版前，本轮未跑、未并行全量。
- 真 `pi` / 真 `herdr` 集成：仅 workbench 只读解析验证，不在目标门禁范围；由全量发版前覆盖。
- 视觉/UI 呈现：本任务无 UI 呈现改动，不适用。
- 归档行：未在本分支，待 PM 合前提交（派单已声明）。

## ④ 放行 / 不放行

**放行。** DEF-721-01 已修复并在 HEAD=`0429780` 复验闭环：中文 `未跑`/`未适用` 文本与 JSON 均正确映射 `未核（未跑）`/`not_run/canonical`，非法中文走 `invalid` 不回退，英文 `na` 与既有行为不回归；AC1–AC5 全 PASS，目标门禁全 rc=0。已知残留：全量测试按约定归发版前；T721 归档行待 PM 合前提交。
