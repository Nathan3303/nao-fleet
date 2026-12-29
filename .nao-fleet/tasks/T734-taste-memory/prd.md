# PRD · Taste 决策习惯记忆（用户/PM）：文件、注入、候选提炼与防滥用

- 任务：**T734**（Issue [#585](https://github.com/Nathan3303/nao-fleet/issues/585)）· 分支 `feat/585-t734` · 类型：feat
- 状态：已定稿 · 更新：2026-12-29 · Owner：PM
- 来源：`D4-taste-memory`（用户 2026-12-29「立项 taste 吧」）；主线：协作协议 / 角色交接 + 机制沉淀与自迭代

## TL;DR

- **做什么**：
  1. **taste 文件与模板**：`.nao-fleet/taste/_shared.md`（PM 维护：用户跨角色偏好 + PM 通用协作习惯）与 `.nao-fleet/taste/<role>.md`（角色 id，如 `qa.md`；各角色维护）；新增模板 `.agents/templates/taste/_shared.md.example` 与 `role.md.example`；文件分 `## 生效` / `## 候选` 两段，条目固定格式 `- [用户|PM] YYYY-MM-DD：<一句偏好>（证据：<任务号/来源>）`。
  2. **注入（唤醒即读）**：新增 `tasks_taste_section [<role>]` 只读渲染生效条目（shared + 指定角色，文件顺序即优先级，条数上限 shared 10 / role 5，超出标注省略；跳过候选与畸形条目；CRLF 只读兼容；无 taste 文件/无生效条目时零输出）；`tasks brief <任务号> [--role <角色>]` 末尾追加 `## Taste（长期偏好）`（无 `--role` 仅 shared；`--role` 需为 roles.yaml 中有效角色 id，否则 rc=2 用法错）；`ensure` 拉起（含 `ensure --task` 与常驻会话）由 `build_system_prompt` 自动注入 shared+该 role 的生效 taste（不重复注入；无 taste 输出与现网逐字一致）。
  3. **check warn-only taste lint**：扫 `.nao-fleet/taste/`（若存在）：文件名须 `_shared.md` 或有效角色 id `.md`；条目来源 ∈ {用户, PM}、日期 `YYYY-MM-DD`、证据非空、偏好正文非空、单条整行（按字节）≤240 字节；生效配额 shared≤10 / role≤5、候选每文件≤3；完全重复正文（同文件或跨文件生效段）提示；全部 **warn-only**（不计 warn、不改 rc；无 taste 零输出；`-v` 列明细；与既有 PRD 结构 warn-only 同口径）。
  4. **规程/协议/模板/文档**：
     - 新增按需规程 `.agents/skills/taste-memory.md`（≤120 行、无表格）：目的与适用；来源（用户决策习惯 / PM 协作习惯；worker 可提取用户或 PM 的决策习惯）；文件与格式/单写者（role 写自己文件，跨角色经回执候选由 PM 汇总 `_shared.md`）；候选↔生效与转正阈值（用户明确「记住/以后都这样」→ 生效；同类纠正 2 次带证据 → 可升；仅 1 次留候选；PM 验收可确认）；优先级与红线（`用户当前指令 > 任务 PRD/AC/门禁/安全 > 生效用户 taste > 生效 PM taste > 默认`；taste 只影响做法/详略/优先级/审美，不削弱必交产物/门禁/回执/安全；不隐藏风险/异议；PM 与用户冲突按用户并告 PM）；防滥用（写入门槛、配额、受控写入、格式/机械校验、退役）；不做（记忆系统 MCP/向量/跨机/自动抽取一切/多用户归属）；DOC 指针。
     - `.agents/checklists/comm-templates.md`：新增可选「taste 候选」段落/行约定（worker 回执可选 0–1 条，无则省略；带来源/证据/日期；不强制填）；`pm-operations.md` 补指针（验收/复盘汇总候选写 `_shared.md`、清理、不替代判断）；`task-completion.md` 补一句指针（只指规程，不复制规则）。
     - 文档站：新增 `apps/document/content/advanced/taste.md`（用户视角：taste 是什么/文件与格式/用户+PM 双来源/候选与生效/怎么注入/优先级与红线/防滥用与退役/非目标）并加入侧栏；`/skills` 页新增按需规程条目（16→17）；`05-task-runtime.md` 的 brief 说明补 Taste 注入一句；README 配置/文档索引补 taste 入口（如有合适处）。
     - `templates/task/qa-verify.md.example` / `fix-note` 无需改；`templates/taste/` 两个模板需可复制即用（含示例条目与「候选不生效」说明）。
  5. **D4 更新**：`.nao-fleet/discussions/D4-taste-memory/notes.md` 状态改 `decided（2026-12-29 用户拍板立项 T734）`、`promoted-to：T734`、`## 决策` 落盘 7 条（见 §五）；`task-idx.md` D4 行状态改 `decided`；`workbench acceptance D4` 仍 rc=0 三 gate ✅。
  6. **product.md**：现状能力加 Taste 条目（载体/注入/check lint/规程）；按需读规程 16→17；测试用例 86→87；变更记录追加 1 行（用户确认 2026-12-29）；保持 10 章/无表格/≤120 行；`已发布 npm 版本` 保持 0.65.1。
- **给谁**：下游仓用户（直接与 PM/worker 聊的长期偏好不再随会话丢失）、各角色（唤醒即按用户/PM 习惯做事）、PM（汇总/清理、减少重复叮嘱）。
- **成功标准**：taste 文件格式/模板/规程与 D4 决策一致；brief/ensure 注入仅生效、顺序/配额/截断/畸形跳过/CRLF/无文件零输出各态稳定；check warn-only lint 各态不改 rc；D4 decided 且 acceptance D4 rc=0；文档站/`/skills` 17 份同步；用例 98 与受影响用例（06/62/81/94/97 等）全绿。
- **不做什么**：不做记忆系统 MCP/向量库/跨机/跨仓同步；不做多用户归属（首版单用户仓）；不做自动抽取器/会话转录摘要；不做 `tasks taste add/show/promote/retire` 受控命令（首期纯文件+lint+注入，观察后再议）；不做本地私有覆盖（默认随仓库提交）；不改角色卡 prompts（注入走系统提示上下文，无需卡版本 bump）；不改 workflow 定义；不改历史任务/讨论/发布说明（D4 仅按决策更新状态/决策段）。

## 五、业务规则（D4 决策 7 条落地口径）

1. **排期**：立即立项 T734 实施，随 v0.66.0（下一任务 T735 发布）。
2. **配额/注入预算**：生效 shared ≤10 条、role ≤5 条；候选每文件 ≤3 条；单条整行 ≤240 字节（约 80 汉字；`LC_ALL=C`/awk length 计字节）；注入取 `_shared` 后 role 的文件顺序（约定文件内按优先级高→低/新条在上，文档说明），超出条数不注入并追加一行 `（Taste 已省略 N 条，详见 .nao-fleet/taste/…）`（或等价明确口径，写入文档/参考页）；畸形/候选不注入；无生效条目零输出。
3. **转正阈值**：用户明确「记住/以后都这样」→ 直接生效；同类纠正 2 次且带证据 → 可升生效；仅 1 次 → 候选；PM 验收时可确认转正；不强制每任务产出候选。
4. **首期不做受控命令**：纯文件+模板+`check` warn-only+`tasks brief`/`ensure` 注入；`tasks taste …` 后置观察。
5. **跨角色偏好归属**：role 只写自己的 `<role>.md`（可含用户/PM 偏好）；跨角色偏好由 worker 在回执写候选，PM 汇总写入 `_shared.md`；一文档一写者。
6. **多用户/团队仓**：首版按单用户项目仓；不做归属/权限，文档注明边界（9C 非目标）。
7. **文件随仓库 git 提交**：默认是；不做本地私有覆盖。
- **格式与解析**：条目行正则宽容：`- [用户|PM] YYYY-MM-DD：<正文>（证据：<证据>）`（允许半/全角括号/冒号？以文档与用例固定为准；解析须 CRLF 兼容：行尾 `\r` 去）；非条目行（标题/说明/空行）忽略；未知 section 内容忽略或 warn（不得导致注入脏行）。`_shared.md`/role 文件缺失 = 无 taste；role 文件按 roles.yaml 角色 id 校验；`tasks brief --role` 未知角色 rc=2 用法错。
- **注入呈现**（文档逐字对齐）：如 `## Taste（长期偏好；候选不生效）`，条目带来源/文件归属如 `- （共享·用户）2026-12-28：…（证据：T123）`；具体前缀由实现定并写入 `advanced/taste.md`/`taste-memory.md`，测试与文档逐字对齐。
- **check lint 输出**：warn-only 摘要行（如 `  ! taste（warn-only，不计 warn / 不改 rc）：…`）+ `-v` 明细 `<file>:<line>: <原因>`；无问题/无 taste 零输出；不改 rc/warn 计数。
- **ensure 注入**：`build_system_prompt` 增加 role 参数（既有调用兼容；角色由 ensure 拉起时传入）；无 taste /无生效条目 ⇒ 输出与现网逐字一致（用例 97 等既有尽快断言不回归）；有 taste 时系统提示末尾附 `## Taste（长期偏好；候选不生效）` 节（与 brief 的 Taste 节单次出现，不重复）。`tasks brief T [--role <role>]` 同样附该节（无 `--role` 仅 shared；`--role` 为有效角色 id 时 shared+role）。
- **测试/计数**：新增用例 `tests/t4/cases/98-taste.sh` 并登记（用例数 86→87；`--list` 同步）；新增 3 个机制文件（`skills/taste-memory.md` + `templates/taste/…` 2 个）⇒ `check files` 135→138 与 case 06 golden 同步；新函数同步 `functions.txt`（当前 378）与 case 06 三向守恒；技能规程计数 16→17 的文档/断言同步（`/skills` 页、product.md、相关用例如 61/75/06）。
- **变异/失败演练至少 3 组**：去掉候选过滤 ⇒ 候选被注入必红；去掉配额截断 ⇒ 超限必红；去掉畸形跳过/去 CR ⇒ 夹具必红（或 lint 失效）。

## 七、AC

验证接缝候选：`--case 98` + `--case 06` / `62` / `81` / `94` / `97` + `check` + 文档站 build/check:links + user-view-check + `workbench acceptance D4` / `T734`（待 QA 确认）。

### 主路径

- **AC1**：Given 仓库 `.nao-fleet/taste/`，When 查看模板/规程/文件格式，Then `_shared.md`/`<role>.md` 模板与 `taste-memory.md` 规程齐全，与 D4 决策 7 条一致（来源双轨、候选/生效、转正阈值、配额、单写者、优先级红线、退役、非目标）；条目格式固定可解析。

### 异常

- **AC2**：Given 含 shared/role 的 taste 夹具（CRLF 可选），When `tasks brief T --role qa` / `tasks brief T`（仅 shared）/ `ensure` 同源系统提示，Then 仅注入生效条目（shared 前、role 后，文件顺序），候选与畸形条目不注入，超配额按上限截断并标省略，无 taste 文件/无生效条目时零新增输出（与现网逐字一致）；`--role` 非法 rc=2；`--case 98` / `97` PASS。
- **AC3**：Given `check` on taste 夹具（畸形格式/缺字段/坏日期/超配额/重复正文/未知文件名/合法/无 taste/CRLF），Then 合法或无 taste 零新输出；违规给 warn-only 摘要 + `-v` 明细且 rc=0、不计 warn；既有 check 输出/rc 不回归。
- **AC4**：Given 文档/D4/product：`advanced/taste.md`（侧栏）与 `taste-memory.md` 规程/comm-templates 可选候选行/pm-operations/task-completion 指针/`/skills` 页 17 份/05-task-runtime/README 与实现逐字一致；D4 notes 状态 decided + promoted-to T734 + 决策段 7 条，task-idx D4 行 decided，`workbench acceptance D4` rc=0；product.md 更新（10 章/无表格/≤120 行）；user-view-check rc=0；文档站 build/check:links rc=0。

### 边界

- **AC5**：Given 门禁，When 跑 `check` / `check:agents` / 文档站 build·check:links / `user-view-check` / `--case 98` / `06` / `62` / `81` / `94` / `97`，Then 全 rc=0；`files=138`、functions 守恒、注册用例 87 同步；变异 ≥3 组通过；全量归发版前。

### 设计一致性

- **AC6**：Given 交付，When 检查，Then 既有 tasks brief/ensure/check/workbench 输出与 rc 不回归（无 taste 零新增输出）；不改角色卡/workflow 定义/历史任务/发布说明；PR 正文含「文档同步」节与 `Closes #585`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：MINOR（新增 Taste 记忆能力）→ 下一任务 T735 发布 v0.66.0。
- **回滚**：revert 本 PR（无数据迁移；纯文件/注入/lint）。
- **台账 / 索引**：task-idx 本批行 + D4 行状态 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；具体呈现前缀/文案由 RD 按实现对齐并写入文档（逐字一致）。
- **怎么改**：后续走新任务 PR；`tasks taste` 受控命令待观察后另议。
- **ADR**：不需要 —— D4 已记录决策与权衡。
