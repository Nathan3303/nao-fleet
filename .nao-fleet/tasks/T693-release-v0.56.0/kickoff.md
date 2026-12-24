# 开工确认卡 · T693

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T693（Issue [#498](https://github.com/Nathan3303/nao-fleet/issues/498)） |
| 目标（一句话） | 准备 v0.56.0 发布：版本号 0.56.0、发版说明（覆盖 v0.54.0 之后全部改动）、发布前全量门禁、tag/Release 与 npm 核验。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / 验收 / tag 与 Release / 核验 npm / 归档行随 PR<br>2. **`rd-infra`**：升 `package.json` 到 0.56.0 + 文档同步核对 + 开 PR（正文 `Closes #498`）+ 合并<br>3. **`qa`**：发布前全量门禁（`npm run test:t4:full` 等）与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T693-release-v0.56.0/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（SKIP=0 · DEGRADE=0，QA 执行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码 · 不改 v0.55.0 notes/不删 tag · 版本号只改 `package.json`（按 T682 先例） |
| 待澄清 / 待拍 | **已拍**：发 v0.56.0（2026-12-24 用户「发」）；**待拍**：npm publish 由用户执行（发布时提醒） |
| 设计类 | 不适用：发布准备 |
| 发布节奏 | MINOR（0.56.0；npm 0.54.0 → 0.56.0，0.55.0 跳过） |
| 用户确认结论 | **2026-12-24 用户确认「发」**（开工闸门：现在开工；npm publish 留用户） |

## 变更记录（字段改动只追加，不改原文）

- 无
