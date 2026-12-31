# v0.68.0

- 版本：v0.68.0 · 发布日：2026-12-31 · 状态：已核验
- npm：`latest=0.68.0` · `dist.integrity = sha512-pEapTexUblHf+IIxGa6gmdkuztt+YXYg6TntSoAJ5hliK5wZDvFbxQTA5mwcAnz9mDBvBFHnde7dbeoozftlxQ==`（与本地 tarball 逐字节一致 · 525189 字节）

## 本次更新

- **DDD 按需融入（v1）**：新增一份面向架构与需求澄清的按需技能，覆盖启用/不启用判据、领域故事与事件风暴轻量做法、术语表、限界上下文与上下文地图、聚合与不变量、人工确认关口、角色搭配与反模式；配套领域术语表/上下文地图模板与 PRD 可选「领域语言与不变量（按需）」小节；文档站新增 DDD 指南页。默认不启用，不新增命令、配置字段、流程类型或强制门禁，项目现有架构与约定优先。
- **DDD 战术参考瘦身去栈化**：后端/前端 DDD 参考改为栈无关的原则、落地判据与反模式清单，不再提供 Go/Vue 等固定代码骨架；UI Tokens / UX Playbook 判据归位 UI/UX 技能；架构、QA、前后端检查表与工作流技能补充按需指针。角色卡引用与分级措辞同步（`pm` v58、`rd-be` v21、`rd-fe` v22，已按纪律广播）。
- **显式触发技能**：新增两项按需技能，均只在用户明确要求时调用，不自动运行、不设门禁：
  - 「需求复述确认」：用户明确要求复述或确认理解时，PM 用自己的话复述目标、问题、约束与不确定点，请用户确认后再继续；不每次需求/开工自动复述。
  - 「工作汇报」：用户明确要求汇报时，只读汇总关键决策与证据，无需用户翻日志/记录；默认范围为本次请求前最后一条用户消息/确认之后的变更（可指定任务、时间窗或只报阻塞）；全角色可用，worker 汇报 5–12 行，PM 汇总 60–80 行；PM 只读持久任务证据/日志汇总 worker 结论（v1 不通过 intercom 主动请求 worker；不新增决策日志文件、运行时记录、命令或持久游标）。
- **文档与讨论**：文档站按需技能目录更新至 20 份，新增 DDD 指南页与导航；相关设计讨论已归档；角色卡版本/行数与产品基线同步。

## ⚠️ 请留意

- 两项新技能均为**显式触发**：不会自动运行、不会每次复述、不会自动汇报，也不新增强制门禁、CLI、配置或运行时依赖；无破坏性 API 变更。
- DDD **默认不启用**：仅项目已采用 DDD 或任务明确启用时按需参考；项目现有技术栈、架构与约定优先；战术技能不再提供固定语言/框架代码骨架，UI/UX 判据统一在 UI/UX 技能中读取。
- 角色卡版本递增（`pm` v58、`rd-be` v21、`rd-fe` v22），已按纪律广播；升级后请启动新会话以加载新角色卡。
- 工作汇报 v1 只读持久证据与日志，不主动打断在线 worker；后续如需「决策轨迹」等更强审计形态，按真实使用证据另行评估。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.68.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T745 DDD 融入 v1（战略技能、战术瘦身、UI/UX 判据归位、领域模板、检查表/workflow 指针、文档站 `/advanced/ddd`）· T746 rd-be/rd-fe 角色卡旧 DDD 引用同步（v20/v21）· T747 收口观察项（case 61 扫描收窄、分级措辞统一 rd-be v21/rd-fe v22、product 基线刷新）· T748 D7 讨论记录（`.nao-fleet/discussions/D7-pstack-followup-skills/`）· T749 显式触发技能 `in-your-own-words.md` / `show-me-your-work.md`（PM 卡 v58、`role-kernel.md` 全角色指针、skills 20 份、D7 decided/promoted-to T749）· T750 本发布。
- 主要文件：`.agents/skills/{ddd-strategic,in-your-own-words,show-me-your-work}.md`；`backend-ddd-details.md` / `frontend-ddd-details.md` / `uiux-design.md`；`.agents/templates/domain/{glossary.md.example,context-map.yaml.example}`；`.agents/templates/task/prd.md.example`；`.agents/common/role-kernel.md`；`.agents/skills/nao-fleet-workflow/SKILL.md`；`.agents/checklists/{architecture-designer,qa,rd-be,rd-fe,pm}.md`；`.agents/prompts/{product-manager,backend-developer,frontend-developer}.md`；`.agents/skills/README.md`；`apps/document/content/{skills.md,advanced/ddd.md}`；`apps/document/.vitepress/config.mts`；`.nao-fleet/discussions/D7-pstack-followup-skills/`；`.nao-fleet/product.md`。
- 计数：`.agents` files=144（T745 +3、T749 +2）；functions=384；注册用例 87（含 97 CRLF、98 Taste）；角色卡版本 pm v58/arch v19/qa v22/rd-fe v22/rd-be v21/uiux v11/rd-infra v13；文档站 130 文件/335 属性/外链 0；user-view-check 41 文件；T745/T746/T747/T749 静态断言与变异见 `tests/t4/cases/{06,61,98}.sh`。
- 门禁：`check` rc=0（roles=7 · files=144）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
- 许可署名：pstack 相关改写保留 `来源：cursor/plugins · pstack（skills/<name>）· 作者 poteto（Lauren Tan）· MIT`（in-your-own-words / show-me-your-work）。
