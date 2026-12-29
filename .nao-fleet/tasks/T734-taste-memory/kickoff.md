# 开工确认卡 · T734

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T734（Issue [#585](https://github.com/Nathan3303/nao-fleet/issues/585)） |
| 目标（一句话） | 按 D4 落地最小可用 Taste 记忆：仓内 taste 文件/模板、brief/ensure 注入生效条目、check warn-only lint、候选提炼规程与防滥用、D4/product/文档同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD 口径/派单与验收<br>2. **`rd-infra`**：实现（解析/注入/check lint）+ 模板/规程/文档 + 用例 98 + D4/product/计数同步<br>3. **`qa`**：独立核对 AC1–AC6 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T734-taste-memory/prd.md` §七（AC1–AC6） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 98` / `06` / `62` / `81` / `94` / `97` PASS；全量归发版前 |
| 红线 | 不改角色卡 prompts（注入走 `build_system_prompt` 上下文，不 bump）· 无 taste 时既有 brief/ensure/check/workbench 输出与 rc 逐字不回归 · 不做 MCP/向量/跨机/自动抽取器/multi-user/受控命令 · 不改 workflow 定义/历史任务/发布说明（D4 仅按决策更新状态与决策段）· 新文件同步 files/functions/用例计数 · 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-29「立项 taste 吧」；D4 未决 1–7 按 PRD §五决策（1 排期 T734/v0.66.0；2 配额 shared10/role5/cand3/行≤240B；3 用户明确或 2 次+证据；4 首期不做命令；5 role 写自己/PM 写 shared；6 单用户仓；7 随仓提交） |
| 设计类 | D4 讨论已记录决策与权衡，无需新 ADR |
| 发布节奏 | MINOR → 下一任务 T735 发布 v0.66.0 |
| 用户确认结论 | **2026-12-29 用户确认「立项 taste 吧」** |

## 变更记录（字段改动只追加，不改原文）

- 无
