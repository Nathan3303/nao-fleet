# T635 验收报告（QA）—— `start` 假在线 / 就绪门不识别退出 / `close` 同名歧义不按仓过滤

- 结论：**PASS（放行）** · 状态：待 PM 验收 · 更新：2026-12-09 · Owner：qa
- 被测 HEAD：`b6b222b`（`origin/fix/379-start-ghost-false-online`）· 代码最终提交 `e88c949` · 基线 `origin/main` = `6832d32`
- 通道：`fix`（PRD 豁免，AC 以 Issue [#379](https://github.com/Nathan3303/nao-fleet/issues/379) 为准）· PR #380
- 门禁用例：`tests/t4/cases/69-start-ghost-false-online.sh`（43 断言）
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
# 修复前提交 e5f979b（用例已入库、三处实现未改）
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 69
```

## 二、实测数字（我的那一次，非 RD 自跑）

| 项 | 命令 | rc | 断言 | 状态轴 |
| :--- | :--- | :--- | :--- | :--- |
| 用例 69（本单） | `--case 69` | **0** | **43 PASS / 0 FAIL** | SKIP=0 · DEGRADE=0 · NOTE=0 · `RESULT: PASS` · 36.1s |
| 受影响例 06 | `--case 06` | **0** | **398 PASS / 0 FAIL** | NOTE=**2**（`static-contract` ×2，全白名单）· SKIP=0 · DEGRADE=0 |
| 受影响例 44 | `--case 44` | **0** | 213 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 |
| 受影响例 52 | `--case 52` | **0** | 41 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 |
| 受影响例 68 | `--case 68` | **0** | 21 PASS / 0 FAIL | SKIP=0 · DEGRADE=0 · NOTE=0 |
| 机制体检 | `nao-fleet.sh check` | **0** | `check: OK · roles=7 · files=100` | 逐卡 `!` = 0（warn=0） |
| 修复前 69（复核） | `--case 69` @ `e5f979b` | 1 | **28 PASS / 18 FAIL** | 与 RD 报修前数字**逐数一致** |

- **与 RD 报数对比**：修复前 `28/18`、修复后 `43/0` —— 与 RD 自述完全一致，无差异。
- **用例数口径**：本轮只跑指定 5 例 + 体检，**不**据此推断全量用例数（口径单源在 `tests/README.md`「计数可见」）。

### 先红后绿的 18 条红点（@ `e5f979b`，摘录）

AC1 4 条（打印「PM 已在线」/ 摘要无「已拉起 1 个会话」/ `run` 未增 / 新终端非 live）· AC2 4 条（无「进程已退出」、无屏幕原文、出现假因「就绪门超时（」、延迟 **8168ms**）· AC2b 4 条（延迟 **8138ms**）· AC3 3 条（`close pm` rc=1、报「同名命中多个」、本仓终端未回收）· 变异自证 3 条（实现写法不存在 ⇒ M1/M2/M3 无法应用，正确报红）。

⇒ **红是行为红，不是脚本语法红**：同一用例文件在两棵树上运行，红/绿只随实现变。

## 三、判据自检（PM 点名四项）

### 3.1 三条变异自证确实各自变红（逐条核对，不是看总数）

| 变异 | 改哪里 | 变异后必红的观察 | 实测 |
| :--- | :--- | :--- | :--- |
| M1 | `ensure.sh` 在线判据行 `if [[ "$pm_verdict" == "online" ]]` → `if [[ -n "$pm_live" ]]` | 残留窗口被当在线 ⇒ 打印「PM 已在线」且 `run` 零新增 | ✅ `PM 已在线` 命中 + `run=0` |
| M2 | `term-app.sh` 就绪门 finished 分支 → `if false; then` | 等满 5s 报**假因**「就绪门超时（rd-fe」且无真因 | ✅ 假因命中 + 「进程已退出」缺席 |
| M3 | `term-app.sh` reclaim 仓过滤行 → `if false; then` | 他仓同名挤进候选 ⇒ 报「同名命中多个」 | ✅ 命中 |

三条都同时满足：变异副本 `bash -n` 合法（红点只能来自判据）+ 仓库脚本 md5 前后一致（`MD5_BEFORE == MD5_AFTER`，变异只落 `$T4_CACHE_DIR` 副本）。M1 严格说不是「逐字回退旧实现」，而是复现同一失败形态（verdict 非空即跳过）—— 判据承重成立。

### 3.2 AC 五覆盖 + 断言作用域（逐条，含「声明 vs 判据」比对）

| AC | 断言（行号） | 判据实际作用域 | 结论 |
| :--- | :--- | :--- | :--- |
| AC1 残留不算在线 | `:113` 整段 `APP_OUT+APP_ERR` 不含「PM 已在线」；`:115` 摘要含「已拉起 1 个会话」；`:116` 替身 `run` 恰 +1；`:121` 新终端 state=live | 整段输出（合流）+ 替身落盘日志 + 终端状态三面互证 | ✅ 覆盖，作用域一致 |
| AC2 启动即退出 ≤2s + 屏幕原文 | `:140` stderr 含「进程已退出（rd-fe」；`:141` 含屏幕原文 `Tool "web_search" conflicts…`；`:142` 整段不含假因；`:147` `flip_ns` 起算 ≤2000ms（实测 **93ms**）；`:151` 终端保留 | 屏幕原文是**精确子串**（不是「stderr 非空」这类弱判据）；延迟以替身翻 finished 的纳秒戳起算，等价于「不等 5s 门」 | ✅ 覆盖；`:140` 有 1 处文案过强，见 P3-1 |
| AC2b 读不到屏幕也快失败 | `:158` rc=1；`:160` 仍点名「进程已退出」；`:162` 点名「读不到该终端屏幕」；`:163` 整段无假因；`:165` ≤2000ms（实测 **93ms**） | 失败无输出态得到与成功态区分的**专属文案**，不中止、不回落假因 | ✅ 覆盖；`:162` 有 1 处文案过强，见 P3-2 |
| AC3 close 按仓过滤 | `:195/:197` 两终端夹具；`:200` rc=0；`:201` stderr 整段不含「同名命中多个」；`:202` 本仓地址从 `ls --all` 消失；`:203` 他仓地址仍在 | 回收**effect**（ls --all 前后差集）+ 不误伤他仓，不是只看 rc | ✅ 覆盖（夹具形态见 P3-3） |
| AC4 真在线仍幂等 | `:125` 含「PM 已在线」；`:126` `run` 条数不变；`:127` 终端数不变 | 整段输出 + 两条副作用计数（防「打印了但重复起」） | ✅ 覆盖 |
| 五态 wired | 成功 `:113-127` · 失败有输出 `:140` · 失败无输出 `:158` · 无凭据 `:184` rc=3 + `:186` 零终端 · 超时 `:175` 仍报超时行 + `:176` 不误报退出 | 五态各自有 PASS 断言，**无一 FAIL/中止**（实测 43/0） | ✅ |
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

1. **跑了什么**：见 §一（6 条命令 + 1 条修复前复核），逐字可粘。
2. **实测数字**：见 §二（69=43/0 · 06=398/0/NOTE2 · 44=213/0 · 52=41/0 · 68=21/0 · check rc=0 files=100）。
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
- **`exit_code` 非空但 `state != finished` 的触发面**：实现是 `state=finished || exit_code 非空` 两条析取，用例只造了「两者同现」；M2 变异把整条判据改空 ⇒ 第二条析取单独缺失**不会被现有断言抓到**（建议见 P3-4）。
- **屏幕「末 N 行」截断语义**：只验「原文在该行内」，未验行数上限（`TERM_APP_EXIT_TAIL_LINES` 非数字时回落行为未测）。
- **`start` 的其他 liveness verdict**（`absent/dead/mismatch/unknown` ⇒ 继续拉起）：用例只覆盖 `ghost`（残留）与 `online`（真在线）两端，中间档未单测；代码路径相同，风险低。
- **视觉 / UI**：本单无 UI 呈现改动 ⇒ 不适用，未产出用户验收清单。

## 七、建议（P3，不阻断放行；交 RD/PM 决定是否随本单或下批）

- **P3-1（AC2，`:140`）**：断言文案写「并带终端地址」，实际只匹配到 `进程已退出（rd-fe`，**地址部分未断言**。改法：`t4_assert_contains "$APP_ERR" "进程已退出（rd-fe ⇒ $AC2_ADDR"`（用例已持有 `AC2_ADDR`）。
- **P3-2（AC2b，`:162`）**：文案写「并给处置（不静默）」，实际只匹配「读不到该终端屏幕」，**处置句未断言**。改法：追加一条 `t4_assert_contains "$APP_ERR" "该怎么办"`（或匹配「在 desktop app 内该 tab 查看退出原因」原句）。
- **P3-3（AC3 夹具保真度）**：`allow_dup` 造「两 live 同名」是真机达不到的形态，真机形态是「他仓 finished 残留 + 本仓 live」。建议改为「他仓 pm → `hc kill` 成 finished → 本仓起 live」（我的探针红→绿已证可行），并去掉 `allow_dup` 依赖；判据文本可同步收紧到「他仓 finished 残留不得进候选」。
- **P3-4（AC2 析取覆盖）**：补一条只让 `exit_code` 非空（`state` 仍 live/working）的替身场景，或加 M2b 变异（只删 `exit_code` 半条判据）⇒ 断言必红。

## 八、放行

**PASS / 放行**。合并由 RD 在 PM 验收授权后于 PR #380 上 `--squash` 执行（QA 不合并）。已知残留：F1 → Issue #381（基线已有，非本单）。
