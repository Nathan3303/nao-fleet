# 讨论 · pstack 后续技能（显式复述与汇报类）

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D7
- 状态：decided
- 关联：2026-12-31 用户继续讨论 pstack（poteto）后续 skills（Issue #613 / T748）
- promoted-to：T749

## 背景

D5（T739–T741）已把部分 pstack skills 改写进现有规程（tdd / interrogate / blast-radius / no-prose / reflect / correct 等）。2026-12-31 用户继续询问「类似的 skills 值得引入吗」，重点讨论 `in-your-own-words` 与 `show-me-your-work`，以及其他理解 / 汇报 / 需求澄清类候选。用户明确「先聊清设计、先更新讨论记录、不急着立项」，本轮只记录讨论与来源核对，D7 保持 open。

## 候选选项 / 讨论结论

### 1. in-your-own-words（显式触发的复述确认）

- **用途**：PM 用自己的话复述用户目标与要解决的问题，请用户确认理解是否正确。
- **触发**：**仅显式触发**——只在用户明确要求「复述 / 确认理解 / in-your-own-words」，或用户明确告知 PM「你需要复述」时调用；**不每次需求 / 开工自动复述，不设固定门禁**。
- **来源**：`cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT`。

### 2. show-me-your-work（方案 A：只读汇报层）

- **pstack 原版核心**：长任务 / 无人值守的可审查决策轨迹 TSV（what / why / evidence / result，必要时提交 reviewer）。用户需求偏「汇报层」——用户不用翻日志 / 记录，直接跑 skill 让 PM / 角色汇报关键决策与证据，尤其适合隔夜 / 长时间运行后。
- **用户已选方案 A（只读汇报层）**：
  - 不要求各角色平时写 TSV；不新增运行时记录格式、持久 cursor、CLI / 脚本。
  - 只读取现有证据并汇报：任务目录 `kickoff.md` / `prd.md` / `qa-verify.md` / `fix-note.md` / `defects.md`、`task-idx.md` / `task-archive.md`、logs、`workbench acceptance`、PR / commit、QA 报告、usage、会话记录。
- **触发**：**显式触发**（用户明确要求；PM 显式要求 worker 汇报也算显式，但见下方 v1 限制）。
- **默认汇报范围**：当前会话里本次请求之前的最后一条用户消息 / 确认（含「继续 / 确认」等）之后产生的变更；可用用户指定的任务号 / 时间窗 / 只报阻塞覆盖；无锚点或首次对话时明确标注「当前任务/会话全量」，不假装「自上次以来」。
- **全角色可用**：worker 汇报自己范围（5–12 行），PM 可汇总（60–80 行）。
- **v1 限制**：用户明确「先不做 PM 通过 intercom 向 worker 发显式汇报请求」的功能；v1 PM 只读持久证据 / worker 日志 / 任务产物，证据不足标「未记录 / 未核」，不主动打断在线 worker；不做持久 cursor / TSV（方案 B 后置，待真实问题再议）。
- **输出要求**：只读、不编造、关键决策带出处（任务号 / commit / PR / 报告 / 日志时间点）、无证据标未核、用户可读少黑话、不泄露敏感值、不贴大段原始日志（给证据指针）。
- **来源**：`cursor/plugins · pstack（skills/show-me-your-work）· 作者 poteto（Lauren Tan）· MIT`（本仓为汇报层改写，非逐字复制 TSV 正文）。

### 3. 其他候选（观察 / 后置）

- `why` / `how`：理解类，从记录解释为何这样设计 / 系统怎么走查；适合 PM / arch / 接续，显式触发，后置评估。
- `sharpen` / `reframe`：需求改写 / 深化；已有 `research` / `pm-to-spec` / `grill-me` / `ask-me` 部分覆盖，观察。
- `figure-it-out`：大型探索任务假设循环；与 D 型讨论 / PRD / research 重叠，后置。
- `recall` / `ketchup`：长会话上下文重建 / 接续；现有 PM 快照 / logs / brief 部分覆盖，观察。
- `explain-the-number` / `benchmark-checklist`：数字 / 性能解释；非当前主线，后置。
- `session-pickup` / `pause-safely` / `multi-phase-plan`：与任务运行层 / worktree 重叠，不优先。

### 4. 不引入 / 已覆盖

- 不引入：`poteto-mode` / playbooks、`arena`、`swarm`、`automations`、`ketchup-video`、`teach`、`create-*-verification-skill` 等 Cursor 专属 / 非主线内容。
- 与现有机制重叠：`unslop` / `technical-writing` / `no-comments` 与现有 `user-guide-writing` / `output-format` / `engineering-defaults` 重叠。
- 已于 D5（T739–T741）落地，不重复做独立 skill：`tdd` / `interrogate` / `blast-radius` / `no-prose` / `reflect` / `correct`。

## 倾向

后续优先考虑 `in-your-own-words`（显式触发）与 `show-me-your-work`（显式触发汇报层）；其余先观察 / 后置；不整包搬运、不新增自动触发 / 门禁 / 运行时。

## 决策

方向已定：`in-your-own-words` 显式触发；`show-me-your-work` 采用方案 A 汇报层 + 显式触发 + 默认范围锚点 + 全角色可用 + PM 只读持久证据汇总。**讨论阶段刻意不立项 / 不实现**。

2026-12-31 用户确认推进实现（「讨论记录更新完了就安排推进做 inyourownwords 和 showmeyourwoek」）：两项落为 **T749**（`.agents/skills/in-your-own-words.md` PM 显式复述确认；`.agents/skills/show-me-your-work.md` 方案 A 只读汇报层），按本记录边界实现：显式触发、不自动、不设门禁；show-me 默认范围锚点、全角色可用、worker 5–12 行 / PM 60–80 行、PM 只读持久证据汇总、v1 不做 PM 通过 intercom 向 worker 发请求、无 TSV / 运行时 / CLI / 持久 cursor；PM 卡 v58 指针 + role-kernel 全角色指针。

## 未决

- ① 何时把 `in-your-own-words` / `show-me-your-work` 立项（一起或分开）？
- ② PM 汇总 worker 结论只读持久证据 / 日志的落点与格式细节（是否先做统一 brief 模板）？
- ③ 其他候选（`why/how` 等）是否后续按需补充（why/how 后置评估）？
- ④ 方案 B 决策轨迹 TSV 是否 / 何时因真实问题升级？
- ⑤ 是否做效果观察 / 评估？

## 下一步

等用户确认立项时再做任务拆分；本轮仅记录讨论与 research 来源核对，不改实现、不新增自动触发或门禁。
