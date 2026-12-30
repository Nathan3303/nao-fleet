# 讨论 · pstack（poteto）skills 调研与适配

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D5
- 状态：decided（2026-12-30 用户确认分 T739–T741 实施）
- 关联：2026-12-30 用户要求调研 cursor/plugins `pstack`（作者 poteto / Lauren Tan，MIT）可借鉴 skills
- promoted-to：T739–T741

## 背景

用户提问：cursor/plugins 仓库中的 `pstack`（作者 poteto / Lauren Tan，MIT，LICENSE Copyright (c) 2026 Lauren Tan）里有哪些 skill 可用来优化 NaoFleet 现有流程 / 提升任务执行效率。

本次调研覆盖 `pstack` 的 40+ skills、22 个 playbooks、principles 与 docs（目录浏览 + 精读约 20+ skills / 部分 playbooks，未逐行读完所有文件）。需要记录：可借鉴项、按需项、不采纳项、许可署名规范与未决项。

来源署名：`来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT`。

## 候选选项

- **A · 只记录不采纳**：仅把调研落成文档，零风险、零落地成本；但无法转化为流程收益，D5 停留在档案。
- **B · 优先吸收核心思想，按小任务改写进现有规程 / 角色内核 / 检查表（推荐）**：把 `correct`、`encode-lessons-in-structure`、`reflect` 的机制沉淀思想，`prove-it-works`、`tdd`、`sequence-verifiable-units` 的验收与修复思想，`guard-the-context-window`、`subtract` / `laziness` / `minimize-reader-load` 的上下文与减法思想，`no-prose` 的定期瘦身思想，按本仓小任务逐步改写落地；不整包搬运。成本中（需小任务拆分与验收），风险是改写走样或过度铺开，用「逐条小任务 + 门禁 + prompt eval 再定」压住。
- **C · 整包安装 / 搬运 pstack skills 或引入 Cursor 机制（不推荐）**：直接搬运技能与 Cursor 专属机制（loop / subagents 模型路由 / arena / swarm / automations / 自动合并 / autopilot 等）。与本仓「仅 pi 宿主」冲突，多模型路由 / Cursor 命令 / 自动合并与人工闸门冲突，且带来许可与持续维护负担。
- **D · 只借评审 / 分析类工具（按需）**：借用 `interrogate`、`blast-radius`、`show-me-your-work`、`session-pickup` 等评审 / 分析 / 接续类 skill，在特定场景按需启用；不进入核心规程。

## 倾向

推荐 **B（核心思想改写 + 小步任务）**，**按需 D**，**A 作为纯记录基线**，**C 不做**：

- 机制沉淀：`correct`、`encode-lessons-in-structure`、`reflect`；
- 验收与修复：`prove-it-works`、`tdd`、`sequence-verifiable-units`；
- 上下文与减法：`guard-context-window`、`subtract`、`laziness`、`minimize-reader-load`；
- 文档瘦身：`no-prose`（定期瘦身，非一次性大改）；
- 不整包搬运。

引用原文或改写时，须在文件内注明 `来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT` 并保留许可声明（LICENSE MIT，Copyright (c) 2026 Lauren Tan）。

## 决策

2026-12-30 用户确认 D5 分 T739–T741 实施：**优先并入现有规程 / 技能 / 检查表，不新建独立 pstack skill**；引用与改写署名按 `来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT`，改写非逐字复制，引用原文片段保留 MIT 许可声明（LICENSE MIT，Copyright (c) 2026 Lauren Tan）。

### 采纳（T739–T741）

- **T739 · 机制沉淀与复盘闭环**：把 `correct`、`principle-encode-lessons-in-structure`、`reflect` 改写进机制沉淀规程（反复纠正 → 结构修复阶梯 / 复盘提炼）+ 收尾 / PM / 回执指针 + 文档站，并更新 D5 决策状态。
- **T740 · 验证与评审**：`prove-it-works`、`tdd`、`sequence-verifiable-units` 等验收与修复思想按小任务并入现有门禁 / 用例 / 评审流程。
- **T741 · 上下文、减法与 no-prose**：`guard-the-context-window`、`subtract`、`laziness`、`minimize-reader-load`、`no-prose` 等轻量思想并入现有规程。

### 后置观察项

- `show-me-your-work`、`session-pickup`、`pause-safely`、`figure-it-out`、`multi-phase-plan`、`benchmark-checklist`、`explain-the-number`、`create-verification-skill` 等：先观察，有明确场景与证据再立项或并入。

### 不做项

- 不整包搬运，不新建独立 pstack skill；不引入 Cursor 专属机制（loop / 子代理模型路由 / arena / swarm / automations / 自动合并 / autopilot / never-block 原样 / recall 跨仓 transcript）；不做未经用户 / PM 批准的大改。

## 未决

- ① 落地优先级与任务拆分：已定（T739–T741）。
- ② 哪些改写进现有规程 / 角色公共内核 / 检查表 vs 新建 skill：已定（优先并入现有载体，不新建独立 pstack skill）。
- ③ 许可 / 署名注记位置：已定（改写文件内署名 + MIT 声明，不另建统一 NOTICE）。
- ④ 是否做 prompt eval 验证效果：待 T739–T741 落地后观察再定。
- ⑤ 只读调研未覆盖全部 40+ skills / playbooks 的补齐程度：后续按需补调研，不阻塞本轮。

## 下一步

按 T739 → T740 → T741 顺序实施；T739（机制沉淀与复盘闭环）已派单进行中，完成后由 PM 验收。
