# 开工确认卡 · T748

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T748（Issue [#613](https://github.com/Nathan3303/nao-fleet/issues/613)） |
| 目标（一句话） | 把 2026-12-31 关于 pstack 后续 skills 的讨论落成 D7 讨论记录（notes.md + research.md + task-idx Discussions 登记），状态 open（未立项）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档行随 PR<br>2. **`rd-infra`**：写 D7 notes/research + 索引登记 + 自查<br>3. **`qa`**：独立核对 AC1–AC3 与 `workbench acceptance D7` |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：<br>**AC1**：`.nao-fleet/discussions/D7-pstack-followup-skills/notes.md` 与 `research.md` 按模板齐全、忠实记录本轮讨论（含来源署名/作者 poteto·Lauren Tan/MIT/局限），不编造；<br>**AC2**：`task-idx.md` Discussions 段登记 `- D7 · pstack 后续技能（显式复述与汇报类） · open · pm · — · discussions/D7-pstack-followup-skills/`，`workbench acceptance D7` rc=0（notes/research ✅ · 缺产物 0 · iteration gates ✅）；<br>**AC3**：`check` rc=0 · `check:agents` rc=0 · docs build/check:links rc=0 · user-view-check rc=0 · `--case 06` / `--case 62` PASS · 归档行/空闲快照随 PR；仅允许文件改动。 |
| 门禁 | `check` rc=0（roles=7 · files=142）· `npm run check:agents` rc=0 · 文档站 build/check:links rc=0 · user-view-check rc=0 · `--case 06` / `--case 62` PASS · `workbench acceptance D7` rc=0；全量不跑 |
| 红线 | 只新增 `.nao-fleet/discussions/D7-pstack-followup-skills/{notes.md,research.md}` + `task-idx.md` Discussions 行（+ PM 任务行/快照/归档行）· 不改代码/脚本/测试/角色卡/技能/模板/检查表/文档站/product.md/历史讨论/发布说明 · 不编造来源/结论 · D7 状态保持 `open`（本轮只记录，不立项、不实现） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-31「先更新讨论记录」及本轮讨论结论（见下）；**待拍**：何时把 `in-your-own-words` / `show-me-your-work` 立项、是否同批 |
| 设计类 | 不适用：讨论记录 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2026-12-31 用户确认先更新讨论记录** |

## 派单要点（忠实落盘以下讨论；引用须署名）

1. **notes.md**（`.nao-fleet/discussions/D7-pstack-followup-skills/notes.md`，按 `templates/discussion/notes.md.example`）：
   - 头：编号 D7；状态 `open`；关联：2026-12-31 用户继续讨论 pstack（poteto）后续 skills；`promoted-to：—`。
   - 背景：D5（T739–T741）已把部分 pstack skills 改写进现有规程；本轮用户继续询问「类似的 skills 值得引入吗」，重点讨论 `in-your-own-words` 与 `show-me-your-work`、其他理解/汇报/需求澄清类候选；用户明确先聊清设计、不急着立项。
   - 候选/讨论结论：
     - **`in-your-own-words`**（pstack：`Restate in your own words what you think the user's goals are and what problem they're trying to solve. Use for /in-your-own-words.`）：用于 PM 用自己的话复述用户目标与问题、请用户确认理解；**仅显式触发**——只在用户明确要求「复述/确认理解/in-your-own-words」，或用户明确告知 PM「你需要复述」时调用；不每次需求/开工自动复述；不设为固定门禁。来源署名 `来源：cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT`。
     - **`show-me-your-work`**：pstack 原版核心是长任务/无人值守的可审查决策轨迹 TSV（what/why/evidence/result，必要时提交 reviewer）；用户需求偏「汇报层」——用户不用翻日志/记录，直接跑 skill 让 PM/角色汇报关键决策与证据，尤其适合隔夜/长时间运行后。**用户已选方案 A（只读汇报层）**：不要求各角色平时写 TSV、不新增运行时记录格式/持久 cursor、不新增 CLI/脚本；聚合现有证据（任务目录 kickoff/prd/qa-verify/fix-note/defects、task-idx/task-archive、logs、workbench acceptance、PR/commit、QA 报告、usage、会话记录）。**显式触发**（用户明确要求；PM 显式要求 worker 汇报也算显式，但见下 v1 限制）。**默认汇报范围**：当前会话里本次请求之前的最后一条用户消息/确认（含“继续/确认”等）之后产生的变更；可用用户指定任务号/时间窗/只报阻塞覆盖；无锚点或首次对话则明确标注「当前任务/会话全量」，不假装“自上次以来”。**全角色可用**：worker 汇报自己范围（5–12 行），PM 可汇总（60–80 行）。**PM 获取 worker 结论（v1 限制）**：用户明确「先不做 PM 向 worker 通过 intercom 发送显式请求汇报的功能」——v1 PM 只读持久证据/worker 日志/任务产物；证据不足标「未记录/未核」，不主动打断在线 worker；不做持久 cursor/TSV（方案 B 后置，待真实问题再议）。输出须只读、不编造、关键决策带出处（任务号/commit/PR/报告/日志时间点）、无证据标未核、用户可读少黑话、不泄露敏感值、不贴大段原始日志（给证据指针）。署名 `来源：cursor/plugins · pstack（skills/show-me-your-work）· 作者 poteto（Lauren Tan）· MIT`（本仓为汇报层改写，非逐字复制 TSV 正文）。
     - **其他候选评估**：`why`/`how`（理解类，可从记录解释为何这样设计/系统怎么走查，适合 PM/arch/接续，显式触发，后置评估）；`sharpen`/`reframe`（需求改写/深化，已有 research/pm-to-spec/grill-me/ask-me 部分覆盖，观察）；`figure-it-out`（大型探索任务假设循环，与 D 型讨论/PRD/research 重叠，后置）；`recall`/`ketchup`（长会话上下文重建/接续，现有 PM 快照/logs/brief 部分覆盖，观察）；`explain-the-number`/`benchmark-checklist`（数字/性能解释，非当前主线，后置）；`session-pickup`/`pause-safely`/`multi-phase-plan`（与任务运行层/worktree 重叠，不优先）。不引入：`poteto-mode`/playbooks、`arena`、`swarm`、`automations`、`ketchup-video`、`teach`、`create-*-verification-skill` 等 Cursor 专属/非主线；`unslop`/`technical-writing`/`no-comments` 与现有 user-guide-writing/output-format/engineering-defaults 重叠；`tdd`/`interrogate`/`blast-radius`/`no-prose`/`reflect`/`correct` 已于 T739–T741 融入，不重复做独立 skill。
     - **倾向**：后续优先考虑 `in-your-own-words`（显式触发）与 `show-me-your-work`（显式触发汇报层）；其余先观察/后置；不整包搬运、不新增自动触发/门禁/运行时。
   - 决策：方向已定（`in-your-own-words` 显式触发；`show-me-your-work` 方案 A 汇报层 + 显式触发 + 默认范围锚点 + 全角色可用 + PM 只读持久证据汇总）；**刻意不立项/不实现**（等用户后续拍板；D7 保持 open）。
   - 未决：① 何时把 `in-your-own-words` / `show-me-your-work` 立项（一起或分开）；② PM 汇总 worker 结论只读持久证据/日志的落点与格式细节（是否先做统一 brief 模板）；③ 其他候选（`why`/`how` 等）是否后续按需补充；④ 方案 B 决策轨迹 TSV 是否/何时因真实问题升级；⑤ 是否做效果观察/评估。
   - 下一步：等用户确认立项时再做任务拆分；本轮仅记录。
2. **research.md**（`.nao-fleet/discussions/D7-pstack-followup-skills/research.md`，按 `templates/discussion/research.md.example`）：
   - 编号 D7 / 状态 open / 关联 / 结论摘要（候选分层：已采纳 D5→T739–T741 的不重复；推荐/方向已定：in-your-own-words、show-me-your-work 汇报层；后续观察：why/how/recall/ketchup/sharpen/reframe/figure-it-out/explain-the-number/benchmark-checklist 等；不引入：poteto-mode/playbooks、arena、swarm、Cursor 专属/已被现有机制覆盖项）。
   - 来源（2026-12-31 核对，逐条带路径/链接，不编造未读内容）：
     - 仓库 `https://github.com/cursor/plugins/tree/main/pstack`（作者 poteto / Lauren Tan；LICENSE MIT，Copyright (c) 2026 Lauren Tan）。
     - `skills/in-your-own-words/SKILL.md`：description = Restate in your own words what you think the user's goals are and what problem they're trying to solve. Use for /in-your-own-words.；`disable-model-invocation: true`；正文一句要求复述目标与问题。
     - `skills/show-me-your-work/SKILL.md`：description 核心=为长任务/无人值守保留可审查决策轨迹 TSV（what/why/evidence/result），本地默认、reviewer 需要时提交；Use for /show-me-your-work, autonomous or multi-phase runs, or work a human reviews after stepping away.
     - 其他候选 paths：`skills/why/SKILL.md`、`skills/how/SKILL.md`、`skills/sharpen/SKILL.md`、`skills/reframe/SKILL.md`、`skills/figure-it-out/SKILL.md`、`skills/recall/SKILL.md`、`skills/ketchup/SKILL.md`（说明：本轮部分仅根据 pstack README/目录与 description 评估，未逐行精读全部；不声称已实测）。
     - MIT/署名规范：引用/改写文件内注明 `来源：cursor/plugins · pstack（skills/<name>）· 作者 poteto（Lauren Tan）· MIT`；保留许可声明，不整包复制。
   - 适配三栏/列表：逐项 `skill | 本仓适配方向/落点（未来若立项） | 触发/限制/代价`：
     - in-your-own-words → PM 显式复述目标/问题请用户确认（按需规程/PM 操作指针待立项） | 仅用户显式要求或明确让 PM 复述；不每次自动；不设门禁；低成本。
     - show-me-your-work → 只读汇报层 brief（PM 汇总 worker 持久证据/日志；worker 自汇报 5–12 行；PM 60–80 行）| 显式触发；默认范围上次用户消息/确认后；全角色可用；v1 不 intercom 请求 worker、无 TSV/运行时/CLI/持久 cursor；依赖现有记录完整性，缺失标未核；待立项。
     - why/how → 理解类显式按需 skill（从记录解释设计/运行时/归属） | 显式触发；与 codegraph/research 分工写清；后置评估。
     - sharpen/reframe/figure-it-out/recall/ketchup/explain-the-number/benchmark-checklist/session-pickup/pause-safely/multi-phase-plan → 观察或后置，避免与现有 PM/任务运行层重叠；不先做。
     - poteto-mode/playbooks、arena、swarm、automations 等 → 不引入（与 NaoFleet pi-only/角色/模型/人工闸门冲突）。
   - 局限：本轮为设计讨论与少量 SKILL.md description/README 核对；未全面精读所有 pstack skills/playbooks；未做效果基准；未来立项前如涉及具体 skill 再精读全文并记录版本/日期。
   - 未检索到/局限：无外部基准；等待真实使用证据（机制沉淀四规则）。
3. **`task-idx.md`**：Discussions 段 D6 后追加 `- D7 · pstack 后续技能（显式复述与汇报类） · open · pm · — · discussions/D7-pstack-followup-skills/`；Tasks 行（PM 已提交 T748 进行态）+ 归档行 PM 合前提交；不动其它。
4. 自查门禁：`check` rc=0（roles=7 files=142 或实际）· `npm run check:agents` rc=0 · docs build/check:links rc=0 · user-view-check rc=0 · `--case 06` / `--case 62` PASS（精确数字）· `workbench acceptance D7` rc=0（notes/research ✅ · 缺产物 0 · iteration gates ✅）· 不跑全量。
5. 开 Draft PR 到 main（正文含「文档同步」节：仅新增讨论记录与索引 + `Closes #613`），回执 PR 号 + acceptance D7 摘要 + 数字。
