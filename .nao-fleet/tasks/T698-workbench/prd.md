# PRD · PM 工作台命令 workbench（验收汇总 + 生命周期巡检）

- 任务：**T698**（Issue [#510](https://github.com/Nathan3303/nao-fleet/issues/510)）· 分支 `feat/510-workbench` · 类型：feat
- 状态：已定稿 · 更新：2026-12-25 · Owner：PM
- 来源：D3 决策（`.nao-fleet/discussions/D3-pm-workbench/notes.md`，2026-12-25 用户拍板）+ 用户同意立项

## TL;DR

- **做什么**：新增 `nao-fleet.sh workbench acceptance <任务号>` 与 `nao-fleet.sh workbench stale`：前者只读汇总验收事实并输出检查表 + 可粘贴验收评论草稿；后者巡检本地台账/任务/分支 + 在线 `gh` 复核 Issue/PR，列出候选修补项。
- **给谁**：PM（每次验收/合并前的机械核对）；不改变 QA / 合并 / 发布闸门。
- **成功标准**：acceptance 覆盖 7 项事实且缺失项标「未核」不阻断（rc=0）；stale 能列出本地与在线 gh 不一致；纯 stdout 只读；门禁与新用例 rc=0。
- **不做什么**：不写文件、不发评论、不合并/关单/打 tag；不做发布助手（C 第二批）；不做全自动 PM（E）。

## 一、问题证据

- 本轮 T684–T686 合并后 3 个 Issue 漏关、T684–T688 台账陈旧 4 次、T697 PR 正文过期，都是验收/合并前机械核对靠人肉记导致的漏项。
- 验收评论（逐条 AC 贴 PASS、门禁数字、QA 报告指针、用量）每任务手拼，重复劳动且易漏。
- D3 讨论（`.nao-fleet/discussions/D3-pm-workbench/notes.md`）已给出选项对比与用户拍板的 9 项口径。

## 二、目标指标

- acceptance 检查表覆盖 7 节：PR（状态/可合并/正文 `Closes #n`）· 分支（未推送提交/工作区干净）· 归档（task-idx 是否已删行/task-archive 有行）· QA 门禁数字（解析 `qa-verify.md`）· AC 列表（解析 `prd.md` §七）· 用量（`token-usage.json` 合计 cost，无则「无记录」）· 验收评论草稿。
- stale 覆盖：本地（进行中任务分支缺失/0 提交/远端无、归档缺行、task-idx 残留旧行、任务目录缺必需产物）+ 在线 gh（已合并 PR 对应 Issue 仍 Open、PR 正文缺 `Closes`），离线标未核。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 1 人天 = 2。

## 三、范围 / 非范围

- **范围内**：`.agents/scripts/fleet/lib/` 新命令 `workbench`（`cmd_workbench` + acceptance/stale 子模式）· `nao-fleet.sh` 分发与守卫 · `help.sh`（`FLEET_COMMANDS` 增 `workbench` + 描述 + 自篇）· `fleet/functions.txt` 同步 · 新 t4 用例（建议 94）+ FAST 分类登记 · 计数断言（`cases/62` 命令数、`cases/06` 函数计数）同步 · `.agents/skills/pm-operations.md` 写进「验收前跑 workbench」一句（不动 `checklists/pm.md` 的 G1 计数段）· `README.md` 与文档站 `apps/document/content/advanced/05-task-runtime.md` 同步 workbench 用法 1 处（用户视角 `$NAO_SKILLS` 路径）。
- **非范围**：发布助手 C（`workbench release`）—— 理由：D3 定第二批。
- **非范围**：任何写操作（写文件/发 PR 评论/合并/关单/tag）—— 理由：D3 拍板纯 stdout 只读。
- **非范围**：改 QA/PM 红线、`test:t4:full` 判定、既有 `usage`/`tasks` 语义 —— 理由：只新增命令。

## 四、用户场景

- **PM 验收前**：`nao-fleet.sh workbench acceptance T698` → 检查表（每节 ✅/⚠️/❌ 与事实）→ 复制「验收评论草稿」到 PR 评论。
- **PM 巡检**：`nao-fleet.sh workbench stale` → 列出候选修补项（点名任务号 + 文件/原因）；无残留打印「无残留」。
- **离线**：无 gh/未认证 ⇒ PR/Issue 相关项标「未核（离线）」；文件缺失（无 qa-verify/无 token-usage.json）⇒ 对应节「未核/无记录」，不阻断，rc=0。
- **用法错误**：缺任务号 / 未知子模式 ⇒ stderr 提示 + rc=2。

## 五、业务规则

- **入口**：`nao-fleet.sh workbench <acceptance|stale> [任务号]`（D3 拍板 A）。
- **只读**：命令永不写文件、不调用 gh 写操作、不发评论、不合并、不关单；运行前后工作区不变（`git status --porcelain` 空）。
- **AC 解析**：从任务目录 `prd.md` 的 §七 宽松解析 `- **ACn**` 行（n 为数字/字母），解析不到标「未解析」，不猜不编造。
- **门禁数字**：从 `qa-verify.md` 文本抽取（`exit=<n>`、`PASS=<n>`、`SKIP=<n>`、`DEGRADE=<n>`、`NOTE=<n>` 等既有格式）；读不到标「未核」。
- **在线项**：`gh pr view`/`gh issue view`（有 gh 且已认证时）；不可用/未认证/超时 ⇒「未核（离线）」，绝不写成通过；不阻断，rc=0。
- **用量**：读任务目录 `token-usage.json`（T695 产物）合计 cost 与 token 数；不存在刻「无记录」；不生成/不修改该文件。
- **stale 本地面**：扫 `task-idx.md` / `task-archive.md` / `tasks/*/` / git 本地 ref 与当前分支：进行中任务无目录或无分支/0 提交、已合并/已关闭任务在 task-idx 残留或 archive 缺行、任务目录缺 `kickoff.md` / `prd.md`（feat/docs）/ `qa-verify.md`（已验收类）、文中 `task-idx` 重复行等；逐条输出。
- **stale 在线面**：`gh issue list --state open` / PR 查询比对（已合并任务对应 Issue 仍 Open；PR 正文缺 `Closes`）——按任务号/分支关联；失败降级标未核。
- **输出确定性**：小节固定顺序、条目按任务号/路径排序；输出可 diff。
- **help**：`FLEET_COMMANDS` 增 `workbench`（单一事实，按既有契约同步 `cases/62` 命令数与 `06` 函数计数、`functions.txt` 总数）；`workbench -h` 自篇可见用法/退出码。
- **文档**：`pm-operations.md` 写进 1 句（验收前跑 `workbench acceptance`，只作辅助不替代判断）；README 与文档站 `05-task-runtime.md` 各同步 1 处（不裸写机制路径）。

## 六、NFRs

- **离线**：无网络也可运行（在线项标未核）。
- **可测**：夹具驱动（临时仓/任务目录 + 假 gh 脚本或离线环境变量开关）；断言取 stdout 行与 rc。
- **确定性**：同输入同输出（条目排序固定）。
- **可回滚**：新命令 + 用例 + 文档，单条 revert 可退。
- **性能**：本地读取若干小文件，秒级返回。

## 七、AC

验证接缝候选：新增 `tests/t4/cases/94`（夹具任务目录 + 假 gh/离线）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents` + `--case 06`/`62`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务（`prd.md` 含 AC 列表、`qa-verify.md` 含门禁数字、`token-usage.json`、归档行已提交、分支干净），When `workbench acceptance <编号>`，Then 输出固定 7 节检查表（PR / 分支 / 归档 / QA 门禁 / AC 列表 / 用量 / 验收评论草稿），各节事实与夹具一致（AC 逐条列出、门禁数字与 qa-verify 一致、用量 cost 来自 json），rc=0。

### 异常

- **AC2**：Given 缺失 `qa-verify.md` / 无 `token-usage.json` / 无 gh 或未认证（夹具/开关模拟），When acceptance，Then 对应项标「未核」或「无记录」，其它项照出，rc=0，且没有任何「未核」被写成 ✅/通过。

### 边界

- **AC3**：Given 本地夹具（进行中任务分支已删或 0 提交、归档缺行、task-idx 残留已归档行、任务目录缺 kickoff/qa-verify），When `workbench stale`，Then 逐条列出候选修补项（点名任务号 + 原因/路径，顺序确定）；干净夹具 ⇒ 打印「无残留」+ rc=0。

### 负向闭环

- **AC4**：Given 假 gh 夹具（已合并任务对应 Issue 仍 Open / PR 正文缺 `Closes`），When `workbench stale`，Then 列出对应在线项；gh 不可用时标「未核（离线）」+ rc=0，且不得把未核写成通过（离线与在线两态均覆盖）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `bash .agents/scripts/nao-fleet.sh check` · `npm run check:agents` · `bash tests/t4/run.sh --case 94` · `--case 06` · `--case 62`，Then 均 rc=0；`workbench` 在 `--help` 顶层与 `workbench -h` 可见；运行 workbench 后 `git status --porcelain` 为空（只读自证）；`pm-operations.md` 有 1 句接入且 `checklists/pm.md` G1 计数未变；README 与文档站 `05-task-runtime.md` 各 1 处同步、`user-view-check` rc=0。

## 八、上线闭环

- **发布节奏**：MINOR（新增命令）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM（D3 决策口径）。
- **怎么改**：改 workbench 输出节/选项须同步 help 自篇 + 用例 94 + 文档；改 `FLEET_COMMANDS` 须同步命令数契约。
- **ADR**：不需要 —— 理由：读侧只读命令，无架构取舍。
