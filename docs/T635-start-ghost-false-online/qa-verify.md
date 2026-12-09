# T635 验收报告（QA）—— `start` 假在线 / 就绪门不识别退出 / `close` 同名歧义不按仓过滤

- 结论：**PASS（放行）** · 状态：待 PM 验收 · 更新：2026-12-09 · Owner：qa
- 被测 HEAD：`5b882b0`（收债后 · spot check 轮）· 收债前 `32fc484`（43 断言版本）· 代码最终提交 `e88c949`（收债未动实现）· 基线 `origin/main` = `6832d32`
- 通道：`fix`（PRD 豁免，AC 以 Issue [#379](https://github.com/Nathan3303/nao-fleet/issues/379) 为准）· PR #380
- 门禁用例：`tests/t4/cases/69-start-ghost-false-online.sh`（**56 断言**；收债前 43）
- 本轮按 PM 圈定范围执行：**不跑** `npm test` / `test:t4:full` 全量（本仓口径：全量只在批次收尾/发版前）。

## 0. HEAD 核验（先核再测）

```
$ git fetch origin && git rev-parse origin/fix/379-start-ghost-false-online
b6b222b9b02025b70859c6cdc3b8496e85f98e37
$ git diff e88c949..b6b222b --stat
 docs/T635-start-ghost-false-online/impl-rd-infra.md | 2 +-
 docs/tasks-state.md                                 | 2 ++
 2 files changed, 3 insertions(+), 1 deletion(-)
```

⇒ `e88c949` 之后 2 条提交**全部落在 `docs/` 内**（`b6b222b` / `3860b2d`），无超范围改动；工作区干净，分支与远端同点。

### 0.1 收债轮（spot check @ `5b882b0`）

```
$ git rev-parse origin/fix/379-start-ghost-false-online
5b882b0f3a37d9d8e1eb377f165e18804cf76a99
$ git diff e88c949..5b882b0 --stat
docs/T635-start-ghost-false-online/impl-rd-infra.md | 10 +-
docs/T635-start-ghost-false-online/qa-verify.md    | 134 +++++
docs/tasks-state.md                                |  2 +
tests/t4/cases/69-start-ghost-false-online.sh       | 55 ++++-
tests/t4/fixtures/hc-double/hc                     | 12 +-
$ git diff e88c949..5b882b0 --stat -- .agents/scripts/fleet/lib/
（空）
```

⇒ **实现零改动**（PM 判据 4 成立）：收债只动 `tests/`（用例 + 替身）与本目录文档。

### 0.2 本轮四条判据（PM spot check 清单）

| # | 判据 | 结果 | 证据位置 |
| :-- | :--- | :--- | :--- |
| 1 | 绿：`PASS` / **56 PASS / 0 FAIL** / SKIP=0 DEGRADE=0 NOTE=0 | ✅ 实测 56/0（与 rd-infra 自报**一致**） | §二 |
| 2 | **M4 真生效**（只删 `exit_code` 半条 ⇒ AC2c 退化为超时红），且「0 命中」核对**不恒真** | ✅ 逐条核过（见 §3.1） | §3.1 |
| 3 | 两处文案不再过强：`:143/:144` 真验地址 · `:166/:167` 真验处置句 | ✅ 均已真验；`:144` 的「同行」尚未强制（P3-1′，不阻断） | §3.2 / §七 |
| 4 | 代码零改动：`git diff e88c949..5b882b0 --stat -- .agents/scripts/fleet/lib/` 为空 | ✅ 空 | §0.1 |

## 一、实跑命令（逐字，全部带净化 env）

PM 判据要求「宿主导出 `NAO_FLEET` 不得污染夹具」—— 本轮**所有**命令都在 `env -u NAO_SKILLS -u NAO_FLEET` 下跑（原因见 §五发现 F1）：

```
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 69
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 06
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 44
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 52
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 68
env -u NAO_SKILLS -u NAO_FLEET bash .agents/scripts/nao-fleet.sh check
```

先红后绿复核（附加，不改仓库：`git worktree add --detach <tmp> e5f979b`）：

```
# ① 旧用例 + 旧实现（首轮验收）：28/18
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 69
# ② 新用例（5b882b0 的 tests/）+ 旧实现（e5f979b 的 lib/）：36/24
#    做法：worktree 落到 e5f979b 后，用 `git show 5b882b0:tests/t4/cases/69-*.sh`
#    与 `git show 5b882b0:tests/t4/fixtures/hc-double/hc` 覆盖到该 worktree（临时目录，不入库）
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 69
# ③ 收债后 HEAD
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 69
```

## 二、实测数字（我的那一次，非 RD 自跑）

| 项 | 命令 | rc | 断言 | 状态轴 |
| :--- | :--- | :--- | :--- | :--- |
| 用例 69 @ `5b882b0`（收债后） | `--case 69` | **0** | **56 PASS / 0 FAIL** | SKIP=0 · DEGRADE=0 · NOTE=0 · `RESULT: PASS` |
| 用例 69 @ `32fc484`（收债前，留档） | `--case 69` | 0 | 43 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 · 36.1s |
| 受影响例 06 | `--case 06` | **0** | **398 PASS / 0 FAIL** | NOTE=**2**（`static-contract` ×2，全白名单）· SKIP=0 · DEGRADE=0 |
| 受影响例 44 | `--case 44` | **0** | 213 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 |
| 受影响例 52 | `--case 52` | **0** | 41 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 |
| 受影响例 68 | `--case 68` | **0** | 21 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 |
| 机制体检 | `nao-fleet.sh check` | **0** | `check: OK · roles=7 · files=100` | 逐卡 `!` = 0（warn=0） |
| 修复前 69 · 旧用例（首轮） | `--case 69` @ `e5f979b` | 1 | 28 PASS / 18 FAIL | 与 RD 首轮报数**逐数一致** |
| 修复前 69 · **新用例**（本轮回核） | 新用例 + `e5f979b` 实现 | 1 | **36 PASS / 24 FAIL** | 与 PM 给的「红态 36/24」**逐数一致** |

- **与 RD 报数对比**：收债后 `56/0` = rd-infra 自报 `56/0`，**无差异**；修复前新用例红态 `36/24` 与 PM 口径一致。
- **用例数口径**：本轮只跑指定用例，**不**据此推断全量用例数（口径单源在 `tests/README.md`「计数可见」）。

### 先红后绿的 24 条红点（新用例 + 旧实现，逐组）

AC1 4 条（打印「PM 已在线」/ 摘要无「已拉起 1 个会话」/ `run` 未增 / 新终端非 live）· AC2 4 条（无「进程已退出（<名>」、无屏幕原文、出现假因「就绪门超时（」、延迟 **7822ms**）· AC2b 5 条（含新增的处置句，延迟 **7804ms**）· AC2c 4 条（走不到退出分支 + 无 `state=live exit=1` + 回落超时 + 延迟 **8009ms**）· AC3 3 条 · 变异自证 4 条（M1/M2/M3/**M4** 的实现写法不存在 ⇒ 无法应用，正确报红）。

⇒ **红是行为红，不是脚本语法红**：同一用例文件在「旧实现」树上跑出 36/24，在「新实现」树上跑出 56/0。

> 观察（收债轮新增断言的一处残留过强）：`AC2 stderr 同行：真的带终端地址`（`:144`）在**修复前**就 PASS —— 因为超时文案（`term-app.sh:657`）也含 `⇒ <addr>：`。即「同行」并未被强制，见 §七 P3-1′。

## 三、判据自检（PM 点名四项）

### 3.1 四条变异自证各自变红（逐条核对，不是看总数）

| 变异 | 改哪里 | 变异后必红的观察 | 实测 |
| :--- | :--- | :--- | :--- |
| M1 | `ensure.sh` 在线判据行 `if [[ "$pm_verdict" == "online" ]]` → `if [[ -n "$pm_live" ]]` | 残留窗口被当在线 ⇒ 打印「PM 已在线」且 `run` 零新增 | ✅ `PM 已在线` 命中 + `run=0` |
| M2 | `term-app.sh` 就绪门 finished 分支 → `if false; then` | 等满 5s 报**假因**「就绪门超时（rd-fe」且无真因 | ✅ 假因命中 + 「进程已退出」缺席 |
| M3 | `term-app.sh` reclaim 仓过滤行 → `if false; then` | 他仓同名挤进候选 ⇒ 报「同名命中多个」 | ✅ 命中 |
| M4（收债新增） | `term-app.sh` 析取行**只删 `exit_code` 半条**（保留 `ts == finished`） | 活终端 + `exit_code` ⇒ 退化成 5s 超时（AC2c 必红） | ✅ 超时命中 + 「进程已退出」缺席 |

四条都同时满足：变异副本 `bash -n` 合法（红点只能来自判据）+ 仓库脚本 md5 前后一致（`MD5_BEFORE == MD5_AFTER`，变异只落 `$T4_CACHE_DIR` 副本）。M1 严格说不是「逐字回退旧实现」，而是复现同一失败形态（verdict 非空即跳过）—— 判据承重成立。

**M4 是否空转（逐条核过）**：

- 被删的正是实现里那半条：`term-app.sh:641` 原文 `if [[ "$ts" == "finished" || ( -n "$es" && "$es" != "null" ) ]]; then`；变异后只剩 `[[ "$ts" == "finished" ]]`。
- 「0 命中」核对**不是恒真**：`grep -cF '$es" != "null"'` 在**未变异**的仓库实现上命中 **1** 次（`term-app.sh:641`），变异后 0 —— 有区分度。
- 「AC2c 退化」是**跑出来的**，不是读文案：M4 段用同一 AC2c 夹具（`run_exit_keep_live=1` + `exit_code=1`）跑变异副本，实测 stderr 命中「就绪门超时（rd-fe」且**无**「进程已退出」⇒ 只留 finished 半条时该场景确实无人守。
- 修复前（实现无该行）M4 的 `mut_apply` 报「未应用」为 FAIL，属正确红（不是空转变绿）。

### 3.2 AC 五覆盖 + 断言作用域（逐条，含「声明 vs 判据」比对）

| AC | 断言（行号） | 判据实际作用域 | 结论 |
| :--- | :--- | :--- | :--- |
| AC1 残留不算在线 | `:113` 整段 `APP_OUT+APP_ERR` 不含「PM 已在线」；`:115` 摘要含「已拉起 1 个会话」；`:116` 替身 `run` 恰 +1；`:121` 新终端 state=live | 整段输出（合流）+ 替身落盘日志 + 终端状态三面互证 | ✅ 覆盖，作用域一致 |
| AC2 启动即退出 ≤2s + 屏幕原文 | `:143` 点名「进程已退出（rd-fe」；**`:144` 真的验地址** `⇒ $AC2_ADDR：`；`:145-146` 含屏幕原文 `Tool "web_search" conflicts…`；`:147` 整段不含假因；`:148-152` `flip_ns` 起算 ≤2000ms（实测 **91ms**）；`:153` 终端保留 | 屏幕原文是**精确子串**；延迟以替身翻 finished 的纳秒戳起算，等价于「不等 5s 门」 | ✅ 覆盖；地址已真验，但「同行」未强制 ⇒ P3-1′（非阻断） |
| AC2b 读不到屏幕也快失败 | `:164` rc=1；`:165` 仍点名「进程已退出」；`:166` 点名「读不到该终端屏幕」；**`:167` 真的验处置句**「在 desktop app 内该 tab 查看退出原因」；`:168` 无假因；`:169-173` ≤2000ms（实测 **90ms**） | 处置句为本轮新增断言，原文照抄实现文案 ⇒ 文案与判据一致 | ✅ 覆盖，已收债（P3-2 关闭） |
| AC2c（P3-4）`exit_code` 半条单独覆盖 | `:188/:189` 夹具（`state=live` + `exit_code=1`）；`:190` rc=1；`:191` 走退出分支；`:192` 报出 `state=live exit=1`；`:193` 无回落；`:194-198` ≤2000ms（实测 **96ms**） | 析取的两半**各自可守**：M4 只删后半条 ⇒ 本组必红（已实跑） | ✅ 覆盖，已收债（P3-4 关闭） |
| AC3 close 按仓过滤 | `:195/:197` 两终端夹具；`:200` rc=0；`:201` stderr 整段不含「同名命中多个」；`:202` 本仓地址从 `ls --all` 消失；`:203` 他仓地址仍在 | 回收**effect**（ls --all 前后差集）+ 不误伤他仓，不是只看 rc | ✅ 覆盖（夹具形态见 P3-3） |
| AC4 真在线仍幂等 | `:125` 含「PM 已在线」；`:126` `run` 条数不变；`:127` 终端数不变 | 整段输出 + 两条副作用计数（防「打印了但重复起」） | ✅ 覆盖 |
| 五态 wired | 成功 `:116-130` · 失败有输出 `:143` · 失败无输出 `:164` · 无凭据 `:215` rc=3 + `:217` 零终端 · 超时 `:206` 仍报超时行 + `:207` 不误报退出 | 五态各自有 PASS 断言，**无一 FAIL/中止**（实测 56/0） | ✅ |
| 数据通道 | `ensure.sh:625-627` `local pm_live pm_verdict` ← `term_liveness` stdout 首列；`term-app.sh` `local … screen=""` ← `hc read` stdout | 局部变量直传，无全局/导出变量跨子 shell，无「写了变量但没人读」 | ✅ |

### 3.3 判据承重补充：我独立复现了 AC3 的**真实**触发形态（红→绿）

用例 69 的 AC3 用替身 `allow_dup` 造了「两个 live 同名终端」—— 真 hc 不允许（name 在 core 内 live 唯一）。真机形态是「他仓 **finished 残留**同名 + 本仓 live」。我用 `/tmp` 探针（不入库）跑了两棵树：

```
# 顺序：他仓 pm → kill 成 finished 残留 → 本仓起 live pm → close pm
@ e5f979b（修复前）：close rc=1 · stderr「同名命中多个 app 终端：pm ⇒ t1 t2」· 本仓终端未回收
@ b6b222b（修复后）：close rc=0 · 本仓回收 · 他仓残留原样在（ls --all 仍在）
```

⇒ 修复对**用户实际撞上的形态**有效，不只是对合成夹具有效。

## 四、四条交付项自评

1. **跑了什么**：见 §一（6 条命令 + 两条修复前复核；收债轮只跑 `--case 69`），逐字可粘。
2. **实测数字**：见 §二（69 @HEAD **56/0** · 06=398/0/NOTE2 · 44=213/0 · 52=41/0 · 68=21/0 · check rc=0 files=100）。
3. **未覆盖项**：见 §六（含理由）。
4. **放行判断**：**放行**；已知残留 = §五 F1（与本分支无关，已开 Issue #381）+ 三条 P3 建议（不阻断）。

## 五、范围外但必须报的一条发现（F1）

**`cases/06`、`cases/63` 只清 `NAO_SKILLS`，不清 `NAO_FLEET`** → 宿主导出 `NAO_FLEET`（文档/角色卡/pi 注入都在用这个锚点）时门禁**假红**：

```
NAO_FLEET=$PWD bash tests/t4/run.sh --case 06   # 7 FAIL（E1×3 / P3-1×2 / E2-2×2）
NAO_FLEET=$PWD bash tests/t4/run.sh --case 63   # 2 FAIL（E10 pin 校验被绕过：期望 rc=2 实际 0）
```

根因：`core.sh:16` `SKILLS_DIR="${NAO_FLEET:-${NAO_SKILLS:-…}}"`（NAO_FLEET 优先，T594/#262 引入），而夹具只 `-u NAO_SKILLS`；反向风险是**假绿**（夹具读到真仓数据而「绿」）。基线 `origin/main` 同样复现 ⇒ **不是本分支引入**。已开 **Issue #381**（含逐行缺口 + 单点修法 + 回归建议）。与本单 AC 无关，不阻断 T635。

## 六、未覆盖与残留（逐条给理由）

- **全量 `npm test` / `test:t4:full`**：PM 明确不跑（本仓口径：全量只在批次收尾/发版前）。
- ~~`exit_code` 非空但 `state != finished` 的触发面~~：**已由 `5b882b0` 收债**（AC2c 场景 + M4 只删半条），本轮实测覆盖。
- **屏幕「末 N 行」截断语义**：只验「原文在该行内」，未验行数上限（`TERM_APP_EXIT_TAIL_LINES` 非数字时回落行为未测）。
- **`start` 的其他 liveness verdict**（`absent/dead/mismatch/unknown` ⇒ 继续拉起）：用例只覆盖 `ghost`（残留）与 `online`（真在线）两端，中间档未单测；代码路径相同，风险低。
- **视觉 / UI**：本单无 UI 呈现改动 ⇒ 不适用，未产出用户验收清单。

## 七、建议（P3，不阻断放行；交 RD/PM 决定是否随本单或下批）

**已由 `5b882b0` 收债（本轮复核关闭）**

- ~~**P3-1（AC2）**~~：已拆成「点名（`:143`）+ 真验地址（`:144`）」两条，地址断言实测命中 `⇒ t1：` ⇒ **地址已真验**。
- ~~**P3-2（AC2b）**~~：已补 `:167` 断言处置原句「在 desktop app 内该 tab 查看退出原因」⇒ **处置句已真验**。
- ~~**P3-4（AC2 析取）**~~：AC2c 场景 + M4 变异已加，实测「只删后半条 ⇒ 退化成超时红」⇒ **析取两半各自可守**。

**仍未收（不阻断）**

- **P3-1′（AC2，`:144`）**：文案写「**同行**：真的带终端地址」，实际是**整段 stderr 子串**匹配，未锚定到「进程已退出（…」那一行。反证：修复前（`term-app.sh:657` 超时文案也含 `⇒ <addr>：`）该断言**就 PASS**。改法（2 行）：先从 stderr 取该行，再断言行内含地址，例如
  ```bash
  ac2_line="$(printf '%s\n' "$APP_ERR" | grep -m1 '进程已退出（rd-fe' || true)"
  t4_assert_contains "$ac2_line" "⇒ $AC2_ADDR：" "AC2 stderr 同行：真的带终端地址（$AC2_ADDR）"
  ```
  对应 AC2（「点名…并带终端地址」）；影响面仅此一条断言的作用域，不改行为判据。
- **P3-3（AC3 夹具保真度）**：`allow_dup` 造「两 live 同名」是真机达不到的形态，真机形态是「他仓 finished 残留 + 本仓 live」。建议改为「他仓 pm → `hc kill` 成 finished → 本仓起 live」（我的探针红→绿已证可行），并去掉 `allow_dup` 依赖；判据文本可同步收紧到「他仓 finished 残留不得进候选」。本轮 rd-infra 未动这一段。

## 八、放行

**PASS / 放行**（收债复核轮：`56/0` + M4 真生效 + 实现零改动）。合并由 RD 在 PM 验收授权后于 PR #380 上 `--squash` 执行（QA 不合并）。已知残留：F1 → Issue #381（基线已有，非本单）· P3-1′（同行未强制）· P3-3（AC3 夹具保真度）。

---

## 九、发布前置全量（v0.46.1 · PR #382 · 批次收尾那一次）

> 追加小节：上文历史结论（`5b882b0` 收债复核）不变；本节只记发版门禁。

- 被测 HEAD：`274b714`（`origin/nao/v0.46.1-release`，PR #382）· 代码基线 = `bb640e3`（= PR #380 合入后的已验证实现）
- 范围核验：`git diff bb640e3..274b714 --stat -- .agents/ bin/ tests/ ':!package*.json'` = **空**；全量 diff 只有 `docs/`（README / release-notes-v0.46.1 / tasks-archive / tasks-state）+ `package.json`/`package-lock.json` 的 `0.46.0 → 0.46.1`（各 2 行版本字段）。⇒ 无代码/测试改动，本版是纯 PATCH 发版 PR。
- 命令（逐字，净化 env 以规避 #381）：

```
env -u NAO_SKILLS -u NAO_FLEET npm run test:t4:full
# = T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh（真机入口，未用 --fast）
```

### 9.1 精确数字（我的那一次）

| 项 | 实测 |
| :--- | :--- |
| 结果 | `RESULT: PASS` · rc=**0** |
| 用例数 | **58**（全部 PASS） |
| 断言数 | **3709 PASS / 0 FAIL** |
| SKIP | **0** |
| DEGRADE | **0** |
| NOTE | **17**（**全部白名单命中**：`06:static-contract`×2 · `09/19/20/30/31/32/33/34:backend-gate` 各 1 · `15:backend-gate`×3 · `38:backend-gate`×2 · `40:backend-gate`×2） |
| 耗时 | **30m12s**（16:33:15 → 17:03:27，wall clock） |
| 缓存 | `缓存目录: /tmp/nao-t4.HJkGBR（已清理）` |

### 9.2 本单直接影响面（在本次全量里的实测）

| 用例 | 结果 | 备注 |
| :--- | :--- | :--- |
| 69（T635 主用例） | 56 PASS / 0 FAIL | 与收债轮单跑一致；NOTE=0 |
| 06（契约守护） | 398 PASS / 0 FAIL | NOTE=2（`static-contract`，白名单）；check 行 `check: OK · roles=7 · files=100` |
| 44（app 后端） | 213 PASS / 0 FAIL | NOTE=0 |
| 52（close 假成功） | 41 PASS / 0 FAIL | NOTE=0 |
| 68（start 一键开工） | 21 PASS / 0 FAIL | NOTE=0 |
| 63（入口迁移） | PASS | NOTE=0 |

### 9.3 FAIL 处置与 #381 形态

- **无 FAIL** ⇒ 未触发「单例复现 → 重跑全量」流程。
- **#381 形态未触发**：`NAO_SKILLS`/`NAO_FLEET` 均已在命令前 `-u` 清除；`cases/06`、`cases/63` 全量内均绿，未出现该 Issue 描述的 7 条 / 2 条假红。
- 版本字段核验：仓内 `package.json` 版本 = `0.46.1`（与 release notes / 索引一致，仅版本字段变化）。

### 9.4 未覆盖

- 视觉 / UI：本版无 UI 呈现改动 ⇒ 不适用。
- `test:agents`（`check` + `tsc`）不在 `test:t4:full` 脚本内；其中 `check` 由 `cases/06` 内断言覆盖（本次实测 `check rc=0 · files=100`），`tsc` 未单独跑（本版无 `bin/` 改动）。

### 9.5 发版前置结论

**放行（发版门禁 PASS）**：58 例 / 3709 断言全绿，SKIP=DEGRADE=0，NOTE=17 全白名单；被测内容与已验证的 `bb640e3` 一致，PR #382 只含版本号 + 文档。
