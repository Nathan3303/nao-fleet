# 开工确认卡 · T750

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T750（Issue [#617](https://github.com/Nathan3303/nao-fleet/issues/617)） |
| 目标（一句话） | 准备并发布 v0.68.0：product.md 基线同步 + 版本 0.67.0→0.68.0 + 发版说明 + QA 全量 87 例 + tag/Release/用户 npm 发布核验回填。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/notes/验收/tag 与 Release/核验 npm/归档行随 PR/发布后 close<br>2. **`rd-infra`**：product.md + 版本三行 + 文档同步核对 + Draft PR（`Closes #617`）+ 合并<br>3. **`qa`**：独立核对 AC1–AC6 + 发布前全量 87 例门禁与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T750-release-v0.68.0/prd.md` §七（AC1–AC6） |
| 门禁 | `check` rc=0（roles=7 · files=144）· `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单，约 15–30 分钟，QA 执行、只跑一次不并行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0（41 文件）· `workbench release prep T750` notes 用户正文核对 ✅ 无内部痕迹、版本一致 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码/脚本/测试/角色卡/技能 · 版本号只改 `package.json` + `package-lock.json` 三行 · 不改历史任务/讨论/旧发布说明 · 不删旧 tag/Release · product.md 10 章/无表格/≤120 行 · notes 用户正文无内部术语/文件名/任务号；显式触发/默认不启用/角色卡版本提醒写清 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-31「准备发版」→ 0.67.0→0.68.0（MINOR）；**待拍**：npm publish 由用户执行 |
| 设计类 | 不适用：产品基线事实同步 + 发布准备 |
| 发布节奏 | MINOR（0.68.0） |
| 用户确认结论 | **2026-12-31 用户确认准备发版（v0.68.0）** |

## 变更记录（字段改动只追加，不改原文）

- 无
