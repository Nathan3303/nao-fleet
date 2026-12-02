# v0.41.0 — 在桌面版里不用再手动声明后端了

> 状态：**已核验**（2026-12-02 · `dist-tags.latest = 0.41.0` · `dist.integrity` 与本地 `git archive v0.41.0` + `npm pack` **逐字节一致**：`sha512-8hs99fZhZ090rR+3S54LuuOFswI6TAJGiCZhHl3qAiR9qp+4s8FpXl9ZkZIhvao4ekQHCcyhuadlAQWHbz7UnA==` · 328,573 B · `dist.shasum ba33c23c…`）

日期：2026-12-02 · 归属任务：**T612**（本版另含 T611 / T610）· 类型：**MINOR（新增自判能力，TUI 默认行为不变）**

## 一句话

以前在 herdr 桌面版（desktop app）的终端里，每条舰队命令都得先 `export NAO_TERMINAL=app`，不设就按 TUI 走；现在命令**自己看环境判断**你是在 TUI 还是桌面版，不用再手设。

## 本次更新

- **桌面版里开箱即用。** 在 app 的终端里直接 `./.pi/nao-fleet.sh ensure qa` 即可，不再需要 export。命令按现场证据判断：有 `HERDR_ENV=1` ⇒ 走 TUI；否则有 `HC_*` 终端身份键 ⇒ 走桌面版；两者都没有 ⇒ TUI（与之前一致）。
- **体检会告诉你「谁判的」。** `check` 的「生效后端」行现在能区分「你显式设置的」和「命令自己判的」，自判时给出依据的证据名（如 `自判：HC_TERMINAL_SOCKET`）。
- **串台时不再罢工。** 桌面版终端里开了一个 TUI pane，环境里两族证据都在 —— 以前这种情况容易被判成异常；现在按**TUI 优先**取值（等于今天的结果），并在 `check` 里提示「另有桌面版证据」。只有你**显式**写了 `NAO_TERMINAL=app` 而又身处 TUI 时，才会一行提示后拒绝执行（行为与之前一致）。
- **入口检查不再误报。** 上一版新增的「活文档残留旧路径」提示会误伤历史归档与「旧的路径已移除」这类叙述句，现在只统计**真的还在当命令用**的旧写法。
- **开工卡的「角色链」更清楚了。** 以后每张卡的角色链都带二级列表，一句话说明每个角色这轮要做什么。

## 请留意

- **TUI 用户完全不受影响。** herdr TUI 里的一切输出、行为与上一版逐字一致（连输出行数都不变）。
- **显式值永远优先。** 写了 `NAO_TERMINAL=herdr` 或 `=app` 就照写的来，不被自判覆盖。
- **已知限制**：如果桌面版是**从 TUI pane 里启动**的，它带下来的环境会让命令判成 TUI（与今天一致）。此时显式写 `NAO_TERMINAL=app` 仍会撞上「显式值与 TUI 证据矛盾」的守卫；逃生行是 `env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH NAO_TERMINAL=app …`。
- **`status --json` 没变**（不新增字段，避免动机读契约）。

## 技术细节（可略过）

- 判据只认身份键：`HERDR_ENV`（TUI）vs `HC_SCOPE`/`HC_TERMINAL_ID`/`HC_TERMINAL_SOCKET`（桌面版）。**不判 socket 是否存活**、不读进程表、不 fork —— 可用性（socket 活、`hc` 在 PATH、窗口在跑）仍由既有前提闸门 `exit 3` 表达；`HERDR_SESSION` 不作为证据（default 会话不导出该键，实测）。
- 实现：具名常量 `_TERM_DEFAULT_FORM` + `_term_detect_form`（定义在赋值行之前，恒 rc=0、零 stderr、零 fork）→ `NAO_TERMINAL="${NAO_TERMINAL:-$(_term_detect_form)}"`；`NAO_TERMINAL` 赋值点仍**恰 1 处**（静态 lint 判据未改）。
- 来源展示由 `term.sh` 门面单点渲染，`check` 摘要与详报两处都调它，避免文案漂移；来源变量为同进程普通变量、**不 export**。
- 连带同步：`check.sh` 默认后端解析改指具名常量（保持文档一致性守卫有效）· 默认值探针块改为**两族 env 全清** · `fleet/functions.txt` 与计数断言随新增函数同步 · `term-app.sh`/`status.sh` 里「unset 即逃逸」的指路文案改为「显式 `NAO_TERMINAL=herdr`」。
- 附带：入口残留探针（排除 `archive`、只计命令形态）· 开工卡模板「角色链」二级列表。
- 决策：`docs/T612-auto-backend/adr-auto-backend-detection.md`（收窄既有桌面版 ADR 的「禁止按 env 自动探测」条款，保留「不可盲信 env」教训）；评审 `docs/T612-auto-backend/arch-review.md`。
- 门禁：`check` rc=0 · `roles=7` · `files=75` · 默认档 `npm test` **53 例 · PASS 53 / FAIL 0** · SKIP=1（环境）· NOTE=18（白名单）· 断言行 3372（0 FAIL）；`test:t4:full` **0 FAIL**，rc=1 仅因 `T4_REQUIRE_FULL=1` 撞 `cases/32` 的 `form=app` 环境 SKIP（本机无 TUI 生产端点）。
- 回归护栏：纯 TUI 形态的 `check` 输出与上一版（tag `v0.40.0`）worktree **逐字 diff 为空**；QA 自造 4 条变异（默认值改错 / 分支顺序反转 / 去 archive 排除 / 正则放宽）均按预期翻红。
