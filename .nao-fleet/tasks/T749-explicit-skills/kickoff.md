# 开工确认卡 · T749

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T749（Issue [#615](https://github.com/Nathan3303/nao-fleet/issues/615)） |
| 目标（一句话） | 落地 D7 两个显式触发按需技能：`in-your-own-words`（PM 显式复述确认）与 `show-me-your-work`（方案 A 只读汇报层），同步 D7 状态、指针、文档站 20 份、product 基线、测试计数与断言。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/验收/归档行随 PR/验收后广播 `card pm v58`<br>2. **`rd-infra`**：两新技能 + PM 卡 v58 + role-kernel 指针 + skills/README + D7 notes/index + 文档站 skills.md + product.md + tests 计数/断言 + 任务文件；开 PR（`Closes #615`）+ 合并<br>3. **`qa`**：独立验收 AC1–AC5 + 目标门禁 |
| AC 指针 | `.nao-fleet/tasks/T749-explicit-skills/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0（roles=7 · files=144）· `npm run check:agents` rc=0 · `workbench acceptance D7` rc=0 · `--case 06` / `61` / `98` / `42`（及触及）PASS · docs build/check:links rc=0 · user-view-check rc=0（41 文件）· 全量不跑 |
| 红线 | 不改其它角色卡（仅 PM 卡 v57→58）/其它技能/模板/检查表/文档页面（除 skills.md）/roles.yaml/workflows.yaml/scripts/bin/package.json/版本号/历史讨论 D1–D6/发布说明 · 不发布 · 不做方案 B / TSV / 持久 cursor / CLI / 脚本 / 运行时 / 新 config / 新 gate / 新 workflow · v1 不做 PM 通过 intercom 向 worker 发请求 · 不整包搬运 pstack 原文 · 两技能必须保留 MIT 署名 · RD 不自行广播（PM 验收后 `card pm v58`） |
| 设计类 | 不适用：机制按需规程/文档/指针/静态断言 |
| 用户确认结论 | **2026-12-31 用户确认「讨论记录更新完了就安排推进做 inyourownwords 和 showmeyourwoek」**（D7 设计边界已拍） |

## 交付要点

1. **新技能 `.agents/skills/in-your-own-words.md`**（按需扁平规程，frontmatter description；建议 ~25–40 行）：
   - 显式触发硬约束：仅用户明确要求「复述/确认理解/in-your-own-words」或明确告知 PM「你需要复述」时调用；**不**每次需求/开工自动复述、不设门禁、不主动在普通对话里调用；
   - 动作：PM 用自己的话（非照抄原话）复述用户目标、要解决的问题、关键约束/非目标、当前不确定点；只请用户确认（对/不对/哪里偏）；确认前不进入实现/派单/PRD；
   - 输出精炼（≤15–20 行，用户可读）；不编造用户未说内容；不确定点明确列出；
   - 署名：`来源：cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT`；非逐字复制。
2. **PM 可达指针**：`.agents/prompts/product-manager.md` 按需技能列表加一行 `in-your-own-words.md（仅用户显式要求复述/确认理解时读；不自动调用）`；frontmatter version 57→58、updated `2026-12-31`、行数 ≤180（当前 142），无其它删改。
3. **新技能 `.agents/skills/show-me-your-work.md`**（按需扁平规程，frontmatter description；建议 ~55–85 行，结构清晰）：
   - 显式触发：用户明确要求（“show me your work/汇报一下/昨晚跑了什么/给我看关键决策与证据”）；PM 显式要求 worker 汇报也算显式，但 **v1 不做 PM 通过 intercom 主动向 worker 发汇报请求**；不自动在收尾/每轮刷；
   - 默认范围锚点：当前会话本次请求之前的最后一条用户消息/确认（含“继续/确认”）的时间之后变更；可覆盖为任务号/时间窗/只报阻塞；无锚点或首次对话 => 标「当前任务/会话全量」，不假装自上次以来；worker 被 PM 显式要求时按 PM 给定窗口；
   - 证据源（只读）：任务目录 kickoff/prd/qa-verify/fix-note/defects、task-idx/task-archive、logs（`--audit`/`--raw`）、workbench acceptance、PR/commit（gh/git）、QA 报告、usage、会话上下文；
   - 全角色可用输出：worker 5–12 行（结论/关键决策+原因/证据/阻塞或未核/下一步）；PM 汇总 60–80 行（一句话结论+范围锚点/关键决策+为什么+证据指针/交付与验证含门禁数字与失败-SKIP-降级-未核/需决定-风险-阻塞/证据索引）；PM 只读持久产物/日志/worker 汇报文本汇总并保留来源；缺失写「未记录/未核」；
   - 纪律：只读、不编造、不把计划当完成、关键决策带出处（任务号/commit/PR/报告/日志时间点）、不泄露敏感值、不贴大段原始 JSON/日志（给路径/命令/行段指针）、用户可读少黑话；
   - v1 明确不做：TSV/决策轨迹/持久 cursor/CLI/脚本/运行时记录/自动触发/门禁；方案 B 后置；
   - 署名：`来源：cursor/plugins · pstack（skills/show-me-your-work）· 作者 poteto（Lauren Tan）· MIT`（汇报层改写，不逐字复制原 TSV 正文）。
4. **全角色可达指针**：`.agents/common/role-kernel.md` 加一行（如「用户显式要求汇报工作/查进展时读 @.agents/skills/show-me-your-work.md（显式触发，不自动）」）；不改任何角色卡 version；`skills/README.md` 登记两技能（显式触发/范围/署名；按需规程总数口径同步 20）。
5. **D7 记录同步**：`.nao-fleet/discussions/D7-pstack-followup-skills/notes.md`：status `open`→`decided`、`promoted-to：—`→`T749`；决策节追加 2026-12-31 用户确认推进实现（两技能落地为 T749；方案 A/显式触发/锚点/全角色/v1 不做 PM 经 intercom 请求 worker）；未决保留 why/how 后置、方案 B 后置、效果观察；保留 options/倾向/未决等 `workbench acceptance D7` 必需节；research 如需补日期/状态一致；`task-idx.md` Discussions D7 行改 decided（`- D7 · pstack 后续技能（显式复述与汇报类） · decided · pm · — · discussions/D7-pstack-followup-skills/`；promoted 列按 D5 约定保持 —）。
6. **文档站** `apps/document/content/skills.md`：按需规程 18→20（description/intro/标题/下面 N 份 全同步）；按需表新增两行（`$NAO_SKILLS/.agents/skills/in-your-own-words.md`：PM · 用户显式要求复述/确认理解时 · 目标/问题复述确认，不自动调用；`show-me-your-work.md`：全角色 · 用户显式要求汇报/查进展时 · 只读汇报关键决策/证据/阻塞，默认上次用户消息/确认后范围，v1 不 TSV/不 intercom 请求 worker）；用户视角、无内部黑话；如需文档站 build 检查。
7. **product.md 事实刷新**（≤120 行/10 章/无表格/版本仍 0.67.0）：按需读规程 18→20；现状能力补 1 条 T749（in-your-own-words 显式复述；show-me-your-work 方案 A 只读汇报层/显式触发/默认锚点/全角色/worker 5–12 行·PM 60–80 行/PM 只读持久证据汇总/v1 不 intercom 请求 worker/无 TSV·CLI·持久 cursor/署名）；文档站 `/skills` 20 份；变更记录追加 1 行（确认人用户确认 2026-12-31）；其它不改。
8. **测试/计数同步**：
   - files 142→144（新增 2 技能文件；不改其它 `.agents` 文件数量）：`tests/t4/cases/06-contract-guards.sh` `CHECK_GOLD_LINE` 改 files=144（注释追加 T749 +2）；
   - grep 全 tests 旧计数/版本：`142`、`18 份`、`按需读规程 18 份`、`pm|57|2026-12-30`、`skills.md` 扫描 token、product T747 断言 token（`skills 18 份`/`按需读规程 18 份` 等）→ 同步新值/新事实；`tests/t4/cases/98-taste.sh` 18 份/18→20；保留旧计数 ban（如 17 份）并更新到 19 份? 按实际检查；
   - case 61 加 T749 断言 + ≥2 组变异：两技能内容/触发边界/署名、范围/输出/v1 限制、PM 卡 v58 updated/行数/指针、role-kernel 指针、D7 decided/promoted-to、skills 20、product T749 事实/20 份；变异示例：改 in-your-own-words 去掉“仅显式/不自动”或删署名 ⇒ 必红；show-me 加“自动/每轮”或改“v1 intercom 请求” ⇒ 必红；PM 卡 version 未 bump ⇒ 必红。
   - 例数 87、functions 384 不变；不新增用例编号；不跑全量。
9. 自查并回执（精确数字）：`check` rc=0（roles=7 · files=144）· `npm run check:agents` rc=0 · `workbench acceptance D7` rc=0（notes/research ✅、三门 ✅、缺产物 0）· `--case 06` / `61` / `98` / `42`（及触及）PASS（记录断言/NOTE/变异）· docs build/check:links rc=0（精确文件/属性）· `node apps/user-view-check/check.mjs` rc=0（41 文件，若变化按实际）· `git diff main...HEAD --stat` 范围核对（仅 PRD 允许文件）· 两新技能行数/署名；PM 卡 v58/≤180 行；product≤120 行/10 章/无表格/版本 0.67.0。
10. 开 Draft PR 到 main（标题用户可读；正文含「文档同步」节 + `Closes #615`），回执 PR 号 + commit + 数字。PM 验收后广播 `card pm v58`（你**不要**自行广播），再授权合并。
红线：不改其它角色卡/其它技能/模板/检查表/文档页面（除 skills.md）/roles/workflows/scripts/bin/package/版本/历史讨论/发布说明；不发布；不做方案 B/TSV/运行时/CLI/新 gate/新 workflow；v1 不做 intercom 向 worker 请求；不复制 pstack 原文；保留署名；行数/计数守恒。
省 token：先读现有 skills/README、PM 卡、role-kernel、case 61/06/98 相关段，再写新文件与定点改测试。
三身份（可否/范围外/发现）与派单三段（数据通道/各态断言/作用域+变异）按要求回执。
回执经 intercom 发本会话；写在自己会话里的文字我看不到。
