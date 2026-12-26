# 开工确认卡 · T709

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T709（Issue [#533](https://github.com/Nathan3303/nao-fleet/issues/533)） |
| 目标（一句话） | workbench 小增强：`acceptance --json` 机读输出 + `stale --all` 按 collaborations.yaml 跨仓只读聚合本地 stale。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：实现 --json / --all + help/文档/用例，跑自查<br>3. **`qa`**：独立验收 AC1–AC5，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T709-workbench-mini/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 用例（94/95 或 98）rc=0 · `--case 06/62` rc=0 · 文档站 build/check:links rc=0 · user-view-check rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 纯只读（不写文件/不调 gh 写操作）· 不改既有 acceptance/stale 输出与 rc · 不改 workflows.yaml/角色卡/台账结构 · 不改 .nao-fleet 台账（归档行 PM 合前提交） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「做 workbench 小增强」；**待拍**：无 |
| 设计类 | 不适用：CLI 只读扩展 + 文档 |
| 发布节奏 | MINOR → 随下一版本 |
| 用户确认结论 | **2026-12-26 用户确认「做 workbench 小增强」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
