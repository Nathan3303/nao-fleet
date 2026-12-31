# QA 独立验收报告 · T749（显式触发技能 in-your-own-words / show-me-your-work）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T749-explicit-skills/prd.md` §五/§七 AC1–AC5 · `kickoff.md` · D7 `notes.md`/`research.md`
- 被测：分支 `feat/615-t749-explicit-skills` · 提交 `ba59e17`（PR #616 OPEN/Draft，`feat/615-t749-explicit-skills` → `main`）
- 派单范围：独立验收 T749 AC1–AC5（两显式技能忠实度与边界、PM 卡 v58 + role-kernel 可达指针、D7 状态/acceptance、文档站 20 份、product 基线与测试/计数同步、范围守恒）；**不跑全量**；未改技能/卡/文档/测试/product（仅新增本报告）；不广播、不合并、不发布。
- 派单作用域与变异：断言作用域 = 两新技能全文与 PRD/D7 要点逐项比对（显式触发/不自动/不设门禁、默认锚点/覆盖/全量标注、证据源、worker 5–12 行/PM 60–80 行模板、v1 不 intercom 请求、无 TSV/运行时/CLI/持久 cursor、纪律与 MIT 署名）、PM 卡/role-kernel/skills README 指针与版本行、D7 notes/research/task-idx 状态行、skills.md/product.md 计数与结构、git diff 路径面；变异 = case 61 T749 变异 A（删 in-your-own-words MIT 署名）/ B（show-me 加回「每轮自动汇报」）/ C（PM 卡 version 未 bump）/ D（product 规程计数回退 18 份）实跑必红并还原复绿，另 T745/T746/T747 既有变异同用例仍全过。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> feat 必选 gate = `qa-verify.md` + `check`；AC 另要求 `check:agents`、`workbench acceptance D7`、docs build/check:links、user-view-check、目标用例 06/61/98/42。`repro=na`（无 fix repro）；`regression-test=0` 指目标用例全 PASS（**非全量**）；`docs-build=0` = docs build 与 check:links 均 rc=0。跑门禁时静默工作区：`git status --porcelain` 空、同一工作区无并行门禁，HEAD `ba59e17`。

## 三身份核对（可否 / 范围外 / 发现）

- **可否（可行性）**：能 —— AC1–AC5 全部 PASS；两技能严格遵守「显式触发、不自动、不设门禁」与方案 A 只读汇报层边界，指针/D7/文档站/product/测试计数同步一致，范围守恒；QA 放行。
- **范围外（未做）**：全量 `test:t4:full` / `npm test`；**广播 `card pm v58` 归 PM 验收后经 intercom 执行并贴 PR/回执留证（QA 未代广播、未改卡）**；方案 B 决策轨迹 TSV / 持久 cursor / 新 CLI/脚本/运行时/配置/新 gate/新 workflow、v1 PM 经 intercom 向 worker 发请求、D7 其它候选（why/how 等）——均按 PRD 不做；发布/版本号变更（product 与 package 保持 0.67.0，不发布/不建 tag）；归档行/空闲快照待 PM 合前提交；合并；视觉/UI 呈现验收（不适用）。
- **发现（不阻塞本单）**：
  - D7 `notes.md` 未决①仍写「何时把 `in-your-own-words` / `show-me-your-work` 立项（一起或分开）？」，而当前已 `decided` / `promoted-to：T749`；`research.md` 局限段仍用「未来立项前 / 未来若就某一 skill 立项」将来时。AC3 要求的保留未决（why/how 后置、方案 B 后置、效果观察）均在位、`workbench acceptance D7` rc=0 且 research 状态已同步 `decided`，故不判 FAIL；建议后续顺手把该项标为已决/拆分细节。
  - case 61 T749 4 组变异覆盖「删署名 / 加回自动触发 / PM 版本未 bump / product 计数回退」；「v1 不做 PM 经 intercom 请求 worker」与 `in-your-own-words` 触发边界未单独变异，已由静态 token 断言 + 本次人工逐条比对覆盖，列为测试覆盖残留（不阻塞）。

## 测试计划

- 测什么：
  - AC1：`in-your-own-words.md` 显式触发硬约束（仅用户明确要求复述/确认理解/in-your-own-words 或明确告知 PM 需要复述；不每次/不自动/不设固定门禁/普通对话不调用）、四步动作（用自己的话复述目标/问题/约束/非目标/不确定点→只请用户确认→确认前停住不进实现/派单/PRD→确认后继续）、输出精炼 ≤15–20 行/不编造/不确定点明示、MIT 署名与非逐字复制；`product-manager.md` 指针（显式触发/不自动调用/不设门禁）、version=58 / updated=2026-12-31 / 143 行 ≤180、无其它删改；`skills/README.md` 登记。
  - AC2：`show-me-your-work.md` 显式触发不自动/不设门禁；默认锚点（本次请求前最后一条用户消息/确认含继续·确认后变更）、任务号/时间窗/只报阻塞覆盖、无锚点/首次标「当前任务/会话全量」；证据源清单；worker 5–12 行 / PM 60–80 行模板；全角色可用；PM 只读持久证据/日志汇总 worker、v1 不通过 intercom 主动请求 worker、缺失标未记录/未核；无 TSV/运行时/CLI/持久 cursor；只读/不编造/证据指针/不泄露敏感值/不贴大段原文；MIT 署名；`role-kernel.md` 一行全角色指针（显式触发、不自动）；`skills/README.md` 登记。
  - AC3：D7 `notes.md` `状态：decided`、`promoted-to：T749`、追加 2026-12-31 推进决策（用户确认、两技能落点与边界）、保留未决（why/how 后置、方案 B 后置、效果观察）；`research.md` `状态：decided` 与 notes 一致；`task-idx.md` D7 行 decided；`workbench acceptance D7` rc=0（notes/research ✅、三门 ✅、缺产物 0）。
  - AC4：`apps/document/content/skills.md` 4 处 20 份一致 + 两行新表项（`$NAO_SKILLS` 路径/显式触发/给谁/讲什么），无旧 17/18/19 份残留；docs build/check:links rc=0；user-view-check rc=0（41 文件）；`product.md` 110 行 ≤120/10 章/无表格/按需 20 份/T749 现状条目/角色卡行数与版本 updated 正确/变更记录/已发布 0.67.0；`check` rc=0（roles=7 · files=144）· `check:agents` rc=0；case 06/61/98/42 PASS 与 T749 断言/变异；functions=384/例数 87 不变。
  - AC5：`git diff main...HEAD --stat` 与 `git show --stat ba59e17` 范围；禁止面零改动；未自行广播；未发布/未建 tag；PR #616 正文含文档同步节与 `Closes #615`。
- 不测什么：全量 `test:t4:full` / `npm test`（kickoff/PRD 不跑）；方案 B/TSV/运行时/CLI/intercom 请求/其它候选实现（PRD 明确不做）；发布/合并/广播；归档行与空闲快照（PM 合前提交）；真实下游会话触发两技能（静态验收，显式触发为文本约束）；外部 pstack 原文逐字比对（只核对署名/边界/非逐字复制声明，不联网搬运原文）；视觉/UI 呈现验收（不适用）。
- 风险评估：最高风险为「两技能被写成自动触发/新增门禁或运行时」与「指针/版本/计数漂移」；以逐条文本核对（显式触发/不自动/无 TSV/v1 不 intercom）、T749 4 组变异实跑必红+还原复绿、既有 T736/T745/T746/T747 变异、`check` files=144、skills.md 20 份/表行 20、product 事实逐项核对缓解。

## 分层对齐

- 文档/配置层（两新技能、PM 卡、role-kernel、skills README、D7 notes/research、task-idx、skills.md、product.md）：逐行 diff + 全文关键词/结构/行数/章节/表格核对 + `check` + `workbench acceptance D7`。
- 契约/回归层：`--case 61`（T736/T745/T746/T747/T749 静态断言与变异）、`--case 06`（files=144/functions 契约）、`--case 98`（skills/product 20 份与 product 断言）、`--case 42`（设计循环静态契约）、docs build/check:links、user-view-check。
- 各态断言：成功态 = `check` / `check:agents` / acceptance D7 / docs build+check:links / user-view-check / case 06·61·98·42 全 rc=0 且 PASS；失败有输出 = T749 变异 A/B/C/D 必红并点名具体 token 与还原复绿（另 T745 A–F、T746 A/B/C、T747 A/B、T736 A/B/C 全过）；失败无输出 = 不适用：纯静态按需规程/文档验收，无外部服务失败面；无凭据/超时 = 不适用：纯本地静态验证，零网络/零凭据。

## 数据通道

- 被测实现的数据通道 = 仓库内技能/卡/内核/README/讨论记录/文档站/product/测试文本文件（`.agents/skills/{in-your-own-words,show-me-your-work,README}.md`、`.agents/prompts/product-manager.md`、`.agents/common/role-kernel.md`、`.nao-fleet/discussions/D7-pstack-followup-skills/{notes,research}.md`、`.nao-fleet/task-idx.md`、`apps/document/content/skills.md`、`.nao-fleet/product.md`、`tests/t4/cases/*.sh`），断言经 `git diff`、文件全文/行段、`grep`、`wc -l`、章节/表格计数与命令输出读取，不依赖全局变量。
- 子 shell / 子进程已实跑：`bash .agents/scripts/nao-fleet.sh check` / `workbench acceptance D7`、`bash tests/t4/run.sh --case …`、`npm run …`、`node apps/user-view-check/check.mjs`、`gh pr view`；门禁运行前后 `git status --porcelain` 空（写本报告前），临时夹具/日志与 docs 构建产物在 `/tmp` / git 忽略目录内并已收尾。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline -5
git show --stat ba59e17; git show --shortstat --oneline ba59e17
git diff main...HEAD --name-status; git diff main...HEAD --stat
git diff main...HEAD -- .agents/prompts/product-manager.md .agents/common/role-kernel.md .agents/skills/README.md .nao-fleet/discussions/D7-pstack-followup-skills/notes.md .nao-fleet/discussions/D7-pstack-followup-skills/research.md .nao-fleet/task-idx.md
git diff main...HEAD -- apps/document/content/skills.md .nao-fleet/product.md tests/t4/cases/06-contract-guards.sh tests/t4/cases/98-taste.sh
git diff main...HEAD -- tests/t4/cases/61-rule-carriers.sh
wc -l .agents/skills/in-your-own-words.md .agents/skills/show-me-your-work.md .agents/prompts/product-manager.md .agents/common/role-kernel.md .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md; grep -c '^|' .nao-fleet/product.md
grep -n '按需读规程\|card version\|已发布 npm 版本\|T749\|/skills' .nao-fleet/product.md
grep -n '18 份\|19 份\|20 份' apps/document/content/skills.md
awk '/^## 二、按需读规程/{f=1;next} f&&/^## /{exit} f&&/^\| `\$NAO_SKILLS\/\.agents\/skills\//{n++} END{print "skills_table_rows="n}' apps/document/content/skills.md
grep -nE '18 份|19 份' apps/document/content/skills.md .nao-fleet/product.md
find .agents -type f | wc -l
find .agents/skills -maxdepth 1 -type f -name '*.md' ! -name README.md | wc -l
for f in .agents/prompts/*.md; do printf '%s: ' "$(basename $f)"; grep -E '^(version|updated):' "$f" | tr '\n' ' '; echo; done
git diff --name-only main...HEAD -- .agents/roles.yaml .agents/workflows.yaml .agents/scripts bin package.json package-lock.json .agents/templates .agents/checklists .agents/prompts/architecture-designer.md .agents/prompts/uiux-designer.md .agents/prompts/frontend-developer.md .agents/prompts/backend-developer.md .agents/prompts/test-engineer.md .agents/prompts/infra-engineer.md apps/document/.vitepress docs .nao-fleet/discussions/D1-pm-workbench .nao-fleet/discussions/D2-pm-routing .nao-fleet/discussions/D3-pm-workbench .nao-fleet/discussions/D4-taste-memory .nao-fleet/discussions/D5-pstack-skills .nao-fleet/discussions/D6-pi-compaction
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash .agents/scripts/nao-fleet.sh workbench acceptance D7
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 98
bash tests/t4/run.sh --case 42
gh pr view 616 --json state,isDraft,title,headRefName,baseRefName,body --jq '{state,isDraft,title,headRefName,baseRefName,body}'
```

## ② 实测数字

- 环境：静默工作区 `git status --porcelain` 空 · HEAD `ba59e17` · 分支 `feat/615-t749-explicit-skills`。
- `check`：rc=0 / `check: OK · roles=7 · files=144`；`find .agents -type f | wc -l` = **144**（一致）。
- `npm run check:agents`：rc=0。
- `workbench acceptance D7`：rc=0 —— 类型 `iteration`；`notes.md ✅` / `research.md ✅`；gates `options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅`；缺产物 0 个。
- 文档站 `build`：rc=0（`build complete in 8.70s`）；`check:links`：rc=0（`扫描 130 个文件（html 42）· 校验 335 个资源属性 · 外链 0 处 · 图标 84 条 / 2 个唯一文件`）。
- `user-view-check`：rc=0（`扫描 41 个文件，未发现裸写机制路径`）。
- 目标用例（均 `RESULT: PASS`，SKIP=0 · DEGRADE=0）：
  - `--case 61`：rc=0 · PASS=205 · FAIL=0 · NOTE=0（T749 files=144/真仓/夹具基线/变异 A–D 必红+还原复绿；T745 变异 A–F、T746 A/B/C、T747 A/B、T736 A/B/C 全过）
  - `--case 06`：rc=0 · PASS=401 · FAIL=0 · NOTE=2（白名单 `06:static-contract`×2，`files=144`）
  - `--case 98`：rc=0 · PASS=169 · FAIL=0 · NOTE=0
  - `--case 42`：rc=0 · PASS=45 · FAIL=0 · NOTE=0
- 注册用例：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = **87**；functions：`grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt` = **384**（均不变）。
- 文件行数：`in-your-own-words.md` **31 行**（≤40）；`show-me-your-work.md` **69 行**（55–85）；`product-manager.md` **143 行**（≤180，version 58 / updated 2026-12-31）；`role-kernel.md` **45 行**（≤60）；`product.md` **110 行**（≤120）/ **10** 章 / **0** 表格；`已发布 npm 版本：0.67.0` 未变。
- 按需规程：`.agents/skills/*.md` 共 21 个（含 `README.md` ⇒ 扁平规程 **20 份**）；`skills.md` `20 份` 4 处、表行 **20**、无 `18/19 份` 残留；`product.md` 无 `按需读规程 18/19 份` / `skills 18/19 份` 残留。
- 角色卡：仅 PM 卡变更（version 57→58 / updated 2026-12-31 / 143 行）；其它 6 卡版本/updated 未动（arch19 / uiux11 / rd-fe22 / rd-be21 / qa22 / rd-infra13）。
- D7：notes `状态：decided` / `promoted-to：T749`，追加 2026-12-31 推进决策；未决保留 why/how 后置（③）、方案 B（④）、效果观察（⑤）；research `状态：decided`；task-idx Discussions D7 行 `decided`。
- 改动面：`git show --shortstat ba59e17` = `13 files changed, 245 insertions(+), 24 deletions(-)`；`git diff --shortstat main...HEAD` = `16 files changed, 365 insertions(+), 26 deletions(-)`（+ T749 kickoff/prd/workflow 与 task-idx）。白名单外 diff 空（其它角色卡/模板/检查表/文档页面/roles/workflows/scripts/bin/package/历史讨论 D1–D6/发布说明 0 改动）。
- PR #616：`OPEN` / `Draft=true` / head `feat/615-t749-explicit-skills` / base `main`；正文含 `Closes #615`、`## 文档同步` 节、`## 调用点清单` 节，文档同步（skills.md 18→20、机制指针/D7/product 基线、README/其它文档无需改动、广播 `card pm v58` 归 PM）与实况一致。

## 缺陷（闭环）

- 无（非阻塞观察见「三身份核对·发现」）

## ③ 逐 AC 结论

- **AC1**：PASS —— `.agents/skills/in-your-own-words.md`（31 行，frontmatter description）写死显式触发硬约束：仅用户明确要求「复述 / 确认理解 / in-your-own-words」或明确告知 PM「你需要复述」时调用；不每次需求/开工自动复述、不设固定门禁、不在普通对话主动调用；四步动作（用自己的话复述目标/问题/关键约束·非目标/不确定点 → 只请用户确认对/不对/哪里偏 → 确认前停住不进实现/派单/写 PRD 定稿 → 确认后按纠正理解继续）；输出精炼 ≤15–20 行、用户语言、不编造未说内容、不确定项明示、不泄露敏感值；保留 `来源：cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT` 且声明非逐字复制。`product-manager.md` 按需技能首行新增 in-your-own-words 指针（仅显式要求时读、不自动调用、不设门禁），version=58 / updated=2026-12-31 / 143 行 ≤180，diff 仅 frontmatter 与按需技能行拆分无其它删改；`skills/README.md` 已登记（含显式触发/来源）。
- **AC2**：PASS —— `.agents/skills/show-me-your-work.md`（69 行，frontmatter description）含：显式触发（用户明确要求或 PM 显式要求 worker，不自动/不在收尾每轮或定时刷/不设门禁）；默认锚点=当前会话本次请求之前最后一条用户消息/确认（含「继续 / 确认」）之后变更，可任务号/时间窗/只报阻塞覆盖，无锚点/首次对话标「当前任务 / 会话全量」；证据源清单（kickoff/prd/qa-verify/fix-note/defects、task-idx/task-archive、logs `--audit`/`--raw`、workbench acceptance、PR/commit、QA 报告、usage、会话上下文）；全角色可用 + worker 5–12 行 / PM 60–80 行两项模板；PM 只读持久证据/日志/任务产物汇总、**v1 不做 PM 通过 intercom 主动向 worker 发汇报请求**、不打断在线 worker、缺失标「未记录 / 未核」；不新增 TSV/运行时/CLI/脚本/持久 cursor（方案 B 后置）；只读/不编造/关键决策带出处/不泄露敏感值/不贴大段原始 JSON·日志/用户可读少黑话；保留 `来源：cursor/plugins · pstack（skills/show-me-your-work）· 作者 poteto（Lauren Tan）· MIT` 与非逐字复制声明。`role-kernel.md` 仅新增一行 `show-me-your-work.md` 全角色指针（显式要求汇报/查进展时读、显式触发、不自动；45 行 ≤60），其它内容未改；`skills/README.md` 已登记。
- **AC3**：PASS —— D7 `notes.md` `状态：decided`、`promoted-to：T749`，决策节追加 2026-12-31 用户确认推进实现（两技能落 T749、范围/落点、显式触发/不自动/不设门禁、方案 A/锚点/全角色/worker 5–12 行·PM 60–80 行、v1 不 intercom 请求 worker、无 TSV/运行时/CLI/持久 cursor、PM 卡 v58 + role-kernel 指针），保留未决（③ why/how 后置评估、④ 方案 B、⑤ 效果观察）；`research.md` `状态：decided` 与 notes 一致；`task-idx.md` Discussions D7 行改为 `decided`（promoted 列按 D5 约定保持 `—`）；`workbench acceptance D7` rc=0（notes/research ✅、三门 ✅、缺产物 0）。未决①与 research 将来时表述的陈旧为非阻塞观察（见发现）。
- **AC4**：PASS —— `apps/document/content/skills.md` description/正文/标题/表下说明 4 处 `20 份` 一致，第二节表行 = **20**，新增两行 `$NAO_SKILLS/.agents/skills/{in-your-own-words,show-me-your-work}.md`（给谁/何时读/讲什么含显式触发与不自动/v1 不 TSV·不主动向 worker 发请求），无旧 18/19 份残留；docs build rc=0、check:links rc=0（130 文件 / html 42 / 335 属性 / 外链 0 / 图标 84 条·2 唯一文件）、user-view-check rc=0（41 文件）；`product.md` 110 行 ≤120 / 10 章 / 0 表格 / 按需 20 份 / T749 现状条目（两技能边界·落点·署名·PM 卡 v58·role-kernel 指针·`/skills` 20 份）/ 角色卡行数 pm143 与版本 pm58 及 updated（pm/rd-be/rd-fe 2026-12-31）/ 变更记录追加（保持 0.67.0、确认人 2026-12-31）/ 非目标段未改；`check` rc=0（roles=7 · files=144）、`check:agents` rc=0、case 06 PASS=401（NOTE=2 白名单）/ 61 PASS=205 / 98 PASS=169 / 42 PASS=45，functions=384、例数 87 不变；case 61 T749 断言与变异 A–D 及 T745/T746/T747 既有断言全有效。
- **AC5**：PASS —— `main...HEAD` 16 文件 = 两新技能 + PM 卡 + role-kernel + skills README + D7 notes/research + skills.md + product.md + task-idx + case 06/61/98 + T749 任务文件（kickoff/prd/workflow）；`git show --stat ba59e17` 13 文件同上（不含任务文件）；禁止面 diff 空（其它角色卡/模板/检查表/文档页面/roles.yaml/workflows.yaml/scripts/bin/package.json/package-lock/历史讨论 D1–D6/发布说明 0 改动）；未改版本号、未发布/未建 tag；PR #616 正文含「文档同步」节与 `Closes #615`。**广播 `card pm v58` 归 PM 验收后执行并留证，QA 未代广播、未改卡；归档行/空闲快照待 PM 合前提交。**

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按 PRD/kickoff 与派单明确不跑，留发版前/批次 QA。
- PM 广播（`card pm v58`）：AC5 待办归 PM 验收后执行；本轮 QA 未广播，待 PM 留证。
- 方案 B（决策轨迹 TSV）、持久 cursor、CLI/脚本/运行时/新配置/新 gate/新 workflow、v1 PM 经 intercom 向 worker 发请求、D7 其它候选（why/how 等）：PRD 明确不做，本单仅两按需规程与指针/记录/文档/测试同步。
- 归档行/空闲快照：按分工由 PM 合前提交，本轮未改 task-idx（除验收报告新增）。
- 两技能的真实会话触发/输出效果：静态验收（文本约束与模板），未在真实下游会话运行验证（P3 级且非本单门禁）；无效果基准（D7 已列未决）。
- 视觉/UI 呈现人工验收：不适用：机制按需规程/文档/指针/断言改动，无用户可见视觉界面。
- 外部 pstack 原文逐字比对：未联网；按非逐字复制声明与 MIT 署名核对，未搬运原文。

## 结论（放行 / 不放行）

**放行。** AC1–AC5 全部 PASS，门禁 `check=0 · docs-build=0 · repro=na · regression-test=0`（feat 必选 `qa-verify.md` + `check` 齐备），`workbench acceptance D7` rc=0 且三门全过，目标用例 06/61/98/42 全 PASS 且 T749 变异 A–D 与既有变异均有效。已知残留：广播 `card pm v58` 归 PM 验收后执行并留证；全量测试归发版前；归档行/空闲快照待 PM 合前提交；两处非阻塞观察（D7 未决①/research 将来时表述、v1 intercom 限制未单独变异）见「发现」。
