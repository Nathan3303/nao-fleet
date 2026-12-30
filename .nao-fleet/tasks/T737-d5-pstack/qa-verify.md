# QA 独立验收报告 · T737（记录讨论 D5 · pstack skills 调研与适配）

- 状态：已定稿 · 更新：2026-12-30 · Owner：qa
- 指针：`.nao-fleet/tasks/T737-d5-pstack/kickoff.md`（docs workflow，无 prd.md）
- 被测：分支 `feat/591-t737` · 提交 `f6569b3`
- 派单范围：独立验收 T737 交付（notes.md / research.md / task-idx.md D5 行 + `workbench acceptance D5` + 门禁精确数字）；范围外：全量测试（归发版前）、归档行提交（归 PM 合前）、任何代码/脚本改动。
- 派单作用域与变异：断言作用域 = notes/research 要点逐条对 kickoff + 署名/许可 + 索引行 + acceptance D5 + 各门禁 rc；无代码改动。变异自证由门禁用例内建负控承担：`--case 06` 变异组（#93/AC5 复刻断言翻红、#96 变异自证、T572 演练 ①②③ 等）均命中；`--case 62` 变异组（变异①闸门前置、②清单加项、③删 -h 分派、④灌入他命令特征串、⑤灌入顶层全文）均命中。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：notes/research 模板字段齐全；署名 poteto（Lauren Tan）/ LICENSE MIT（Copyright (c) 2026 Lauren Tan）/ 仓库链接与重点路径；局限（未逐行读完 40+ skills/playbooks）如实记载；可借鉴/按需/不采纳清单与引用规范逐条对 kickoff；不编造来源。
  - AC2：`task-idx.md` Discussions 段仅新增 D5 一行（D4 后，`open`，格式对齐）；Tasks/Epics/快照未动；`workbench acceptance D5` rc=0（notes/research ✅ · 缺产物 0 · 三 gate ✅）。
  - AC3：门禁精确数字（check / check:agents / 文档站 build+check:links / user-view-check / t4 06·62）；`git show --stat f6569b3` 恰 3 文件；PR #593 正文含「文档同步」节与 `Closes #591`。
- 不测什么：全量测试 `npm test` / `test:t4:full`（按派单归发版前）；视觉/UI 呈现（不适用：纯文档）。
- 风险评估：文档类交付主要风险为内容失实或越界改索引/其它区；已通过逐条对 kickoff 静态核对 + `git show --stat`/diff 限定面控制。

## 分层对齐

- 本项目为 docs workflow，无单元/集成/E2E 代码分层；验收以静态内容核对 + 机制门禁命令为准。
- 各态断言：
  - 成功态（AC1/AC2/AC3 全绿）：PASS。
  - 缺失/失败态由门禁负控覆盖：`--case 06` 与 `--case 62` 内建变异负控均命中（见派单作用域与变异）。
  - 无凭据/超时：不适用（本地只读命令，无网络凭据）。

## 数据通道

- 文件静态核对（notes.md / research.md / task-idx.md / git show / gh pr view）+ 各门禁命令 stdout 与 rc；无跨进程数据传递，无需子 shell 场景验证。

## ① 跑了什么命令（逐字）

```bash
git log --oneline -3
git show --stat --oneline f6569b3
git diff 20a83d7..f6569b3 -- .nao-fleet/task-idx.md
gh pr view 593 --json number,title,body,headRefName,baseRefName,isDraft,state
bash .agents/scripts/nao-fleet.sh check
bash .agents/scripts/nao-fleet.sh workbench acceptance D5
npm run check:agents
node apps/user-view-check/check.mjs
npm run docs:build
npm --prefix apps/document run check:links
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
```

## ② 实测数字

- `check`：rc=0 · `check: OK · roles=7 · files=139`
- `workbench acceptance D5`：rc=0 · notes.md ✅ research.md ✅ · gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅ · 缺产物 0 个
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无报错）
- `node apps/user-view-check/check.mjs`：rc=0（扫描 40 个文件，未发现裸写机制路径）
- 文档站 `build`：rc=0（vitepress v1.6.4 build complete）；`check:links`：rc=0（扫描 127 个文件 html 41 · 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件）
- `tests/t4/run.sh --case 06`：RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（两份 static-contract，白名单命中 2）
- `tests/t4/run.sh --case 62`：RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `git show --stat f6569b3`：3 files changed, 148 insertions(+)
  - `.nao-fleet/discussions/D5-pstack-skills/notes.md` +51
  - `.nao-fleet/discussions/D5-pstack-skills/research.md` +96
  - `.nao-fleet/task-idx.md` +1
- `task-idx.md` diff：仅 Discussions 段 D4 后追加 `- D5 · pstack（poteto）skills 调研与适配 · open · pm · — · discussions/D5-pstack-skills/`（Tasks/Epics/快照无改动）
- PR #593（OPEN, Draft, base=main, head=feat/591-t737）：正文含「## 文档同步」节与 `Closes #591`

## 缺陷（闭环）

无。

## ③ 逐 AC 结论

- **AC1**：PASS —— notes.md 含 编号 D5 / 状态 open / 关联 / promoted-to — / 背景 / 候选 A–D 含权衡 / 倾向 B+按需 D / 决策待拍 / 未决 5 项 / 下一步；research.md 含 编号 D5 / 状态 open / 关联 / 结论摘要 / 来源（仓库链接、作者 poteto·Lauren Tan、LICENSE MIT Copyright (c) 2026 Lauren Tan、重点 skill 路径、未逐行读完 40+ skills/playbooks 局限）/ 适配三栏（可直接借鉴、按需、工程原则可浓缩、不采纳需改写）/ 许可署名规范 / 未检索到。可借鉴 11 项（correct、encode-lessons-in-structure、reflect、prove-it-works、tdd、sequence-verifiable-units、guard-the-context-window、subtract/laziness/minimize-reader-load、no-prose）、按需 7 组（interrogate、blast-radius、benchmark-checklist+explain-the-number、show-me-your-work、session-pickup/pause-safely、figure-it-out/multi-phase-plan、create-verification-skill）、不采纳项（Cursor 专属 / 自动合并 autopilot / never-block 原样 / recall 跨仓 / 无审批 no-prose·unslop 大改）与引用规范均逐条对齐 kickoff，无编造来源。
- **AC2**：PASS —— `task-idx.md` 仅 +1 行（D5 行位于 D4 后，状态 open，格式对齐）；Tasks/Epics/快照未动；`workbench acceptance D5` rc=0（notes ✅ research ✅ 缺产物 0 · 三 gate ✅）。
- **AC3**：PASS —— 上述门禁全绿并附精确数字；`git show --stat f6569b3` 恰 3 文件与交付一致；PR #593 正文含「文档同步」节与 `Closes #591`；归档行（task-idx 状态流转）待 PM 合前提交，不属 RD/QA 本轮改动。

## ④ 未覆盖项与理由

- 全量测试（`npm test` / `test:t4:full`）：按派单归发版前执行，本轮未跑。
- 归档行提交：归 PM 合前处理，本轮未核其已提交。
- 视觉/UI 呈现：不适用（纯文档交付）。

## 结论（放行 / 不放行）

放行。AC1–AC3 全部 PASS，门禁 check / docs-build / 目标用例 06·62 / acceptance D5 全绿且数字已核实；已知残留仅 PM 合前归档行与发版前全量测试（各有明确归口）。
