<h1 align="center">nao-fleet</h1>

<p align="center"><b>给你的 pi 配一支「开发小队」——你提需求，它自己找人干活、自己验收交付。</b></p>

<p align="center">
  <a href="https://www.npmjs.com/package/nao-fleet"><img src="https://img.shields.io/npm/v/nao-fleet?label=npm&color=cb3837&logo=npm&logoColor=white" alt="npm version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Nathan3303/nao-fleet?label=license&color=3da639" alt="license: MIT"></a>
  <img src="https://img.shields.io/badge/node-%E2%89%A518-3c873a?logo=nodedotjs&logoColor=white" alt="node >= 18">
  <a href="https://pi.dev"><img src="https://img.shields.io/badge/host-pi%20only-6e56cf" alt="host: pi only"></a>
</p>

[前置环境](#前置环境) · [三步装好](#三步装好) · [第一次跑起来](#第一次跑起来) · [七个角色](#七个角色) · [自然语言配置与操作](#自然语言配置与操作) · [常见问题](#常见问题) · [想深入](#想深入) · [官网](https://nathan3303.github.io/nao-fleet/)

## 这是什么

nao-fleet 给你的仓库装一支 AI 开发舰队，形态是：**一个仓库 = 一支舰队**。

装上以后，herdr 里会出现 7 个常驻会话，每个角色一个标签页：

```text
你的仓库
└─ herdr 会话空间（一仓一个）
   ├─ pm              ← 你只在这里说话（唯一调度者）
   ├─ arch-designer
   ├─ uiux-designer
   ├─ rd-fe
   ├─ rd-be
   ├─ qa
   └─ rd-infra
```

角色会话之间不共享上下文，靠单号、契约与回执交接：PM 拆需求、派活、验收；架构师定方案；设计师管界面；前端、后端、测试各自干活；工程基座管构建、发布与仓库治理。你只做两件事：回答问题、点确认。

机制文件（角色卡、清单、技能）随 npm 包走，不铺进仓库；你的仓库里只有入口、项目约定和 git 产物。

推荐配合模型 `deepseek-v4.1-flash`。舰队是 7 个常驻会话加长链路交接（派活 → **回执** → 验收；回执就是干完交给 PM 的结论单，写明改了什么、验过什么），这个模型在长上下文稳定性和单轮成本上实测最省心。换成别的模型也能跑，只是纪律遵守和回执质量会有差异。包内为 `qa` / `rd-fe` / `uiux-designer` 提供中低端默认模型（`deepseek-v4.1-flash` / `glm-5.3-flash` / `qwen3.8-flash`），其余角色继承 pi 的默认模型；按角色配置模型的优先级、各角色能力画像与踩坑见[角色与模型推荐搭配（文档站）](apps/document/content/reference/model-recommendations.md)。

## 前置环境

不满足这些条件就装不起来。

nao **只验证 pi**。它不为其他编程 Agent（Claude Code / Codex / OpenCode / Cursor 等）做适配，也不承诺在那类工具里能用——这些一律标为**待验证**：机制里已留宿主适配缝，但未接入、不承诺兼容；需要时按「新增宿主」立项。多会话派活、回执、回收整套机制都建立在 pi 之上。

**支持级别（三档）**：`supported`（已验证，契约测试 + 真机冒烟）· `experimental`（实验，可能不兼容）· `unsupported`（不支持，显式拒绝）。当前：pi = `supported`；其他 = `unsupported`（未接入）。完整矩阵与弃用节奏见 [`docs/T641-test-matrix/support-matrix.md`](docs/T641-test-matrix/support-matrix.md)。

除 pi 之外还需要：

- **pi ≥ 1.4.0**。舰队依赖它的多会话能力，版本低了体检直接报红。
- **herdr ≥ 0.9.1**，两种形态任选：
  - **herdr TUI（默认）**：在专用会话里跑。另需装 pi 集成：`herdr integration install pi`。**默认会话无需命名**（pane 不导出 `HERDR_SESSION`，socket 在配置根）；命名会话才导出该变量。
  - **herdr desktop app**：在桌面版窗口里跑。通常**无需手工设置**（未设 `NAO_TERMINAL` 时按身份键自判：`HC_*` 在场 ⇒ app）；需要强制时 `export NAO_TERMINAL=app`，并确保桌面版开着、`hc` 命令可用。
  - 两种形态**不共享会话**：TUI 里起的舰队，桌面版里看不到，反之亦然。
  - 更多细节：前提链、空间判据、把版本锁回旧版。见 [docs/INSTALL.md](docs/INSTALL.md) 的「herdr 后端」与「desktop app 后端」两节。
- **Node.js ≥ 18**。命令入口是 Node 脚本。
- **git**，建议顺手装 **GitHub CLI `gh`**。分支、PR、发版都走它。没有 `gh` 时这些步骤降级成手动或本地操作，流程不变。

30 秒自检：

```bash
pi --version && node -v && git --version && herdr --version
```

缺什么补什么：pi 见 [pi.dev](https://pi.dev)；herdr 见 [herdr.dev](https://herdr.dev)（装完还要跑上面那条集成命令）；Node 用 [nvm](https://github.com/nvm-sh/nvm) 或系统包管理器。

## 它解决什么问题

一个人对着 AI 写代码，常见三个毛病：

| 毛病 | nao-fleet 的做法 |
| --- | --- |
| 一个会话什么都干，聊到后面就糊涂了 | 拆成 7 个专业角色，各管一段，互不干扰 |
| 需求没问清楚就开写，写完发现不对 | PM 先追问、写清目标和验收标准，你点头才开工 |
| 干完不知道算不算干完 | 每个任务必须回执并按清单自查，PM 逐条验收才归档 |

## 三步装好

1. **装好前置**（pi / herdr / Node，见上一节）。

2. **把机制装进你的项目**。装项目级，版本号写进本机 `.pi/settings.json`（pin＝把版本锁死）；0.42.0 起它不进仓库，团队各装同一版即可：

   ```bash
   cd 你的项目
   pi install --local npm:nao-fleet@<版本>   # 声明 pin，并把机制包物化到项目内 .pi/npm（版本随发版更新）
   npx nao-fleet init                        # 写入转发入口 + 生成 AGENTS.md
   ```

   只想跟最新版就省略版本号：`pi install --local npm:nao-fleet`。

3. **pi 宿主：装协作插件补齐能力**（其他宿主见文档站「宿主与能力」）：

   ```bash
   npx nao-fleet plugins install-all
   ```

升级同理：改 `.pi/settings.json` 里的 pin（锁定的版本号），再跑 `pi update --extensions`。机制以 npm 包为准，项目里只有转发入口，你不用手动同步文件。`.pi/settings.json` 与 `.pi/nao-fleet.sh` 默认由 `.pi/.gitignore` 挡住（本机声明，升级不产生提交）。 **声明不进 Git 的代价**：`settings.json` 被删 / 换机器 / 新 clone 后要重装一次（`pi install --local npm:nao-fleet@<版本>`）；缺它时入口仍可跑，但 pi 不加载本包的技能与扩展（`check` 会给 warn）。

## 第一次跑起来

第一次接手路径：init → check → product-brief（product.md）→ 首任务。具体：`npx nao-fleet init`（已装跳过）→ `.pi/nao-fleet.sh check` rc=0 → `ensure pm` 后说「开始做这个项目」触发 `nao-fleet-product-brief` 产 `.nao-fleet/product.md` → 提第一个任务（PM 按 `nao-fleet-workflow` 选类型，任务目录可选 `workflow.txt`）。

```bash
cd 你的项目
.pi/nao-fleet.sh check                                    # 体检：exit 0 就能开工（有提示行时加 -v 看明细）
.pi/nao-fleet.sh start                                    # 一键开工：先体检（不过就停），通过后只拉起 PM；其他角色用 ensure
.pi/nao-fleet.sh ensure pm arch rd-fe rd-be qa rd-infra uiux    # 拉起 7 个会话
.pi/nao-fleet.sh tasks status                             # 任务看板：谁在做什么、卡在等谁、在哪条分支
.pi/nao-fleet.sh tasks brief T650                          # 任务上下文包：目标 / 状态 / 决策 / 下一步 / AC / 模板与门禁
.pi/nao-fleet.sh tasks ready                             # 依赖就绪的待开工任务
.pi/nao-fleet.sh tasks ready --json                      # 机读 JSON（schema:1；含 workflow/blocking）
.pi/nao-fleet.sh tasks blocked                           # 被依赖阻塞的任务与原因
.pi/nao-fleet.sh tasks blocked --json                    # 机读并含阻塞 id/status
.pi/nao-fleet.sh tasks memory T650                        # 任务记忆：决策 / 未决 / 下一步
.pi/nao-fleet.sh tasks land T650                          # 验收后进入本地合并队列（--next / --done / --fail）
.pi/nao-fleet.sh tasks workflow feat                      # 查看任务类型的角色链 / 产物 / 门禁
.pi/nao-fleet.sh usage T650                              # 按任务统计 token 用量与估算成本（--since / --until / --json / --write）
.pi/nao-fleet.sh usage --history                         # 跨任务汇总已落盘用量（--json 机读；NAO_USAGE_WARN_COST 超阈提示）
.pi/nao-fleet.sh workbench acceptance T650              # PM 验收汇总：检查表 + 评论草稿 + workflow 契约 + 证据提交态（只读；--json 机读）
.pi/nao-fleet.sh workbench acceptance T650 --json       # 同上机读版（schema:1 单个合法 JSON）
.pi/nao-fleet.sh workbench stale --all                 # 按 .nao-fleet/collaborations.yaml 逐仓只读聚合本地 stale
.pi/nao-fleet.sh workbench draft dispatch T650 rd-infra # 立项/开工卡/派单草稿（issue|kickoff|dispatch，只读 stdout）
.pi/nao-fleet.sh workbench draft acceptance-comment T718 # PM 验收评论草稿（逐 AC/门禁/证据/归档/Closes/固定末句，只读 stdout）
.pi/nao-fleet.sh workbench draft release-notes T650 0.62.0 # 发版说明草稿（上一 tag..HEAD，只读 stdout、状态待核验）
.pi/nao-fleet.sh workbench draft feedback [T650]     # 机制反馈 Issue 正文只读草稿（对齐机制模板；可选任务号；源仓读 feedback.source_repo，默认 Nathan3303/nao-fleet）
.pi/nao-fleet.sh workbench release prep T650           # 发布前核对：发版说明 / 版本 / PR / 门禁 / 归档 + notes 用户正文核对（只读）
.pi/nao-fleet.sh workbench release verify 0.57.0       # 发布后核验：按 .nao-fleet/config.yaml 的 release.kind（只读）
```

完整参考（含验收证据提交态 `qa_evidence`、门禁证据 `gates_evidence`、canonical「门禁结果」行与回退规则、验收评论草稿 `draft acceptance-comment`、发版说明草稿 `draft release-notes`、机制反馈草稿 `draft feedback`、`release prep` 的 notes 用户正文核对口径、退出码、状态标记与示例）见 [PM 工作台命令（文档站）](apps/document/content/reference/workbench.md)。

`tasks brief <任务号>` 末尾的 `## 模板与门禁` 段给出该任务 workflow 的必交产物、门禁与模板指针（指针统一 `$NAO_SKILLS/.agents/templates/...`；模板见 `$NAO_SKILLS/.agents/templates/task/kickoff.md.example` 与 `$NAO_SKILLS/.agents/templates/discussion/notes.md.example`，未声明/未知类型保持旧口径提示）。 `tasks brief <任务号> [--role <角色>]` 末尾还会附 `.nao-fleet/taste/` 的生效偏好 `## Taste（长期偏好；候选不生效）`（无 taste 时零新增输出，详见[文档站 Taste 页](apps/document/content/advanced/taste.md)）。

**`tasks ready|blocked --json` 字段（`schema: 1`）**：`schema`（固定 `1`）· `mode`（`ready` / `blocked`）· `items`（每项含 `id` / `title` / `status` / `owner` / `branch` / `path` / `workflow` / `blocking`）；`workflow` 读任务目录 `workflow.txt` 首行去空白，未声明或读不到为「未声明」；`blocking` 为阻塞项数组，每项 `{ id, status }`，`ready` 恒为 `[]`。无 `--json` 时文本输出逐字不变；`--json` 只允许放在 `ready` / `blocked` 子命令之后，其它组合给用法错 `rc=2`。

**`acceptance --json` 字段（`schema: 1`，与文本版同事实；`$NAO_SKILLS/.agents/scripts/nao-fleet.sh` 为同一脚本的包内路径）**：`task` · `workflow`（`status`/`type`/`artifacts`/`gates`/`missing`/`line`）· `workflow_type` · `artifacts`（`name`/`status`/`present`）· `gates`（`name`/`status`）· `gates_line` · `gates_evidence`（每 gate `status`/`value`/`source`/`file`/`line`/`raw`） · `pr`（`number`/`state`/`draft`/`mergeable`/`closes`/`summary`/`lines`）· `branch`（`current`/`task_branch`/`unpushed`/`workspace`/`summary`/`lines`）· `archive`（`task_idx`/`task_archive`/`summary`）· `qa`（`line`/`summary`/`exit`/`pass`/`skip`/`degrade`/`note`/`fail`）· `qa_line` · `qa_summary` · `qa_evidence`（`status`/`sha`/`head`/`changed_files`/`changed_files_total`/`note`/`line`） · `acs`（`id`/`text`）· `ac_lines` · `ac_draft` · `usage`（`summary`/`line`，可选 `calls`/`tokens`/`cost`/`state`）· `usage_summary` · `draft`。缺文件或离线/未核项如实标「未核」「未核（离线）」「无记录」，不伪造通过（`draft` 是可粘贴验收评论草稿全文）。

**`workbench stale --all` 示例**（在调用方仓根执行，读 `.nao-fleet/collaborations.yaml` 的 `repos` 逐仓只读聚合本地 stale 并按仓分组：无残留仓打「无残留」、缺路径仓标「未核（路径不存在）」、无联动仓提示「无联动仓」；不跨仓调 `gh`、不写文件，离线可用）：

```bash
.pi/nao-fleet.sh workbench stale --all
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench stale --all
```

角色名可以写**别名**或规范名，两者等价：`arch` 就是 `arch-designer`，`infra` 就是 `rd-infra`。上例混着写也照常拉起。完整别名见 `.agents/roles.yaml` 或 `nao-fleet.sh --help`。

**停电、崩溃、会话全没了之后**：`.pi/nao-fleet.sh tasks status` 会逐个任务去看代码仓库，告诉你各自改到第几个提交、最后修改是什么时候；`tasks brief <任务号>` 还原目标/决策/下一步；`logs --audit` 看最近的会话审计事件；需要接着跑某个任务时用 `ensure --resume --task <任务号> <角色>`。各子命令的用法用 `.pi/nao-fleet.sh tasks -h` / `.pi/nao-fleet.sh logs -h`。

命令记不全没关系：`nao-fleet.sh -h` 只列一级命令（每条一句话），`nao-fleet.sh <命令> -h` 给出该命令的用法与可直接粘贴的示例（例如 `nao-fleet.sh logs -h`）。

命令记不全也没关系——**可以直接用自然语言跟 PM 说**，PM 会加载对应的操作 skill：说“T650 现在卡在哪”“把这个任务的现场恢复一下”“验收过了，进合并队列”，它会查任务 brief、依赖、worktree、会话记录与合并队列，再给出动作或草案。

会话名形如 `pm`、`qa2`、`rd-be`：重名时自动加数字后缀，槽位范围 `2..99`，`>99` 或 `1` 直接报错。**名字里不含仓库位置**——绑定单位是 herdr workspace（herdr 里的工作空间，一个仓一个）。

**TUI 形态下**两个仓各跑各的、不撞车。**桌面 app 形态（`NAO_TERMINAL=app`）终端名字全局唯一**，两个仓同时起同名角色会报 `name_taken`，需要给第二个仓让号（`pm2`…）。跨仓发消息时用会话 id，不要用名字。

会话命名、任务派生、多仓细节见 [docs/INSTALL.md](docs/INSTALL.md)「会话命名与多仓」。

**多仓编队（可选）**：在仓根写 `.nao-fleet/collaborations.yaml`，内容就是「联动仓短代号 → 路径」的映射（`repos` 列表，可选 `version` / `description` / `default_branch`）。之后可以把角色派到联动仓干活，仍住在同一个 workspace。用法是 `ensure rd-be@api`，其中 `@api` 是「去哪个仓干活」的选择符，不是名字的一部分。旧写法 `slug:` 已弃用，读到只提示、不生效；旧路径 `.agents/fleet.yaml` 仍可读但会打一行弃用提示（请迁移到 `.nao-fleet/collaborations.yaml`，两者并存以新路径为准）。不写这个文件，行为与以前完全一致。详见 [docs/INSTALL.md](docs/INSTALL.md)「联动仓 manifest」。

然后在 **PM 会话里说需求**就行，剩下的它自己流转。大概长这样：

```text
你：想加个「导出 CSV」功能
PM：问几个问题 → 给出需求说明 + 优先级 + 开工确认卡
你：开工
PM：拉起缺的角色 → 让 qa 先写用例 → 指派给 rd-be
rd-be：（做完）[T1] done | 测试：npm test exit=0 128例/0红 | PR #12     ← 数字随你的项目变
PM：在 PR 核验收标准并评论 → 验收通过（授权合并）→ rd-be 压成一条提交合并 → 归档 → 回收临时会话
```

每个任务完成后，`.nao-fleet/` 里都会留下痕迹（需求说明、任务状态、brief、回执与验收记录），不依赖聊天记录。所以会话聊久了可以直接重开，不会丢事。

## 七个角色

| 角色 | 帮你干什么 |
| --- | --- |
| 产品经理 | 澄清需求、调研同类产品、写需求说明、定优先级、派活、验收、归档、管 Issue 与发版。唯一的调度者，不写代码、不合并 |
| 架构师 | 技术选型与方案评审，出决策记录，评影响面 |
| UI/UX 设计师 | 信息架构、交互流程、视觉规范、状态与断点、可用性与无障碍。没有原型工具时交文字规格，不阻塞 |
| 前端 / 后端研发 | 各自实现，写完自己跑测试再回执 |
| 工程基座 | CI、构建与发布工具、脚本与护栏、依赖升级、仓库治理 |
| 测试工程师 | 按验收标准出用例、跑门禁、报缺陷 |

不想要哪个角色，删掉对应文件即可。只留 PM 加一个研发角色也能跑。

## 自然语言配置与操作

你负责描述**舰队要怎么运转**，PM 负责翻译成配置和动作。包内随带了 4 个舰队操作 skill，PM 会按需加载：

- **`nao-fleet-customize`**：用自然语言新增/修改 workflow、角色、角色卡覆盖、overlay 或项目配置。流程固定为：澄清 → 草案与 diff → 你确认 → 写入 `.nao-fleet/` → `check`。
- **`nao-fleet-workflow`**：选择并执行 `feat` / `fix` / `iteration` / `docs` / `chore` / `refactor` 或自定义 workflow，核对角色、产物、门禁与 `allow_code`；`iteration` 只产出讨论/调研，不改代码。
- **`nao-fleet-task-runtime`**：操作任务现场：brief / memory、依赖、worktree、`ensure --task` / `--resume`、audit 日志与本地合并队列。
- **`nao-fleet-release`**：准备版本号、release notes、文档同步、门禁、tag / GitHub Release，并在发布后核验 npm `latest` 与 `dist.integrity`。

可以直接对 PM 说：

```text
给我加一个 security-review workflow，pm / arch-designer / rd-be / qa 参与
新增一个只读角色 data-reviewer，只允许 read,grep
T650 现在做到哪了？被谁卡住？
把 T650 的现场恢复一下，接着上次的后端会话
准备下一个版本的发版
```

**边界**：配置变更先给草案并等你确认，不会静默覆盖已有 overlay；PM 只写 `.nao-fleet/` 下的声明式配置和任务文档，`hooks/*.sh`、`.agents/scripts/`、`.agents/common/` 等可执行代码交给 `rd-infra`；`npm publish` 始终由你在本地执行。

## 项目自定义（Overlay）

内置六类 workflow：`feat`（T）、`fix`（T）、`iteration`（D，仅产出讨论/调研，不改代码）、`docs`（T，纯文档/文案/文档站内容，不含产品代码行为变更）、`chore`（T，维护/发布准备/配置迁移/台账清账，无产品行为变更）、`refactor`（T，结构改造，不改外部行为）；项目 overlay 可按类型覆盖或新增。

不想 fork 机制包时，可以在仓库里放一层项目级 overlay（随 Git 提交，不写时行为不变）：

```text
.nao-fleet/overlay/
├── roles.yaml       # 自定义/覆盖角色；可设 card / description / base / tools
├── workflow.yaml    # 任务类型：roles / artifacts / gates
├── hooks/           # task.beforeLand.sh / task.afterLand.sh
├── prompts/         # 覆盖角色卡（同相对路径整文件替换）
├── checklists/      # 覆盖检查清单
├── templates/       # 覆盖文档模板
└── skills/          # 项目技能（校验与引用）
```

```yaml
# .nao-fleet/overlay/roles.yaml
version: 1
roles:
  security-reviewer:
    card: prompts/security-reviewer.md
    tools: read,grep
    base: custom
  pm:
    card: prompts/product-manager.md
    base: override
```

```yaml
# .nao-fleet/overlay/workflow.yaml
version: 1
types:
  feat:
    description: 新功能开发流程
    roles: [pm, arch-designer, rd-be, qa]
    artifacts: [kickoff.md, prd.md, qa-verify.md]
    gates: [qa-verify.md]
```

- `tasks workflow <类型>` 查看有效流程（如 `tasks workflow feat`）。
- `tasks workflow --validate` 只读校验内置 + overlay workflow 契约：合法输出 `workflow 校验：OK（<N> 类型）`；未知 gate 仍 rc=0 并逐条 `⚠ <类型> · gate=<gate>：未知 gate（acceptance 将标未核（人工）；已知：<列表>）`（`check` 同步 warn-only、不计 warn/不改 rc；`workbench acceptance` 仍标 `未核（人工）`）；结构错/解析错/重复 artifact·gate rc=1；`--validate` 混用类型或多余参数 rc=2。已知 gate：`qa-verify.md` / `check` / `docs-build` / `repro` / `regression-test` / `options-and-tradeoffs` / `recommendation` / `open-questions`；`artifacts` 允许自定义文件名，仅要求非空且不重复。
- `.nao-fleet/overlay/hooks/task.beforeLand.sh` / `task.afterLand.sh` 分别在 `tasks land --next` / `--done` 前后执行；失败阻断并记入 `.nao-fleet/local/hooks.log`。
- overlay 的角色 `tools` 会转成 pi `--tools` 参数；不写则保持宿主默认。
- 禁止覆盖 `scripts/`、`common/` 和宿主协议；`check` 会校验路径、符号链接、顶层目录和角色卡边界。

## 常见问题

**会改我的代码库吗？** 只新增三样：项目根 `AGENTS.md`、`.pi/.gitignore`（把本机声明挡在版本控制外）、入口 `.pi/nao-fleet.sh`。版本声明 `.pi/settings.json` 只在你本机、不进仓库。角色卡、清单、技能这些机制文件都在依赖包里，不铺进你的仓库。原有文件不动；已有 `AGENTS.md` 时是合并追加，不覆盖。

**除了 pi，能配别的编程 Agent 吗？** 不能。机制文件本身是 Markdown，别的工具理论上读得懂。但派活、回执、回收全依赖 pi 和 pi-intercom，其他 Agent 不在支持范围内。

**它会在 GitHub 上开 PR 吗？** 会。每个需求一条分支、一个 PR，早早开成草案让检查先跑。你确认验收后，由研发角色把分支压成一条提交再合并，main 上只留 1 条可读提交。没有远端或 `gh` 时降级为本地分支，流程不变。

**跑完的会话要留着吗？** 任务临时开的会话（派生会话）验收完就回收：`nao-fleet.sh close --task T1 rd-be`。它按会话记录里的任务号精确匹配，旧名 `rd-be(T1)` / `rd-be-T1` 仍能被识别和回收。常驻角色留着复用。`nao-fleet.sh status` 会提示哪些是残留。目标在别的项目里也能回收；定位不到时**非 0 退出并打印诊断**，不会假装已回收。

**为什么需要终端后端？** 舰队要把 7 个角色会话放进终端，还要能可靠地「找回来」和「收掉」。

- 唯一后端是 herdr。每个角色一个 tab，身份靠结构化事实判定（终端窗格标签 + agent 状态），不依赖终端标题。需要 `herdr integration install pi`，命令要在 herdr 的终端窗格里执行。
- tmux 后端已在 v0.28.0 移除。`NAO_TERMINAL=tmux` 会 **rc=2 并给一行指路**，不会静默按 herdr 跑。还需要 tmux 的话，把旧包 `@nathan33/nao-skill` pin 回 `≤0.27.x`；新包 `nao-fleet` 从 0.37.0 起没有这个后端。
- **不会自动回落**：静默换后端会让同一条命令在不同机器上跑出不同结果。所以移除时也选了明确报错，而不是悄悄换掉。

**它会自己上网查吗？** 会，但有分工。产品经理查同类功能的产品形态（功能点、属性、视图、协作方式）；架构师对照业界成熟的架构模式。两者都要把来源和「适不适用于本项目」写成文件放在 `docs/research/`，抓来的网页内容不进聊天记录。技术选型仍只由架构师定。

**装完之后项目里多了什么？**

```text
你的项目/
├── AGENTS.md              # 项目级约定（PM 维护，AI 每次都会读）
├── .github/               # PR 模板（PM 建，GitHub Flow 用）
├── .pi/
│   ├── settings.json      # 记录机制包锁定的版本（本机声明，不进仓库）
│   ├── npm/               # pi 把机制包物化在这里（pi 自建 gitignore，不提交）
│   └── nao-fleet.sh       # 转发入口（软链）：自动定位包内机制并转发
├── .nao-fleet/            # 任务文档：task-idx / task-archive / tasks / epics / discussions
│   ├── overlay/           # 可选项目覆盖层：roles.yaml / workflow.yaml / prompts / checklists / templates / skills / hooks
│   └── local/             # gitignored 本机状态（worktree 映射、合并队列）
└── （可选）.agents/skills/ # 项目自定义技能（舰队机制不铺进你的仓库）
```

## 从旧版升级

**仓名和包名变了。** 2026-11-27 起，仓名从 `nao-skills` 改成 `nao-fleet`。npm 包名同样是 `nao-fleet`，旧包 `@nathan33/nao-skill` 已停用，安装时会看到迁移提示。装法随之改成 `pi install --local npm:nao-fleet`。

**命令路径变了**：下游统一用 `.pi/nao-fleet.sh`（旧版 `.agents/scripts/nao-fleet.sh` 已废弃）；文件名仍是 `nao-fleet.sh`，调用方式不变。存量仓跑一次 `npx nao-fleet migrate` 即可。

**从 0.42.0 起，机制包声明与入口不进你的仓库**：`npx nao-fleet init` 会在 `.pi/.gitignore` 不存在时创建它（已存在则零写入），把 `.pi/settings.json` 与 `.pi/nao-fleet.sh` 挡在版本控制外。存量仓做一次两步迁移，之后升级不再产生提交：

```bash
npx nao-fleet init                   # 建 .pi/.gitignore（已存在则跳过）
git rm --cached .pi/settings.json    # 仅移出 Git 索引，文件仍在本地
```

**herdr 默认会话不需要命名**：默认会话的 pane 不导出 `HERDR_SESSION`，命令会自己按默认会话处理；只有你显式用 `herdr --session <名>` 开的命名会话才带会话名。

**安装器命令有两个名字。** 主名 `nao-fleet`（如 `npx nao-fleet init`），兼容别名 `nao-skill`。两者指向同一个文件，旧名一个版本后弃用。

**包根变量也有两个名字**：`NAO_FLEET`（新，优先）和 `NAO_SKILLS`（兼容别名，一个版本后弃用）。两者同时存在时以 `NAO_FLEET` 为准。

## 随包技能

装上机制包后，除了 7 个角色，还随包带这批技能（`pi` 按需自动加载，不用手动放文件）：

- **`nao-fleet`** / **`user-guide-writing`**：舰队自身的用法与面向普通用户的文案规范
- **`nao-fleet-protocol`**：宿主无关协议入口（角色 / 闭环 / 指针）；无 system prompt 注入的宿主用 `nao-role-prompt.sh` 首条读卡
- **`nao-fleet-customize`**：PM 用自然语言改 `.nao-fleet/config.yaml` / `overlay/` / workflow / 角色；先草案确认，再落盘并 `check`
- **`nao-fleet-workflow`**：按 `feat` / `fix` / `iteration` / `docs` / `chore` / `refactor` 或自定义 workflow 执行交付契约（产物 / 门禁 / D-only）
- **`nao-fleet-task-runtime`**：任务 brief / memory / 依赖 / worktree / 会话恢复 / audit / 合并队列操作协议
- **`nao-fleet-release`**：发版准备、release notes、门禁、tag/Release 与 npm 发布后核验（`npm publish` 仍由用户执行）
- **`nao-fleet-product-brief`**：PM 专属；首次接手或更新产品方向时先采集仓内事实、缺口向用户提问，确认后产出 `.nao-fleet/product.md`（不编造）
- **`frontend-design`** / **`brand-guidelines`**：前端视觉方向与品牌规范
- **`grill-me`**：开工前把需求拷问到边界清楚（一次一个问题）
- **`doc-coauthoring`**：文档协作（先对齐结论再落笔）
- **`architecture`**：ADR 写作与系统设计评审
- **`api-designer`**：REST / GraphQL 资源建模与 OpenAPI
- **`webapp-testing`**：浏览器端测试编排

来源与许可见 `.agents/skills/README.md`（外部技能逐条登记上游仓与 commit）。

## 想深入

| 想看什么 | 去哪看 |
| --- | --- |
| 完整安装手册：CodeGraph 资源占用、按需角色 `--card`、herdr 后端与迁移、老项目迁移、CI / 离线、完整性判据 | [docs/INSTALL.md](docs/INSTALL.md) |
| 整体架构、分层与设计取舍 | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| 派活 / 回执 / 忙闲与回收规矩 | `$NAO_SKILLS/.agents/common/intercom-protocol.md` |
| 输出格式与回执红线 | `$NAO_SKILLS/.agents/common/output-format.md`、`$NAO_SKILLS/.agents/checklists/comm-templates.md` |
| 角色怎么定义 | `$NAO_SKILLS/.agents/prompts/*.md` |
| 各角色的红线与交付清单 | `$NAO_SKILLS/.agents/checklists/*.md` |
| 工具命令 | `bash .pi/nao-fleet.sh --help` |
| 项目自己的约定 | 项目根 `AGENTS.md` |
| 长期偏好记忆（taste）与候选转正 | [Taste 决策习惯记忆（文档站）](apps/document/content/advanced/taste.md) |

`$NAO_SKILLS` 指机制包的根目录，也就是 npm 包 `nao-fleet` 的安装位置；会话里 fleet 会自动注入这个变量。

想**本地起文档站**：先跑一次 `npm install --prefix apps/document` 装依赖（独立私有包，不进发布包）。之后用 `npm run docs:dev` 预览，用 `npm run docs:build` 构建。站点的内容与用法以[官网](https://nathan3303.github.io/nao-fleet/)为准。

## 为什么它省 token

聊 AI 的钱花在「它每轮要读多少字」。所以每张角色卡只留最硬的规矩，细节放到用到时才读的文件里。任务状态写在 `docs/` 而不是聊天记录里，会话重开先读文件恢复状态。查代码用 CodeGraph 索引一次拿到相关代码块（**可选**，不装就回退到 grep 加行段读取）。

一句话概括定位：这是在给 AI 做「上下文工程」——决定每个会话该看到什么、不该看到什么；在这之上再叠多会话协作和交付纪律。它自己不跑 AI，产出的是给 AI 读的 Markdown。

## 设计技能与致谢

设计方法吸收了 `oil-oil/oil-ui`、`gustavo-henriq/antislop-ui-ux-skill` 与 [heydamir/unslop](https://github.com/heydamir/unslop) 的思路（unslop 作者 Damir Sokolovsky，CC-BY-4.0）。本仓只取方法、用中文重写，未复制其文本、图片或脚本（访问日期 2026-11-24）。

`.agents/skills/frontend-design/SKILL.md` 来自 [anthropics/skills](https://github.com/anthropics/skills/tree/main/skills/frontend-design)，条款见其 `LICENSE.txt`。

## License

MIT © 2026 Nathan Lee
