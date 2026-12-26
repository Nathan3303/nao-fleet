# 开工确认卡 · T706

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T706（Issue [#527](https://github.com/Nathan3303/nao-fleet/issues/527)） |
| 目标（一句话） | PM 角色卡 workflow 指针同步六类（docs/chore/refactor），bump v54→v55 + updated 2026-12-26 + 广播。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改 `.agents/prompts/product-manager.md` 指针 + bump/updated + 广播，跑 check<br>3. **`qa`**：独立核对 AC1–AC4 与 check 结果 |
| AC 指针 | 本卡 AC 概要（chore 类型，无 prd.md）：AC1 `.agents/prompts/product-manager.md:18` 指针列全 6 类（feat/fix/iteration/docs/chore/refactor 或自定义类型）· AC2 version=55 / updated=2026-12-26 · AC3 广播留痕（intercom `card product-manager v55` + 摘要）· AC4 check rc=0 且不改其它内容 |
| 门禁 | `check` rc=0（frontmatter 与 roles.yaml 一致）· `check:agents` rc=0 |
| 红线 | 只改该行指针 + frontmatter version/updated；不改其它角色卡/机制内容；不改台账（归档行 PM 合前提交） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「顺手做了」（T704 遗留观察）；**待拍**：无 |
| 设计类 | 不适用 |
| 发布节奏 | PATCH（机制文案同步，随下一版本） |
| 用户确认结论 | **2026-12-26 用户确认「顺手做了」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
