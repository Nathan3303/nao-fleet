# 开工确认卡 · T746

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T746（Issue [#609](https://github.com/Nathan3303/nao-fleet/issues/609)） |
| 目标（一句话） | 同步 rd-be/rd-fe 角色卡中 T745 后已失效的 DDD/UI 旧技能引用与默认参考措辞，bump 两卡 version + updated（PM 广播）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：立项 / 验收 / 广播 `card <role> v<N>` / 归档行随 PR<br>2. **`rd-infra`**：仅改两张角色卡 + tests 静态断言/计数（如有）+ kickoff；开 PR（`Closes #609`）+ 合并<br>3. **`qa`**：独立验收 AC1–AC4（指针/版本/行数/范围/静态断言） |
| AC 指针 | ——（chore 无 prd；本单 AC）<br>**AC1 rd-be**：`backend-developer.md` 旧引用清理（13 技能描述、18 默认参考、40 等级差异与代码骨架、58 命名指针）→ 改为「项目优先；仅项目已采用 DDD 或任务启用 DDD 时按需读 `ddd-strategic.md` + `backend-ddd-details.md`（栈无关原则/落地判据/反模式）；不套固定骨架/等级」；version 19→20、updated 2026-12-31、≤100 行。<br>**AC2 rd-fe**：`frontend-developer.md` 旧引用清理（13 技能描述、19 默认参考、51 UI/UX 落地旧节、64「骨架见技能包」）→ 前端 DDD 按需/项目优先；UI/UX 判据指向 `uiux-design.md`（可在按需技能列表补一行指针）；version 20→21、updated 2026-12-31、≤100 行。<br>**AC3 静态断言**：在既有静态 case（优先 case 61）补/改断言覆盖两张卡版本、旧串清零（`等级差异与代码骨架`、`「UI/UX 落地」`、`骨架见技能包`、旧技能描述「骨架、场景速决、命名、误区」）、新指针存在；不新增 case（例数 87）；`check` rc=0（files 按实际，预计 142 不变）· `check:agents` rc=0 · `--case 61` / `--case 06` 等触及用例 PASS；若 files 不变应仍 142。<br>**AC4 范围/广播**：仅 `.agents/prompts/{backend-developer,frontend-developer}.md` + tests（如触及）+ `.nao-fleet/tasks/T746-role-card-ddd-refs/**` + task-idx；不改其它角色卡/技能/模板/检查表/文档站/脚本/CLI/roles.yaml/workflows.yaml/package.json/product.md/notes；PM 验收后经 intercom 广播 `card rd-be v20（…）`、`card rd-fe v21（…）` 并贴 PR/回执留证。 |
| 门禁 | `check` rc=0（roles=7 · files=142 或守恒）· `check:agents` rc=0 · `--case 61` / `--case 06`（及触及静态 case）PASS · 不跑全量、不发布 |
| 红线 | 不改其它角色卡/技能/模板/文档站/脚本/CLI/版本/product.md · 不发布 · RD 不自行广播（PM 做）· 不做全卡去栈重构（仅修旧引用/默认口径与 UI 归位指针）· 两张卡 ≤100 行 · frontend 卡新增指针不得挤爆行数预算 |
| 用户确认结论 | **2026-12-31 用户已确认 DDD v1 方案（含角色卡后续同步）；T745 QA 观察项收口** |

## 变更记录（字段改动只追加，不改原文）

- 无
