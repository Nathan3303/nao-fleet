# T603 形态判定原则 + 落点 A/B · 架构评审

- 状态：**已定稿（2026-11-30）· D2/D3 已获 PM 接受 · D1 挂起等用户裁决**（`2026-11-30`）
- 体例：本报告 178 行超出评审报告 ≤60 行上限，**偏离已获 PM 接受（2026-11-30，理由 = 四问 × 逐态 × 反例为结构性下限）；不构成新默认**——非四问评审仍按 ≤60。
- 指针：PRD `docs/T603-env-predicate/prd.md`（§一 证据 · §三 范围 · §七 AC1–AC8 · §九 用户裁定）· 开工卡 `kickoff.md`
- 关联既有决策：ADR `2026-11-24-herdr-app-backend.md:17`（**禁止按 env 存在性自动探测**）· ADR `2026-11-25-term-facade-neutral-contract.md`（门面中性化；非范围含「第三后端」）

## 零、TL;DR（四行结论）

- **Q1 = 有条件可行**：判定原则可扩展，但「按键存在性自判」与既有 ADR `2026-11-24-herdr-app-backend.md:17` 明文冲突，且本机实测**两族证据共现**（§四）⇒ 不是加探测，而是**替换一条已拍决策**（需新 ADR）。
- **Q2 = 有条件可行**：**调用面**契约成立（业务层只见 `term_*`），**接线层**不成立（`term.sh` 21 处二值分派 + 实现层直接用 `exit 2` 冒充契约）。
- **Q3 = 可行，但注入点必须改**：写在 `_term_app_spawn` 内改写本地 `$inner`（`term-app.sh:725` 前一行），**不要**写进 `ensure.sh:84`（那是业务层，条件化 = 破门面纪律）。
- **Q4 = 已实测共现（不是理论可能）**：本机既有一个**整段生命周期的舰队 TUI 会话**（`pi --name pm` @ `HERDR_SESSION=nao-qa603-neg`）及其启动命令同时带 `HERDR_ENV=1` + `HC_*` 三件套，且该 `HC_TERMINAL_SOCKET` 真实存在（stale 但完全合法，`term-app.sh:122-150` 守卫全过）⇒ PRD 原写的「共现 ⇒ 一律 fail loud」会把这类合法态判死，须按 §四 改写。
- **我判：本单只做 A；B 不做**（另立项，前置 = 新 ADR + `check.sh` 解析面 + AC7 三态用例）。

## 一、Q1：落点 B（`term.sh:18` 改为自判）的可扩展性

作用域：环境键 `NAO_TERMINAL`（`term.sh:18` 唯一赋值点）· 守卫 `term_backend`（`term.sh:75-85`）· 谓词 `_term_app_backend`（`term-app.sh:60`）/ `_term_app_context`（`term-app.sh:64`）· 解析面 `check.sh:85`。

**逐态**

- **herdr-TUI（纯）**：**可行**。证据唯一且可强校验——`HERDR_ENV=1` + `HERDR_SESSION`/`HERDR_SOCKET_PATH` 且 socket 落在 `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/sessions/<s>/` 下（`term-herdr.sh:46-80` 的四项校验可直接复用为「证据强度」谓词）。
- **herdr-app（纯）**：**可行**。三件套齐 + socket 在 `$XDG_RUNTIME_DIR/herdr-core/` 下且 `-S` 为真（`term-app.sh:122-150`）。本机 `HC_TERMINAL_SOCKET=/run/user/1000/herdr-core/default.sock` 实测通过。
- **无端点 / CI**：**可行**，但必须落「显式默认 herdr」而非「静默 herdr」；否则 `status` 的 rc 语义与今天不可区分（今天 `term_require` 在 `nao-fleet.sh:262-272` 是唯一闸，缺 `HERDR_ENV` ⇒ exit 3，`term-herdr.sh:51`）。
- **TUI-嵌-app（共现，本机实测）**：**不可行**（按 AC7 原写法会把合法态判死，§四）——只能落「显式优先；未显式 ⇒ 冲突报错」。
- **未来第 N 后端（tmux / foot）**：**不可行**。自判键随后端线性膨胀；foot 无多路复用面、无端点可探 ⇒ 不是判定原则问题，是 §Q2 的接线与能力问题。把它当「为 B 铺路」是杠杆用错。

**条件（C1–C4，缺一不做）**

- **C1 单一证据谓词源**：判定必须复用 `_term_app_require`/`_term_herdr_require` 的同一套完整性校验（socket 根 + `-S`）。`_term_app_context`（`term-app.sh:64`，**键存在即真**）只够 warn 用（现状用在 `check.sh:1086` / `term_check_premise`，`term.sh:230`），**不得**升格为路由判据。
- **C2 冲突必须「显式可解」**：共现时给一句可粘贴的 `NAO_TERMINAL=<正确值>`，不能只 `exit 3`（机器判不出谁对，只有人能）。
- **C3 默认值仍是常量**：`check.sh:85` 用精确形状 `sed 's/^NAO_TERMINAL="${NAO_TERMINAL:-\([A-Za-z][A-Za-z]*\)}"$/\1/p'` 从唯一赋值点解析默认后端；改成 `$(...)` 推导 ⇒ 解析失败 ⇒ 每次 check 打一行 `! 端前提声明比对跳过`（`check.sh:87`），AC4「check 首行与实测形态一致」直接破。做 B 必须同批改 `check.sh:85` 与 `cases/34` D3（`tests/t4/cases/34-backend-premise-warn.sh:228`）。
- **C4 静态面守恒**：`grep -cE '^NAO_TERMINAL='` 恒 1（同上 D3）不会被 B 打破（`NAO_TERMINAL="${NAO_TERMINAL:-…}"` 仍匹配）；但 `term.sh:7-18` 的自述（「默认值唯一赋值点」「显式声明、不静默判定」）会变成谎话，须同批重写。

**什么改动会让该结论失效（反例）**

- ① 上游让 `HERDR_ENV` 可被非 pane 进程继承（今天它只由 pane 注入，`/proc` 实测仅 pane 内进程有）⇒ 「共现只能靠显式解」的前提变了。
- ② `hc` 增加 `--env` / `--no-inherit`（本机 `hc run --help` 现**无** `--env`）⇒ app 子进程不再继承调用方 env，共现面消失，B 的风险结构整体改写。
- ③ 有人把 `_term_app_context` 当路由判据 ⇒ 本机 stale `HC_*`（§四）会静默把 TUI pane 判成 app。

**为什么不建议本单做 B（R1–R4）**

- **R1 不解决本单缺陷**：本单缺陷是「spawn 出口没写回身份」，A 闭合；B 只影响**用户手工开的 shell / pi**，而 PRD §五 已明写「用户手工开的 pi 不在本单范围」。
- **R2 不兑现用户给的理由**：tmux 引回 / foot 的阻塞在 §Q2 的接线与「无端点后端能给哪些能力」；B 只省一句 `export`。
- **R3 是取代既有决策**：`2026-11-24-herdr-app-backend.md:17` 明文「禁止按 env 存在性自动探测」⇒ 新 ADR + AC7 三态用例 + `check.sh:85` 重写，Effort 远高于 PRD 标的 Could。
- **R4 有已知误判面**：见 §四——共现时 `HC_*` stale 却**全部守卫可过**，强弱判据都挡不住。

**对照过的模式（含「维持现状」基线）**

- **① 维持现状 + 冲突守卫补丁（采纳）**：显式声明不变（ADR 17 行不动），只补「显式 `app` ∧ `HERDR_ENV=1` ⇒ exit 2」。代价一条守卫 + 一条用例；覆盖 A 引入的真实串台面（§Q3 反例②）。
- **② 环境自判全量（B）**：不采纳于本单。适用条件 = 无共现或共现可机器裁决 + `check.sh:85` 解析面同步重写 + 新 ADR；代价 = 取代 `2026-11-24-herdr-app-backend.md:17`、AC7 三态用例、`check.sh:85`/`cases/34:228` 同批改；且共现格不可监别（§四）。
- **③ 分层：先「显式优先」、后「注册表化」**：不采纳于本单。适用条件 = 第 3 后端立项时与 §Q2 的 P1/P2 同批做；代价 = 跨门面接线改造，与本单「只判原则」的边界不符。

**可选的「一半 B」（供 D1 拍板）**：不动 `term.sh:18`，只在入口/`term_backend` 加**冲突守卫**——`NAO_TERMINAL=app` ∧ `HERDR_ENV=1` ⇒ 一行 stderr + exit 2（点名两种可能 + 给 `NAO_TERMINAL=herdr` 粘贴行）。零 ADR 成本，且它拦的是 **A 落地后真实存在**的串台态（§Q3 反例②）。

## 二、Q2：一入口 + 多后端在当前门面契约下是否成立

作用域：`term_require`/`term_snapshot`/`term_liveness`/`term_argv`/`term_spawn`/`term_deliver`/`term_session_start`/`term_reclaim`/`term_cleanup` + 纯谓词 `term_deliverable`（`term.sh:109-256`）· 分派点 21 处 `if _term_app_backend`（`term.sh:89,92,94,109,112,144,158,163,173,179,192,199,206,210,214,217,220,223,228,231,242`）· 静态闸 `t4_scan_app_bare_hc` / `t4_scan_term_herdr_forbidden`（`tests/t4/lib.sh`）。

**判据（上收为契约 vs 可留实现层）**

- **主判据**：**调用方是否为它写代码**。调用方要写（`if`、拼参数、对 rc 分叉、解析返回字段）⇒ 必须上收；只需原样透传（`"${1-}"`）⇒ 留实现层。
- **派生 A（能力缺失的表达必须上收）**：禁止实现层自己 `exit`。现状违反：`term_session_start` 的 app 分支直接 `exit 2`（`term.sh:178-183`）——调用方无法区分「用法错 / 前提不满足 / 能力不支持」，第 3 后端必然再发明一个 rc。
- **派生 B（形参名不得带后端语义）**：`term_cleanup <herdr-session>`（`term.sh:205`）、`term_argv <pane_id>`（`term.sh:162`）。值本身已由 ADR 决策二定为不透明 handle，但**形参名**把后端写进了契约；`term_reclaim` 的 `<core> <scope>` 同理。

**逐态**

- **herdr-TUI**：**可行**——已是契约的完整实现（基线）。
- **herdr-app**：**有条件可行**——21 处分派真实存在，能力缺失用 `exit 2` 表达 ⇒ 需先补 P1/P2。
- **无端点 / CI**：**可行**——前提闸单点在 `nao-fleet.sh:262-272`，零后端调用已有保证。
- **未来第 N 后端**：**有条件可行**——P1–P4 全绿才成立；否则新后端「静默变成 herdr」。

**前提条件（P1–P4）**

- **P1 分派去二值化**：21 处 `if _term_app_backend; then <app>; else <herdr>; fi` 收敛为「后端名 → 实现前缀」的**单一分派点**。今天 `else` 恰好安全（`term_backend` 只放行 `''|herdr|app`，`term.sh:76-84`），加第三值后每个漏改的 `else` 都是静默串台面。
- **P2 能力矩阵**：每后端声明 `snapshot/liveness/reclaim/deliver/session_start/cleanup` 支持态；门面读矩阵决定 rc（统一「不支持 ⇒ 固定 rc + 一句原因」）。这是 foot 唯一可能的接入姿势。
- **P3 前提闸保持单一**：`term_require` 仍是唯一入口闸，第 N 后端的证据谓词与 Q1-C1 同源。
- **P4 后端事实不外泄**：12 列事实行已降私有（`_term_facts`，`term.sh:97`）；新后端只能经 `term_snapshot` 的 5 列进入业务层，禁新增公共列。

**foot / 单窗口宿主能用上舰队吗（本单只要结论）**

- 「一入口」层面：**能**——调用面不需要新函数。
- 「同一套能力」层面：**不能**——foot 无多路复用、无 pane 枚举 / 忙闲 / 投递 API；只能提供 `spawn` 与 `argv`，`snapshot/liveness/deliver/reclaim` 只能落「不支持」。⇒ 结论 = **一入口 + 能力子集成立，一入口 + 全能力不成立**；文档不得无能力限定地宣称「foot 也能用舰队」。

**失效反例（≥2）**

- ① 第 N 后端加进 `term_backend` 的 `case` 却漏改任一 `if _term_app_backend … else …`（21 处）⇒ 该面静默走 herdr。
- ② `ensure.sh` / `status.sh` / `close.sh` 出现 `_TERM_*`、`hc`、`herdr` 字面量（越过静态闸）= 一入口名存实亡。
- ③ 能力矩阵落成「实现层各写各的 `exit`」⇒ P2 退化为无（等价于今天的 `term.sh:181-182`）。

## 三、Q3：落点 A（app 分支给子进程注入后端身份）

作用域：`_term_app_spawn`（`term-app.sh:645`）· argv 形状 `"${SHELL:-/bin/bash}" -lc "$inner"`（`term-app.sh:725`）· `$inner` 构造（`ensure.sh:84`）· 子进程环境键 `NAO_TERMINAL`。

**结论：可行，但注入点应从 PRD 写的「`$inner` 前缀（同 `ensure.sh:84` 同型）」收紧为在 `_term_app_spawn` 内改写本地副本**（`inner="export NAO_TERMINAL=app && $inner"`，置于 `term-app.sh:725` 之前）。

- **① 门面纪律（决定性）**：`ensure.sh:84` 属业务层；在那里条件化 ⇒ 业务层必须知道「是否 app 后端」（要引入 `_term_app_backend` 或 `term_label`），直接破「业务区只调门面」（`term.sh:47-51`）。放 `_term_app_spawn` 则**结构性**满足「仅 app 分支」（该函数只被 app 臂调到，`term.sh:173-175`）⇒ AC6（TUI 侧 `grep -c NAO_TERMINAL` = 0）无需额外断言即成立。
- **② 比 `env` 形式更稳**：`-- env NAO_TERMINAL=app "${SHELL:-/bin/bash}" -lc "$inner"` 会被 `-l` 加载的 profile 反向覆盖（profile 的 `export` 晚于我们的前缀）；写成 `$inner` 前缀则**在 profile 之后执行，最后写入者胜**。
- **③ 幂等**：单键赋值幂等；不新增 label（label 是 `nao.*` 键集，`term-app.sh:40-46`）⇒ T601 判重/收敛语义零影响。
- **④ 不猜**：写的是**已判定**的后端（分派由 `_term_app_backend` 决定），与 Q1 的 B 正交。
- **⑤ 无 `hc` 侧通道**：本机实测 `hc run --help` **无** `--env`/`--env-file`（`--cwd/--on/--label/--parent/--keep/--bg/--timeout` 等），PRD 的「走 shell 前缀绕开」判断成立。若上游将来加 `--env`，那才是更优解（不依赖 `$SHELL` 行为）。

**隐患（记为实现约束，不阻塞）**

- **H1** `$SHELL` 非 POSIX 家族（如 fish）时 `export …` 语法错、整条 `-lc` 崩——这是**既有**风险（`$inner` 本已用 `&&`/`exec`），A 未加重；顺手改属另一件事，不夹带。
- **H2** 顺序必须是 `export … && $inner`（export 在前、`&&` 连接），否则失败语义变形；自检 = 一眼可读最终 `$inner`。
- **H3** 注入的是「粘性」键：子会话里再起 `herdr` TUI ⇒ 该值被带进 TUI pane（见反例②）。

**失效反例（≥2）**

- ① 有人把该行挪进 `ensure.sh:84`（「两后端共用更省」）⇒ TUI 侧 env 被写入，AC6 负控必红 + 门面纪律被破。
- ② 用户在 fleet 拉起的 app 会话里执行 `herdr`（起 TUI）：TUI pane 继承 `NAO_TERMINAL=app` 且 `HERDR_ENV=1`；在该 pane 里 `ensure` 会按 app 后端路由（`_term_app_exec` 连 app core，socket 合法）⇒ **静默串台**。这正是 §Q1「一半 B」冲突守卫要拦的态。
- ③ 该行被重构成 `env` 前缀 ⇒ H2 的 profile 覆盖面回来。

## 四、Q4：`HC_*` 与 `HERDR_ENV` 是否可能共现 —— **已实测共现**

**实测方法（只读、零副作用、可重跑）**

```bash
both=0; tui=0; app=0; none=0
for f in /proc/[0-9]*/environ; do
  e="$(tr '\0' '\n' < "$f" 2>/dev/null)" || continue
  h=$(printf '%s\n' "$e" | grep -cx 'HERDR_ENV=1')
  c=$(printf '%s\n' "$e" | grep -cE '^HC_(SCOPE|TERMINAL_ID|TERMINAL_SOCKET)=')
  if   (( h > 0 && c >= 3 )); then both=$((both+1)); pid="${f#/proc/}"; pid="${pid%/environ}"
       printf 'BOTH pid=%s argv=%s\n' "$pid" "$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | cut -c1-70)"
  elif (( h > 0 )); then tui=$((tui+1))
  elif (( c >= 3 )); then app=$((app+1)); else none=$((none+1)); fi
done
printf '共现=%d 仅HERDR_ENV=%d 仅HC三件=%d 皆无=%d\n' "$both" "$tui" "$app" "$none"
# 单点取证：tr '\0' '\n' < /proc/<pid>/environ | grep -E '^(HERDR_ENV|HERDR_SESSION|HERDR_SOCKET_PATH|HC_(SCOPE|TERMINAL_ID|TERMINAL_SOCKET)|NAO_TERMINAL)='
```

**2026-11-30 实测结果**（同一命令，两次采样）：

- 采样一：共现 **12**（全部是 `bash -c 'sleep 60; rm -f …'` = `ensure.sh:100` 的清理子 shell，运行在**私有测试 core 的 TUI pane** 内，该会话由本机 app 终端拉起）· 仅 `HERDR_ENV=1` 1 · 仅 `HC_*` 22 · 皆无 87。
- 采样二（QA 正在跑 T603 验证时）：共现 **2**——**一个常驻的舰队 TUI 会话** `pi --name pm`（`HERDR_SESSION=nao-qa603-neg`）及其启动命令，二者同时带 `HERDR_ENV=1` + `HC_SCOPE`/`HC_TERMINAL_ID`/`HC_TERMINAL_SOCKET`（= `/run/user/1000/herdr-core/default.sock`）· 仅 `HC_*` 28 · 皆无 88。
- ⇒ 共现不是边界想象，而是本机**日常路径**：从 app 终端 `session-start` 起的 herdr TUI 会话，其 pane **整段生命周期**都带两族证据（父进程 env 被 pane 继承）。数量随时间漂移（清理子 shell 只有 60s 命），但结构不变。

- **关键**：共现时 `HC_*` 是 **stale 但完全合法**——`HC_TERMINAL_SOCKET=/run/user/1000/herdr-core/default.sock` 真实存在且是 socket，`term-app.sh:122-150` 的全部守卫都能过。⇒「哪个证据更强」机器判不出来，只能判「冲突」，处置由契约规定。
- **反面实测**：herdr TUI server（`/usr/bin/herdr server`）本身零 `HERDR_ENV`/零 `HC_*` ⇒ 纯 TUI 面的 pane 不带 HC ⇒「TUI 一定共现」也不成立，**取决于启动者的 env**。

**未验项（不作结论，写到到期判定要点）**

- **U1**：从**纯 TUI pane** 里 `hc run` 起 app 终端 ⇒ 新 app 终端是否继承 `HERDR_ENV=1`。判定要点：新终端内 `tr '\0' '\n' </proc/self/environ | grep -cx HERDR_ENV=1`；若 =1 ⇒ 共现不止发生在 TUI 侧，Q1-C2 强制化。
- **U2**：本机纯 TUI 态的出现频率（只影响共现概率，不改结论）。

**AC7 增补建议（供 PM 写进 PRD；不依赖 B 是否做）**

- 仅 `HERDR_ENV=1` ⇒ herdr TUI 面（闸 = `term-herdr.sh:51`）。仅 `HC_*`（三件套齐 + socket 校验过）⇒ app 面。都无 ⇒ 默认 herdr + `status/ensure` 走 `term_require` exit 3（文案点名缺 `HERDR_ENV`）。
- **共现** ⇒ 有显式 `NAO_TERMINAL` 则按显式（今天的行为，也是本机实测唯一可行解）；无显式 ⇒ 一行 stderr 点名冲突 + 两个候选的粘贴行 + 非零（**不是**笼统 exit 3，也**不是**一律 fail loud）。
- 若 B 不做（推荐），该格退化为「显式 `app` ∧ `HERDR_ENV=1` ⇒ exit 2」（§Q1 的一半，D1）。

## 五、风险清单

- **风险1 共现静默串台**（§Q3 反例②）：影响 = 操作到错 core / 别人的窗口；应对 = D1 冲突守卫（1 处 + 1 用例）。
- **风险2 check 自描述漂移**（Q1-C3）：影响 = AC4 与 `cases/34` 每跑必 warn；应对 = 若做 B，`check.sh:85` 与 D3 同批改，禁长期挂「解析失败只 warn」。
- **风险3 第 N 后端静默落 herdr**（Q2 反例①）：影响 = 回到双实现漂移前夜；应对 = P1 单点分派 + 静态闸（`else` 臂禁出现新实现调用）。
- **风险4 用例面被形态污染**：现状已由 `tests/t4/run.sh:222`（显式 `export NAO_TERMINAL="$BACKEND"`）+ `lib.sh:899-920`（禁用例内 `unset`/空赋值）挡住 ⇒ 做 B 时该约束**不得放宽**。

## 六、需 PM 拍板的决策点

- **D1（Q1 收口）**：**B 本单不做**（推荐），仅加「显式 `app` ∧ `HERDR_ENV=1` ⇒ exit 2」冲突守卫；或 **做 B 全量**（则须先补新 ADR 取代 `2026-11-24-herdr-app-backend.md:17` + 改 `check.sh:85` + AC7 三态用例，Effort ≥2 人日，发布节奏重评为 MINOR）。
- **D2（Q4 / AC7 文案）**：共现格按「显式优先；未显式 ⇒ 冲突报错」写入 PRD（推荐）；**不要**写「共现 ⇒ 一律 fail loud」（会判死本机合法嵌套态）。
- **D3（Q3 落点措辞）**：A 的注入点改为「`_term_app_spawn` 内改写本地 `$inner`」，PRD §三 的「与 `ensure.sh:84` 同型」相应订正（收窄，不改 AC）。

## 七、ADR 判定

- 若 **D1 = 不做 B**：**本批不需要 ADR**——结论 = 维持既有两条决策（后端身份显式声明：`2026-11-24-herdr-app-backend.md:17`；门面中性：`2026-11-25-term-facade-neutral-contract.md`），A 与冲突守卫都不改结构性契约。
- 若 **D1 = 做 B**：需新 ADR（取代上述 17 行；记录判定优先级与共现格语义）。

## 八、连带同步清单（按推荐拍板时）

- PRD §三「与 `ensure.sh:84` 同型」措辞 · §七 AC7 共现格文案 —— Owner **PM**（D2/D3）。
- `term-app.sh` 注入点 + 入口冲突守卫 + 用例 —— Owner **rd-infra**（本单落地）。
- 若改判做 B：`check.sh:85` · `tests/t4/cases/34:228` · 新 ADR —— Owner **rd-infra** / **arch-designer**。
- 证据与来源：全部为仓内 `文件:行` + 本机只读实测（§四 命令与两次采样）；**未检索外部来源**（本单不涉业界方案对照）。

- 修订：2026-11-30 首版（Q1–Q4 结论 + D1–D3 待拍）
- 修订：2026-11-30 记录 PM 裁决（D2/D3 接受 · D1 挂起 · 长度偏离获接受）
