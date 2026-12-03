# 开工确认卡 · T617（引入 7 个外部技能）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T617 · Issue [#332](https://github.com/Nathan3303/nao-fleet/issues/332) · 分支 `feat/332-import-skills` |
| 目标 | 把 6 个外部技能引入机制包 + 更新 `frontend-design`，随包分发给所有下游仓；按 Apache-2.0/MIT 要求保留许可与来源 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 arch：无架构选型，纯内容引入；跳过 uiux：不是界面实现）<br>1. **`pm`**：核许可、定落地规格与裁剪纪律<br>2. **`rd-infra`**：克隆上游 → 拷入 `.agents/skills/` → 补 frontmatter 三字段 + `modified` 声明 → 更新 `pi.skills` 与计数断言<br>3. **`qa`**：核「正文逐字一致」、许可文件齐、`pi` 能发现、`check`/目标用例绿 |
| AC 指针 | Issue 正文 AC1–AC6 |
| 门禁 | `check` rc=0 · `files=` 与 `cases/06` golden 同步 · `--case 06/53/54/61` PASS · 上游 diff 证据（除 frontmatter 外为空） |
| 红线 | 不改技能正文 · 不改既有 14 个技能 · 不因引入技能改机制行为 · 必须保留 `LICENSE.txt` 与 `source`/`commit` 可复现信息 |
| 待拍 | 无（用户 2026-12-02 明确指定这 7 项） |
| 发布节奏 | 随下个 MINOR（0.43.0） |

## 变更记录

- 无
