# QA 独立验收 · T705 workflow 可检查（workflow.txt 声明 + workbench 契约核对）

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/525-workflow-check` · HEAD `c99cbca` · 工作区干净（验收开始时 `git status --porcelain` 为空）
- 指针：`.nao-fleet/tasks/T705-workflow-check/prd.md` §五 / §七（AC1–AC5）
- 派单范围：独立验收 T705；全量 `npm test` 归发版前，本轮不跑

## 结论

**放行**：AC1–AC5 全部 PASS，无缺陷、无阻塞残留。全量 `npm test` / `test:t4:full` 按派单未跑（归发版前）。

## ① 跑了什么命令（逐字）

- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `bash tests/t4/run.sh --case 94` / `--case 95` / `--case 96` / `--case 06` / `--case 62`
- 文档站：`npm run docs:build` · `npm --prefix apps/document run check:links` · `node apps/user-view-check/check.mjs`
- 真仓只读自证（前后 `git status --porcelain`）：
  - `NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench acceptance T705`
  - `bash .agents/scripts/nao-fleet.sh workbench draft kickoff T705`
  - `NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench stale`
- 代码/文档核读：`git show c99cbca --stat`、`git diff --name-only 0e9b7e3 c99cbca`、`workbench.sh` / `help.sh` / `functions.txt` / 用例 94/96/06 / `deliverable-docs.md §十` / `nao-fleet-workflow/SKILL.md` / `05-task-runtime.md` / `README.md` diff

## ② 实测数字（HEAD `c99cbca`，工作区干净）

- `check`：rc=0；`check: OK · roles=7 · files=128`
- `check:agents`：rc=0；`tsc -p tsconfig.agents.json` 无错
- `--case 94`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`；断言 133 PASS / 0 FAIL
- `--case 95`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`；断言 126 PASS / 0 FAIL
- `--case 96`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`；断言 201 PASS / 0 FAIL
- `--case 06`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）`；断言 399 PASS / 0 FAIL（NOTE 为既有 static-contract 白名单两条）
- `--case 62`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`；断言 196 PASS / 0 FAIL
- 文档站 `build`：rc=0；`build complete in 4.41s`
- `check:links`：rc=0；`扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处`
- `user-view-check`：rc=0；`扫描 37 个文件，未发现裸写机制路径（rc=0）`
- 真仓只读自证：acceptance/stale/draft rc=0；运行前后 `git status --porcelain` 均为空；验收前 T705 缺 `qa-verify.md` 时 acceptance 输出 `- qa-verify.md：❌ 缺失` + `缺产物：1 个`，stale 点名 `- T705 · 任务目录缺 qa-verify.md`；本报告落盘后复验 acceptance 输出 `缺产物：0 个`、stale 不再点名 T705
- 变更文件清单（10 个，仅实现/文档/用例，未含 `.agents/workflows.yaml` 与 `.agents/prompts/` 角色卡）

## ③ 逐 AC 结论

- **AC1 PASS**：`workbench_workflow_info` 读取任务目录 `workflow.txt`（trim 首尾空白/空行、忽略 CR），经 `workflow_effective_rows`（内置 + overlay）匹配类型并取 artifacts/gates。`workbench_acceptance` 在既有 7 节（PR / 分支 / 归档 / QA 门禁 / AC 列表 / 用量 / 验收评论草稿）之后追加 `== workflow 契约 ==`：`类型：<type>`、逐 artifact `- <文件>：✅ 存在 / ❌ 缺失`、`gates：...`、`缺产物：<n> 个`；缺产物 rc 仍 0。用例 94 夹具覆盖 `docs` 全产物与 `feat` 缺 `qa-verify.md`（实测 `缺产物：1 个`、`❌ 缺失` 且不写成存在）、空白包裹 `docs` 归一；真仓 `acceptance T705` 输出 `类型：feat` / 三项 artifact / `gates：qa-verify.md, check` / 缺产物计数随文件出现变化。
- **AC2 PASS**：`workflow.txt` 缺失或全空白 ⇒ `workflow：未声明（跳过契约核对）`，不猜类型（`^类型：` 计数 0）；未知类型（`bogus`）⇒ `workflow：未核（未知 workflow 类型：bogus）`，不写成 ✅/通过；两者 rc=0，用法错误仍 rc=2（用例 94 既有用法断言 PASS）。用例 94 对两态均有断言并含变异自证（将 ❌ 缺失改写为存在、去掉「未核」文案后原断言必红）。
- **AC3 PASS**：`workbench_stale` 对台账进行中/待验收任务：合法声明类型按 artifacts 逐项点名缺失（夹具 `T951 · 任务目录缺 qa-verify.md`，不缺的 `kickoff.md`/`prd.md` 不误报）；未声明类型不按 workflow 报缺失（`T952` 无 workflow 缺失项）；未知类型恰报一条 `T953 · 未知 workflow 类型：bogus`；齐产物/空白包裹声明不报缺。`draft kickoff|issue|dispatch` 声明类型时输出 `workflow：feat（必需产物：…；gates：…）` 且既有字段/固定末句/派单三段不回归；未声明不输出 `workflow：` 行、维持原骨架；未知类型输出 `workflow：未核（未知 workflow 类型：nope）`；rc 均 0。用例 94/96 覆盖并含 stale/draft 变异自证。
- **AC4 PASS**：全部新增逻辑只写 stdout（`workbench_workflow_info` 及各命令无文件写入、无 gh 写调用）；用例 94/96 以 `git status --porcelain` 前后快照 + gh/intercom spy 计数 0 断言只读，含连跑两次一致性（确定性）；真仓 acceptance/stale/draft 前后工作区均空。既有 acceptance 7 节、stale 巡检、release verify（用例 95）、draft 既有输出字段不回归，相关用例全部 PASS 无中止。
- **AC5 PASS**：`check` rc=0、`check:agents` rc=0、用例 94/95/96/06/62 全 PASS、文档站 `build`/`check:links`/`user-view-check` rc=0；`deliverable-docs.md §十`、`nao-fleet-workflow/SKILL.md`、`05-task-runtime.md`、`README.md`、`help.sh` 均同步 `workflow.txt`/workflow 契约说明；`functions.txt` 头 total 361、新增 `workbench_workflow_info` 登记、case06 计数与负控（360→361）同步；diff 未触碰 `.agents/workflows.yaml` 定义与角色卡。

## ④ 未覆盖项与理由 · 发布建议

- 未覆盖：全量 `npm test` / `test:t4:full` —— 按 PM 派单「归发版前，本轮不跑」；已跑目标/受影响用例 94/95/96/06/62 与全范围静态/文档门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅 shell CLI 只读输出、文档与测试变更，无视觉呈现）。
- 未覆盖：真实外部网络/平台写操作 —— 不适用（只读功能，已用离线模式与 spy 验证无写调用）。
- 非阻塞观察：`workbench_workflow_info` 对不可读 `workflow.txt` 归入 unknown 并输出「未知 workflow 类型：（workflow.txt 不可读）」，口径略粗但满足「不写成通过」；多行内容以 `/` 拼接后按未知类型处理，与 PRD「多行 → 异常口径」一致。
- 发布建议：放行交 PM 验收；无缺陷单，无需回归重跑。
