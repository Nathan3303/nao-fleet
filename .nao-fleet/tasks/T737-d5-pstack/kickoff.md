# 开工确认卡 · T737

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T737（Issue [#591](https://github.com/Nathan3303/nao-fleet/issues/591)） |
| 目标（一句话） | 将 cursor/plugins `pstack`（作者 poteto / Lauren Tan，MIT）调研落成 D5 讨论记录（notes.md + research.md + task-idx Discussions 登记 D5）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：写 D5 notes/research + 索引登记 + 自查<br>3. **`qa`**：独立核对 AC1–AC3 与 `workbench acceptance D5` |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 `.nao-fleet/discussions/D5-pstack-skills/notes.md` 与 `research.md` 按模板齐全且忠实调研（含来源/作者 poteto·Lauren Tan/MIT/局限），不编造；AC2 `task-idx.md` Discussions 段登记 D5 行（`- D5 · pstack（poteto）skills 调研与适配 · open · pm · — · discussions/D5-pstack-skills/`）且 `workbench acceptance D5` rc=0（notes/research ✅ · 缺产物 0 · 三 gate ✅）；AC3 门禁全绿（check/docs-build/user-view-check/06·62）+ 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` PASS · `workbench acceptance D5` rc=0；全量归发版前 |
| 红线 | 只新增 `.nao-fleet/discussions/D5-pstack-skills/{notes.md,research.md}` + `task-idx.md` Discussions 行（Tasks/Epics/快照不动；归档行 PM 合前提交）· 不改代码/脚本/测试/角色卡/workflow/历史任务/讨论/发布说明/product.md · 不编造来源/结论 · D5 状态 `open` |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-30「先记 D5 吧」；**待拍**：D5 未决（采纳优先级/落点/许可注记方式） |
| 设计类 | 不适用：讨论记录 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2026-12-30 用户要求记录 D5** |

## 派单要点（忠实落盘以下调研与讨论内容；引用须署名）

1. **notes.md**（`.nao-fleet/discussions/D5-pstack-skills/notes.md`，按 `templates/discussion/notes.md.example`）：
   - 头：编号 D5；状态 `open`；关联：2026-12-30 用户要求调研 cursor/plugins `pstack`（作者 poteto / Lauren Tan，MIT）可借鉴 skills；`promoted-to：—`。
   - 背景：用户问 pstack 中哪些 skill 可优化现有流程/提升任务执行效率；调研 40+ skills / 22 playbooks / principles / docs，来源署名 poteto（Lauren Tan），LICENSE MIT（Copyright (c) 2026 Lauren Tan）；需记录可借鉴、按需、不采纳、许可署名规范与未决。
   - 候选选项（含权衡）：
     - A 只记录不采纳（零风险，不落地）；
     - B 优先吸收核心思想、按小任务改写进现有规程/角色内核/检查表（推荐：correct/encode-lessons-in-structure/reflect → 机制沉淀；prove-it-works/tdd/sequence-verifiable-units → 验收与修复；guard-context-window/subtract/laziness/reader-load → 上下文与减法；no-prose 定期瘦身；不整包搬运）；
     - C 整包安装/搬运 pstack skills 或引入 Cursor 机制（不推荐：pi-only、多模型/Cursor 命令/自动合并与人工闸门冲突、许可与维护负担）；
     - D 只借评审/分析类工具（interrogate/blast-radius/show-me-your-work/session-pickup 等）。
   - 倾向：推荐 B（核心思想改写 + 小步任务；按需 D；A 作为纯记录基线；C 不做）；引用原文/改写时须在文件内注明 `来源：cursor/plugins · pstack · 作者 poteto（Lauren Tan）· MIT` 并保留许可声明。
   - 决策：待拍（open）。
   - 未决：① 落地优先级与任务拆分；② 哪些改写进现有规程/角色公共内核/检查表 vs 新建 skill；③ 许可/署名注记位置（文件头 vs 统一 NOTICE）；④ 是否做 prompt eval 验证效果；⑤ 只读调研未覆盖全部 40+ skills/playbooks 的补齐程度。
   - 下一步：用户拍板选型 → 立项。
2. **research.md**（`.nao-fleet/discussions/D5-pstack-skills/research.md`，按 `templates/discussion/research.md.example`）：
   - 编号 D5 / 状态 open / 关联 / 结论摘要（pstack 定位=反 slop、少而高质、可验证、强原则驱动；最契合 NaoFleet 的：correct + encode-lessons-in-structure、reflect、prove-it-works + tdd + sequence-verifiable-units、guard-context-window、subtract/laziness/minimize-reader-load、no-prose；按需：interrogate/blast-radius/benchmark-checklist+explain-the-number/show-me-your-work/session-pickup·pause-safely/figure-it-out·multi-phase-plan/create-verification-skill；不照搬 Cursor 专属与自动合并/autopilot/never-block 原样/recall 跨仓转录/无审批大改）。
   - 来源（逐条带链接/日期 2026-12-30）：
     - 仓库 `https://github.com/cursor/plugins/tree/main/pstack`（README、LICENSE、`skills/`；作者 poteto / Lauren Tan；LICENSE MIT Copyright (c) 2026 Lauren Tan；README 署名 poteto）。
     - 重点文件路径示例：`skills/correct/SKILL.md`、`skills/principle-encode-lessons-in-structure/SKILL.md`、`skills/reflect/SKILL.md`、`skills/no-prose/SKILL.md`、`skills/principle-prove-it-works/SKILL.md`、`skills/tdd/SKILL.md`、`skills/principle-sequence-verifiable-units/SKILL.md`、`skills/principle-guard-the-context-window/SKILL.md`、`skills/principle-subtract-before-you-add/SKILL.md`、`skills/principle-laziness-protocol/SKILL.md`、`skills/principle-minimize-reader-load/SKILL.md`、`skills/interrogate/SKILL.md`、`skills/blast-radius/SKILL.md`、`skills/poteto-mode/playbooks/*.md`。
     - 说明：本次为目录浏览 + 精读约 20+ skills/部分 playbooks，未逐行读完 40+ skills 与全部 docs/harness/playbooks。
   - 适配三栏（列表/表格按模板）：逐项列 `做法 | 本仓适配点 | 代价/风险`：可直接借鉴（correct、encode-lessons-in-structure、reflect、prove-it-works、tdd、sequence-verifiable-units、guard-the-context-window、subtract/laziness/reader-load、no-prose）；按需（interrogate、blast-radius、benchmark-checklist/explain-the-number、show-me-your-work、session-pickup/pause-safely、figure-it-out/multi-phase-plan、create-verification-skill）；工程原则可浓缩（fix-root-causes、boundary-discipline、test-behavior-not-implementation、make-operations-idempotent、attack-the-premise、outcome-oriented-execution、migrate-callers-then-delete-legacy-apis）；不采纳/需改写（Cursor 专属 loop/subagents 模型路由/arena/swarm/automations/ketchup-video/setup-pstack、自动合并/autopilot、never-block-on-the-human 原样（需与开工确认/不可逆闸门协调）、recall 跨仓 transcript、全仓 no-prose/unslop 无审批大改）；引用许可规范（MIT + 署名 poteto/Lauren Tan + 来源链接；改写/引用文件头注明）。
   - 未检索到/局限：未逐一审阅全部 skills/playbooks；未做外部效果基准；适配效果需后续小任务验证。
3. **`task-idx.md`**：Discussions 段 D4 后追加 `- D5 · pstack（poteto）skills 调研与适配 · open · pm · — · discussions/D5-pstack-skills/`；不动 Tasks/Epics/快照。
4. 自查门禁：`check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `bash tests/t4/run.sh --case 06` / `--case 62` PASS（精确数字）· `bash .agents/scripts/nao-fleet.sh workbench acceptance D5` rc=0（notes ✅ research ✅ 缺产物 0 三 gate ✅）。全量勿跑。
5. 开 Draft PR 到 main（正文含「文档同步」节（仅讨论文档+索引）与 `Closes #591`），回执给 PR 号 + `acceptance D5` 摘要。
