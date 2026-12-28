# QA 独立验收报告 · T726（overlay workflow 契约校验与 tasks workflow --validate）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T726-workflow-validate/prd.md` §五/§七 AC1–AC5 · `kickoff.md`
- 被测：分支 `feat/568-t726` · 提交 `dcbee45`（PR #569 · Draft）
- 派单范围：独立验收 AC1–AC5（已知 gate 单源、契约校验、`tasks workflow --validate`、check warn-only、文档/help/用例同步、门禁精确数字、PR 正文）；不跑全量（归发版前）。
- 派单作用域与变异：断言作用域 = 夹具 stdout 关键行/rc、父提交 `55db872` 输出逐字基线、已知 gate 防漂移集合、只读文件快照；独立抽查变异 3 组（去未知 gate 判定 / 未知当结构错 / known gates 去 `docs-build`）均命中必红。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> 按 T726 workflow（feat：gates `qa-verify.md` / `check`）保留适用项；无 repro gate 写 `na`。
> 映射：`0` 通过 · 正整数 失败 · `na` / `未跑` 未核（未跑）· 其它非法值未核（格式无效）。

## 测试计划

- 测什么：AC1 已知 gate 8 项单源且与 `workbench_gates_*` 一致；合法/无 overlay/覆盖类型/自定义 artifact → validate+check rc=0 无告警；结构错、解析错、缺 version、重复项 → rc=1 点名。AC2 未知 gate（内置集合外）validate rc=0 + ⚠ 逐条点名 + 已知列表，check rc=0 + warn-only 摘要/-v 明细、不计 warn、check: OK 行不变，acceptance 仍 `未核（人工）`，用法错 rc=2，既有 `<类型>` 输出基线不变。AC3 文档/README/INSTALL/help/customize 与实现逐字一致、用户视角、user-view-check、文档站 build/check:links。AC4 全部门禁精确数字与 functions.txt 守恒。AC5 PR 正文与改动边界。
- 不测什么：全量 `npm test` / `test:t4:full`（派单明确归发版前，本轮勿跑）；视觉/UI 呈现（CLI/文档任务，不适用）。
- 风险评估：最高风险为未知 gate 误升为结构错、或既有输出/门禁计数回归；以父提交基线 diff、独立夹具、check 首行/rc/计数断言与 3 组变异覆盖。

## 分层对齐

- 单元/契约：case 06 函数清单三向守恒（377）、case 88 overlay 契约断言组（83）。
- 集成/CLI：真实 `nao-fleet.sh tasks workflow --validate` / `tasks workflow <type>` / `check` / `workbench acceptance` 夹具实跑（临时目录，已清理），并与 `55db872` 旧脚本同夹具输出逐字对比。
- 文档/用户视角：overlay.md/README/INSTALL/help/customize 文案与实测输出逐字核对；docs build/check:links、user-view-check。
- 各态断言：成功（合法/无 overlay/覆盖类型 validate+check rc=0）PASS；失败有输出（结构/解析/重复/用法错 rc=1/2 点名）PASS；失败无输出：不适用（契约要求所有错误必点名，无静默失败路径）；无凭据：不适用（纯本地只读，无外部凭据）；超时：不适用（无网络/超时分支）。

## 数据通道

- 被测实现读取 `.agents/workflows.yaml`、`.nao-fleet/overlay/workflow.yaml`、`roles.yaml` 与 CLI 参数（文件/参数通道），经 stdout/stderr + 退出码返回；无跨进程全局数据。子 shell 夹具实跑覆盖 overlay 覆盖、未知 gate、结构错、只读快照与 acceptance 路径。

## ① 跑了什么命令（逐字）

```bash
export NAO_SKILLS=/home/nathan/Projects/nao-fleet NAO_FLEET=/home/nathan/Projects/nao-fleet
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --case 88
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 94
bash tests/t4/run.sh --case 95
bash tests/t4/run.sh --case 96
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
# 独立夹具（/tmp/t726-probe、/tmp/t726-unk、/tmp/t726-acc、/tmp/t726-ov，已清理）：
#   无 overlay / 合法覆盖 / 未知 gate / 结构错（缺 version、空文件、allow_code、D+allow_code、
#   缺 artifacts/gates、重复类型/gate/artifact、未知键）/ 用法错 / acceptance / 只读
# 基线对比：git archive 55db872 .agents → /tmp/t726-base，对比 6 类型 + --list + 无参 + 未知类型
# 独立变异 3 组（git archive HEAD 到 /tmp/t726-mut{1,2,3}，改 core.sh 后跑 --case 88）
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- `bash tests/t4/run.sh --case 88`：rc=0 · RESULT: PASS · PASS=83 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 06`：rc=0 · RESULT: PASS · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2：`06:static-contract` ×2）
- `bash tests/t4/run.sh --case 62`：rc=0 · RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 94`：rc=0 · RESULT: PASS · PASS=681 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（acceptance/stale 抽检）
- `bash tests/t4/run.sh --case 95`：rc=0 · RESULT: PASS · PASS=151 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（release prep/verify 抽检）
- `bash tests/t4/run.sh --case 96`：rc=0 · RESULT: PASS · PASS=270 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（draft/acceptance-comment 抽检）
- 文档站 `npm --prefix apps/document run build`：rc=0（build complete in 4.81s）
- `npm --prefix apps/document run check:links`：rc=0（扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件）
- `node apps/user-view-check/check.mjs`：rc=0（扫描 39 个文件，未发现裸写机制路径）
- `functions.txt`：清单行数 377（`grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt` → 377），header `total: 377`，case 06 三向守恒 PASS
- 变更面：`git show --shortstat --oneline dcbee45` → 13 files changed, 476 insertions(+), 34 deletions(-)
- 独立夹具实测：无 overlay `--validate` → rc=0 且逐字 `workflow 校验：OK（6 类型）`；合法覆盖（feat 覆盖 + 新类型/自定义 artifact/已知 gate）→ 7 类型、0 警告；未知 gate 两项 → rc=0、两行 ⚠ 逐条点名 + 已知 8 项列表；check rc=0、首行 `check: OK · roles=7 · files=135` 不变、摘要 `共 2 处`、`-v` 逐条明细、无 warn 计数；`workbench acceptance T900` → `gates：qa-verify.md ✅ · doc-build 未核（人工）` rc=0；用法错 4 组（`--validate extra` / `feat --validate` / `--validate feat` / `--validate a b`）均 rc=2 点名；`tasks workflow doc-extra` 无附加警告
- 结构错实测（均 validate rc=1 + check rc=1 且点名）：缺 version、空文件、非法 allow_code、deliverable=D+allow_code=true、缺 artifacts、缺 gates、重复类型、重复 artifact、重复 gate、未知键、缺 roles、未知角色、非法 deliverable
- 基线对比：`feat/fix/iteration/docs/chore/refactor/--list` + 无参 + 未知类型，`55db872` vs `dcbee45` 输出逐字 SAME；`help.sh` tasks 块 20 行
- 独立变异（临时副本，不改仓库）：① 去未知 gate 判定 → case 88 rc=1，FAIL=7（⚠ 与 check 摘要断言红）；② 未知当结构错 → rc=1，FAIL=9（validate/check rc 断言红）；③ known gates 去 `docs-build` → rc=1，FAIL=11（防漂移/精确 8 项断言红）
- 只读：`git status --porcelain` 空；case 88 夹具快照断言 PASS

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `workflow_known_gates` 精确 8 项且与 `workbench_gates_*` 集合一致（case 88 防漂移 PASS，变异③必红）；无 overlay/合法 overlay（自定义 artifact+已知 gate）validate rc=0 无警告、check rc=0；缺 roles/未知角色/非法 deliverable/非法 allow_code/缺 artifacts/gates/缺 version/空文件/未知键/重复类型仍 rc=1 点名；重复 gate/artifact 新增 rc=1 点名；覆盖内置类型时类型计数去重且仅对新类型告警。
- **AC2**：PASS —— 未知 gate（`doc-build`/`mystery-gate`）validate rc=0 + ⚠ 点名 type·gate 与已知列表；check rc=0、`check: OK` 首行不变、warn-only 摘要一条（不计 warn、零未知时零输出）、`-v` 列明细；acceptance 该 gate 仍 `未核（人工）`；`--validate` 混用/多余参数 rc=2；`tasks workflow <type>` 输出相对父提交逐字不回归；case 88 PASS=83，06/62/94/95/96 均 PASS。
- **AC3**：PASS —— overlay.md「校验与常见错误」、06-customization、README、docs/INSTALL、help.sh、customize SKILL 与实测 --validate 输出、⚠ 文案、check 摘要行、8 项已知 gate、warn-only vs error、artifacts 自定义说明逐字一致；用户视角路径一致；user-view-check rc=0；文档站 build/check:links rc=0（124 文件/319 属性）。
- **AC4**：PASS —— check rc=0（roles=7 files=135）、check:agents rc=0、case 88/06/62/94（+95/96 抽检）全 PASS，06 NOTE=2 白名单、functions.txt 377 三向守恒、docs build/check:links rc=0、user-view-check rc=0；独立变异 3 组均必红；acceptance/draft/stale/release 抽检不回归；全量按派单归发版前未跑。
- **AC5**：PASS —— 既有 workflow/workbench/check 输出与 rc 口径基线不回归（仅新增校验与提示）；PR #569 正文含「文档同步」节与 `Closes #568`（实测 true/true）；归档行按派单待 PM 合前提交（当前 task-idx 有 T726 行、task-archive 未追加）。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按派单与 AGENTS.md 约定归发版前，本轮未跑。
- 视觉/UI 呈现：不适用（纯 CLI 校验与文档文案变更，无界面呈现）。
- 真实用户仓安装/升级：不适用（本任务不改安装器/入口；user-view-check 已覆盖用户视角）。
- 归档行：按派单由 PM 合前提交，非本验收阻断。

## 结论（放行 / 不放行）

放行。AC1–AC5 均 PASS，门禁全绿、变异 3 组必红、文档逐字对齐；残留：全量测试归发版前，归档行待 PM 合前提交，归档写作由 PM/合入流程收口。检查清单未过项：无。
