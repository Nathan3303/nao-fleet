# T629 · v0.44.0 发布前置闸门报告（QA）

- 结论：**不放行**（按严格判据：`test:t4:full` rc=1，因 SKIP=1；0 FAIL / 0 DEGRADE / 0 非白名单 NOTE）
- 分支 `chore/354-release-0.44.0` @ `daa858d`（= origin）· PR #356 · 目标版本 0.44.0（MINOR）

**严格计数字独一行**：`SKIP=1 · DEGRADE=0 · 非白名单 NOTE=0`

## 一、命令与数字（我实跑）

| 项 | 结果 |
| :--- | :--- |
| `npm run test:t4:full`（第 2 次，26m20s） | rc=**1** · 用例 56（56 PASS / 0 FAIL）· 断言 **3561 PASS / 0 FAIL** · SKIP=**1** · DEGRADE=0 · NOTE=17（全白名单，非白名单 0）· `RESULT: FAIL（T4_REQUIRE_FULL=1 且 SKIP=1 + DEGRADE=0 >0）` |
| `bash tests/t4/run.sh --case 63`（复现用） | rc=0 |
| `npm run docs:build` | rc=0（build complete in 3.67s） |
| `bash .agents/scripts/nao-fleet.sh check` | rc=0 · `check: OK · roles=7 · files=100` |
| `npx tsc -p tsconfig.agents.json` | rc=0 |

## 二、主判据：SKIP=1 到底是什么

- 来源 = **用例 27（后端抽象层自检）段内 2 条 `[SKIP]`**（生产端点锚 / 生产端点快照）⇒ 汇总按「1 个用例含 SKIP」计 1。
- 原因行逐字：`本形态无 herdr TUI 生产端点（缺 HERDR_SOCKET_PATH 且缺 HERDR_SESSION；form=app）⇒ 渗透对照面不可判定`。
- 为什么被跳过：本会话跑在 **herdr desktop app** 形态（`HC_SCOPE` / `HC_TERMINAL_ID` / `HC_TERMINAL_SOCKET` 在场，`HERDR_ENV` / `HERDR_SESSION` / `HERDR_SOCKET_PATH` 缺）⇒ 用例只读形态键判 `form=app`；它没有「herdr TUI 的**生产**端点」可做零渗透对照面，于是段内 SKIP（**不是**整个用例没执行：该例 46+ 条断言照常跑，且自身收口断言要求 app/none 形态**恰 2 条** SKIP）。
- 结论：该 SKIP 在本宿主上**恒为 1**，是设计内的能力缺省，不是代码缺陷；但严格档「SKIP 计数必须 0」在 app/none 宿主上**必然失败** —— 要拿 SKIP=0 需在 `HERDR_ENV=1` 且有可读 `HERDR_SOCKET_PATH` 的 herdr TUI 宿主上复跑（我不会伪造该环境）。

## 三、第 1 次全量的 5 条 FAIL（已判为不可用数字）

- 现象：第 1 次 `test:t4:full` 报 5 条 FAIL，全在用例 63（E11 段）；`--case 63` 单跑 rc=0。
- 证据链：该次缓存目录**出生时间 07:34:44**（开跑 07:09:44）⇒ 运行中途被清空并重建；`case-01…63.log` 全部丢失，只剩 64–67；用例 63 的夹具随之消失（`bash .pi/nao-fleet.sh` → rc=127）。重建点 = 用例 64 首行的 `mkdir -p "$T4_CACHE_DIR/..."`。
- 连带后果：日志丢失使该次汇总 `SKIP=0 · NOTE=0` 成为**假读数**（第 2 次才给出真实值 SKIP=1 / NOTE=17）。
- 触发者未定位（第 2 次未复现，56/56 日志在位）⇒ 建议另立 harness 任务（「全量中途 cache 目录被清空」）；在此之前，长跑的 SKIP/NOTE 读数需与 `case-*.log` 逐例在位一致才可信。

## 四、附验逐条

1. **`docs:build`** —— rc=0，3.67s（站点工程可构建）。
2. **文档同步与实况一致** —— `README.md:87` 有 `.pi/nao-fleet.sh tasks status` 一行、`:92` 有「停电、崩溃、会话全没了之后」段；`apps/document/content/quickstart/troubleshoot.md` 有「## 断电、崩溃、会话全没了」（19 行）。抽查：`quickstart/fleet.md`（check→ensure→close 三步流程）、`quickstart/logs.md`（logs 专属）、`index.md`（首屏仅 check/ensure）均未被 `tasks` 变更影响；全站无「所有命令」清单页 ⇒ PR 的「站点其余页面无需更新」成立。**但** README 那句「详情见 docs/INSTALL.md」落空：INSTALL.md 有 logs / check / close / ensure 各段，**无 `tasks`** ⇒ 指针需改为站点排错页或补 INSTALL 段（P3）。
3. **发版说明合规** —— 状态行「**待核验**」✔；「技术细节（可略过）」之前正文无任务编号 / Issue / 哈希 / 文件名 / 函数名 / 测试数字（这类只在状态行与 :24 技术细节段，状态行属元数据豁免）✔；正文无表格 ✔；无绝对家目录路径 ✔；同版本落盘唯一 + `docs/README.md` 版本段有 v0.44.0 一行 ✔。正文点了 `nao-fleet.sh tasks`（与 v0.43.0 正文点 `.pi/settings.json` / `pi install` 同口径，判合规）。
4. **版本号一致性** —— `package.json` 0.44.0；`package-lock.json` 根 `version` 与 `packages[""].version` 均 0.44.0；diff 仅 2 行版本字面量（0.35.0 → 0.44.0），**零依赖变更** ✔。

## 五、发布建议

**不放行**（严格判据未满足：SKIP=1）。两条路，任选且需 PM 拍：
1. 在 **herdr TUI 宿主**（`HERDR_ENV=1` + 可读 `HERDR_SOCKET_PATH`）复跑 `npm run test:t4:full`，取 SKIP=0 后再放行；
2. 或由 PM 明确把「case 27 在 app/none 形态的 2 条设计内 SKIP」列为发布豁免并改 `test:t4:full` 的判定口径（属门禁改动，需另立任务，不在本 PR 偷偷放宽）。
附：P3 指针（README → INSTALL.md 无 tasks 内容）建议同批修；harness「中途 cache 清空」建议另立任务。其余轴（0 FAIL / 0 DEGRADE / 0 非白名单 NOTE / docs:build / check / tsc）全绿。
