# 开工确认卡 · T715

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T715（Issue [#546](https://github.com/Nathan3303/nao-fleet/issues/546)） |
| 目标（一句话） | A：`workbench acceptance` 验收证据绑定 commit（一致/过期仅文档/过期代码需复验/未记录/未核）+ JSON；B：`workbench draft release-notes <任务号> <版本号>` 只读草稿；同步参考页/-h/README/用例。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：范围/AC、派单与验收<br>2. **`rd-infra`**：A/B 实现 + 参考页/帮助 + 用例 94（+关联）+ 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T715-evidence-commit-notes-draft/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 94` / `95` / `62` / `06` PASS；全量 `npm test` 归发版前 |
| 红线 | 只读（acceptance/draft 不写文件/不调 gh 写操作/不 publish）· 既有输出节/rc 口径不回归 · 不改 workflow 定义/角色卡 · 不改历史任务/讨论/发布说明 · 新函数同步 functions.txt · 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27「我同意」= A+B；**待拍**：无 |
| 设计类 | 沿用既有 workbench 只读约定，无需新设计文档 |
| 发布节奏 | PATCH → 攒批后再发版 |
| 用户确认结论 | **2026-12-27 用户确认「我同意」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
