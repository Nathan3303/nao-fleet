# T612 QA 验收报告 —— 后端形态自判（含 T611 / T610）

- 状态：已定稿（待 PM 验收） · 更新：2026-12-01 · Owner：qa
- 指针：`docs/T612-auto-backend/prd.md`（AC1–AC16）· `adr-auto-backend-detection.md` · `arch-review.md`

## 结论（首屏）

**放行，附环境 SKIP 说明**：HEAD `4d1a5f7` 两档实测 —— 默认档 `npm test` **rc=0（53/53 PASS，0 FAIL）**；full 档 53/53 PASS、0 FAIL，**rc=1 仅由 `T4_REQUIRE_FULL=1` 与 `SKIP=1` 触发**（`cases/32` 的 `form=app` 无 herdr TUI 生产端点，环境所致）。AC1–AC16 实测通过；4 条自造变异均按预期翻红。
- 环境 SKIP：本机 `NAO_TERMINAL=app` ⇒ `cases/32` 段内 2 条端点断言 `[SKIP]`（`缺 HERDR_SOCKET_PATH 且缺 HERDR_SESSION；form=app`）；TUI 形态应 SKIP=0。`DEGRADE=0`、`NOTE=18` 全白名单。
- 观察（非本单 AC）：`package.json` 仍为 `0.40.0`，PRD §八 首发 `0.41.0` —— 若版本 bump 属发布准备（PM chore(release)）则忽略，否则需补。

## 环境与命令

- worktree `/home/nathan/Projects/nao-skills-t612` · 门禁 HEAD **`4d1a5f7`** · **静默工作区**（两档前后 `git status --porcelain` 空；QA 报告落盘在门禁之后）。
- 依赖：`npm ci`（原 worktree 无 `node_modules`）。
- 默认档：`npm test` → **EXIT=0**（`/tmp/t612-npmtest.log`）。
- full 档：`T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`（= `npm run test:t4:full`）→ **EXIT=1**（`/tmp/t612-full.log`）。

## 全量分项数字

- 默认档：cases **53** · PASS **53** · FAIL **0** · SKIP=**1** · DEGRADE=**0** · NOTE=**18**；断言行 **3372**（PASS 3372 / FAIL 0）。`RESULT: PASS（SKIP=1 · DEGRADE=0 · NOTE=18 · NOTE白名单=18）`。
- full 档：cases **53** · PASS **53** · FAIL **0** · SKIP=**1** · DEGRADE=**0** · NOTE=**18**；断言行 **3372**（0 FAIL）。唯一失败行：`RESULT: FAIL（T4_REQUIRE_FULL=1 且 SKIP=1 + DEGRADE=0 >0 —— 发布前置要求两者均为 0）`。
- SKIP 归因：`cases/32` 段内 2 条 `[SKIP]`（原文见上，`form=app`）。
- 目标用例：`06` / `28` / `34` / `44` / `45` / `63` / `64` 全 **PASS**（`64` = T612 新增，18.6s）。

## AC 逐条（判据 → 命令 → 关键输出 → 结论）

- **AC1 PASS**：`env -u NAO_TERMINAL … HC_TERMINAL_SOCKET=<活 socket>` ⇒ `check` 后端行 `NAO_TERMINAL=app（自判：HC_TERMINAL_SOCKET…）`，`-v` 前提段切 app（`desktop app 终端 … app 后端`），rc=0。
- **AC2 PASS**：仅 `HERDR_ENV=1` ⇒ TUI、rc=0；与 v0.40.0 **逐字一致**（见 AC12①）。
- **AC3 PASS**：显式 `NAO_TERMINAL=app` + 非判据键 `HERDR_SESSION=foo` ⇒ 按 app 执行（无「自判：」标记），rc=0。
- **AC4 PASS**：`HERDR_ENV=1` + 活 `HC_TERMINAL_SOCKET` ⇒ 判 TUI、**rc=0**、恰 **1 行**「另有 app 证据（HC_TERMINAL_SOCKET，已忽略：TUI 优先）；如确需 app：env -u HERDR_ENV …」，stdout 3+1 行、stderr 0。
- **AC5 PASS**：`HC_TERMINAL_SOCKET=/tmp/does-not-exist.sock`（无 `HERDR_ENV`）⇒ 仍判 app（`自判：HC_TERMINAL_SOCKET`），rc=0，零 stderr（不 stat）。
- **AC6 PASS**：两族全清 ⇒ TUI 默认、rc=0；与 v0.40.0 输出同（AC12①）。
- **AC7 PASS**：`NAO_TERMINAL=` 空串 + `HC_TERMINAL_SOCKET` ⇒ 自判 app（`自判：HC_TERMINAL_SOCKET`），rc=0（不报非法值）。
- **AC8 PASS**：`HC_SCOPE` 在场但 socket 空 ⇒ app（按在场）；检测函数体 `grep` 无 `command`/`hc`/`herdr`/`exit`/`>&2`（零 fork/零 stderr/恒 rc=0）。
- **AC9（T611）PASS**：基线 0 warn；`docs/archive/` 命令 + AGENTS.md 叙述句 ⇒ **0**；README.md 写命令 ⇒ **1**（`活文档残留旧路径：1`），rc 恒 0；改回叙述 ⇒ 0（双向）。
- **AC10（T610）PASS**：定义句唯一在 `deliverable-docs.md:184`；`kickoff.md.example:10` 仅「写法见 …§十一」+ 三段式示例（`pm` / `<rd-*>` / `qa`）。
- **AC11 PASS**：跨模块 `^NAO_TERMINAL=` = **1**；`_TERM_DEFAULT_FORM="herdr"` 仅 `term.sh:26`；`check.sh:87/1058` 改为解析/断言该常量；来源变量 0 处 `export`。
- **AC12 PASS**：① 纯 TUI 下 `diff` v0.40.0（worktree `3e58031`）两份 `check` 输出 = **空**（rc 均 0，3 行）；② 共存态 = TUI + 恰 1 行诊断（同 AC4）。
- **AC13 PASS**：显式 `app` ∧ `HERDR_ENV=1` ⇒ **rc=2**、stdout 0 行、stderr **恰 1 行**；假 `hc` 日志 0 调用（命令未执行、零副作用）。
- **AC14 PASS**：`check -v` 中「端前提声明比对跳过」= **0**；「默认后端单点（_TERM_DEFAULT_FORM 常量 + 赋值行引用 _term_detect_form）」= **1**。
- **AC15 PASS**：`be_env_ambient_names` 已含 `HC_`（`lib-backend.sh:736`），`cases/06/44/45` 探针显式 `-u HC_*`；全量在**本机 app 环境**（ambient `HC_*`）跑绿 ⇒ 非探针漏清、无真回归；`functions.txt` total 263 与 case 06 三处断言同步。
- **AC16 PASS**：`grep -rn 'unset' term-app.sh status.sh` = **0**；5 处指路均为「显式 `NAO_TERMINAL=herdr`（继承泄漏时加 `env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH`）」。

## 四形态 env（QA 自造，未复用 RD 夹具）

- 纯 app（仅 `HC_TERMINAL_SOCKET`）⇒ app + `自判：HC_TERMINAL_SOCKET`，rc=0。
- 纯 TUI（仅 `HERDR_ENV=1`）⇒ TUI，rc=0，输出与 v0.40.0 逐字同。
- 两族并存 ⇒ TUI + 1 行证据/逃生，rc=0（不 exit 2）。
- 无证据 ⇒ TUI 默认，rc=0；空串 ⇒ 自判（app 例）；`HC_SCOPE` 单键 ⇒ app。

## 变异自证（4 条，均在 `/tmp` 副本）

- M1 默认值改错：`_TERM_DEFAULT_FORM="app"` + 无证据 ⇒ 判 app（`自判：default`）⇒「默认 herdr」断言必红。
- M2 分支顺序反转（`HC_*` 先判）+ 两族并存 ⇒ 自动得 app ⇒ 触发 T603 守卫 **rc=2**（AC4 的 rc=0 必红）。
- M3a 去掉 `--exclude-dir=archive` + `docs/archive/` 命令 ⇒ warn 1（归档排除承重）。
- M3b 命中正则放宽为裸路径 + AGENTS.md 叙述句 ⇒ warn 1（「命令形态」收紧承重）。

## 改动面

- `git diff --numstat c5e84e9..4d1a5f7 -- .agents/scripts/` = **5** 文件：`term.sh`(73/5) · `check.sh`(17/4) · `term-app.sh`(5/5) · `nao-fleet.sh`(2/5) · **`fleet/functions.txt`(4/1)**。前 4 项 = PM 授权面；`functions.txt` 为 PRD §三 / arch §二.5-5 明列的「新增函数须登记 + total」连带项（PM 清单漏列，非越权）。
- 归档：`git diff --stat c5e84e9..4d1a5f7 -- docs/{reports,prds,adr,research,releases,T*}` = **空**。

## 未覆盖与理由

- 真实 app 窗口放置（`ensure` 真放终端）：需真 app 窗口 + 用户交互，非本机可自动化；`cases/44/45` 以替身 core 覆盖放置/回滚路径。
- 继承泄漏真机（TUI pane ↔ app 终端互起）：本机当前只有纯 app 终端；两向泄漏以 env 组合 + ADR `/proc` 证据覆盖，未做真机串台复现。
- Windows 真机：PRD 非范围。

- 修订：2026-12-01 首版（T612 + T611 + T610 全量两档 + 四形态 + 4 变异）。
