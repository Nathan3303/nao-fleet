# 讨论 · PM 工作台自动化（方向 9A）

- 编号：D3
- 状态：decided（2026-12-25 用户拍板；A+B 已落地 T698；C 按用户侧口径更新并立项 T699）
- 关联：方向 9（更大产品方向）· 2026-12-25 用户指示「先写一份 D 型讨论」
- 类型：iteration · D-only（不写代码，只产出讨论）

## 背景

这一轮迭代（T684–T697）里，PM 在每个任务上重复的手工动作非常多：写验收评论（逐条 AC 贴 PASS、抄门禁数字、贴 QA 报告指针）、核对 PR 正文是否含 `Closes #n`、核对分支是否推干净、检查归档行、关 Issue、发布后跑 `npm view`/`npm pack` 比对并回填发版说明、记账（token 用量、台账、收尾）。其中真正需要判断的只有「AC 过没过」和「要不要授权合并」两件，其余是机械劳动——本轮也确实漏过：

- T684–T686 合并后 3 个 Issue（#477/#479/#481）仍 Open，直到 2026-12-24 手动补关并订正评论（后来 T692 用 `Closes #<n>` 约定修复）。
- 台账陈旧 4 次（T684–T688 合并后归档行靠 stash 挂起，main 上显示「进行中」；后来 T692 把归档前移到合并前随 PR 提交修复）。
- T697 的 PR 正文过期（仍写「不改 lockfile」、门禁 HEAD 是旧值），QA 验收时才发现，需合并前手改。
- T685 用量统计初版手工脚本把 `cost.total` 与明细重复相加（cost 虚高一倍），后修正；随后 T687/T695 才把用量变成命令与 `--write`。
- T693/T697 发布后核验与回填（latest / integrity / 字节数 / 状态改「已核验」）是人工一步步照清单做。

目标：把「机械核对与抄写」变成只读命令输出，PM 只做判断与放行，不替 PM 决策、不绕过闸门。

## 候选选项（含权衡）

**A · 验收汇总工作台（提议第一批）**
- 内容：一条只读命令（暂拟 `nao-fleet.sh workbench acceptance <任务号>` 或等价）汇总：PR 状态（draft/可合并）、PR 正文是否含 `Closes #<n>`、分支无未推送提交、工作区干净、归档行是否已在分支、Issue 状态、QA 报告门禁数字、PRD 的 AC 列表、任务用量（读 `token-usage.json`，若存在）→ 输出检查表（✅/❌）＋可粘贴的验收评论草稿。
- 权衡：价值高（直接覆盖「贴数字/对状态/防漏项」）；成本低（读侧聚合，纯文件 + `gh` 只读）；风险低（只 stdout，不写文件/不发评论）；依赖 `gh`（无 gh/未认证要降级标注「未核」）；可测（夹具 + 假 gh）。
- 边界：不代发评论、不代授权合并、不判定 AC 过没过（只列事实供 PM 核）。

**B · 生命周期巡检**
- 内容：`workbench stale`（或等价）扫：已合并但 Issue 未关、台账进行中但分支缺失/0 提交、PR 正文缺 `Closes`/过期、归档行缺失、任务目录缺 QA 报告等，一行一个候选修补项；在线时可用 `gh` 复核 Issue/PR，离线降级。
- 权衡：价值高（本轮漏项全覆盖）；成本低到中；风险低（只读）；依赖 `gh` 需降级；可测（夹具目录 + 假 gh）。
- 边界：只报告，不自动修文件、不自动关 Issue（要 PM 确认）。

**C · 发布助手（提议第二批）**
- 内容：发布前准备清单核对 + 发布后 `npm view dist-tags.latest` / `dist.integrity` 与本地 `npm pack` tarball 逐字节比对，输出可粘贴的回填行（latest/integrity/字节数）与建议命令。
- 权衡：价值中高（发布每轮都要做，机械）；成本中（依赖 npm 网络，需离线降级与失败口径）；风险中（涉及发布提交/tag/Release 与核验口径，必须保留 PM 确认节点与用户 `npm publish` 闸门）；可测（假 npm 夹具/离线夹具 + 现有 release notes 规范）。
- 边界：不执行 `npm publish`（永远用户做）、不打 tag / 不建 Release（除非 PM 显式确认后手动执行命令）、不写「已核验」除非实测通过。

**D · 立项/派单模板辅助**
- 内容：按 PRD 摘要生成 Issue body（TL;DR + AC 编号 + 优先级 + PRD 路径指针，遵守「Issue 只摘要+指针」）、按模板展开开工卡/派单消息（三段 + 三身份字段自动带上）。
- 权衡：价值中（省打字，减少漏字段）；成本低；风险中（容易滑向「全自动立项/派单」越红线，必须 PM 确认后发出）；可测（纯文本输出断言）。
- 边界：只产出草稿到 stdout，不调 `gh issue create`/不调 intercom 发送。

**E · 全自动 PM（自动验收/自动合并/自动关单/自动发版）**
- 内容：让命令或代理直接判定 AC、发验收评论、点合并、打 tag。
- 权衡：价值看似高但**不做**：撞 PM 红线（PM 不亲自合并、不自验、验收是人的判断；零代码红线）；无法在没有用户的场景对方向/破坏性变更负责。**拒绝**。

**F · 不做命令、只写 skill 规范**
- 内容：不写代码，只在 PM skill 里写「验收前需要核对哪些项」。
- 权衡：成本最低但本轮证明文字清单会漏（Issue 未关、台账陈旧、PR 正文过期都写过规范仍漏）；不推荐单独做，可作为 A/B 的配套说明。

## 倾向

- **推荐第一批：A + B**（只读、低风险、直接覆盖本轮三类漏项；命令形态 + 夹具用例 + help 自篇 + PM 清单一行「验收前跑 workbench」）。
- **第二批：C**（发布助手，保留 PM 确认与用户 publish 闸门）。
- **不做：E**；D 视需要再说；F 只当 A/B 的文档配套。
- 形态：落在 `.agents/scripts/fleet/lib/` 新子命令（help.sh `FLEET_COMMANDS` 单一事实 + 自篇 + t4 用例 + 离线降级），不改 QA/PM 红线、不改 `test:t4:full` 门禁语义、不写文件（除显式要求）。

## 未决问题（需拍板）

1. **入口命名**：`nao-fleet.sh workbench acceptance|stale <任务号>` 还是拆成 `accept` / `stale` 顶级命令，或放在 `tasks` 下？是否只做一个命令带子模式？
2. **AC 列表来源**：从 `prd.md` §七 的 `- **ACn**` 列表解析，还是要求任务目录提供机读 `ac.json`？解析 markdown 的容错口径如何定？
3. **门禁数字来源**：从 `qa-verify.md` 文本抽取，还是由 QA 回执带结构化文件？是否要 `nao-fleet.sh tasks ...` 已有产物？
4. **`gh` 依赖与离线口径**：哪些项属「在线复核」（PR/Issue 状态），无 gh / 未认证 / 超时如何标注（未核 ≠ 通过），rc 怎么定？
5. **只读边界确认**：工作台命令只输出到 stdout（可 `--write` 到任务目录草稿？），默认绝不发评论、不改文件、不合并、不关单——确认这条红线写进 PRD/规范。
6. **与清单的关系**：是否把「验收前跑 workbench 并把检查表贴 PR」写进 `checklists/pm.md`（改动会碰 G1 计数段「完整 N 项」，需同批同步）；还是只写 `pm-operations.md`。
7. **是否纳入用量**：A 是否顺带读 `token-usage.json` 输出该任务成本（T695 已有），作为验收评论的「成本」栏？
8. **生命周期巡检的在线面**：`stale` 是否调用 `gh issue list --state open` / PR 状态（在线），还是只扫本地 `.nao-fleet/` 与 git 本地 ref（离线）？

## 下一步

用户拍板选型（推荐 A+B 先做、C 第二批）→ PM 拆 T 任务走 feat（PRD + 开工确认卡 + 派单 rd-infra → qa）；如对 9B（多项目并行治理）/9C（多机团队共享）有兴趣，另开 D4/D5 讨论，不在本讨论范围。

## 决策（2026-12-25 用户拍板）

第一批范围：**A（验收汇总）+ B（生命周期巡检）**；C 发布助手留第二批；E（全自动 PM）不做；D/F 暂缓。

- **Q1 入口**：`nao-fleet.sh workbench <acceptance|stale> <任务号>`（一个命令两子模式；将来发布助手可做 `workbench release`）。
- **Q2 AC 来源**：从任务目录 `prd.md` §七 宽松解析 `- **ACn**` 列表；解析不到标「未解析」，不猜、不编造。
- **Q3 门禁数字来源**：从 QA 报告 `qa-verify.md` 文本抽取当前格式（`exit=<n>` / `PASS=<n>`）；读不到标「未核」。
- **Q4 离线口径**：依赖 `gh` 的在线项（PR/Issue 状态）在无 gh / 未认证 / 超时 ⇒ 标「未核（离线）」，其它项照出，命令 rc 仍 0；草稿里显式标注「未核」，绝不把未核写成通过。
- **Q5 只读边界**：纯 stdout；绝不写文件、不发评论、不合并、不关单（无 `--write`）。
- **Q6 清单归属**：先写进 `pm-operations.md`（不动 `checklists/pm.md` 的 G1 计数段）；命令稳定后再考虑进清单。
- **Q7 用量**：acceptance 顺带读 `token-usage.json` 输出成本一行（文件不存在显示「无记录」）。
- **Q8 stale 巡检面**：本地扫描（台账/任务目录/git 本地 ref）+ 在线调 `gh` 复核 Issue/PR（有 gh 时；离线降级标未核）；只读不写。

### 落地约束（写进后续 PRD）

- 不改产品脚本/机制行为、不改 QA/PM 红线、不代用户做不可逆动作；不执行 `npm publish`、不打 tag、不点合并。
- `gh` 依赖可离线降级且失败如实标注；夹具驱动可测（假 gh / 离线夹具）。
- 命令形态：`.agents/scripts/fleet/lib/` 新子命令 + `help.sh` `FLEET_COMMANDS`/自篇 + t4 用例 + `tests/README.md`（如需）。
- 待拆任务：T698（workbench acceptance+stale，feat，pm → rd-infra → qa）。

## 追加决策（2026-12-25 第二次拍板）：C 按用户侧口径更新

**通用原则（记下）**：**所有功能都需要以用户侧视角过一遍**——以后续用户在自己仓里的环境/形态/步骤来检验，不只是也不主要是本仓视角（NaoFleet 机制仓）。交付前先问「下游用户的仓库里，他能不能用、怎么用、缺什么」。

**C（发布助手）口径更新**：C 不是 NaoFleet 专用（不是只核 npm 发布），而要做成**通用发布助手**，按仓库的发布形态工作：

- `workbench release prep <任务号>`（发布前只读核对）：发版说明存在且状态「待核验」/无表格/标题含版本、`package.json` 与 `package-lock.json` 版本一致（若存在）、PR 正文含「文档同步」与 `Closes #n`（gh 在线核，离线标未核）、发布前全量门禁数字（读 `qa-verify.md`）、归档行/工作区状态。
- `workbench release verify <版本号>`（发布后核验）：按项目配置的**发布形态**走不同校验：
  - `npm` 形态（NaoFleet 自身/发 npm 的仓）：`npm view <pkg> dist-tags.latest` = 版本 + `dist.integrity` 与本地 `npm pack` tarball 逐字节一致 → 通过时输出可粘贴回填行（状态改「已核验」+ latest + integrity + 字节数）。
  - `tag` 形态（只打 tag / GitHub Release 的仓）：核 tag 存在且指向 main 的历史（`merge-base --is-ancestor tag main`）+（gh 在线时）Release 标题裸版本、非 draft；输出回填行。
  - `custom` 形态（部署类等）：跑配置里的 `release.verify` 命令，rc=0 通过 / 非 0 不通过。
  - `none` 形态（没有发布环节）：输出「不适用」rc=0。
  - `auto`（默认）：若仓根 `package.json` 是 npm 发布包（有 name+version 且非 private）→ `npm`，否则 → `tag`。
- **配置**：`.nao-fleet/config.yaml` 新增 `release:` 段：`kind: auto|npm|tag|none|custom`（非法值 fail loud）+ `verify: <命令>`（custom 用）；模板/文档同步。
- **口径/红线**：不执行 `npm publish`、不打 tag、不建 Release、不自动改发版说明（只输出可粘贴的回填行）；核验通过（rc=0）/ 不一致（rc=1）/ 无法判定未核（rc=2）；**未实测通过绝不输出「已核验」**；离线/无 gh/npm 网络失败标「未核」，不写成通过。
- **用户侧视角**：命令帮助与文档写用户仓里怎么用（不假设项目有 `.agents/` 副本，按 `$NAO_SKILLS` 机制包路径口径）。

