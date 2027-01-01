---
title: 随包技能一览
description: 机制包自带的 15 个随包技能、20 份按需读规程，以及通用技能的来源与许可。
---

# 随包技能一览

机制包里带两类会随包分发的内容：**随包技能**（目录式 `SKILL.md`，登记在 `package.json` 的 `pi.skills` 里，由模型按 `description` 自动发现）与**按需读规程**（扁平 `.md`，由角色卡里的指针在需要时读取）。本页先列全部 15 个随包技能，再列 20 份按需读规程，最后说明和宿主插件的区别。

这些随包内容都在 npm 机制包内，**不在你的项目仓里**：会话里 `$NAO_SKILLS` 指向机制包根目录，下面列出的路径都相对包根；你在项目仓里只有可选的 `.agents/skills/`（自己写的技能），没有这些机制文件。来源与许可的唯一事实源是包内的 `$NAO_SKILLS/.agents/skills/README.md` 与各技能目录的 `LICENSE.txt` / `SKILL.md` frontmatter。通用技能逐条标出来源；若某个通用技能缺来源记录，页面写「来源见 `$NAO_SKILLS/.agents/skills/README.md`」，不编造作者或链接。

## 一、随包技能（15 个，pi 自动发现）

这 15 个技能装在机制包里，项目安装时不用往仓库里放文件。它们分两组：**NaoFleet 自有** 8 个，**通用** 7 个（来自上游仓库，逐字保留正文）。

### NaoFleet 自有（8 个）

#### nao-fleet

- 职责：nao 多角色 AI 开发舰队的单一入口，按角色拉起常驻会话、跑机制体检、迁移旧版安装。
- 何时用：在当前项目首次启用或运行 nao 工作流时加载。
- 归属：NaoFleet 自有。

#### nao-fleet-protocol

- 职责：宿主无关的舰队协议入口，只给角色分工、派活 / 回执 / 验收的路由与最小闭环。
- 何时用：需要了解舰队协议，或新成员加入、要把舰队接到其他宿主时加载。
- 归属：NaoFleet 自有。

#### nao-fleet-workflow

- 职责：读取内置与 overlay 工作流，判定 `feat` / `fix` / `iteration` / `docs` / `chore` / `refactor`，核对角色、产物、门禁、交付类型与 `allow_code` 约束。
- 何时用：用户提出新功能、修 bug、方向探索、纯文档、维护发布清账或结构改造，需要选择并执行任务 workflow 时加载。
- 归属：NaoFleet 自有。

#### nao-fleet-task-runtime

- 职责：操作任务运行层：读取任务 brief / memory、检查依赖、创建或清理 worktree、派发任务会话、恢复现场、查看 audit 日志与合并队列。
- 何时用：需要操作任务现场或恢复 / 收尾任务时加载，避免记错命令或破坏任务现场。
- 归属：NaoFleet 自有。

#### nao-fleet-customize

- 职责：把自然语言的自定义需求整理成变更草案，经用户确认后写入 `.nao-fleet/config.yaml` 或 overlay，并运行 `check` 校验。
- 何时用：用户要求新增或修改 NaoFleet 的 workflow、角色、角色覆盖、模板 / 清单 / 技能、项目配置或 hooks 时加载。
- 归属：NaoFleet 自有。

#### nao-fleet-release

- 职责：发版准备、写 release notes、跑发版门禁、创建 tag / GitHub Release 与核验 npm 发布结果。
- 何时用：准备发布 NaoFleet 版本或核验已发布版本时，由 PM / rd-infra 加载；`npm publish` 永远由用户在本地执行。
- 归属：NaoFleet 自有。

#### nao-fleet-product-brief

- 职责：PM 专属；首次接手或用户要求更新产品方向时，先采集仓内事实、缺口向用户提问，经确认后产出/更新 `.nao-fleet/product.md`（固定章节、列表承载、≤120 行、不编造）。
- 何时用：PM 首次接手且无 `.nao-fleet/product.md`，或用户要求更新 / 重定义产品方向与约束时加载。
- 归属：NaoFleet 自有。

#### user-guide-writing

- 职责：为普通用户撰写 Markdown 使用说明与操作文案的写作规范，约束文风、措辞与 Markdown 元素用法，不规定章节结构。
- 何时用：写产品功能说明、上手教程、操作步骤、设置说明或常见问题时加载。
- 归属：NaoFleet 自有。

### 通用（7 个）

这 7 个技能来自上游仓库，正文逐字保留（仅补 frontmatter 的来源 / 许可字段），每个技能目录附上游许可全文 `LICENSE.txt`。

#### architecture

- 职责：创建或评估架构决策记录（ADR），记录技术选型的权衡与后果。
- 何时用：在候选技术之间做取舍、评审系统设计方案或从约束出发设计新组件时加载。
- 归属：通用。
- 作者 / 组织：Anthropic（`anthropics`）。
- 来源：[anthropics/knowledge-work-plugins · engineering/skills/architecture](https://github.com/anthropics/knowledge-work-plugins/tree/main/engineering/skills/architecture)。
- 许可：Apache-2.0（见该技能目录 `LICENSE.txt`）。

#### api-designer

- 职责：REST / GraphQL API 设计、OpenAPI 规范与资源建模、版本策略、分页与错误处理标准。
- 何时用：设计接口契约、编写 OpenAPI 规范或规划 API 架构时加载。
- 归属：通用。
- 作者 / 组织：Jeffallan。
- 来源：[Jeffallan/claude-skills · plugin/skills/api-designer](https://github.com/Jeffallan/claude-skills/tree/main/plugin/skills/api-designer)。
- 许可：MIT（见该技能目录 `LICENSE.txt`）。

#### frontend-design

- 职责：新建或重塑界面时的视觉设计指导，帮助确立有意图的美术方向、字体与版式，避免默认模板感。
- 何时用：构建新 UI 或调整既有界面的视觉方向时加载。
- 归属：通用。
- 作者 / 组织：Anthropic（`anthropics`）。
- 来源：[anthropics/skills · skills/frontend-design](https://github.com/anthropics/skills/tree/main/skills/frontend-design)。
- 许可：Apache-2.0（见该技能目录 `LICENSE.txt`）。

#### brand-guidelines

- 职责：把 Anthropic 官方品牌色与字体应用到需要品牌统一感的产物上。
- 何时用：涉及品牌色、视觉格式或公司设计规范时加载。
- 归属：通用。
- 作者 / 组织：Anthropic（`anthropics`）。
- 来源：[anthropics/skills · skills/brand-guidelines](https://github.com/anthropics/skills/tree/main/skills/brand-guidelines)。
- 许可：Apache-2.0（见该技能目录 `LICENSE.txt`）。

#### doc-coauthoring

- 职责：带用户走一套结构化的文档共创流程，从上下文传递到迭代打磨并校验成稿。
- 何时用：用户要写文档、提案、技术规格或决策文档时加载。
- 归属：通用。
- 作者 / 组织：Anthropic（`anthropics`）。
- 来源：[anthropics/skills · skills/doc-coauthoring](https://github.com/anthropics/skills/tree/main/skills/doc-coauthoring)。
- 许可：Apache-2.0（上游该目录未附 `LICENSE.txt`，采用同仓 `skills/frontend-design/LICENSE.txt` 的 Apache 全文，见该技能目录 `LICENSE.txt`）。

#### grill-me

- 职责：针对计划、决策或想法连续追问，把思路压测到站得住。
- 何时用：用户想压力测试自己的思路，或使用 grill 类触发语时加载。
- 归属：通用。
- 作者 / 组织：Matt Pocock。
- 来源：[mattpocock/skills · skills/productivity/grilling](https://github.com/mattpocock/skills/tree/main/skills/productivity/grilling)。
- 许可：MIT（见该技能目录 `LICENSE.txt`）。

#### webapp-testing

- 职责：用 Playwright 与本地 Web 应用交互和测试，支持验证前端功能、调试 UI 行为、截图与查看浏览器日志。
- 何时用：需要验证本地 Web 应用功能或排查前端行为时加载。
- 归属：通用。
- 作者 / 组织：Anthropic（`anthropics`）。
- 来源：[anthropics/skills · skills/webapp-testing](https://github.com/anthropics/skills/tree/main/skills/webapp-testing)。
- 许可：Apache-2.0（见该技能目录 `LICENSE.txt`）。

## 二、按需读规程（20 份扁平文档）

下面 20 份是放在机制包内 `$NAO_SKILLS/.agents/skills/` 下的**扁平 `.md` 参考文档**（**不在你的项目仓里**）：它们**不进模型自动发现**，也**不是 skill 包**（不在 `pi.skills` 清单里）。角色卡在需要时按包内路径 `$NAO_SKILLS/.agents/skills/<文件名>.md` 读取，平常不占用会话上下文。

### 显式触发技能怎么用

其中 `in-your-own-words` 与 `show-me-your-work` 是显式触发技能：默认不自动调用，也不设门禁；只有你用自然语言（如「复述一下」「汇报一下」「查进展」）或直接说出技能名时才用。`in-your-own-words` 由 PM 用自己的话复述目标、约束和不确定点，请你确认后再继续；`show-me-your-work` 只读汇报关键决策、证据与阻塞，不新写记录，v1 不通过 intercom 主动向在线角色发汇报请求。这两份改写自 pstack（作者 poteto / Lauren Tan，MIT License），非逐字复制。

| 文件 | 给谁 / 何时读 | 讲什么 |
| :--- | :--- | :--- |
| `$NAO_SKILLS/.agents/skills/pm-operations.md` | PM · 调度与运营操作时 | PM 运行手册：调度细则、开工确认卡、会话生命周期、`AGENTS.md` 治理、交付归档 |
| `$NAO_SKILLS/.agents/skills/pm-routing.md` | PM · 派发前与调研前 | 角色路由口诀、技术调研边界 |
| `$NAO_SKILLS/.agents/skills/pm-to-spec.md` | PM · 需求已成熟时 | 直出 PRD、优先级打分与缺口检查 |
| `$NAO_SKILLS/.agents/skills/github-flow.md` | PM / RD / QA · 受理、起分支、开 PR、合并、发布时 | 需求 / 缺陷双通道落地流水线 |
| `$NAO_SKILLS/.agents/skills/research.md` | 需要外部既有做法时 | 外部调研协议：产品形态可查，技术选型归架构师 |
| `$NAO_SKILLS/.agents/skills/task-completion.md` | 各角色 · 任务收尾前 | DoD 四类、维护型判据、遗留项三出口、分级复盘 |
| `$NAO_SKILLS/.agents/skills/design-loop.md` | 设计类需求开工前与交付前 | 设计循环：路由、灰模先行、参考到概念、截图自检（≤3 轮）、外视评审、视觉验收（见[视觉验收与视觉证据](/advanced/visual-acceptance)） |
| `$NAO_SKILLS/.agents/skills/uiux-design.md` | 设计类需求开工前与交付前 | UI/UX 设计报告骨架、compact design plan 与设计基线、降级阶梯、可用性与无障碍基线、Design Tokens 与 UX Playbook 落地 |
| `$NAO_SKILLS/.agents/skills/test-design.md` | QA / RD · 设计与评审用例时 | 用例设计方法、缺陷管理、性能安全、DDD 分层对齐 |
| `$NAO_SKILLS/.agents/skills/codegraph.md` | 读码定位前 | CodeGraph 三段阶梯：原生入口、CLI、`grep` + 行段 |
| `$NAO_SKILLS/.agents/skills/commit.md` | 执行 `git commit` 前 | Git 提交规范、分支与提交前检查 |
| `$NAO_SKILLS/.agents/skills/parallel-dev.md` | 多任务并行时 | 并行开发与 worktree 纪律 |
| `$NAO_SKILLS/.agents/skills/arch-patterns.md` | 架构选型前 | 架构模式对照与 ADR 模板 |
| `$NAO_SKILLS/.agents/skills/ddd-strategic.md` | PM / 架构师 / QA · 领域复杂、多上下文或项目已启用 DDD 时 | DDD 战略规程：触发与不启用判据、领域故事、术语表与上下文地图、聚合与不变量、人工确认、角色搭配与反模式 |
| `$NAO_SKILLS/.agents/skills/frontend-ddd-details.md` | 项目已采用 DDD 或战略确认需要时（前端） | 前端 DDD 栈无关原则、落地判据与反模式（按需） |
| `$NAO_SKILLS/.agents/skills/backend-ddd-details.md` | 项目已采用 DDD 或战略确认需要时（后端） | 后端 DDD 栈无关原则、落地判据与反模式（按需） |
| `$NAO_SKILLS/.agents/skills/in-your-own-words.md` | PM · 用户显式要求复述 / 确认理解时 | 用自己的话复述目标 / 问题 / 约束 / 不确定点并请用户确认；不自动调用、不设门禁 |
| `$NAO_SKILLS/.agents/skills/show-me-your-work.md` | 全角色 · 用户显式要求汇报 / 查进展时 | 只读汇报关键决策 / 证据 / 阻塞：默认上次用户消息 / 确认后范围，worker 5–12 行 / PM 60–80 行，v1 不 TSV、不主动向 worker 发请求 |
| `$NAO_SKILLS/.agents/skills/mechanism-evolution.md` | 各角色 · 任务收尾 / 批次复盘时 | 机制沉淀与自迭代：触发来源、证据门槛、最小载体、可达性、退役合并、外循环边界；反复纠正 → 结构修复阶梯与复盘提炼 |
| `$NAO_SKILLS/.agents/skills/taste-memory.md` | PM / 各角色 · 维护 taste、收尾提炼候选时 | Taste 决策习惯记忆：文件格式、来源双轨、候选转正、注入配额、优先级红线、防滥用与退役 |

## 三、宿主插件 ≠ 随包技能

pi 宿主的 5 个插件（`intercom`、`ask-me`、`subagents`、`web-access`、`codegraph`）是**宿主用来补齐能力的包**，不是 NaoFleet 随包技能，也不在本页的 15 个技能清单里。它们的作用、安装与挑选方法见 [pi 插件（宿主准备）](/plugins)。
