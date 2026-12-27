# 开工确认卡 · T718

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T718（Issue [#552](https://github.com/Nathan3303/nao-fleet/issues/552)） |
| 目标（一句话） | I：`release prep` 增「notes 用户正文核对」（内部痕迹列行号 ⚠️，不阻断）；G：`workbench draft acceptance-comment <任务号>` 只读验收评论草稿；文档与用例 94/95 同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：范围/AC、派单与验收<br>2. **`rd-infra`**：I+G 实现 + 参考页/帮助 + 用例 94/95 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T718-notes-lint-acceptance-draft/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 94` / `95` / `62` / `06` PASS；全量 `npm test` 归发版前 |
| 红线 | 只读（不写文件/不发评论/不调 gh 写）· 既有输出节/rc 口径不回归（只增不改）· 不改 acceptance/draft 既有子命令行为 · 不改 workflow 定义/角色卡 · 不改历史任务/讨论/发布说明/product.md · 新函数同步 functions.txt · 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27「按推荐」= I+G；**待拍**：无 |
| 设计类 | 沿用既有 workbench 只读约定，无需新设计文档 |
| 发布节奏 | PATCH → 攒批后再发版 |
| 用户确认结论 | **2026-12-27 用户确认「按推荐」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
