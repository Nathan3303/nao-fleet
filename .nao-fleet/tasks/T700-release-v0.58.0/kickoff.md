# 开工确认卡 · T700

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T700（Issue [#514](https://github.com/Nathan3303/nao-fleet/issues/514)） |
| 目标（一句话） | 准备 v0.58.0 发布：版本号 0.58.0（package.json + lockfile）、发版说明（覆盖 T698/T699 用户可见变化）、发布前全量门禁、tag/Release 与 npm 核验。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / 验收 / tag 与 Release / 核验 npm / 归档行随 PR<br>2. **`rd-infra`**：升版本到 0.58.0（含 lockfile）+ 文档同步核对 + 开 PR（正文 `Closes #514`）+ 合并<br>3. **`qa`**：发布前全量门禁（`npm run test:t4:full` 等）与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T700-release-v0.58.0/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（83/83 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单，约 14 分钟，QA 执行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码 · 不处理 v0.55.0 tag/Release · 版本号只改 `package.json` + `package-lock.json` 两处版本行（依赖不动） |
| 待澄清 / 待拍 | **已拍**：发 v0.58.0（2026-12-25 用户「准备发下一版」）；**待拍**：npm publish 由用户执行（发布时提醒） |
| 设计类 | 不适用：发布准备 |
| 发布节奏 | MINOR（0.58.0；npm 0.57.0 → 0.58.0） |
| 用户确认结论 | **2026-12-25 用户确认「准备发下一版」**（开工闸门：现在开工；npm publish 留用户） |

## 变更记录（字段改动只追加，不改原文）

- 无
