# 产品基线 · nao-fleet

- 状态：已确认 · 更新：2026-12-27 · Owner：PM

## 一句话定位

给你的 pi 配一支 AI 开发小队：一个仓库 = 一支舰队（7 个常驻角色会话，PM 接需求、派活、验收），机制单一事实在 npm 包内；目标是让多角色 AI 开发在真实仓库里可调度、可核验、可追溯地交付。

## 问题与目标用户

- 目标用户：使用 pi（≥1.4.0，配合 herdr）的个人开发者与小团队，在自己的项目仓里做需求交付。
- 核心问题：单个 coding agent 在长链路、要验收的真实交付里不可靠——缺角色分工与独立验收、过程易跳步 / 漏证据、交接靠人盯，结果不敢直接用。
- 我们解决的：用常驻多角色 + 固定流程纪律（回执 / 门禁 / 验收 / 归档 / 发布核验）让 AI 开发小队可调度、可核验、可追溯地交付。
- 非目标用户：Claude Code / Codex / Cursor 等非 pi 宿主用户（当前显式不支持）。
- 来源：`README.md`「这是什么」「前置环境」· `AGENTS.md`。

## 目标与成功指标

- 交付可追溯：需求 → Issue → 分支 → PR → 验收 → squash 合并 → 发布全链路留痕（`docs/INSTALL.md`、`.agents/skills/github-flow.md`）。
- 质量门禁：`check` rc=0 才开工；QA 是唯一测试执行者；全量 `test:t4:full` 发布前通过。
- 成本可观测：`usage <任务号>`（成本 / 告警 / 历史）+ `workbench release verify` 核验发布。
- 量化目标：暂不设硬性量化指标（以定性门禁为主：check / 全量测试 / 发布核验）。

## 范围与非目标

- 范围内：角色卡与协作协议、workflow（feat / fix / iteration / docs / chore / refactor 及 overlay 自定义）、随包技能与按需规程、任务运行层（台账 / worktree / deps / memory / brief）、PM 工作台命令（acceptance / stale / release / draft）、用量统计、文档站与校验、herdr 终端会话管理。
- 非目标：非 pi 宿主适配（需另行立项）；生产部署 / 灰度 / 监控 / 回滚执行；替用户执行 `npm publish` / 打 tag / 合并 PR；舰队与仓彻底解耦（一仓一舰队保持，2026-12-25 决定）；多机 / 团队共享（9C，暂不立项）；Pi Durable 应用化与记忆系统 MCP 不在本仓关注。

## 产品约束与红线

- 仅支持 pi ≥1.4.0，终端后端仅 herdr（TUI 默认 / desktop app）。
- 测试执行只归 QA；全量测试放批次收尾 / 发版前。
- PM 不改源码 / 测试 / 构建配置；PM 不亲自合并 PR、不 push main；合并由 RD 执行。
- 不可逆动作用户闸门：`npm publish` 永远由用户执行；破坏性变更 / 删功能须用户拍板。
- 仓库零敏感值（token / 私钥 / 绝对家目录路径）；脚本 / 安装器幂等。
- 用户侧视角原则（D3 追加决策 2026-12-25）：所有功能 / 文档 / 命令按下游用户自己仓里的环境过一遍，不只从本仓视角。
- 一仓一舰队（`README.md`）；联动仓配置在 `.nao-fleet/collaborations.yaml`（旧 `.agents/fleet.yaml` 兼容期）。

## 现状能力

- 7 个常驻角色（pm / arch-designer / uiux-designer / rd-fe / rd-be / qa / rd-infra）经 `nao-fleet.sh` + herdr 管理；intercom 消息 / 回执 / 回执闸门。
- 协作协议：返工循环（QA 不放行 → RD 修复 → QA 复验）与阻塞升级（worker → PM → 用户）模板（comm-templates，四类）+ 缺陷台账模板（templates/task/defects.md.example）；规程 / 检查表 / 文档站一致。机制反馈外循环：下游发现 → `workbench draft feedback [<任务号>]` 只读草稿（对齐 mechanism Issue 模板；去重/用户确认/提交示例提示；自动机制版本/OS/源仓/任务上下文）→ 用户确认 → 源仓 PM 提交 → 源仓 triage（`mechanism` 标签；不自动跨仓提 Issue / 不自动改自身）；源仓配置 `feedback.source_repo`（默认 `Nathan3303/nao-fleet`，owner/repo 格式校验）。
- 任务运行层：`.nao-fleet/` 台账（`task-idx.md` 顶部 PM 接续快照区 + 三段索引、`task-archive.md`）+ 任务目录、worktree、`tasks brief/ready/blocked/memory/land`、deps；`tasks ready|blocked --json` 输出 schema:1 单对象（items 含 workflow/blocking；默认文本不变；非法参数 rc=2）；`tasks brief` 按任务目录 `workflow.txt` 判定启动期产物（`feat`/`refactor` 要 kickoff+prd，`docs`/`chore` 只要 kickoff，`iteration` 要 notes+research；未声明/未知类型维持旧口径）；`tasks brief` 末尾增『模板与门禁』段（工作流/必交产物/门禁/模板指针；未声明旧口径）；六类 workflow 产物模板（qa-verify / fix-note / repro 等，qa-verify 含 canonical 门禁行）。任务层文本解析兼容 LF/CRLF（只读忽略行尾 CR，不改写磁盘文件；覆盖 task-idx/task-archive/workflow.txt/deps.md 与 workbench/check/ensure 读取入口）。
- Taste 决策习惯记忆（T734）：`.nao-fleet/taste/_shared.md`（PM）+ `<role>.md`（角色 id）模板与条目格式（`- [用户|PM] YYYY-MM-DD：<偏好>（证据：…）`，`## 生效` / `## 候选`，一文档一写者）；`tasks brief <T> [--role <角色>]` 与 `ensure` 系统提示末尾注入生效条目（shared 前 role 后，文件顺序；上限 shared 10 / role 5，超出标省略；候选/畸形跳过；无 taste 零新增输出）；`check` warn-only lint（文件名/字段/真实日期/证据/240 字节/配额/重复正文，不改 rc 不计 warn，`-v` 明细）；按需规程 `$NAO_SKILLS/.agents/skills/taste-memory.md`。
- 文档站整体审计优化（T751）：模型推荐页明确「包内默认组合 = 推荐组合」及推荐理由、修正过期台账/任务路径、补齐 DDD 按需与显式触发技能的用户向 FAQ/术语/技能页说明。
- 视觉验收闭环 v1（D8 / T753–T755）：`design-loop` S4 截图自检（≤3 轮、截图矩阵：屏幕×状态×视口×主题）、S5 独立无上下文视觉评审（rubric：硬阻断/质量维度/PASS-REJECT）；`test-design`/`qa` 允许无头截图证据，像素/token diff 仅作基线参考不作审美唯一裁判，无浏览器按 BR4 降级标「未验证实际视觉 / 未核」；`uiux-design` compact design plan / Design Baseline；四检查表（uiux-designer/rd-fe/qa/pm）；`@.agents/templates/task/visual-evidence.md.example` 与 `qa-verify.md.example` 视觉证据块；QA 硬检查/PM 证据门/用户验收清单与异步抽检；QA 卡 v23 已对齐（updated 2027-01-01）；零新增 CLI/脚本/依赖；UIUX 默认模型保持 `qwen3.8-flash`，v2 工具化/模型 A/B 后置；文档站指南 `/advanced/visual-acceptance` 及导航/FAQ/术语/skills 同步。
- DDD 按需融入 v1（T745–T747）：新增 `@.agents/skills/ddd-strategic.md` 战略规程（触发 / 不启用判据、领域故事、术语表与上下文地图、聚合与不变量、人工确认、角色搭配与反模式；零新增 gate / config / workflow / 脚本 / CLI）；`backend-ddd-details.md` / `frontend-ddd-details.md` 瘦身为栈无关原则 + 落地判据 + 反模式；UI Tokens / UX Playbook 判据归位 `@.agents/skills/uiux-design.md`；模板 `@.agents/templates/domain/{glossary.md.example,context-map.yaml.example}` + PRD 可选「领域语言与不变量（按需）」节；可达指针 workflow skill / arch / qa / rd-be / rd-fe 检查表 / skills README；不自动生成 `.nao-fleet/domain/`；文档站 `/advanced/ddd` + skills 20 份；角色卡旧引用同步与分级措辞收口（rd-be v21 / rd-fe v22）。
- Workflow 内置六类：`feat` / `fix` / `iteration` / `docs` / `chore` / `refactor`（overlay 可覆盖 / 新增）；任务目录 `workflow.txt` 可选声明类型；`workbench acceptance` 输出「workflow 契约」节（artifacts ✅/❌、gates 逐项状态、缺产物计数）；`workbench acceptance D<n>` 按 iteration 契约核对 D 型讨论（notes/research 与三条 gates）；`tasks workflow --validate` 校验 overlay/内置契约（结构错 rc=1、未知 gate warn-only、重复 artifact/gate 报错；已知 gate 词表与 acceptance 同源；artifacts 允许自定义文件名），`check` 对未知 gate 给 warn-only 提示（不计 warn/不改 rc）。
- PM 工作台（只读）：`workbench acceptance <任务号> [--json]`（schema:1 单个合法 JSON：task / workflow / artifacts / gates / QA 门禁 / AC / usage / draft；增验收证据绑定提交 `qa_evidence` 六态：一致/过期仅文档/过期代码需复验/不可比/未记录/未核，`--json` 同步，schema 仍 1）；`stale` 与 `stale --all`（读 `.nao-fleet/collaborations.yaml` 联动仓清单、逐仓只读聚合本地 stale；增扫 open D 讨论缺 notes/research 或 iteration 三 gate 未核、「发布说明待核验且本地 tag 已存在」候选修补项，以及「待验收缺 `qa-verify.md`」候选修补项）；`draft issue|kickoff|dispatch`、`draft release-notes <任务号> <版本号>`、`draft acceptance-comment <任务号>`（只读验收评论草稿）与 `draft feedback [<任务号>]`（只读机制反馈草稿）只读草稿（只输出到 stdout）；`release prep <任务号>` 增『notes 用户正文核对』（内部痕迹列行号 ⚠️，不阻断）与 `release verify <版本号>`（按 `.nao-fleet/config.yaml` 的 `release.kind`：`auto|npm|tag|none|custom`）；`acceptance` gates 优先读 QA 报告 canonical『门禁结果』行（缺项/旧写法兼容），`--json` 增 `gates_evidence`；gh 离线降级标「未核」，不写文件、不发评论、不合并、不 publish；文档站 `/reference/workbench` 参考页覆盖五模式用法、退出码、状态标记与 `acceptance --json` 字段表。
- `check` 增接续快照 warn-only 探针：有在办任务但 `task-idx.md` 顶部「PM 接续快照」区缺/空/占位时提示，不计 warn、不改 rc。
- D 型讨论：`.nao-fleet/discussions/D<n>-<slug>/`（`notes.md` / `research.md` 模板，索引在 `task-idx.md` Discussions 段）；`workbench acceptance D<n>` 只读核对 iteration artifacts 与 gates。
- Onboarding 首次接手路径：init → check → product-brief（产 `.nao-fleet/product.md`）→ 首任务（`README.md`「第一次跑起来」/ 文档站）。
- 显式触发按需技能（T749，D7 推进）：`in-your-own-words.md`（PM 仅用户显式要求复述 / 确认理解或明确告知需要复述时读；不自动、不设门禁；确认前不进入实现 / 派单 / PRD）；`show-me-your-work.md`（全角色方案 A 只读汇报层；显式触发不自动；默认范围=最后一条用户消息 / 确认后变更，可任务 / 时间窗 / 只报阻塞覆盖，无锚点标全量；worker 5–12 行、PM 60–80 行；PM 只读持久证据 / 日志汇总；v1 不做 PM 经 intercom 向 worker 发请求；无 TSV / 运行时 / CLI / 持久 cursor；来源 cursor/plugins · pstack · poteto（Lauren Tan）· MIT）；PM 卡 v58 指针 + role-kernel 全角色指针；文档站 `/skills` 20 份。
- 随包技能 15 个（自有 8 + 通用 7，含 PM 专属 `nao-fleet-product-brief`）；按需读规程 20 份。
- 用量：`usage <任务号>`（预算告警 `NAO_USAGE_WARN_COST`、`--since/--until`、`--json`、`--write` 落盘 `token-usage.json`、`--history` 跨任务汇总）。
- 文档站 `/skills` 页、`/reference/workbench` 参考页、`/reference/model-recommendations`（角色与模型推荐搭配页）+ `user-view-check` 用户视角校验；CI 已接入。
- 测试：t4 全量并行执行池（约 15 分钟，87 例，含 97 CRLF 任务层、98 Taste 记忆）；`check` / `check:agents`；`tests/t4/run.sh` 具可执行位；E2-1 文档版本扫描面排除任务/讨论证据（与任务级 QA 证据同口径）。
- 角色卡与机制内核：`.agents/common/role-kernel.md` 全角色共用协作内核（上下文优先级 / Taste 用法 / 对话与派单双模式 / 输入输出与升级信封 / 信任边界与降级），7 卡以常驻指针接入；栈解耦（rd-fe / rd-be / arch 的技能与默认分层只作参考，项目现有技术栈、架构与约定优先）；每卡补「常见反模式」并瘦身（行数 pm143 / arch97 / uiux80 / rd-fe94 / rd-be87 / qa86 / rd-infra71；card version pm58 / arch19 / qa23 / rd-fe22 / rd-be21 / uiux11 / rd-infra13，updated 2026-12-30（pm / rd-be / rd-fe 2026-12-31；qa 2027-01-01））；机制沉淀与复盘（结构修复阶梯 / 复盘 Accepted·Rejected·Backlog / 批准前不改已有载体）；验证与评审（真实产物证据、先红后绿、可验证小单元、refactor 契约固定与等价证明、blast radius、interrogate 对抗式复核）；上下文预算、先减后加、降低读者负载、no-prose 轻量法（只读审计 T741 快照：139 文件 / 1,389,288 字节；agent-facing md+example 94 / 527,742 字节）。
- 默认角色模型（包内下发）：`.agents/roles.yaml` 默认为 `qa`=`deepseek-v4.1-flash`、`rd-fe`=`glm-5.3-flash`、`uiux-designer`=`qwen3.8-flash`（其余 4 角色继承 pi 默认；优先级 `--role-model` > `-m` > `config.yaml` 的 `roles.models` > `roles.yaml` 默认 > pi 默认；下游 provider 无该模型 id 时用项目配置 / CLI 覆盖）；文档站 `/reference/model-recommendations`、`advanced/fleet-config`、FAQ、README、INSTALL 同步。
- 已发布 npm 版本：0.69.0（以发版说明与 npm 为准）。

## 方向与优先级

- 产品重心（主线，2026-12-27 用户定调）：把「多角色协作纪律 + 可核验收闭环」做扎实——角色职责 / 协作协议 / 回执交接、workflow 与产物契约、门禁与验收证据、归档与发布可核、任务运行层台账，以及「机制沉淀与自迭代闭环」——把任务中验证有效的做法按最小载体沉淀为模板 / 规程 / 技能 / 门禁，让机制随使用演进。每次迭代默认服务主线。
- 机制沉淀四规则（2026-12-27 定调）：① 真实证据门槛（至少 1 个真实失败案例或 2–3 次重复做法，缺则只记观察项）；② 最小载体顺序（模板 / 产物 → 清单 / 协议 → 按需规程 / SKILL → 角色卡 → 门禁 / 工具；不习惯性新增 skill）；③ 单一事实 + 可达性（规则只写一处，且被角色卡 / workflow / brief / check / 测试引用；不写孤立文档）；④ 定期退役 / 合并（过期或低效规程 / 条款删并，不膨胀）。
- 自迭代双循环：内循环（任务收尾观察项 / QA DEF / worker 发现 → 判断是否机制问题 → 按最小载体沉淀 + 补门禁 / 回归 → 发版）；外循环（下游仓按 mechanism Issue 模板反馈 → 经用户确认、源仓 PM 提交；不自动跨仓 / 不自动改自身）。
- 机制沉淀规程：见 $NAO_SKILLS/.agents/skills/mechanism-evolution.md（每个任务收尾 / 批次复盘按该规程自检）。
- 衍生功能边界：允许围绕主线降低摩擦 / 防漏检 / 让结果可核的衍生能力（PM 只读工作台 acceptance/stale/draft/release、参考页与文档站、状态 JSON、发布核验回填等），但必须能指回主线哪一环；不无边界新增 PM 子命令，不引入非目标能力。
- 迭代偏离自检（立项三问）：① 对应核心问题的哪个痛点？② 下游用户仓里哪类角色受益（PM / 交付角色 / 维护者）？③ 属于主线还是主线衍生（衍生须说明替代哪块手工或不放心环节）？三问答不上来不做或先立 D 型讨论。
- 近期优先：协议 / 工作流 / 角色协作与验收闭环优先；workbench 只做减负与可核（有新需求先看现有命令能否覆盖）；product.md 现状能力与发布回填作为固定收尾。
- 已落地方向：PM 工作台自动化（D3：A 验收汇总 + B 生命周期巡检 + C 通用发布助手）；流程闭环（Closes 自动关单、归档前移）；协作扩展（collaborations.yaml + PM 自然语言写入）；D3 选项 D（draft 草稿命令）已于 T703 落地。
- 下一步方向：持续按需迭代——主线（协议 / 工作流 / 角色协作 / 机制沉淀与自迭代）优先，workbench 只做减负与可核。
- 9B（跨仓总览）/ 9C（多机团队共享）：暂不立项（一仓一舰队保持；跨仓只读提醒已由 `workbench stale --all` 覆盖）。

## 待决问题

- 无（暂无待决问题；新方向按 nao-fleet-product-brief 更新流程补充）。

## 事实源与指针

- `AGENTS.md` · `README.md` · `docs/INSTALL.md` · `docs/ARCHITECTURE.md`
- `.agents/roles.yaml` · `.agents/workflows.yaml` · `.agents/skills/` · `.agents/checklists/` · `.agents/templates/domain/` · `.agents/templates/task/visual-evidence.md.example`
- `.nao-fleet/task-idx.md` · `.nao-fleet/task-archive.md` · `.nao-fleet/discussions/D3-pm-workbench/notes.md` · `.nao-fleet/discussions/D5-pstack-skills/notes.md` · `.nao-fleet/discussions/D6-pi-compaction/notes.md` · `.nao-fleet/discussions/D7-pstack-followup-skills/notes.md` · `.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md`
- 文档站：`apps/document/content/`（`/skills`、`/reference/workbench`、`/reference/model-recommendations`、`/advanced/ddd`、`/advanced/visual-acceptance`、`advanced/taste.md`、`advanced/fleet-config.md`、`advanced/multi-project.md`）
- 发版说明：`.nao-fleet/tasks/T756-release-v0.69.0/release-notes-v0.69.0.md`（历史：`.nao-fleet/tasks/T750-release-v0.68.0/release-notes-v0.68.0.md`、`.nao-fleet/tasks/T743-release-v0.67.0/release-notes-v0.67.0.md`、`.nao-fleet/tasks/T735-release-v0.66.0/release-notes-v0.66.0.md`、`.nao-fleet/tasks/T732-release-v0.65.1/release-notes-v0.65.1.md`、`.nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md`、`.nao-fleet/tasks/T727-release-v0.64.0/release-notes-v0.64.0.md`、`.nao-fleet/tasks/T724-release-v0.63.0/release-notes-v0.63.0.md`、`.nao-fleet/tasks/T717-release-v0.62.0/release-notes-v0.62.0.md`、`.nao-fleet/tasks/T714-release-v0.61.0/release-notes-v0.61.0.md`、`.nao-fleet/tasks/T711-release-v0.60.0/release-notes-v0.60.0.md`）

## 变更记录

- 2026-12-26 · 首次创建（nao-fleet-product-brief 首次落地，本仓基线） · 确认人：用户确认（2026-12-26）
- 2026-12-26 · 量化目标暂不设硬性指标；9B/9C 暂不立项；Pi Durable / 记忆系统 MCP 不在本仓关注（列入非目标）；下一步方向为持续协议/工作流迭代；待决问题清空 · 确认人：用户确认（2026-12-26）
- 2026-12-26 · 现状能力补 T703–T709（workbench draft/--json/stale --all、发布助手、workflow 六类与契约、D 验收、Onboarding） · 确认人：用户确认（2026-12-26）
- 2026-12-27 · 现状能力补 T710–T713（workbench 参考页、stale 扫 open D 与发布说明待核验、check 快照提醒）；已发布版本同步 0.60.0（v0.61.0 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-27）
- 2026-12-27 · v0.61.0 发布核验回填（已发布 npm 版本 0.60.0 → 0.61.0；发版说明状态已核验） · 确认人：用户确认（2026-12-27）
- 2026-12-27 · 现状能力补 T715–T716（验收证据绑定 commit、发版说明草稿、ready/blocked --json、stale 待验收缺 QA 报告）；已发布版本同步 0.61.0（v0.62.0 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-27）
- 2026-12-27 · v0.62.0 发布核验回填（已发布 npm 版本 0.61.0 → 0.62.0；发版说明状态已核验） · 确认人：用户确认（2026-12-27）
- 2026-12-27 · 明确产品重心与迭代偏离口径（核心问题 / 主线 / 衍生边界 / 立项三问） · 确认人：用户确认（2026-12-27）
- 2026-12-27 · 主线补「机制沉淀与自迭代闭环」（机制沉淀四规则 / 自迭代双循环 / 机制沉淀规程指针） · 确认人：用户确认（2026-12-27）
- 2026-12-27 · 现状能力补 T718/T721/T722/T723（notes 正文核对、draft acceptance-comment、门禁标准行与 gates_evidence、workflow 模板与 brief 模板段、模型推荐页）；已发布版本同步 0.62.0（v0.63.0 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-27）
- 2026-12-27 · v0.63.0 发布核验回填（已发布 npm 版本 0.62.0 → 0.63.0；发版说明状态已核验） · 确认人：用户确认（2026-12-27）
- 2026-12-28 · 现状能力补 T725/T726（返工循环与阻塞升级协议、缺陷台账模板；workflow 契约校验与 tasks workflow --validate）；已发布版本同步 0.63.0（v0.64.0 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-28）
- 2026-12-28 · v0.64.0 发布核验回填（已发布 npm 版本 0.63.0 → 0.64.0；发版说明状态已核验） · 确认人：用户确认（2026-12-28）
- 2026-12-28 · 现状能力补 T728/T729（机制反馈闭环 draft feedback / feedback.source_repo / 外循环 triage；文档模型口径统一、tests/t4/run.sh 执行位与 E2-1 证据豁免）；已发布版本同步 0.64.0（v0.65.0 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-28）
- 2026-12-28 · v0.65.0 发布核验回填（已发布 npm 版本 0.64.0 → 0.65.0；发版说明状态已核验） · 确认人：用户确认（2026-12-28）
- 2026-12-28 · 修复 T731 CRLF 任务层解析兼容（新增用例 97，用例 86）；已发布版本同步 0.65.0（v0.65.1 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-28）
- 2026-12-28 · v0.65.1 发布核验回填（已发布 npm 版本 0.65.0 → 0.65.1；发版说明状态已核验） · 确认人：用户确认（2026-12-28）
- 2026-12-29 · 现状能力补 T734 Taste 决策习惯记忆（taste 文件/模板、brief/ensure 注入、check warn-only lint、taste-memory 规程 16→17、用例 86→87）；已发布 npm 版本保持 0.65.1 · 确认人：用户确认（2026-12-29）
- 2026-12-29 · 新增 Taste 决策习惯记忆（文件/注入/check lint/规程 17 份/用例 87）；D4 升决定并落地 7 决策；已发布版本同步 0.65.1（v0.66.0 核验后回填）；事实源指针更新 · 确认人：用户确认（2026-12-29）
- 2026-12-29 · v0.66.0 发布核验回填（已发布 npm 版本 0.65.1 → 0.66.0；发版说明状态已核验） · 确认人：用户确认（2026-12-29）
- 2026-12-30 · 现状能力补 T736–T742（角色卡公共内核/栈解耦/反模式；机制沉淀与复盘；验证与评审证据；上下文与减法/no-prose 只读审计；包内默认角色模型下发与文档站同步）；已发布版本同步 0.66.0（v0.67.0 核验后回填）；事实源指针更新（含 D5/D6） · 确认人：用户确认（2026-12-30）
- 2026-12-31 · v0.67.0 发布核验回填（已发布 npm 版本 0.66.0 → 0.67.0；发版说明状态已核验） · 确认人：用户确认（2026-12-31）
- 2026-12-31 · 现状能力补 T745–T747（DDD 按需融入 v1；角色卡引用同步与分级措辞收口 rd-be v21 / rd-fe v22；product 事实刷新）；已发布 npm 版本保持 0.67.0 · 确认人：用户确认（2026-12-31）
- 2026-12-31 · 现状能力补 T749（D7 推进：显式触发按需技能 in-your-own-words / show-me-your-work；PM 卡 v58 + role-kernel 指针；文档站 /skills 20 份）；角色卡行数/版本事实同步；已发布 npm 版本保持 0.67.0 · 确认人：用户确认（2026-12-31）
- 2026-12-31 · 现状能力补 T748（D7 讨论记录：pstack 后续技能显式复述与汇报类）与发布准备 v0.68.0（DDD 按需融入 v1；显式触发技能 in-your-own-words / show-me-your-work；角色卡 pm v58 / rd-be v21 / rd-fe v22）；已发布 npm 版本同步 0.67.0（v0.68.0 核验后回填）；事实源指针更新（含 D7） · 确认人：用户确认（2026-12-31）
- 2026-12-31 · v0.68.0 发布核验回填（已发布 npm 版本 0.67.0 → 0.68.0；发版说明状态已核验） · 确认人：用户确认（2026-12-31）
- 2027-01-01 · 现状能力补 T755（QA 卡视觉验收旧禁令措辞同步；qa v22→v23；updated 2027-01-01）；已发布 npm 版本保持 0.68.0 · 确认人：用户确认（2027-01-01）
- 2027-01-01 · 现状能力补 T751（文档站审计优化）与 T752–T755（D8 记录；视觉验收闭环 v1：截图证据/自检≤3轮/rubric/检查表/模板/文档站指南/QA 卡 v23）；已发布版本同步 0.68.0（v0.69.0 核验后回填）；事实源指针更新（含 D8 与 /advanced/visual-acceptance） · 确认人：用户确认（2027-01-01）
- 2027-01-01 · v0.69.0 发布核验回填（已发布 npm 版本 0.68.0 → 0.69.0；发版说明状态已核验） · 确认人：用户确认（2027-01-01）
