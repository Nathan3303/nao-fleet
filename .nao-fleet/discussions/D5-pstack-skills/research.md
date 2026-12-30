# 调研 · pstack（poteto）skills 调研与适配

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D5
- 状态：open
- 关联：2026-12-30 用户要求调研 cursor/plugins `pstack`（作者 poteto / Lauren Tan，MIT）可借鉴 skills

## 结论摘要

- pstack 定位：反 slop、少而高质、可验证、强原则驱动的 skill / playbook 集合（来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT）。
- 最契合 NaoFleet 的：`correct` + `encode-lessons-in-structure`、`reflect`、`prove-it-works` + `tdd` + `sequence-verifiable-units`、`guard-context-window`、`subtract` / `laziness` / `minimize-reader-load`、`no-prose`。
- 按需：`interrogate`、`blast-radius`、`benchmark-checklist` + `explain-the-number`、`show-me-your-work`、`session-pickup` / `pause-safely`、`figure-it-out` / `multi-phase-plan`、`create-verification-skill`。
- 不照搬：Cursor 专属（loop / subagents 模型路由 / arena / swarm / automations / ketchup-video / setup-pstack）、自动合并 / autopilot、`never-block-on-the-human` 原样（需与开工确认 / 不可逆闸门协调）、`recall` 跨仓 transcript、无审批大改（全仓 no-prose / unslop）。

## 来源

- 仓库：`https://github.com/cursor/plugins/tree/main/pstack`（README、LICENSE、`skills/`）；作者 poteto / Lauren Tan；LICENSE MIT，Copyright (c) 2026 Lauren Tan；README 署名 poteto；检索日期 2026-12-30。
- 重点文件路径示例（检索日期 2026-12-30）：
  - `skills/correct/SKILL.md`
  - `skills/principle-encode-lessons-in-structure/SKILL.md`
  - `skills/reflect/SKILL.md`
  - `skills/no-prose/SKILL.md`
  - `skills/principle-prove-it-works/SKILL.md`
  - `skills/tdd/SKILL.md`
  - `skills/principle-sequence-verifiable-units/SKILL.md`
  - `skills/principle-guard-the-context-window/SKILL.md`
  - `skills/principle-subtract-before-you-add/SKILL.md`
  - `skills/principle-laziness-protocol/SKILL.md`
  - `skills/principle-minimize-reader-load/SKILL.md`
  - `skills/interrogate/SKILL.md`
  - `skills/blast-radius/SKILL.md`
  - `skills/poteto-mode/playbooks/*.md`
- 调研方式说明：本次为目录浏览 + 精读约 20+ skills / 部分 playbooks，未逐行读完 40+ skills 与全部 docs / harness / playbooks。
- 许可与署名：MIT License（Copyright (c) 2026 Lauren Tan）；引用 / 改写须署名 `来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT` 并保留许可声明。

## 适配三栏

### 可直接借鉴

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| `correct`（纠偏 / 回到正轨） | 任务偏航、验收不达标时先纠偏再继续 | 需与回执 / 升级流程衔接，避免绕开 PM |
| `encode-lessons-in-structure`（把教训编码进结构） | 机制沉淀：经验写入检查表 / 门禁 / 规程而非一次性口头 | 过度编码会让规程膨胀，需定期瘦身 |
| `reflect`（复盘 / 反思） | 批次复盘、任务收尾沉淀可复用经验 | 成本在时间；需限制输出长度 |
| `prove-it-works`（拿出证据证明可用） | 验收与修复必须给可复现证据（命令 / rc / 数字） | 证据成本；需明确何种任务必须附 |
| `tdd`（测试先行） | 修复与功能变更先写失败用例再修 | 本仓测试只归 QA，需适配角色边界 |
| `sequence-verifiable-units`（按可验证单元排序） | 把任务拆成可独立验证的小步 | 过度拆分增加协调成本 |
| `guard-the-context-window`（上下文窗口守卫） | 控制读文件 / 输出体量，省上下文与 token | 需要习惯与命令约束，不能只靠自觉 |
| `subtract` / `laziness` / `minimize-reader-load` | 减法优先、最小改动、降低读者负担 | 需与「可自证 / 门禁齐全」平衡，不能省证据 |
| `no-prose`（去冗长散文） | 文档与回执定期瘦身，减少废话 | 不能无审批全仓大改；需保留口径与事实 |

### 按需

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| `interrogate`（追问 / 质询方案） | 需求澄清、方案评审时深挖前提 | 成本高，不适合每个小任务 |
| `blast-radius`（影响半径分析） | 改公共工具 / 协议 / 门禁前评估波及面 | 分析耗时，需按风险启用 |
| `benchmark-checklist` + `explain-the-number` | 性能 / 体积类改动给对照数字与基准清单 | 仅适用于有量化目标的场景 |
| `show-me-your-work`（展示过程与证据） | 复杂问题排查、验收争议时展示过程 | 输出量大，需控制详略 |
| `session-pickup` / `pause-safely` | 会话接续、安全暂停与恢复现场 | 与本仓任务上下文包 / 会话恢复有重叠，需对齐 |
| `figure-it-out` / `multi-phase-plan` | 探索型任务、多阶段规划 | 对明确小任务过重 |
| `create-verification-skill`（创建验证技能） | 为新领域补齐可复用验证方法 | 需维护，避免技能泛滥 |

### 工程原则可浓缩

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| `fix-root-causes`（修根因而非症状） | 修 bug / 机制问题追到根因 | 需与工期平衡，避免过度重构 |
| `boundary-discipline`（边界纪律） | 角色职责边界、越权与改错范围的约束 | 边界模糊时需先升级澄清 |
| `test-behavior-not-implementation` | 测试断言面向行为而非实现细节 | 改测试口径需 QA 确认 |
| `make-operations-idempotent`（操作幂等） | 脚本 / 迁移 / 安装器可重入 | 已在本仓红线，可作为原则引用 |
| `attack-the-premise`（质疑前提） | 需求 / 方案评审时挑战前提 | 需注意沟通方式，避免阻塞推进 |
| `outcome-oriented-execution`（结果导向） | 以交付结果 / 验收为准而非过程表演 | 需防止忽视过程门禁 |
| `migrate-callers-then-delete-legacy-apis` | 先迁调用方再删旧 API | 迁移窗口期需兼容与测试 |

### 不采纳 / 需改写

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| Cursor 专属 loop / subagents 模型路由 / arena / swarm / automations / ketchup-video / setup-pstack | 不采纳：仅 pi 宿主，无 Cursor 机制 | 强行引入会破坏宿主边界 |
| 自动合并 / autopilot | 不采纳：与人工闸门 / 验收流程冲突 | 绕过验收与不可逆闸门 |
| `never-block-on-the-human` 原样 | 需改写：与开工确认 / 不可逆闸门协调，不可阻断人审 | 原样照搬会跳过必要确认 |
| `recall` 跨仓 transcript | 不采纳：跨仓转录涉及隐私与边界 | 超出本仓范围 |
| 全仓 no-prose / unslop 无审批大改 | 需改写：只做定期瘦身、走小任务审批 | 无审批大改会破坏历史文档与口径 |

### 许可署名规范

- 引用 / 改写 pstack 内容须署名：`来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT`。
- 保留 MIT 许可声明（Copyright (c) 2026 Lauren Tan）；具体注记位置（文件头 vs 统一 NOTICE）待拍。

## 未检索到

- 未逐一审阅 `pstack` 全部 40+ skills 与 playbooks / docs / harness，覆盖范围为目录浏览 + 精读约 20+ skills 与部分 playbooks；
- 未做外部效果基准 / prompt eval，适配效果需后续小任务验证；
- 未检索到 pstack 与 NaoFleet 现有规程冲突的完整清单（逐项冲突需落地时核对）。
