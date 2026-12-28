# PRD · 机制反馈闭环（workbench draft feedback + feedback.source_repo + 外循环口径）

- 任务：**T728**（Issue [#572](https://github.com/Nathan3303/nao-fleet/issues/572)）· 分支 `feat/572-t728` · 类型：feat
- 状态：已定稿 · 更新：2026-12-28 · Owner：PM
- 来源：对话结论（用户 2026-12-27「再迭代两个版本」= v0.65.0 第 1 单；主线延伸：机制沉淀与自迭代闭环的外循环）

## TL;DR

- **做什么**：
  1. **新增 `workbench draft feedback [<任务号>]`**（只读 stdout，绝不写文件/不调 gh/不发 Issue）：
     - 输出可直接作为 Issue 正文的机制反馈草稿，对齐 `.github/ISSUE_TEMPLATE/mechanism.md` 骨架：顶部 HTML 注释（提交前两件事：去重命令 `gh issue list -R <source_repo> --search "<关键词>" --state open`；用户确认提醒「本仓 issue 一律经该仓 PM 提交且须用户确认；worker 只能本仓内自行开单」；以及提交命令示例 `gh issue create -R <source_repo> --label mechanism --title "[机制] <一句话标题>" --body-file <file>`）＋六节：现象（期望 vs 实际）、复现（命令+真实输出代码块）、机制版本、影响面、环境、提交前自检；
     - 自动填充：`机制版本` 读机制包 `package.json` version（读不到 → `未核（无法读取机制版本）`/占位，不崩）；`环境` 的 OS 用 `uname -srm`（失败 → `<待填>`）；`pi 版本` 优先 `pi --version`（失败/不可用 → `<待填>`，不阻塞/不联网）；宿主行沿用模板 `herdr（TUI / app 联动仓）`；不得写绝对家目录路径/凭证/业务代码；
     - 可选 `<任务号>`：给了且任务存在 → 在「影响面」节首输出 `- 发现于任务 <T>（分支 \`<br>\`，提交 \`<sha短>\`；<标题>）`（取不到分支/提交则省略对应项）；任务不存在 → 按既有 draft 子命令未知任务口径（rc 用法错/提示，文档写明）；多余参数 rc=2；无任务号允许（直接起草）；
     - 源仓：读 `.nao-fleet/config.yaml` 的 `feedback.source_repo`，未配置默认 `Nathan3303/nao-fleet`（与 mechanism 模板一致）；top 注释与示例命令用该源仓；
     - `-h` / draft 子命令列表/未知子命令提示同步（保持 `workbench -h` ≤20 行）。
  2. **配置项 `feedback.source_repo`**（`.nao-fleet/config.yaml`，可选）：
     ```yaml
     feedback:
       source_repo: owner/repo
     ```
     - 默认 `Nathan3303/nao-fleet`；加载配置时校验格式 `owner/repo`（非空、恰一个 `/`、两侧仅 `[A-Za-z0-9_.-]+`、无空格）；非法值 fail loud（点名文件:行 + 期望格式；rc=1 与现有配置错误一致）；合法值供 draft feedback 使用；
     - 文档 `advanced/fleet-config.md` 字段说明与示例、`check` 行为；若配置加载/校验有对应 fixture 用例，补合法/非法断言。
  3. **外循环协议与源仓 triage 口径**（只加指针/摘要，单一出处）：
     - `.agents/skills/pm-operations.md`：在「发现者开单权/权限域」附近补「机制反馈外循环」：下游发现机制缺陷 → `workbench draft feedback [<任务号>]` 生成草稿 → 去重 → 用户确认 → PM `gh issue create -R <feedback.source_repo>` 提交（默认源仓可配）；未经确认不得提交跨仓/源仓 Issue；
     - `.agents/skills/mechanism-evolution.md`：外循环段补工具步骤与源仓 triage 口径（`mechanism` 标签 → 去重 → 立项三问/证据门槛 → D 讨论 / T 任务 / 关闭并回告；禁止自动跨仓提 Issue/自动改自身）；
     - `.github/ISSUE_TEMPLATE/mechanism.md`：顶部注释补一句可用工具生成草稿（对齐本模板；仍须用户确认）；
     - 文档站 `reference/workbench.md` 补 `draft feedback` 用法/示例/退出码/只读说明；`docs/INSTALL.md` / README 如列 draft 子命令或配置项则补一句。
- **给谁**：下游 PM/发现者（一键生成合规反馈草稿）、源仓维护者（收到同构高质反馈）；主线（机制沉淀与自迭代闭环外循环）。
- **成功标准**：本仓/夹具 `draft feedback` 输出对齐 mechanism 模板、自动字段正确（版本/OS/源仓/任务上下文）、只读零写入；`feedback.source_repo` 默认/覆盖/非法值校验正确；文档与实现逐字一致；用例 94 + 配置相关用例 + 96/62/06/95 + 文档站 + user-view-check 绿。
- **不做什么**：不自动提交 Issue/不调 gh 写/不联网；不改 `.github/ISSUE_TEMPLATE/mechanism.md` 的章节语义（只补工具提示）；不改 workbench 既有 draft 子命令行为；不改 workflow 定义/角色卡（不 bump）；不改历史任务/讨论/发布说明/product.md；不新增外部依赖。

## 五、业务规则

- draft feedback 只读：不写文件/不调 gh/不触网；`pi --version` 若耗时过长可跳过/超时降级为 `<待填>`；输出中不得出现 `$HOME` 展开后的绝对家目录路径（OS/版本字符串安全）。
- 输出正文 footer：模板已有 `**提交前自检**：只填机制命令与输出，不含下游业务代码、凭证、绝对家目录路径。` 保留；stdout 必须是纯 Issue 正文（不掺杂「以下为草稿」等非正文行；提示放 HTML 注释内）。
- 任务上下文：`<任务号>` 从 `.nao-fleet/task-idx.md` 取标题/分支（沿用 `tasks_index_parse`/既有 draft 查询方式）；分支/提交用现有 git 只读取（非 git/无分支省略）；未知任务错误文案与 rc 与既有 draft 子命令一致（参考 `draft issue` 等实现，测试断言逐字对齐参考页）。
- 配置：`feedback.source_repo` 解析放 `config.sh`（其它顶层键处理风格）；非法即加载报错（与其他配置校验一致，check 报错/命令退出）；不得与旧 `.agents/fleet.config.yaml` 兼容逻辑冲突。
- 新增函数同步 `.agents/scripts/fleet/functions.txt`（case 06 守恒，当前 377）；用例放 `tests/t4/cases/94-workbench.sh`（draft feedback 各态 + 只读 + 变异）与配置相应用例（找现有 config 校验用例，如无则最小合适位置并说明），必要时同步 96/62/06。
- 失败演练/变异至少 2 组（去掉只读/写文件或漏模板关键节 ⇒ 断言红；去掉源仓配置/默认值 ⇒ 断言红）。

## 七、AC

验证接缝候选：`--case 94` + 配置相应用例 + `--case 96` + `--case 62` + `--case 06` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given `workbench draft feedback`（无任务号），When 运行，Then stdout 为可直接作 Issue 正文的草稿：顶部注释含去重命令（`gh issue list -R <source_repo> --search`）+ 用户确认提醒 + 提交示例（`gh issue create -R <source_repo> --label mechanism`）；六节齐全（现象/复现含命令与输出代码块/机制版本=机制包版本/影响面/环境含 OS 与 pi 版本占位或实测/提交前自检）；无真实凭证/绝对家目录；只读前后 `git status` 不变、不调 gh 写；`--case 94` PASS（精确数字）。

### 异常

- **AC2**：Given `feedback.source_repo: owner/repo` 配置，Then draft/提交示例/去重命令用该源仓；未配置 → 默认 `Nathan3303/nao-fleet`；非法值（空/多斜杠/空格/非法字符）→ 加载失败点名文件行与期望格式（rc=1/与现有配置错误一致）；Given 传 `<任务号>`（存在/不存在）、多余参数，Then 合理输出/既有 draft 用法错口径 rc 与文档一致；无 pi 命令/git 时降级不崩；`--case 96`/配置用例 PASS。

### 边界

- **AC3**：Given 文档/协议，When 查看 `pm-operations.md`、`mechanism-evolution.md`、`.github/ISSUE_TEMPLATE/mechanism.md`、`reference/workbench.md`、`fleet-config.md`、README/INSTALL，Then 工具用法/配置字段/外循环步骤/源仓 triage/用户确认红线与实现逐字一致；用户视角 `$NAO_SKILLS`；user-view-check rc=0；文档站 build/check:links rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 94` / 配置用例 / `--case 96` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；变异 ≥2 组通过；functions.txt 守恒；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有 draft/acceptance/stale/release 输出与 rc 不回归（只增 feedback 子命令与配置项）；PR 正文含「文档同步」节与 `Closes #572`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 随 v0.65.0。
- **回滚**：revert 本 PR（无数据迁移；只读草稿 + 可选配置）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；输出文案/错误文案由 RD 按实现对齐并写入参考页。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 workbench 只读与配置约定。
