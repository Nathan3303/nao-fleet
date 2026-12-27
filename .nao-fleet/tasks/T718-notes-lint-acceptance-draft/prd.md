# PRD · 发布说明用户正文体检 + draft acceptance-comment

- 任务：**T718**（Issue [#552](https://github.com/Nathan3303/nao-fleet/issues/552)）· 分支 `feat/552-t718` · 类型：feat
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户「按推荐」= I + G；I 来自 T714/T717 两次 DEF 教训）

## TL;DR

- **做什么**：
  - **I · release prep「notes 用户正文核对」**：`workbench release prep <任务>` 增加核对：读任务目录 `release-notes-v*.md`，只扫用户正文节（`## 本次更新` 与 `## ⚠️ 请留意` 到下一个 `## ` 之前），命中以下疑似内部痕迹→列行号 ⚠️：
    - 路径/文件名：`.nao-fleet/`、`.agents/`、`docs/`、`qa-verify.md`、`prd.md`、`kickoff.md`、`task-idx.md`、`workflows.yaml`、`workflow.txt`、`functions.txt`、`release-notes-v`、`fix-note.md`、`notes.md`、`research.md`；
    - 内部任务号：`T` + 3–4 位数字（如 `T715`）；
    - 内部术语/实现词：`schema:\d` / `schema 仍为` / `warn-only` / `stdout` / `stderr` / `rc=` / `exit=` / `HEAD=`；
    - 内部标识：`workbench_[a-z_]+`、`tasks_[a-z_]+`、`check_[a-z_]+`（小写下划线函数名）。
    - 输出：新增一节或追加行（建议独立行组「notes 用户正文核对：」）；命中 `⚠️ N 处疑似内部痕迹（L8: …；L13: …）——建议移入技术细节节由 PM/QA 判断`（列前若干条，如 ≤5 条 + 总数）；清零 `✅ 无内部痕迹`；无 notes 文件沿用既有「未核/缺 notes」口径不重复报；不改变 release prep rc 语义与既有 5 节内容；不写文件。参考笔记规范 `.agents/common/release-notes.md` 口径对齐（若规范已有词表可复用/引用）。
  - **G · `workbench draft acceptance-comment <任务号>`**：只读 stdout 验收评论草稿：
    - 标题行 `**<任务号> PM 验收：通过 / 不放行（请二选一，删另一项）**`（或清晰标记二选一）；
    - 逐 AC 行：读 `prd.md` §七 各 `- **ACn**：…`（截断首句/摘要），每行形如 `- **ACn**：待填（事实：…）`，注明「仅列事实，是否满足由 PM 人工判定」；无 prd/AC 时如实提示（docs/chore 可提示无 AC 或按 kickoff AC 指针）；
    - 门禁行：复用 acceptance 的 QA 门禁解析（qa-verify 数字摘要），无 qa-verify → `未核（无 QA 报告）`；
    - 证据提交行：复用 `workbench_qa_evidence` 状态（一致/过期/未记录/未核等）；
    - 归档行提示：`归档行：随本分支提交（<sha 或 待提交>）` 可复用 acceptance 归档摘要或给提示；
    - Issue：从 kickoff.md 的 `Issue [#n]` 或在线 PR 解析；取不到给 `Closes #<编号>` 占位；固定末句 `验收通过 = 授权合并；由 RD 执行 squash 合并（正文含 \`Closes #<n>\`）。`
    - 只读 stdout（不写文件/不调 gh 写）；离线/非 git 降级不崩；缺任务号/未知任务/PR 不在等既有 draft 用法错/提示口径一致（rc=2 或按既有）；`-h` 的 draft 子命令列表同步（保持 20 行内）。
  - **文档**：参考页 `/reference/workbench`（release prep 新核对说明 + `draft acceptance-comment` 用法/示例/降级）；README/05-task-runtime 如有 draft 列表补一项；用例：`tests/t4/cases/95-release-assistant.sh`（I 各态 + 变异）、`tests/t4/cases/94-workbench.sh`（G 各态 + 只读 + 变异）。
- **给谁**：写发版说明的 PM（自动拦住内部术语）；写验收评论的 PM（统一格式、少手写）。
- **成功标准**：本仓 T717 notes（用户正文已清理）核对 0 命中；在夹具 notes 用户正文注入 `schema:1`/`T999`/`.nao-fleet/...` 等可命中列行号；`draft acceptance-comment T716`/`T718`（有/无 qa-verify、有/无 prd）输出结构正确、只读、前后 `git status` 不变；既有 release prep 5 节与 draft 输出不回归；用例 94/95/62/06 + 文档站 + user-view-check 绿。
- **不做什么**：不阻断 release prep（不改变 rc，是否改写 PM/QA 判断）；不自动改 notes；不发评论；不改 acceptance/draft 既有子命令行为；不改 workflow/角色卡；不改历史任务/讨论/发布说明/product.md。

## 五、业务规则

- I 的扫描范围仅 `## 本次更新` 与 `## ⚠️ 请留意`（到下一个 `## ` 或文件尾）；「技术细节」不扫；行号为该文件真实行号；标题/状态/表格/待核验检查保持既有口径（不要重复报）。
- 词表集中定义（建议函数/数组单源）并在参考页写明口径；大小写：路径/标识区分大小写，术语 `schema:` 不区分大小写可；避免误报：`T` 编号需词边界（`\bT[0-9]{3,4}\b`），不命中 `v0.62.0` 等。
- G 的复用：证据状态复用 `workbench_qa_evidence`；QA 门禁数字解析复用 acceptance 现有解析（保证同一数字）；AC 解析复用/仿 `workbench_draft_ac_label` 及 §七 行格式；Issue 解析自 kickoff `Issue [#n]`（如 `| 任务号 | T718（Issue [#552](...)） |`）。
- 不新增顶层函数如可复用；若新增须同步 `.agents/scripts/fleet/functions.txt`（case 06 守恒）。
- 变异/失败演练至少 2 组（I：去掉词表或跳过用户节 ⇒ 夹具漏报/技术细节误报；G：写文件或漏固定末句/证据行 ⇒ 断言红）。

## 七、AC

验证接缝候选：`tests/t4/run.sh --case 94` / `--case 95` / `--case 62` / `--case 06` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given release prep 夹具 notes 用户正文含 `schema:1` / `T999` / `.nao-fleet/x` 等，When `workbench release prep <任务>`，Then 新增「notes 用户正文核对」输出 ⚠️ 并列行号；Given 整洁 notes（如本仓 T717 notes），Then ✅ 无内部痕迹；「技术细节」节出现内部术语不报；无 notes 沿用既有口径；既有 5 节与 rc 不回归；`--case 95` PASS（精确数字）。

### 异常

- **AC2**：Given `workbench draft acceptance-comment <任务号>`，When 有 prd/qa-verify/kickoff 夹具，Then stdout 输出完整草稿（结论行二选一、逐 AC 行、门禁行、证据行、归档行、Closes、固定末句），字段与 acceptance/qa_evidence 同源；Given 无 qa-verify/无 prd/离线，Then 如实降级不崩；缺参/未知任务用法错口径与既有 draft 一致；运行前后 `git status` 不变、不调 gh 写；`--case 94` PASS（精确数字）。

### 边界

- **AC3**：Given 文档，When 查看参考页 `/reference/workbench`、`-h`、README/05-task-runtime，Then 有 I 新核对说明与 G 用法/示例/降级；用户视角 `$NAO_SKILLS`；user-view-check rc=0；文档站 build/check:links rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；变异 ≥2 组通过；functions.txt 守恒；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有 release prep/draft/acceptance 输出与 rc 不回归（只增不改）；PR 正文含「文档同步」节与 `Closes #552`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 攒批后再发版。
- **回滚**：revert 本 PR（无数据迁移；只读输出增强）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；输出措辞/词表由 RD 按实现对齐后写入参考页。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 workbench 只读约定。
