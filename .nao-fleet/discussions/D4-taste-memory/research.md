# 调研 · Taste 决策习惯记忆（仓内记忆层与候选方案适配）

- 编号：D4
- 状态：open
- 关联：2026-12-28 用户讨论「Worker 跨会话偏好记忆 / taste」

## 结论摘要

- 仓内已有记忆层是硬规则（AGENTS / product / 角色卡）、任务级 brief / memory、PM 接续快照（仅 PM），缺「仓级角色级长期偏好」与「唤醒注入」。
- 外部 taste 自动总结可借鉴，但全自动 / 向量 / MCP / 跨机不做（对齐 `product.md` 非目标与 9C 暂不立项）。
- 建议：轻量文件（`.nao-fleet/taste/`）+ 候选/生效分离 + brief/ensure 注入 + 配额与校验，硬规则走上升通道进 AGENTS / 卡片 / 检查表 / 门禁。

## 来源

- 仓内文件指针：
  - `.agents/skills/pm-operations.md`（PM 接续快照与协作职责）
  - `.agents/skills/task-completion.md`（收尾与回执）
  - `.agents/skills/mechanism-evolution.md`（机制沉淀与自迭代）
  - `tasks brief` / `ensure --task`（任务上下文包）
  - `.nao-fleet/task-idx.md`（Tasks / Epics / Discussions 台账）
  - `.nao-fleet/product.md`（产品方向与非目标）
  - 任务目录 `brief.md` / `kickoff.md` / `prd.md`（任务级上下文）
  - `.agents/prompts/` 角色卡（角色常驻规则）
- 对话：2026-12-28 用户关于 coding agent「taste 系统」的经验，以及本仓多角色会话场景的讨论。
- 未做外部联网检索（如实记录）。

## 适配三栏

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| 现有硬规则层（AGENTS.md / `product.md` / 角色卡） | 已有单一事实与 check 校验；适合硬规则与团队约定 | 不适合软偏好与角色差异；改角色卡需 bump 版本并广播，门槛高 |
| 现有任务级记忆（`brief.md` / tasks memory / kickoff / PRD） | 已有 `tasks brief` 与 `ensure --task` 注入路径 | 仅当前任务有效，随会话回收/压缩丢失，跨任务偏好无法延续 |
| PM 接续快照（`.nao-fleet/task-idx.md` 等） | PM 会话可接续上下文 | 仅 PM 可见，worker 新会话读不到 |
| 手动偏好文件（`.nao-fleet/taste/` 手写） | 仓内文本随仓库提交、可审阅、零外部依赖；一文档一写者 | 依赖自觉、易漏提取；无候选/生效门禁时噪音难控 |
| 自动提炼候选 + 确认/重复升生效 + brief/ensure 注入（推荐） | 复用 `tasks brief` / `ensure --task` 上下文包注入；`check` / 测试可校验格式、配额、重复、冲突；worker 收尾回执报候选 | 成本中（协议 + 解析注入 + 用例）；风险：模型写太多/误提炼，需候选隔离 + 配额 + 证据门槛 + 退役压住 |
| 全自动抽取 / 向量库 / 记忆 MCP / 跨仓跨机同步 | 与本仓主线「协作协议/角色交接 + 机制沉淀与自迭代」不符 | 隐私、成本、权限面越界；`product.md` 非目标含记忆系统 MCP；9C 暂不立项 |
| 上升通道（taste → AGENTS / 角色卡 / 检查表 / 门禁） | 已有角色卡版本纪律、checklists 与门禁机制承接硬规则 | 需人工判断归属与删除 taste 条目，避免与硬规则重复 |

## 未检索到

- 未做外部项目 / 论文 / 同类实现检索；如需外部对照另开调研（不编造来源）。
