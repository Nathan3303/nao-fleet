# QA 报告 · PR #328（T615 默认会话） + PR #327（T616 计数同步）

- 状态：已定稿（待 PM 验收） · 更新：2026-12-02 · Owner：qa
- 指针：Issue #324（T615）· Issue #326（T616）· 两 PR 均 base main `65fae6a`
- ① PR #328 实为分支 `fix/324-tui-default-session-rd @ fe213d1`（PM 给的 `fix/324-tui-default-session` 是修复卡 docs 分支 `d1405d2`，不含代码）② PR #327 = `feat/326-engineering-defaults-rd @ 73c767f`

## 结论

- **PR #328（T615）放行**；**PR #327（T616）放行**。
- 合并顺序：**先 #327，再 #328 rebase**（与 PM 定的一致）；`git merge-tree fe213d1 73c767f` 无冲突标记（两者在 `cases/06` 的 hunk 不相邻：T616 改 `CHECK_GOLD_LINE`，T615 改 exit-3 token 计数 8→9）。合并后须同时成立：`files=76`（T616）与 exit-3 旧面 token=9（T615）——`case 06` 两条断言各自覆盖。

## PR #328（T615 · 门禁 HEAD fe213d1）

自造替身环境（`herdr-double` + 私有 `XDG_CONFIG_HOME=/tmp/t615-qa/cfg`，base env 清空 `NAO_TERMINAL/HERDR_*/HC_*`；未复用 case 66 的脚本）：

- **用户现场等价 PASS**：`HERDR_ENV=1`、无 `HERDR_SESSION`、`HERDR_SOCKET_PATH=<cfg>/herdr/herdr.sock` ⇒ `status` rc=**0**（stderr 空；不再报 HERDR_SESSION）；`ensure rd-fe` rc=**0**（已拉起 pane）。
- **负控未松 PASS**：`HERDR_ENV=0` ⇒ rc=**3** + `HERDR_ENV=1 缺失`；`HERDR_SESSION='bad name!'` ⇒ rc=**3** + `不可用`。
- **防串台未松 PASS**：`HERDR_SOCKET_PATH=/somewhere/else.sock` ⇒ rc=**3** + `不在目标根 …（默认会话接受 …/herdr.sock 或 …/sessions/default/*）`。
- **命名会话回归 PASS**：`HERDR_SESSION=nao` + `<cfg>/herdr/sessions/nao/herdr.sock` ⇒ `status` rc=**0**。
- **check 三态 PASS**：默认会话 ⇒ `在 herdr 默认会话（未导出 HERDR_SESSION）…`；命名 ⇒ `✓ HERDR_SESSION=nao`；`HERDR_ENV=0` ⇒ `未在 herdr pane 内（HERDR_ENV≠1）…`；三者 rc=0。
- **用例**：`--case 66` PASS（10.7s）· `06` PASS（79.1s，NOTE=2 白名单）· `34` PASS（24.6s，NOTE=1）· `44` PASS（79.3s）· `45` PASS（28.6s）。
- **变异（自造）PASS**：副本把 `_term_herdr_require` 的缺省归一化撤掉（`${HERDR_SESSION:-}`）⇒ 同一「默认会话」env 下 `status` **rc=3** + `HERDR_SESSION= 不可用`（正是用户原报错）⇒ 第 1 项断言必红。
- 改动面：10 文件（`term-herdr.sh` +42/−?、`check.sh` 9、`cases/66` +88、`run.sh`、README/INSTALL/docs/台账）；无归档改动。

## PR #327（T616 · 门禁 HEAD 73c767f）

- **check PASS**：`bash .agents/scripts/nao-fleet.sh check` → `check: OK · roles=7 · **files=76**`、rc=**0**。
- **case 06 PASS**：`--case 06` → `RESULT: PASS`（80.3s，NOTE=2 白名单）。
- **反向变异 PASS**：`/tmp` 副本把 `CHECK_GOLD_LINE` 改回 `files=75` ⇒ `--case 06` **FAIL 2 项**（`P2④` / `P2-1③` 未包含 `…files=75`）⇒ 计数断言承重、非空转。
- 改动面 6 文件：新增 `.agents/common/engineering-defaults.md` + 4 张角色卡/PM 卡文案 + `cases/06` golden 75→76。

## 未覆盖与理由

- 两 PR 均未跑全量（按 PM 口径）：T616 纯计数/文案；T615 只触 `term-herdr.sh` 会话归一化 + `check` 文案 + 新用例，目标 66/06/34/44/45 已覆盖；main `65fae6a` 的 T613 全量 54/54 在上轮已绿。若发版前需要，我可补全量。
- 真 herdr server 的 `--session default`：以 herdr 替身覆盖（PM 已实测真 CLI 支持）；真机 app/TUI 串台未复现。

- 修订：2026-12-02 首版。
