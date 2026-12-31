# 调研 · pstack 后续技能（显式复述与汇报类）

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D7
- 状态：decided
- 关联：2026-12-31 用户继续讨论 pstack（poteto）后续 skills（Issue #613 / T748）

## 结论摘要

- 候选分层：D5（T739–T741）已落地部分 pstack skills，不重复做独立 skill；本轮推荐方向为 `in-your-own-words`（显式触发的 PM 复述确认）与 `show-me-your-work`（方案 A 只读汇报层）；`why` / `how` / `recall` / `ketchup` / `sharpen` / `reframe` / `figure-it-out` / `explain-the-number` / `benchmark-checklist` 等先观察或后置。
- `show-me-your-work` 采用**方案 A 只读汇报层**（不改运行时、不新增 TSV / CLI / 持久 cursor，不通过 intercom 主动请求 worker 汇报；只读取现有持久证据与日志，证据不足标「未核 / 未记录」），显式触发并支持任务号 / 时间窗 / 只报阻塞范围覆盖。
- 不引入 Cursor 专属 / 非主线能力（`poteto-mode` / playbooks、`arena`、`swarm`、`automations` 等）；不整包搬运；未来立项前需按具体 skill 再精读全文并记录版本 / 日期（见「局限」）。

## 来源

核对日期：2026-12-31。

- 仓库：`https://github.com/cursor/plugins/tree/main/pstack`（作者 poteto / Lauren Tan；LICENSE MIT，Copyright (c) 2026 Lauren Tan）。
- `skills/in-your-own-words/SKILL.md`：description = `Restate in your own words what you think the user's goals are and what problem they're trying to solve. Use for /in-your-own-words.`；`disable-model-invocation: true`；正文一句要求复述目标与问题。
- `skills/show-me-your-work/SKILL.md`：description 核心 = 为长任务 / 无人值守保留可审查决策轨迹 TSV（what / why / evidence / result），本地默认、reviewer 需要时提交；Use for /show-me-your-work, autonomous or multi-phase runs, or work a human reviews after stepping away.
- 其他候选路径（仅据 README / 目录与 description 评估）：`skills/why/SKILL.md`、`skills/how/SKILL.md`、`skills/sharpen/SKILL.md`、`skills/reframe/SKILL.md`、`skills/figure-it-out/SKILL.md`、`skills/recall/SKILL.md`、`skills/ketchup/SKILL.md`。
- **本轮核对范围与局限**：核对 pstack README / 目录、`in-your-own-words/SKILL.md`、`show-me-your-work/SKILL.md` 等 description / 相关正文；部分候选仅依据 README / description 评估，**未逐行精读全部 40+ skills / playbooks**，未做实测或效果基准，不声称比本轮核对范围更多的内容。
- MIT / 署名规范：引用或改写文件内注明 `来源：cursor/plugins · pstack（skills/<name>）· 作者 poteto（Lauren Tan）· MIT`；保留许可声明，不整包复制。

## 适配三栏

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| `in-your-own-words` | PM 显式复述用户目标 / 问题并请用户确认；按需规程 / PM 操作指针（待立项） | 仅用户明确要求或明确让 PM 复述时触发；不每次自动、不设门禁；实现成本低 |
| `show-me-your-work`（方案 A 只读汇报层） | PM 汇总 worker 持久证据 / 日志；worker 自汇报 5–12 行、PM 60–80 行；显式触发；默认范围=上次用户消息 / 确认后变更 | v1 不新增 TSV / 运行时 / CLI / 持久 cursor，不通过 intercom 请求 worker；依赖现有记录完整性，缺失标未核 / 未记录；方案 B 决策轨迹 TSV 后置待真实问题 |
| `why` / `how` | 理解类显式按需 skill（从记录解释设计 / 运行时 / 归属） | 显式触发；需与 codegraph / research 分工写清；后置评估 |
| `sharpen` / `reframe` / `figure-it-out` / `recall` / `ketchup` / `explain-the-number` / `benchmark-checklist` / `session-pickup` / `pause-safely` / `multi-phase-plan` | 观察或后置；避免与现有 PM / 任务运行层 / 文档机制重叠 | 不先做；需真实需求再评估 |
| `poteto-mode` / playbooks、`arena`、`swarm`、`automations` 等 | 不引入 | Cursor 专属 / 非主线，与 NaoFleet pi-only、角色边界、模型与人工闸门冲突 |

## 未检索到 / 局限

- 未对任何候选做实现、安装或效果基准；未评分真实使用收益。
- 未逐行精读所有 pstack 40+ skills / playbooks；未来若就某一 skill 立项，需补读全文并记录来源版本 / 日期。
- 方案 A vs 方案 B（决策轨迹 TSV）的取舍目前以用户「先做只读汇报层、不新增运行时」决定为准；方案 B 的升级条件待真实问题出现后再评估。
- 未检索到与当前 NaoFleet 现有机制等价的独立 `in-your-own-words` / `show-me-your-work` 实现；本记录不编造未核信息。
