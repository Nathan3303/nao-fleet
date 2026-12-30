# 开工确认卡 · T743

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T743（Issue [#603](https://github.com/Nathan3303/nao-fleet/issues/603)） |
| 目标（一句话） | 发布 v0.67.0（0.66.0 → 0.67.0：角色卡内核 + D5 落地 + 默认角色模型下发 + 文档站同步）+ 产品基线更新 + 全量门禁 + tag/Release/核验回填。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / notes / 验收 / tag 与 Release / 核验 npm / 归档行随 PR<br>2. **`rd-infra`**：product.md 更新 + 升版本 0.67.0（含 lockfile）+ 文档同步核对 + 开 PR（`Closes #603`）+ 合并<br>3. **`qa`**：独立核对 AC1–AC6 + 发布前全量门禁（87 例）与数字、放行结论 |
| AC 指针 | `.nao-fleet/tasks/T743-release-v0.67.0/prd.md` §七（AC1–AC6） |
| 门禁 | `check` rc=0（roles=7 files=139）· `npm run check:agents` rc=0 · `npm run test:t4:full` rc=0（87 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单，约 15–30 分钟，QA 执行、只跑一次不并行）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0（40 文件）· `workbench release prep T743` notes 用户正文核对 ✅ 无内部痕迹 |
| 红线 | 不执行 `npm publish`（用户执行）· 不改功能代码/脚本/测试/角色卡/workflow · 版本号只改 `package.json` + `package-lock.json` 三行 · 不改历史任务/讨论/发布说明 · 不删旧 tag/Release · product.md 10 章/无表格/≤120 行 · notes 用户正文无内部术语/文件名/内部任务号；默认模型变更须在 notes 用户正文提醒 |
| 待澄清 / 待拍 | **已拍**：用户确认默认模型组合下发 + 更新版本与文档站（v0.67.0）；**待拍**：npm publish 由用户执行 |
| 设计类 | 不适用：产品基线事实同步 + 发布准备 |
| 发布节奏 | MINOR（0.67.0） |
| 用户确认结论 | **2026-12-30 用户确认默认模型下发 + 更新版本/文档站** |

## 变更记录（字段改动只追加，不改原文）

- 无
