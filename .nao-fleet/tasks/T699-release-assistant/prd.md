# PRD · 通用发布助手 workbench release（按发布形态配置，用户侧视角）

- 任务：**T699**（Issue [#512](https://github.com/Nathan3303/nao-fleet/issues/512)）· 分支 `feat/512-release-assistant` · 类型：feat
- 状态：已定稿 · 更新：2026-12-25 · Owner：PM
- 来源：D3 追加决策（`.nao-fleet/discussions/D3-pm-workbench/notes.md`「追加决策（2026-12-25 第二次拍板）」）+ 用户指令「所有功能以用户侧视角过一遍；按口径更新 C 并立项」

## TL;DR

- **做什么**：新增 `nao-fleet.sh workbench release prep <任务号>`（发布前核对）与 `workbench release verify <版本号>`（发布后核验）；按 `.nao-fleet/config.yaml` 的 `release.kind`（`auto|npm|tag|none|custom`）+ `verify` 命令走不同形态，**面向下游用户仓**（不只 NaoFleet 自己）。
- **给谁**：PM（每次发版）+ 下游用户（tag-only 项目 / 部署类项目 / 无发布环节的项目都能用）。
- **成功标准**：prep 检查表 5 节事实准确；verify 四形态各态 rc 语义明确（0 通过 / 1 不一致或不通过 / 2 未核或用法错）；只输出可粘贴回填行，不写文件、不 publish、不打 tag、不自动写「已核验」；门禁与用例 rc=0。
- **不做什么**：不执行 `npm publish`、不打 tag / 不建 Release、不自动改发版说明、不发明新发布流程（只做核对与核验）。

## 一、问题证据

- T693/T697 两次发布：发布前核对（版本号/lockfile、notes 状态与格式、文档同步节、门禁数字）与发布后核验/回填（`npm view` latest、`dist.integrity` 与本地 `npm pack` tarball、回填行）全靠 PM 手工执行，重复且易错。
- D3 初版 C 只假设 npm 发布（NaoFleet 自身视角）；用户指出下游用户仓多数不发 npm 包（tag/Release、部署、或无发布环节），必须按「用户侧视角」泛化——记入 D3 追加决策与通用原则。
- 反证（不是问题）：`workbench acceptance/stale`（T698）已提供验收与巡检只读能力，C 只需补发布这一段，不重做验收。

## 二、目标指标

- `release prep` 覆盖 5 节：发版说明（存在/状态/表格/标题版本）· 版本一致性（`package.json` 与 `package-lock.json`，不存在则 n/a）· PR 检查（gh 在线：正文「文档同步」+`Closes #n`；离线未核）· 门禁数字（解析 `qa-verify.md`）· 归档/工作区（task-idx/archive/git 状态）。
- `release verify` 四形态：npm（latest+integrity+tarball 比对）· tag（tag 存在且是 main 祖先 + gh Release 标题裸版本/非 draft，gh 离线未核）· custom（跑 `release.verify` 命令）· none（不适用 rc=0）；auto 自动判别 npm 发布包 vs tag。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 1.5 人天 ≈ 1.3。

## 三、范围 / 非范围

- **范围内**：`.agents/scripts/fleet/lib/` `cmd_workbench` 增 `release prep|verify` 子模式；`config.sh` 支持 `.nao-fleet/config.yaml` 新增 `release:` 段（`kind` / `verify`，严格子集校验，非法值 fail loud）；`help.sh` workbench 自篇补用法；新 t4 用例（建议 95）+ FAST 登记 + 计数同步（06/62 若受影响）；模板 `.agents/templates/nao-fleet/config.yaml.example`（若存在）与文档：`apps/document/content/advanced/fleet-config.md`（release 配置）、`apps/document/content/advanced/05-task-runtime.md`（workbench release 用法）、`README.md`（命令清单/说明）、`.agents/skills/pm-operations.md`（用户侧视角原则 + 发布核对接入）。
- **非范围**：不执行 `npm publish`、不 `git tag`/`git push tag`、不 `gh release create`、不改发版说明文件（只输出可粘贴回填行）—— 理由：不可逆动作永远留用户/PM 手工确认。
- **非范围**：不改 `workbench acceptance/stale` 既有输出语义、不改 QA/PM 红线、不改 `test:t4:full` 判定。
- **非范围**：不做跨仓/多包 monorepo 的发布编排 —— 理由：先单仓单包，真实需求再立项。

## 四、用户场景（用户侧视角）

- **下游 npm 包作者**：`.nao-fleet/config.yaml` 不写 `release`（默认 auto 命中 npm）→ 发布后 `workbench release verify 0.1.0` 得到核验结论 + 可粘贴回填行。
- **下游 tag-only 项目**：写了 `release.kind: tag`（或 auto 且无 npm 发布字段）→ 发布后核 tag 是否在 main 上、gh Release 标题是否裸版本。
- **下游部署类项目**：写 `release: { kind: custom, verify: "curl -fsS https://x/health" }` → verify 跑该命令按 rc 判通过/不通过。
- **下游无发布环节项目**：`kind: none`（或未配置 auto 且仓库无 tag/package.json？→ 视为 tag 形态，核不到 tag ⇒ 未核）→ 明确「不适用」或「未核」，不空转不误报。
- **PM 发布前**：`workbench release prep T697` 看 5 节检查表再决定是否让用户 publish。

## 五、业务规则

- **入口**：`nao-fleet.sh workbench release prep <任务号>`、`nao-fleet.sh workbench release verify <版本号>`（版本号接受 `0.57.0` 或 `v0.57.0`）；未知子模式/缺参数 ⇒ stderr 提示 + rc=2。
- **发布形态配置**：`.nao-fleet/config.yaml` 的 `release:` 段：`kind: auto|npm|tag|none|custom`（默认 `auto`）、`verify: <命令>`（kind=custom 时必填）；未知 `kind`、`verify` 缺失/非法 ⇒ 配置加载 fail loud（沿用 config.sh 严格子集风格）。
- **auto 判别**：仓根 `package.json` 存在 JSON 且 `name`+`version` 有且 `private` 不为 true ⇒ `npm`；否则 ⇒ `tag`。
- **verify 语义与 rc 三态**：
  - `rc=0` 通过（npm：latest=版本 且 integrity 与本地 `npm pack` tarball 逐字节一致；tag：tag 存在且 `git merge-base --is-ancestor <tag> main` 且（gh 可用时）Release 标题=裸 `v<ver>` 非 draft；custom：verify 命令 rc=0；none：不适用）；
  - `rc=1` 明确不通过/不一致（如 latest≠版本、integrity 不一致、tag 不存在或非 main 祖先、custom 命令非 0）；
  - `rc=2` 无法判定/未核（无 npm/无网络/无 gh/缺 `verify` 命令/用法错误）：输出标「未核（原因）」，**不得**输出「已核验」；
  - 通过时输出可粘贴的回填块（状态行建议 `状态：已核验` + `latest=…`/`integrity=…`/字节数 或 tag 形态的对应行），不回写任何文件。
- **prep 语义**：只读；缺项/离线标「未核/缺失」，不阻断 rc=0（用法错误 rc=2）；缺失项不得显示为通过。
- **只读**：两个子命令都不写文件、不调用 gh 写操作、不执行 publish/tag。
- **help**：workbench 自篇补 `release prep|verify` 用法与四形态/rc 说明；`FLEET_COMMANDS` 不变（workbench 已有）。
- **用户侧文档**：文档站 `fleet-config.md` 增 `release:` 配置示例（三种形态各一例）；`05-task-runtime.md` 的 workbench 小节补 release 用法；README 同步；路径按 `$NAO_SKILLS` 用户视角；不假设用户项目有 `.agents/` 机制副本。
- **用户侧视角原则落盘**：`.agents/skills/pm-operations.md` 加 1 条「用户侧视角原则」（所有功能/文档/命令交付前按下游用户仓环境过一遍；不是也不主要是本仓视角），并给出发布核对时用 `workbench release` 的指针。

## 六、NFRs

- **离线**：无网络/无 gh ⇒ 未核 rc=2（verify）/ 标未核（prep），不阻断 prep、不误报通过。
- **可测**：夹具驱动（临时仓、假 npm/gh 脚本或 env 开关、伪 tarball/伪 npm view 输出）；断言取 stdout/stderr 与 rc。
- **确定性**：输出节顺序固定、可 diff；同输入同结果。
- **可回滚**：新子模式 + 配置键 + 用例 + 文档，单条 revert 可退。
- **兼容**：不改既有 `workbench acceptance/stale` 输出与 rc；config.sh 无 `release:` 时行为不变（默认 auto）。

## 七、AC

验证接缝候选：新增 `tests/t4/cases/95`（夹具 + 假 npm/gh）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents` + `--case 94`/`06`/`62`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务目录（发版说明 `待核验`、`package.json`/`package-lock.json` 版本一致、`qa-verify.md` 有门禁数字、归档行已提交），When `workbench release prep <任务号>`，Then 输出固定 5 节检查表（发版说明 / 版本一致性 / PR 检查 / 门禁数字 / 归档·工作区），事实与夹具一致，rc=0；缺项/无 gh 时对应节标「未核/缺失」且不显示为通过。

### 异常

- **AC2**：Given npm 形态夹具（auto 或 `kind: npm`），When `workbench release verify <版本号>`，Then ① latest 与版本一致且 integrity 与本地 pack tarball 一致 ⇒ rc=0 且输出可粘贴回填行（已核验 + latest + integrity + 字节数）；② latest 不一致或 integrity 不一致 ⇒ rc=1 且输出不含「已核验」；③ 无 npm/网络失败 ⇒ rc=2 标「未核」、不输出「已核验」。

### 边界

- **AC3**：Given tag / none / custom 三形态夹具：tag 存在且是 main 祖先（gh 离线）⇒ rc=0 回填行；tag 不存在或不在 main 上 ⇒ rc=1；`kind: none` ⇒ 「不适用」rc=0；`kind: custom` 且 `verify` 命令 rc=0 ⇒ 通过；命令 rc≠0 ⇒ rc=1；缺 `verify` ⇒ rc=2 未核。

### 负向闭环

- **AC4**：Given 配置错误（未知 `kind` / 非法值），When 配置加载（任何命令读取 config），Then fail loud 指出字段与值（非静默降级）；且 `release verify` 在未通过时绝不输出「已核验」（各态断言）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `check` · `check:agents` · `--case 95`（新）· `--case 94` · `--case 06` · `--case 62` · 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；`workbench release` 用法在 `workbench -h` 可见；`pm-operations.md` 含用户侧视角原则 1 条与 workbench release 指针；`fleet-config.md` / `05-task-runtime.md` / README 各 1 处用户视角同步；不改 `checklists/pm.md` G1 计数段；不改既有 `workbench acceptance/stale` 输出。

## 八、上线闭环

- **发布节奏**：MINOR（workbench 新子模式 + 配置键）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM（D3 追加决策）。
- **怎么改**：`release:` 配置键新增/改名须同步 config.sh 校验 + 模板 + `fleet-config.md` + 用例 95；核验口径变更须同步 help 自篇与 PRD。
- **ADR**：不需要 —— 理由：只读核对/核验命令 + 配置键，无架构取舍。
