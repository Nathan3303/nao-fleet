# PRD · workflow 契约收口：chore/docs brief 兼容 + gates 可核化

- 任务：**T707**（Issue [#529](https://github.com/Nathan3303/nao-fleet/issues/529)）· 分支 `feat/529-workflow-contract` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：用户 2026-12-26「先做 1+2」（1 = chore/docs 与 tasks brief 的 PRD 冲突；2 = workflow gates 可核化）

## TL;DR

- **做什么**：① `tasks brief` / `ensure --task` 按任务声明的 workflow 类型（`workflow.txt`）决定必需产物——`docs`/`chore`（artifacts 无 `prd.md`）不再强制 `prd.md` + `## 七、AC`；未声明 workflow 时保持现行为。② `workbench acceptance` 的「workflow 契约」节把 gates 从「列清单」升级为可核状态（✅ / ❌ / 未核（人工））。
- **给谁**：PM（用 `docs`/`chore` 不再被 brief 卡）、QA/用户（gates 有明确证据状态）。
- **成功标准**：docs/chore 无 prd 可 brief；feat/无声明仍严格；gates 各态（check/docs-build/repro/未知）按规则输出；门禁与用例 rc=0。
- **不做什么**：不改 workflows.yaml 定义；不自动创建产物；不改 acceptance 既有 7 节/artifacts 检查/stale/draft 语义；不改角色卡。

## 一、问题证据

- T706（`chore`）卡了两次：`tasks brief` 先报「缺必需文件: prd.md」，补了 prd 又报「缺字段: AC（prd.md 的 ## 七、AC 段）」——T704 的 `docs`/`chore` artifacts 本就不含 `prd.md`，但 brief 仍是全局硬要求；这是自相矛盾。
- T705 的 workflow 契约节只列 gates 清单（如 `check, docs-build`），没有「是否满足」的状态；验收时 gates 仍靠人看。

## 二、目标指标

- brief 对被声明为 docs/chore 的任务不再要求 prd/AC（0 次阻断）；feat 等仍要求（回归 100%）。
- acceptance 的 gates 输出逐 gate 状态：可判的给 ✅/❌，不可判的标「未核（人工）」（不伪造通过）。

## 三、范围 / 非范围

- **范围内**：`tasks brief`/`ensure --task` 的产物要求按 workflow artifacts 判定（读 `workflow.txt`）；`workbench acceptance` gates 状态检查（规则表见 §五）；文档（`.nao-fleet/README.md`、`deliverable-docs.md §十`、`nao-fleet-workflow/SKILL.md`、`05-task-runtime.md`/README 如涉）；用例（94/96 或新 97）与计数同步。
- **非范围**：不改 workflows.yaml；不改 acceptance 既有 7 节与 artifacts 检查；不改 stale/draft 既有行为；不自动写文件/不执行门禁（只读解析证据）。

## 四、用户场景

- **PM 用 chore/docs**：任务目录有 `workflow.txt`（`chore`）、`kickoff.md`、无 `prd.md` ⇒ `ensure --task`/`tasks brief` 正常生成上下文包（AC 显示「—（workflow: chore 无需 prd.md）」）。
- **PM 验收**：`workbench acceptance T707` 的 workflow 契约节显示 `gates：qa-verify.md ✅ · check ✅ · regression-test 未核（人工）`。
- **回归**：feat 任务缺 prd 仍报「缺必需文件: prd.md」；未声明 workflow 的任务保持现行为。

## 五、业务规则

**A · brief 的产物要求按 workflow 类型判定**
- 读任务目录 `workflow.txt`（trim/空行；合法类型在 workflows.yaml 含 overlay；`workflow.txt` 缺失或未知 ⇒ 按现行为：要求 `prd.md` + `## 七、AC`，向后兼容不猜）。
- 声明合法类型时：必需产物 = 该类型 `artifacts` 列表（`kickoff.md` 始终必需？若 artifacts 含则必需；按 workflows.yaml 的 artifacts 为准）。`prd.md` 不在 artifacts 中（如 `docs`/`chore`）⇒ 不要求；AC 字段显示「—（workflow: <type> 无 prd.md）」。
- `prd.md` 在 artifacts 中时：仍要求存在 + `## 七、AC` 段可解析（现行为）。
- 其他必需 artifact 缺失仍报错（沿用现消息格式，点名缺失文件）。

**B · acceptance gates 状态规则（只读，解析 qa-verify/任务目录文件）**
- `qa-verify.md` ⇒ 任务目录 `qa-verify.md` 存在 ✅ / 缺失 ❌。
- `check` ⇒ 读 `qa-verify.md` 文本：含 `check` 且含 `exit=0`（同一门禁行附近）⇒ ✅；含 `check` 且 exit 非 0 ⇒ ❌；无 qa-verify 或无法解析 ⇒ 未核（人工）。
- `docs-build` ⇒ 文本含 build/docs 相关门禁且 exit=0 ⇒ ✅；非 0 ⇒ ❌；无法解析 ⇒ 未核（人工）。
- `repro` ⇒ 任务目录存在 `repro.*` 文件 ✅ / 无 ⇒ ❌。
- `regression-test` ⇒ qa-verify 文本含「回归」或 `regression` ⇒ ✅ / 无 ⇒ 未核（人工）。
- 其他未知 gate（iteration 三项或自定义）⇒ 未核（人工）恒定（不猜、不写成通过）。
- 输出格式：`gates：<gate> <✅|❌|未核（人工）> · ...`（顺序按 workflows.yaml gates 顺序）；不改变 rc（acceptance 仍 rc=0）；缺失 artifact/未核不阻断。

## 六、NFRs

- **离线只读**：不联网、不执行门禁、不写文件；解析失败按「未核（人工）」不伪造。
- **兼容**：未声明 workflow 的旧任务 brief 行为不变；feat 缺 prd 仍报错；acceptance 既有 7 节/artifact 检查/stale/draft 输出不变。
- **可测**：夹具任务目录 + qa-verify 文本夹具；断言 stdout 行/状态与 rc。
- **可回滚**：单条 revert。

## 七、AC

验证接缝候选：用例 94/96 扩展或新增 97 + `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务目录 `workflow.txt=chore`（或 `docs`）、含 `kickoff.md`/`qa-verify.md`、无 `prd.md`，When `bash .agents/scripts/nao-fleet.sh tasks brief <编号>`（或 ensure --task），Then rc=0、生成上下文包、AC 显示无 prd 说明（不报缺 prd/AC）。

### 异常

- **AC2**：Given `workflow.txt=feat` 或无 `workflow.txt` 且无 `prd.md`（或 prd.md 缺 `## 七、AC`），When `tasks brief`，Then 仍报「缺必需文件: prd.md」/「缺字段: AC」（行为不回归）。

### 边界

- **AC3**：Given acceptance 夹具（声明类型 + qa-verify 文本各态），When `workbench acceptance <编号>`，Then gates 行按 §五 B 输出：check exit=0 ⇒ `check ✅`；exit 非 0 ⇒ `check ❌`；无 qa-verify 或解析不到 ⇒ `check 未核（人工）`；docs-build、repro（有/无 repro.*）、regression-test 各按规则；未知 gate（如 iteration 三 gate/自定义）⇒ `未核（人工）`；rc=0。

### 负向闭环

- **AC4**：Given 运行 brief/acceptance 前后，When 检查 `git status --porcelain`，Then 工作区不变（只读）；既有 acceptance 7 节 / artifacts ✅❌ / stale / draft 输出与 rc 不回归；变异自证（如伪造 check exit=1 文本 ⇒ ❌，不得写成 ✅）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `check` · `check:agents` · 新/受影响用例（94/96/97/06/62）· 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；文档（`.nao-fleet/README.md` / `deliverable-docs.md §十` / `nao-fleet-workflow/SKILL.md` / `05-task-runtime.md`）按 workflow artifacts 口径同步；未改 workflows.yaml 定义与角色卡。

## 八、上线闭环

- **发布节奏**：MINOR（workbench/brief 行为完善）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM（用户 1+2 口径）。
- **怎么改**：改 brief 必需产物规则须同步 `deliverable-docs §十`/`.nao-fleet/README.md`/workflow skill；改 gates 规则表须同步 PRD 表与用例。
- **ADR**：不需要 —— 理由：读侧校验完善与规则表，无架构取舍。
