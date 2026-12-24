# 开工确认卡 · T684

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T684（Issue [#477](https://github.com/Nathan3303/nao-fleet/issues/477)） |
| 目标（一句话） | 文档站新增「随包技能」页，覆盖 14 个随包 skill 与 15 份按需读规程，通用技能逐条标来源，用户能从侧栏进入。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：写 `/skills` 页 + 侧栏与术语表入口，跑站点自查<br>3. **`qa`**：独立验收：站点构建 / 链接检查 / 覆盖与来源核对，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T684-skills-catalog/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run build --prefix apps/document` rc=0 · `npm run check:links --prefix apps/document` rc=0 · 全量 `npm test` 归 QA |
| 红线 | 不改 `.agents/skills/` 下正文与 `README.md` · 不改 `package.json` 的 `pi.skills` 与用例 02 · 不加新依赖 · 来源事实只引仓内记录 |
| 待澄清 / 待拍 | **已拍**：新页落 `/skills`、15 份规程只列指针（2026-12-24 用户指令「补」）；**待拍**：无 |
| 设计类 | 不适用：纯文档页，无界面设计稿 |
| 发布节奏 | PATCH（纯文档页，无行为 / 契约变化） |
| 用户确认结论 | **2026-12-24 用户确认「同意开工」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
