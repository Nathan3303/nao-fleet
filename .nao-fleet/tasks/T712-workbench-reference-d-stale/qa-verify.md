# QA 独立验收 · T712 workbench 参考页 + stale 扫 D 讨论 + check 快照提醒

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/540-workbench-ref-stale-d` · 提交 `6294366` · PR #541（OPEN）· 验收前工作区干净（`git status --short` 空）
- 指针：`.nao-fleet/tasks/T712-workbench-reference-d-stale/prd.md` §五/§七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 T712（A 参考页 + B stale 扫 open D 讨论 + C check 快照 warn-only 探针）；全量 `npm test` / `test:t4:full` 归发版前，本轮不跑
- 测试计划（范围 / 风险 / 不测）：测参考页与 CLI/JSON 逐字一致性、侧栏与互链、user-view-check；stale D 各态夹具、只读与 `--all`；check 快照各态 warn-only 与变异自证；门禁与受影响回归。风险点：文档描述与实现偏差、warn 计数污染、stale 既有输出节回归、夹具污染真仓。不测：全量 `npm test`/`test:t4:full`（发版前）、视觉/UI 呈现（纯 CLI 与文档内容页，无独立视觉呈现改造）、业务表造数回滚（临时夹具，无业务表写入）
- 分层对齐：shell 函数/CLI 回归（case 94 · 06 · 62 · 95 · 96 · 36 · 53 · 54）+ 文档站 build / check:links + 文档用户视角检查；无 DB/网络层
- 数据通道：文件静态核对 + 命令/夹具 stdout 输出 + rc；无跨进程数据传递

## 结论

**放行**：AC1–AC5 全部 PASS；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --short`；`git log --oneline -3`；`git show --stat 6294366`；`git diff --name-status df80fec..6294366`
- `bash .agents/scripts/nao-fleet.sh check`；`bash .agents/scripts/nao-fleet.sh check -v`
- `npm run check:agents`
- `bash tests/t4/run.sh --list | tail -n +2 | wc -l`
- `bash tests/t4/run.sh --case 94` / `--case 06` / `--case 62` / `--case 95` / `--case 96` / `--case 36` / `--case 53` / `--case 54`
- `npm run docs:build`；`npm --prefix apps/document run check:links`
- `node apps/user-view-check/check.mjs`
- `bash .agents/scripts/nao-fleet.sh workbench -h`
- `bash .agents/scripts/nao-fleet.sh workbench acceptance T712 --json`；`... acceptance T650` / `T650 --json` / `D3` / `D3 --json`
- `bash .agents/scripts/nao-fleet.sh workbench draft issue T712` / `draft kickoff T712` / `draft dispatch T712 rd-infra`
- `bash .agents/scripts/nao-fleet.sh workbench release prep T712`；`... release verify 0.57.0`
- `bash .agents/scripts/nao-fleet.sh workbench stale`；`... stale --all`
- 用法错探针：`workbench`、`workbench stale --bad`、`workbench acceptance`、`workbench acceptance T650 --bad`、`workbench draft dispatch T712`、`workbench release verify bad`、`workbench release prep`、`workbench nope`
- `gh pr view 541 --json number,title,body,state,headRefName,baseRefName,url`；`gh pr list --head feat/540-workbench-ref-stale-d`
- 夹具与变异：用例 94 内置 stale D / check 快照夹具与 3 组 T712 变异自证；QA 另建独立临时夹具（临时 git 仓 + check 快照 6 态）并独立复跑「删 `check_snapshot_phase` 调用」变异（原 1 条提示 → 变异 0 条 → 还原 1 条）

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- `check`：`exit=0 · check: OK · roles=7 · files=130`；本仓零 `  ! 快照` 提示；`check -v` 可见明细 `  · 快照：.nao-fleet/task-idx.md 有 1 个任务行，当前阶段已填`
- `check:agents`：`exit=0`（tsc 零报错）
- 注册用例数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = 85
- `--case 94`：`exit=0 · PASS=340 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`（其中 `T712` 断言 51 条 PASS；含 3 组 T712 变异自证 9 条 PASS）
- `--case 06`：`exit=0 · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）
- `--case 62`：`exit=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 95`：`exit=0 · PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 96`：`exit=0 · PASS=270 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 36`：`exit=0 · PASS=33 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 53`：`exit=0 · PASS=30 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 54`：`exit=0 · PASS=31 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- 目标用例合计 8 例：`PASS=1425 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）
- 文档站 `build`：`exit=0`（`build complete in 3.89s`）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 校验 311 个资源属性 / 外链 0）
- `user-view-check`：`exit=0`（扫描 38 文件，未发现裸写机制路径；真实 init 夹具 24 项用户仓路径，`.agents/` 下 0 项）
- 函数清单：`functions.txt` 非注释行数 369 = 头 `total: 369`（T712 +3：`workbench_discussion_artifacts` / `workbench_discussion_gates_line` / `check_snapshot_phase`；`--case 06` 三向守恒 PASS）
- 变更规模：`git show --shortstat --oneline 6294366` = 10 文件，`+493 −19`（本轮 QA 仅新增本文件；不动功能代码）
- JSON 字段核对：`acceptance T712 --json` `exit=0`、单对象可解析、`schema=1`；顶层键 19 个（`schema,task,workflow,workflow_type,artifacts,gates,gates_line,pr,branch,archive,qa,qa_line,qa_summary,acs,ac_lines,ac_draft,usage,usage_summary,draft`）与参考页字段清单逐项一致；`qa` 子键 `line,summary,exit,pass,skip,degrade,note,fail`、`pr` 子键 `number,state,draft,mergeable,closes,summary,lines`、`branch` 子键 `current,task_branch,unpushed,workspace,summary,lines`、`archive` 子键 `task_idx,task_archive,summary`、`usage` 无记录时 `state=无记录`
- 用法错探针 8 条：均 `exit=2`、stderr 有提示（含指路）；`workbench -h` `exit=0` 含五模式用法与示例
- `release verify 0.57.0`：`exit=1`（``latest=0.60.0 · 目标=0.57.0`` 不通过，未输出「已核验」）；`release prep T712` `exit=0` 固定 5 节（发版说明 / 版本一致性 / PR 检查 / 门禁数字 / 归档·工作区）
- 只读自证：临时 stale 夹具运行前后 `git status --porcelain` 一致；真仓验收前后工作区干净（仅新增本任务文档提交）；夹具临时目录已清理，无业务表数据

## ③ 逐 AC 结论

- **AC1 PASS**：参考页 `apps/document/content/reference/workbench.md` 存在；侧栏 `参考手册` 含 `PM 工作台命令`（`config.mts:44`）；覆盖五模式（`acceptance [--json]` / `stale [--all]` / `release prep|verify` / `draft issue|kickoff|dispatch`）、退出码、状态标记（✅/❌/未核/无记录）与示例；`README.md:123` 与 `05-task-runtime.md:79` 互链，参考页回链 05-task-runtime；`workbench -h` 输出逐字对照通过；`acceptance --json` `schema:1` 字段与实跑 JSON 逐项核对一致；`user-view-check` `exit=0`。扫描用户视角：页面均以 `.pi/nao-fleet.sh` 或 `$NAO_SKILLS/.agents/...` 表述。
- **AC2 PASS**：独立临时仓夹具实测 `stale` `exit=0`、stderr 空：open 缺 `research.md` → `- D10 · 讨论目录缺 research.md`；open gate 未核 → `- D11 · 讨论 iteration gate 证据未核：options-and-tradeoffs, recommendation, open-questions`；open 缺 `notes.md` → 同时点名缺 `notes.md` 与 gate 未核；`decided`（D12）与 `dropped`（D13）零输出；无 discussions 目录零 D 命中；既有 `== 本地巡检 ==` / `== 在线复核 ==` 两节保留；未核/缺失不写成 ✅/通过；夹具 `git status` 不变；`--all` 由用例 94 夹具验证联动仓 open D 同样点名、decided 不报；本仓（D3 decided）`stale` 无 D 相关新增噪音，`--case 94` PASS（340/0）。
- **AC3 PASS**：独立 6 态夹具实测 `check`：快照区缺失 / 缺当前阶段行 / 当前阶段为空 / 占位「待填」→ 各恰 1 条 `  ! 快照` 提示且 `exit=0`，摘要仍 `check: OK · roles=7 · files=130`（不计 warn、无 `warn=`）；快照齐全 / Tasks 为空（空闲）→ 零提示；`-v` 明细可见；本仓零新提示；用例 94 覆盖 `—` 占位与 3 组变异自证（漏扫 D / 去 open 过滤 / 删探针调用），QA 独立复跑「删探针调用」：原 1 条 → 变异 0 条（rc 仍 0）→ 还原 1 条。
- **AC4 PASS**：`check` `exit=0`（roles=7 · files=130）· `check:agents` `exit=0` · `--case 94` PASS（PASS=340 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0）· 受影响既有用例 `06`/`62`/`95`/`96`/`36`/`53`/`54` 全 PASS（合计 8 例 PASS=1425 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2 白名单）· 文档站 `build`/`check:links` `exit=0` · `user-view-check` `exit=0`；未触发中止/降级。
- **AC5 PASS**：参考页字段/用法/退出码/状态标记与实跑输出一致（含 `-h` 与 JSON 字段）；`05-task-runtime.md` 已同步 stale 扫 open D 讨论说明；PR #541 正文含「文档同步」节与 `Closes #540`；归档行按设计待 PM 合并前提交（当前 `task-idx.md` 有 T712 进行中行，`task-archive.md` 尚无归档行）。非阻断备注：参考页称「有 workflow 声明时在后面追加 workflow 契约 节」，实测未声明时仍输出该节标题并标 `workflow：未声明（跳过契约核对）`（T650），`D<n>` 仅输出 workflow 契约节；属文案精度建议，不影响 AC1 要求的五模式要素与 AC5 字段/用法一致性，建议后续顺手精确化。

## ④ 未覆盖项与理由 · 发布建议

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PM 派单归发版前，本轮不跑；已知 `npm test` 含全量注册 85 例，本轮只跑目标 + 受影响 8 例（全 PASS）。
- 未覆盖：视觉/UI 呈现验收与用户验收清单 —— 不适用（本轮仅新增文档站 Markdown 参考页与侧栏条目、CLI 输出增强，无独立视觉/交互呈现改造；文档站由 build/check:links/user-view-check 覆盖）。
- 未覆盖：造数/探针类业务表回滚 —— 不适用（仅临时 git 夹具与临时目录，无业务表写入；临时目录已清理）。
- 残留风险：无阻塞残留；PR #541 待 PM 验收，归档行待 PM 合并前提交；上述 workflow 节文案精度备注为非阻断建议。
- **放行 / 不放行**：**放行**（交 PM 验收；无缺陷单）。
