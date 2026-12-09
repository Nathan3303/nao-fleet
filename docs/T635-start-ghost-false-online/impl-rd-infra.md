# T635 实现报告 —— `start` 假在线 / 就绪门不识别退出 / `close` 同名歧义不按仓过滤

- 状态：待验收 · 更新：2026-12-09 · Owner：rd-infra
- 指针：Issue [#379](https://github.com/Nathan3303/nao-fleet/issues/379)（`fix` 通道 ⇒ PRD 豁免，3 字段以 Issue 为准）· 台账 `docs/tasks-state.md#T635` · 门禁用例 `tests/t4/cases/69-start-ghost-false-online.sh`

## TL;DR

- **结论**：三处判定各回到「真值」——`start` 只认 `term_liveness` 的 `online`；就绪门见到 `state=finished` / `exit_code` 立即判失败并打印屏幕末尾；`close` 的同名候选先按本仓锚过滤。
- **影响**：行为只在本该报错/本该拉起的路径变化；无数据结构、无契约、无迁移 ⇒ `git revert` 单条可退。
- **未做（范围外）**：`herdr` TUI 侧同名歧义不动（Issue 只报 app 后端；TUI 的 `term_liveness` 已按 workspace 过滤）。

## 变更清单（1 用例 + 3 处函数 + 夹具）

- `ensure.sh` `cmd_start`：幂等判据由「快照第 2 列 `state != unknown`」改为 `term_liveness pm "$PWD"` 的**首列 verdict**；只有 `online` 跳过，`ghost/dead/absent/mismatch/unknown` 与读不到一律继续走到 ensure。
- `term-app.sh` `_term_app_wait_ready`：轮询内若 `state=finished` 或 `exit_code` 非空 ⇒ 立即返回失败，`hc read <addr>` 取末 10 行打到 stderr，文案「进程已退出（… exit=…）」；读不到屏幕时点名「读不到该终端屏幕」并给处置。5s 超时分支原样保留。
- `term-app.sh` `_term_app_reclaim`：`_term_app_find_by_name` 的命中**先按 `repo`（本仓锚）过滤**（`cwd` 或前台 cwd 落在锚内才留），否则报「未发现本仓 app 终端（场内有 N 个他仓同名终端）」并 rc=0；读不到终端信息时**保留**候选（fail-closed）。
- `tests/t4/fixtures/hc-double/hc`：新增 `hc read` 回放、`run_exit_after_ms`（时间驱动的启动即退出 + `flip_ns` 时间戳）、`get` 输出可选 `exit_code`。
- `tests/t4/cases/69-*.sh` + `run.sh` 登记（`CASE_IDS`/`CASE_TITLES`/`FAST_SKIP_DOUBLE`）。

> 三处缺陷原本都在 app 句柄层：Issue 点的 `close.sh` 候选层（`_close_in_anchor` / `_pids` 收集）**本来就按锚过滤**（`close.sh:238-247`），同名歧义的实际收敛点在 `_term_app_reclaim`；对该层过滤才是修复，改 `close.sh` 会是空操作。

## AC 结论（可测判据）

- **AC1**：残留 `pm`（name=pm / cwd=本仓 / `state=finished`）⇒ `start` 不打印「PM 已在线」，并真调 `ensure pm`（替身 `run` 日志恰 +1 条）。**通过**
- **AC2**：启动后 1.2s 退出（exit=1）⇒ 失败、stderr 含屏幕原文 `Tool "web_search" conflicts with another tool`；**检测延迟 104ms**（阈值 ≤2000ms；多轮 100–232ms）；另由 **AC2c**（`state=live` + `exit_code` 非空）单独覆盖析取的另一半。**通过**
- **AC3**：本仓 1 个 `pm` + 他仓 1 个同名 `pm` ⇒ `close pm` rc=0，回收本仓那个、他仓**不动**，不报「同名命中多个」。**通过**
- **AC4**（负控）：真在线 ⇒ 仍打印「PM 已在线」并跳过（`run` 条数不变、终端数不变）。**通过**
- **AC5**：先红后绿，见下。

## 三段证据 + 五态 wired

- **红（修前）**：`bash tests/t4/run.sh --case 69` ⇒ `RESULT: FAIL`（36 PASS / 24 FAIL，补齐 AC2c/M4 后的最终用例版本）· 关键红点：`AC1 …不得打印「PM 已在线」（不应包含: PM 已在线）`、`AC2 检测延迟：期望 ≤2000ms，实测 8000ms`、`AC3 close pm rc=0（期望=0 实际=1）`。
- **绿（修后）**：同命令 ⇒ `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）`（56 PASS / 0 FAIL；红态同跑 36 PASS / 24 FAIL）· `AC2 检测延迟 … 104ms`（多轮 100–232ms）。
- **五态**：成功（AC1/AC3/AC4）· 失败有输出（AC2 屏幕原文）· 失败无输出（AC2b 读不到屏幕仍 129ms 判失败）· 无凭据（缺 `HC_TERMINAL_ID` ⇒ rc=3 + 指路 + 零终端）· 超时（`ready=never` ⇒ 仍走 5s 超时分支，不误报退出）。五态全 PASS，无 FAIL/中止。
- **变异自证**（只在 `$T4_CACHE_DIR` 副本上做，仓库脚本 md5 前后一致）：M1 `ensure.sh` 判据改错 ⇒ 复现「PM 已在线」+ 零 `run`；M2 `term-app.sh` finished 分支改空 ⇒ 等满 5s 报「就绪门超时」；M3 `term-app.sh` 仓过滤改空 ⇒ 报「同名命中多个」；M4 只删 `exit_code` 半条（保留 finished 半条）⇒ AC2c（`state=live` + `exit_code` 非空）退化成 5s 超时必红 —— 析取两半各自有守。

## 门禁与回归

- `bash .agents/scripts/nao-fleet.sh check` ⇒ rc=0（`files=100` 未变）。
- 受影响用例单跑全绿：`--case 06`（静态契约，NOTE=2 白名单）· `--case 44`（app 后端替身）· `--case 52`（close 假成功）· `--case 68`（`start`）。
- 全量 `npm test` 由 QA 在验收轮执行（本单未跑，口径见 `AGENTS.md`「测试执行只归 QA」）。

## 风险 / 回滚

- 风险：`term_liveness` 读不到时 `start` **不再**跳过而会走到 ensure ⇒ 多一次拉起尝试（比「静默跳过」安全侧）。已由 AC1 覆盖。
- 回滚：`git revert <merge sha>` 干净退，无数据迁移、无契约变更。

## 复核

- 单人自审（本仓 `fix` 通道小改动）：理由 = 改动面仅 3 个函数 + 1 用例，QA 在最终 HEAD 独立复跑用例 69 与受影响例；PM 不跑测试套件，另按 Issue 原始步骤复现现象；日期 2026-12-09；自审声明 = diff 逐行自查，未夹带重构/格式化，未触碰其它模块与未提交文件。
