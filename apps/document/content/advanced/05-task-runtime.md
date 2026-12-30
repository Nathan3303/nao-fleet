---
title: 第 5 章 · 任务运行层
---

# 第 5 章 · 任务运行层

> 这些命令也可以直接用自然语言交给 PM。PM 加载 `nao-fleet-task-runtime` skill，负责查 task brief、依赖、worktree、恢复现场和合并队列，不需要你背子命令。

> **前置阅读**：[第 3 章 · 完成第一次交付](/basics/03-first-delivery)  
> **本章解决**：多条任务如何被持久记录、恢复、并行和收尾  
> **读完你能**：用 `.nao-fleet` 管理任务依赖、worktree 和合并队列

## 5.1 `.nao-fleet` 任务目录

任务文档统一放 `.nao-fleet/`：`task-idx.md` 活跃索引、`task-archive.md` 归档、`tasks/` 任务目录、`epics/`、`discussions/`、`local/`（gitignored 本机状态）。详见[任务目录](/advanced/nao-fleet)。

## 5.2 任务上下文包与记忆

```bash
.pi/nao-fleet.sh tasks brief T650     # 目标/状态/决策/下一步/AC + 模板与门禁
.pi/nao-fleet.sh tasks memory T650    # 结构化记忆；--check 校验
```

`brief.md` 保存人工决策/未决/下一步；`ensure --task <T>` 会自动注入 brief。

`tasks brief <任务号> [--role <角色>]` 与 `ensure`（含 `--task` 与常驻会话）还会把 `.nao-fleet/taste/` 的**生效**长期偏好附在末尾 `## Taste（长期偏好；候选不生效）` 节：只读注入 `_shared.md` 与指定角色文件的 `## 生效` 条目（shared 在前、角色在后，文件顺序即优先级；上限 shared 10 条 / role 5 条，超出追加 `（Taste 已省略 N 条，详见 .nao-fleet/taste/）`；候选与畸形条目跳过）。不带 `--role` 仅注入 shared；`--role` 须为有效角色 id（否则 rc=2）；无 taste 文件或无生效条目时零新增输出。详见 [Taste 决策习惯记忆](/advanced/taste)。

`tasks brief` / `ensure --task` 会读任务目录的 `workflow.txt`：声明了合法 workflow 类型时只要求该类型 `artifacts` 中的启动期产物（`kickoff.md` / `prd.md` / `notes.md` / `research.md`）——`feat`/`refactor` 要 kickoff+prd，`docs`/`chore` 只要 kickoff，`iteration` 要 notes+research；`qa-verify.md` / `fix-note.md` 等完成期产物不归 brief（仍由 `workbench acceptance`/`stale` 按完整 artifacts 核对）。`prd.md` 不在 brief 必需产物（如 `docs`/`chore`）时不再要求 `prd.md` 与 `## 七、AC`，验收标准显示 `—（workflow: <type> 无 prd.md）`；未声明或未知类型保持旧口径（要求 `prd.md` + AC）。

`tasks brief <任务号>` 在既有输出末尾固定追加 `## 模板与门禁` 段（既有段逐字不变）：声明了合法 workflow 时列出工作流类型、必交产物、门禁与模板指针；未声明或未知类型给旧口径提示与既有产物指针（未知类型在「工作流：」后点名）。示例（声明 `feat` 的任务）：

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

未声明（或未知）类型示例：

```text
## 模板与门禁

- 工作流：未声明（旧口径：kickoff.md / prd.md；可在任务目录写 workflow.txt 声明 feat/fix/iteration/docs/chore/refactor）
- 必交产物：kickoff.md / prd.md
- 门禁：—（未声明 workflow）
- 模板：
  - kickoff.md → $NAO_SKILLS/.agents/templates/task/kickoff.md.example
  - prd.md → $NAO_SKILLS/.agents/templates/task/prd.md.example
```

- 模板指针统一 `$NAO_SKILLS/.agents/templates/...`：`kickoff.md` → `task/kickoff.md.example`、`prd.md` → `task/prd.md.example`、`qa-verify.md` → `task/qa-verify.md.example`、`fix-note.md` → `task/fix-note.md.example`、`repro` → `task/repro.md.example`、`notes.md` → `discussion/notes.md.example`、`research.md` → `discussion/research.md.example`；映射文件不存在标 `缺模板（…）`，无映射项不列。
- 模板目录：`$NAO_SKILLS/.agents/templates/task/`（`kickoff.md.example` · `prd.md.example` · `qa-verify.md.example` · `fix-note.md.example` · `repro.md.example` · `defects.md.example` 等）与 `$NAO_SKILLS/.agents/templates/discussion/`（`notes.md.example` · `research.md.example`）。任务目录的缺陷台账 `defects.md` 复制自 `$NAO_SKILLS/.agents/templates/task/defects.md.example`，与 QA 报告的缺陷闭环节对应。`qa-verify.md.example` 含 canonical 门禁行 `- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0`（按本任务 workflow gates 保留适用项，不适用写 `na`）与 `被测：分支 … · 提交 <sha>` 提示。

## 5.3 任务依赖图

任务目录下 `deps.md` 支持 `blocked-by` / `blocks`：

```bash
.pi/nao-fleet.sh tasks ready
.pi/nao-fleet.sh tasks blocked
.pi/nao-fleet.sh tasks ready --json
.pi/nao-fleet.sh tasks blocked --json
```

`--json` 输出单个合法 JSON 对象（`schema: 1`）：`mode` 为 `ready` / `blocked`，`items` 每项含 `id` / `title` / `status` / `owner` / `branch` / `path` / `workflow` / `blocking`。`workflow` 读任务目录 `workflow.txt` 首行去空白，未声明或读不到为「未声明」；`blocking` 每项为 `{ id, status }`，`ready` 恒为 `[]`。无 `--json` 时文本输出逐字不变；`--json` 须写在子命令之后，其它参数组合给用法错 `rc=2`。

未知依赖和循环依赖会被 `check` 拒绝；`tasks ready/blocked` 解析失败或未知/循环依赖时 stderr 点名并返回非 0，不输出半截 JSON。

## 5.4 worktree 任务工作区

```bash
bash "$NAO_SKILLS/.agents/scripts/nao-worktree.sh" create T650
bash "$NAO_SKILLS/.agents/scripts/nao-worktree.sh" setup T650
.pi/nao-fleet.sh cleanup --worktrees
```

`config.yaml` 的 `worktree.setup/shared_dirs/include` 控制初始化；`status` 会显示任务工作区。详见[worktree 任务工作区](/advanced/worktree)。

## 5.5 合并收尾队列

```bash
.pi/nao-fleet.sh tasks land T650
.pi/nao-fleet.sh tasks land --next
.pi/nao-fleet.sh tasks land --done T650
```

只有 `待验收` 任务可入队；一次只放行一个 active；成功/失败记录保留，hook 可挂在 `beforeLand/afterLand`。

## 5.6 按任务统计 token 用量

```bash
.pi/nao-fleet.sh usage T650
.pi/nao-fleet.sh usage T650 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z --write
.pi/nao-fleet.sh usage --history
```

`usage` 汇总一个任务里各角色的输入、输出与缓存读取 token，并给出估算成本。它只读取会话记录，不联网。

- `--since` / `--until`：按 ISO8601 时间窗统计常驻会话，派生会话整份计入。
- `--json`：输出机读 JSON（schema:1）。
- `--write`：把同口径报告写入任务目录的 `token-usage.md` 和 `token-usage.json`，内容不变时不重写。
- `--history`：跨任务汇总任务目录里已写入的 `token-usage.json`（每任务一行 + 合计行；`--json` 机读）；没有历史记录时提示并正常返回，任一文件损坏会点名文件并返回非 0。
- `NAO_USAGE_WARN_COST`：设成 USD 非负数字（如 `0.5`）后，合计成本超过该值会在 stderr 打一行预算告警，正常输出与退出码不变；值非法会报错并返回 2。

实现与读取规则都在机制包内：`$NAO_SKILLS/.agents/scripts/fleet/lib/sessions.sh`。找不到会话记录目录或记录损坏时会明确报错并返回非 0，不会输出伪造的 0。

## 5.7 PM 工作台（只读）

完整用法、退出码、状态标记与 `acceptance --json` 字段见 [PM 工作台命令](/reference/workbench)。

```bash
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench acceptance T650          # 验收汇总检查表 + 评论草稿
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench acceptance T650 --json   # 机读 JSON（schema:1，与文本同事实）
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench stale                   # 本地台账/分支 + 在线 gh 巡检
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench stale --all             # 按联动仓清单逐仓只读聚合本地 stale
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench draft dispatch T650 rd-infra   # 立项/开工卡/派单草稿（issue|kickoff|dispatch，只读 stdout）
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench draft acceptance-comment T650    # PM 验收评论草稿（结论二选一/逐 AC/门禁/证据/归档/Closes/固定末句，只读 stdout）
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench draft release-notes T650 0.62.0 # 发版说明草稿（上一 tag..HEAD，只读 stdout、状态待核验）
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench draft feedback T650        # 机制反馈 Issue 入口只读草稿（对齐机制模板；可选任务号）
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench release prep T650       # 发布前核对：固定 5 节检查表 + notes 用户正文核对
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench release verify 0.57.0   # 发布后按 release.kind 核验
```

`workbench` 只输出到 stdout：`draft` 的 issue/kickoff/dispatch/release-notes/feedback 只输出草稿（不写文件、不调 gh/intercom、不联网），`draft acceptance-comment` 仅在需要 Issue 号时只读 `gh pr view`、不调 gh 写；不写文件、不发评论、不合并、不关单、不打 tag/Release、不执行 publish。`acceptance <任务号> --json` 输出单个合法 JSON 对象（schema:1；字段与文本版同一次计算，缺文件/未核项如实标未核）；`stale --all` 读调用方仓根 `.nao-fleet/collaborations.yaml`（旧 `.agents/fleet.yaml` 兼容并提示弃用），对 `repos` 逐仓只读扫本地 stale 并按仓分组（无残留仓打「无残留」、缺路径仓标「未核（路径不存在）」、无联动仓提示「无联动仓」），不跨仓调 gh、不写文件。它汇总 PR/分支/归档/QA 门禁/AC 列表/用量，并列出候选修补项；在线项在无 `gh` 或未认证时标「未核（离线）」，缺文件标「未核」或「无记录」，退出码仍为 0。它只作辅助，不替代 PM 对 AC 与合并的判断。若任务目录有 `workflow.txt`（可选声明，单行类型名），`acceptance/stale/draft` 会输出 workflow 契约：按 `workflows.yaml` 的 artifacts 核对并点名缺产物；`acceptance` 的 `gates：` 行逐项标 `✅` / `❌` / `未核（人工）`（只读解析任务目录与 `qa-verify.md`，不执行门禁：优先读 `qa-verify.md` 的 canonical「门禁结果」行，缺失该 gate 时回退既有启发式——`qa-verify.md` 看文件、`repro` 看 `repro.*`、`check`/`docs-build` 看文本中的 exit/rc、`regression-test` 看文本含「回归」/regression，未知 gate 恒未核；canonical 另引入 `未核（未跑）` / `未核（格式无效）`；无 canonical 行时输出与既有逐字一致，格式/映射/回退规则见参考页与 `$NAO_SKILLS/.agents/checklists/qa.md`）；未声明跳过、未知类型标未核，均不阻断。

`acceptance <任务号> --json`（`schema: 1`）字段：

- `schema`：固定为 `1`；`task`：任务编号（也可为 `D<编号>`）。
- `workflow`：`{ status, type, artifacts, gates, missing, line }`；`status` 取 `ok` / `undeclared` / `unknown`；`artifacts` 每项 `{ name, status, present }`；`gates` 每项 `{ name, status }`；`missing` 为缺产物数；`line` 为契约类型行。
- 顶层镜像：`workflow_type` / `artifacts` / `gates` / `gates_line` 与 `workflow` 同事实（`gates_line` 对应文本 `gates：…` 行）；`gates_evidence` 为每 gate 证据对象 `{ status, value, source, file, line, raw }`（`status` 取 `ok`/`fail`/`not_run`/`invalid`/`unverified`/`missing`；`source` 取 `canonical`/`heuristic`/`none`；canonical 条目的 `line` 为真实行号、`value` 为整数、`raw` 为原段，其余为 `null`；与文本 `gates：` 状态一致）。
- `pr`：`{ number, state, draft, mergeable, closes, summary, lines }`；离线/无 `gh` 时在线项如实写「未核（离线）」，`number` 为 `null`。
- `branch`：`{ current, task_branch, unpushed, workspace, summary, lines }`。
- `archive`：`{ task_idx, task_archive, summary }`。
- `qa`：`{ line, summary, exit, pass, skip, degrade, note, fail }`；`qa_line` / `qa_summary` 为同值镜像，缺 `qa-verify.md` 时门禁数字标「未核」不伪造。
- `qa_evidence`：验收证据提交比对，`{ status, sha, head, changed_files, changed_files_total, note, line }`；`status` 取 `ok` / `stale_docs` / `stale_code` / `not_comparable` / `unrecorded` / `unknown` / `no_record` / `not_applicable`（`D<编号>` 讨论）。
- `acs`：`[{ id, text }]`；`ac_lines` / `ac_draft` 为 AC 原文行与草稿片段。
- `usage`：`{ summary, line }`，有统计时附 `calls` / `tokens` / `cost`，无记录时 `state` 标「无记录」；`usage_summary` 为同值镜像。
- `draft`：可粘贴的验收评论草稿全文。

本地巡检还会扫描台账中状态为 `待验收` 的任务：任务目录存在但缺 `qa-verify.md` 时在候选修补项里点名「待验收缺 qa-verify.md（.nao-fleet/tasks/<任务目录>/qa-verify.md）」；已有报告、状态非 `待验收` 或任务目录缺失（由既有规则点名）不报本条。输出到既有「候选修补项」节，不新增输出节、不改变退出码。

`stale --all` 用法示例（在调用方仓根执行，读 `.nao-fleet/collaborations.yaml`；没有联动仓时提示「无联动仓」）：

```bash
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench stale --all
```

它按 `repos` 逐仓只读聚合本地 stale 并按仓分组输出：无残留仓打「无残留」、缺路径仓标「未核（路径不存在）」；不跨仓调 `gh`、不写文件，离线也能跑。本地巡检同时扫描 `.nao-fleet/discussions/D*/` 下状态为 `open` 的讨论，缺 `notes.md` / `research.md` 或 iteration 三 gate 证据未核时列入候选修补项（`decided` / `promoted` / `dropped` 不报）。

`release prep <任务号>` 固定输出 5 节（发版说明 / 版本一致性 / PR 检查 / 门禁数字 / 归档·工作区），缺项或离线标「未核/缺失」但 rc=0；有发版说明时另附 `notes 用户正文核对：…` 行（只扫 `## 本次更新` 与 `## ⚠️ 请留意`，`## 技术细节` 不扫；命中内部痕迹列行号 ⚠️ 不阻断，清零 ✅ 无内部痕迹，无 notes 沿用既有口径不新增行；词表见参考页）；`draft acceptance-comment <任务号>` 只读输出 PM 验收评论草稿（结论二选一/逐 AC/门禁/证据/归档/Closes/固定末句；无 prd 或 QA 报告如实降级，离线不崩）；`release verify <版本号>` 按 `.nao-fleet/config.yaml` 的 `release.kind` 工作——`npm`（latest 与 integrity 对本地 tarball）、`tag`（tag 在 main 上且 Release 标题裸版本非 draft）、`custom`（跑 `release.verify` 命令）、`none`（不适用），默认 `auto` 按仓根 `package.json` 自动判别。通过 rc=0 并输出可粘贴回填行，不一致/不通过 rc=1，未核/用法错 rc=2；未通过时不会输出「已核验」。

## 5.8 用自然语言操作任务现场

这些操作也可以直接对 PM 说，PM 会加载 `nao-fleet-task-runtime` skill 再执行：

| 你说 | PM 做什么 |
| --- | --- |
| “T650 现在做到哪了？” | 查 `task-idx.md`、`tasks brief`、`tasks memory --check` 与 `logs --audit` |
| “哪些任务能开工 / 谁被谁卡住？” | 查 `tasks ready` / `tasks blocked` 与 `deps.md` |
| “给 T650 开一个工作区” | `nao-worktree.sh create T650` → `setup T650` |
| “T650 上次那个后端会话接着跑” | `ensure --resume --task T650 rd-be`（无记录会明说失败） |
| “T650 验收过了，进合并队列” | 确认状态为 `待验收` 后 `tasks land T650` 并查看队列 |
| “把任务收掉、清理工作区” | 关闭派生会话、`cleanup --worktrees`，再更新台账/归档 |

边界不变：PM 不伪造回执或审计结果；脏 worktree 不强删；`tasks land` 只管理本地合并队列，不执行 git merge，也不替代 PM 验收。

## 5.9 修复与重构怎么算验证过

- **真实产物才算证据**：改动要跑起来、读实际值或看真实 diff；自报、文件时间、缓存、编译通过等只是线索，不算验证证据。能写成可复跑脚本就写成脚本并保留输出；未验证不讲「已通过」。
- **先失败后通过**：能写出便宜可复现的失败用例时，先看它失败，再改到通过；暂时做不到时说明原因，并给出替代验证（真实运行、等价夹具或旧新 diff）。
- **多步工作拆小**：每步都能单独验证后再继续。重构先固定现有行为（测试 / 等价夹具），小步改结构并保持每步通过，用旧新输出对比、基线回放或真实冒烟证明等价；读者与维护负担没有下降就回退。
- **评审看证据**：影响面检查不止看改动行，还要看调用方、契约、配置、测试与联动仓；关键安全结论用真实运行或测试证明。对抗式复核（换角色 / 换模型 / 外视会话均可，不强制多模型）只把被真实运行或测试证明的发现作为阻断项，未证明的只列观察；评审只报告问题，不改实现。

上述验证与评审方法改写自 pstack（作者 poteto / Lauren Tan，MIT License）。

## 下一步

→ [第 6 章 · 项目配置与角色扩展](/advanced/06-customization)
