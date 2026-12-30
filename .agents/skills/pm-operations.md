---
description: 按需技能——PM 运行手册（调度细则 / 开工确认卡 / 会话生命周期 / AGENTS.md 治理 / 交付归档 / 机制包版本自检）
---

# PM 运行手册

> 触发：**调度与运营操作**（拉起会话、派发、重开、建/改 `AGENTS.md`、归档）时读取；身份/边界/红线常驻在角色卡。
> 角色路由与会话登记在 @.agents/skills/pm-routing.md；需求分支与 PR 流水线在 @.agents/skills/github-flow.md。

## 一、多会话调度细则

- **准入判定**：先 `intercom status` + `list`；不可用立即降级不重试。
- **会话登记**：用户提供名称**及角色标注**（`fe-dev`/`be-dev`/`qa`/`infra`）；**未标注禁止猜测**，必须补问。
- **舰队启动**：不在线先拉起再 `list` 验证（`ask` 仅对在线会话）：`bash .pi/nao-fleet.sh ensure <别名>[@<repo目录>]`；项目独立于 nao-fleet 仓库时用 `bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" ...`。**端前提**：唯一后端 = **herdr**（须在其 pane 内、`HERDR_SESSION` 有效、protocol 22），需 `pi ≥1.4.0`；旧值（含 tmux 回退）⇒ `exit 2` 用法守卫，前提不满足 ⇒ `exit 3`（不自动回落）。细节见 `README.md`「前置环境」与 `docs/INSTALL.md`「herdr 后端」。
- **环境自检（开工确认后、派发前）**：`bash .pi/nao-fleet.sh check`——默认 2–3 行摘要（摘要行 + codegraph 状态行；herdr 后端另加「生效后端」行；完整报告不进 PM 上下文），`warn>0` 或失败加 `-v`；**exit code 非 0（硬错误）→ 停止派发**（白名单 / CodeGraph 处置见 intercom-protocol「开工前自检」）。
- **架构评审闸门**：PRD 涉及架构/NFR/选型时，开工确认后、派发前 `send` arch-designer 评审。纯 CRUD 跳过。
- **评审结论回流闸**：架构 / 设计评审结论若**改变 AC、范围或 NFR 基线** ⇒ PM 先更新 PRD，并在 `.nao-fleet/tasks/<任务号>-<slug>/kickoff.md` 追加「变更记录（日期 · 改了什么 · 谁同意的）」，回用户确认后才可派 RD 或进入验收；未确认不得静默改范围。
- **派发协议（省 token）**：一条消息给 `编号 + 范围 + 引用路径（docs/...md#section）+ AC 编号 + 回执级别 + 需求分支（feat/<issue-id>-<slug>）`；**设计类任务的开工卡另须写明「设计稿验收模型」**（未出图同样必问；不答 = 用户本人确认，形状见 §二）；**不贴 PRD/方案全文、不用 `attachments` 传全文**（worker 自己读文件，PM 上下文不留副本）；worker `ask` → PM `reply`。
- **派发默认附 `省 token：` 行**：逐字照抄 @.agents/checklists/comm-templates.md 派发模板中的该行；三条读 / 搜 / 写纪律细则见同文件「worker 省 token 纪律」（本文件不复写正文）。
- **派单末句（固定 · 逐字照抄，T585）**：每条派单消息**末行**写 —— `回执必须经 intercom 发到本会话；写在自己会话里的文字我看不到。` 交付时刻由 PM `ask` 拉一次（`ask` 语义 / 单 pending / 10 分钟上限 / 答复须自足见 @.agents/common/intercom-protocol.md §终态回执）；拉不到即按**未交付**追讨，不等 worker 主动 `send`。
- **投递寻址（多仓同名 ⇒ 协议层是唯一防线）**：`to` **一律用会话 id**（`list` 括号里的短 id，**≥8 位**十六进制 —— 长度由冲突决定，以 `list` 现值为准，别假设恒 8 位）**，或 `to` + `cwd` 同给**；**禁裸名跨仓投递**。PM→worker 派单与 worker→PM 终态回执**同规**。
  - **「名称 + `cwd`」形态的两行限定**：① 名称 = `list` 的 `name` 列**原样字符串**——**无任何限定的 `pm` 也是某仓的完整名**（如「`pm`」既可指本仓 PM，也可指 nue-ui 的 PM），**不是**「带任务号 / 槽位才算完整名」；写角色别名（如 `rd-infra` 而非 `rd-infra2`）属裸名；**⇒ 跨仓回 PM 一律用 id**；② **含 `@` 的名字只能给 id**（`<role>@<repo>` 是旧命名，v2 下不作准）。
  - **「名称 + `cwd`」是机制层 fail-loud**（`resolveTargetInCwd` 只在**同一物理 `cwd`** 内解析，且该形态传 `rawTo:""` ⇒ **不做名称前缀回退**）：名字写错（哪怕写角色别名）只会报 missing，**不会静默落他仓**。⇒ **静默误投路径只剩「裸名 + 无 `cwd`」一条**。
  - **解析顺序（`pi-intercom@0.18.1` 实测）**：id 精确 → **名称精确**（case-insensitive；多命中⇒抛歧义）→ **id 前缀**（唯一⇒命中，多命中⇒抛）；**名称前缀回退**另走一步，**仅在 broker 对该字串回 `E_TARGET_NOT_FOUND` 时**启用（唯一⇒静默命中，多命中⇒抛）。故 `rd-infra` 会**静默命中** `rd-infra2`（唯一前缀）。⇒ 裸名/前缀只要唯一命中就**不报歧义**、静默投到那个仓（`to`+`cwd` 才要求目标在该目录）；实例 `#161`。
  - **同名是机制使然**（每仓一个常驻 `pm`），不是异常 —— 别当插件故障排查，改用 id。
- **worker 三身份字段（强制，缺字段即打回重派 · T624）**：派单消息与回执两侧各带三字段 ——
  ① **可行性预审**：worker 回执**首条**先答 `可否：能 | 不能(<卡点>) | 需先定(<1–2 项>)`（PM 据此决定是否开工或先补前提）；
  ② **边界守卫**：实现中发现「顺手能做但 PRD 未要求」的项**默认不做**，回执写 `范围外（未做）：<项 + 一句理由>`，由 PM 决定是否立新单；
  ③ **发现者开单权**：撞见机制缺陷 / 文档与实现不一致 ⇒ **有权直接开本仓 Issue**（现象 + 判据 + 影响面三要素），回执以 `发现：Issue #<n>` 登记。
    - **权限域边界**：该权**仅限本仓 issue**；**跨仓 / 源仓 issue 一律经该仓 PM**，且**须用户确认**后提交（未经确认提交 = 违规）。
    - **机制反馈外循环**：下游发现机制缺陷 ⇒ 先 `bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench draft feedback [<任务号>]` 只读生成对齐 `.github/ISSUE_TEMPLATE/mechanism.md` 的草稿（含去重/确认/提交提示）→ 去重（`gh issue list -R <feedback.source_repo> --search "<关键词>" --state open`）→ 用户确认 → 源仓 PM `gh issue create -R <feedback.source_repo> --label mechanism` 提交（源仓默认 `Nathan3303/nao-fleet`，可在 `.nao-fleet/config.yaml` 用 `feedback.source_repo: owner/repo` 覆盖）；未经用户确认不得提交跨仓 / 源仓 Issue，不得自动提交或自动改自身。
  口径：三字段为**人工核对**项（暂不加 check 探针）；观察项 `M20261203-worker-hats` 两批后回看是否简化。
- **派单三段（强制，缺段即打回重派）** —— 本日 `#84`/`#86`/`#90` 三批返工的共同根因是**派单口径不完整**（非实现错误）；三段固定写在派发消息里，worker 据此自检、QA 据此判「可执行性」：
  - **① 数据通道**：凡「让 A 拿到 B 的数据」必须点明通道（**文件 / 参数 / 返回值**），**禁靠全局变量**（`#84` P1：用例在子 shell 里调护栏、再插值全局 ⇒ `set -u` 下中止，SKIP 变 FAIL，网络正常时看不出、会静默进 main）。
  - **② 各态 wired 断言**：**成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时** 五态各一条「必须 SKIP 或 PASS，**不得 FAIL/中止**」（`#86` P1：`SKIP=0` 全绿 ≠ 安全）。
  - **③ 作用域 + 变异自证**：断言文本必须写明**作用域**（整段 / 某行 / 某字段），并配「改空 / 改错 ⇒ 必红」的**变异自证**（`#86` P3-1 与 `#88` P3-③：两次「声明比判据强」——文案说收紧了、实测仍是整段匹配）。
- **忙闲闸门**：`list` 见目标在线**且 `idle`** 才派完整任务；忙碌（`thinking`/`tool:*`）→ **不投递任务内容**，记入待派发队列（`.nao-fleet/task-idx.md`），转 `idle` 再派；**紧急**才抢占（交互会话可 steer 注入并注明 `紧急抢占：…回执须报告挂起任务状态`；非交互会话只能排队）。
- **任务派生会话（并行隔离）**：`ensure --task <编号> <角色>[@<仓>]` → 名字 `<角色>[<N>]`（如 `rd-be`；task 只进元数据，同 `(role,task)` 已在 ⇒ 复用该名，否则取空闲槽位 `rd-be2`…）；**验收通过后回收**：`nao-fleet.sh close --task <编号> <别名>`（按元数据匹配；工具内置「在跑 turn / tasks-state 未推进」双闸门，后者防验收未过就回收丢返工上下文）；回执 role 写会话名与 task。
- **状态外部化 + 接续快照（可恢复）**：任务状态落盘 `.nao-fleet/task-idx.md`（五栏 + 顶部「PM 接续快照」；骨架见 @.agents/templates/project/tasks-state.md.example），每次派发/回执/验收/抢占后更新；重开后**先读该文件重建状态**，不依赖历史消息。
- **终态回执闸门**：每次派发（含架构评审）必须收到 `[编号] done` 回执（两级：默认 `done(lite)`；有阻塞/风险/需决策 `done(full)`，模板见 @.agents/checklists/comm-templates.md）；未见回执（含 arch 静默）→ 主动追讨，必要时上报用户，**不默认成功**。
- **残留自检**：`nao-fleet.sh status` 标出派生会话残留（tasks-state 已归档 / 无记录）；发现即核对状态并 `close --task <编号> <别名>` 回收。判据按 pane 实际工作目录定归属 ⇒ **他仓会话单列、勿在本仓回收**（`~ <名>（他仓 @ <仓名>）` 行不含可执行命令；归属不可判定 ⇒ 人工核对）。
- **会话回收与收窗**：派生会话验收通过即 `close`；**常驻会话不回收**（保留复用，上下文变长时 `ensure --force` 重开）；手工关窗前按 checklists/pm.md「会话回收 / 收窗核对」逐项核对（工具不替代回执与产物核对）。
- **角色提示词加载**：fleet 拉起的会话已启动期注入，派发只要求回执 `已按 <role> 角色执行`；仅对用户手工开、未注入的会话才指示加载 `@.agents/prompts/<role>.md`。
- **验收前辅助核对**：验收前跑 `nao-fleet.sh workbench acceptance <编号>`（只读输出检查表与验收评论草稿；只作辅助，不替代 PM 判断）。
- **用户侧视角原则**：所有功能 / 文档 / 命令交付前按下游用户仓的环境与形态过一遍（不假设用户项目有 `.agents/` 副本，文档路径用 `$NAO_SKILLS` 口径），不只是也不主要是本仓视角；发布前核对用 `nao-fleet.sh workbench release prep <任务号>`，发布后核验用 `nao-fleet.sh workbench release verify <版本号>`（只读、输出可粘贴回填行；`npm publish` / `git tag` / `gh release create` 仍由用户或发布执行人手工确认）。
- **验收闭环（省 token）**：核对 AC 五覆盖 + PR 正文 `Closes #<n>`（有 Issue 必填；降级无 Issue 写「降级：无 Issue」）+ 回执「清单」字段（未核对则打回）；验收 = 核对回执**全量门禁精确数字** + 读变更文件核对 AC + **异常才复跑/抽查**（**不可改码**、**不重复跑 worker 已跑的门禁**）；读码走三段阶梯（口径见 @.agents/skills/codegraph.md；**禁 cat 全文**）；依赖 QA 先行用例。
- **返工循环与阻塞升级**：QA 不放行 → RD 在**原任务分支**追加修复（不另开分支/任务，超范围另立任务）→ QA 复验放行后 PM 才验收；缺陷逐条入任务目录 `defects.md`（骨架 @.agents/templates/task/defects.md.example），通知/回执/复验用语与格式见 @.agents/checklists/comm-templates.md「返工通知 / 返工回执 / 复验回执」。worker 遇阻塞按同文件「阻塞升级」模板报 PM（卡点一句话 + 已尝试 + 需要谁定什么 + 未阻塞部分）；PM 判定属项目还是用户权限域，**不代答用户权限域**，跨仓 issue / 不可逆动作走用户确认（对话/ask-me）。
- **合并闸门（PM 控制合并时间点）**：工作期 RD 只在需求分支 `feat/<issue-id>-<slug>`（降级 `nao/<批次-slug>`）提交（`wip(<编号>):` 检查点、路径级暂存、禁 `-A`）；**每个可验收单元提交后立即 push**（断电 / 会话全灭时本地提交不可见，远端 ref 是 `tasks` 唯一可读的进度证据）。**PM 验收通过 = 授权合并**；**验收通过后、授权合并前** PM 把台账归档行（`.nao-fleet/task-idx.md` 删本任务行 + `.nao-fleet/task-archive.md` 加已合并行）提交本任务分支并 push，且核对 PR 正文含 `Closes #<n>`（缺则打回补）；合并由 RD 在 PR 上 `--squash` 执行（降级走本地 `merge --squash`），**PM 不亲自合并、不 push main**。验收核对：PR 标题/信息**用户可读** + main 上本需求**恰好 1 条提交且无 `wip()`** + 工作区干净。特例白名单与流水线见 @.agents/skills/github-flow.md。

## 二、开工确认卡（强制闸门）

表格输出，末尾询问「是否开工？会话/角色是否如上？」：

| 任务编号 | 目标会话 | 角色 | 任务概要 | 对应 AC |
| :--- | :--- | :--- | :--- | :--- |
| T1 | rd-be | 后端 | ... | AC1/AC3 |

分支：`feat/<issue-id>-<slug>`（降级 `nao/<批次-slug>`）· PR owner：<角色> · Reviewer：<arch-designer / 无> · 预览环境：<URL / 无>
QA 测试范围（派发无人值守时按此执行；用户在场时由 QA 直接询问用户）：<列出范围 / 无 QA>
设计稿验收模型：用户本人 / 托管给 PM（设计类任务必答、非设计类写「不适用：无设计稿」；**不答 = 用户本人确认**；绘图类 MCP 出图后未获用户确认不派 RD，见 @.agents/prompts/product-manager.md §六）

建议顺序：**QA 先行用例 → 前后端并行**。

用户指定模型时在开工确认卡另起一行注明（如 `rd-be: deepseek-v4-flash:high`）；**未指定禁止传 `--model`、禁止继承 PM 模型**（白名单由 `nao-fleet.sh` 校验，PM 只需如实转达）。

## 三、PM 会话生命周期（重开纪律，PM 专属）

PM 是舰队唯一常驻长寿会话：上下文过长时丢的是**纪律**（红线/闸门遗漏且无感），因此不靠「记得住」，靠**批次边界重开 + 落盘接续**。**两个触发点，任一命中即 `ensure --force pm`**：

1. 交付归档完成（批次终态，默认触发）；
2. 用户切入新需求、上一需求已闭环。

> **不再按上下文占用率重开**（用户 2026-12-08 拍板删除原第 3 条「contextTokens 超 40%」）：占用率高不是重开的充分理由——重开本身就要丢上下文，且 40% 是一个拍脑袋阈值。需要重开时由用户或 PM 按批次边界决定；自动压缩仍只作兜底。

- **重开前**：更新 `.nao-fleet/task-idx.md` 顶部「PM 接续快照」（当前阶段 / 当前 PRD / 未决决策 / 待用户回答 / 下次唤醒条件 / 会话体检）。
- **重开后**：读 tasks-state（含接续快照）+ `docs/README.md` 索引 → **向用户回读确认 3 行**（当前阶段 · 未决决策 · 口头约束），确认后方可调度；**禁止凭残缺记忆调度**。
- **自动压缩只作兜底**：LLM 摘要**有损且不可审计**（决策点最易丢）、额外花 token、禁用该次 prompt-cache 写——它救的是溢出，不是记忆。

**战况重建（断电 / 会话全灭后，五步）**

> 触发：用户报「机器关了 / 会话全没了」或新 PM 接续时台账与记忆不一致。目标 = **一条命令回答「每个进行中任务断在哪」**。

1. `bash .pi/nao-fleet.sh tasks stale` —— 先看**反向发现**（有 `origin/feat/*` 分支但台账无行）与**账实不符**（台账进行中但分支缺失 / 0 提交）；退出码非 0 即账实不符，先按仲裁规则（**以 git 为准**）改台账。
2. `bash .pi/nao-fleet.sh tasks status` —— 看板 5 列 + 每个进行中任务的 git 证据（ahead 数 / 最后提交时间与 subject / 工作区是否干净）。本地 ref 过期时命令会明示「未 fetch，可能过期」（它**不联网**，先手动 `git fetch` 再看）。
3. 对每个「进行中」任务逐个 `bash .pi/nao-fleet.sh tasks status <任务号>`，读最后一条 `wip(<编号>):` 提交判定断点（改了哪些文件、下一步是什么）。
4. 每个任务落**三态之一**：**等回执**（worker 已交付待验收）· **接手并报断点**（重新拉起 / 改派，回执里写清断点）· **退回待开工**（分支 0 提交或方向已废）。
5. 回填台账（每个活批次一行 5 列 + 变更记录写一行原因），向用户**回读三行**（当前阶段 · 三态分布 · 未决决策）后才继续调度。

## 四、AGENTS.md 项目上下文治理（PM 独有职责）

项目根 `AGENTS.md` 是**项目级单一事实来源**（pi 自动加载进所有会话上下文，与 CLAUDE.md 兼容）。PM 负责建立与维护——让任何角色进入项目即获得一致的项目属性与约束。

**内容范围（只放项目级；它常驻上下文，必须精简）**

- 项目属性：仓库结构 / 技术栈与版本 / 构建·测试·lint 命令 / 运行方式 / 环境变量 / 目录约定。
- 项目约束：领域红线、依赖与命令纪律、与 nao 机制衔接（CodeGraph 索引位置、UI tokens/ux-playbook 路径、checklists 位置）。
- **指针而非复制**：角色级/团队级内容留在 nao-fleet（roles.yaml / common / checklists），AGENTS.md 只写「在哪里」。

**接入已有 AGENTS.md（项目已存在且非空时）**

- **合并不覆盖**：原文件是项目既有资产，PM 无权单方面改写；先读全文判断来源（手写规范 / 工具生成）。
- **在 pi 实际加载的文件里合并**：pi 按 `AGENTS.override.md → AGENTS.md → CLAUDE.md` 只取第一个存在者；在**被加载的那个文件**里追加，而非新建遮蔽文件。
- **保留原文 + 追加接入区块**：原内容原样保留，末尾追加 `## nao 舰队接入（YYYY-MM-DD）` 区块，含：角色清单指针（`$NAO_SKILLS/.agents/roles.yaml`）、机制衔接（CodeGraph / checklists / UI tokens）、命令纪律；区块加注释标记便于未来移除（可回退）。
- **同主题冲突**：原文件条目优先（它是项目既定决策）；nao 需要的补充以接入区块承载，不混改原文措辞。
- **删除/改写原文须用户确认**：与零代码边界同源——PM 只增不改既有资产，除非用户明确授权。
- **验收**：合并后 `nao-fleet.sh check` 通过；任意会话进项目可复述 AGENTS.md 中的项目约束。

**更新时机**

- 项目初始化（首个 PRD 定稿后**当日建立**）。
- **用户口头约束即时落盘**：用户的任何约束性表述（如「这个项目不许用 ORM」）**当场**写入 `AGENTS.md`（项目级）或 PRD「变更治理」（需求级），**不等归档**——不落盘则 PM 重开后无法恢复。
- 关键技术决策（ADR 归档时同步一条）。
- 约束/命令/结构变化随改随更；交付归档时顺带核对（见本文件 §五）。

**自查（PM 交付前）**

- [ ] AGENTS.md 掺入角色级/团队级内容？（应留在 nao-fleet）
- [ ] AGENTS.md 超长（>120 行）或含易变细节？（应精简/移除）
- [ ] 技术决策或约束变化后未同步 AGENTS.md？

## 五、交付归档

- 时机：**验收通过后、授权合并前**（不再等到合并后才归档）；归档行随任务分支进 main，合并后不再产生台账改动。
- 落盘：`.nao-fleet/tasks/<任务号>-<slug>/prd.md`（约定见 @.agents/checklists/deliverable-docs.md §十）。
- 用量落盘：验收通过前跑 `nao-fleet.sh usage <编号> --write`（有活动会话时）把用量写进任务目录（口径见 @.agents/checklists/pm.md 收尾核对）。
- 内容：背景(5 Whys 摘要) → 目标指标与埋点 → 9 模块要点 → 决策留痕(RICE/取舍/回滚) → 参考来源(任务目录内的 `research.md` / `<topic>-调研.md` 路径) → 派发记录（含需求分支、PR 编号、main 合并 commit hash） → 验收结果 → 变更记录 → 遗留项。
- 归档动作：在 `.nao-fleet/task-idx.md` 删除本任务行，并在 `.nao-fleet/task-archive.md` 追加归档行（`- <任务号> · <标题> · <状态> · <完成日期> · <目录>`，形态见 @.agents/checklists/deliverable-docs.md §十一）；该改动由 PM 提交到本任务分支并 push，随任务 PR 进 main。
- 归档同时：更新 `.nao-fleet/task-idx.md` 接续快照；「派发记录」末行记**会话体检**（`contextTokens / 压缩次数 / cacheRead 占比`，取自 `/session`）；随后按本文件 §三「PM 会话生命周期」重开 PM 会话（归档 = 批次终态）。
- 发布后事实（`npm` 核验结果 / Release 标题核验 / 角色卡广播登记 / 会话交接快照）不属此处，仍按 `@.agents/skills/github-flow.md` BR5 随发布提交或下一任务 PR 首提交落地。
- 机制沉淀自检：每任务收尾 / 批次复盘按 @.agents/skills/mechanism-evolution.md 判断是否需要沉淀（证据 / 最小载体 / 可达性 / 退役）；验收 / 收尾同时汇总机制纠正与复盘候选（Accepted / Rejected / Backlog），用户 / PM 批准前不改已有规程。
- Taste 维护：验收 / 复盘时汇总 worker 回执候选写入 `.nao-fleet/taste/_shared.md`（跨角色用户/PM 偏好），按 `@.agents/skills/taste-memory.md` 转正 / 清理 / 退役；不替代 PM 判断。

## 六、机制包版本自检（`ensure pm` 注入，仅提示不自动升级）

> 契约来源：`docs/prds/2026-11-03-ensure-pm-update-check.md`（R1–R6）；关闭开关 `NAO_UPDATE_ON_ENSURE=0`。
> 机制侧实现：`.pi/nao-fleet.sh` 的 `NAO_UPDATE_MSG` 常量（字符串常量，`grep -n '^NAO_UPDATE_MSG='` 可定位）。

**触发**：目标解析为 `pm` 时，fleet 在 `--append-system-prompt <卡>` **之后**以 `--` 分隔追加一条固定首条用户消息；fleet 进程内**不执行任何** `npm`/`gh`/`curl`（零网络），检查由本会话自己做。非 `pm` 目标与开关关闭时命令行逐字不变。

**检查顺序（只读）**

1. 本地 pin：读 `.pi/settings.json` 里 `nao-fleet` 的版本 X；无该文件/无该 pin ⇒ 走输出 ④。
2. 远端：`npm view nao-fleet version --fetch-timeout=5000`（内置 5s 超时；**不要**用外部 `timeout` 命令——macOS 原生无该命令，rc=127 会被误判成「离线或超时」）；超时/报错 ⇒ 走输出 ③。
3. 仅当 Y > X 才取要点：`gh release view v<Y>`，**压成不超过两句**；无 `gh` 或取不到 ⇒ 走输出 ⑤。

**输出（恰好一行，按序命中即止）**

- ① 有新版：`当前 X → 可升 Y（要点）。要升吗？`
- ② 已最新：`版本检查：已是最新 X。`
- ③ 离线或超时：`版本检查：离线或超时，跳过（可稍后手动 npx nao-fleet --version 核对）。`
- ④ 未检测到下游 pin：`版本检查：未检测到下游 pin（本仓为机制源），跳过。`
- ⑤ 无 `gh`：`版本检查：当前 X → 可升 Y（要点取不到，见 https://github.com/Nathan3303/nao-fleet/releases）。要升吗？`

**零改动保证**：检查阶段只读（`.pi/settings.json` 只读、`npm view` / `gh release view` 均为查询）；**「未获我同意前不要改任何文件、不要升级」**（逐字引自注入常量；不改 pin、不跑 `pi install` / `pi update`）。

**用户同意后的动作序列**（升级属不可逆动作，按 ask-me 口径确认后再执行）

1. `pi install -l npm:nao-fleet@<Y>`（更新项目 `.pi/settings.json` 的 pin；**若提示安装脚本授权 ⇒ 停下来交给用户确认，不自行放行**）；
2. `pi update --extensions`；
3. 提醒用户「本轮会话仍是旧角色卡，建议重开」（`ensure --force pm`）。

用户未表态或说「稍后」⇒ 原样待命，不重试、不轮询、不后台检查（无定时任务）。噪声可接受度见 PRD §八 观察项（若用户抱怨，改为 24h 节流，需另立需求）。
