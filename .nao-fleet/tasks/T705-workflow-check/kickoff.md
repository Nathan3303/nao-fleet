# 开工确认卡 · T705

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T705（Issue [#525](https://github.com/Nathan3303/nao-fleet/issues/525)） |
| 目标（一句话） | workflow 可检查：任务目录 `workflow.txt` 声明类型；`workbench acceptance/stale/draft` 按 workflows.yaml 契约核对产物/gates，缺产物点名。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：实现 workflow 契约检查（acceptance/stale/draft）+ 文档/用例同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T705-workflow-check/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 扩展/新增用例（94/95/96 或 97）rc=0 · `--case 06/62` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 纯 stdout 只读 · 不改 workflows.yaml 定义 · 不改既有 acceptance 7 节/stale/verify/draft 既有输出 · 不改角色卡 · 不改台账结构 · 不自动创建/猜产物 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「同意，按你建议规划任务并完成」（A+B 的 B）；**待拍**：无 |
| 设计类 | 不适用：CLI 只读检查扩展 + 文档 |
| 发布节奏 | MINOR → 随下一版本 |
| 用户确认结论 | **2026-12-26 用户确认「同意，按你建议规划任务并完成」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
