# T629 · Issue #354 终验报告（QA）

- 结论：**放行**
- 终验 HEAD `4415630`（= `origin/feat/354-ledger-redesign`）· PR #355 · 上一轮报告 `qa-report.md`（HEAD 内与工作区逐字一致，未改）
- 本轮只确认修复成立，不重做测试设计；上一轮 D1–D4 原始记录保留在同目录 `qa-report.md`。

## 一、环境与命令（我实跑，全量只一次）

- 工作区既有未提交 2 项（PM 改的 `docs/tasks-state.md` T629 行 + `docs/T628-…/` 未跟踪），判只读性时排除。
- 全量：`npm test`（空载）。缺陷复核：`bash tests/t4/run.sh --case 06`；真仓 `tasks status` / `status T629` / `status T000` / `stale`。
- 自建夹具（临时目录，仓根 `git rev-parse --show-toplevel`；台账走 `NAO_TASKS_STATE` 默认相对路径）：remote-only（clone 后无本地分支）/ local-only（黑洞 origin 未 fetch）/ 本地领先 origin 1 提交 / stale 孤儿分支。
- 判据承重复验用真用例函数：`t4_verify_functions_manifest`、`t4_scan_nao_terminal_default_probe`、`t4_assert_contains`（AC10 段）。

## 二、结果数字（我的那一次，非 RD 自跑）

| 项 | 结果 |
| :--- | :--- |
| `npm test`（27m32s） | rc=**0** · 用例 56（**56 PASS / 0 FAIL**）· 断言 **3561 PASS / 0 FAIL** · SKIP=1 · DEGRADE=0 · NOTE=17（全白名单）· `RESULT: PASS` |
| `--case 06` 单跑 | rc=**0** · `RESULT: PASS`（上轮 5 条 FAIL 全消） |
| 只读复验 | `tasks status` / `stale` / `status T629` 前后 porcelain + 台账 md5 逐字相同；`tasks.sh` 静态无写文件原语（`>` 仅 `>&2` / `>/dev/null`） |

## 三、四条缺陷复核：全部「已闭合」

### D1 门禁红（P0）→ 已闭合

- `--case 06` rc=0。
- 函数锚三向同源：`functions.txt` 行数 **280** = 头 `# total: 280` = 代码并集 **280**（`t4_verify_functions_manifest` 输出空）；清单末 16 行即 `T629 +16 tasks.sh`。
- 负控仍承重：我把头改成 `# total: 279` 后必红 —— `总数不符: 实际 280 ≠ 清单头 total 279` + `清单行数 280 ≠ 头 total 279`（两条都在，不是被删掉的空断言）。
- golden `files=100` 两处同源：单变量 `CHECK_GOLD_LINE` 被 P2④（`:928`）与 P2-1③（`:975`）引用；实测 `check` 首行为 `check: OK · roles=7 · files=100`；case 06 已无 `264` / `files=99` 残留。
- `env -u` 清零（按 grep 数，不信自述）：`grep -c NAO_TERMINAL tests/t4/cases/67-ledger-tasks.sh` = **0**；`t4_scan_nao_terminal_default_probe tests/t4/cases` 输出为空（块外 0 处）。用例里剩下的 `env -u` 只针对 `NAO_TASKS_STATE/FLEET/STASH_ROOT`。

### D2 证据层空字段左移（P1）→ 已闭合

- 修法：`tasks_ref_evidence` 输出改 **US（\x1f）** 分隔 + 三处 `IFS=$'\x1f' read`（TAB 属 IFS 空白，正是原左移根因）。
- 我独立重建原 bug 场景：
  - **A remote-only**（clone 后本地无 `feat/*`，原故障场景）：`origin/feat/354-x · ahead 3 · 已全部 push` + `最后：d10a8c6 2026-12-03 22:35:55 +0800 wip(354): step 3` ✔ 不左移
  - **B local-only**（未 fetch）：`仅本地 … · ahead 2` + `最后：a48d5bf … wip(354): step 2` ✔
  - **C 真·未 push**（本地领先 1 提交）：`未 push 1 个提交` + `最后：…` ✔（三态分支各自正确）
  - **D stale 反向发现行**：`origin/feat/t9999-probe · ahead 3 · 最后 d10a8c6 …` ✔（上轮是 `最后 —`）
- `unpushed` 为空确实走「已全部 push」（A / A2 两例），不再显示伪 `未 push <sha> <date> <subject> 个提交`。

### D3 文案（P3）→ 已闭合

- 真仓 `tasks status T000` ⇒ `tasks: 台账无 T000 行（看板共 2 个任务）`，rc=1，整句通顺且计数真实（台账 2 个任务行）。

### D4 AC10 判据（P2）→ 已闭合

- 断言比对的是**内容**：常量逐字 `| 任务号 | 状态 | 持有者 | 卡点 | 分支 |`；模板与 `docs/tasks-state.md` 注释均与 `$TASKS_HDR_BOARD` 比对；§十一 正文比字面量。
- 改一字必红（我用真断言函数在同路径副本上跑）：模板表头「卡点 → 阻塞」⇒ 仅该条 `[FAIL]`、其余 PASS、`RESULT: FAIL`；还原 ⇒ `RESULT: PASS`。
- PRD AC10 同步收紧为「唯一正文 + 复述逐字一致 + 由 cases/67 断言」（原「仅 1 处正文」不可达），与本轮判据一致。

## 四、未覆盖与残留

- AC2「断电五步实操 + 台账回填」仍不可机判（只验文档面）；`test:t4:full` 严格轴未单独跑（沿用 PM「`npm test` 一次」口径）。
- 残留观察（不阻断）：AC10 的 §十一 断言比的是硬编码字面量而非 `$TASKS_HDR_BOARD`（常量侧另有逐字断言兜底）；`check` 摘要「活批次 14 个」实为开工卡目录数（PM 已登记 `M20261203-ledger-live-count`，非本批缺陷）。
- 视觉 / UI：不适用。无绝对家目录路径。

## 五、发布建议

**放行**。按 MINOR 0.43.0 → 0.44.0 发布；合并由 RD 在 PM 授权后 `--squash` 执行（QA 不合并、不 push）。
