# 开工确认卡 · T692

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T692（Issue [#496](https://github.com/Nathan3303/nao-fleet/issues/496)） |
| 目标（一句话） | 流程闭环：PR 正文 `Closes #<n>` 约定落规范/模板/PM 清单；台账归档行前移到验收后合并前随任务 PR 提交，消除 stash 债务。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改规范/模板/清单/手册文案（同步两份模板与旧口径清理）+ 自查<br>3. **`qa`**：独立验收 AC1–AC5（含 grep 旧口径残留核对），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T692-workflow-loop-closure/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · 全量 `npm test` 归 QA（发版前） |
| 红线 | 不改角色卡（version 不动）· 不改台账结构与状态值域 · 不改合并执行方 · 不加联网 check 探针 · 两份 PR 模板同步一致 |
| 待澄清 / 待拍 | **已拍**：做 1+3（2026-12-24 用户「先做 1+3 吧」）；**待拍**：无 |
| 设计类 | 不适用：机制文案约定，无界面设计稿 |
| 发布节奏 | PATCH → 随下一版本 |
| 用户确认结论 | **2026-12-24 用户确认「先做 1+3 吧」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
