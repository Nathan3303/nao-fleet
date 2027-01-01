# AGENTS.md — nao-fleet（nao 机制包根）

> 本仓即 nao 机制包本身：`$NAO_SKILLS` 指向这里，项目安装侧只有入口软链。维护人：PM。
> **本文件只写「本仓作为项目」的属性与约束。机制条款（角色职责 / 流程 / 红线细则）一律落 `.agents/`，本文件只给指针** —— 双写即漂移源。

## 项目属性

- **仓库结构**：`.agents/`（机制单一事实：prompts 角色卡 · checklists 清单 · skills 技能 · common 协议 · roles.yaml · templates 骨架）· `bin/`（CLI 与 shim）· `docs/`（任务目录 / prds / adr / reports / research / releases）· `tests/`（回归用例）· `apps/document`（文档站）
- **技术栈**：shell（`.agents/scripts/nao-fleet.sh` + `fleet/lib/*`）+ Node/TypeScript（`bin/` CLI、npm 包 `nao-fleet`）；运行时零网络。
- **命令**：机制体检 `bash .agents/scripts/nao-fleet.sh check`（rc=0 才可开工）· 测试 `npm test`（**只归 QA 执行**，口径见 `@.agents/common/output-format.md`）· 代码定位走三段阶梯（`@.agents/skills/codegraph.md`，禁整文件读）
- **环境**：`NAO_SKILLS`（兼容别名 `NAO_FLEET`）必须指向本仓根；跨仓调用用 `"$NAO_SKILLS/.agents/scripts/nao-fleet.sh"`

## 项目约束（红线，细则看指针）

- **仅 pi 宿主**：只支持 pi ≥1.4.0，终端后端只有 herdr（TUI 默认 / desktop app 走 `NAO_TERMINAL=app`）。**不为 Claude Code / Codex / Cursor 等做适配、shim 或兼容承诺**；需要时按「新增宿主」立项。用户可见边界在 `README.md`「前置环境」。
- **测试执行只归 QA**：分工与全量时机口径单源在 `@.agents/common/output-format.md`「测试执行只归 QA」；本仓附加一条：**全量放批次收尾/发版前跑，验收轮不跑**。
- **零敏感值**：仓库内禁 token / 私钥 / 绝对家目录路径；提交前 grep 复核（rd-infra 红线）。
- **幂等**：脚本 / 迁移 / 安装器连跑 2 次 effect=0 且 rc=0；守卫改动带失败演练（口径见 `@.agents/checklists/rd-infra.md`）。
- **维护型动作**：外部命令 / 依赖 / 环境类 = `M<YYYYMMDD>-<slug>` 任务，`exit 0` 不算完成，逐条归口（协议 `@.agents/skills/task-completion.md`）。
- **Git 流程**：一需求一分支，`wip(<编号>):` 小步提交 + 路径级暂存；**PM 验收通过后由 RD 在 PR 上 squash 合并**；禁直推 main、禁 PM 亲自合并；文档随任务 PR（细则 `@.agents/skills/github-flow.md`）。
- **发布与仓库治理**：PM 负责 Issue / PR 验收 / tag / release / `.github/` 模板（`@.agents/skills/github-flow.md`）；发版说明写法 `@.agents/common/release-notes.md`（含 npm 发布成功判据）；已 push 的 tag 不删（改发下一个 PATCH）。
- **角色卡版本纪律**：改 `.agents/prompts/<card>.md` 必须 bump `version` + 更新 `updated` 并广播（细则 `@.agents/README.md`）。
- **需求确认方式**：拍板用 ask-me（门槛见 PM 卡 §一·bis C），澄清用对话；用户消息出现 `ask-me` / 「用选择框」即触发且不占名额。

## 与 nao 机制衔接

- 角色清单与别名：`@.agents/roles.yaml`（唯一事实；卡片 frontmatter 须一致，`check` 校验）
- 产品基线：`.nao-fleet/product.md`（PM 维护；迭代/PRD 前先读，由 `nao-fleet-product-brief` 产出）
- 联动仓清单的事实源 = 各仓 `.nao-fleet/collaborations.yaml`（旧 `.agents/fleet.yaml` 兼容可读、弃用 warn；本文件与角色卡只给指针；写法见 `docs/INSTALL.md`「联动仓 manifest」）
- 终端后端与布局语义：`README.md`「前置环境」· `docs/INSTALL.md` · `.agents/common/intercom-protocol.md`
- 文档规范：`@.agents/checklists/deliverable-docs.md`（PRD / ADR / 报告 / 调研统一骨架）
- **机制内容审计（源头仓维护）**：用户 / PM 要求「机制内容审计 / 检查无引用或过期内容 / 清理机制注入内容」时读 `docs/mechanism-audit.md`（只读审计→报告→确认后另立任务；源头仓专用，不是随包技能，不进 npm 包 / 文档站；不做分支修剪）。
