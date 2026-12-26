# PRD · workbench draft（立项/开工卡/派单草稿）+ 发布防呆提示

- 任务：**T703**（Issue [#520](https://github.com/Nathan3303/nao-fleet/issues/520)）· 分支 `feat/520-workbench-draft` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：D3 选项 D（暂缓后启用）+ 用户 2026-12-26 选「下一批 A：三件小批次」

## TL;DR

- **做什么**：给 `workbench` 增 `draft` 子命令（`issue` / `kickoff` / `dispatch` 三种草稿，只输出 stdout）；并补发布防呆（0.58.0 干净 worktree 缺 `node_modules` 导致 `prepack` 的 `tsc` 失败 → `release prep` 加提示 + release skill 文档写清）。
- **给谁**：PM（省去手写草稿/漏字段）；发版的人（不再重复 0.58.0 的坑）。
- **成功标准**：三种草稿输出字段齐全（含固定末句/三段/三身份/省 token 行）；只读不调用 gh/intercom；prep 在缺 `node_modules/.bin/tsc` 且 `package.json` 有 `prepack` 时出提示；门禁与用例 rc=0。
- **不做什么**：不创建 Issue / 不发 intercom / 不写文件（只 stdout）；不改角色卡；不改既有 acceptance/stale/verify 语义。

## 一、问题证据

- 每任务 PM 手写 Issue body、开工确认卡（10 字段）、派单消息（三段 + 三身份 + 固定末句 + 省 token 行）——重复且易漏字段；D3 讨论列过选项 D（立项/派单模板辅助），当时暂缓。
- 0.58.0 发布时：在干净 worktree 跑 `npm publish`，`prepack` → `npm run test:agents` → `tsc: 未找到命令`（缺 `node_modules`）失败，只好跳过 0.58.0 直接发 0.59.0；原因未写进 release 流程/派单前提示。

## 二、目标指标

- 三种草稿一条命令覆盖（`workbench draft issue|kickoff|dispatch`）；固定字段 100% 自动带上（含「回执必须经 intercom 发到本会话；写在自己会话里的文字我看不到。」与 `省 token：` 行、三段字段名、三身份字段）。
- 发布防呆提示：`workbench release prep` 在「`package.json` 有 `prepack` 脚本 且 `node_modules/.bin/tsc` 不存在」时输出可见提示（先 `npm ci` 或 `--ignore-scripts`）；`nao-fleet-release/SKILL.md` 同步一句。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 1 × Confidence 100%) / 0.5 人天 = 2。

## 三、范围 / 非范围

- **范围内**：`.agents/scripts/fleet/lib/` workbench 增 `draft` 子模式（issue / kickoff / dispatch）· `help.sh` workbench 自篇补用法 · `release prep` 输出新增发布环境提示行 · `.agents/skills/nao-fleet-release/SKILL.md` 补发布注意 · 用例（建议新 `tests/t4/cases/96-workbench-draft.sh` 或并入 94/95，按契约最小改动）· 计数断言（06/62/ functions.txt 等若受影响同步）· 文档站 `05-task-runtime.md` 与 `README.md` 的 workbench 用法同步 1 处（用户视角）。
- **非范围**：不调 `gh issue create`、不调用 intercom 发送、不写文件 —— 理由：D3 拍板只读草稿、PM 确认后自己发出。
- **非范围**：不改既有 `acceptance`/`stale`/`release verify` 输出语义；不改角色卡；不改 `checklists/pm.md` G1 计数段。
- **非范围**：不改 npm 发布流程脚本（prepack 保持）—— 理由：门禁保留，只用提示/文档防呆。

## 四、用户场景

- **PM 立项/派单**：`workbench draft issue T703`（读任务目录 `prd.md` 生成 Issue body 摘要草稿）、`workbench draft kickoff T703`（10 字段骨架）、`workbench draft dispatch T703 rd-infra`（派单消息草稿，含三段+三身份+省 token+固定末句）→ 复制/修改后由 PM 自己发。
- **发布者**：干净目录跑 `workbench release prep T703` 时看到「发布前先 npm ci 或 --ignore-scripts」提示。
- **异常**：缺任务目录/prd.md ⇒ 输出骨架 + 占位说明，rc=0；未知子模式/缺参数 ⇒ stderr 提示 rc=2。

## 五、业务规则

- **`workbench draft` 子模式**：
  - `draft issue <任务号>`：按 `.nao-fleet/tasks/<任务号>-*/prd.md` 输出 Issue body 草稿（TL;DR 摘要、AC 编号范围、优先级、PRD 路径指针；遵守「Issue = 摘要 + 指针」）；找不到 prd ⇒ 骨架 + 「未找到 prd.md」占位，rc=0。
  - `draft kickoff <任务号>`：输出 10 字段开工确认卡骨架（表头 `| 字段 | 内容 |`，字段名逐字同 `deliverable-docs.md §十一`：任务号/目标（一句话）/角色链/AC 指针/门禁/红线/待澄清 / 待拍/设计类/发布节奏/用户确认结论），占位 `<待填>`，rc=0。
  - `draft dispatch <任务号> <角色>`：输出派单消息草稿：`[<编号>] 派单 · <角色> · 回执 done(lite)`、范围/PRD/开工卡/分支占位、三身份字段（可否/范围外（未做）/发现）、派单三段字段名逐字（`数据通道：`/`各态断言：`/`作用域+变异：`）、`省 token：` 行、固定末句「回执必须经 intercom 发到本会话；写在自己会话里的文字我看不到。」；缺角色参数 ⇒ rc=2。
- **只读/stdout**：三个 draft 都不写文件、不调用 gh/intercom、不改任何状态；输出确定性（同输入同输出）。
- **release prep 提示**：当仓根 `package.json` 存在 `prepack` 脚本 **且** `node_modules/.bin/tsc` 不存在时，输出 1 行提示（建议先 `npm ci` 或 `npm publish --ignore-scripts`（门禁已过时））；不改变 rc（仍 0），不写成通过/失败项；其余 prep 语义不变。
- **release skill**：`nao-fleet-release/SKILL.md` 发布流程补一句：干净目录/worktree 发布（干净检出）前先 `npm ci`，否则 `prepack` 的 `test:agents` 会因缺 `tsc` 失败；门禁已由 QA 跑过时可用 `npm publish --ignore-scripts`。
- **help 与文档**：workbench 自篇补 `draft issue|kickoff|dispatch` 用法；文档站 `05-task-runtime.md` / `README.md` 同步 1 处；不改 `FLEET_COMMANDS`（workbench 已有）。

## 六、NFRs

- **离线**：draft/prep 不联网。
- **可测**：夹具任务目录 + 断言 stdout 关键字段/行与 rc；draft 只读自证（前后 git status 空）。
- **确定性**：输出固定顺序。
- **可回滚**：单条 revert 可退；兼容既有 workbench 子模式输出。

## 七、AC

验证接缝候选：新用例（96 或并入 94/95）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务目录（含 `prd.md`），When 分别运行 `workbench draft issue|kickoff|dispatch <任务号> [角色]`，Then 三种草稿均输出：issue（摘要+AC 编号+优先级+PRD 指针）、kickoff（10 字段逐字齐）、dispatch（三段字段名逐字 + 三身份 + `省 token：` 行 + 固定末句齐全），rc=0。

### 异常

- **AC2**：Given 缺任务目录/prd.md、缺角色参数、未知子模式，When 运行 draft，Then 缺任务/prd ⇒ 输出骨架/占位说明且 rc=0（不编造）；缺角色/未知子模式 ⇒ stderr 提示 + rc=2。

### 边界

- **AC3**：Given 夹具仓根 `package.json` 有 `prepack` 且无 `node_modules/.bin/tsc`，When `workbench release prep <任务号>`，Then 输出 1 行发布前提示（先 `npm ci` 或 `--ignore-scripts`）且 rc=0、不写成通过/失败项；有 `tsc`（或非 prepack 情形）⇒ 不输出该提示；`nao-fleet-release/SKILL.md` 含对应说明。

### 负向闭环

- **AC4**：Given draft 三个子模式运行前后，When 检查 `git status --porcelain` 与网络/平台动作，Then 工作区不变（只读）；不调用 gh/intercom（静态/夹具断言）；draft 输出不写成已发送/已创建（仅草稿）。用例覆盖各态（必须 PASS 或 SKIP，不得中止），help/计数（06/62/functions 等）同步。

### 设计一致性

- **AC5**：Given 改动后仓库，When `bash .agents/scripts/nao-fleet.sh check` · `npm run check:agents` · 新/受影响用例 · 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；`workbench -h` 可见 draft 用法；`05-task-runtime.md` 与 README 同步；既有 acceptance/stale/verify 输出不变。

## 八、上线闭环

- **发布节奏**：MINOR（workbench 新子模式）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM（D3 决策 D）。
- **怎么改**：改 draft 输出模板须同步 help 自篇 + 用例 + 文档；改 prep 提示须同步 release skill。
- **ADR**：不需要 —— 理由：只读草稿命令 + 提示文案，无架构取舍。
