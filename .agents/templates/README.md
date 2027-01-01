# 模板目录索引

本目录给 PM / RD 复制用的骨架。**复制到目标位置后按任务改写，不要直接引用本目录路径**（除标注「说明」的文件）。

分类 = 模板产物的**落点**：`project/` 落到仓库级位置，`task/` 落到任务目录，`ui/` 落到项目的前端资产。

## project/（仓库级）

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `AGENTS.md.example` | 项目上下文骨架（含「nao 舰队接入」区块） | `init` 生成 AGENTS.md 时 |
| `product.md.example` | 产品基线骨架（固定 10 章节、列表承载、≤120 行） | 首次接手 / 更新 `.nao-fleet/product.md` 时 |
| `tasks-state.md.example` | 台账骨架（接续快照 / 队列 / 批次索引） | 新仓首次建立台账时 |
| `github/pull_request_template.md.example` | PR 模板（含「调用点清单」字段） | 新仓接 github-flow 时 |
| `github/issue_template_{bug,feature}.md.example` | Issue 模板（输入侧 / 立项侧） | 新仓接 triage 时 |
| `pi-subagents/intercom-bridge.md` · `README.md` | **说明**：子代理桥指令与安装语义 | 接入 pi-subagents 桥时读 |

## domain/（项目领域语言，按需）

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `glossary.md.example` | 领域术语表骨架（术语 / 定义 / 所属上下文 / 易混概念 / 禁用别名） | 项目启用 DDD 或领域语言需要固化时 |
| `context-map.yaml.example` | 限界上下文地图骨架（contexts · owns / publishes / consumes / forbidden_dependencies / ACL） | 项目有多个限界上下文或需约束跨上下文依赖时 |

> 领域模板按需复制到项目级 `.nao-fleet/domain/glossary.md` 与 `.nao-fleet/domain/context-map.yaml`，不自动生成。
> 复制源：`$NAO_SKILLS/.agents/templates/domain/glossary.md.example`、`$NAO_SKILLS/.agents/templates/domain/context-map.yaml.example`。

## nao-fleet/（任务层 `.nao-fleet/`）

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `README.md.example` | 任务层契约说明（layout 1 · 目录分工 · 索引语法 · 单写者） | 新仓初始化 `.nao-fleet/` 时（随骨架落地） |
| `config.yaml.example` | 项目级运行配置（host / roles / models 等，存在即生效） | 需要按项目覆盖默认角色 / 模型时 |
| `task-idx.md.example` | 任务 / Epic / 讨论唯一索引（layout 1，一行一条） | 新仓初始化任务台账 / 新建 `.nao-fleet/task-idx.md` 时 |
| `task-archive.md.example` | 已完成任务 / Epic / 讨论归档索引 | 新建 `.nao-fleet/task-archive.md` 时 |
| `brief.md.example` | 任务上下文包可选持久记录（已确认决策 / 未决问题 / 下一步） | 任务需要人工维护的决策与交接记录时 |
| `deps.md.example` | 任务依赖声明（blocked-by / blocks） | 任务间有阻塞关系时 |
| `epic.md.example` | Epic 聚合骨架（目标 / 非目标 / 子任务 / 依赖顺序 / 整体验收） | 建 `.nao-fleet/epics/E<编号>-<slug>/epic.md` 时 |
| `notes.md.example` | D 型讨论骨架（背景 / 选项 / 倾向 / 未决） | 建 `.nao-fleet/discussions/D<编号>-<slug>/notes.md` 时 |

## task/（任务目录 `docs/<任务号>-<slug>/`）

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `prd.md.example` | PRD 9 模块骨架（≤150 行，正文禁表格；含可选「领域语言与不变量（按需）」节） | 立项写 PRD 前 |
| `kickoff.md.example` | 开工确认卡 10 字段骨架 | PRD 定稿后出开工卡时 |
| `report.md.example` | 实现 / 评审 / QA / 复盘报告骨架 | 交付报告时 |
| `release-notes.md.example` | 发布说明骨架（面向用户段 + 技术细节段） | 发版前 |
| `adr.md.example` · `adr-index.md.example` | ADR 与决策时间线骨架 | 架构评审产出 ADR 时 |
| `user-acceptance.md.example` | 用户验收单骨架 | 需要用户手动验收时 |
| `visual-evidence.md.example` | 视觉证据骨架（截图矩阵 / 自检轮次与剩余差异 / 外视评审 / QA 硬阻断 / 用户异步抽检 / 未核与降级） | UI 呈现类任务交付与验收时（D8 · T753） |

## discussion/（讨论目录 `.nao-fleet/discussions/D<编号>-<slug>/`）

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `notes.md.example` | D 型讨论骨架（背景 / 候选选项 / 倾向 / 决策 / 未决） | 方向探索 / 方案对比讨论 |
| `research.md.example` | 调研骨架（结论摘要 / 来源 / 适配三栏 / 未检索到） | D 型讨论需要外部调研时 |

## ui/（项目前端资产）

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `tokens.css.example` | UI token 起点（色 / 字 / 间距） | 设计类需求定视觉规范时 |
| `ux-playbook.md.example` | 交互口径速查 | 设计与实现对齐时 |

> 规则正文不在本目录：PRD / 报告 / 卡片的写法单源在 `@.agents/checklists/deliverable-docs.md`，发布说明写法在 `@.agents/common/release-notes.md`，开工卡字段集在同清单 §十一。
