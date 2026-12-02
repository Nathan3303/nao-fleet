# PRD · 批次：后端形态自判（T612）+ 入口探针误报修正（T611）+ 开工卡角色链（T610）

- 任务：**T612**（主线；本批含 **T611** / **T610** 两个附带项）· Issue [#316](https://github.com/Nathan3303/nao-fleet/issues/316) · 分支 `feat/316-auto-backend`
- 类型：机制行为变更（后端形态判定）+ 探针判据修正 + 交付物模板
- 成熟度：**命中 3 条**（用户已给结论「要命令自行判断、不要 `.bashrc` 介入」· 证据已实测 · 三子项范围已逐条明确）⇒ 免 grill

## TL;DR

在 herdr desktop app 的终端里，用户每次都得先 `export NAO_TERMINAL=app` 才能 `ensure`；不设就按 TUI 走，且**没有自判**（`term.sh` 明写「不做形态自判（自判另立项）」，T603/#301 当时推迟）。本单让命令自己看证据决定形态：显式值永远优先，未设时 `HERDR_ENV=1` ⇒ TUI、否则 `HC_*` 任一在场 ⇒ app、无证据 ⇒ TUI；两族并存按优先级取值并在 `check` 显示被忽略的一族（不拒绝执行，见 ADR）。附带修掉入口探针的两处误报，并把开工卡「角色链」升级成带职责的二级列表。

## 一、问题证据

- **实测①（摩擦源）**：本机 app 终端里 `HC_TERMINAL_SOCKET=/run/user/1000/herdr-core/default.sock`、`hc` 在 PATH；但 `term.sh:18` 是 `NAO_TERMINAL="${NAO_TERMINAL:-herdr}"` —— 未设即 TUI，不读任何证据。
- **实测②（判据已存在但未接入）**：`term-app.sh:64` 已有 `_term_app_context() { [[ -n "${HC_SCOPE:-}${HC_TERMINAL_ID:-}${HC_TERMINAL_SOCKET:-}" ]] }`，注释直接写着痛点「用户实机就是『在 app 终端里跑 check，但 `NAO_TERMINAL` 未设』（#175 事实 3）」——它今天只触发 `check` 的端前提体检，**没接进后端选择**。
- **实测③（设计上有意不做）**：`term.sh` 契约注释：「这是**单点矛盾守卫**，不做任何形态自判（自判另立项）」⇒ 本单就是兑现那个「另立项」，需要显式确认取舍（猜错 = 往错 core 放终端）。
- **实测④（探针误报，金丝雀暴露）**：`nao-todo` 迁到 v0.40.0 后 `check` 长期打「活文档残留旧路径：2 个文件」——实为 ①`docs/archive/` 历史归档（排除名单漏 `archive`）②`AGENTS.md` 里「旧的 `.agents/scripts/nao-fleet.sh` 已移除」这类**迁移说明句**（探针按文件命中，不分命令与叙述）。
- **5 Whys**：为何每天要手设？⇒ 未设即 TUI ⇒ 为何不推断？⇒ 怕猜错 core ⇒ 为何怕？⇒ 早期只有「TUI 是唯一后端」，形态切换靠显式开关最安全 ⇒ 现在为何可以推断？⇒ 两种形态的**证据互斥且都可观测**（`HERDR_ENV` vs `HC_*`），且已有矛盾守卫兜底 ⇒ **根因：早期为安全而推迟的自判，现在有足够证据与守卫可以安全兑现。**

## 优先级（战略筛子 + RICE）

- **战略筛子 · 日常可用性**：这是每用户每天第一条命令的摩擦；且排障面（`check` 显示自判来源）决定「猜错时能否自证」。
- **RICE**：Reach 4（app 形态用户 + 首次使用者）· Impact 3（去掉一步手工 + 消除静默错形态）· Confidence 0.85（证据实测，但 TUI 侧是否也带 `HC_*` 需 arch 复核）· Effort 2 ⇒ **≈ 5.1**。
- **MoSCoW**：自判 + 显式优先 + 共存不罢工（TUI 优先）+ `check` 显示来源 = Must；T611 / T610 = Should（顺手，不阻塞）。

## 二、目标指标

- app 终端里**零手工设置**即可 `check` / `ensure`：`check` 的「生效后端」行显示 `NAO_TERMINAL=app（自判：<证据名>）`。
- TUI 里行为**完全不变**（默认 TUI，无输出差异），显式 `NAO_TERMINAL=herdr|app` 永远优先。
- **两族并存不拒绝执行**（arch 实测两向继承都存在，`[ -S ]` 零判别力）：按 TUI 优先取值，`check` 显示被忽略的一族；`exit 2` 只保留既有语义（显式 `app` ∧ `HERDR_ENV=1`）。
- 「`NAO_TERMINAL` 唯一赋值点」不变量**保持**（`grep -cE '^NAO_TERMINAL='` 恰 1 处，静态 lint 不改判据）。
- T611 后：`nao-todo` 这类老仓迁移完毕即**零残留 warn**（`docs/archive/` 与迁移说明句不再计数）。
- T610 后：所有新开工卡的「角色链」字段带二级有序列表（每角色一句职责）。

## 三、范围 / 非范围

**范围内**

- T612：`fleet/lib/term.sh` 常驻区 + 新函数 `_term_detect_form`；`term_backend()` 冲突分支**保持只拦「显式值 vs 强证据」**（不扩到共存态）；`check` 的「生效后端」行加自判来源；README / `docs/INSTALL.md` / `nao-fleet.sh` 顶部 env 表同步。
- T611：`bin/shim/nao-fleet.sh` 的 `entry_probe` —— 排除 `archive`；命中判据由「裸路径」收紧为「命令形态」。
- T610：`checklists/deliverable-docs.md` §十二 与 `templates/task-docs/kickoff.md.example` 两处文本。
- **连带同步清单（arch-review §二.5 的 7 项必做，同一 PR 内落）**：`check.sh:85` 默认后端解析改指具名常量 + 「赋值行引用常量」断言 · `cases/06:788` 精确断言 · `cases/28:441` 变异锚点改到常量 · 默认值探针块**两族全清**（`cases/06`/`28`/`44`/`45`）· `fleet/functions.txt` total 与 `cases/06` 三处 260 断言 · 「生效后端」行由 `term.sh` 门面**单点渲染**（`nao-fleet.sh` 摘要 + `check.sh` 详报两处都调它）· `term-app.sh` / `status.sh` 里「unset 即逃逸」的指路文案改「显式 `NAO_TERMINAL=herdr`」+ 继承泄漏逃生行。
- 用例：四组合（无证据 / 仅 `HERDR_ENV` / 仅 `HC_*` / 两者并存）+ 显式值负控 + 探针两条负控 + 下文 AC12–AC16。

**非范围**

- 不改 `.bashrc` / shell 配置（用户明确拒绝）。
- 不改 `.pi/npm` 物化、不改命令行为与退出码语义（`0/1/2/3` 不变）。
- 不新增第三形态（`app` / `herdr` 二分不变）；不复活 tmux。
- 不改下游仓；不动归档文档；Windows 不真机验证。
- T611 不改变「入口形态」探针与其余 check 输出结构。

## 四、用户场景

- **A · app 日常**：开 app 终端 → `./.pi/nao-fleet.sh ensure qa` → 自动 app 形态，无需 export。
- **B · TUI 日常**：herdr TUI pane 里同样的命令 → 仍 TUI，行为与今天逐字一致。
- **C · 排障者**：形态看着不对 → `check` 显示「自判：HC_TERMINAL_SOCKET」，能一眼看出是谁判的、依据哪条证据。
- **D · 串台现场**：app 终端里又开了 TUI pane（两族证据并存）→ 未设时判 **TUI**（今日结果）、`check` 显示「另有 app 证据」与逃生行；只有**显式** `app` ∧ `HERDR_ENV=1` 才一行提示 + `exit 2`。

**关键路径**：开终端 → 跑命令 → `check` 看后端行 → `ensure` 拉角色。
**页面状态清单**：不适用（CLI，无 UI 呈现面）—— 显式声明。

## 五、业务规则

- **BR1 显式值优先**：`NAO_TERMINAL` 非空 ⇒ 完全按现值走（含 `herdr` / `app`），不做任何推断、不覆盖。
- **BR2 单一判据来源（只判「我是谁」）**：herdr 族只认 `HERDR_ENV=1`（官方文档实测 pane 注入该键；**`HERDR_SESSION` 在 default 会话不存在，不得依赖**）；app 族认 `HC_SCOPE` / `HC_TERMINAL_ID` / `HC_TERMINAL_SOCKET` **在场**（**不 stat socket**）。**不 fork、不读进程表、不读终端标题、不猜 socket 路径**；可用性（socket 活、`hc` 在 PATH、窗口在跑、protocol）一律留前提闸门 `exit 3`。
- **BR3 默认不变且单点**：无任何证据 ⇒ TUI；默认形态字面量收进**具名常量**，检测函数只引用不重述，`NAO_TERMINAL` 赋值点仍恰 1 处。
- **BR4 并存按优先级取值**：未设时两族并存 ⇒ **TUI 优先**（`HERDR_ENV=1` 胜），不拒绝执行；`check` 必须显示被忽略的一族证据。`exit 2` **只保留既有语义**：显式 `app` ∧ `HERDR_ENV=1`（T603/AC9 不变）。
- **BR5 可观测**：`check` 的「生效后端」行必须能分辨「显式设置的」与「自判的」，自判时给出证据名。
- **BR6 不变量保持**：`NAO_TERMINAL` 赋值点仍恰 1 处；默认值语义仍集中在常量区（检测函数不重述默认值字面量）。
- **BR7 不影响 `ensure` 注入的下一跳**：app 形态拉起的会话仍带 `export NAO_TERMINAL=app` 前缀，行为不变。
- **BR8 探针按「推荐用法」判**：T611 之后，入口残留只统计命令形态；叙述句与 `archive` 目录不计数。

- **BR9 来源可见但不外泄**：`term.sh`（被 source，同进程）把判定来源记到**普通变量**（不 `export`）：`explicit` / `auto:HERDR_ENV` / `auto:HC_*` / `default`，并存时附「忽略：<族>」；`check` 的「生效后端」行据此拼装。该变量**不是对外接口**（不进 env 表、不作跨进程契约）。

## 六、NFRs（业务视角）

- **零额外开销**：自判为纯 env 在场判断（**不 stat、不 fork**），不联网、不落盘。
- **零噪音**：TUI 与 app 的常规路径都不新增输出（自判来源只在 `check` 的后端行体现）。
- **确定性**：同一组 env 反复执行结果一致；自判不依赖 cwd / git。
- **可诊断**：共存时显示**被忽略的一族**证据；显式冲突时一行说清两族证据分别是什么。
- **幂等**：判据无副作用，连跑两次无差异。

## 七、AC（五覆盖）

### T612 主路径

- **AC1**：Given 未设 `NAO_TERMINAL` 且只在 app 终端（`HC_TERMINAL_SOCKET` 指向存在的 socket、无 `HERDR_ENV`），When `check`，Then 后端行显示 `NAO_TERMINAL=app（自判：HC_TERMINAL_SOCKET）` 且命令按 app 形态执行。
- **AC2**：Given 未设且只在 TUI（`HERDR_ENV=1`、无 `HC_*`），When 任一命令，Then 按 TUI 执行，且输出与当前版本**逐字一致**（无新增行）。
- **AC3**：Given 显式 `NAO_TERMINAL=app` 但只有 TUI 证据，When 任一命令，Then 按**显式值**执行（不被自判覆盖），说明「显式优先」成立。

### 异常

- **AC4**：Given 未设且两族证据并存（`HERDR_ENV=1` + `HC_*`），When 任一命令，Then 按 **TUI** 执行（不 `exit 2`），且 `check` 显示「自判：HERDR_ENV（忽略：HC_*）」类信息（被忽略的一族必须可见）。
- **AC5**：Given `HC_TERMINAL_SOCKET` 指向不存在的文件，When 形态未设且无 `HERDR_ENV`，Then 仍判 **app**（判据只认在场、不 stat），随后由前提闸门按 `exit 3` 给一行指路 —— 不得在自判阶段发难、不得尝试连接。

### 边界

- **AC6**：Given 无任何证据（无 `HERDR_ENV`/`HERDR_SESSION`，无 `HC_*`），When 任一命令，Then TUI（默认），与今日行为逐字一致。
- **AC7**：Given `NAO_TERMINAL` 被显式设为**空串**（`NAO_TERMINAL= `），When 任一命令，Then 视同未设、走自判（不得因空串报非法值退出）。

### 负向闭环

- **AC8**：Given env 值怪异（如 `HC_TERMINAL_SOCKET` 为空串但 `HC_SCOPE` 在场、或 socket 路径不可用），When 形态未设跑任一命令，Then 检测函数**恒 `rc=0`、零 stderr、零 fork**（静态闸：函数体无 `command`/`hc`/`herdr` 调用），**按在场判定**取值（不因 socket 不可用而回落或报错）；可用性失败面一律归前提闸门的既有 `rc=3`。

### 设计一致性

- **AC9**（T611）：Given 仓内 `docs/archive/` 有历史文件含旧路径、`AGENTS.md` 有「旧的 … 已移除」叙述句，When `check`，Then **不出现**「活文档残留旧路径」；把命令形态（`bash .agents/scripts/nao-fleet.sh …`）写进 `README.md` 时**必须**出现该 warn（双向证据）。
- **AC10**（T610）：`deliverable-docs.md` 与 `kickoff.md.example` 均写明「角色链字段须带二级有序列表（每角色一句职责）」并给三段式示例；「角色链」定义句只在 `deliverable-docs.md` 一处（模板仅引用）。
- **AC11**：`check` rc=0、`roles=7`、`files=` 如实；`grep -cE '^NAO_TERMINAL='` == 1；默认字面量只在具名常量一处；来源变量**未被 export**。
- **AC12（回归护栏，两款分开断言）**：① Given **纯 TUI**（仅 `HERDR_ENV=1`、无 `HC_*`），When 未设跑 `check`，Then 判 TUI、rc=0，且**输出与上一版逐字一致**（零新增行）；② Given app 终端里开 TUI pane（两族并存），When 未设，Then 判 **TUI**、rc=0，并按 AC4 追加**恰一行**「另有 app 证据 + 逃生行」诊断（不要求逐字一致）。
- **AC13**：Given app 由 TUI pane 启动（app 终端同时带 `HERDR_ENV=1` 与 `HC_*`），When 未设跑 `check`，Then 判 **TUI** 并在 `check` 给一行「另有 app 证据 + 显式逃生行」诊断；显式 `app` 仍 `exit 2`（T603 不变）。
- **AC14**：`check_backend_premise` 仍能解析到默认 `herdr`（改指具名常量后，不得退化成「端前提声明比对跳过」）。
- **AC15**：默认值探针块（`cases/06`/`28`/`44`/`45`）在**两族 env 全清**下运行；`fleet/functions.txt` total 与 `cases/06` 三处硬编码随新增函数同步。
- **AC16**：`term_app.sh` / `status.sh` 中「不想用 app 就 unset `NAO_TERMINAL`」类文案全部改为「显式 `NAO_TERMINAL=herdr`」，并补「app 由 TUI 启动」的逃生行；不得留任何「unset 即逃逸」的错误指路。

### 判据实现约束（防作弊）

- AC1/AC2/AC3 必须用 env 组合**实测四种形态**，不得只跑「app 生效」一例。
- 「唯一赋值点」不变量必须实跑静态 lint（`grep -cE '^NAO_TERMINAL='`），不得以注释声明代替。
- 冲突态（**显式** `app` ∧ `HERDR_ENV=1`）必须断言 stderr 恰 1 行 + `rc=2` + `hc ls` 前后一致；共存态（未设 + 两族并存）必须断言 **`rc=0` + 一行证据诊断**（两者不得混为一谈）。
- AC7 必须给**双向**（误报消除 + 真残留仍报）两组证据。
- 由 QA 自造 env 组合，不得复用 RD 的夹具。

## 八、上线闭环

- **版本** `0.41.0`（MINOR：新增自判能力，行为向后兼容 —— TUI 默认不变）。
- **顺序**：PRD → 开工卡 → arch 评审（ADR 级取舍）→ rd-infra → QA → PM 验收 → RD squash 合并 → tag `v0.41.0` → Release → 用户 `npm publish` → PM 核验 integrity。
- **下游**：四仓仍未迁移（用户 2026-12-01 明确「其他仓不动」）；本版对已迁移的 `nao-todo` 无额外动作。
- **回滚**：`git revert` 合并提交即可（纯判定逻辑，无数据迁移、无落盘格式变化）；显式 `NAO_TERMINAL` 路径始终可用作逃生阀。

## 九、变更治理

- 合并后 `docs/INSTALL.md`「desktop app 后端」一节改写为「通常不需要手工设置」+ 自判表 + 冲突处置。
- `term.sh` 契约注释里「不做形态自判（自判另立项）」改为已兑现并注明判据来源（避免注释变成谎话）。
- 若后续发现第三种证据族，须另立 Issue（本单只锁 herdr / app 两族）。
- **观察项（本批不做）**：`status --json` 增 `backend_source` 字段会动 `schema:1` 契约（orch 消费面）⇒ 记入观察，不动。
- **D4 归属**：`.agents/common/intercom-protocol.md` 与 `AGENTS.md` 运行前提行由 **rd-infra 按 PM 给定文案**同批改写（PM 不自行改机制文本），文案须保持声明值仍为 `herdr`（`check_backend_premise` 比对源）。
