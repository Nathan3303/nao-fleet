# 评审报告 · T612 后端形态自判（Issue #316）

- 状态：定稿 · 2026-12-01 · Owner：arch-designer
- 指针：PRD `docs/T612-auto-backend/prd.md` · 开工卡 `docs/T612-auto-backend/kickoff.md` · ADR `docs/T612-auto-backend/adr-auto-backend-detection.md`
- 输入核对：PRD（§五 BR1–BR8 / §七 AC1–AC11 / §九）/ kickoff 齐；NFR 基线（零开销、零噪音、确定性、可诊断、幂等）齐；关联仓库 = 本仓；缺项 = 无。

## 一、结论

**可行（ADR 已签，PRD 主体已同步）**。自判本身成立；原案两处判据（「两族并存 ⇒ exit 2」与「`[ -S ]` 参与判据」）与实测不符，已按本报告 §三 收窄并随 `606e136` 落进 PRD 的 TL;DR/§二/§五 BR2–BR4/§五 BR9/§七 AC4–AC5/AC11。**余下 6 处口径残留（§三）与 7 项实施面连带清单（§四）必须先修/纳入再派 rd-infra**，否则 RD 会按互相矛盾的条款实现，QA 也会按旧口径判。

技术签字条件（5 条，缺一不放行）：① 共存不拒绝执行，按 TUI 优先取值（已入 BR4/AC4）；② socket 存活不参与判据、归前提闸门（已入 BR2/AC5）；③ 判据只用身份键（零 fork）；④ `check` 的「自判来源」由门面单点渲染；⑤ 连带同步清单（§四）全项落进同一 PR。① ② 已达成，③④⑤ 待 RD 实施时兑现。

## 二、五问逐项

### 1. 证据族是否互斥且可信 —— **不互斥；`[ -S ]` 不构成判别力；重合时按优先级取值，不 fail loud**

- **两族注入事实**：herdr 官方文档写明「每个 herdr pane 里的进程都继承 `HERDR_ENV`/`HERDR_PANE_ID`/`HERDR_BIN_PATH`/`HERDR_SOCKET_PATH`」；app 侧身份键是 `$HC_TERMINAL_ID` + `HC_SCOPE` + `HC_TERMINAL_SOCKET`。两族都由**介质在自己 spawn 的子进程里注入**，因此「本介质注入」与「从父进程继承」在 value 层完全同形。
- **两向泄漏都存在，且都不是偶发**：
  - TUI → app（已实测过，见 ADR `2026-11-24-herdr-app-backend` §背景）：从 TUI pane 启动 app ⇒ app 进程带着 `HERDR_*`，它 spawn 的每个 app 终端都带 `HERDR_ENV=1`。
  - app → TUI（本机结构证明）：TUI pane 继承 herdr server 的进程 env（本机 pid 1484 与 server pid 1062 的 `SYSTEMD_EXEC_PID`/`INVOCATION_ID` 一致即证）；若 server 由带 `HC_*` 的 shell（app 终端）启动，其所有 pane 都带 `HC_*`。官方亦确认 pane env 是「launch-time 快照」，继承不是 bug。
- **`[ -S ]` 为什么不够**：泄漏时 `HC_TERMINAL_SOCKET` 指向的正是 app core 的**活 socket**（本机 `/run/user/1000/herdr-core/default.sock` 实测为真 socket），`[ -S ]` 恒过。它唯一能挡的是「app core 已退出」的 stale env，那是**可用性**问题，不是身份问题。
- **本机当前态（2026-12-01，`/proc` 只读实测）**：本会话（app 终端 `t57`）只有 `HC_*`、`[ -S ]` 为真、**无 `HERDR_*`**；`herdr-app` 进程（pid 8029）env 里两族都无（`HC_*` 由 app 对每个终端单独注入）；唯一的 TUI pane（pid 1484）有 `HERDR_ENV=1`/`HERDR_PANE_ID=w8:p1`/`HERDR_SOCKET_PATH=~/.config/herdr/herdr.sock`、**无 `HERDR_SESSION`**、无 `HC_*`；可读进程里 24 个带 `HC_TERMINAL_SOCKET`、0 个同时带 `HERDR_ENV=1`。⇒ 主路径（PM 实测①）干净，但泄漏机制的通道是通的。
- **结论（可辩护的判据）**：`HERDR_ENV=1` ⇒ TUI；否则 `HC_*` 在场 ⇒ app；否则默认 herdr。**重合（未设时）不 exit 2**，理由三条：① 重合是继承产物，不是「矛盾指令」，fail loud 的原始语义（T603）是拦「显式意图 vs 环境矛盾」；② 会把**今天可用**的「app 终端里开 TUI pane」变成 `rc=2`（回归）；③ 仓内已有同源判据 `tests/t4/cases/27::t27_form` 明确「共现按 **TUI 优先**」且「禁读 `NAO_TERMINAL`」——生产判据必须与它一致，否则测试与被测对象两套口径。
- **补充（BR2 订正）**：`HERDR_SESSION` 不能当证据 —— 本机 default 会话 pane 实测**不导出**该键，官方 pane env 列表也没有它；把它写进「herdr 族证据」会让 default 会话的自判依赖一个不存在的键。
- **为什么 TUI 优先而不是 app 优先**：TUI 优先时，泄漏态的结果 = 今日结果（零回归）；app 优先则会把「TUI pane 里新增的 pi 会话」（pane 继承父 `HC_*`）判成 app，等于让 TUI 宿主 spawn 出 app 语义的子会话 —— 错得更深。故顺序不可反。

### 2. 单一赋值点写法 —— **可接受，但必须同时改 `check` 的解析点，并有 4 个硬条件**

- 建议形态（`herdr` 字面量仍只出现一次，`grep -cE '^NAO_TERMINAL='` 仍 == 1）：
  `_TERM_DEFAULT_FORM="herdr"`（具名常量，机器可读）→ `_term_detect_form`（定义在常量区之上，无证据时输出 `$_TERM_DEFAULT_FORM`，不重述字面量）→ `NAO_TERMINAL="${NAO_TERMINAL:-$(_term_detect_form)}"`。
- **硬条件 1（顺序）**：检测函数必须在赋值行**之前**定义（同文件），否则 source 期报「命令未找到」；这条要写进注释，否则未来搬迁会静默踩。
- **硬条件 2（全函数）**：`$( )` 里失败会传染（`set -e` 下赋值即失败）⇒ 检测函数恒 `rc=0`、只吐一个词或空、零 stderr、零 fork、零 `die`（AC8 的「自判不得成为新的失败点」靠这条实现，而不是靠 `|| true` 包一层）。
- **硬条件 3（来源可辨）**：`$( )` 是子 shell，证据名丢了 ⇒ 需要赋值前快照 `_NAO_TERMINAL_GIVEN="${NAO_TERMINAL:-}"`（区分显式/自判）+ 一个只做重算的 `_term_detect_origin`（输出证据名，仅 `check` 用）。两者必须由**四组合用例**断言映射一致（否则两条实现会漂移）。
- **硬条件 4（既有解析点）**：`check.sh:85` 用固定 sed 从赋值行抽默认后端（`^NAO_TERMINAL="\${NAO_TERMINAL:-\(…\)}"$`）。改行后它抽不到 ⇒ 走「端前提声明比对跳过」分支，等于**把 `#124` 立的文档一致性守卫静默关掉**（还是 warn 行，会被当做噪音忽略）。正确做法：`check` 改为解析 `_TERM_DEFAULT_FORM` 常量，并加一条断言「`NAO_TERMINAL` 赋值行引用了该常量」。
- 更稳的等价写法 = 上面这个（默认字面量单点 + 解析点改指常量）；不建议「懒解析」（需改全部 `${NAO_TERMINAL` 读点、与唯一赋值点契约冲突，见 ADR 备选 5）。

### 3. 冲突守护语义 —— **分界：拦「显式意图 vs 强证据矛盾」，不拦「环境里有两族证据」**

- **该拦**（保持 T603 原语义，可原样保留文案）：显式 `NAO_TERMINAL=app` ∧ `HERDR_ENV=1`。理由是「你下了指令，而环境说你在另一个介质里」，机器无法替人裁决；命令未执行、零副作用。
- **不该拦**（新）：`NAO_TERMINAL` 未设 + 两族并存。这是**继承**产物，没有意图可冲突；拦了就是「环境不够干净就罢工」，并把 §二.1 里的可用配置变成回归。
- 三判例（写进用例）：
  - app 终端里开 TUI pane（`HERDR_ENV=1` + 活 `HC_*`）⇒ 判 TUI，`rc=0`，输出与今日逐字一致（**回归护栏**）。
  - app 由 TUI pane 启动（app 终端带 `HERDR_ENV=1` + `HC_*`）⇒ 判 TUI（= 今日），`check` 显示「另有 app 证据」+ 逃生行；显式 `app` 仍 `exit 2`。
  - 纯 app（无 `HERDR_*`）⇒ 判 app（本单主线）。
- 附带文案改进（建议纳入）：T603 冲突提示目前只给 `NAO_TERMINAL=herdr` 一条逃生行；「app 由 TUI 启动」的现场需要另一条：`env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH NAO_TERMINAL=app …`。

### 4. 是否要 ADR —— **要，已落盘**

三条理由：① 既有 ADR `2026-11-24-herdr-app-backend` 在**决策条款**里明文写「禁止按 env 存在性自动探测」，不写新 ADR 就是让活 ADR 与代码长期对骂；新 ADR 以「收窄既有决策」显式 supersede 该条（保留其「不可盲信 env 存在性」的教训）。② 改的是**后端选择契约**（谁决定形态、判据边界在哪、失败面归谁），属结构性。③ 边界决定（身份 vs 可用性分离）会被后续任务引用，必须有稳定载体。无 ADR 的判据（若有人主张）需同时满足「不改变既有条款 + 无新边界」——本例两条都不满足。

### 5. 非范围是否遗漏 —— **有 12 项，其中 7 项必须一起做**

> 以下 7 项在 PRD §三「范围内」尚未列明：RD 若只按现范围做，会踩「改行即红」与「变异假绿」。PM 应先补进 §三 范围与 §七 门槛。

必须一起做（漏了就出假绿或半死守卫）：

1. `check.sh:85` 默认后端解析（见 §二.2 硬条件 4）——Owner `rd-infra`。
2. `tests/t4/cases/06:788` 精确断言 `NAO_TERMINAL="${NAO_TERMINAL:-herdr}"`（改行即红）——Owner `rd-infra`。
3. `tests/t4/cases/28:441` 的**变异自证**用 `sed` 替换该精确行证明「未设 golden 非空转」；改行后 sed 不再匹配 ⇒ 变异未生效、先红后绿变**假绿**——Owner `rd-infra`（变异锚点改到 `_TERM_DEFAULT_FORM`）。
4. 默认值探针块的 host 依赖：`cases/06:986`（未设）、`cases/28`（未设 golden）、`cases/44`/`cases/45` 的 default-value-probe 都只清 `HERDR_*`，**不清 `HC_*`**；在本机这类 app 终端里跑，改后未设会被自判成 app ⇒ golden/断言必红。探针必须两族全清——Owner `rd-infra` + `qa`。
5. `fleet/functions.txt` 的 total（260）与 `cases/06` 三处硬编码 260 的断言：新增 `_term_detect_form`（+可能的 `_term_detect_origin`）必须同行登记并改 total——Owner `rd-infra`。
6. 「生效后端」行有**两个渲染点**：`nao-fleet.sh:287`（check 摘要）与 `check.sh:1254`（详报）。自判来源文案必须收进 `term.sh` 门面单点渲染，两个调用点都调它（否则两处文案必然漂移，且违反 T567 门面契约）——Owner `rd-infra`。
7. 指路文案失效：`term-app.sh:124/132/158/162/956` 与 `status.sh:54/487` 都写「不想用 app 后端请 unset `NAO_TERMINAL`」——自判后 unset 不再能逃离 app，必须改成「显式 `NAO_TERMINAL=herdr`」并补继承泄漏的逃生行——Owner `rd-infra`。

建议一起做：

8. `.agents/common/intercom-protocol.md:35`（「未设/空串 ⇒ herdr」「矛盾守卫」两处口径）与 `AGENTS.md:42`（运行前提行）：不改就是机制文档说谎；且这两行正是 `check_backend_premise` 的被比对声明（声明值须仍为 `herdr`）——Owner `PM`（Arch 已给结论，§三）。
9. `docs/README.md`「决策时间线」登记本 ADR（`adr-*.md` ↔ 时间线双向探针）——Owner `arch-designer`（已随本报告完成）。
10. 发版说明 `docs/T612-auto-backend/release-notes-v0.41.0.md`：写清「优先级 + 逃生行 + app 由 TUI 启动的已知限制」——Owner `PM`。

可延后（记为观察项）：`status --json` 是否加 `backend`/`backend_source` 字段（会动 `schema:1` 契约，orch 消费面；建议本批不动）；`check` 是否给「纯 TUI 自判」也显示来源（会破坏 AC2 的逐字一致，建议只在**共存态**加一行诊断）。

## 三、PRD 同步复核（对照 `606e136`）

已达成（无需再改）：TL;DR · §二 目标指标第 3 条 · §五 BR2（只认 `HERDR_ENV=1` + `HC_*` 在场、不 stat、`HERDR_SESSION` 不作判据）· BR3（具名常量）· BR4（TUI 优先、不拒绝执行、`exit 2` 只留 T603）· BR9（来源变量不 export）· §七 AC4（共存判 TUI + 被忽略一族可见）· AC5（socket 不在场判 app、不 stat）· AC11（来源变量未 export）。

**残留 6 处口径互斥（必须先改，否则 RD 实现无解）**：

1. §三 范围第 1 条仍写「`term_backend()` 的冲突分支扩为『证据冲突』（不再只认显式 app ∧ `HERDR_ENV=1`）」——与 BR4「`exit 2` 只保留既有语义」直接相反。应改为：`term_backend()` 的 T603 守卫**不变**；新增的只有常量区自判 + `check` 来源行。
2. §四 场景 D 仍写「证据冲突 → 一行提示 + `exit 2`」——与 AC4 相反。应改为「app 终端里开 TUI pane ⇒ 判 TUI；`check` 显示被忽略的 app 证据 + 逃生行」。
3. §六 零额外开销仍写「（+ 一次 `[ -S ]`）」——与 BR2/AC5「不 stat」相反。删该括号。
4. §六 可诊断仍写「冲突时一行说清两族证据」——现在不存在冲突态；应改为「并存时 `check` 一行说清『判据 + 被忽略的一族』」。
5. §七 AC8 仍写「证据读取异常 ⇒ 按无证据回落 TUI 继续执行」——与 AC5（socket 不可用仍判 app）**正面冲突**。应改为「判据恒 `rc=0`、零 stderr、零 fork；证据不可读 ⇒ 视同该键不在场；失败面一律归前提闸门的既有 `exit 3`」。
6. §七「判据实现约束」第 3 条仍写「AC4 必须断言 stderr 行数 = 1 + `rc=2` + 无终端被创建」——那是旧 AC4 的口径。应改挂到「显式 `app` ∧ `HERDR_ENV=1`（T603）」这条用例上，并给 AC4 新口径（判 TUI + `rc=0` + 诊断行 + 与今日输出逐字一致）。

**建议补的 AC（可复用编号 AC12–AC16）**：① TUI-in-app 共存态回归护栏（判 TUI、`rc=0`、输出逐字一致）；② app 由 TUI 启动 ⇒ 判 TUI + `check` 证据诊断（不谎报）；③ 检测区间零 fork 静态断言；④ `check_backend_premise` 仍解析到 `herdr`（不得出现「端前提声明比对跳过」）；⑤ default-value 探针块在「两族 env 全清」下运行（否则套件在 app 终端里必红）。

## 四、风险清单（影响 + 应对）

- R1 继承泄漏（两向）：可能判错介质 ⇒ 往错 core 放终端。应对：TUI 优先（= 今日结果）、`check` 显示两族证据、文档写「app 从桌面启动」、逃生行；**不**用 fail loud 换取「环境干净」。
- R2 app 由 TUI pane 启动：未设时静默落 TUI（今日同）。应对：同上 + 发布说明点名该限制；显式 `app` 仍 fail loud（不变）。
- R3 `HERDR_SESSION` 不可靠：若误作证据，default 会话自判会失效。应对：判据不用它（本报告 §二.1）。
- R4 上游改注入面（第三族 / 撤 `HERDR_ENV`）：判据整体失准。应对：静态断言 + 真机形态用例 + 版本探针；新族另立 Issue（PRD §九 已锁）。
- R5 测试 host 依赖：套件在 app 终端里跑会红。应对：探针两族全清（清单 §二.5 第 4 项）。
- R6 变异自证失效：改行后 `sed` 不匹配 ⇒ 假绿。应对：变异锚点改到具名常量（清单 §二.5 第 3 项）。

## 五、技术取舍（对照过的模式与不采纳理由）

见 ADR §对照过的备选模式：维持现状（不采纳：用户拒绝 shell 介入）· 自判 + 共存即 fail loud（不采纳：泄漏实测 + `[ -S ]` 零判别力 + 回归）· **自判 + TUI 优先 + 可用性归闸门（采纳）** · fork 级自证（不采纳：违背零开销/BR2）· 懒解析（不采纳：读点太多、与唯一赋值点契约冲突）。

## 六、需 PM 拍板 / 行动

- **D1（已决）**：共存不 fail loud、TUI 优先 —— 已随 `606e136` 入 BR4/AC4，闭环。若后续反悔，必须同步改 `tests/t4/cases/27::t27_form`（两套判据不许相反）。
- **D2（已决）**：AC5 翻转（socket 存活不进判据）—— 已入 PRD。
- **D3（待办）**：§三 残留 6 处口径互斥（含 AC5 与 AC8 的正面冲突）—— 不改就派单 = 让 RD 在两个相反条款里选。
- **D4（待办）**：`status --json` 是否加后端来源字段（Arch 建议本批不动，动 `schema:1` 要另立）。
- **D5（待办）**：`.agents/common/intercom-protocol.md:35` 与 `AGENTS.md:42` 的运行前提行由 PM 改（Arch 不改机制文本）；改后 `check_backend_premise` 的声明值须仍为 `herdr`。

## 七、给 rd-infra 的实施护栏（不进 ADR）

- 检测函数：定义在常量区之上、恒 `rc=0`、零 fork/零 stderr/零 `die`；区间静态闸（函数体内 `command |hc |herdr ` 命中 = 0）。
- 证据来源：赋值前快照 + 纯重算函数；四组合（无证据 / 仅 `HERDR_ENV` / 仅 `HC_*` / 并存）各断言「形态 + 证据名」一致。
- 渲染：`term.sh` 提供单点渲染函数，`check` 摘要与详报都调它；**纯 TUI 输出逐字不变**，只在共存态加一行诊断。
- 静态闸：`grep -cE '^NAO_TERMINAL='` == 1（判据不改）；默认字面量只在 `_TERM_DEFAULT_FORM` 一处；`check.sh` 解析点改指该常量并加「赋值行引用常量」断言。
- 用例：AC4 改为「共存 ⇒ TUI + 一行诊断 + 零 exit 2」；新增「TUI-in-app 回归护栏」与「app 由 TUI 启动」两条；冲突态（显式 app）仍断言 stderr 恰 1 行 + `rc=2` + `hc ls` 前后一致。

## 八、签字与检查清单

- **技术签字**：§五 NFR（零开销/零噪音/确定性/可诊断/幂等）可行；AC1–AC3、AC6、AC7、AC9–AC11 可行；AC4 / AC5 已按本报告改写，**AC8 与「判据实现约束」第 3 条仍须改**（§三 残留 5、6）。
- 检查清单（13 项）未过项：无（不适用的「架构图」「性能指标可量化」已在 §五/§七 以判据与静态闸替代并写明理由）。
- **本批需要 ADR**：`docs/T612-auto-backend/adr-auto-backend-detection.md`（状态：已接受（待落地））。
- **交付物状态**：本报告 = `docs/T612-auto-backend/arch-review.md`（未跟踪，随批次 PR 提交）；ADR 与 `docs/README.md` 决策时间线行已随 `606e136` 入库。

## 九、PM 裁定（2026-12-01 · 托管模式，PM 自主决策并记录）

- **D1 采纳**：共存不 fail loud、**TUI 优先**。理由采纳 arch 实测（两向继承 + `[ -S ]` 零判别力 + 与 `tests/t4/cases/27::t27_form` 口径一致）；「app 终端里开 TUI pane」保持今日结果，零回归。PRD BR2/BR4/AC4 已按此改写。
- **D2 采纳**：socket 存活**不进判据**，AC5 翻转为「仍判 app，由前提闸门 `exit 3` 指路」。理由：回落 TUI 会给「去 herdr pane 重试」的错误指路。
- **D3 采纳建议**：`status --json` 本批**不动**（`schema:1` 契约 + orch 消费面），记入 PRD §九 观察项。
- **D4 调整归属**：`intercom-protocol.md` / `AGENTS.md` 运行前提行改由 **rd-infra 按 PM 给定文案**同批改（PM 不自改机制文本，保审计独立性）；声明值仍须为 `herdr`。
- **附加**：arch §二.5 的 7 项必做已并入 PRD §三「连带同步清单」，同一 PR 内落；AC12–AC16 已写入 PRD §七。
