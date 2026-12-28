---
title: PM 工作台命令
---

# PM 工作台命令

`workbench` 是给 PM 用的只读工作台：把验收汇总、生命周期巡检、发布核对和草稿生成集中到一组命令里。它**只输出到 stdout**，不写文件、不发评论、不合并、不关单、不打 tag/Release、不执行 publish；`draft` 只给草稿，不写文件（`draft acceptance-comment` 仅在需要解析 Issue 号时只读 `gh pr view`，不调 `gh` 写）、不调 intercom。在线项缺 `gh`、未认证或超时时如实标「未核」，不会把未核写成通过。

用户仓里用入口 `.pi/nao-fleet.sh workbench ...`；机制包内同一脚本的路径是 `$NAO_SKILLS/.agents/scripts/nao-fleet.sh workbench ...`（下文示例以用户入口为主，包内路径等价）。

相关：[第 5 章 · 任务运行层](/advanced/05-task-runtime)。

## 总览

- `workbench acceptance <任务号> [--json]`：验收汇总检查表 + 可粘贴的验收评论草稿；`--json` 输出单对象机读 JSON（`schema: 1`）。
- `workbench stale [--all]`：本地台账/任务/分支 + 在线 `gh` 巡检；`--all` 按联动仓清单逐仓只读聚合本地巡检。
- `workbench release prep <任务号>`：发布前核对，固定 5 节检查表；有发版说明时另附「notes 用户正文核对」。
- `workbench release verify <版本号>`：发布后核验，按 `.nao-fleet/config.yaml` 的 `release.kind` 分形态判定。
- `workbench draft issue|kickoff|dispatch <任务号> [角色]`：立项 / 开工卡 / 派单三种只读草稿。
- `workbench draft acceptance-comment <任务号>`：PM 验收评论只读草稿（结论二选一 / 逐 AC / 门禁 / 证据 / 归档 / Closes / 固定末句）。
- `workbench draft release-notes <任务号> <X.Y.Z>`：发版说明只读草稿（上一 tag..HEAD，状态「待核验」）。
- `workbench draft feedback [<任务号>]`：机制反馈 Issue 正文只读草稿（对齐机制反馈模板；含去重/用户确认/提交提示；可选任务上下文）。

通用退出码：正常输出或只读巡检/草稿完成 `rc=0`；用法错误（未知子模式、缺任务号/角色、非法参数）`rc=2` 并打印 stderr 提示。`release verify` 另有 `rc=1`（核验不通过）。

## 与 `tasks brief` 的「模板与门禁」段

`tasks brief <任务号>` 不属于 `workbench` 子命令，但它给 PM 的上下文包末尾会附上本任务 workflow 的产物/门禁/模板指针（工作台验收可据此核对）。完整说明见 [第 5 章 · 任务运行层](/advanced/05-task-runtime)「任务上下文包与记忆」。声明 `feat` 时该段逐字如下：

```text
## 模板与门禁

- 工作流：feat
- 必交产物：kickoff.md / prd.md / qa-verify.md
- 门禁：qa-verify.md · check
- 模板：
  - kickoff.md → $NAO_SKILLS/.agents/templates/task/kickoff.md.example
  - prd.md → $NAO_SKILLS/.agents/templates/task/prd.md.example
  - qa-verify.md → $NAO_SKILLS/.agents/templates/task/qa-verify.md.example
```

未声明或未知 workflow 类型输出旧口径提示（`workflow.txt` 可声明 `feat/fix/iteration/docs/chore/refactor`）与既有产物指针；模板文件缺失标 `缺模板（…）`。

## acceptance：验收汇总

**做什么**：核对一个任务（也支持 `D<编号>` 讨论）的 PR、分支、归档、QA 门禁、AC 列表与用量，输出固定检查表，并附一段可粘贴的验收评论草稿。无论任务目录是否带 `workflow.txt`，末尾都会输出 `workflow 契约` 节：有合法声明时按契约核对（缺产物点名、gates 逐项标状态）；未知类型标未核；未声明时标「未声明（跳过契约核对）」。`D<编号>` 讨论按 `iteration` 契约输出。

**怎么用**：

- `.pi/nao-fleet.sh workbench acceptance <任务号>`
- `.pi/nao-fleet.sh workbench acceptance <任务号> --json`
- `.pi/nao-fleet.sh workbench acceptance D3`

**输出与状态标记**：

- 固定 7 节：`PR`、`分支`、`归档`、`QA 门禁`、`AC 列表`、`用量`、`验收评论草稿`；之后总是追加 `workflow 契约` 节（未声明时标「未声明（跳过契约核对）」；有声明时按契约核对；`D<编号>` 按 `iteration` 契约输出）。
- `✅`：已核实存在/通过；`❌`：已核实缺失/不通过；`未核` / `未核（离线）` / `未核（人工）`：缺少证据或当前离线、无法下结论；`无记录`：没有对应记录（如未写入用量）。
- `gates：…` 行各 gate 优先读 `qa-verify.md` canonical「门禁结果」行（格式与映射见下），缺失该 gate 时回退既有启发式；状态符号保持 `✅` / `❌` / `未核（人工）`，canonical 另引入 `未核（未跑）` / `未核（格式无效）`；无 canonical 行时输出与既有逐字一致。
- `QA 门禁` 节后追加一行 `证据提交：…`，把 `qa-verify.md` 记录的提交（优先「被测…提交 `<hex>`」，兼容 `HEAD=<hex>`）与当前 `HEAD` 比对：`✅ 一致`（证据提交 = 当前 HEAD）· `⚠️ 证据过期（仅文档/台账变更 ×N 文件：…）`（差异仅在 `.nao-fleet/`、`docs/`、`*.md`）· `⚠️ 证据过期（代码等变更 ×N 文件，需 QA 复验：…）`（存在脚本/源码/测试/包配置等其它路径）· `⚠️ 证据不可比（需人工）`（记录提交不是 HEAD 祖先或无法比较）· `未记录（人工核）`（`qa-verify.md` 未写提交 hash）· `未核（非 git/无法解析）`（非 git 仓或 hash 无法解析）· `无记录（缺 qa-verify.md）`（无 `qa-verify.md`，保持既有「无记录」口径）。只读、不改退出码。
- 任何「未核」都不会被写成 `✅` 或「通过」；只读、不改文件，也不替代 PM 对 AC 与合并的人工判断。

**canonical「门禁结果」行与回退规则**：

- 格式：在 `qa-verify.md` 写一行 `- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0`。行首允许缩进及 `- `/`* ` 列表符号，标签接受全角/半角冒号 `门禁结果：` / `门禁结果:`；条目以 `·` 分隔（兼容 `,` `，` `;` `；`），每段严格为 `<gate>=<value>`（`<gate>` 匹配 `[a-z][a-z0-9-]*`，比较时小写化）。固定可机读 gate：`check` / `docs-build` / `repro` / `regression-test`；顺序不敏感、缺项允许，未知 gate 键忽略，同一 gate 重复取首个，多行 canonical 取第一行。普通叙述提到「门禁结果」但行内没有合法 `gate=value` 不算 canonical 行。
- 状态映射：

| `<value>` | 文本 `gates：` | `gates_evidence.status` | `gates_evidence.value` |
| :--- | :--- | :--- | :--- |
| `0` | `✅` | `ok` | `0`（整数） |
| 正整数（如 `2`） | `❌` | `fail` | 对应整数 |
| `na` / `n-a` / `未跑` / `未适用`（大小写不敏感） | `未核（未跑）` | `not_run` | `null` |
| 其它非法值（如 `abc`） | `未核（格式无效）` | `invalid` | `null` |

- 回退规则：逐 gate 判定。canonical 行含该 gate ⇒ 用 canonical 结论（`invalid` 不回退，其它 gate 不受影响）；canonical 行存在但缺该 gate ⇒ 回退既有启发式（`qa-verify.md` 看文件、`repro` 看 `repro.*` 文件存在、`check`/`docs-build` 看文本 exit/rc、`regression-test` 看文本含「回归」/regression、D 三 gate 看 `notes.md` 关键字、未知 gate 恒未核）；无 canonical 行 ⇒ 全部沿用既有启发式，输出与改动前逐字一致。启发式命中记 `source=heuristic`、`value=null`，无证据记 `source=none`、`status=unverified`，缺产物记 `status=missing`。

**退出码**：正常路径（含缺文件/离线未核）`rc=0`；缺任务号、参数过多、未知旗标等用法错误 `rc=2`。

**`acceptance --json` 字段（`schema: 1`，与文本版同事实）**：

- `schema`：固定为 `1`；`task`：任务编号（也可为 `D<编号>`）。
- `workflow`：`status`（`ok` / `undeclared` / `unknown`）、`type`、`artifacts`（每项 `{ name, status, present }`）、`gates`（每项 `{ name, status }`）、`missing`（缺产物数）、`line`。
- 顶层镜像：`workflow_type`、`artifacts`、`gates`、`gates_line`（对应文本 `gates：…` 行）。
- `gates_evidence`：门禁证据对象，键为 workflow 声明的每个 gate（D 讨论三 gate 同样给条目；未声明/无 gate 时为 `{}`）。每项 `{ status, value, source, file, line, raw }`：
  - `status`：`ok` / `fail` / `not_run` / `invalid` / `unverified` / `missing`（`ok` 对应文本 ✅、`fail`/`missing` 对应 ❌、`not_run` 对应 `未核（未跑）`、`invalid` 对应 `未核（格式无效）`、`unverified` 对应 `未核（人工）`）。
  - `value`：canonical 为整数 exit code（`0` 或正整数），`not_run`/`invalid`/启发式/无证据为 `null`。
  - `source`：`canonical`（命中 `qa-verify.md` canonical 行）/ `heuristic`（既有启发式）/ `none`（无证据）。
  - `file`：相对任务目录的文件名（如 `qa-verify.md` / `repro.*` 的实际文件名 / `notes.md`），无则 `null`。
  - `line`：canonical 命中时 `qa-verify.md` 的真实 1-based 行号，其余为 `null`。
  - `raw`：canonical 命中的原始条目段（如 `check=0`），其余为 `null`。
  - 无证据条目标 `status=unverified`、`source=none`；缺产物（如缺 `qa-verify.md`、缺 `repro.*`）标 `missing`；启发式命中标 `source=heuristic`、`value=null`。
- `pr`：`{ number, state, draft, mergeable, closes, summary, lines }`；离线/无 `gh` 时在线项写「未核（离线）」，`number` 为 `null`。
- `branch`：`{ current, task_branch, unpushed, workspace, summary, lines }`。
- `archive`：`{ task_idx, task_archive, summary }`。
- `qa`：`{ line, summary, exit, pass, skip, degrade, note, fail }`；`qa_line` / `qa_summary` 为同值镜像，缺 `qa-verify.md` 时门禁数字标「未核」。
- `qa_evidence`：验收证据提交比对，`{ status, sha, head, changed_files, changed_files_total, note, line }`。`status`：`ok`（一致）/ `stale_docs`（过期，仅文档/台账变更）/ `stale_code`（过期，代码等变更需复验）/ `not_comparable`（不可比）/ `unrecorded`（未记录）/ `unknown`（未核：非 git 或无法解析）/ `no_record`（无 `qa-verify.md`）/ `not_applicable`（`D<编号>` 讨论）；`sha` / `head` 为解析出的提交与当前 HEAD（缺失为 `null`），`changed_files` 为差异文件数组、`changed_files_total` 为数量，`note` 为状态说明文案，`line` 为文本版 `证据提交：…` 行。
- `acs`：`[{ id, text }]`；`ac_lines` / `ac_draft` 为 AC 原文行与草稿片段。
- `usage`：`{ summary, line }`，有统计时附 `calls` / `tokens` / `cost`，无记录时 `state` 标「无记录」；`usage_summary` 为同值镜像。
- `draft`：可粘贴的验收评论草稿全文。

**示例**：

```bash
.pi/nao-fleet.sh workbench acceptance T650
.pi/nao-fleet.sh workbench acceptance T650 --json
```

## stale：生命周期巡检

**做什么**：检查本地台账/任务/分支的残留与缺项，并在线复核已合并/已发布任务的 Issue 与 PR（Issue 是否仍 Open、PR 正文是否含 `Closes #n`）。本地巡检还会扫描 `.nao-fleet/discussions/D*/` 下状态为 `open` 的讨论：缺 `notes.md` / `research.md`，或 iteration 三个 gate 证据未核时，在候选修补项里点名；`decided` / `promoted` / `dropped` 不报。无 `discussions/` 目录时零输出。本地巡检还会扫描任务目录的 `release-notes-v*.md`：头部状态为「待核验」且本地已存在对应 tag `v<X.Y.Z>` 时，在候选修补项里点名「发布说明待核验」；tag 未建或状态「已核验」不报，非 git 仓跳过。本地巡检还会扫描台账中状态为 `待验收` 的任务：任务目录存在但缺 `qa-verify.md` 时，在候选修补项里点名「待验收缺 qa-verify.md（.nao-fleet/tasks/<任务目录>/qa-verify.md）」；已有 `qa-verify.md`、状态非 `待验收` 或任务目录缺失（由既有规则点名）不报本条。

**怎么用**：

- `.pi/nao-fleet.sh workbench stale`
- `.pi/nao-fleet.sh workbench stale --all`

`--all` 在调用方仓根读取 `.nao-fleet/collaborations.yaml`（旧 `.agents/fleet.yaml` 兼容并提示弃用），对 `repos` 逐仓只读聚合本地 stale 并按仓分组：无残留仓打「无残留」、缺路径仓标「未核（路径不存在）」、无联动仓提示「无联动仓」。它**不跨仓调用 `gh`**、不写文件，离线也可用。

**状态标记**：离线/无 `gh`/调用失败时在线复核标「未核（离线）」；缺路径仓标「未核（路径不存在）」；任何未核都不写成 `✅` 或通过。

**退出码**：正常输出（含离线未核）`rc=0`；`stale` 只接受可选 `--all`，其它参数 `rc=2` 并打印 stderr 提示。

**示例**：

```bash
.pi/nao-fleet.sh workbench stale
.pi/nao-fleet.sh workbench stale --all
```

## release prep：发布前核对

**做什么**：按固定 5 节输出发布前检查表：`发版说明`、`版本一致性`、`PR 检查`、`门禁数字`、`归档·工作区`。缺项或离线标「未核」/「缺失」，不阻断。若仓根 `package.json` 含 `prepack` 且缺 `node_modules/.bin/tsc`，会额外打印一行发布前提示。

**notes 用户正文核对**：任务目录有 `release-notes-v*.md` 时，在 5 节之后额外输出一行 `notes 用户正文核对：…`（只读、不改 `rc`、不写文件）。只扫用户正文节 `## 本次更新` 与 `## ⚠️ 请留意`（到下一个 `## ` 或文件尾）；`## 技术细节` 不扫。命中疑似内部痕迹时列真实行号与前若干条：`⚠️ N 处疑似内部痕迹（L8: schema:1；L13: T999；…）——建议移入技术细节节（由 PM/QA 判断）`（最多列 5 条，超过时附 `…共 N 处`）；清零输出 `✅ 无内部痕迹`。无发版说明时沿用既有「未核（缺发版说明）」口径，不新增核对行。词表集中定义在脚本内，分四类：

- 路径/文件名：`.nao-fleet/`、机制目录前缀 `$NAO_SKILLS/.agents/`、`docs/`、`qa-verify.md`、`prd.md`、`kickoff.md`、`task-idx.md`、`workflows.yaml`、`workflow.txt`、`functions.txt`、`release-notes-v`、`fix-note.md`、`notes.md`、`research.md`；
- 内部任务号：`T` + 3–4 位数字（词边界，不误报 `v0.62.0` 等）；
- 内部术语/实现词：`schema:<数字>`、`schema 仍为`、`warn-only`、`stdout`、`stderr`、`rc=`、`exit=`、`HEAD=`；
- 内部标识：`workbench_<小写下划线>`、`tasks_<小写下划线>`、`check_<小写下划线>`。

**怎么用**：`.pi/nao-fleet.sh workbench release prep <任务号>`

**输出与状态标记**：PR 在线检查包含「文档同步」与 `Closes #n`；离线标「未核（离线）」，缺失产物标「缺失」，门禁数字来自 `qa-verify.md`，读不到标「未核」。

**退出码**：`rc=0`（检查表照出，缺项与 notes 疑似内部痕迹均不阻断）；缺任务号/参数错误 `rc=2`。

**示例**：

```bash
.pi/nao-fleet.sh workbench release prep T650
```

## release verify：发布后核验

**做什么**：按 `.nao-fleet/config.yaml` 的 `release.kind` 选择核验形态，默认 `auto`（仓根 `package.json` 可发布 ⇒ `npm`，否则 `tag`）：

- `auto`：按仓根 `package.json` 自动判别为 `npm` 或 `tag`。
- `npm`：比对 `latest` 与目标版本、registry integrity 与本地打包 tarball 摘要。
- `tag`：检查 `tag` 存在、在 `main` 上；有 `gh` 时再核 Release 标题为裸版本且非 draft。
- `none`：不适用。
- `custom`：执行配置里的 `release.verify` 命令。

**怎么用**：`.pi/nao-fleet.sh workbench release verify <版本号>`（接受 `0.57.0` 或 `v0.57.0`）

**退出码**：

- `rc=0`：核验通过，并输出可粘贴回填行；
- `rc=1`：核验不通过（版本/integrity 不一致、tag 缺失或不在 main 上、Release 为 draft 或标题不符、`custom` 命令非 0 等）；
- `rc=2`：未核或用法错误（无 `npm` / `gh` 查询失败 / 缺命令 / 非法版本号等）。

**关键约束**：未通过或未核时**绝不输出「已核验」**；只读，不打 tag、不发 Release、不 publish。

**示例**：

```bash
.pi/nao-fleet.sh workbench release verify 0.57.0
.pi/nao-fleet.sh workbench release verify v0.57.0
```

## draft：只读草稿六件

**做什么**：从任务目录生成可粘贴的草稿，只输出到 stdout，不写文件、不发送、不创建；除 `acceptance-comment` 按需只读 `gh pr view` 取 Issue 关闭号外，不调用 `gh` / intercom。缺任务目录或缺少 `prd.md` / `kickoff.md` 时保留骨架占位，不编造内容。

**怎么用**：

- `.pi/nao-fleet.sh workbench draft issue <任务号>`：Issue 草稿，含摘要（TL;DR）、AC 编号范围、优先级、PRD 指针。
- `.pi/nao-fleet.sh workbench draft kickoff <任务号>`：开工确认卡草稿，10 字段表格（任务号 / 目标（一句话） / 角色链 / AC 指针 / 门禁 / 红线 / 待澄清·待拍 / 设计类 / 发布节奏 / 用户确认结论）。
- `.pi/nao-fleet.sh workbench draft dispatch <任务号> <角色>`：派单消息草稿，含派单头 `[<任务号>] 派单 · <角色> · 回执 done(lite)`、三身份字段（`可否：` / `范围外（未做）：` / `发现：`）、派单三段（`数据通道：` / `各态断言：` / `作用域+变异：`）、`省 token：` 行，固定末句 `回执必须经 intercom 发到本会话；写在自己会话里的文字我看不到。`
- `.pi/nao-fleet.sh workbench draft acceptance-comment <任务号>`：PM 验收评论只读草稿（只 stdout、零写入）。输出标题 `**<任务号> PM 验收：通过 / 不放行（请二选一，删另一项）**`、说明「仅列事实，是否满足由 PM 人工判定」、门禁行（复用 `acceptance` 同口径解析 `qa-verify.md` 数字；无报告时 `未核（无 QA 报告）`）、证据提交行（复用 `workbench_qa_evidence` 状态与 `提交 <sha> / HEAD <sha>` 摘要）、归档摘要与 `归档行：随本分支提交（<sha 或 待提交>）`、`Closes #<编号>`（优先任务目录 `Issue [#n]`，其次在线 PR 正文 `Closes #n`，离线/取不到用 `#<编号>` 占位）、逐 AC 行 `- **ACn**：待填（事实：<§七 首句摘要 ≤60 字符>）`（无 `prd.md` / 无 §七 AC 提示 `未核（无 prd.md / 无 §七 AC）`），末行固定 ``验收通过 = 授权合并；由 RD 执行 squash 合并（正文含 `Closes #<n>`）。``。离线或 `gh` 查询失败不崩；不写文件、不调 `gh` 写、不发评论、不合并。
- `.pi/nao-fleet.sh workbench draft release-notes <任务号> <X.Y.Z>`：发版说明草稿，只只读输出到 stdout（零写入、不调 `gh` / 不 publish）。自动取当前仓上一 tag（`git describe --tags --abbrev=0`，排除目标版本 tag）到 `HEAD` 的提交，输出标题 `# v<X.Y.Z>`、版本/发布日/状态「待核验」/npm 待核验后回填、`## 本次更新`（提交主题去重 + 请 PM 改写为用户语言的草稿提示）、`## ⚠️ 请留意` 占位、`## 升级说明`（`pi install --local npm:nao-fleet@<版本>` 与 `pi update --extensions` 代码块）、`## 技术细节（可略过）`（任务号清单、提交范围与提交清单）。无上一 tag（输出「未找到上一 tag」降级说明）或非 git 仓时输出降级说明（不崩、`rc=0`）；生成内容不出现「已核验」。任务目录不存在时仍生成草稿并在技术细节提示未找到。
- `.pi/nao-fleet.sh workbench draft feedback [<任务号>]`：机制反馈 Issue 正文只读草稿（只 stdout、不写文件、不调 `gh`、不联网；无任务号也可以）。输出可直接作为 Issue 正文，对齐 `.github/ISSUE_TEMPLATE/mechanism.md`：顶部 HTML 注释含去重命令 `gh issue list -R <source_repo> --search "<关键词>" --state open`、用户确认提醒（本仓 issue 一律经该仓 PM 提交且须用户确认；未经确认不得提交跨仓 / 源仓 Issue）与提交示例 `gh issue create -R <source_repo> --label mechanism --title "[机制] <一句话标题>" --body-file <file>`；正文含六节（现象（期望 vs 实际）/ 复现（命令 + 输出，含两段代码块）/ 机制版本（读机制包 `package.json` 的 version，读不到标 `未核（无法读取机制版本）`）/ 影响面 / 环境（宿主、pi 版本优先 `pi --version` 否则 `<待填>`、OS 取 `uname -srm` 否则 `<待填>`）/ 提交前自检）。`source_repo` 读 `.nao-fleet/config.yaml` 的 `feedback.source_repo`，未配置默认 `Nathan3303/nao-fleet`；非法值加载配置即 `文件:行: 原因` fail loud（rc=1）。给了且存在 `<任务号>` 时在「影响面」节首加 `- 发现于任务 Txxx（分支 <br>，提交 <sha短>；<标题>）`（分支/提交/标题缺项省略；实际输出为 Markdown 反引号包裹分支与提交短 SHA）；未知任务仍 `rc=0` 并如实标 `未找到任务目录，已省略分支/提交/标题`（与既有 draft 降级口径一致）；缺 `pi` / `git` / `node` 均降级不崩。

**退出码**：正常输出（含缺 prd/QA 报告、离线等降级、`acceptance-comment` 未知任务骨架、`feedback` 未知任务/缺 pi/git 降级）`rc=0`；缺任务号/缺版本号/版本号非法（须 `X.Y.Z`）/任务号非法/缺角色/未知子命令/多余参数 `rc=2` 并打印 stderr 提示；配置 `feedback.source_repo` 非法时加载失败 `rc=1`。

**示例**：

```bash
.pi/nao-fleet.sh workbench draft issue T650
.pi/nao-fleet.sh workbench draft kickoff T650
.pi/nao-fleet.sh workbench draft dispatch T650 rd-infra
.pi/nao-fleet.sh workbench draft acceptance-comment T718
.pi/nao-fleet.sh workbench draft release-notes T650 0.62.0
.pi/nao-fleet.sh workbench draft feedback T728
.pi/nao-fleet.sh workbench draft feedback
```
