# QA 独立验收报告 · T721（QA 门禁标准行 + workbench acceptance gates 可核解析）

- 任务：T721 · Issue #558 · PR #559（Draft）· 分支 `feat/558-t721`
- 被测提交：`cdea0a6`（8 files changed, 427 insertions(+), 34 deletions(-)）
- 环境：Linux 7.3.8-4-omarchy · GNU bash 5.3.20(1)-release · node v24.22.3 · git 2.56.1
- 角色：qa（独立验收；未改功能代码）
- 门禁结果：`- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0`

## ① 跑了什么命令（逐字）

```bash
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
grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt
git diff --check cdea0a6^ cdea0a6
git archive cdea0a6^ .agents/scripts | tar -x -C /tmp/t721-baseline   # 无 canonical 基线对比
bash /tmp/t721-qa-fixture.sh                                          # QA 独立夹具（T901–T911 + JSON + D9 + 基线 diff）
# 变异 1/2 在 /tmp 克隆副本执行（不触碰工作区）：
sed -i '/^workbench_gates_canonical_parse() { # <qa-verify.md>/a\  return 0' "$M1/scripts/fleet/lib/workbench.sh"
sed -i 's#for f in "$dir"/repro\.\*; do#for f in "$dir"/repro.__none__; do#' "$M2/scripts/fleet/lib/workbench.sh"
gh pr view 559 --json body --jq .body
```

## ② 实测数字

| 项 | 结果 |
| :--- | :--- |
| `check` | rc=0 · `check: OK · roles=7 · files=131` |
| `npm run check:agents` | rc=0 |
| `--case 94` | **RESULT: PASS** · PASS=658 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（白名单 0） |
| `--case 95` | **RESULT: PASS** · PASS=151 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（白名单 0） |
| `--case 62` | **RESULT: PASS** · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（白名单 0） |
| `--case 06` | **RESULT: PASS** · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2） |
| 文档站 `build` | rc=0（`build complete in 3.93s`） |
| 文档站 `check:links` | rc=0（扫描 121 个文件 · html 39 · 校验 311 个资源属性 · 外链 0 处） |
| `user-view-check` | rc=0（扫描 38 个文件，零裸写机制路径） |
| functions.txt 守恒 | `grep -vcE '^[[:space:]]*(#|$)'` = **375**；`# total: 375`；case 06 三向守恒 PASS |
| `git diff --check` | 无输出（通过） |
| 独立夹具 T901–T911 | 全部 rc=0，无崩溃（但 T909/T910 状态不符合文档，见 DEF-721-01） |
| 无 canonical 基线对比 | T906 与 cdea0a6^ **逐字 IDENTICAL**；T907（普通叙述误命中防呆）**逐字 IDENTICAL** |
| 变异 1（去掉 canonical 判定） | T902 `check ❌` 消失 → `check 未核（人工）`（原断言必红） |
| 变异 2（去掉缺失时启发式回退） | T905 `repro ✅` 消失 → `repro ❌`（原断言必红）；原脚本复位后复绿 |
| PR #559 正文 | 含 `## 文档同步` 与 `Closes #558`（body 第 8/30 行） |

### 独立夹具关键结果

- T901 `check=0 · docs-build=0 · repro=0 · regression-test=0` → 四 gate 全 ✅，JSON `line=2`/`value=0`/`raw=check=0`/`source=canonical`。
- T902 `check=2`（无旧 exit 文本）→ `check ❌`；JSON `status=fail,value=2,line=2,raw=check=2`。
- T903 `repro=na` → `repro 未核（未跑）`；JSON `status=not_run,value=null,raw=repro=na`。
- T904 `check=abc · docs-build=0` → `check 未核（格式无效）`、`docs-build ✅`；JSON `check.status=invalid,value=null`。
- T905 canonical 缺 `repro` 但目录有 `repro.md` → `repro ✅`；JSON `source=heuristic,status=ok,file=repro.md,value=null`。
- T906 无 canonical（旧 exit/rc/回归）→ 旧口径输出，与 `cdea0a6^` 基线逐字一致。
- T907 普通叙述含「门禁结果：check=999」→ 不误命中，取旧 `check：exit=0`；与基线逐字一致。
- T908 重复 gate/未知键/多分隔/多行 → 取首个、取首行、未知忽略、`NA=not_run`，符合规则。
- D9 讨论 JSON → `gates_evidence` 含三 gate（`recommendation`/`open-questions` 为 heuristic ok，`options-and-tradeoffs` 为 none unverified）。
- **T909/T910（中文值 `未跑`/`未适用`）→ 不符合文档/PRD（DEF-721-01）**：
  - `- 门禁结果：check=0 · docs-build=未适用 · repro=未跑 · regression-test=0`
    实测 `gates：check ✅ · docs-build 未核（人工） · repro ❌ · regression-test ✅`
    期望 `docs-build 未核（未跑） · repro 未核（未跑）`；JSON 两 gate 退回 `status=unverified/missing`、`source=none/heuristic`，无 canonical `line/raw`。
  - `- 门禁结果：repro=未跑` → 实测 `repro ❌`（missing/heuristic），期望 `repro 未核（未跑）`（not_run/canonical）。

## 缺陷

### DEF-721-01 · canonical 值 `未跑`/`未适用` 无法解析（严重度：严重 · 优先级：P1）

- **环境/版本**：`cdea0a6` · bash 5.3.20 · 只读夹具 `/tmp/t721-qa-repo`。
- **复现步骤**：
  1. 在 `qa-verify.md` 写 `- 门禁结果：check=0 · repro=未跑`（或 `docs-build=未适用`）。
  2. 执行 `bash "$NAO_FLEET/.agents/scripts/nao-fleet.sh" workbench acceptance <任务>` 或加 `--json`。
- **预期**（PRD §五、`checklists/qa.md:46`、`reference/workbench.md:52`、`reference/workbench.md:65`）：`未跑`/`未适用`（大小写不敏感）→ 文本 `未核（未跑）`、JSON `status=not_run,value=null,source=canonical,line=<真实行号>,raw=<原段>`。
- **实际**：该段被丢弃；若同行无其它合法段则整行 canonical 不生效，该 gate 回退启发式（`repro` 无文件 → `❌`/`missing`；`docs-build` 无文本 → `未核（人工）`/`unverified`），`source` 非 canonical、`line/raw` 为 `null`。
- **根因**：`.agents/scripts/fleet/lib/workbench.sh:170` 段正则值捕获为 `[A-Za-z0-9_-]+`，排除中文字符；`:216` 的 `na|n-a|未跑|未适用` 分支对 `未跑`/`未适用` 不可达。`tests/t4/cases/94-workbench.sh` 只覆盖了 `na`/`NA`，未覆盖 `未跑`/`未适用`（AC1 覆盖缺口）。
- **影响范围**：所有按文档写 `未跑`/`未适用` 的 QA 报告；四类 gate 均受影响；`--json` 同源受影响。当前门禁用例 94 全绿但未咬住该缺陷。
- **建议**：将值捕获扩展为支持中文（如 `[^[:space:]=]+` 或显式 `未跑|未适用`），并补 case 94 夹具（文本 + JSON）与变异自证；当前 QA 报告不放行，待 RD 修复并复验。

## 逐 AC 结论

| AC | 结论 | 依据 |
| :--- | :--- | :--- |
| **AC1** | **FAIL** | 主路径/异常/边界各 Given 均 PASS（全 0、check=2、repro=na、非法值、缺项回退、无 canonical 逐字基线、`--case 94` PASS 658）。但 PM 验收项明列 `repro=na`/未跑 → `未核（未跑）`；实测 `repro=未跑`、`repro=未适用` 被回退为 ❌/启发式（DEF-721-01）。 |
| **AC2** | **FAIL（受 DEF-721-01 波及）** | 已枚举各态 JSON 合法单对象、`gates_evidence` 六字段、canonical 真实行号/整数 value/原段 raw、heuristic `value=null`、无证据 `none/unverified`、缺产物 `missing`、旧 `schema:1` 键不变、与文本状态一致、`--case 95`/`62` 不回归，均 PASS；但 `未跑`/`未适用` 时 canonical 条目不成立（退回 heuristic/none，line/raw 丢失）。 |
| **AC3** | **FAIL** | 文档站 build/check:links rc=0、user-view-check rc=0、`$NAO_SKILLS` 用户视角 PASS、检查表/参考页/05/README 均包含 canonical/字段表/回退规则；但文档承诺 `未跑`/`未适用` 且写“与实现逐字一致”，实现不支持 ⇒ 不一致（DEF-721-01）。 |
| **AC4** | **PASS** | `check` rc=0（roles=7 files=131）· `check:agents` rc=0 · case 94/95/62/06 全 PASS（SKIP=0 DEGRADE=0，case 06 NOTE=2 白名单）· 文档站 build/check:links rc=0 · user-view-check rc=0 · 变异 2 组均验证必红 · functions.txt 375 守恒；全量归发版前。 |
| **AC5** | **PASS（除归档行待 PM）** | 既有 acceptance/draft/stale/release 抽检不回归（case 94/95 PASS）；PR #559 正文含「文档同步」与 `Closes #558`；当前分支 `task-archive.md` 尚无 T721 归档行，按派单说明由 PM 合前提交。 |

## ③ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：按任务约定归发版前，本轮未跑、未并行全量。
- 真 `pi` / 真 `herdr` 集成：本任务为 workbench 只读解析，不在本次目标门禁范围；由全量发版前覆盖。
- 视觉/UI 呈现：本任务无 UI 呈现改动，不适用。
- 归档行：未在本分支，待 PM 合前提交（派单已声明）。
- 中文值 `未跑`/`未适用`：RD case 94 未覆盖，QA 独立夹具已覆盖并判红（见 DEF-721-01）。

## ④ 放行 / 不放行

**不放行。** 已知残留：DEF-721-01（P1，canonical 值 `未跑`/`未适用` 未按文档/PRD 解析，文本与 JSON 均受影响；AC1/AC2/AC3 不满足）。其余基础门禁与 case 94/95/62/06 全绿，但属于用例未覆盖该输入态，不能作为放行依据。待 RD 修复并复跑相关用例 + QA 复验后放行。
