# QA 独立验收报告 · T733（记录讨论 D4 · Taste 决策习惯记忆）

- 状态：已定稿 · 更新：2026-12-29 · Owner：qa
- 指针：`.nao-fleet/tasks/T733-d4-taste-memory/kickoff.md`（AC1–AC3，docs 无 prd.md）
- 被测：分支 `feat/583-t733` · 提交 `1dea880bb4c5fb9d4325d273b92b4e61d23e8896`
- 派单范围：独立验收 T733（AC1 notes/research 模板与讨论忠实性；AC2 task-idx Discussions 登记与 `workbench acceptance D4`；AC3 门禁精确数字与 PR 元数据）；未跑全量（归发版前）、未改功能代码。
- 派单作用域与变异：断言作用域 = notes/research 关键要点逐条对照 kickoff 要点 1–2 + `task-idx.md` Discussions 行 + `workbench acceptance D4` 输出 + 各门禁 rc/stdout + PR #584 正文；无代码改动，故无代码变异组；对 `workbench acceptance D4` 的缺产物/缺 gate 反例未注入（docs 交付物静态核对，验收器自身已有用例覆盖）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=na

## 测试计划

- 测什么：AC1 两份讨论文档按模板齐全（notes：编号/状态 open/关联/背景/候选选项/倾向/决策待拍/未决/下一步；research：编号/状态/关联/结论摘要/来源/适配三栏/未检索到），并逐条核对 kickoff 背景、A–E 选项及权衡、共识要点、未决 1–7、下一步与「未做外部联网检索」；AC2 `task-idx.md` Discussions 段 D4 行格式与位置、提交 `1dea880` 文件范围、`workbench acceptance D4` 输出；AC3 `check`、`check:agents`、文档站 `build`/`check:links`、`user-view-check`、`--case 06`/`--case 62`、`git show --stat 1dea880`、PR #584 正文元数据。
- 不测什么：全量 `npm test` / `test:t4:full`（按项目约束归发版前/批次收尾）；视觉/UI 呈现（无 UI 改动，不适用用户验收清单）；归档行（PM 合前提交，不在本轮交付）。
- 风险评估：最高风险为讨论记录编造未讨论结论或来源、索引行破坏台账解析；以逐条对照 kickoff 全文 + `workbench acceptance D4` + `check`/文档站门禁缓解。

## 分层对齐

- 文档静态核对：notes/research 模板字段与要点对照 kickoff（文档层，纯文本证据）。
- 门禁与契约：`check`（机制/索引校验）、`workbench acceptance D4`（讨论产物与三 gate）、`check:agents`、文档站 build/links、`user-view-check`、T4 契约用例 06/62。
- 各态断言：成功 = 全部命令 rc=0、验收 notes/research ✅ 且三 gate ✅（PASS）；失败有输出 / 失败无输出 / 无凭据 / 超时 = 不适用（本轮为静态文档核对，无外部服务/网络/凭据调用，未构造失败注入）。

## 数据通道

- 文件静态核对 + 命令 stdout/rc；无跨进程数据传递（不涉及子 shell 自定义传值）。

## ① 跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash .agents/scripts/nao-fleet.sh workbench acceptance D4
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
node apps/user-view-check/check.mjs
npm run docs:build
npm --prefix apps/document run check:links
git show --stat 1dea880
git show 1dea880 -- .nao-fleet/task-idx.md
git diff main...HEAD --stat
gh pr view 584 --json body,title,headRefName,baseRefName,state,isDraft
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- `workbench acceptance D4`：rc=0 / `notes.md：✅ 存在` · `research.md：✅ 存在` · `gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅` · `缺产物：0 个`
- `case 06`：rc=0 · `RESULT: PASS` · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（NOTE 白名单命中 2 条：static-contract ×2）
- `case 62`：rc=0 · `RESULT: PASS` · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（NOTE 白名单命中 0 条）
- 文档站 `build`：rc=0（vitepress build complete in 4.84s）
- 文档站 `check:links`：rc=0（`✓ AC7 通过：扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件`）
- `user-view-check`：rc=0（`✓ 扫描 39 个文件，未发现裸写机制路径`）
- `git show --stat 1dea880`：3 files changed, 94 insertions(+) —— `notes.md` +52 · `research.md` +41 · `task-idx.md` +1，与交付一致
- `git show 1dea880 -- .nao-fleet/task-idx.md`：仅新增 `+- D4 · Taste 决策习惯记忆（用户与 PM） · open · pm · — · discussions/D4-taste-memory/`（位于 D3 后，第 84 行）
- 分支整体 `git diff main...HEAD --stat`：另含 PM 立项提交 `fd44ae1`/`e7546fd` 的 `kickoff.md`、`workflow.txt` 与 Tasks/快照台账行（非 `1dea880`）；`1dea880` 本身未动 Tasks/Epics/快照
- PR #584：`feat/583-t733` → `main`，state=OPEN，isDraft=true；正文含「## 文档同步」节与 `Closes #583`

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `notes.md` 头部含编号 D4 / 状态 `open` / 关联（2026-12-28 用户讨论）/ `promoted-to：—` / 类型；`## 背景`（`.nao-fleet/discussions/D4-taste-memory/notes.md:9`）覆盖 worker 跨会话失忆、PM 信息不对称、taste 系统参考；`## 候选选项（含权衡）`（:15）含 A–E 及代价；`## 倾向`（:23）覆盖 B 推荐、载体 `_shared.md`+`<role>.md`、双来源 `用户|PM`、候选/生效分离与生效条件、brief/ensure 注入、优先级/红线、防滥用四门槛+配额+单写者+校验+退役、主线关系、价值边界；`## 决策`（:36）写「待拍」；`## 未决`（:40）1–7 全；`## 下一步`（:50）齐全。`research.md` 含编号/状态/关联、`## 结论摘要`（`.nao-fleet/discussions/D4-taste-memory/research.md:7`）、`## 来源`（:13，仓内指针均实际存在：pm-operations/task-completion/mechanism-evolution/product.md/task-idx）并如实写「未做外部联网检索」、`## 适配三栏`（:27，三列表格）、`## 未检索到`（:39）；未发现编造的未讨论结论或来源。
- **AC2**：PASS —— `.nao-fleet/task-idx.md:84` 仅有新增 D4 行，格式与其他 D 行对齐、标题无多余分隔符；`1dea880` 仅动这两份讨论文档与 `task-idx.md` 一行，未动 Tasks/Epics/快照（分支前序 PM 立项提交的台账/快照变更不属 `1dea880`）；`workbench acceptance D4` rc=0，notes ✅ research ✅，缺产物 0，options-and-tradeoffs/recommendation/open-questions 三 gate 全 ✅。
- **AC3**：PASS —— `check` rc=0（roles=7 · files=135）· `check:agents` rc=0 · 文档站 build rc=0 / check:links rc=0（124 文件 / 319 属性）· `user-view-check` rc=0（39 文件）· `--case 06` PASS（PASS=401 · SKIP=0 · DEGRADE=0 · NOTE=2）· `--case 62` PASS（PASS=196 · SKIP=0 · DEGRADE=0 · NOTE=0）· `git show --stat 1dea880` 与交付一致 · PR #584 正文含「文档同步」节与 `Closes #583`；归档行待 PM 合前提交。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按项目约束本轮不跑，归发版前/批次收尾。
- 视觉/UI 呈现：无 UI 改动，不适用用户验收清单。
- 归档行：按分工由 PM 合前提交，本轮未核（非交付物）。

## 结论（放行 / 不放行）

放行。AC1–AC3 全部 PASS，门禁 `check=0 · docs-build=0`，讨论记录逐条忠实于 kickoff 且未编造来源；已知残留仅全量测试与归档行按约定分别归发版前/PM 合前。
