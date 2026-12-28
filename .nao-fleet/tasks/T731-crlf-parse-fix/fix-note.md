# 修复说明 · T731（CRLF 任务索引仓解析失败）

- 状态：待确认 · 更新：2026-12-28 · Owner：rd-infra
- 指针：`kickoff.md` · `repro.md`（同目录）· `qa-verify.md`（QA 验收时补齐）

## 现象

下游仓把任务层文本按 `.editorconfig` 存成 CRLF 后，任务命令按索引读取任务目录时目录末尾带 `\r`：`tasks brief T883` 报 `任务目录不存在: tasks/T883-cleanup-def167/`，`ensure --task` 因任务上下文包生成失败而中断，`workbench acceptance T883` 报 `未核（任务目录不存在：T883）`；同一索引为 LF 时全部正常。

## 复现

- 步骤、命令与真实输出见同目录 `repro.md`。
- 最小复现：在 `/tmp` 临时仓复制任务层后，仅对 `.nao-fleet/` 文本执行 `sed -i 's/$/\r/'` 转 CRLF，再运行 `tasks brief <任务号>` / `workbench acceptance <任务号>`；修复前报「任务目录不存在」，修复后与 LF 逐字同结果。

## 根因

- `tasks-index.sh` 的 `tasks_index_parse` / `tasks_index_parse_archive` 用 `awk` 按行解析索引，`trim()` 只去空格/Tab，未去行尾 `\r`；`tasks/T…/\r` 导致 `[[ -d ]]` 判不存在，归档目录同样受影响。
- 任务层其它直接按行读取的入口（`tasks.sh` 的 `deps.md`/标题/`workflow.txt`/brief 段、`workbench.sh` 的 AC/notes/release notes/draft/feedback、`check.sh` 的快照探针、`session.sh` 的 legacy 台账分类）在 `awk` / `read` / `sed` / `grep` 中残留行尾 `\r` 或依赖行尾锚点。
- 原有回归夹具只有 LF，未覆盖 CRLF 输入。

## 改动点

- `.agents/scripts/fleet/lib/tasks-index.sh:30,33,75,77` —— 索引与归档 `awk` 逐行 `sub(/\r$/, "", $0)`，`trim()` 兼容行尾 `\r`；目录字段恢复为无 CR 路径。
- `.agents/scripts/fleet/lib/tasks.sh:28,30,506,508,606,735,794,828,830` —— legacy 台账与 `deps.md` 解析去 CR；任务标题、`kickoff.md` 目标、`prd.md` 兜底目标、`brief.md` 分节读取去 CR（`workflow.txt` 既有去 CR 保留）。
- `.agents/scripts/fleet/lib/workbench.sh:688,689,979,1242,1252,1308,1315,1595,1596,1687,1767,1847-1857` —— acceptance 的 AC 行、stale 的 notes 状态与 release notes 头、draft 的 AC 范围/TL;DR/优先级/feedback 标题、notes lint、release prep 读 release notes 均在行解析前去掉行尾 CR。
- `.agents/scripts/fleet/lib/check.sh:308-321` —— PM 接续快照探针的 Tasks 计数与「当前阶段」读取去 CR。
- `.agents/scripts/fleet/lib/session.sh:309` —— legacy 任务状态分区解析去 CR。
- `tests/t4/cases/97-crlf-task-layer.sh`（新增）与 `tests/t4/run.sh`（登记用例 97）—— LF/CRLF 同结果夹具、字段无 CR、只读不写回、去 CR 逻辑变异必红。
- `docs/INSTALL.md:266`、`apps/document/content/advanced/nao-fleet.md:31` —— 文档同步：任务层文本解析兼容 LF/CRLF（只读忽略行尾 CR，不改写输入文件）。

## 为何不改别处

- 只在各读取入口做只读归一化，不写回、不自动转码输入文件；不碰 `workbench`/`tasks` 的输出契约、退出码与既有 LF 行为（`sub(/\r$/)` 与 trim 对 LF 是 no-op）。
- 不改 workflow 定义、角色卡、历史任务、讨论、发布说明、`product.md`；未新增顶层函数，`fleet/functions.txt` 与 `.agents` 文件数不变。
- 未在写入侧做全仓换行转换：下游仓可能有 CRLF 约定，转换输入文件会破坏其格式/产生无关 diff。

## 回归证据

- 新增用例 `tests/t4/cases/97-crlf-task-layer.sh`：`RESULT: PASS · PASS=144 · FAIL=0 · SKIP=0`；覆盖 `tasks status/brief/ready/blocked/memory/land`、`workbench acceptance/stale/draft issue/release prep`、`check -v` 快照探针、`ensure --task` 同源 `build_system_prompt`、`ready --json` 的 CRLF `workflow.txt` 识别；LF 与 CRLF 的 rc/stdout/stderr 逐字一致且输出无 CR；跑完 git 工作区干净、CRLF 文件保留 CR（不写回）。
- 变异/失败演练：克隆 scripts 后删去 `tasks-index.sh` 的去 CR 逻辑 ⇒ CRLF 夹具 `tasks brief T1` rc=1 并复现 `任务目录不存在`，`workbench acceptance T1` 复现 `任务目录不存在`；原脚本复绿。
- 既有触及用例：67 PASS（95）· 79 PASS（29）· 81 PASS（129）· 82 PASS（78）· 87 PASS（13）· 94 PASS（782）· 95 PASS（151）· 96 PASS（270）· 06 PASS（401）；`check` rc=0（`check: OK · roles=7 · files=135`）· `npm run check:agents` rc=0 · `docs:build` / `check:links` rc=0 · `user-view-check` rc=0。

## 回滚与影响面

- 回滚方式：`git revert` 本任务提交（仅脚本读取归一化 + 用例 + 文档）。
- 影响面：所有读取 `.nao-fleet` 任务层的入口（`tasks` 系列、`ensure --task`、`workbench`、`check` 快照/索引校验、legacy 台账状态分类）；输入文件格式与输出契约不变，无需数据迁移。
