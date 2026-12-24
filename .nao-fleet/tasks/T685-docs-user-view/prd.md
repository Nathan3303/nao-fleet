# PRD · 文档站改为用户视角路径并新增用户视角校验 app

- 任务：**T685**（Issue [#479](https://github.com/Nathan3303/nao-fleet/issues/479)）· 分支 `feat/479-docs-user-view` · 类型：docs / feat
- 状态：待确认 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户指出 T684 新页写成源仓视角；用户选定「全站同类一起改」+「加一个校验 app」）

## TL;DR

- **做什么**：把文档站里被当成用户仓路径的机制路径改写为用户视角（`$NAO_SKILLS/.agents/...` 或 `.pi/nao-fleet.sh`），并在 `apps/` 下新增用户视角校验 app。
- **给谁**：在下游自己仓里读文档站的用户。
- **成功标准**：`/skills` 页与全站同类写法不再把包内机制说成用户仓目录；新校验 app 跑通 rc=0，反例必红。
- **不做什么**：不改机制本体、npm 包结构或用户安装流程。

## 一、问题证据

- T684 新增的 `/skills` 页把 `.agents/skills/README.md` 与 15 份规程写成用户仓路径；而按 `docs/INSTALL.md`「装完之后项目里多了什么」，用户仓只有 `AGENTS.md`、`.pi/nao-fleet.sh`、`.pi/npm/` 与可选的项目自定义 `.agents/skills/`，机制都在 npm 包里（会话里 `$NAO_SKILLS` 指向包根）。
- 同类写法在全站还有其他处：`advanced/worktree.md` / `advanced/05-task-runtime.md` 的 `bash .agents/scripts/nao-worktree.sh`、`glossary.md` 的 `.agents/common/mailbox-protocol.md`、`host.md` 的 `.agents/hosts.yaml` 等。
- 反证（不是问题）：`.agents/fleet.yaml`（联动仓清单）、`.agents/prompts/<名>.md`（按需角色卡）、`.agents/skills/`（项目自定义技能）、`.agents/fleet-scope`（弃用提示）确实是用户仓内路径，不能一刀切改。

## 二、目标指标

- 文档站内「非用户仓、又没写成包内路径」的机制路径违规数：> 0（`/skills` 页 16 处 + 他页若干）→ 0（由新 app 判定）。
- 新校验 app：一条命令可跑；违规时退出码非 0 并逐条给 `文件:行`。
- 优先级结论：战略筛子通过；MoSCoW = Should；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 1 人天 = 2。

## 三、范围 / 非范围

- **范围内**：`apps/document/content/**` 全站同类改写（含 T684 的 `skills.md`）；`apps/` 下新增一个用户视角校验 app（独立小工程）。
- **非范围**：改 `.agents/` 机制本体或 npm 包结构 —— 理由：本次只是文档呈现与校验。
- **非范围**：改 `apps/document` 的构建脚本逻辑与现有检查脚本 —— 理由：新校验独立成 app，保持边界。
- **非范围**：改 `.agents/skills/README.md` —— 理由：它面向源仓维护者，视角本来正确。

## 四、用户场景

- **用户画像**：下游项目维护者，按安装文档装好 NaoFleet，在自己仓里读文档站。
- **关键路径**：读 `/skills` → 看到 15 份按需读规程给的是包内路径 `$NAO_SKILLS/.agents/skills/...` → 明白「这些不在我仓里，是包内的」→ 在会话里按需读。
- **维护者**：改动文档页后跑新校验 app，就知道有没有写回源仓视角。
- **状态清单**：文档页为静态；校验 app 两种态——通过（rc=0）/ 违规（逐条 `文件:行` + rc≠0）。

## 五、业务规则

- 用户仓内真实存在的 `.agents/` 内容只有四类：项目自定义技能 `.agents/skills/`（可选）· 按需角色卡 `.agents/prompts/<名>.md` · 联动仓清单 `.agents/fleet.yaml` · 弃用提示 `.agents/fleet-scope`。
- 其余机制文件（`scripts/` · `common/` · 扁平规程 · `checklists/` · `templates/` · `roles.yaml` · `hosts.yaml` 等）都在 npm 包内，文档写路径用 `$NAO_SKILLS/.agents/...`；用户能敲的入口是 `.pi/nao-fleet.sh`。
- 校验 app 的判定基准是「真实 `init` 出来的用户仓」而不是硬编码目录清单；确属用户仓路径但列不进清单的，走显式白名单且输出可见（不静默）。

## 六、NFRs

- **可回滚**：文档改写 + 新 app，单条 revert 可退。
- **零静默**：校验 app 违规必带 `文件:行` 与非零退出码。
- **兼容**：不改 `apps/document` 构建与现有门禁；新 app 独立运行、不新增外部依赖。
- **可复现**：新 app 在临时目录里生成用户仓夹具，不污染工作区。

## 七、AC

验证接缝候选：新校验 app 的命令 rc + `apps/document` 的 `build` / `check:links`（待 QA 确认）。

### 主路径

- **AC1**：Given 打开 `/skills` 页，When 查看来源说明与 15 份按需读规程表，Then 路径为包内写法（`$NAO_SKILLS/.agents/skills/...`），且页面明示这些不在用户仓内（读者在用户仓没有 `.agents/skills/` 也能看懂在哪）。

### 异常

- **AC2**：Given 某页出现裸写的机制路径（用户仓不存在、字面形如 `.agents/skills/<名>.md` 或 `.agents/scripts/...`、不带 `$NAO_SKILLS`），When 运行新校验 app，Then 退出码非 0 并逐条打印 `文件:行` 与命中路径。

### 边界

- **AC3**：Given 四类合法用户仓路径（`.agents/fleet.yaml` · `.agents/prompts/<名>.md` · 项目自定义 `.agents/skills/` · `.agents/fleet-scope`），When 运行新校验 app，Then 不误报。

### 负向闭环

- **AC4**：Given 把 `skills.md` 中 `$NAO_SKILLS/.agents/skills/pm-operations.md` 改回裸写，When 运行新校验 app，Then 必红并点名该行（QA 现场演练后恢复）。

### 设计一致性

- **AC5**：Given 全站改写完成，When 跑现有门禁（`check` · 文档站 `build` · `check:links`）与新校验 app，Then 全部 rc=0；且新 app 有一条文档化的用法/入口（`apps/` 下独立包，含说明）。

## 八、上线闭环

- **发布节奏**：PATCH —— 理由：文档修正 + 新增校验 app，无行为变更。
- **回滚**：`git revert <sha>` 单条 —— 文档与 app 一起回退。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；全量 `npm test` 归发版前。

## 九、变更治理

- **谁定**：PM；用户仓结构事实以 `docs/INSTALL.md`「装完之后项目里多了什么」与 `npx nao-fleet init` 实际产出为准。
- **怎么改**：新增机制路径时文档一律写 `$NAO_SKILLS/...`；校验 app 白名单变更须写明理由。
- **ADR**：不需要 —— 理由：文档口径与独立校验 app，无架构取舍。
