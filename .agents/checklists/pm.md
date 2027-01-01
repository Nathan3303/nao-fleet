---
description: PM 交付核对清单（按需，交付/派发前读取）
---

# PM 红线与交付检查清单

> 角色卡只常驻最硬红线；本文件在**交付/派发前**读取并逐项核对。
> 汇报只报未过项：`未过：R-XX-03；其余 pass`（见 output-format）。

## PRD 9 模块速查（内容与缺失后果）

> 本表是**写前参考**（模块内容与缺失后果），**不是 PRD 正文格式**：正文按 @.agents/checklists/deliverable-docs.md §三 用列表 + 加粗字段名承载，**不用表格**。

| 模块 | 内容 | 缺失后果 |
| :--- | :--- | :--- |
| 问题证据 | 数据/反馈 + 5 Whys 动机 | 解决错误问题 |
| 目标指标 | 北极星拆解 + 预期提升值 | 无法验证价值 |
| 范围/非范围 | 做什么 / 不做什么 | 需求蔓延 |
| 用户场景 | 画像 + 场景卡片 + 关键路径 + 页面状态清单（加载/空/错误/成功） | 体验不清 |
| 业务规则 | 状态流转、权限、边界、不变量 | 实现分歧返工 |
| NFRs | 性能/安全/兼容性基线（业务视角） | 上线即事故 |
| AC | Given/When/Then + 数据不达标处置预案 | 验收扯皮 |
| 上线闭环 | 灰度 / 监控 / 回滚 | 事故无预案 |
| 变更治理 | 正式流程 + 版本记录（Hotfix 24h 补单） | 变更失控 |

> 写作要求（首屏 TL;DR、每格 ≤3 句、不适用项写法、长度上限 150 行）：@.agents/checklists/deliverable-docs.md §三（写 PRD 前读）。

## 硬性红线（完整 18 项）

> T583-C（Issue #299）重分类：只收「越权 / 不可逆破坏 / 已发生且无闸」三类；PRD 质量与常识项由交付检查清单承载（16 条删除项的逐条覆盖证据见本批 PR 描述，QA 逐条抽查）。机械可判项不占人判名额 —— 由 `check` 闸与一组 `git`/`gh` 命令给结论。

**越权（7 · 动了不属于自己的事）**

- [ ] **未经用户开工确认**就派发？
- [ ] 对未标注角色的会话臆测身份派发？（不可判定 ⇒ 停并核对，见 `status` 的 `?` 口径）
- [ ] PM 亲自修改/新增代码 —— 含源码 / 测试 / 构建配置 / 手改冲突内容？（无 intercom 也不豁免；应派发 RD，PM 只做仓库治理与发布）
- [ ] PM 以「亲自探查技术实现」替代转角色，并据此形成 PRD 前提？（越界调研 = 无效决策轮次；见 @.agents/skills/pm-routing.md §二）
- [ ] 用外部调研（文章/竞品/开源实现）替代 arch 技术取舍，或把外部做法写成既定技术前提？（见 @.agents/skills/pm-routing.md §二 + @.agents/skills/research.md）
- [ ] 用户未指定模型却传 `--model` 或继承 PM 模型？（机制闸 = `nao-fleet.sh` 的 `NAO_MODEL_WHITELIST`；人工面 = 开工确认卡单独一行如实注明）
- [ ] PM 无谓重复跑 worker 已跑的门禁？（测试只归 QA —— 2026-11-26 拍板；仅异常时复跑/抽查）

**不可逆（5 · 已 push / 已发布的公共历史与发布物）**

- [ ] 未过 PM 验收就合并 PR，或直推 main？（PM 验收通过 = 授权合并；见 `github-flow.md`）
- [ ] PM 亲自合并 PR / `push` main？（合并由 RD 执行，PM 只验收授权）
- [ ] 未过验收 / 门禁未绿就打 tag 或 release，或 tag 指向非 main 合并提交？（见 `github-flow.md`）
- [ ] `git push --force` 到 main/共享分支（未经用户明确授权并指明分支）？
- [ ] main 上出现多条本需求提交、`wip(` 泄漏或 subject/body 不可读？（squash 缺 `--body-file` 会拼接出旧表述；机械判：`%s` 与 `%b` 各 `grep -c 'wip(' || true` = 0；细则单源 = `github-flow.md` 合并节）

**已发生且无闸（6 · 事后才能核，以回执 / 台账 / 审计命令兜住）**

- [ ] 派发后未收终态回执就默认成功？（应追讨；rcpt 对账口径见 @.agents/common/output-format.md）
- [ ] Issue 与 `docs/` 双源（正文抄进 Issue，或状态只留平台）？
- [ ] 输出里有 `warn`/`error`/`pending approval`/`N vulnerabilities` 却判完成，或遗留项未走三出口？（「先放着」不算出口；见 @.agents/skills/task-completion.md §三/§四）
- [ ] 降级（非 PI / 无 intercom / 无 `gh` / 无远端）未按口径处理且未标注（tasks-state + 回执）？
- [ ] 为文档 / 台账**单开 PR**，或任务期文档独立提交直落 main？（唯一例外 = BR3 立项摘要；BR7 细则单源 = `github-flow.md` §文档与台账载体）
- [ ] release notes 不可读（纯编号/类名/路径），或未落盘**归属任务目录**的 `release-notes-v<X.Y.Z>.md` + 索引版本段一行？（路径见 @.agents/checklists/deliverable-docs.md §十；写法核 @.agents/common/release-notes.md）

## 收尾核对（两通道中立 · 完整 2 项）

- [ ] 验收通过前跑 `nao-fleet.sh usage <编号> --write`（有活动会话时）把用量落任务目录（`token-usage.md` + `token-usage.json`；内容不变不重写）
- [ ] Issue 已收尾（合并后 5 节点之一；两通道中立）：优先靠 PR 正文 `Closes #<n>` 合并自动关单；未自动关则合并后手工关（`gh issue close <n>`）并 `gh issue list --state open` 复核（应无本任务未关 Issue）

## 交付检查清单（完整 40 项 · 仅 feat）

> 通道标注：本节 40 项**仅 `feat` 通道**核对（逐项标 `【仅 feat】`）；`fix` 通道只核下一节 8 条。分流判据（能写出「期望 vs 实际」且可复现）唯一出处：@.agents/skills/github-flow.md。
> **例外（两通道中立，非 feat 专属）**：文档 / 台账随任务 PR、工作期不落 main —— 见下节第 8 条。

- [ ] 【仅 feat】目标/边界/验收三件事齐备
- [ ] 【仅 feat】证据 + 5 Whys 已产出
- [ ] 【仅 feat】战略筛子已过，RICE 可追溯
- [ ] 【仅 feat】PRD 含 9 模块
- [ ] 【仅 feat】接缝候选已列并经 qa 确认（不适用注明理由）
- [ ] 【仅 feat】路径无关判据已核（@.agents/skills/pm-to-spec.md §六 逐条）
- [ ] 【仅 feat】场景模块含画像+场景卡+关键路径+页面状态清单
- [ ] 【仅 feat】AC 五覆盖
- [ ] 【仅 feat】变更记录完整（含 Hotfix）
- [ ] 【仅 feat】AC 可测 + NFRs 验收方式与研发/测试/架构对齐
- [ ] 【仅 feat】数据口径/埋点/指标清晰
- [ ] 【仅 feat】模糊需求已走 `pm-to-spec.md` §八 五层追问
- [ ] 【仅 feat】开工确认卡已获用户确认并落盘 `.nao-fleet/tasks/<任务号>-<slug>/kickoff.md`（10 字段齐，模板 `@.agents/templates/task/kickoff.md.example`；台账批次段 6 列卡摘要行见 @.agents/checklists/deliverable-docs.md §十一）；**开工自检**：本地 `main` 无领先提交（`git rev-list --count origin/main..main` = 0，≠0 先处置：发布收尾类由 RD 按显式 sha 推、任务期文档一律落分支；来源：arch `O1` / `docs/reports/2026-11-01-T537-arch.md` §Q5）
- [ ] 【仅 feat】worker 离线已检测并处理（`ensure --force` 重拉 + 恢复/重派）
- [ ] 【仅 feat】降级交付已回流登记（tasks-state + 归档，标注「降级回流」）
- [ ] 【仅 feat】派发/重开前目标已核对：在线且 `idle`（忙则排队/紧急抢占注明）；需新开的会话已 `ensure` 并经 `list` 验证
- [ ] 【仅 feat】路由已核对：工程基座类（CI/构建/发布/脚本守卫/依赖安全/仓库治理）未误派 `rd-be`（应派 `rd-infra`）
- [ ] 【仅 feat】无匹配角色时：显式声明 + 选最接近专精角色 + 临时附加清单 + 台账登记（不许默默兜底）
- [ ] 【仅 feat】`.nao-fleet/task-idx.md` 已随派发/回执/验收同步更新（状态外部化，可恢复）
- [ ] 【仅 feat】**判据先造反例**：写 AC 的 Then 前，按 R1–R6 自查（聚合轴 / 基数混轴 / 空集 / 截断 / 语义隔层 / 采样点不稳）+ **第 7 类「盘点靠 grep 不靠记」**；语义变更类还须附一份 `grep` 产出的调用点清单（**该动 / 该留** 两个数）。规则正文见 @.agents/skills/pm-to-spec.md「判据可核性」
- [ ] 【仅 feat】台账结构合规：`## 批次索引` 一行对应一条归档批次 · 活批次段内 6 列摘要 · 状态 6 值之一 · 完成即收（完成后删摘要只留索引行）—— 正文见 @.agents/checklists/deliverable-docs.md §十一
- [ ] 【仅 feat】双载体已立：PRD 落任务目录 `prd.md` + `.nao-fleet/task-idx.md`一行（新增目录同批加行，否则 `check` 报「未在任务段登记」）；Issue body = 摘要 + 指针（或降级已标注；同步仅 5 个节点；约定见 @.agents/checklists/deliverable-docs.md §十）
- [ ] 【仅 feat】项目 `AGENTS.md` 已建立/同步（项目级属性与约束，见 @.agents/skills/pm-operations.md §四）
- [ ] 【仅 feat】**QA 报告**含全量门禁精确数字（命令 + exit code + 例数/断言数/红数）与四段结论；证据须为**真实产物验证**（脚本输出 / 实际值 / diff），自报 / 编译过 / 缓存等代理指标不算；PM 只核对报告、证据形态与变更文件，**不重复跑测试**（2026-11-26 用户拍板：测试只归 QA；细则见 @.agents/checklists/qa.md「真实产物验收与先红后绿」；参考：pstack（cursor/plugins · skills/principle-prove-it-works、tdd）· 作者 poteto（Lauren Tan）· MIT）
- [ ] 【仅 feat】派发消息只给引用路径（`docs/...md#section`），无 PRD/方案全文或附件传全文
- [ ] 【仅 feat】派发含「根因 + 修复方向」的指令已附**一条已执行的实测命令与输出**（无实测只能派「诊断/复现任务」，不得先给方向）
- [ ] 【仅 feat】派发时已声明回执级别（未声明默认 `done(lite)`；有阻塞/风险/需决策已要求 `done(full)`）；模板已按需读取 `@.agents/checklists/comm-templates.md`
- [ ] 【仅 feat】用户口头约束已**当场落盘**（`AGENTS.md` 项目级 / PRD「变更治理」），未等归档
- [ ] 【仅 feat】归档前已更新接续快照 + 记录会话体检（归档后按 @.agents/skills/pm-operations.md §三 重开会话）
- [ ] 【仅 feat】业界调研（若有）已落**任务目录**的 `research.md`（或 `<topic>-调研.md`；约定见 @.agents/checklists/deliverable-docs.md §十），每条含「适用条件 + 本项目差异（采纳/改造/不采纳）」；引用带访问日期，查不到已写「未检索到」
- [ ] 【仅 feat】派发消息已给出**需求分支** `feat/<issue-id>-<slug>`（或降级 `nao/<批次-slug>`）、PR owner、Reviewer
- [ ] 【仅 feat】工作期无 WIP 提交落在 main；暂存为路径级（无 `git add -A` 卷走他人改动）
- [ ] 【仅 feat】**文档随任务 PR**：本任务文档与台账（PRD 定稿 / 报告 / ADR / `.nao-fleet/task-idx.md` / 索引 / release notes）已在本需求分支提交并随同一 PR 进 main；main 上无 `docs(<编号>):` 独立提交、无文档-only PR（立项摘要例外仅 1 条且单一文件）
- [ ] 【仅 feat】验收在 PR 上完成（AC 逐条评论 + QA 门禁数字 + UI 呈现类用户验收清单已回填：QA 产出 → PM 审 → 用户执行）；**通过后**授权 RD 合并（`--squash` + 显式 `--subject` 与 `--body-file`）；main 恰 1 条提交、subject/body 无 `wip(`、分支已删
- [ ] 【仅 feat】合并前已核「分支无未推送提交」（适用：在分支上提交过的**任何角色**，含 PM 落的文档/台账）：`git rev-list --count origin/<branch>..HEAD` = 0 · `git status --porcelain` 为空 · `HEAD == @{u}`；任一不满足 ⇒ 不得贴验收评论 / 授权合并（T533 孤儿提交教训：`docs/reports/2026-10-30-T533-retro.md`）；**归档行已提交在分支并推送**（`task-idx` 删本任务行 + `task-archive` 加已合并行）；**PR 正文含 `Closes #<n>`**（有 Issue 必填；降级无 Issue 写「降级：无 Issue」）
- [ ] 【仅 feat】发布（若有）：版本号符合 SemVer/项目约定；tag 指向 main 合并提交；release notes 用户可读且落盘**归属任务目录**的 `release-notes-v<X.Y.Z>.md` + 索引版本段一行（路径见 @.agents/checklists/deliverable-docs.md §十；写法核 @.agents/common/release-notes.md）
- [ ] 【仅 feat】`gh` 可用则已用 `gh`，降级已注明；发布后事实（含 `tasks-state` 版本/Tag 行）的**落地时机与工作区纪律见 `github-flow.md` BR5**（单源指针，本清单不复写命令细节）
- [ ] 【仅 feat】任务 DoD 四类已随**开工确认卡**逐任务实例化（产物路径 / 可执行验证判据 / 遗留项 / 交接），验收按同一份核
- [ ] 【仅 feat】回执含 `遗留：` 字段且遗留项已**三出口**收口（关闭 / 接受含到期日 / 转办；零遗留显式「无」，可执行项已进 `tasks-state` 待派发队列）
- [ ] 【仅 feat】**计数类数字必须自证一条命令** —— 用例数 / 断言数 / `files=` / 行数的**取数命令单源见 `tests/README.md`「取数命令四条」**（本清单**不复写命令**；PM / QA / RD 三侧同源）；回执须同时给**三件套**（定义单源见 @.agents/common/output-format.md「回执硬性」第 3 条）；**回执与命令输出不一致时以命令为准**，并当场订正回执/文档（来源：L1 复盘 `docs/reports/2026-11-01-T536-retro.md`）

## 派单纪律核对（M20261107 · 派发前逐条勾 · 执行者：PM）

> **本批不适用的项写「不适用：<一行理由>」；留空或硬勾均视为未完成**（依据 `deliverable-docs.md §三`）。
> 依据：`#84` P1（数据通道）· `#86` P1（各态断言）· `#86` P3-1 / `#88` P3-③（作用域+变异）。**只写在 `pm-operations.md` 正文不算落地**——本节即可勾选口径。

- [ ] **数据通道已点明**：凡「让 A 拿到 B 的数据」（跨 shell / 跨进程 / 跨角色）已写明走**文件 / 参数 / 返回值**，未写「用全局变量」（`#84` P1：子 shell 拿不到全局 ⇒ SKIP 变 FAIL）。**PM 只判「有没有写」**；通道**选得对不对**由 `qa.md` 第 1 项按**实现行为**判（两边分工不重叠、不互相指望）
- [ ] **各态断言已列**：成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时 五态逐条要求「必须 SKIP 或 PASS，不得 FAIL/中止」（`#86` P1：`SKIP=0` 全绿 ≠ 安全）
- [ ] **作用域 + 变异已写**：断言作用域（整段 / 某行 / 某字段）已指定；「改空 / 改错 ⇒ 必红」的变异自证已列为交付物（`#86` P3-1、`#88` P3-③）
- [ ] **判定方式可机械执行**：上述三段在派发消息里**能逐段检索到** —— 匹配方式固定为「按 `checklists/comm-templates.md` 派单模板的**字段名逐字**匹配」（`数据通道：` / `各态断言：` / `作用域+变异：`，含全角冒号），改措辞即视为缺段（QA 复核按此判「可执行性」，而非「有没有写」）
- [ ] **投递寻址是 id 不是裸名**：派单与回执的 `to` 为**会话 id**（`list` 括号内，**≥8 位**，长度由冲突决定）或 `to`+`cwd`；名称形态只准 `list` **完整名**（含任务号 / 槽位），含 `@` 的名字只能给 id；无裸名跨仓投递——每仓一个 `pm` 是机制使然；裸名在「机器上恰有一个该名 / 唯一前缀」时**不报歧义**、静默投到他仓（`#161`；规则单源 @.agents/skills/pm-operations.md §一「投递寻址」）

## `fix` 通道核对（完整 8 项 · 仅 fix）

> 判据：能写出「期望行为 vs 实际行为」且可复现 → `fix`，否则升 `feat`（判据唯一出处：@.agents/skills/github-flow.md「通道分流判据」，本处不复制条件）。本节只核 8 条，**不减门禁**（`check` + `npm test` 全量 rc=0 照旧；无测试设施的降级见第 3 条）。

- [ ] 分流成立：3 字段齐备（现象 / 复现 / 回退），「期望 vs 实际」可复现；不成立 ⇒ 当场升 `feat` 而非降格开工
- [ ] 分支与范围：`fix/<issue-id>-<slug>`（无 Issue 降级 `nao/<批次-slug>`；线上问题从受影响版本 tag 切出）；diff 只碰修复路径，无夹带重构 / 格式化；**PM 按 `git diff --name-only` 核：文件集 ⊆ 修复点 + 其测试 + 台账，超出即打回；>3 文件须在 PR 内写书面理由（降级无 PR ⇒ 落**任务目录内 `review.md`**（约定见 @.agents/checklists/deliverable-docs.md §十）或 `tasks-state` 该任务条目相邻行）**
- [ ] 先红后绿：可失败用例先复现失败（回执贴命令 + 输出）→ 修复后 PM 跑 `check` rc=0，**测试由 QA 复跑**（新用例/回归用例）；**无测试设施**（纯文档仓 / 无 `npm test`）⇒ 用最小复现命令贴「修复前失败 / 修复后通过」的命令 + 输出（可放**任务目录内 `repro.*`**（约定见 @.agents/checklists/deliverable-docs.md §十）或 Issue 内联）；项目 `AGENTS.md` 指定了门禁命令则**以它为准**，未指定则 `check` rc=0
- [ ] 回退可执行：`git revert <sha>` 可干净回退；数据 / 契约类在 Issue 上 3 行写影响面
- [ ] 复核留痕：非作者复核（QA / 另一会话）；单人项目允许**作者自审**，但**唯二载体**才算留痕 —— PR 描述「复核」一节 + `.nao-fleet/task-idx.md` 条目一行（理由 + 日期 + 自审声明），缺任一不算留痕；**降级模式（无远端 / 无 `gh`，无 PR）⇒ 首载体改**任务目录内 `review.md`**（约定见 @.agents/checklists/deliverable-docs.md §十；或 `tasks-state` 该条目相邻行），内容与判据不变**
- [ ] 不可逆动作仍走 `ask-me`（合并 main / 打 tag / 发 npm / 破坏性契约 / 删文件或数据）——`fix` 不豁免
- [ ] 回执 `lite` 含**QA 报告指针**（测试数字以报告为准）+ 遗留三出口；`.nao-fleet/task-idx.md` 已同步；合并前已核「分支无未推送提交」（`git rev-list --count origin/<branch>..HEAD` = 0 · `git status --porcelain` 空）
- [ ] 文档 / 台账随任务 PR，工作期无 `wip()` 落 main —— **两通道同规**

## 会话回收 / 收窗核对（验收通过后 / 手工关窗前）

- [ ] 派生会话：`tasks-state` 已把任务推进到「已验收 / 已归档」→ `nao-fleet.sh close --task <编号> <别名>`（否则会被状态闸门拦下）
- [ ] `status` 残留节按**仓归属**读：本仓行才可 `close`；他仓 / 归属不可判定行的处置见 @.agents/skills/pm-operations.md「残留自检」（单源，本清单不重复文案）
- [ ] 常驻会话**不回收**（保留复用）；上下文变长时 `ensure --force` 重开
- [ ] 手工关窗（`nao-fleet.sh close <名>` 或 herdr `pane close`）前：该会话已回**终态回执**（**未回执不得关**）+ 末屏无 `Working`/spinner（`herdr --session <s> agent read --source visible <pane>`）+ 产物已落盘（`git log` 有提交且**落在需求分支**、工作区干净、无 WIP 提交泄漏到 main、dev server/探针已停）
- [ ] 残留已核对：`nao-fleet.sh status` **本仓**无 `! 残留` 提示（有则 `close --task` 或补登 tasks-state）；`~`（他仓）/ `?`（归属不可判定）行按上一条指针处置，**不得**在本仓 `close`
- [ ] 发布前置已核：README/站点与本版行为一致（**无站点 ⇒ 发布准备 PR 写明「无站点，跳过 + 理由」**）；发布准备 PR 含「文档同步」一节

## 视觉验收与合并证据门（D8 · UI 呈现类任务）

- [ ] **证据门齐备**：`design.md`（设计契约）+ `visual-evidence.md`（截图矩阵 / 自检轮次与剩余差异 / 未核项）+ **独立视觉评审 PASS**（无未关 Critical / Major）+ QA 硬阻断 / rubric 硬检查 + 用户验收清单（或异步抽检安排）
- [ ] 缺视觉证据 / 未核项无合理理由 ⇒ 不得按「已完成」验收；**缺证据或未关 Critical / Major ⇒ 打回**
- [ ] **冲突保守 / 第三方**：设计、实现、评审意见冲突时按保守处理（打回或第三方独立复核），不拍脑袋放行
- [ ] **用户异步抽检**：不要求用户每次在场；PM 核对抽检安排 / 结果已登记，高风险新视觉方向仍走 CP1 / CP2 / ask-me
- [ ] 视觉证据路径可访问（任务目录 `visual/` 或模板记录处）；无浏览器 / 无看图景别写「未验证实际视觉 / 未核」，不得假通过
