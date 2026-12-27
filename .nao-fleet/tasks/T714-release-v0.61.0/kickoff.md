# 开工确认卡 · T714

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T714（Issue [#544](https://github.com/Nathan3303/nao-fleet/issues/544)） |
| 目标（一句话） | 更新产品基线事实（T710–T713 能力 / 已发布版本 / 事实源）+ 准备 v0.61.0 发布（版本 0.61.0、notes、全量门禁、tag/Release 与 npm 核验）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / product 事实口径 / 验收 / tag 与 Release / 核验 npm / 归档行随 PR<br>2. **`rd-infra`**：product.md 更新 + 升版本 0.61.0（含 lockfile）+ 文档同步核对 + 开 PR（`Closes #544`）+ 合并<br>3. **`qa`**：独立核对 AC1–AC6 + 发布前全量门禁与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T714-release-v0.61.0/prd.md` §七（AC1–AC6） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（85/85 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单，约 14 分钟，QA 执行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码/脚本/测试断言 · 版本号只改 `package.json` + `package-lock.json` 两处版本行（依赖不动）· 不改历史任务/讨论/发布说明 · 不改 workflow/角色卡 · 不删旧 tag/Release · product.md 10 章/无表格/≤120 行 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27「1 + 2」= 更新 product.md 事实 + 发 v0.61.0；**待拍**：npm publish 由用户执行 |
| 设计类 | 不适用：产品基线事实同步 + 发布准备 |
| 发布节奏 | MINOR（0.61.0） |
| 用户确认结论 | **2026-12-27 用户确认「1 + 2」**（开工闸门：现在开工；npm publish 留用户） |

## 变更记录（字段改动只追加，不改原文）

- 无
