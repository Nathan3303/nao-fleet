# 开工确认卡 · T704

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T704（Issue [#523](https://github.com/Nathan3303/nao-fleet/issues/523)） |
| 目标（一句话） | 补齐内置 workflow 预设：`docs`（纯文档）、`chore`（维护/发布/清账）、`refactor`（不改行为结构改造），并同步 skill、文档、校验与用例。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改 workflows.yaml + skill + 文档/校验/用例同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T704-workflow-presets/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `--case 91`（及受影响用例）rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不改 feat/fix/iteration 既有定义 · 不改任务台账结构 · 不改角色卡 · 不做 workflow 自动检查（T705）· 历史冻结文档不改 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「同意，按你建议规划任务并完成」（A+B 第一批）；**待拍**：无 |
| 设计类 | 不适用：机制定义 + 文档 |
| 发布节奏 | MINOR → 随下一版本 |
| 用户确认结论 | **2026-12-26 用户确认「同意，按你建议规划任务并完成」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
