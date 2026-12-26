# 开工确认卡 · T702

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T702（Issue [#518](https://github.com/Nathan3303/nao-fleet/issues/518)） |
| 目标（一句话） | 准备 v0.59.0 发布（0.58.0 跳过）：版本号升 0.59.0、发版说明覆盖 T698/T699/T701 并注明 0.58.0 未发布、v0.58.0 notes 标未发布、发布前全量门禁、tag/Release 与 npm 核验。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / 验收 / tag 与 Release / 核验 npm / 归档行随 PR<br>2. **`rd-infra`**：升版本 0.59.0（含 lockfile）+ v0.58.0 notes 标未发布 + 文档同步核对 + 开 PR（正文 `Closes #518`）+ 合并<br>3. **`qa`**：发布前全量门禁（`npm run test:t4:full` 等）与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T702-release-v0.59.0/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（84/84 PASS · SKIP=0 · DEGRADE=0 · NOTE=17，约 14 分钟，QA 执行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码 · 不删 v0.58.0 tag/Release（保留标未发布）· 不处理 v0.55.0 · 版本号只改 `package.json` + `package-lock.json` 两处版本行（依赖不动） |
| 待澄清 / 待拍 | **已拍**：直接发 v0.59.0，0.58.0 不发了（2026-12-25 用户指令）；**待拍**：npm publish 由用户执行（发布时提醒） |
| 设计类 | 不适用：发布准备 |
| 发布节奏 | MINOR（0.59.0；npm 0.57.0 → 0.59.0，0.58.0 跳过） |
| 用户确认结论 | **2026-12-25 用户确认「要不直接发 59 吧，58 不发了」**（开工闸门：现在开工；npm publish 留用户） |

## 变更记录（字段改动只追加，不改原文）

- 无
