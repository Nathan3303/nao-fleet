# 讨论 · Pi 上下文压缩：原生 vs 插件

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D6
- 状态：open
- 关联：2026-12-30 用户关于 Pi 上下文压缩（原生自动压缩 vs 插件）讨论
- promoted-to：—

## 背景

NaoFleet 存在多角色长会话（PM 长寿命会话；当前默认模型 `opencode-go/deepseek-v4.1-flash` 为 1M 窗口；工具输出体量大）。Pi 原生自动压缩默认 `reserveTokens=16384`、`keepRecentTokens=20000`，摘要由当前会话模型生成、序列化时工具结果截断到 2000 字符，属于有损摘要且无 recall 机制。担心：在 1M 窗口模型上默认触发过晚、触发时摘要成本高；摘要后丢证据/细节；需要记录原生效果 vs 特定插件的对比与建议。

## 候选选项

- **A · 原生自动压缩原样（零依赖）**：不装插件、不改参数。零依赖、零维护；但 1M 模型默认触发晚，摘要用当前模型（贵/慢），有损且无 recall。
- **B · 原生参数调优 + 外部状态兜底（推荐基线）**：用 `compaction.modelOverrides` 按模型调 `reserveTokens` / `keepRecentTokens`；外部记忆由 task-idx 快照 / brief / taste / 回执承担；关键节点用 `/compact <instructions>` 手动压。零插件风险；摘要仍用当前模型、仍有损。
- **C · 摘要模型路由插件试点**：如 `@neruok/pi-compaction-model` / `@thgilciffart/pi-compaction`，保留原生格式/流程，换便宜快速摘要模型，或按模型设阈值与指令。单会话 `pi -e` 试。需验证 provider/上下文容量与摘要质量；第三方扩展风险。
- **D · 证据保留型插件试点**：`proper-compact` —— 缓存重放同模型 + 用户原话逐字 + 文件列表 + 最近工具调用 + `compact_recall`。自报有质量/成本收益；但依赖 cache 命中、仍是有损摘要、第三方扩展风险、与其它 compaction 扩展冲突。
- **E · 确定性无 LLM 压缩**：`pi-vcc` / `pi-compact` —— 0 摘要 token、快、可 recall/审计；但无 LLM 语义摘要；`pi-vcc` 有保留尾过大 / 0.4.1 bug / 体积大；`pi-compact` 带 memory 与 NaoFleet Taste/台账重叠、功能面大。
- **F · 重型 / 多扩展叠加**：`pi-lcm`（211 调用 / 2.4× 放大与占位摘要 bug）、`pi-smart-compact`（26k LOC）、`pi-press`（后台预计算等）。不推荐。
- **G · 中途触发计时**：`pi-midrun-compact`（工具批次边界主动 compact）。可参考；较新，需明确分工。

## 倾向

推荐 **B 为基线**（零风险先做），按痛点再选 **C**（省成本/延迟，低风险试点）或 **D**（证据保留，质量优先试点）；**E** 仅选择性评估其 recall 思路；**G** 可参考不先上；**F** 不推荐。

- 避免一次装多个 compaction 扩展；
- 插件安装需先审源码、锁版本、单会话试；
- 决策待拍（open）。

## 决策

待拍（open）。

## 未决

- ① 是否 / 何时试点插件；
- ② 选哪个摘要模型与阈值（`reserveTokens` / `keepRecentTokens` 具体值）/ 是否只对 PM 长会话启用；
- ③ `proper-compact` 质量收益是否值得依赖缓存重放与第三方扩展；
- ④ 插件与 `pi-subagents` / `intercom` / NaoFleet 会话回收的兼容与凭据/隐私风险（扩展能读会话与凭据）；
- ⑤ 未做真实 LLM 质量基准，是否安排小规模对照实验。

## 下一步

用户拍板后按需立项（先原生调参或单会话插件试点）。
