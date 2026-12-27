# 开工确认卡 · T717

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T717（Issue [#550](https://github.com/Nathan3303/nao-fleet/issues/550)） |
| 目标（一句话） | 发布 v0.62.0（0.61.0 → 0.62.0）+ 产品基线事实同步（T715–T716 能力、已发布版本、事实源、变更记录）+ 全量门禁 + tag/Release/核验回填。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / product 事实口径 / 验收 / tag 与 Release / 核验 npm / 归档行随 PR<br>2. **`rd-infra`**：product.md 更新 + 升版本 0.62.0（含 lockfile）+ 文档同步核对 + 开 PR（`Closes #550`）+ 合并<br>3. **`qa`**：独立核对 AC1–AC6 + 发布前全量门禁与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T717-release-v0.62.0/prd.md` §七（AC1–AC6） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（85/85 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单，约 14 分钟，QA 执行、只跑一次不并行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码/脚本/测试 · 版本号只改 `package.json` + `package-lock.json` 三行（依赖不动）· 不改历史任务/讨论/发布说明 · 不改 workflow/角色卡 · 不删旧 tag/Release · product.md 10 章/无表格/≤120 行 · notes 用户正文无内部术语/文件名/内部任务号 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27「发」= 发布 v0.62.0 + product.md 事实同步；**待拍**：npm publish 由用户执行 |
| 设计类 | 不适用：产品基线事实同步 + 发布准备 |
| 发布节奏 | MINOR（0.62.0） |
| 用户确认结论 | **2026-12-27 用户确认「发」**（开工闸门：现在开工；npm publish 留用户） |

## 变更记录（字段改动只追加，不改原文）

- 无
