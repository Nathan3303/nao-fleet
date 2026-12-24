# 开工确认卡 · T695

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T695（Issue [#502](https://github.com/Nathan3303/nao-fleet/issues/502)） |
| 目标（一句话） | 用量可观测深化：`NAO_USAGE_WARN_COST` 预算告警 + `--write` 落 `token-usage.json` + `usage --history` 跨任务汇总 + PM 文档接入与用户文档同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：扩展 `cmd_usage` + help 自篇 + 新用例 93 + PM 清单/手册条目 + README/文档站同步<br>3. **`qa`**：独立验收 AC1–AC5、复跑门禁与用例，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T695-usage-observability/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 新用例 93 rc=0 · `--case 92`（usage 旧用例）/ `06` / `62` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不改会话 JSONL 结构 · 不改 `usage` 默认语义与 rc（除明示新增告警/校验）· 不加联网 · 不改角色卡 · G1 清单计数不破 · 文档站路径按 `$NAO_SKILLS` 用户视角 |
| 待澄清 / 待拍 | **已拍**：用户授权处理方向 6（2026-12-24「处理所有已记观察和未启动的方向列表中的 6/7/8 三项」+ 无人值守托管）；**待拍**：无 |
| 设计类 | 不适用：CLI 扩展 + 文档 |
| 发布节奏 | MINOR（usage 新能力）→ 随下一版本 |
| 用户确认结论 | **2026-12-24 用户授权 + 无人值守托管**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
