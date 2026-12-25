# 开工确认卡 · T698

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T698（Issue [#510](https://github.com/Nathan3303/nao-fleet/issues/510)） |
| 目标（一句话） | 按 D3 决策实现 `nao-fleet.sh workbench <acceptance|stale> <任务号>`：只读验收汇总（检查表 + 验收评论草稿）与生命周期巡检（本地 + 在线 gh，离线降级未核）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：实现 workbench 命令 + help/计数同步 + 新用例 94 + 文档同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5（含离线/假 gh 两态），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T698-workbench/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 新用例 94 rc=0 · `--case 06` / `--case 62` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 纯 stdout 只读（不写文件/不发评论/不合并/不关单/不打 tag）· 不改 QA/PM 红线与既有 `usage`/`tasks` 语义 · 未核不得写成通过 · 不改 `checklists/pm.md` G1 计数段 · 不做发布助手 C · 不改产品行为 |
| 待澄清 / 待拍 | **已拍**：D3 九项决策（2026-12-25 用户 ask-me 全选推荐）+ 用户「我同意」立项（2026-12-25）；**待拍**：无 |
| 设计类 | 不适用：CLI 只读命令 + 文档 |
| 发布节奏 | MINOR（新增命令）→ 随下一版本 |
| 用户确认结论 | **2026-12-25 用户确认「我同意」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
