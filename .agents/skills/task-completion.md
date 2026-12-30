---
description: 任务完成协议（按需，任务收尾/收尾回执前读取）——DoD 四类 · 维护型补充判据 · 遗留项三出口 · 分级复盘
---

# 任务完成协议（DoD + 遗留项三出口 + 分级复盘）

> 与「派发 → 回执 → 验收 → 合并」**正交**：那条链路管「怎么交付需求」，本文件管「怎么判定一个任务单元真的完成」。
> 既有闸门**只指针不改写**：终态回执 / 验收闭环 / 合并闸门 @.agents/skills/pm-operations.md §一 · 上线闭环 @.agents/skills/github-flow.md §发布（阶段 7） · 回执模板 @.agents/checklists/comm-templates.md。

## 一、任务单元

- **交付型**：`T<issue-id>`（有 Issue）或降级批次号（`nao/<批次-slug>`）。
- **维护型**：`M<YYYYMMDD>-<slug>`（如 `M20261014-pi-ext-update`）——外部命令/依赖/环境动作，通常无 PRD。
- 两套粒度共存，台账字段一致；一个任务单元 = 一个 DoD 实例 = 一条收尾回执。
- **不放行 / 返工不走新任务单元**：走 @.agents/checklists/comm-templates.md「返工通知 / 返工回执 / 复验回执」模板 + 任务目录 `defects.md`（骨架 @.agents/templates/task/defects.md.example）；同任务分支修复。

## 二、DoD 四类骨架（逐任务实例化，不套模板空话）

1. **产物**：落盘路径（第三方可独立读到）；无产物写「无（理由）」。产物骨架按任务 workflow 取对应模板：`$NAO_SKILLS/.agents/templates/task/kickoff.md.example` · `$NAO_SKILLS/.agents/templates/task/prd.md.example` · `$NAO_SKILLS/.agents/templates/task/qa-verify.md.example` · `$NAO_SKILLS/.agents/templates/task/fix-note.md.example` · `$NAO_SKILLS/.agents/templates/task/repro.md.example` · `$NAO_SKILLS/.agents/templates/task/defects.md.example` · `$NAO_SKILLS/.agents/templates/discussion/notes.md.example` · `$NAO_SKILLS/.agents/templates/discussion/research.md.example`。
2. **验证**：可执行判据 —— 命令 + exit code + 数字（文件数/例数/红数），或结构断言；禁「看起来没问题」。
3. **遗留项**：按 §四 三出口，**零遗留也必须显式写「无」**。
4. **交接**：状态外部化（`.nao-fleet/task-idx.md`）+ 会话回收/重开 + 接手者第一动作。

实例化时机：**开工确认卡**上逐任务写死（@.agents/skills/pm-operations.md §二），验收时按同一份 DoD 核对。

## 三、维护型补充判据（命令 exit 0 ≠ 完成）

命令 `exit 0` **不构成**完成。输出中每条 `warn` / `error` / `pending approval` / `N vulnerabilities` 必须归入：
**已处置**（附命令与结果）｜**显式接受**（理由 + 到期日）｜**转台账**（含 owner）。

- **依赖类必须两项决策**：`npm audit`（逐告警处置/接受）与 `install-scripts`（批准或拒绝 pending script）——**不许留空跳过**。
- 证据落 `.nao-fleet/tasks/<任务号>-<slug>/followups.md`（一行一条：编号/来源/严重度/出口/到期）；可执行项同步进项目 backlog（本仓 = `.nao-fleet/task-idx.md` 待派发队列）。
- 超阈值（安全类 / 到期未决 >30 天）升 Issue。
- **首个实例**：`docs/reports/M20261014-pi-ext-update-followups.md`（`pi update --extensions` 4 漏洞 + 1 待批脚本，exit 0 但留 3 项遗留）。

## 四、遗留项三出口（无第四出口）

- **关闭**：已解决（附验证）。
- **接受**：降级 + 理由 + **到期日**（缺到期日 → 验收打回）。
- **转办**：进 `.nao-fleet/task-idx.md` 待派发队列或 Issue（含 owner）。
- 「先放着」「后续再看」**不是出口**。
- 无 `tasks-state` 的下游项目回落到「Issue 或报告末尾遗留段」，不阻塞。
- 回执形态：`遗留：无 | <n> 项 → <台账|tasks-state|Issue|接受(到期)>`（@.agents/checklists/comm-templates.md）。

## 五、分级复盘

- **L0 一行（默认）**：四字段 `结论 / 遗留 / 日期 / 编号`，落台账（示例：`docs/reports/M20261014-pi-ext-update-followups.md` §四 —— 历史路径；2026-11-27 前的报告仍留 `docs/reports/`）。
- **L1 完整复盘**：`.nao-fleet/tasks/<任务号>-<slug>/retro.md` 四节 —— 发生了什么 / 根因 / 改了哪条机制 / 可验证防线。
- **L1 触发（五条，命中任一）**：返工 ≥1 次｜漏闸｜事故（线上 / 共享分支受损或用户可见中断）｜同类问题第二次出现｜用户投诉。
- 反面示例：单次文档笔误改回 → L0 一行即可；同批两次因未读对方卡版本导致返工 → 命中「返工 ≥1」+「同类第二次」→ L1。
- 机制沉淀自检：每任务收尾 / 批次复盘按 @.agents/skills/mechanism-evolution.md 判断是否需要沉淀（证据 / 最小载体 / 可达性 / 退役）；机制纠正与复盘候选（Accepted / Rejected / Backlog）按该规程执行，一次性事件不写机制；批准前不改已有规程 / 技能 / 模板 / 门禁。
- Taste 候选：收尾回执可选附 0–1 条候选（格式与转正 / 配额见 `@.agents/skills/taste-memory.md` 与 `@.agents/checklists/comm-templates.md`），不强制。
