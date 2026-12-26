# 开工确认卡 · T707

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T707（Issue [#529](https://github.com/Nathan3303/nao-fleet/issues/529)） |
| 目标（一句话） | workflow 契约收口：`tasks brief`/`ensure --task` 按 workflow 类型决定必需产物（docs/chore 不强求 prd/AC）；`workbench acceptance` gates 可核化（✅/❌/未核（人工））。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改 brief 产物判定 + acceptance gates 规则 + 用例/文档，跑自查<br>3. **`qa`**：独立验收 AC1–AC5，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T707-workflow-contract/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 扩展/新增用例（94/96/97）rc=0 · `--case 06/62` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不改 workflows.yaml 定义 · 不改 acceptance 既有 7 节/artifacts 检查/stale/draft 既有输出 · 纯只读不写文件/不执行门禁 · 不改角色卡 · 不改台账结构（归档行 PM 合前提交） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「先做 1+2」；**待拍**：无 |
| 设计类 | 不适用：CLI 只读校验完善 + 文档 |
| 发布节奏 | MINOR → 随下一版本 |
| 用户确认结论 | **2026-12-26 用户确认「先做 1+2」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
