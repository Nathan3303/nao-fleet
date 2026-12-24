# PRD · 流程闭环：PR Closes 约定与台账归档时点前移

- 任务：**T692**（Issue [#496](https://github.com/Nathan3303/nao-fleet/issues/496)）· 分支 `feat/496-workflow-loop-closure` · 类型：feat / 机制约定
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「先做 1+3 吧」→ 方向 3 流程闭环）

## TL;DR

- **做什么**：① 有 Issue 的 PR 正文必须写 `Closes #<n>`（合并自动关单），写进规范/模板/PM 清单；② 台账归档行改到「验收通过后、合并前」随任务分支提交，消除合并后 stash 债务。
- **给谁**：PM / RD（每次合并都要用）。
- **成功标准**：规范与模板口径一致；旧口径（归档随下一任务 PR / 合并后暂存）无矛盾残留；PM 清单合并前核对项含「归档行已在分支」。
- **不做什么**：不改任务台账结构/状态值域；不加联网 check 探针；不改合并执行方（仍是 RD）。

## 一、问题证据

- 本轮 T684/T685/T686 合并后 Issue #477/#479/#481 仍 Open，直到 2026-12-24 手动补关；而 #484（RD 在 PR 正文写了 `Closes #484`）合并后自动关闭。模板里已有 `- Issue：Closes #<id>` 一行，但规范没有强制与验收核对点。
- T684–T688 的归档行因为「合并后事实走 BR5 暂存」→ main 上台账一度显示「进行中」（用户两次追问）；T689/T691 又为台账单开收尾/归档 PR（#483/#492/#495），每次多一轮 PR 往返。
- 反证（不是问题）：发布后事实（npm 核验 / Release 标题核验 / 会话快照）确实只能在发布后产生，BR5 仍需保留给这类事实。

## 二、目标指标

- 有 Issue 的 PR 自动关单覆盖率：本轮 3/6 → 目标 ≥ 全部（PR 正文 `Closes #<n>` 进规范与验收核对）。
- 合并后台账陈旧次数：本轮 4 次（T684–T688）→ 0（归档行随任务 PR 进 main）。
- 台账类补 PR 数量：本轮 3 个（#483/#492/#495）→ 0（不再为归档另开 PR）。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 0.5 人天 = 4。

## 三、范围 / 非范围

- **范围内**：`.agents/skills/github-flow.md`（阶段 6/8 表格、PR 模板与 Reviewer 节、BR5 措辞）· `.github/pull_request_template.md` 与 `.agents/templates/github/pull_request_template.md.example`（同步）· `.agents/checklists/pm.md`（收尾核对段 + 合并前核对项）· `.agents/skills/pm-operations.md`（§一 验收闭环/合并闸门、§五 交付归档时机）措辞对齐。
- **非范围**：不改 `task-idx.md`/`task-archive.md` 结构与状态值域 —— 理由：本次只改时点与约定。
- **非范围**：不加 `check` 机械探针 —— 理由：Issue 在平台需联网，`check` 离线；归档时点靠清单核对。
- **非范围**：不改角色卡（避免 version bump/广播）—— 理由：规范与清单已足够触发。

## 四、用户场景

- **PM 验收合并前**：按清单核对 PR 正文含 `Closes #<n>`、归档行已提交在分支并推送；合并后 Issue 自动关闭、台账已是最新，无需再补 PR。
- **RD 合并**：合并命令不变（`--squash` + `--subject` + `--body-file`）；正文带 `Closes` 即自动关单。
- **发布后**：npm 核验等发布后事实仍按 BR5 走发布提交/下一 PR。

## 五、业务规则

- **PR 正文 `Closes`**：有 Issue 的 PR 必须写 `Closes #<n>`（模板已有该行；降级无 Issue 写「降级：无 Issue」）；PM 验收评论前核对；缺则打回补。
- **归档时点前移**：PM 在验收通过后、授权合并前，把「task-idx 删本任务行 + task-archive 加已合并行」提交到本任务分支并推送，随任务 PR 进 main；合并后不再产生台账改动。
- **BR5 收窄**：仅「合并后/发布后才产生的事实」（npm 核验结果、Release 标题核验、角色卡广播登记、会话交接快照）继续按 BR5 走发布提交或下一任务 PR；台账归档不再属 BR5。
- **旧口径清理**：全 `.agents/` 中「归档随下一任务 PR / 合并后暂存」的表述改为新口径，不留矛盾。
- **Issue 收尾核对段**（T688 新增）文案同步：优先 `Closes #<n>` 自动关单；未自动关则合并后手工关并 `gh issue list --state open` 复核。

## 六、NFRs

- **可回滚**：文档/模板改动，单条 revert 可退。
- **零矛盾**：`grep` 全 `.agents/` 无旧口径残留（列出该动/该留）。
- **兼容**：PR 模板两份逐字同步；`check` / `check:agents` 不回归。
- **可核**：改动处可逐条 grep 核对。

## 七、AC

验证接缝候选：`bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents` + 文档站 `build`/`check:links` + grep 旧口径残留核对（待 QA 确认）。

### 主路径

- **AC1**：Given `github-flow.md` 的 PR 模板与 Reviewer 节 + `checklists/pm.md`，When 查看，Then 明确「有 Issue 的 PR 正文必须写 `Closes #<n>`；PM 验收核对；降级无 Issue 写降级说明」。

### 异常

- **AC2**：Given 归档时点新规则，When 查看 `github-flow.md`（阶段 6/8、BR5）与 `pm-operations.md`（验收闭环/交付归档），Then 明确「归档行在验收通过后、合并前随任务分支提交」；BR5 只保留给发布后事实；旧口径（归档随下一任务 PR/合并后暂存）无残留。

### 边界

- **AC3**：Given PR 模板两份文件（`.github/pull_request_template.md` 与 `.agents/templates/github/pull_request_template.md.example`），When 对比，Then 改动同步一致（diff 为零或仅允许既有差异，若有既有差异需列出并说明）。

### 负向闭环

- **AC4**：Given `checklists/pm.md` 合并前核对项，When 查看，Then 含「归档行已提交在分支并推送」与「PR 正文含 `Closes #<n>`」两项；Issue 收尾核对段文案与新口径一致（不再只说手工关）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `bash .agents/scripts/nao-fleet.sh check` · `npm run check:agents` · `npm run build --prefix apps/document` · `npm run check:links --prefix apps/document` · `node apps/user-view-check/check.mjs`，Then 均 rc=0；无角色卡改动（version 未变）。

## 八、上线闭环

- **发布节奏**：PATCH（机制文档约定）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行（按新规则归档行随本 PR）。

## 九、变更治理

- **谁定**：PM；约定文案变更须同批改规范 + 模板 + 清单（三处一致）。
- **怎么改**：新增流程约定须同批更新 `github-flow.md`、对应模板与 `checklists/pm.md`；改角色卡另按版本纪律。
- **ADR**：不需要 —— 理由：流程文案约定，无架构取舍。
