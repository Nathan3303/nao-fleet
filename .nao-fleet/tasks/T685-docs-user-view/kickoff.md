# 开工确认卡 · T685

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T685（Issue [#479](https://github.com/Nathan3303/nao-fleet/issues/479)） |
| 目标（一句话） | 文档站全站把机制路径改写为用户视角（`$NAO_SKILLS/...`），并在 `apps/` 新增用户视角校验 app 防复发。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：全站路径改写 + 新校验 app 实现 + 自查<br>3. **`qa`**：独立验收：AC1–AC5、反例演练与门禁数字，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T685-docs-user-view/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run build --prefix apps/document` rc=0 · `npm run check:links --prefix apps/document` rc=0 · 新校验 app rc=0 · 全量 `npm test` 归 QA（发版前） |
| 红线 | 不改 `.agents/` 机制本体与 `package.json` 的 `pi.skills` 与用例 02 · 不改 `apps/document` 构建脚本逻辑 · 四类合法用户仓路径不误改 |
| 待澄清 / 待拍 | **已拍**：全站同类一起改 + 加校验 app（2026-12-24 用户选择）；**待拍**：无 |
| 设计类 | 不适用：纯文档 + 校验脚本，无界面设计稿 |
| 发布节奏 | PATCH（文档修正 + 校验 app，无行为变更） |
| 用户确认结论 | **2026-12-24 用户确认「开工」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
