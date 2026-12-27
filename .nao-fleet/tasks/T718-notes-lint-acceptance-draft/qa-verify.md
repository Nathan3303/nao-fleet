# QA 独立验收 · T718 发布说明用户正文体检 + draft acceptance-comment

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/552-t718` · 交付提交 `8088b1d` · PR #553（Draft，OPEN）· 验收前/后工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T718-notes-lint-acceptance-draft/prd.md` §五/§七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 AC1–AC5（I `release prep` notes 用户正文核对各态 + 变异；G `draft acceptance-comment` 各态/只读/同源 + 变异；文档同步；门禁；既有输出与 rc 回归）；全量 `npm test` / `test:t4:full` 归发版前，本轮未跑
- 测试计划（范围 / 风险 / 不测）：测 AC1–AC5 的主路径/异常/边界/负向、I/G 各至少 1 组独立变异、文档与帮助逐字核对、门禁精确数字与既有 acceptance/draft/release prep/stale 回归；风险点：用户正文漏报或技术细节误报、行号/封顶/不阻断、draft 写盘或数字不同源、降级不崩与 rc 口径、文档与实现漂移、夹具污染真仓。不测：全量 `npm test` / `test:t4:full`（发版前）、视觉/UI 呈现（纯 CLI 只读输出与 Markdown 文档，无视觉改造）、业务表造数回滚（仅 `/tmp` 临时 git 夹具，无业务表写入）
- 分层对齐：shell/CLI 回归（cases 94 · 95 · 62 · 06）+ 文档站 build/check:links + user-view-check；无 DB/网络层
- 数据通道：文件静态核对 + 夹具/命令 stdout + rc + 既有基线逐字对比 + `git status` 只读自证；无跨进程数据传递
- 作用域 + 变异：断言作用域 = 夹具 notes 核对行/草稿关键行 + rc + `git status` 前后；独立复跑变异 4 组（I 2 组：去词表、误扫技术细节；G 2 组：draft 写文件、去固定末句）

## 结论

**放行**：AC1–AC5 全部 PASS（AC5 归档行按派单待 PM 合前提交）；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --short`；`git log --oneline -3`；`git show --stat 8088b1d`；`gh pr view 553 --json body -q .body`
- `bash .agents/scripts/nao-fleet.sh check`；`npm run check:agents`
- `bash tests/t4/run.sh --case 94`；`bash tests/t4/run.sh --case 95`；`bash tests/t4/run.sh --case 62`；`bash tests/t4/run.sh --case 06`
- `npm run build --prefix apps/document`；`npm run check:links --prefix apps/document`；`NAO_SKILLS="$PWD" node apps/user-view-check/check.mjs`
- `NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench release prep T717`（整洁 notes）；`workbench release prep T716`（无 notes）
- `NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench draft acceptance-comment T716` / `T718` / `T9999` / 缺参 / `bad!` / 多余参数；`workbench acceptance T716 --json`（核对同源）
- 独立夹具（`/tmp` 临时 git 仓，已清理）：`release prep T990` notes 用户节含 `schema:1` / `T999` / `.nao-fleet/`、技术细节含 `workbench_notes_lint` / `stdout` / `rc=`；`draft acceptance-comment T990`（有 prd/qa-verify/kickoff）
- 变异克隆（`/tmp` 克隆 `.agents/scripts`，已清理）：I 去词表 `.nao-fleet/`、I 将节结束 `sec = 0; next` 改 `sec = 1; next`、G 在 draft 函数注入 `: > .nao-fleet-acceptance-leak`、G 替换固定末句；均复位复跑
- 回归基线（`/tmp` 取 `8088b1d^` 的 `.agents/scripts`，已清理）：逐字对比 `workbench acceptance T716`、`draft issue T718`、`draft kickoff T718`、`draft release-notes T718 0.62.0`、`release prep T717`、`stale`
- 帮助/文档/函数：`bash .agents/scripts/nao-fleet.sh workbench -h`（`wc -l`）；`grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt`；`grep` 参考页/05-task-runtime/README/help 与实现词表/文案对照

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- 实测时点：HEAD `8088b1d` · `git status --porcelain` 空 · 门禁串行执行；全量未跑（按派单）
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `check:agents`：`exit=0`（tsc 零报错）
- `--case 94`：`exit=0 · PASS=568 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 95`：`exit=0 · PASS=151 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 62`：`exit=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 06`：`exit=0 · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 `06:static-contract`×2）
- 目标用例合计 4 例：`PASS=1314 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）；`functions.txt` 清单行 373、头 `total: 373`（case 06 三向守恒 PASS）
- 文档站 `build`：`exit=0`（`build complete in 3.91s`）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 校验 311 个资源属性 / 外链 0 处 / 图标 78 条 2 文件）
- `user-view-check`（`NAO_SKILLS="$PWD"`）：`exit=0`（扫描 38 文件，未发现裸写机制路径）
- 帮助：`workbench -h` `rc=0`、20 行；含 `acceptance-comment` 与 `notes 用户正文核对`
- AC1 实测：本仓 `release prep T717` `rc=0` 输出 `notes 用户正文核对：✅ 无内部痕迹`（技术细节 `schema:1` / `workbench_notes_lint` 等不报）；`release prep T716`（无 notes）不新增核对行；与 `8088b1d^` 基线对比 `release prep T717` 仅追加空行 + 核对行、既有 5 节与 `rc=0` 不变
- AC1 独立夹具：用户节命中 `notes 用户正文核对：⚠️ 3 处疑似内部痕迹（L4: .nao-fleet/；L4: T999；L4: schema:1）——建议移入技术细节节（由 PM/QA 判断）`，技术细节内部词不报、`rc=0`；`git status` 前后不变
- AC2 实测：`draft acceptance-comment T716` `rc=0`，结论行二选一 / 仅列事实 / 逐 AC 5 行（首句≤60 字）/ `Closes #548` / 固定末句；门禁行与 `acceptance T716` 同源 `exit=0 · PASS=78/509/126/196/399/1308 · SKIP=0 · DEGRADE=0 · NOTE=0/2 · FAIL=0`；证据行 `⚠️ 证据不可比（需人工）（提交 6d719c2 / HEAD 8088b1d）` 对应 `qa_evidence.status=not_comparable`；`T718`（验收时无 qa-verify）`rc=0` 门禁 `未核（无 QA 报告）`、证据 `无记录（缺 qa-verify.md）`；未知 `T9999` `rc=0` 无 prd 提示 `未核（无 prd.md / 无 §七 AC）`、`Closes #<编号>`；缺参/`bad!`/多余参数均 `rc=2` 且 stderr 点名；离线不崩；运行前后 `git status` 空
- AC2 独立夹具 T990：完整输出含结论二选一、门禁/证据/归档/归档行/`Closes #990`/逐 AC/固定末句，`git status` 不变
- 独立变异：I 去 `.nao-fleet/` 词表 → 命中 3→2 且缺 `L4: .nao-fleet/`（原断言必红）；I 误扫技术细节 → 命中 3→6 并出现 `L8: stdout` / `L8: rc=`（原 3 处/不误报断言必红）；G draft 写文件 → 泄漏文件产生且 `git status` 变化；G 去固定末句 → 末行变为 `验收通过 = 已处理…`（原末句断言必红）；复位后均复绿
- 回归抽查（新旧脚本逐字对比，均 `rc=0`）：`acceptance T716` / `draft issue T718` / `draft kickoff T718` / `draft release-notes T718 0.62.0` / `stale` 输出与 stderr 逐字一致（IDENTICAL）；`release prep T717` 仅多 notes 核对行

## ③ 逐 AC 结论

- **AC1 PASS**：本仓 T717 整洁 notes 得 `✅ 无内部痕迹`；独立夹具用户正文三类内部痕迹均命中并给真实行号 L4、⚠️ 且 `rc=0` 不阻断；技术细节节内部词不报；无 notes 沿用既有口径不新增行；`--case 95` PASS（151/0）。
- **AC2 PASS**：有 prd/qa-verify/kickoff 夹具与 `T716` 均输出完整草稿结构（结论二选一、仅列事实说明、逐 AC 行、门禁、证据、归档摘要与归档行、Closes、固定末句）；门禁数字与 `acceptance` 同源、证据行与 `workbench_qa_evidence` 状态/sha/head 一致；无 qa-verify/无 prd/离线/未知任务如实降级且 `rc=0`，缺参/非法/多余参数 `rc=2` 与既有 draft 一致；只读前后 `git status` 不变、函数内仅按需只读 `gh pr view`、无 gh 写；`--case 94` PASS（568/0）。
- **AC3 PASS**：参考页 `/reference/workbench`、`05-task-runtime.md`、`README.md`、`workbench -h`（20 行）均含 I 新核对说明（扫描范围/四类词表/输出/不阻断/无 notes）与 G 用法/示例/降级/退出码，与实现措辞及词表逐项一致；用户视角 `$NAO_SKILLS`；`user-view-check` `rc=0`；文档站 `build`/`check:links` `rc=0`。
- **AC4 PASS**：`check` / `check:agents` / `--case 94` / `95` / `62` / `06` / 文档站 `build`·`check:links` / `user-view-check` 全 `rc=0`；`--case 06` NOTE=2 属白名单 `06:static-contract`；独立变异 I/G 共 4 组均使原断言必红并复位复绿；`functions.txt` 373 守恒（三向 PASS）。
- **AC5 PASS**：新旧脚本对比既有 `acceptance` / `draft issue|kickoff|release-notes` / `stale` 输出与 rc 逐字一致，`release prep` 仅追加 notes 核对行且既有 5 节与 rc 不变；PR #553 正文含 `## 文档同步` 节与 `Closes #552`（Draft/OPEN）；`task-idx.md` 含 T718 进行中行，归档行按派单待 PM 合前提交；QA 未修改功能代码。

## ④ 未覆盖项与理由 · 放行 / 不放行

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PM 派单与项目约定归发版前，本轮不跑；已跑目标 4 例与全部门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（纯 CLI 只读输出增强与 Markdown 文档/帮助同步，无视觉或交互呈现改造）。
- 未覆盖：造数/探针类业务表回滚与孤儿扫描 —— 不适用（仅 `/tmp` 临时 git 夹具与克隆脚本，无业务表写入；夹具已清理）。
- 残留风险：无阻塞残留；PR #553 待 PM 验收/合并，归档行待 PM 合前提交。
- **放行 / 不放行**：**放行**（交 PM 验收；缺陷 0 条）。
