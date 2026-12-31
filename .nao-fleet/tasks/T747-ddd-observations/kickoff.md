# 开工确认卡 · T747

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T747（Issue [#611](https://github.com/Nathan3303/nao-fleet/issues/611)） |
| 目标（一句话） | 收口 DDD v1 观察项：T745 扫描豁免收窄到两卡、统一 rd-be/rd-fe 默认分级措辞并 bump 版本、刷新 product.md 基线事实（仍 0.67.0，不发布）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：立项/验收/广播 `card rd-be v21`、`card rd-fe v22`/归档行随 PR<br>2. **`rd-infra`**：两卡措辞 + tests 静态断言 + product.md 基线 + 任务文件；开 PR（`Closes #611`）+ 合并<br>3. **`qa`**：独立静态验收 AC1–AC4 + 目标门禁 |
| AC 指针 | ——（chore 无 prd；AC 如下）<br>**AC1 扫描范围**：`.agents/prompts` 的 T745「禁引 ddd-strategic」不再整段豁免；只豁免 `backend-developer.md` 与 `frontend-developer.md` 两卡（它们按 T746 允许按需指针），其它 5 卡（`product-manager.md`/`architecture-designer.md`/`uiux-designer.md`/`test-engineer.md`/`infra-engineer.md`）仍受守卫；加变异：向其它卡注入 `ddd-strategic` ⇒ `t745_scan` 必红（`.agents/prompts/<card>:禁越界ddd-strategic`），还原复绿；T745 现有变异 A–E 保持有效。<br>**AC2 角色卡措辞统一 + bump**：`backend-developer.md` §三标题改为 `## 三、落地分级（默认参考，项目无约定时）`，line40 收口为「按项目现状与业务本质判断；启用 DDD 时读 backend-ddd-details 的落地判据与反模式（不套固定代码骨架；上方分级仅作项目无约定时参考）」；`frontend-developer.md` §一 务实分级项改为「（项目无约定时参考；项目已有架构/约定优先）」类口径，消除与「不强行套 DDD/DI 默认」的措辞张力；两卡 version：rd-be 20→21、rd-fe 21→22，updated 2026-12-31，行数 ≤100（当前 87/94 行，尽量不增行）；case 61 的 T746 断言同步新版本/新措辞并保持变异有效。<br>**AC3 product.md 基线刷新**（10 固定章/列表/无表格/≤120 行；版本仍 0.67.0 不改版本号/不发布）：按需读规程 17→18；现状能力补 DDD 按需融入 v1 条目（T745：`ddd-strategic.md` 战略规程（触发/不启用/领域故事/术语表/上下文地图/聚合不变量/人工确认/角色搭配/反模式，零新增 gate/config/workflow/脚本/CLI）；backend/frontend 战术技能瘦身为栈无关原则/落地判据/反模式；UI Tokens/UX Playbook 判据归位 `uiux-design.md`；模板 `templates/domain/{glossary.md.example,context-map.yaml.example}` + PRD 可选「领域语言与不变量（按需）」节；可达指针 workflow skill/arch/qa/rd-be/rd-fe 检查表/skills README；不自动生成 `.nao-fleet/domain/`；文档站 `/advanced/ddd` + skills 18 份；T746/T747 角色卡引用同步与措辞收口（rd-be v21 / rd-fe v22））；角色卡段行数/版本/updated 更新（pm142/arch97/uiux80/rd-fe94/rd-be87/qa86/rd-infra71；version pm57/arch19/qa22/rd-fe22/rd-be21/uiux11/rd-infra13，updated 2026-12-30 与 rd-be/rd-fe 2026-12-31）；文档站指针补 `/advanced/ddd`；核心事实源指针可补 `.agents/templates/domain/`；变更记录追加 1 行（现状能力补 T745–T747、已发布版本保持 0.67.0、确认人 用户确认 2026-12-31）；非目标/方向/优先级不误导改；`已发布 npm 版本：0.67.0` 保持。<br>**AC4 范围与门禁**：改动面仅两卡 + `tests/t4/cases/61-rule-carriers.sh`（及必须同步的静态测试如 98/06 计数/断言）+ `product.md` + 任务目录/task-idx；不改其它角色卡/技能/模板/检查表/文档站/scripts/bin/roles/workflows/package/notes/历史任务；`check` rc=0（roles=7 · files=142）· `check:agents` rc=0 · case61/06/42/98（及触及）PASS；files=142/functions=384/例数 87 不变；QA 放行后 PM 广播两卡并授权合并。 |
| 门禁 | `check` rc=0（roles=7 · files=142）· `npm run check:agents` rc=0 · `--case 61` / `--case 06` / `--case 42` / `--case 98`（及触及）PASS · 不跑全量、不发布 |
| 红线 | 不改其它角色卡/技能/模板/检查表/文档站/脚本/CLI/roles/workflows/package.json/notes/历史任务 · 不改版本号/不发布 · RD 不自行广播（PM 验收后做）· product.md 无表格/≤120 行/版本仍 0.67.0 · 两卡 ≤100 行 · 不做全卡去栈重写（仅分级措辞与版本同步） |
| 用户确认结论 | **2026-12-31 用户「继续收口」**（T745/T746 非阻塞观察项） |

## 变更记录（字段改动只追加，不改原文）

- 无
