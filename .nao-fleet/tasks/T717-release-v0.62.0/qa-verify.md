# QA 独立验收 · T717 更新产品基线并发布 v0.62.0

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/550-release-v0.62.0` · 验收提交 `159dfe8`（全量门禁 HEAD）· 缺陷修复复验 HEAD `78d86b4`（仅 notes 文件）· PR #551（Draft，OPEN）· 验收/复验前工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T717-release-v0.62.0/prd.md` §五/§七（AC1–AC6）· `kickoff.md` · `release-notes-v0.62.0.md`
- 派单范围：独立验收 AC1–AC6 + 发布前全量门禁（QA 亲自执行，只跑一次、串行、不并行）；不执行 `npm publish`；不改功能代码
- 测试计划（范围 / 风险 / 不测）：测 product.md 事实与格式（行数/章节/无表格/T715–T716 四能力/已发布版本/事实源/变更记录）、版本号三处与依赖未动、notes 用户正文内部术语逐行扫描、PR 正文、准备态、全量门禁与文档站/用户视角检查、05-task-runtime `qa_evidence` 字段表与实际 JSON 逐字核对、文档同步；风险点：notes 用户正文泄露内部术语、事实夸大、tag 提前创建、门禁 SKIP/DEGRADE。不测：发布后 tag/Release/Issue 自动关闭/npm 核验回填（待发布后）、视觉/UI 呈现（纯文档与静态发布准备，无 UI 改造）、造数/探针类业务表回滚（无 DB 写入）
- 分层对齐：静态文件与 JSON 字段核对 + 全量 t4 回归 + 文档站 build/check:links + user-view-check；无 DB/网络层新增
- 数据通道：文件静态核对 + 命令 stdout/exit code + JSON 解析；无跨进程数据传递
- 作用域 + 变异：断言作用域 = 版本号 3 行 / notes 用户正文逐行扫描 / product.md 行数章节表格与事实逐条 / 文档字段与实际 JSON 逐字 / 门禁 rc 与计数；无功能代码改动

## 结论

**放行**：AC1–AC6 全部 PASS（AC2 初验 FAIL → PM `78d86b4` 修复 notes → QA 复验 PASS）。缺陷 1 条 `DEF-717-01` 已 Fixed + Verify 并 Closed，无阻塞与遗留缺陷。全量门禁已在 `159dfe8` 实测通过（85/85 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 17/17）；修复仅改 notes 文件，复验 `check` / `release prep T717` 均 `exit=0`；待 PM 合前提交归档行/空闲快照并完成发布后闭环。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --porcelain`；`git rev-parse HEAD`；`git log --oneline -5`；`git show --stat 159dfe8`；`git show --format= 159dfe8 -- . ':!.nao-fleet/tasks/T717-release-v0.62.0/release-notes-v0.62.0.md'`
- `git merge-base --is-ancestor origin/main HEAD`；`git tag -l 'v0.62.0'`；`git ls-remote --tags origin refs/tags/v0.62.0`；`gh release view v0.62.0 --json tagName,name,isDraft`
- `gh pr view 551 --json title,body,state,isDraft,headRefName,baseRefName,headRefOid,url,body`（核对 `## 文档同步` 与 `Closes #550`）
- `wc -l .nao-fleet/product.md`；`grep -n '^## ' .nao-fleet/product.md`；`grep -n '^|' .nao-fleet/product.md`
- `node -e "const p=require('./package.json'); ..."`（package.json / package-lock.json 顶层与 `packages[""]` 版本、依赖）
- `diff`（`git show 159dfe8 -- package.json package-lock.json`）
- `awk '/^## 技术细节/{exit} {print}' .nao-fleet/tasks/T717-release-v0.62.0/release-notes-v0.62.0.md > /tmp/t717-userbody.txt`；`grep -nE 'schema|qa-verify|\.nao-fleet|\.md\b|workbench_|T[0-9][0-9][0-9]|functions\.txt|\.sh\b|\.js\b' /tmp/t717-userbody.txt`；`grep -c '^|' ...release-notes-v0.62.0.md`
- `bash .agents/scripts/nao-fleet.sh check`；`npm run check:agents`；`node apps/user-view-check/check.mjs`
- `npm run build --prefix apps/document`；`npm run check:links --prefix apps/document`
- `bash .agents/scripts/nao-fleet.sh workbench release prep T717`
- `npm run test:t4:full`（仅 1 次、串行；日志 `/tmp/t717-t4-full.log`）
- `bash tests/t4/run.sh --list | tail -n +2 | wc -l`；用例行 `awk '/^  [0-9]+  PASS/{c++} END{print c+0}' /tmp/t717-t4-full.log`；`grep -c '^  \[PASS\]' /tmp/t717-t4-full.log`
- `bash .agents/scripts/nao-fleet.sh workbench release verify 0.62.0`
- `bash .agents/scripts/nao-fleet.sh workbench acceptance T717 --json`（核对 `qa_evidence` 实际字段与 `schema=1`）
- `bash .agents/scripts/nao-fleet.sh tasks ready --json`；`tasks blocked --json`；`tasks ready --json --extra`；`workbench draft release-notes T717 0.62.0`
- 文档同步核对：`grep -rnE 'qa_evidence|证据提交|draft release-notes|tasks ready\|blocked --json|待验收缺|缺 qa-verify' README.md docs apps/document/content .agents/skills .agents/scripts/fleet/lib/help.sh`；`git show --stat 0e63456`；`git show --stat e7da964`；`sed -n '75,130p' apps/document/content/advanced/05-task-runtime.md`
- 缺陷复验（HEAD `78d86b4`）：`git show --stat 78d86b4`；`git show --format= 78d86b4 -- .nao-fleet/tasks/T717-release-v0.62.0/release-notes-v0.62.0.md`；notes 用户正文内部词扫描（`schema` / `qa-verify` / `.nao-fleet` / `.md` / `workbench_` / `T[0-9]{3}` 等 0 命中）；`bash .agents/scripts/nao-fleet.sh check`；`bash .agents/scripts/nao-fleet.sh workbench release prep T717`；`git tag -l 'v0.62.0'` / `git ls-remote --tags origin refs/tags/v0.62.0` / `gh release view v0.62.0 --json tagName`

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- 实测时点：HEAD `159dfe8` · `git status --porcelain` 空 · 本会话独占 worktree · 门禁串行执行，全量仅 1 次
- 全量 `npm run test:t4:full`：`exit=0` · 注册用例 `85`（`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → `85`）· **85/85 PASS**（用例结果行 `PASS=85`）· `FAIL=0` · `SKIP=0` · `DEGRADE=0` · `NOTE=17`（白名单 17/17；明细 `06:static-contract ×2 · 09:backend-gate · 15:backend-gate ×3 · 19:backend-gate · 20:backend-gate · 30:backend-gate · 31:backend-gate · 32:backend-gate · 33:backend-gate · 34:backend-gate · 38:backend-gate ×2 · 40:backend-gate ×2`）· 断言 `[PASS]` 行 `5464` · `[FAIL]` 行 `0` · 墙钟 `1040s` · 结尾 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）`
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `npm run check:agents`：`exit=0`（tsc 零报错）
- `node apps/user-view-check/check.mjs`：`exit=0` · 扫描 38 个文件，未发现裸写机制路径
- 文档站 `build`：`exit=0`（`build complete in 4.15s`）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 校验 311 个资源属性 / 外链 0）
- `workbench release prep T717`：`exit=0`（发版说明：存在/状态待核验/无表格/标题 v0.62.0 与文件名一致；版本一致 0.62.0；PR #551 OPEN 含「文档同步」与 `Closes #550`；归档行缺失与缺 `qa-verify.md` 属本轮/PM 合前预期）
- `workbench release verify 0.62.0`：`exit=1`（`latest=0.61.0 · 目标=0.62.0` 不通过；未输出「已核验」）
- `tasks ready --json`：`exit=0` · `{"schema":1,"mode":"ready","items":[]}`；`tasks blocked --json`：`exit=0` · `{"schema":1,"mode":"blocked","items":[]}`；`tasks ready --json --extra`：`exit=2`；`draft release-notes T717 0.62.0`：`exit=0`（只读 stdout，状态「待核验」）
- 缺陷复验（HEAD `78d86b4`，仅 notes 变更）：`git show --stat 78d86b4` → `1 file changed, 3 insertions(+), 3 deletions(-)`（仅 `release-notes-v0.62.0.md`）；notes 用户正文内部词扫描 0 命中；`check`：`exit=0`（`check: OK · roles=7 · files=130`）；`workbench release prep T717`：`exit=0`（状态待核验 / 无表格 / 标题 v0.62.0；门禁解析 `exit=0/1/2 · PASS=85 · SKIP=0 · DEGRADE=0 · NOTE=17 · FAIL=0`；归档行待 PM 合前）；全量门禁数字沿用 `159dfe8`（仅 notes 变更未重跑）

### 逐 AC 结论

- **AC1 PASS**：`.nao-fleet/product.md` 共 79 行 ≤120 · 10 个固定 `##` 章节 · 0 表格行（`^|` 0；L41/L43 的 `|` 为行内命令字面 `ready|blocked`，非表格）；现状能力补 T715–T716 四类能力：L41 `tasks ready|blocked --json`（schema:1 单对象、items 含 workflow/blocking、默认文本不变、非法参数 rc=2）、L43 `workbench acceptance` 增 `qa_evidence` 证据绑定与 `draft release-notes` 草稿、L43 `stale` 增扫「待验收缺 `qa-verify.md`」；已发布版本 L51 `0.61.0（v0.62.0 发布核验后回填；以发版说明与 npm 为准）`；事实源 L70 含 `T717-release-v0.62.0/release-notes-v0.62.0.md` 并保留 v0.61.0 / v0.60.0 历史指针；变更记录恰追加 1 行（L79）含「确认人：用户确认（2026-12-27）」。
- **AC2 PASS（初验 FAIL → 修复复验 PASS）**：版本号三处 `0.62.0`（`package.json` / `package-lock.json` 顶层 / `packages[""]`），仅 3 行改动，依赖（`devDependencies` 与 lock 对应项）未动；notes 状态「待核验」（L3）、0 表格行、标题 `# v0.62.0`；PR #551 正文含 `## 文档同步` 与 `Closes #550`。初验 `DEF-717-01`（用户正文含内部术语 `schema:1` / `schema 仍为 1` 共 3 处）已由 PM `78d86b4` 修复（仅改 notes 文件，`git show --stat` 1 文件 3 行 +3/−3）：复验用户正文（`## 本次更新` / `## ⚠️ 请留意`，技术细节段之前）内部术语/文件名/路径/内部函数或属性名/内部任务号扫描 0 命中；`schema:1` 仅保留在「技术细节（可略过）」段（L31）；`qa_evidence` 与 `--json` 为面向用户的命令/字面 JSON 字段（README 与参考页公开，允许保留）；`check` 与 `release prep T717` 在 `78d86b4` 均 `exit=0` 且发版说明无告警 ⇒ PASS。
- **AC3 PASS**：分支基于 `origin/main`（`merge-base --is-ancestor origin/main HEAD` 成立；origin/main=`0e63456`）；验收/复验前工作区均干净；本地与远端均无 `v0.62.0` tag、`gh release view v0.62.0` 返回 `release not found`；notes 仍状态「待核验」、product.md 已发布版本未写 0.62.0；`workbench release verify 0.62.0` 实测 `exit=1` 且不输出「已核验」，无违规。
- **AC4 PASS**：全量 `test:t4:full` `exit=0` 且 85/85 PASS（FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 17/17）+ `check` / `check:agents` / 文档站 build·check:links / user-view-check / release prep 全部 `exit=0`；修复提交 `78d86b4` 仅改 notes 文件，复验 `check` / `release prep T717` 均 `exit=0`（全量数字沿用 `159dfe8`）；未触发中止或降级。
- **AC5 PASS（准备态；发布后闭环待 PM）**：notes 与 Release 尚未创建、将使用同一落盘文件同源（`release prep` 标题裸 `v0.62.0`、状态待核验）；PR 含 `Closes #550`；归档行与空闲快照按派单待 PM 合前提交；tag 指向 main 合并提交、Release 同源、Issue 自动关闭与 npm 核验待发布后闭环。
- **AC6 PASS（附注）**：product.md 事实与实现/文档一致（T715/T716 能力描述无夸大：四项能力均有实现与文档/帮助/测试支撑；未发布不写已发布）。文档同步：T715/T716 提交已覆盖 README、`docs/INSTALL.md`、参考页 `reference/workbench.md`、`05-task-runtime.md`、`advanced/nao-fleet.md`、task-runtime SKILL、`help.sh`，T717 再补 `05-task-runtime.md` 的 `draft release-notes` 示例与 `qa_evidence` 字段说明；文内字段表 `{ status, sha, head, changed_files, changed_files_total, note, line }` 与实测 `workbench acceptance T717 --json` 的 `qa_evidence` 键逐字一致。附注：实现/文档状态全集为 8 值（含 `no_record` 与讨论 `not_applicable`），product.md 所写「六态」对应本次新增 6 态（与 PRD 口径一致），无夸大。

## ③ 未覆盖项与理由

- 未覆盖：发布后 tag `v0.62.0` / GitHub Release / Issue 自动关闭 / npm `latest=0.62.0` 与 integrity 核验回填 —— 属发布后动作（用户 `npm publish` + PM 核验回填）。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅产品基线文本、版本号与发布准备，无 UI 呈现改造）。
- 未覆盖：造数/探针类业务表回滚与孤儿扫描 —— 不适用（无业务表写入）。
- 未覆盖：`npm test` 单独复跑 —— 其组成 `test:agents`（= `check` + `check:agents`）与 `test:t4` 已由本轮 `check` / `check:agents` / `test:t4:full` 覆盖，按派单「全量只跑一次不并行」未重复执行。

## ④ 放行 / 不放行

- **放行**。缺陷 `DEF-717-01` 已 Fixed + Verify 并 Closed（修复提交 `78d86b4`，仅改 notes 文件，`1 file changed, 3 insertions(+), 3 deletions(-)`）；全量门禁已在 HEAD `159dfe8` 实测 85/85 PASS（FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 17/17 · 5464 断言 PASS · 墙钟 1040s），复验 `check` / `release prep T717` 均 `exit=0`；无已知残留缺陷。待 PM 合前提交归档行/空闲快照，并在合并后完成 tag/Release/npm 核验回填。
- 缺陷台账：`.nao-fleet/tasks/T717-release-v0.62.0/defects.md`（`DEF-717-01` Closed）。
