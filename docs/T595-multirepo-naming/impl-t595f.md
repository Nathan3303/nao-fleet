# T595-F 实现说明 · tab 条显示（rd-infra）

- 任务：T595-F（Issue #290 · 方案 F 第 3 步）· 分支 `feat/290-tab-rename` · 更新：2026-11-28
- 指针：设计 `docs/T595-multirepo-naming/design.md §4`（实测：app 唯一能改 tab 条文字的是 `herdr-app do tab.rename`）

## 做了什么

- **显示串单一构造点** `term_tab_label <名> <仓基键> [组前缀]` → `[<组>/]<名> · <仓基键>`（两后端同一串）。
- **app**：spawn 成功后 `_term_app_tab_rename <tab_id> <串>`（`herdr-app do tab.rename --id … --name …`，带 `HC_SOCKET`）；
  **失败只 warn**（`tab 条改名失败…（只影响显示，spawn 仍成功）`）—— 不影响 spawn 成败与 rc。
- **TUI**：`tab create --label` 与 `_term_herdr_layout_converge` 的期望标签**同一构造点** ——
  否则每次 ensure 都会把 tab 改名回旧串（幂等性被打破）。`repo_key` 由 `ensure` 相位 1 算定后传入（spawn 内零重算）。
- 夹具：`tests/t4/fixtures/herdr-app`（记 `T4_HERDR_APP_LOG`；`HERDR_APP_FAIL=1` 只对 `do tab.rename` 注入失败）。
- 用例：`cases/44` ⑰ 段（显示串 / 两仓可区分 / 失败降级 / rename 后 status+close 仍可用）；`cases/33`/`cases/40` 的 tab 条断言随格式更新。

## 判据 5（真正的风险点）实测结论：**rename 不破坏匹配**

`status` / `close` 的 tab 关联走 **tab id**（`herdr.tab` label 存 id；`_term_app_mint_tab` 也是确定性 id），不读 tab 的 name/where；
`⑰⑤` 两条（rename 后 `status` 仍判在线、`close` 仍能回收）实跑 PASS。

## 判据 4（幂等）：**已解 —— T601（Issue #292）**，方向 ② dedupe 前置

**根因揭晓（T595-F 那轮「[DBGD] 打不出来」的真相）**：不是 `<( … )` 子进程丢变量、也不是 set -e 短路 —— 是我把 dedupe 代码**插错了分支**：插在 `--card` 分支里，而 `ensure pm@<仓>` 走的是普通 role 分支，代码**根本不在执行路径上**（教训：调试输出打不出来时，先证明「这行代码到底有没有被走到」，再怀疑输出层）。

**T601 实现**（同批 `fix/292-ensure-idempotent`）：

- `_ensure_dedupe_name <key> <role> <repo>`（ensure.sh）：同仓基键（`nao.repo` label 优先，**缺则按 facts cwd 推导**，与 status 的 label→cwd 顺序一致）+ 同角色 + `term_liveness` verdict `online` ⇒ 返回既有会话名；finished/陈旧残留不命中（仍走 spawn 前清理路径 ⇒ `cases/44 ⑧` 不受影响）。
- **dedupe 先于槽位分配**（普通 role 与 card 两个 resident 分支都加了；`--force` 旁路）：命中 ⇒ `disp` 复用既有名，相位 2 判重命中 `same` ⇒ 既有「已在运行 ⇒ 跳过」+ effect=0。**未动 `_ensure_pick_num`**（方向①已被否）。
- **判据 2 收敛**：相位 2 `same` 分支经门面 `term_tab_converge`（term.sh；TUI 无事后改名 API ⇒ no-op，design §4 实测边界）调 `_term_app_tab_converge_name`：tab id 用与 spawn 同一确定性算法 `_term_app_mint_tab(space, name)` 重算（app 无 tab.info），每次 same 命中都 rename 到期望串 ⇒ 幂等 + 自愈被外部改过的串；失败 warn-only。
- **顺带修了一个 T595-B 的错位**：相位 2 `_spawn_try` 原来传的是循环外残留的 `$base_label`（**末目标**的）⇒ 同一条 ensure 多目标时，前面目标的 `nao.repo` 会被写成末目标的仓基键。改传 `t_keys[$i]`（相位 1 每目标算定，spawn 内仍零重算）。`cases/44 ⑰④b` 钉住：双目标各归各仓。
- **升级窗口保护（PM 第五处判据，v0.37.4 合并前补）**：v0.37.3 的多目标错标会留下「`nao.repo=A` 但 cwd=B」的终端；dedupe 若只看 label 会把它当「本仓已在运行 ⇒ 跳过」，**把错标永久固化**。`_ensure_dedupe_name` 在 role 命中后加 **label↔cwd 一致性**（与 status 同一套裁决，不另写）：cwd 可读且在目标仓内 ⇒ 一致；可读但不在 ⇒ **冲突 ⇒ 不 dedupe + 一行原因**（warn 点名 `nao.repo=… 与 cwd=… 冲突`）；cwd 不可读 ⇒ **不加**冲突判定（实测该态 dedupe 不命中——是 `term_liveness` 层拦的，非本校验的功劳；「cwd 不可读 + online」当前无夹具可造 ⇒ **未覆盖项**，如实记录）。断言 `cases/44 ⑰④c`：造错标终端（nao.repo=A、cwd=B、**fgcwd=A** ⇒ `term_liveness` 的仓过滤会放行 —— 夹具为此给 hc-double 加了 fgcwd 按终端覆盖，缺省回落 cwd 不动既有行为）⇒ `ensure @A` 不说「已在运行」、另起 pm2、给一行原因。变异（关掉校验）⇒ **5 条红**（dedupe 吃掉错标终端）—— 该校验真正承重，不是 `term_liveness` 兜底的复读。
- T602（探针固化）：QA 终验用的两条临时探针固化为 `⑰④c⑥/⑦` 常驻断言，并按 PM 口径给 ⑥ 配了**机械守卫** `⑰④c⑥b` —— ⑥ 错标终端的 `nao.repo` **未被改写**（行为面：读真值；变异 = 期望值换键 ⇒ 红，只证明读了真值）· ⑥b **归属 label 写入点唯一**（app 仅 spawn 一处 `--label "$TERM_APP_LABEL_REPO=`，常量定义行不算）；⑥b-2 按 PM 口径走「**不许写**」：ensure/status/close 三模块**非注释行**里 `--label|set label|label set|TERM_APP_LABEL_REPO=|fleet_meta_write` 任何形态计数 = 0 —— 覆盖 QA 变异 C（门面调用 + 字面量 `"nao.repo="` 的合规外衣写法）与空格变体（`set  label` / `label  set`），三个变异均必红；读取点（`_term_app_field … "$TERM_APP_LABEL_REPO"`）天然不匹配，注释行剥除防假阳性· ⑦ warn 指路 `close <名>` 在位（变异 = 删 impl 文案 ⇒ 红）。
- 判据 4 的断言（`cases/44 ⑰④`）：重跑 ⇒ rc=0 · effect=0 · 名字不变（不出现 pm2）·「已在运行」· tab 串收敛；⑰④n 负控（sed 删 dedupe 调用 ⇒ 必新建 pm2）。夹具注意：hc-double 字段文件**无尾换行**，名字列举须逐行 printf（粘连串会让 `grep -x` 假红）。
- `functions.txt` 243 → **246**（`_ensure_dedupe_name` + `_term_app_tab_converge_name` + 门面 `term_tab_converge`）。

未覆盖（记录不扩）：verdict 为 `unknown`/`integration-missing` 的同仓 peer 不参与 dedupe（判据 1 的排除项）—— 该态本就拒绝自动拉起（T563 fail-closed），造不出「dedupe 误吃 unknown」的可测现场，硬造夹具会把两种病混进一条断言。
