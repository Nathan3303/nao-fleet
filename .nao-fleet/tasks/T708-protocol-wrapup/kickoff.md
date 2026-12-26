# 开工确认卡 · T708

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T708（Issue [#531](https://github.com/Nathan3303/nao-fleet/issues/531)） |
| 目标（一句话） | 协议与工作流收尾：D 讨论补全（模板 + workbench acceptance D 编号 + iteration gates 可核）+ 发布/模板统一（release skill / QA 门禁口径 / draft 按类型提示）+ Onboarding 串联三处。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：模板 + workbench D 支持/gate 关键字 + draft 提示 + 文档同步 + 用例，跑自查<br>3. **`qa`**：独立验收 AC1–AC5，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T708-protocol-wrapup/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 新/受影响用例 rc=0 · `--case 06/62` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不改 workflows.yaml/角色卡/台账结构 · 不改 D1–D3 历史内容 · 不改 T 编号 acceptance 既有输出/rc · 纯只读不写文件/不执行门禁 · 不动 `.nao-fleet` 台账（归档行 PM 合前提交） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「1+2+3」；**待拍**：无 |
| 设计类 | 不适用：模板 + CLI 只读检查 + 文档 |
| 发布节奏 | MINOR → 随下一版本 |
| 用户确认结论 | **2026-12-26 用户确认「1+2+3」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
