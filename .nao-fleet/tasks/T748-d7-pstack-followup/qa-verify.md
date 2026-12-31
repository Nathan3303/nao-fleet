# QA 独立验收报告 · T748（记录讨论 D7：pstack 后续技能与只读汇报层）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T748-d7-pstack-followup/kickoff.md`（AC1–AC3）· PR #614（`Closes #613`）
- 被测：分支 `docs/613-t748-d7-pstack-followup` · 提交 `3576689`（PR #614 OPEN/Draft，`docs/613-t748-d7-pstack-followup` → `main`）
- 派单范围：docs 记录独立验收 T748 AC1–AC3（D7 notes/research 忠实度与来源/局限、task-idx Discussions 索引、acceptance D7 与门禁、范围守恒）；**不跑全量**；未改 D7 记录/索引/其它文件（仅新增本报告）；不立项、不实现、不合并、不发布。
- 派单作用域与变异：断言作用域 = D7 `notes.md` / `research.md` 全文与 kickoff 关键决定逐项比对（头/触发/默认范围/角色/v1 限制/候选分层/未决 5 项/来源/局限）、task-idx Discussions 精确整行、`workbench acceptance D7` 契约输出、门禁输出与 git diff 路径面；变异 = 本单为 docs 记录且无代码/测试改动，无专属新增变异；既有 `--case 62` 自带 4 条变异自证 PASS、`--case 06` 契约负控 PASS，`workbench acceptance D7` 的三门判据在真仓实跑验证。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> docs 必选 gate = `qa-verify.md` + `check` + `docs-build`；AC 另要求 `check:agents`、`workbench acceptance D7`、user-view-check、目标用例 06/62。`repro=na`（无 fix repro）；`regression-test=0` 指目标用例 06/62 全 PASS（**非全量**）。`docs-build=0` = `npm run build --prefix apps/document` 与 `check:links` 均 rc=0。跑门禁时静默工作区：`git status --porcelain` 空、同一工作区无并行门禁，HEAD `3576689`。

## 三身份核对（可否 / 范围外 / 发现）

- **可否（可行性）**：能 —— AC1–AC3 全部 PASS；D7 忠实记录讨论结论与来源/局限，状态保持 `open`、`promoted-to：—`，索引与 acceptance 全过，门禁与范围守恒；QA 放行。
- **范围外（未做）**：全量 `test:t4:full` / `npm test`；立项/实现 `in-your-own-words` / `show-me-your-work`（本轮只记录，未立项未实现）；合并/发布；**归档行 / 空闲快照待 PM 合前提交（QA 未改 task-idx）**；文档站/README/product/技能/模板/检查表均未改（仅对其既有状态跑 build/check:links/user-view-check 佐证无回归）；视觉/UI 呈现验收（不适用）。
- **发现（不阻塞本单）**：无阻塞缺陷；未发现编造来源、漏关键决定或越界改动。说明性核对：`notes.md` 68 行、0 表格（模板无表格）；`research.md` 41 行、适配三栏表 7 行 = 1 表（符合模板）；D7 状态 `open` / `promoted-to：—` / 未决 5 项齐备；task-idx Discussions 段 D6 后新增 D7 行、Tasks 段含 T748 进行态行（均属 PM 允许行）。

## 测试计划

- 测什么：
  - AC1：`notes.md`/`research.md` 对照 kickoff 派单要点逐项：头（D7/open/promoted-to —/关联 2026-12-31）、`in-your-own-words`（仅显式触发、非每次/不自动/无固定门禁、MIT 署名）、`show-me-your-work`（方案 A 只读汇报层：无 TSV/运行时/CLI/持久 cursor；显式触发；默认范围=上次用户消息/确认后变更+可覆盖+无锚点标当前任务/会话全量；全角色 worker 5–12 行/PM 60–80 行；v1 不通过 intercom 向 worker 发显式汇报请求、PM 只读持久证据/日志/产物、缺失标未核/未记录；只读不编造/证据指针/不泄露敏感值/不贴大段原文；署名）、其他候选观察/后置、不引入 Cursor 专属与非主线、D5（T739–T741）不重复、未决 5 项、下一步；research 来源/作者 poteto（Lauren Tan）/MIT/链接/路径/核对日期/局限（未逐行精读全部 40+ skills、未做效果基准）。
  - AC2：`task-idx.md` Discussions 段 D7 行逐字；`workbench acceptance D7` rc=0（notes/research ✅、三门 ✅、缺产物 0）；D7 保持 open、`promoted-to：—`。
  - AC3：`check` / `check:agents` / docs build / check:links / user-view-check / `--case 06` / `--case 62` 实跑精确数字；files=142 / functions=384 / 例数 87 守恒；`git diff main...HEAD --stat` 与 `git show --stat 3576689` 范围；禁止面零改动；PR #614 正文含文档同步节与 `Closes #613`。
- 不测什么：全量 `test:t4:full` / `npm test`（kickoff 不跑）；实现/立项/发布/合并；归档行与空闲快照（PM 合前提交）；真实外部 pstack 仓再次联网核对（以 research 记录的本轮核对范围与局限为准，不声称超出其范围）。
- 风险评估：最高风险为「讨论记录漏关键决定或编造来源/超出核对范围」与「索引/acceptance 契约不一致」；以 notes/research 逐项对照 kickoff、来源/局限显式声明、task-idx 精确行 + acceptance D7 实跑、PR/门禁实测缓解。

## 分层对齐

- 文档/配置层（D7 notes/research、task-idx、T748 kickoff/workflow）：纯文本逐项静态核对 + 表格/状态/行数 grep + `check` + `workbench acceptance D7`。
- 契约/回归层：`--case 06`（机制契约/files=142）、`--case 62`（帮助分级静态契约与 4 条变异）、文档站 build/check:links、user-view-check。
- 各态断言：成功态 = `check` / `check:agents` / acceptance D7 / docs build+check:links / user-view-check / case 06 / case 62 全 rc=0 且 PASS；失败有输出 = 不适用：纯讨论记录无失败执行路径（既有 `--case 62` 4 条变异负控 PASS 佐证静态守卫有效）；失败无输出 = 不适用：无外部服务/无运行时逻辑；无凭据/超时 = 不适用：纯本地静态验证，零网络/零凭据。

## 数据通道

- 被测实现的数据通道 = 仓库内讨论记录与索引文本（`.nao-fleet/discussions/D7-pstack-followup-skills/{notes,research}.md`、`.nao-fleet/task-idx.md`、T748 任务文件），断言经文件全文/行段、`grep`、`wc -l`、`workbench acceptance D7` 只读解析输出与 `git diff` 读取，不依赖全局变量。
- 子 shell / 子进程已实跑：`bash .agents/scripts/nao-fleet.sh workbench acceptance D7`、`bash tests/t4/run.sh --case …`、`npm run …`、`node apps/user-view-check/check.mjs`、`gh pr view`；门禁运行前后 `git status --porcelain` 空（写本报告前），临时夹具/缓存与 docs 构建产物在 `/tmp` / git 忽略目录内并已收尾。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline -5
git show --stat 3576689; git show --shortstat --oneline 3576689
git diff main...HEAD --name-status; git diff main...HEAD --stat
git diff main...HEAD -- .nao-fleet/task-idx.md
wc -l .nao-fleet/discussions/D7-pstack-followup-skills/notes.md .nao-fleet/discussions/D7-pstack-followup-skills/research.md
grep -c '^|' .nao-fleet/discussions/D7-pstack-followup-skills/notes.md
grep -c '^|' .nao-fleet/discussions/D7-pstack-followup-skills/research.md
grep -n '^- D7 ·' .nao-fleet/task-idx.md
head -12 .nao-fleet/discussions/D7-pstack-followup-skills/notes.md
head -10 .nao-fleet/discussions/D7-pstack-followup-skills/research.md
grep -c 'promoted-to：—' .nao-fleet/discussions/D7-pstack-followup-skills/notes.md
grep -c '^- 状态：open' .nao-fleet/discussions/D7-pstack-followup-skills/notes.md
grep -c '^- 状态：open' .nao-fleet/discussions/D7-pstack-followup-skills/research.md
grep -c '^- [①②③④⑤]' .nao-fleet/discussions/D7-pstack-followup-skills/notes.md
git diff --name-only main...HEAD -- .agents apps bin package.json package-lock.json tests docs .nao-fleet/product.md .nao-fleet/discussions/D1-pm-workbench .nao-fleet/discussions/D2-pm-routing .nao-fleet/discussions/D3-pm-workbench .nao-fleet/discussions/D4-taste-memory .nao-fleet/discussions/D5-pstack-skills .nao-fleet/discussions/D6-pi-compaction
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash .agents/scripts/nao-fleet.sh workbench acceptance D7
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
gh pr view 614 --json state,isDraft,title,headRefName,baseRefName,body --jq '{state,isDraft,title,headRefName,baseRefName,body}'
```

## ② 实测数字

- 环境：静默工作区 `git status --porcelain` 空 · HEAD `3576689` · 分支 `docs/613-t748-d7-pstack-followup`。
- `check`：rc=0 / `check: OK · roles=7 · files=142`。
- `npm run check:agents`：rc=0。
- `workbench acceptance D7`：rc=0 —— 类型 `iteration`；`notes.md ✅` / `research.md ✅`；gates `options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅`；缺产物 0 个。
- 文档站 `build`：rc=0（`build complete in 7.50s`）；`check:links`：rc=0（`扫描 130 个文件（html 42）· 校验 335 个资源属性 · 外链 0 处 · 图标 84 条 / 2 个唯一文件`）。
- `user-view-check`：rc=0（`扫描 41 个文件，未发现裸写机制路径`）。
- 目标用例（均 `RESULT: PASS`，SKIP=0 · DEGRADE=0）：
  - `--case 06`：rc=0 · PASS=401 · FAIL=0 · NOTE=2（白名单 `06:static-contract`×2）
  - `--case 62`：rc=0 · PASS=196 · FAIL=0 · NOTE=0（含 4 条变异自证）
- 注册用例：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = **87**；functions：`grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt` = **384**（均不变）。
- D7 文件：`notes.md` **68 行** / 0 表格；`research.md` **41 行** / 适配三栏表 1 张（7 行）；两文件均 `- 状态：open`；notes 含 `promoted-to：—`（1 处）；notes 未决项 `①–⑤` 共 **5** 条；MIT 署名两文件各命中 2 处。
- task-idx：`grep -n '^- D7 ·'` → 第 102 行逐字 `- D7 · pstack 后续技能（显式复述与汇报类） · open · pm · — · discussions/D7-pstack-followup-skills/`（D6 行之后）；Tasks 段含 T748 进行态行。
- 改动面：`git show --shortstat 3576689` = `3 files changed, 110 insertions(+)`（D7 两文件 + task-idx）；`git diff --shortstat main...HEAD` = `5 files changed, 162 insertions(+), 2 deletions(-)`（+ T748 kickoff/workflow）。禁止面 diff 空（代码/脚本/测试/角色卡/技能/模板/检查表/文档站/product/历史讨论/发布说明 0 改动）。
- PR #614：`OPEN` / `Draft=true` / head `docs/613-t748-d7-pstack-followup` / base `main`；正文含 `Closes #613`、`## 文档同步` 节、`## 调用点清单` 节；文档同步说明（仅讨论记录与索引，无用户文档站/README/product 改动）与实况一致。

## 缺陷（闭环）

- 无（说明性观察见「三身份核对·发现」）

## ③ 逐 AC 结论

- **AC1**：PASS —— D7 `notes.md` / `research.md` 按模板齐全（notes 无表格、research 适配三栏表格符合模板）。逐项核对 kickoff 要点均在：头 `D7 / open / promoted-to：— / 关联 2026-12-31（Issue #613 / T748）`；`in-your-own-words` 仅用户显式要求复述/确认理解/in-your-own-words 或明确告知 PM 需要复述时触发，不每次/不自动/不设固定门禁，含 `来源：cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT`；`show-me-your-work` 方案 A 只读汇报层（不写 TSV/不新增运行时记录格式/持久 cursor/CLI/脚本）、显式触发、默认范围=本次请求之前最后一条用户消息/确认（含「继续/确认」）之后变更并支持任务号/时间窗/只报阻塞覆盖、无锚点/首次对话标注当前任务/会话全量、全角色可用（worker 5–12 行 / PM 60–80 行）、v1 不做 PM 经 intercom 向 worker 发显式汇报请求（PM 只读持久证据/worker 日志/任务产物、证据不足标未记录/未核、不打断在线 worker）、输出只读不编造/证据指针/少黑话/不泄露敏感值/不贴大段原文、含署名；其他候选 `why/how/sharpen/reframe/figure-it-out/recall/ketchup/explain-the-number/benchmark-checklist/session-pickup/pause-safely/multi-phase-plan` 均标观察/后置；不引入 `poteto-mode/playbooks/arena/swarm/automations` 等；T739–T741 已落地项不重复；未决 5 项齐备；未编造未核事实/来源。research 如实写核对范围与局限（README/目录/description 与两个 SKILL.md，未逐行精读全部 40+ skills/playbooks、未做效果基准）、来源仓库链接、作者 poteto（Lauren Tan）、LICENSE MIT（Copyright (c) 2026 Lauren Tan）、各技能路径与 MIT 署名规范。
- **AC2**：PASS —— `.nao-fleet/task-idx.md:102` Discussions 段在 D6 后逐字新增 `- D7 · pstack 后续技能（显式复述与汇报类） · open · pm · — · discussions/D7-pstack-followup-skills/`；`workbench acceptance D7` rc=0（notes/research ✅、options-and-tradeoffs/recommendation/open-questions 三门 ✅、缺产物 0）；D7 状态保持 `open`、`promoted-to：—`（未立项、未实现）。
- **AC3**：PASS —— `check` rc=0（roles=7 · files=142）；`npm run check:agents` rc=0；docs build rc=0 且 `check:links` rc=0（130 文件 / html 42 / 335 资源属性 / 外链 0 / 图标 84 条·2 唯一文件）；`user-view-check` rc=0（41 文件）；`--case 06` PASS=401（FAIL=0 · NOTE=2 白名单）；`--case 62` PASS=196（FAIL=0 · NOTE=0）；例数 87 / functions 384 不变；`main...HEAD` 仅 D7 两文件 + task-idx + T748 任务文件（+ PM 行），`3576689` 仅 3 文件，禁止面 diff 空；PR #614 正文含「文档同步」节与 `Closes #613`。**归档行/空闲快照按分工待 PM 合前提交，本轮 QA 未改 task-idx。**

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按 kickoff 门禁与派单明确不跑，留发版前/批次 QA。
- 归档行 / 空闲快照：按分工由 PM 在验收通过后、合并前提交，本轮未核（非本轮交付）。
- 立项 / 实现 / 合并 / 发布：D7 明确保持 `open`、`promoted-to：—`，本轮只记录讨论，不适用。
- 视觉/UI 呈现人工验收：不适用：纯讨论记录与索引改动，无用户可见视觉。
- 外部来源联网复核：未再次联网核对 pstack 上游；以 `research.md` 明示的本轮核对范围与局限为准，不主张超出其范围的结论。

## 结论（放行 / 不放行）

**放行。** AC1–AC3 全部 PASS，门禁 `check=0 · docs-build=0 · repro=na · regression-test=0`（docs 必选 `qa-verify.md` + `check` + `docs-build` 齐备），`workbench acceptance D7` rc=0 且三门全过，目标用例 06/62 全 PASS。已知残留：全量测试归发版前；归档行/空闲快照待 PM 合前提交；D7 保持 open 不立项不实现。
