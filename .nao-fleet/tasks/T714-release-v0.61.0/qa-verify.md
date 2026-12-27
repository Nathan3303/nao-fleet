# QA 独立验收 · T714 更新产品基线并准备 v0.61.0 发布

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/544-release-v0.61.0` · 提交 `c6627c5` · PR #545（Draft，OPEN）· 验收前工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T714-release-v0.61.0/prd.md` §五/§七（AC1–AC6）· `kickoff.md`
- 派单范围：独立验收 AC1–AC6 + 发布前全量门禁（QA 执行）；不执行 `npm publish`；不改功能代码
- 测试计划（范围 / 风险 / 不测）：测 product.md 事实与格式、版本号 3 行与依赖未动、notes 约束与可见变化、PR 正文、准备态、全量门禁与文档站/用户视角检查；风险点：事实夸大、notes 文案违规、tag 提前创建、门禁 SKIP/DEGRADE。不测：发布后 npm/tag/Release 闭环（待发布后）、视觉/UI 呈现（纯文档与静态准备）、业务表造数回滚（无 DB 写入）
- 分层对齐：静态文件核对 + 全量 t4 回归 + 文档站 build/check:links + user-view-check；无 DB/网络层新增
- 数据通道：文件静态核对 + 命令 stdout/exit code；无跨进程数据传递

## 结论

**不放行**：AC1 / AC3 / AC4 / AC5（准备态）/ AC6 PASS；**AC2 FAIL**（缺陷 `DEF-714-01`，notes 用户正文含文件名/内部属性名/内部术语）。缺陷 1 条 Open 未闭环。检查清单：未过：AC2 缺陷未闭环（`DEF-714-01`）；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --short --branch`；`git log --oneline -5`；`git diff --stat c6627c5^..c6627c5`；`git diff c6627c5^..c6627c5 -- package.json package-lock.json`；`git diff c6627c5^..c6627c5 -- .nao-fleet/product.md`；`git diff main...c6627c5 -- .nao-fleet/task-idx.md`
- `git merge-base --is-ancestor origin/main c6627c5`；`git tag -l 'v0.61.0'`；`git ls-remote --tags origin v0.61.0`；`gh release view v0.61.0 --json tagName,name,isDraft`
- `gh pr view 545 --json title,body,baseRefName,headRefName,isDraft,state,url,headRefOid`
- `wc -l .nao-fleet/product.md`；`grep -n '^## ' .nao-fleet/product.md`；`grep -n '^|' .nao-fleet/product.md`
- `node -e 'const p=require("./package.json");const l=require("./package-lock.json");console.log(p.version, l.version, l.packages[""].version)'`
- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `npm run test:t4:full`（仅 1 次，串行；日志 `/tmp/t714-t4.log` 已核对）
- `npm run build --prefix apps/document`；`npm run check:links --prefix apps/document`
- `node apps/user-view-check/check.mjs`
- `bash .agents/scripts/nao-fleet.sh workbench release prep T714`；`bash .agents/scripts/nao-fleet.sh workbench release verify 0.61.0`
- `bash tests/t4/run.sh --list | tail -n +2 | wc -l`
- notes 核对：`awk '/^## 技术细节/{exit} {print NR": "$0}' ...release-notes-v0.61.0.md`；`grep -n '已核验' ...`

## ② 实测数字（HEAD `c6627c5` · `git status --porcelain` 空 · 门禁串行执行）· ③ 逐 AC 结论

- **全量 `npm run test:t4:full`**：`exit=0` · 注册用例 `85` · **85/85 PASS**（`PASS=85`）· `FAIL=0` · `SKIP=0` · `DEGRADE=0` · `NOTE=17`（白名单 17/17）· 墙钟 `902s` · 结尾 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · `grep -c '^  \[PASS\]'` = 5264 行。
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `check:agents`：`exit=0`（tsc 零报错）
- `user-view-check`：`exit=0` · 扫描 38 个文件，未发现裸写机制路径
- 文档站 `build`：`exit=0`（build complete in 5.73s）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 311 个资源属性 / 外链 0）
- `workbench release prep T714`：`exit=0`（notes 存在/待核验/无表格/标题 v0.61.0；版本一致 0.61.0；PR 含「文档同步」与 `Closes #544`；缺 qa-verify 与归档行属本轮/PM 合前预期）
- `workbench release verify 0.61.0`：返回码 1（`latest=0.60.0 · 目标=0.61.0` 不通过，未输出「已核验」；异常口径成立）
- **AC1 PASS**：`product.md` 77 行 ≤120 · 10 个固定 `##` 章节 · 0 表格；现状能力含 task-idx 顶部快照（L41）、`/reference/workbench` 参考页（L43/L49）、stale 扫 open D 与发布说明待核验（tag 已存在）（L43）、check 快照 warn-only（L44）；已发布版本 `0.60.0（v0.61.0 发布核验后回填；以发版说明与 npm 为准）`（L51）；事实源指针含 `/reference/workbench` 与 T714 notes（L69/L70）；变更记录恰追加 1 行含「确认人：用户确认（2026-12-27）」（L77）。
- **AC2 FAIL**（`DEF-714-01`）：版本号三处 `0.61.0`（package.json / lock 顶层 / `packages[""]`），依赖行 0 改动；notes 状态「待核验」、0 表格、覆盖 T712/T713 可见变化；PR #545 正文含 `## 文档同步` 与 `Closes #544`。**但 notes 用户正文（技术细节段之前）含文件名/内部属性名/内部术语**：L10 `notes.md` / `research.md` / `open` / `decided` / `dropped` / `gate`；L13 `task-idx.md` / `warn-only`；L14 `workflow.txt`；L20 `release-notes-v<版本>.md` / `- 状态：待核验`；L8 `schema:1`，违反 PRD §五与 release-notes §一.2 ⇒ FAIL。
- **AC3 PASS**：分支基于 `origin/main`（`merge-base --is-ancestor` 成立，main = origin/main = `977de3d`）；工作区干净；本地/远端无 `v0.61.0` tag、无对应 Release；notes 状态「待核验」、PR 无「已核验」违规；`release verify 0.61.0` 实测返回码 1（不通过）且不输出「已核验」。
- **AC4 PASS**：全量门禁全绿（见上：85/85 PASS、FAIL=0、SKIP=0、DEGRADE=0、NOTE 白名单 17/17）+ `check` / `check:agents` / 文档站 build·check:links / user-view-check 全 `exit=0`；未触发中止或降级。
- **AC5 PASS（准备态；发布后闭环待 PM）**：notes 与 Release 将同源（同一落盘文件，release prep 标题裸 `v0.61.0`）；PR 含 `Closes #544`；归档行与空闲快照待 PM 合前提交；tag 指向 main 合并提交、Release 同源、Issue 自动关闭与 npm 核验待发布后闭环。
- **AC6 PASS**：`/reference/workbench` 存在（`apps/document/content/reference/workbench.md`，侧栏登记），被 `README.md:123` 与 `05-task-runtime.md:79` 互链，参考页回链 05-task-runtime；product.md 事实与实现（`check.sh` 快照探针、`workbench.sh` stale D/发布说明待核验）及文档站一致；未发布不写已发布、未写「已核验」。

## ④ 未覆盖项与理由 · 放行 / 不放行

- 未覆盖：发布后 tag `v0.61.0` / GitHub Release / Issue 自动关闭 / npm `latest=0.61.0` 与 integrity 核验 —— 属发布后动作（用户 `npm publish` + PM 核验回填），届时需 `workbench release verify 0.61.0` 实测并回填 product.md/notes。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅产品基线文本、版本号与发布准备，无 UI 呈现改造）。
- 未覆盖：造数/探针类业务表回滚与孤儿扫描 —— 不适用（无业务表写入）。
- **放行 / 不放行**：**不放行**。缺陷 1 条（`DEF-714-01`，P1，Open）：先由 PM 修复 notes 用户正文（移入技术细节或改写），QA 复验 notes + `check` + `release prep T714` 后放行；全量 `test:t4:full` 已 85/85 PASS，若仅改 notes 文案无需重跑全量。
