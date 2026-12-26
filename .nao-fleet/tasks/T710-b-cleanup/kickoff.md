# 开工确认卡 · T710

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T710（Issue [#536](https://github.com/Nathan3303/nao-fleet/issues/536)） |
| 目标（一句话） | B 列表收尾：D3 补 research.md（同类项目调研）、product.md 现状能力更新、workbench 文档补 --json/stale --all、task-idx 补 PM 接续快照区。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：范围/AC、派单与验收<br>2. **`rd-infra`**：四份文档/任务层文件改动 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 D3 `research.md` 按模板齐全（结论摘要/来源/适配三栏/未检索到）且 `workbench acceptance D3` 缺产物归零；AC2 product.md「现状能力」补 T703–T709 新能力并追加变更记录 1 行；AC3 05-task-runtime.md + README 补 `acceptance --json` schema 字段说明与 `stale --all` 示例；AC4 `task-idx.md` 顶部加「PM 接续快照」区（当前阶段/当前 PRD/未决决策/待用户回答/下次唤醒条件/会话体检）+ `.nao-fleet/README.md` 说明；AC5 `check` rc=0 · 文档站 build/check:links rc=0 · user-view-check rc=0 · `workbench acceptance T710` 正常 |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `workbench acceptance D3` / `T710` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 纯文档/任务层改动，不改脚本/workflows.yaml/角色卡 · 不改历史 D 讨论正文（D1–D3 notes 不动，只新增 D3 research.md）· 不改台账结构状态值域 · 不改 .nao-fleet/task-idx.md 里除新增快照区外的既有内容（归档行 PM 合前提交） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「继续把 b 的列表都完成吧」；**待拍**：无 |
| 设计类 | 不适用：文档补齐 |
| 发布节奏 | PATCH（文档/任务层）→ 与下一版一起（做完本批即发 v0.60.0） |
| 用户确认结论 | **2026-12-26 用户确认「继续把 b 的列表都完成吧，做完再发版」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
