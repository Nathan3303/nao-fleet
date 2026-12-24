# 开工确认卡 · T689

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T689（Issue [#488](https://github.com/Nathan3303/nao-fleet/issues/488)） |
| 目标（一句话） | 准备 v0.55.0 发布：版本号 0.55.0、release notes、文档同步、全量门禁、tag/Release，发布后核验 npm。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / 验收 / 打 tag 与 Release / 核验 npm<br>2. **`rd-infra`**：升 `package.json` 版本 + README 与文档站 `usage` 文档同步 + 开 PR + 合并<br>3. **`qa`**：全量门禁（`npm run test:t4:full` 等）与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T689-release-v0.55.0/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（SKIP=0 · DEGRADE=0，QA 执行）· 文档站 `build` / `check:links` rc=0 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码 · 不改历史 release notes · 不删已 push tag · 版本号只改 `package.json`（按 T682 先例） |
| 待澄清 / 待拍 | **已拍**：第 5 项发布准备（2026-12-24 用户「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」）；**待拍**：npm publish 由用户执行（发布时提醒） |
| 设计类 | 不适用：发布准备，无界面设计稿 |
| 发布节奏 | MINOR（0.55.0） |
| 用户确认结论 | **2026-12-24 用户确认「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」**（开工闸门：现在开工；npm publish 留用户） |

## 变更记录（字段改动只追加，不改原文）

- 无
