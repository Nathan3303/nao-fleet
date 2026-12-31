# QA 独立验收报告 · T747（收口 DDD v1 观察项：扫描收窄 / 分级措辞 / product 基线）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T747-ddd-observations/kickoff.md`（AC1–AC4）· PR #612（`Closes #611`）
- 被测：分支 `chore/611-t747` · 提交 `be0d00f`（PR #612 OPEN/Draft，`chore/611-t747` → `main`）
- 派单范围：轻量静态独立验收 T747 AC1–AC4（T745 扫描豁免收窄 + 变异 F、两卡分级措辞与版本 bump、product.md 基线刷新、范围与门禁）；**不跑全量**；未改两卡/测试/product/任务文件（仅新增本报告）；不广播、不合并、不发布。
- 派单作用域与变异：断言作用域 = case 61 静态扫描（角色卡逐文件 token + 豁免白名单 + 其它 5 卡禁引）、两卡逐行 diff / 旧串清零 / 版本与行数、product.md 全文事实与结构断言（10 章/无表格/≤120/版本 0.67.0）、git diff 路径面；变异 = T745 变异 F（向其它卡 product-manager 注入 `ddd-strategic` ⇒ 必红并还原复绿）、T747 变异 A（product 计数回退 17 份）/ B（rd-fe 去掉「项目无约定时参考」）实跑必红并还原复绿，另 T745 变异 A–E、T746 变异 A/B/C 同用例仍全过。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=na · regression-test=0

> chore 必选 gate = `qa-verify.md` + `check`；AC 另要求 `check:agents` 与目标用例 61/06/42/98。`docs-build=na`（本单无文档站用户页面改动，未跑文档站构建）、`repro=na`（无 fix repro）；`regression-test=0` 指目标用例 61/06/42/98 全 PASS（**非全量**）。跑门禁时静默工作区：`git status --porcelain` 空、同一工作区无并行门禁，HEAD `be0d00f`。

## 三身份核对（可否 / 范围外 / 发现）

- **可否（可行性）**：能 —— AC1–AC4 全部 PASS；T745 角色卡守卫已收窄为仅豁免 rd-be/rd-fe 两卡且变异 F 有效；两卡分级措辞与按需口径一致并正确 bump；product.md 基线事实与仓内真值一致；范围守恒；QA 放行。
- **范围外（未做）**：全量 `test:t4:full`；**广播** `card rd-be v21` / `card rd-fe v22`（归 PM 验收后经 intercom 执行并贴 PR/回执留证，QA 未代广播、未改卡）；发布/版本号变更（product 与 package 保持 0.67.0，不发布/不建 tag）；文档站 build/check:links 与 user-view-check（无文档站用户页面改动，`docs-build=na`）；视觉/UI 呈现验收（不适用）；合并。
- **发现（不阻塞本单）**：
  - T745 扫描同时移除了 `.nao-fleet/product.md` 的「禁引 `ddd-strategic`」守卫（注释：product 现状能力由 T747 允许事实指针），与 AC3 要求 product 记录 DDD 事实一致；该文件改由 `t747_scan` 的 DDD 事实/非目标断言（含旧计数回退必红）兜底，属合理同步放宽。
  - `backend-developer.md:24`「**务实分级**」条目仍列 L1/L2/L3 而未直接带限定词，由 §三 标题「落地分级（默认参考，项目无约定时）」与 line 40「上方分级仅作项目无约定时参考」限定；旧矛盾串（`不套固定等级 / 骨架`、旧标题、前端旧「务实分级**：」）已清零，不判 FAIL。

## 测试计划

- 测什么：
  - AC1：case 61 `t745_scan` 对 `.agents/prompts/*.md` 遍历并仅豁免 `backend-developer.md` / `frontend-developer.md`，其余 5 卡（product-manager / architecture-designer / uiux-designer / test-engineer / infra-engineer）出现 `ddd-strategic` 必报 `.agents/prompts/<card>:禁越界ddd-strategic`；变异 F 注入必红 + 还原复绿；T745 变异 A–E 仍有效；`t746_scan` 期望 be=21/fe=22 且 T746 变异 A/B/C 仍有效。
  - AC2：两卡逐段 diff 与旧/新措辞 grep：backend §三标题 + line 40 口径；frontend §一 务实分级口径；version 21/22、updated 2026-12-31、行数 87/94（≤100）；无意外删改其它内容。
  - AC3：product.md 108 行 ≤120 / 10 章 / 0 表格 / 版本 0.67.0 未改；按需读规程 18 份；DDD v1 现状条目事实与仓内真值逐项核对（技能/模板/PRD 节/指针/文档站/角色卡版本与行数/不自动生成 domain）；事实源与变更记录追加行；case 98 product 断言通过。
  - AC4：`git diff main...HEAD --stat` / `git show --stat be0d00f` 路径面；禁止面（其它角色卡/技能/模板/检查表/文档站/scripts/bin/roles/workflows/package/notes/历史）0 改动；`check` / `check:agents` / 61 / 06 / 42 / 98 实跑；files=142 / functions=384 / 例数 87 守恒；PR 正文含文档同步节 + `Closes #611`。
- 不测什么：全量 `test:t4:full` / `npm test`（kickoff 不跑）、文档站 build/check:links 与 user-view-check（无用户文档变更，不适用）、发布/广播/合并、视觉呈现人工验收、真实下游会话加载新卡（静态验收）。
- 风险评估：最高风险为「其它 5 卡越界守卫被整段删掉/变异空转」与「product 基线事实与仓内真值漂移」；以扫描逐文件遍历 + 变异 F 实跑必红/还原复绿、product 逐项事实核对 + `t747_scan` 旧计数必红变异 + case 98 实跑缓解。

## 分层对齐

- 文档/配置层（两卡 + product.md + task 文件/task-idx + case 61/98）：逐行 diff、精确 grep、frontmatter/行数/章节/表格解析、`check`。
- 契约/回归层：`--case 61`（T736/T745/T746/T747 静态断言与变异）、`--case 06`（files/functions 契约）、`--case 42`（设计循环静态契约）、`--case 98`（product 规程 18 份等相关断言）。
- 各态断言：成功态 = check / check:agents / 61 / 06 / 42 / 98 全 rc=0 + RESULT PASS；失败有输出 = T745 变异 F、T747 变异 A/B 必红并点名具体 token（另 T745 A–E、T746 A/B/C 全过），每条还原复绿；失败无输出 = 不适用：本单为静态文档/技能验收，无外部服务失败面；无凭据/超时 = 不适用：纯本地静态验证，零网络/零凭据。

## 数据通道

- 被测实现的数据通道 = 仓库内角色卡、产品基线、测试脚本与任务文件（`.agents/prompts/*.md`、`.nao-fleet/product.md`、`tests/t4/cases/*.sh`、任务目录与 `task-idx`），断言经 `git diff`、文件全文/行段、`grep`、`sed` frontmatter 解析、`wc -l`、章节/表格计数与命令输出读取，不依赖全局变量。
- 子 shell / 子进程已实跑：`bash tests/t4/run.sh --case …`、`npm run …`、`gh pr view`；门禁运行前后 `git status --porcelain` 空（写本报告前），临时夹具/日志在 `/tmp` 或 t4 私有缓存（收尾已清理）。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline -5
git show --stat be0d00f; git show --shortstat --oneline be0d00f
git diff main...HEAD --name-status; git diff main...HEAD --stat
git diff main...HEAD -- .agents/prompts/backend-developer.md .agents/prompts/frontend-developer.md
git diff main...HEAD -- tests/t4/cases/61-rule-carriers.sh tests/t4/cases/98-taste.sh
git diff main...HEAD -- .nao-fleet/product.md .nao-fleet/task-idx.md
git diff --name-only main...HEAD -- .agents/skills .agents/templates .agents/checklists .agents/common apps/document bin .agents/scripts .agents/roles.yaml .agents/workflows.yaml package.json package-lock.json .nao-fleet/notes docs .agents/prompts/product-manager.md .agents/prompts/architecture-designer.md .agents/prompts/uiux-designer.md .agents/prompts/test-engineer.md .agents/prompts/infra-engineer.md
wc -l .agents/prompts/backend-developer.md .agents/prompts/frontend-developer.md .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md; grep -c '^|' .nao-fleet/product.md
grep -n '已发布 npm 版本\|按需读规程\|card version\|updated\|/advanced/ddd\|T745\|T746\|T747' .nao-fleet/product.md
grep -nE '不套固定等级 / 骨架|## 三、落地分级（默认参考）$|务实分级\*\*：<5k|不套固定代码骨架|上方分级仅作项目无约定时参考|务实分级（项目无约定时参考）|项目已有架构/约定优先' .agents/prompts/backend-developer.md .agents/prompts/frontend-developer.md
for f in .agents/prompts/*.md; do printf '%s: ' "$(basename $f)"; grep -E '^(version|updated):' "$f" | tr '\n' ' '; echo; done
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt
find .agents/skills -maxdepth 1 -type f -name '*.md' | wc -l
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 42
bash tests/t4/run.sh --case 98
gh pr view 612 --json state,isDraft,title,headRefName,baseRefName,body --jq '{state,isDraft,title,headRefName,baseRefName,body}'
```

## ② 实测数字

- 环境：静默工作区 `git status --porcelain` 空 · HEAD `be0d00f` · 分支 `chore/611-t747`。
- `check`：rc=0 / `check: OK · roles=7 · files=142`。
- `npm run check:agents`：rc=0。
- 注册用例：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = **87**；functions：`grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt` = **384**；`.agents/skills/*.md` = **19**（含 `README.md` ⇒ 扁平按需规程 **18 份**，与 product.md「按需读规程 18 份」一致）。
- 目标用例（均 `RESULT: PASS`，SKIP=0 · DEGRADE=0）：
  - `--case 61`：rc=0 · PASS=194 · FAIL=0 · NOTE=0（T745 真仓/夹具/变异 A–E/F、T746 真仓/夹具/变异 A/B/C、T747 真仓/夹具/变异 A/B 全 PASS，每条变异均还原复绿）
  - `--case 06`：rc=0 · PASS=401 · FAIL=0 · NOTE=2（白名单 `06:static-contract`×2，`files=142`）
  - `--case 42`：rc=0 · PASS=45 · FAIL=0 · NOTE=0
  - `--case 98`：rc=0 · PASS=169 · FAIL=0 · NOTE=0
- 两卡：`backend-developer.md` **87 行**（≤100）`version: 21` `updated: 2026-12-31`；`frontend-developer.md` **94 行**（≤100）`version: 22` `updated: 2026-12-31`；其余 5 卡版本/updated 保持 pm57/arch19/uiux11/qa22/infra13 + 2026-12-30。
- 旧/新措辞：旧串 `不套固定等级 / 骨架`、旧标题 `## 三、落地分级（默认参考）$`、前端旧 `务实分级**：<5k` 0 命中；新串 `不套固定代码骨架`、`上方分级仅作项目无约定时参考`、`务实分级（项目无约定时参考）`、`项目已有架构/约定优先` 均在位。
- product.md：**108 行**（≤120）/ **10** 个 `##` 固定章 / **0** 表格行；`已发布 npm 版本：0.67.0` 未变；`按需读规程 18 份`；角色卡行数 pm142/arch97/uiux80/rd-fe94/rd-be87/qa86/rd-infra71 与版本 pm57/arch19/qa22/rd-fe22/rd-be21/uiux11/rd-infra13 及 updated 2026-12-30（rd-be/rd-fe 2026-12-31）与 `wc -l` + frontmatter 实测逐项一致；DDD 现状条目的技能/模板/PRD 可选节/指针/文档站 `/advanced/ddd` + skills 18 份/不自动生成 `.nao-fleet/domain/` 均与仓内真值一致（文件存在性核对通过，`.nao-fleet/domain` 不存在）；事实源补 `.agents/templates/domain/` 与 `/advanced/ddd`，变更记录追加 2026-12-31 T745–T747 行（保持 0.67.0）。
- 改动面：`git show --shortstat be0d00f` = `5 files changed, 92 insertions(+), 21 deletions(-)`（两卡 + case61 + case98 + product.md）；`git diff --shortstat main...HEAD` = `8 files changed, 112 insertions(+), 23 deletions(-)`（+ task-idx、T747 kickoff/workflow）。禁止面 diff 空（其它角色卡/技能/模板/检查表/文档站/scripts/bin/roles/workflows/package/notes/docs/历史 0 改动）。
- PR #612：`OPEN` / `Draft=true` / head `chore/611-t747` / base `main`；正文含 `Closes #611`、`## 文档同步` 节、`## 调用点清单` 节，文档同步说明（product 基线刷新 + 文档站/README 无需改动 + 广播归 PM）与实况一致。

## 缺陷（闭环）

- 无（非阻塞说明见「三身份核对·发现」）

## ③ 逐 AC 结论

- **AC1**：PASS —— case 61 `t745_scan` 改为遍历 `"$root"/.agents/prompts/*.md`，仅 `case` 豁免 `backend-developer.md` / `frontend-developer.md` 两卡，其余卡命中 `ddd-strategic` 即记 `.agents/prompts/<card>:禁越界ddd-strategic;`；新增 T745 变异 F：向 `product-manager.md` 注入 `ddd-strategic` ⇒ `t745_scan` 返回该条（日志 PASS）并还原复绿；T745 变异 A–E 仍全 PASS；同时移除 `.nao-fleet/product.md` 的禁引守卫以匹配 AC3 事实指针（见发现）；`t746_scan` 期望更新为 backend=21 / frontend=22，T746 变异 A（旧串）/ B（缺 `uiux-design.md`）/ C（version 未 bump 21 vs 22）均 PASS 且还原复绿。
- **AC2**：PASS —— `backend-developer.md` §三标题改为 `## 三、落地分级（默认参考，项目无约定时）`，line 40 改为「按项目现状与业务本质判断…不套固定代码骨架；上方分级仅作项目无约定时参考」，旧串清零；`frontend-developer.md` §一 务实分级改为「务实分级（项目无约定时参考）…；项目已有架构/约定优先」，旧强制口径清零；两卡 diff 仅上述措辞与 version 行（backend 6 行、frontend 4 行），其它内容无意外删改；version 21/22、updated 2026-12-31、87/94 行 ≤100。
- **AC3**：PASS —— `product.md` 108 行 ≤120、10 章、0 表格、`已发布 npm 版本：0.67.0` 未改；按需读规程 17→18（实况 18 份）；新增「DDD 按需融入 v1（T745–T747）」现状条目（战略技能/战术瘦身/UI 归位/模板/PRD 可选节/可达指针/不自动生成 domain/文档站 `/advanced/ddd` + skills 18 份/角色卡 v21·v22/零新增 gate·config·workflow·脚本·CLI）与仓内真值逐项一致、无夸大；角色卡行数/版本/updated 与实测一致；事实源指针补 `.agents/templates/domain/` 与 `/advanced/ddd`；变更记录追加 1 行（保持 0.67.0、确认人 2026-12-31）；非目标/方向/优先级段未改；`t747_scan` 真仓 + 夹具基线 + 变异 A/B PASS，case 98 PASS（含 product 18 份断言）。
- **AC4**：PASS —— `main...HEAD` 8 文件 = 两卡 + `tests/t4/cases/61-rule-carriers.sh` + `tests/t4/cases/98-taste.sh` + `.nao-fleet/product.md` + T747 任务目录（kickoff/workflow）+ `task-idx`（PM 立项）；`git show --stat be0d00f` = 仅两卡 + case61 + case98 + product；禁止面 diff 空（其它角色卡/技能/模板/检查表/文档站/scripts/bin/roles/workflows/package/notes/历史 0 改动）；`check` rc=0（roles=7 · files=142）、`check:agents` rc=0、case 61/06/42/98 PASS，files=142 / functions=384 / 例数 87 守恒；PR #612 正文含「文档同步」节与 `Closes #611`。**广播项：`card rd-be v21` / `card rd-fe v22` 归 PM 验收后执行并留证；QA 未代广播、未改卡。**

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按 kickoff 门禁与派单明确不跑，留发版前/批次 QA。
- PM 广播（`card rd-be v21` / `card rd-fe v22`）：AC4 待办归 PM 验收后执行；本轮 QA 未广播，待 PM 留证。
- 文档站 build/check:links 与 user-view-check：`docs-build=na`，不适用：本单无文档站用户页面/README 改动（product.md 为内部产品基线）；`check` / `check:agents` / case 61·98 已覆盖本单契约。
- 视觉/UI 呈现人工验收：不适用：纯角色卡/测试/product 基线静态改动，无用户可见视觉。
- 非阻塞说明（不属 AC 失败）：T745 扫描对 product.md 禁引守卫同步移除（由 `t747_scan` 事实断言兜底）；rd-be line 24 分级条目由 §三标题与 line 40 限定（见「发现」）。

## 结论（放行 / 不放行）

**放行。** AC1–AC4 全部 PASS，门禁 `check=0 · docs-build=na · repro=na · regression-test=0`（chore 必选 `qa-verify.md` + `check` 齐备），目标用例 61/06/42/98 全 PASS 且 T745 变异 F、T747 变异 A/B 与既有 T745 A–E、T746 A/B/C 均有效。已知残留：PM 验收后广播 `rd-be v21` / `rd-fe v22` 并留证；全量测试归发版前；本单不发布、版本保持 0.67.0。
