# 开工确认卡 · T738

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T738（Issue [#592](https://github.com/Nathan3303/nao-fleet/issues/592)） |
| 目标（一句话） | 将 Pi 上下文压缩「原生 vs 插件」讨论落成 D6 讨论记录（notes.md + research.md + task-idx Discussions 登记 D6）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：写 D6 notes/research + 索引登记 + 自查<br>3. **`qa`**：独立核对 AC1–AC3 与 `workbench acceptance D6` |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 `.nao-fleet/discussions/D6-pi-compaction/notes.md` 与 `research.md` 按模板齐全且忠实讨论（含原生机制、插件分类对比、来源与局限），不编造；AC2 `task-idx.md` Discussions 段登记 D6 行（`- D6 · Pi 上下文压缩：原生 vs 插件 · open · pm · — · discussions/D6-pi-compaction/`）且 `workbench acceptance D6` rc=0（notes/research ✅ · 缺产物 0 · 三 gate ✅）；AC3 门禁全绿（check/docs-build/user-view-check/06·62）+ 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` PASS · `workbench acceptance D6` rc=0；全量归发版前 |
| 红线 | 只新增 `.nao-fleet/discussions/D6-pi-compaction/{notes.md,research.md}` + `task-idx.md` Discussions 行（Tasks/Epics/快照不动；归档行 PM 合前提交）· 不改代码/脚本/测试/角色卡/workflow/历史任务/讨论/发布说明/product.md · 不编造来源/数据 · D6 状态 `open` |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-30「写入讨论记录」；**待拍**：D6 未决（是否/何时试点、摘要模型/单会话范围等） |
| 设计类 | 不适用：讨论记录 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2026-12-30 用户要求写入讨论记录** |

## 派单要点（忠实落盘；不编造数据）

1. **notes.md**（`.nao-fleet/discussions/D6-pi-compaction/notes.md`，按 notes 模板）：
   - 头：编号 D6；状态 `open`；关联：2026-12-30 用户关于 Pi 上下文压缩（原生自动压缩 vs 插件）讨论；`promoted-to：—`。
   - 背景：NaoFleet 多角色长会话（PM 长寿命、1M 窗口模型 opencode-go/deepseek-v4.1-flash、大工具输出）；原生 compaction 默认 reserve 16k/keepRecent 20k、摘要用当前模型且工具结果序列化截 2k、有损/无 recall；担心触发过晚成本高/丢证据；用户问原生效果 vs 特定插件，需记录对比与建议。
   - 候选选项（含权衡）：
     - A 原生自动压缩原样（零依赖；但 1M 模型默认触发晚、摘要贵且有损、无 recall）；
     - B 原生参数调优 + 外部状态兜底（推荐基线：`compaction.modelOverrides` 调 reserveTokens/keepRecentTokens；task-idx 快照/brief/taste/回执承担外部记忆；关键节点 `/compact <instructions>` 手动压；零插件风险）；
     - C 摘要模型路由插件试点（如 `@neruok/pi-compaction-model` / `@thgilciffart/pi-compaction`：保留原生格式/流程、换便宜快速摘要模型/按模型设阈值与指令；单会话 `pi -e` 试；需 provider/上下文容量与质量验证）；
     - D 证据保留型插件试点（`proper-compact`：缓存重放同一模型 + 用户原话逐字 + 文件列表 + 最近工具调用 + `compact_recall`；自报质量/成本收益，但依赖 cache 命中、仍是有损摘要、第三方扩展风险、与其它 compaction 扩展冲突）；
     - E 确定性无 LLM 压缩（`pi-vcc` / `pi-compact`：0 摘要 token、快、可 recall/审计；但无 LLM 语义摘要、`pi-vcc` 有保留尾过大/0.4.1 bug/体积大，`pi-compact` 带 memory 与 NaoFleet Taste/台账重叠、功能面大）；
     - F 重型/多扩展叠加（`pi-lcm` 211 调用/2.4× 放大与占位摘要 bug、`pi-smart-compact` 26k LOC、`pi-press` 后台预计算等）：不推荐；
     - G 中途触发计时（`pi-midrun-compact`：工具批次边界主动 compact）：可参考，较新，需明确分工。
   - 倾向：推荐 **B 为基线**（零风险先做），按痛点再选 C（省成本/延迟、低风险试点）或 D（证据保留、质量优先试点）；E 仅选择性评估 recall 思路；避免一次装多个 compaction 扩展；插件安装需先审源码/锁版本/单会话试。
   - 决策：待拍（open）。
   - 未决：① 是否/何时试点插件；② 选哪个摘要模型与阈值（reserveTokens/keepRecentTokens 具体值）/是否只对 PM 长会话启用；③ proper-compact 质量收益是否值得依赖缓存重放与第三方扩展；④ 插件与 `pi-subagents`/`intercom`/NaoFleet 会话回收的兼容与凭据/隐私风险（扩展能读会话与凭据）；⑤ 未做真实 LLM 质量基准，是否安排小规模对照实验。
   - 下一步：用户拍板后按需立项（先原生调参或单会话插件试点）。
2. **research.md**（`.nao-fleet/discussions/D6-pi-compaction/research.md`，按 research 模板）：
   - 编号 D6 / 状态 open / 关联 / 结论摘要：原生=集成稳妥但默认参数对 1M 偏保守、摘要用当前模型且截断工具结果、无独立摘要模型/recall；插件分五类（参数调优、摘要模型路由、缓存重放/证据保留、确定性无 LLM、中途计时/重型），无统一“更好”，取决于痛点（成本/延迟 vs 证据保留 vs 语义质量）与风险；对 NaoFleet 先 B。
   - 来源（访问 2026-12-30）：
     - 本机 pi 1.12.0 文档：`docs/compaction.md`、`docs/settings.md`（compaction 设置：enabled/reserveTokens=16384/keepRecentTokens=20000/modelOverrides；摘要格式与 2000 字符截断；`session_before_compact` 扩展钩子）、`examples/extensions/custom-compaction.ts`；当前 `~/.pi/agent/settings.json` 无 compaction 块（用默认值）。可注明上游 `https://github.com/earendil-works/pi`。
     - npm/GitHub 插件资料（链接 + 版本/日期要点，仅记录 README/元数据口径）：`proper-compact`（github.com/sharaf-nassar/proper-pi-extensions/tree/main/proper-compact，npm proper-compact 0.5.0，2026-12-29）；`pi-compact`（github.com/DavidEasden/pi-compact，npm pi-compact 0.12.1，2026-12-26）；`@neruok/pi-compaction-model`（github.com/neruok/pi-compaction-model）；`@thgilciffart/pi-compaction`（github.com/thgilciffart/pi-compaction）；`pi-vcc`、`pi-midrun-compact`、`@sunnyx11/pi-press`、`pi-lcm`、`pi-smart-compact` 等（见 pi-compaction-rank findings）。
     - `a-canary/pi-compaction-rank`（`findings/compaction-extensions.md`）：**局限注明**：harness pi 0.85.1 / node 25.1.0 / 本地 27B 模型；LLM legs 未跑；质量（摘要能否让 agent 继续）未评分；只评估 footprint/成本/保留/鲁棒性；榜单排名（pi-vcc #1、pi-midrun-compact #2、…）仅作工程风险参考。
   - 适配三栏（列表/表格按模板）：原生调参（NaoFleet：`compaction.modelOverrides` 对 1M 模型设阈值；代价：摘要仍用当前模型/有损）；摘要模型路由插件（适配：PM 长会话省成本；代价：第三方/新 provider/摘要质量）；proper-compact（适配：证据保留/用户原话/recall；代价：cache 条件/扩展风险/冲突）；确定性（适配：零摘要成本/recall；代价：无语义摘要/与 Taste 台账重叠）；不适用/不采纳（多扩展叠加、重型 pi-lcm/pi-smart-compact、无审批直接装、跨仓 transcript 无关）。
   - 未检索到/局限：未对插件做实测/安装基准；未评分摘要质量；版本与 pi 1.12.0 兼容性需单会话 smoke/源码核对。
3. **`task-idx.md`**：Discussions 段 D5 后追加 `- D6 · Pi 上下文压缩：原生 vs 插件 · open · pm · — · discussions/D6-pi-compaction/`；不动 Tasks/Epics/快照。
4. 自查门禁：`check` rc=0 · `check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` PASS（精确数字）· `workbench acceptance D6` rc=0（notes/research ✅ 缺产物 0 三 gate ✅）。全量勿跑。
5. 开 Draft PR 到 main（正文含「文档同步」节（仅讨论文档+索引）与 `Closes #592`），回执给 PR 号 + `acceptance D6` 摘要。
