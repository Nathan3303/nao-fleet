# 调研 · Pi 上下文压缩：原生 vs 插件

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D6
- 状态：open
- 关联：2026-12-30 用户关于 Pi 上下文压缩（原生自动压缩 vs 插件）讨论

## 结论摘要

- 原生压缩：集成稳妥，但默认参数对 1M 窗口偏保守（预留 16k 才触发）、摘要用当前模型、序列化时工具结果截断到 2000 字符、无独立摘要模型 / recall（来源：本机 pi 1.12.0 `docs/compaction.md`、`docs/settings.md`）。
- 插件分五类：参数调优、摘要模型路由、缓存重放/证据保留、确定性无 LLM、中途计时/重型；无统一「更好」，取决于痛点（成本/延迟 vs 证据保留 vs 语义质量）与风险（来源：npm/GitHub README 与元数据、`a-canary/pi-compaction-rank`）。
- 对 NaoFleet 先 **B（原生调参 + 外部状态兜底）**；按痛点试点 C（摘要模型路由）或 D（证据保留）。

## 来源

检索 / 访问日期：2026-12-30。

- 本机 pi 1.12.0 文档与设置（上游仓库 `https://github.com/earendil-works/pi`）：
  - `docs/compaction.md`：触发条件 `contextTokens > contextWindow - reserveTokens`（默认 `reserveTokens=16384`）、`keepRecentTokens=20000`；`/compact [instructions]` 手动压缩；摘要格式（Goal / Constraints & Preferences / Progress / Key Decisions / Next Steps / Critical Context + 文件列表）；消息序列化时工具结果截断到 2000 字符；扩展钩子 `session_before_compact`（可取消或自定义摘要）。
  - `docs/settings.md`：`compaction.enabled`（默认 `true`）、`compaction.reserveTokens`（16384）、`compaction.keepRecentTokens`（20000）、`compaction.modelOverrides`（按精确 `provider/modelId` 覆盖 token 设置；示例：1M 模型设 `reserveTokens: 400000` 则在 600K 以上触发）。
  - `examples/extensions/custom-compaction.ts`：用 `session_before_compact` 自定义摘要（示例换用更便宜/快的模型）。
  - 当前 `~/.pi/agent/settings.json` 无 `compaction` 块 ⇒ 使用默认值。
- 插件资料（仅记录 README / npm 元数据口径，未实装实测）：
  - `proper-compact`：`https://github.com/sharaf-nassar/proper-pi-extensions/tree/main/proper-compact`，npm `proper-compact` 0.5.0（2026-12-29）——缓存重放同模型 + 用户原话逐字 + 文件列表 + 最近工具调用 + `compact_recall`。
  - `pi-compact`：`https://github.com/DavidEasden/pi-compact`，npm `pi-compact` 0.12.1（2026-12-26）——确定性无 LLM 压缩，带 memory。
  - `@neruok/pi-compaction-model`：`https://github.com/neruok/pi-compaction-model` ——摘要模型路由。
  - `@thgilciffart/pi-compaction`：`https://github.com/thgilciffart/pi-compaction` ——摘要模型路由 / 按模型设阈值与指令。
  - `pi-vcc`、`pi-midrun-compact`、`@sunnyx11/pi-press`、`pi-lcm`、`pi-smart-compact` 等（见 `a-canary/pi-compaction-rank` findings）。
- 榜单 / 调研：`a-canary/pi-compaction-rank`（`findings/compaction-extensions.md`）。
  - **局限注明**：harness 为 pi 0.85.1 / node 25.1.0 / 本地 27B 模型；LLM legs 未跑；质量（摘要能否让 agent 继续）未评分；只评估 footprint / 成本 / 保留 / 鲁棒性；榜单排名（pi-vcc #1、pi-midrun-compact #2、…）仅作工程风险参考。

## 适配三栏

| 做法 | 本仓适配点 | 代价 / 风险 |
| :--- | :--- | :--- |
| 原生调参（`compaction.modelOverrides`） | 对 1M 模型设阈值（reserveTokens / keepRecentTokens）；零插件、零新增依赖 | 摘要仍用当前模型；有损；无 recall；需按会话形态定具体值 |
| 摘要模型路由插件（`@neruok/pi-compaction-model` / `@thgilciffart/pi-compaction`） | PM 长会话省摘要成本 / 延迟；保留原生格式与流程 | 第三方扩展风险；新 provider 凭据与上下文容量；摘要质量需验证；需锁版本 / 审源码 / 单会话试 |
| 证据保留型（`proper-compact`） | 证据保留（用户原话逐字 / 文件列表 / 最近工具调用 / `compact_recall`） | 依赖 cache 命中；仍是有损摘要；第三方扩展风险；与其它 compaction 扩展冲突 |
| 确定性无 LLM 压缩（`pi-vcc` / `pi-compact`） | 零摘要 token；快；可 recall / 审计 | 无 LLM 语义摘要；`pi-vcc` 保留尾过大 / 0.4.1 bug / 体积大；`pi-compact` 带 memory 与 NaoFleet Taste / 台账重叠、功能面大 |
| 中途触发计时（`pi-midrun-compact`） | 工具批次边界主动 compact，可参考 | 较新；需明确与原生触发 / 手动 `/compact` 的分工 |
| 不适用 / 不采纳 | 多扩展叠加、重型 `pi-lcm`（211 调用 / 2.4× 放大与占位摘要 bug）/ `pi-smart-compact`（26k LOC）/ `pi-press`（后台预计算等）、无审批直接装、跨仓 transcript 无关 | 维护成本、调用量放大、已知 bug 与功能重叠；无审批安装不可控 |

## 未检索到

- 未对任何插件做实测 / 安装基准；
- 未评分摘要质量（能否让 agent 继续任务）；
- 插件版本与 pi 1.12.0 的兼容性需单会话 smoke 与源码核对；
- 未做真实 LLM 质量对照实验。
