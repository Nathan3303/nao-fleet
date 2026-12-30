# QA 独立验收报告 · T736（角色卡内核优化）

- 状态：已定稿（缺陷 D1 已复验关闭，放行） · 更新：2026-12-30 · Owner：qa
- 指针：`.nao-fleet/tasks/T736-role-card-kernel/prd.md` §七 AC1–AC5 · `kickoff.md`
- 被测：分支 `feat/589-t736` · 提交 `daaa6eb`（修复 D1 后 HEAD；初验基线 `c1bfa48`）· PR #590（Draft）
- 派单范围：独立验收 AC1–AC5（内核/7 卡接入/栈解耦/反模式/瘦身与规则不丢/版本广播/静态断言与门禁/文档同步）。范围外：发布（本轮不发布）、全量测试（归发版前）、功能源码/脚本/CLI 改动验证。
- 派单作用域与变异：静态断言覆盖内核标记 + 7 卡关键标记/标题/行数/frontmatter + 默认口径技能 + 用例；抽查 case 61 的 3 组变异（摘内核指针/恢复旧栈身份/恢复 arch 99.99% 预设）实测全命中。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · check-agents=0 · user-view-check=0 · cases=0

## 测试计划

- 测什么：AC1 内核与 7 卡接入及 check 豁免；AC2 栈解耦与默认口径技能；AC3 反模式/行数预算/规则不丢（含跨文件引用一致性）；AC4 frontmatter 与广播；AC5 断言、差分边界、文档站与目标用例门禁。
- 不测什么：全量 `npm test`（放批次收尾/发版前）；不验证运行时代码（本任务未改功能源码）。
- 风险评估：最高风险为角色卡瘦身/重编号导致的跨文件引用失配（已发现，见缺陷 D1）。

## 分层对齐

- 静态断言（case 61 T736 块）覆盖提示词/文档契约；case 06/17/73/75/98 覆盖既有契约与适配；文档站 build/check:links 覆盖页面生成与链接；user-view-check 覆盖用户视角路径。
- 各态断言：真仓绿态；变异 A/B/C 红态均命中；还原复绿；门禁失败即非零退出。

## 数据通道

- 文件静态核对 + 命令 stdout/rc + 用例执行结果；无跨进程业务数据传递。变异通过夹具临时副本注入并由 `t4_assert_contains` 校验。

## ① 跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents --silent
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 17
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 73
bash tests/t4/run.sh --case 75
bash tests/t4/run.sh --case 98
bash tests/t4/run.sh --case 18
bash tests/t4/run.sh --case 42
bash tests/t4/run.sh --case 24
git show --stat c1bfa48
git diff --name-only 99e50fb c1bfa48 -- package.json .nao-fleet/product.md .nao-fleet/task-archive.md .nao-fleet/task-idx.md .agents/scripts .agents/skills/taste-memory.md templates/taste
grep -rn --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=dist 'uiux-designer\.md' .agents apps/document/content tests
git show --stat daaa6eb
```

## ② 实测数字

- `check`：rc=0 · `check: OK · roles=7 · files=139`
- `npm run check:agents`：rc=0
- 文档站 `build`：rc=0（build complete in 5.20s）· `check:links`：rc=0（扫描 127 文件 / html 41 / 327 属性 / 外链 0）
- `user-view-check`：rc=0（扫描 40 文件）
- 用例 06：RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · NOTE=2（白名单 2）· DEGRADE=0
- 用例 17：RESULT: PASS · PASS=49 · FAIL=0 · SKIP=0 · NOTE=0 · DEGRADE=0
- 用例 61：RESULT: PASS · PASS=90 · FAIL=0 · SKIP=0 · NOTE=0 · DEGRADE=0（含 T736 新增断言与变异 A/B/C）
- 用例 73：RESULT: PASS · PASS=11 · FAIL=0 · SKIP=0 · NOTE=0 · DEGRADE=0
- 用例 75：RESULT: PASS · PASS=27 · FAIL=0 · SKIP=0 · NOTE=0 · DEGRADE=0
- 用例 98：RESULT: PASS · PASS=169 · FAIL=0 · SKIP=0 · NOTE=0 · DEGRADE=0
- 触达 18：PASS=67 · 42：PASS=45 · 24：PASS=78（均 FAIL=0）
- functions 守恒：case 06 断言 functions=384 三向守恒 PASS
- 复验（`daaa6eb`）：check rc=0（roles=7 files=139）· check:agents rc=0 · docs build rc=0 / check:links rc=0（127 文件/327 属性）· user-view-check rc=0（40 文件）· case 61 PASS=90 · 06 PASS=401/NOTE=2 · 17 PASS=49 · 75 PASS=27 · 98 PASS=169 · 触达 42 PASS=45 · 18 PASS=67 · 24 PASS=78 · 60 PASS=36（全 FAIL=0）
- 复验版本：pm 57 / uiux 11（updated 均 2026-12-30，role 不变），case 61 期望已同步 57/11；行数 pm142 / uiux80 仍达标；`daaa6eb` 仅 6 文件 +9 −9（5 处引用 + case 61 版本期望），无其它越界
- 行数：pm 142（≤180）· arch 97 · uiux 80 · rd-fe 93 · rd-be 87 · qa 86 · rd-infra 71（均 ≤100）· role-kernel.md 40 行（≤60，无表格）
- 越界检查：`package.json` / `.nao-fleet/product.md` / `task-archive.md` / `task-idx.md` / `.agents/scripts` / taste 技能与模板均无 diff（空）

## 缺陷（闭环）

- **D1 · 一般/P1 · Closed（Fixed + Verified）**：uiux 卡节号重排后 5 处跨文件/卡内指针失配（规则未丢但指向错误章节）：
  1. `.agents/checklists/uiux-designer.md:7` §七→§六（已修，指向硬性红线）。
  2. `.agents/checklists/deliverable-docs.md:155` §五→§四（已修，指向 BR2/BR2a 闸门）。
  3. `.agents/skills/uiux-design.md:24` §三→§二（已修，指向交付物/图源信息）。
  4. `.agents/prompts/product-manager.md:74` §五→§四（已修）。
  5. `.agents/prompts/uiux-designer.md:23` 卡内 §五→§四（已修）。
  修复提交：`daaa6eb`（6 files +9 −9，含 PM 56→57 / uiux 10→11 与 case 61 期望同步）；复验：5 处引用逐条核对正确、全仓 `uiux-designer.md §` 扫描无遗留失配（pm-routing §一 正确），广播 `card pm v57` / `card uiux-designer v11` 已发本仓在线 pm（PM 已收到）；门禁与用例全绿（见②）。台账见 `defects.md`。

## ③ 逐 AC 结论

- **AC1**：PASS —— `role-kernel.md` 40 行无表格，含上下文与优先级/用户当前指令/生效 Taste/双模式/输入输出/升级/信任边界/降级/协议指针；7 卡均以 `@.agents/common/role-kernel.md（常驻` 接入且卡内不重复内核正文；`check` rc=0 `roles=7 files=139`，case 61 T736 真仓断言 PASS。
- **AC2**：PASS —— 7 卡标题/身份无旧硬绑定（grep 仅历史报告 `docs/reports/T581-mechanism-review.md` 命中旧文，属历史冻结文档未改）；`architecture-designer.md` 无 `99.99%`/`企业级最佳实践`，核心原则已改业务驱动/简单性/规模预算；4 个默认口径文件均含「默认参考」+ 项目优先且 Go/Vue/DDD 方法论正文保留；rd-fe/qa 清单按条件适用同步；`apps/document/content/roles/*.md` 无栈/高可用写死表述，无需改动。
- **AC3**：PASS —— 行数预算（pm142/arch97/uiux80/rd-fe93/rd-be87/qa86/rd-infra71）与反模式（每卡 4–5 条）达标；PM 压缩保留红线/Gate/ask-me/无人值守/发布治理，UIUX 重排后卡内规则齐全；D1 的 5 处指针失配已由 `daaa6eb` 修复并复验无遗留。
- **AC4**：PASS —— 7 卡 `role` 与 roles.yaml 一致、version 基线各 +1（pm56/arch19/qa22/rd-fe20/rd-be19/uiux10/rd-infra13），D1 修复再 bump pm57 / uiux11，`updated: 2026-12-30`；本仓在线 pm 确认收到 7 行 `card <role> v<N>` 及 `card pm v57` / `card uiux-designer v11` 广播（他仓未广播符合范围）。备注：仓内无广播台账行，以 PM 回执为准。
- **AC5**：PASS —— case 61 新增断言覆盖内核标记/指针/栈解耦/arch 预设/默认口径技能/反模式/行数/frontmatter 且 3 组变异有效；case 98 仅同步 product 基线断言 0.65.1→0.66.0（T735 已核验 product=0.66.0，diff 与 product.md 均无越界）；`06` golden 138→139、functions=384 守恒；`daaa6eb` 无越界（仅 6 文件 +9 −9）；门禁全 rc=0；PR #590 正文含「文档同步」节与 `Closes #589`；归档行按 PRD 待 PM 合前提交。

## ④ 未覆盖项与理由

- 全量 `npm test`：不发版任务，按项目口径归发版前/批次收尾，本轮不跑。
- 视觉/UI 呈现验证：不适用（本任务无界面改动）。
- 他仓会话广播：范围外（PRD 明确不逐个广播）。

## 结论（放行 / 不放行）

**放行**。缺陷 D1 已由 `daaa6eb` 修复并复验关闭（5 处引用正确、版本/广播与 case 61 同步）；AC1–AC5 全 PASS，门禁全 rc=0（check roles=7 files=139；目标/触达用例 PASS）。残留：全量测试归发版前；本轮不发布；归档行由 PM 合前提交。
