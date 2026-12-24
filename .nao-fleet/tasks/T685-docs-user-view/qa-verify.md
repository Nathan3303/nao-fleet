# QA 验收报告 · T685 文档站用户视角路径与校验 app

- 状态：已定稿 · 更新：2026-12-24 · Owner：qa
- 指针：PRD `.nao-fleet/tasks/T685-docs-user-view/prd.md` §五 / §七 AC1–AC5 · 交付提交 `c958056` · 分支 `feat/479-docs-user-view`
- 结论：**放行**（AC1–AC5 全 PASS；已知残留：无阻塞项）

## 一、范围与不测

- 测：AC1–AC5 逐条核对（`/skills` 页来源说明与 15 份按需读规程、全站同类裸写机制路径改写、四类合法用户仓路径不误报、新校验 app 判定逻辑与反例闭环）；门禁 `check` · 文档站 `build` · `check:links` · 新校验 app（`node` 与 `npm run check` 两个入口）。
- 不测：全量 `npm test`（按项目 AGENTS.md「全量放批次收尾/发版前，验收轮不跑」及 PM 派单说明）；未改 `.agents/` 机制本体与 `apps/document` 构建/检查脚本，不重复做机制/站点功能回归。
- 接缝确认：同意 PRD 候选接缝 `新校验 app 命令 rc` + `apps/document` 的 `build` / `check:links`；并加跑 `check` 静态体检。
- 三身份核对：数据通道 = 只读仓库文件 + 临时目录夹具，无跨进程业务数据传递（`check.mjs` 以 `spawnSync` 跑真实 `init` 并读其产出文件，见下）；各态断言 = 静态文档 + 独立校验命令，判据 = rc 与 `文件:行: 命中路径` 输出（AC2/AC4 覆盖违规态、AC3/门禁覆盖正常态，环境错误 rc=2 已实测）；作用域+变异 = 断言作用域为文档站 `content` 逐页逐行 + 新校验 app 判定，变异自证 = AC4 反例必红、恢复必绿。

## 二、环境与命令（逐字）

- 环境：HEAD `c958056`，分支 `feat/479-docs-user-view`，工作区静默（`git status --short` 为空）。
- ① `bash .agents/scripts/nao-fleet.sh check` → `rc=0`，输出：`check: OK · roles=7 · files=125`（含 codegraph 齐备；生效后端 `NAO_TERMINAL=app`）
- ② `npm run build --prefix apps/document` → `rc=0`，输出：`build complete in 3.98s.`，产出 `apps/document/.vitepress/dist/skills.html`（含 `$NAO_SKILLS/.agents/skills/pm-operations.md` 等包内路径）
- ③ `npm run check:links --prefix apps/document` → `rc=0`，输出：`✓ AC7 通过：扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件（前缀与文件成对）`
- ④ `node apps/user-view-check/check.mjs` → `rc=0`，输出：`✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）`；判定基准：真实 init 夹具（临时目录）产出 `24` 项用户仓路径，其中 `.agents/` 下 `0` 项（机制不在用户仓）；白名单 4 条逐条可见。
- ⑤ `npm --prefix apps/user-view-check run check` → `rc=0`，输出同上（同为扫描 `37` 个文件、夹具 `24` 项、`.agents/` 下 `0` 项）。
- ⑥ `node apps/user-view-check/check.mjs --verbose apps/document/content/skills.md` → `rc=0`，夹具清单实测含 `AGENTS.md`、`.pi/nao-fleet.sh`、`.pi/settings.json`、`.nao-fleet/config.yaml` 等 `24` 项，无任何 `.agents/` 项。
- 文件面核对：`apps/document/content` 共 41 个文件，其中可扫描文本 `37` 个（其余 4 个为 `public/` 下 png/svg/jpg/webp 图片），与 app 输出 `37` 一致；交付提交仅改 `apps/document/content/**` 9 页 + 新增 `apps/user-view-check/`（`package.json` / `check.mjs` / `README.md`），未触碰 `.agents/`、`apps/document/scripts/`、`package.json` 的 `pi.skills`。提交新增行敏感值扫描无 `/home/`、token、私钥等命中。

## 三、逐 AC 结果

- **AC1 PASS**：`skills.md:10` 明示「这些随包内容都在 npm 机制包内，**不在你的项目仓里**：会话里 `$NAO_SKILLS` 指向机制包根目录，下面列出的路径都相对包根；你在项目仓里只有可选的 `.agents/skills/`（自己写的技能），没有这些机制文件」；来源说明改为包内 `$NAO_SKILLS/.agents/skills/README.md`；`skills.md:129` 再次明示 15 份按需读规程「**不在你的项目仓里**」；按需读规程表 `grep -c '^| \`$NAO_SKILLS/\.agents/skills/'` = `15`（`pm-operations`/`pm-routing`/`pm-to-spec`/`github-flow`/`research`/`task-completion`/`design-loop`/`uiux-design`/`test-design`/`codegraph`/`commit`/`parallel-dev`/`arch-patterns`/`frontend-ddd-details`/`backend-ddd-details`），构建后的 `dist/skills.html` 也含该包内路径。
- **AC2 PASS**：构造临时页（含 `.agents/scripts/nao-worktree.sh`、`.agents/skills/pm-operations.md`、`.agents/common/mailbox-protocol.md`、`.agents/roles.yaml`、`.agents/skills/nao-fleet/SKILL.md`）运行 `node apps/user-view-check/check.mjs <tmp>/illegal.md` → `rc=1`，逐条打印 `文件:行: 命中路径` 5 条（行 2–6，含路径与原因，如 `illegal.md:3: .agents/skills/pm-operations.md — 包内扁平按需读规程（机制路径）`）。代码核对：`classifyPath` 默认 `{ allowed: false }`（fail-closed），仅真实 init 夹具命中或显式白名单放行；扁平 `.agents/skills/<名>.md` 与包内随包技能目录名（读 `.agents/skills` 实际目录名判定）均不豁免。
- **AC3 PASS**：真实文档站扫描 `rc=0`，且四类合法用户仓路径均出现在内容中并保留：`.agents/fleet.yaml`（`advanced/multi-project.md`、`fleet-config.md`、`07-recovery.md`）、`.agents/prompts/<名>.md`（`advanced/custom-cards.md`）、`.agents/fleet-scope`（`collab/dispatch.md`、`quickstart/troubleshoot.md`、`glossary.md`）、项目自定义 `.agents/skills/`（`skills.md:10`）。另以临时合法页实测 6 种写法（`.agents/fleet.yaml`、`.agents/prompts/custom-role.md`、`.agents/skills/team-helper/SKILL.md`、`.agents/skills/team-helper/checklists/x.md`、`.agents/fleet-scope`、`$NAO_SKILLS/.agents/scripts/nao-worktree.sh`、`.pi/nao-fleet.sh`）→ `rc=0` 不误报；环境错误（扫描不存在路径）`rc=2`。
- **AC4 PASS**：现场把 `apps/document/content/skills.md:133` 的 `$NAO_SKILLS/.agents/skills/pm-operations.md` 临时改回裸写 `.agents/skills/pm-operations.md`，运行 `node apps/user-view-check/check.mjs apps/document/content/skills.md` → `rc=1`，输出点名 `apps/document/content/skills.md:133: .agents/skills/pm-operations.md — 包内扁平按需读规程（机制路径）`；恢复原文件（`sha256=47af1b17098557af6f13baadca71148b71d64e242b4313ea195d58103ec2ac47` 前后一致），复跑同一命令 → `rc=0`，`git status --short` 为空，未留改动。
- **AC5 PASS**：五项门禁（`check`、文档站 `build`、`check:links`、`node apps/user-view-check/check.mjs`、`npm --prefix apps/user-view-check run check`）全部 `rc=0`；新 app 为 `apps/` 下独立包（无外部依赖，Node ≥ 18），有一条命令入口 `node apps/user-view-check/check.mjs` 与 `npm --prefix apps/user-view-check run check`，`apps/user-view-check/README.md` 写明用法、退出码表、真实 init 夹具基准、白名单及理由、反例自证步骤。

### 判定逻辑复核（读码）

- `createInitFixture()`：临时目录写 `.pi/settings.json`（声明 `npm:nao-fleet`）与已物化 shim，`spawnSync(process.execPath, [bin/nao-skill.js, 'init'], { cwd: 临时项目 })` 执行真实 `init`，并双保险校验 `AGENTS.md` / `.pi/nao-fleet.sh` / `.nao-fleet/config.yaml` 存在；异常即 rc=2（不假绿）；`finally` 删除临时目录，不污染工作区。
- 判定基准来自遍历真实 init 夹具产出（实测 `24` 项、`.agents/` 下 `0` 项），并非硬编码用户仓目录清单；确属用户仓但 init 不生成的 4 类路径走显式白名单，每次运行都打印全部白名单条目（非静默）。
- 退出码：`0` 通过 / `1` 有违例 / `2` 环境·夹具·参数错误，均已实测。

## 四、未覆盖项与理由 / 放行结论

- 未覆盖：`npm test` 全量（理由：项目 AGENTS.md 规定验收轮不跑全量，放批次收尾/发版前；本报告门禁数字供 PM 验收，不重复跑）。
- 未覆盖：视觉/UI 呈现类人工验收清单（理由：本次是静态文档文字路径与校验脚本改动，无界面视觉呈现验收项；未启动任何浏览器自动化）。
- 未覆盖：造数/探针类回滚与孤儿扫描（理由：只读文件扫描 + 临时目录 init 夹具，`finally` 清理临时目录，无业务表数据写入）。
- 非阻塞观察：`--verbose` 的「夹具产出 24 项」包含 3 项夹具预置文件（`.pi/settings.json`、物化 shim、`.git/`）而非全部由 `init` 新建，但不含任何 `.agents/` 项，不影响判定；错误路径 `fail()` 以 `process.exit(2)` 退出会跳过 `finally` 的临时目录清理，属异常路径 /tmp 残留，不污染工作区、不影响 AC。
- 清单核对：已读 `.agents/checklists/qa.md`；未过项：无（造数/探针、UI 呈现类项不适用）。
- **放行**：AC1–AC5 全 PASS，五项门禁 `rc=0`，AC4 反例必红已现场验证并恢复；已知残留：无阻塞项。
- 修订：2026-12-24 首次验收报告。
