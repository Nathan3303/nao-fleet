# PRD · DDD 融入 v1（战略技能 / 战术瘦身 / 领域模板 / 文档站）

- 任务：**T745**（Issue [#607](https://github.com/Nathan3303/nao-fleet/issues/607)）· 分支 `feat/607-t745-ddd-v1` · 类型：feat
- 状态：已定稿 · 更新：2026-12-31 · Owner：PM
- 来源：用户 2026-12-31 确认方案并「可以编排任务了」；依据 T737 D5 调研与 DDD+AI 外部案例结论（战略产物有效、战术自动生成不可靠、项目优先）

## TL;DR

- **做什么**：把 DDD 作为**按需、项目优先、零默认门禁**的机制融入 NaoFleet v1：① 新增按需规程 `.agents/skills/ddd-strategic.md`（触发判据 / Domain Story·EventStorming 轻量 / glossary / bounded contexts + context map / aggregate·invariant / 人工确认 / 输出映射与反模式）；② 重写 `backend-ddd-details.md`、`frontend-ddd-details.md` 为 ~25–40 行**栈无关原则 + 反模式 + 落地判据**（删除 Go/Gin/Gorm/Viper/Testcontainers 与 Vue/React/Vitest/MSW/VTU 代码骨架；明确「仅项目已采用 DDD 或战略阶段确认需要时按需读；项目现有栈/架构/约定优先；先读 ddd-strategic」）；③ 把 frontend-ddd 中原 UI Tokens/UX Playbook/`ui-tokens-check.sh` 段归位到 `.agents/skills/uiux-design.md`（保留可执行判据不丢）；④ 新增 `.agents/templates/domain/glossary.md.example` + `context-map.yaml.example`，`.agents/templates/README.md` 增索引；`.agents/templates/task/prd.md.example` 增可选「领域语言与不变量（按需）」节；⑤ 在 `nao-fleet-workflow/SKILL.md`、`checklists/architecture-designer.md`、`checklists/qa.md`、`checklists/rd-be.md`、`checklists/rd-fe.md`、`skills/README.md` 加按需指针与 PM 触发说明（不改角色卡）；⑥ 文档站更新 `skills.md`（按需规程 17→18、DDD 描述更新）并新增 `/advanced/ddd` 用户页 + nav 配置；⑦ 补静态断言并同步测试计数。
- **给谁**：下游仓库的 PM / arch-designer / rd-fe / rd-be / qa 与维护者；领域复杂/长期演进且项目愿意按需采用 DDD 的团队。
- **成功标准**：全部 AC PASS；`check` rc=0、`check:agents` rc=0、文档站 build/check:links、user-view-check 通过；QA 目标用例通过；新增文件/静态断言可核；无改动面越界。
- **不做什么**：不改 `.agents/prompts/**` 角色卡（避免 version bump/广播）· 不新增角色/工作流类型/门禁/配置字段/脚本/CLI · 不自动 init 生成 `.nao-fleet/domain/` · 不改 `package.json` / 版本号 / `product.md` / 历史任务 / notes · 不做发布 · 不引入外部 pstack 或未授权内容；DDD v1 不引用未核查来源作为规范 · 不改其它技能语义（除 UI 段归位）。

## 五、业务规则

- **DDD 为按需启用**：由 PM 在 kickoff/PRD 中决定本任务是否启用；项目已有 `.nao-fleet/domain/glossary.md` + `context-map.yaml` 时可默认沿用（项目 `AGENTS.md` 加一行指针让角色可达）；CRUD/小脚本/纯 UI 微调/原型不启用。
- **来源与边界**：战略技能只写通用方法、触发/输出与人工确认关口；不把 LLM 当领域权威；不把 DDD 代码骨架当默认；战术细节只保留原则与反模式，不写死语言/框架/库。
- **单一事实**：项目级领域产物一份活文档（术语表 + 上下文地图），任务级只在 PRD 写 delta 与关键不变量；边界结构决策写 ADR；不复制成任务级多份副本。
- **可达性**：不改角色卡，通过已读载体传播：`nao-fleet-workflow/SKILL.md`（PM 判 workflow 时）→ 触发说明；`checklists/architecture-designer.md`、`checklists/qa.md`、`checklists/rd-be.md`、`checklists/rd-fe.md`（阶段/交付前读）→ 读 `ddd-strategic.md` / 对应战术技能；`skills/README.md` 目录登记。角色卡已含按需技能指针机制，不新增常驻注入。
- **UI/UX 内容归位**：`frontend-ddd-details.md` 原「UI/UX 落地（通用，不绑定具体组件库）」整节（Design Tokens/UX Playbook/按栈落地表/红线/交付前 ui-tokens-check/模板指针）迁入 `.agents/skills/uiux-design.md` 新节，语义不丢、路径 $NAO_SKILLS 口径不变；如 `uiux-design.md` 已有等价条款则合并去重，不得出现两个冲突版本。
- **测试同步**：新增文件改变 `.agents` files 计数（预计 139→143，以实际为准）；更新所有写死 files 计数的测试/断言（case 06、61 等按实际 grep）；不对 `functions` 计数（预计 384 不变）。静态断言优先加在既有静态用例（case 61 或等价），不新增用例编号则总例数仍 87（如新增用例须说明并同步计数断言）。
- **用户视角**：下游用户看不到仓库内 `.agents` 副本，文档写 `$NAO_SKILLS/...` 路径；文档站遵循用户文风（少内部术语、可复制命令、模板示例）；`user-view-check` 通过（文件数变化按实际报告）。
- **范围守恒**：仅机制文档/技能/模板/检查表/文档站/测试；无脚本/CLI/运行时逻辑变更。

## 七、AC

验证接缝：`check` / `check:agents` / t4 目标用例（case 06、61 等）/ 文档站 `build` + `check:links` / `user-view-check` / `workbench release prep` 不适用（非发布）。

### 主路径

- **AC1**：Given 机制包，When 查看技能，Then 存在 `.agents/skills/ddd-strategic.md`（frontmatter description + 触发/不启用判据 + 战略步骤/产物/人工确认/反模式/指针；不写死语言框架）；`backend-ddd-details.md` 与 `frontend-ddd-details.md` 已瘦身为 ≤45 行/约 25–40 行栈无关原则+反模式+落地判据、无 Go/Gin/Gorm/Viper/Testcontainers、无 Vue/React/Vitest/MSW/VTU 代码骨架、无 UI Tokens/UX Playbook 整段，且均声明「项目优先、按需、先读 ddd-strategic」。UI 原判据（tokens.css/ux-playbook.md 单一来源、按栈落地表、红线、ui-tokens-check、templates/ui 指针）在 `uiux-design.md` 完整保留且无重复冲突。
- **AC2**：Given 模板，When 查看，Then `.agents/templates/domain/glossary.md.example`（术语/定义/所属上下文/易混/禁用别名）、`context-map.yaml.example`（contexts owns/publishes/consumes/forbidden_dependencies/ACL）可解析且标注示例；`.agents/templates/README.md` 有索引与按需复制指针（不自动生成）；`.agents/templates/task/prd.md.example` 有可选「领域语言与不变量（按需）」节且未破坏既有模板结构与测试断言。

### 异常/边界

- **AC3**：Given 可达性与边界，When 检查，Then `nao-fleet-workflow/SKILL.md`、`checklists/architecture-designer.md`、`checklists/qa.md`、`checklists/rd-be.md`、`checklists/rd-fe.md`、`skills/README.md` 有 DDD 触发/指针/QA 验证要点（术语漂移/不变量测试/跨上下文越界）；明确「PM 触发、按需、无新 gate/config/workflow/脚本/CLI」；`.agents/prompts/**` 零改动（无角色卡 version bump）；`.agents/roles.yaml`、`workflows.yaml`、`scripts/`、`bin/`、`package.json`、`product.md` 零改动。
- **AC4**：Given 文档站，When 查看，Then `skills.md` 按需规程数 17→18、DDD 三份描述与实况一致；新增 `content/advanced/ddd.md`（何时用/不启用、角色搭配、项目与任务产物、模板复制命令、触发与验证、非默认门禁/不编造领域模型）并加入 `.vitepress/config.mts` 导航；用户视角无内部术语堆砌；`docs build` 与 `check:links` rc=0；`user-view-check` rc=0（文件数按实际）。

### 负向闭环

- **AC5**：Given 测试，When 运行，Then 静态断言覆盖 AC1–AC4（技能/模板/指针/文档/无强栈/无角色卡改动/UI 归位；优先加在既有静态 case，不新增 case 编号则总例数 87）；写死的 files/文档计数同步（以实际 files/links 数为准且源一致）；`--case 61`、`--case 06`（及触及 case）PASS、`check` rc=0、`check:agents` rc=0、files/functions 计数报告精确；不做全量（留后续发版/需要时 QA）。

### 一致性

- **AC6**：Given 分支 diff，When 核对，Then 改动面仅：`.agents/skills/ddd-strategic.md`、`backend-ddd-details.md`、`frontend-ddd-details.md`、`uiux-design.md`、`templates/domain/*`、`templates/README.md`、`templates/task/prd.md.example`、相关 checklists、`skills/nao-fleet-workflow/SKILL.md`、`skills/README.md`、文档站 content/skills.md + advanced/ddd.md + config.mts、tests/t4/cases/（计数/断言同步）、任务目录台账；无越界文件。

## 八、上线闭环

- **发布节奏**：不发布（本单只合并机制改动；后续按用户节奏随版本发布）。
- **回滚**：未合并直接关 PR；已合并 revert。
- **台账/索引**：task-idx 本任务行 + 归档行随 PR；product.md 留后续 release 任务。

## 九、变更治理

- **谁定**：PM（用户已确认方案）；技能/模板内容由 rd-infra 按 PRD 落地，QA 独立验收；如需调整 DDD 战略流程范围先报 PM。
- **怎么改**：后续新增 gate/CLI/配置须按机制沉淀四规则另立任务（本单不做）。
- **ADR**：不需要 —— 机制/文档/模板按需落地，无结构性架构选型（方案已在用户会话确认）。
