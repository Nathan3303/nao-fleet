# ADR：后端形态自判（`NAO_TERMINAL` 未设时按身份键推断）

- 状态：已接受（待落地）
- 更新：2026-12-01
- Owner：arch-designer
- 指针：PRD `docs/T612-auto-backend/prd.md` · 评审报告 `docs/T612-auto-backend/arch-review.md` · 被本 ADR 收窄的既有决策 `docs/adr/2026-11-24-herdr-app-backend.md`（§决策「禁止按 env 自动探测」+ §备选 4）

## 背景

- app 终端里每条命令都要手工 `export NAO_TERMINAL=app`，不设就按 TUI 走（`term.sh` 明写「不做形态自判（自判另立项）」）；用户要求命令自判、拒绝 `.bashrc` 介入。
- 既有 ADR 明文「禁止按 env 存在性自动探测」，理由是该 ADR 实测到「从 TUI pane 起的 app 终端会同时继承 `HERDR_*` 与 `HC_*`」；本 ADR 必须正面处理这条实测而不是绕开它。
- 两条族的注入事实（官方文档 + 本机 `/proc` 实测）：herdr 给**每个 pane 进程**注入 `HERDR_ENV=1`/`HERDR_PANE_ID`/`HERDR_BIN_PATH`/`HERDR_SOCKET_PATH`（**不含** `HERDR_SESSION`）；app 侧给每个终端注入 `HC_SCOPE`/`HC_TERMINAL_ID`/`HC_TERMINAL_SOCKET`。两族都可能被**进程继承**带进对方介质。

## 决策

1. **未设/空串 ⇒ 自判，TUI 优先**：`HERDR_ENV=1` ⇒ `herdr`；否则 `HC_*` 任一在场 ⇒ `app`；否则落常量默认 `herdr`。显式值永远优先，不推断、不覆盖。
2. **两族并存（未设时）不拒绝执行**：按上述优先级取值，`check` 显示被忽略的另一族证据；`exit 2` 只保留既有语义 —— **显式值 vs 强证据矛盾**（T603：显式 `app` ∧ `HERDR_ENV=1`）。
3. **判据只判「我是谁」，不判「能不能用」**：自判只读身份键、不 fork、不读进程表/终端标题、不 stat socket；`socket 在 / hc 在 PATH / app 窗口在跑 / protocol 22` 全部留在前提闸门（既有 `exit 3` + 单行指路）。
4. **默认值与赋值点仍单点**：`NAO_TERMINAL` 赋值点仍恰 1 处；默认形态字面量收进一个具名常量，检测函数只引用它、不重述。

## 理由

1. 业务匹配：app 用户在终端里直接可用，TUI 用户输出逐字不变；不动 shell 配置。
2. 成熟度：两族注入键均有官方文档与 `/proc` 实测支撑；继承泄漏是**已知环境事实**而非未知风险，故用确定性优先级而非拒绝执行。
3. 团队能力：判据集中在 `term.sh` 单文件、可用 env 组合穷举测试；无需引入新依赖或后台探测。
4. 成本：零额外进程、零网络、零落盘；代价是「app 由 TUI pane 启动」形态下仍判 TUI（= 今日行为）。

## 对照过的备选模式

1. **维持现状（只认显式值，靠手工 export / `.bashrc`）** —— 适用：形态切换极罕见；代价：每用户每天一步手工 + app 终端未设时静默落 TUI（`exit 3`）。不采纳：用户明确拒绝 shell 介入，且证据可观测。
2. **自判 + 两族并存即 `exit 2`（原 PRD 原案）** —— 适用：两族证据真互斥；代价：实测两向继承都存在（app 端继承 `HERDR_*`；TUI server 继承父 env ⇒ 其 pane 继承 `HC_*`，`/proc` 已证 pane 继承 server env），`[ -S ]` 在泄漏时仍为真 socket ⇒ 零判别力；结果是把今天**可用**的「app 终端里开 TUI pane」变成 `rc=2`。不采纳。
3. **自判 + TUI 优先 + 可用性归闸门（采纳）** —— 适用：泄漏态存在且当前行为可接受；代价：泄漏态沿用今日结果。采纳（与仓内既有形态谓词 `tests/t4/cases/27::t27_form` 同源）。
4. **fork 级自证（`hc get $HC_TERMINAL_ID` / `herdr pane current` 回读「我是谁」）** —— 适用：要求零歧义；代价：每条命令多 fork、读进程/终端事实，且用户 `cd` 后 cwd 比对必失配。不采纳：违背零开销 NFR 与 BR2「不读进程表」。
5. **懒解析（`NAO_TERMINAL` 保留用户意图，另设门面 accessor 判形态）** —— 适用：所有读点都走门面；代价：需改 `term-app`/`status`/`check`/入口的全部读点并新增静态闸。不采纳：改动面与「唯一赋值点」契约冲突，收益不及。

## 后果与风险

- 正面：app 终端零手工；TUI 逐字不变；判据单一（身份）/失败面单一（前提闸门）；`check` 可自证「谁判的、依据哪条证据」。
- 负面：app 若从 TUI pane 启动（继承 `HERDR_*`），未设时仍判 TUI（静默落错 core，与今日一致）；显式 `app` 在该形态仍 `exit 2`（T603 不变）。
- 风险：第三方 herdr 版本改变注入面（第三族或撤 `HERDR_ENV`）⇒ 需升级探针（`tests/t4` 静态断言 + 真机形态用例）；`HERDR_SESSION` 在 default 会话不存在（已实测），判据不得依赖它。

## 限制与已知边界

- 只锁 herdr / app 两族；不覆盖跨机 `hc --on`、Windows 真机、第三形态。
- 判据不含 socket 存活与窗口在跑；这两项由前提闸门 `exit 3` 表达。
- 逃生行 = 显式 `NAO_TERMINAL=herdr`；app 形态被继承键挡住时用 `env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH NAO_TERMINAL=app …`（文案下沉实施报告）。

## 相关指针

- 判据实施约束、AC 增删与连带同步清单：`docs/T612-auto-backend/arch-review.md`。
- 被收窄的既有决策：`docs/adr/2026-11-24-herdr-app-backend.md`（其备选 4 结论仅保留「不可盲信 env 存在性」，不再保留「禁止自判」）。

## 参考来源

- [Add Herdr support to your agent](https://herdr.dev/tui/docs/add-herdr-support/) · 访问 2026-12-01 · 「Every process in a Herdr pane inherits these environment variables」（列表为 `HERDR_ENV`/`HERDR_PANE_ID`/`HERDR_BIN_PATH`/`HERDR_SOCKET_PATH`，**无** `HERDR_SESSION`），支撑「`HERDR_ENV=1` 作 TUI 身份键」。
- [herdr-app `src/SKILL.md`](https://github.com/herdrdev/herdr-app/blob/master/src/SKILL.md) · 访问 2026-12-01 · 「Your terminal address is `$HC_TERMINAL_ID`」，支撑 app 族身份键。
- [Agent automation](https://herdr.dev/tui/docs/agent-automation/) · 访问 2026-12-01 · 「A running process keeps its launch-time Herdr environment」，说明 pane env 是启动期快照 ⇒ 继承泄漏是结构性事实而非偶发。
