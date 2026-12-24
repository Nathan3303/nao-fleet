# 开工确认卡 · T691

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T691（Issue [#493](https://github.com/Nathan3303/nao-fleet/issues/493)） |
| 目标（一句话） | 新增 PM 专属随包 skill `nao-fleet-product-brief`：首次接手/更新时采集信息、与用户定义方向与约束，产出 `.nao-fleet/product.md` 并与 AGENTS.md、workflow 互链。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：新增 skill + 模板 + 登记/计数/文档同步 + 互链指针（PM 卡 bump+广播）+ 自查<br>3. **`qa`**：独立验收 AC1–AC5、复跑门禁与用例，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T691-pm-product-skill/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `bash tests/t4/run.sh --case 02` rc=0（技能数 15）· 受影响用例（06/62 等）rc=0 · 文档站 `build` / `check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · 全量 `npm test` 归 QA（发版前） |
| 红线 | 不自动生成 product.md（不改进 init）· 不改 workflow 判定规则/台账结构/既有 14 skill 正文 · 不改产品文档正文去编造信息 · PM 卡必须 bump `version` + `updated` + intercom 广播 |
| 待澄清 / 待拍 | **已拍**（2026-12-24 用户 ask-me）：产品文档落 `.nao-fleet/product.md` · 与 AGENTS.md 分层+互链 · 全套落地；**待拍**：无 |
| 设计类 | 不适用：skill 与文档，无界面设计稿 |
| 发布节奏 | MINOR（新增随包 skill）→ 随下一版本 |
| 用户确认结论 | **2026-12-24 用户确认「同意开工」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
