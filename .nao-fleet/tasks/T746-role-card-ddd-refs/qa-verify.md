# QA 独立验收报告 · T746（同步 rd-be/rd-fe 角色卡旧 DDD/UI 技能引用）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T746-role-card-ddd-refs/kickoff.md`（AC1–AC4）· PR #610（`Closes #609`）
- 被测：分支 `chore/609-t746` · 提交 `9a232e4`（PR #610 OPEN/Draft，`chore/609-t746` → `main`）
- 派单范围：轻量静态独立验收 T746 AC1–AC4（两卡旧引用清理/版本/行数、case 61 静态断言与变异、范围守恒、文档同步与广播归口）；**不跑全量**；未改两卡/测试/其它文件（仅新增本报告）；不广播、不合并、不发布。
- 派单作用域与变异：断言作用域 = 两张卡逐行 diff + 全文旧串精确子串 grep + frontmatter `version/updated` 行解析 + `wc -l` 行数 + case 61 静态扫描（整文件 token）与 git diff 路径面；变异 = case 61 T746 变异 A（rd-be 恢复「等级差异与代码骨架」）/ B（rd-fe 删 `uiux-design.md` 指针）/ C（rd-fe `version: 21→20`）实跑必红且还原复绿；既有 T736 变异 A/B/C 与 T745 变异 A–E 同用例仍全过。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=na · regression-test=0

> chore 必选 gate = `qa-verify.md` + `check`；AC 另要求 `check:agents` 与目标用例 61/06/42。`docs-build=na`（本单无用户文档改动，未跑文档站构建）、`repro=na`（无 fix repro）；`regression-test=0` 指目标用例 61/06/42 全 PASS（**非全量**）。跑门禁时静默工作区：`git status --porcelain` 空、同一工作区无并行门禁，HEAD `9a232e4`。

## 三身份核对（可否 / 范围外 / 发现）

- **可否（可行性）**：能 —— AC1–AC4 全部 PASS；两卡已对齐 T745 后的 DDD/UI 技能口径与按需原则，版本/更新日期/行数正确，静态断言与变异有效，范围守恒；QA 放行。
- **范围外（未做）**：全量 `test:t4:full`；**广播** `card rd-be v20` / `card rd-fe v21`（归 PM 验收后执行并贴 PR/回执留证，QA 未代广播、未改卡）；`product.md` 现状能力中的卡片版本/行数/updated 基线（AC4 禁止改，留后续发布任务）；不做全卡去栈重构；合并/发布/tag；视觉/UI 呈现验收（不适用）。
- **发现（不阻塞本单）**：
  - case 61 的 T745 扫描从禁 `ddd-strategic` 列表里整体移除了 `.agents/prompts`（而非仅排除本次允许的 rd-be/rd-fe 两卡），其余 5 张卡不再有「禁引入 ddd-strategic」守卫；T736 仍守 7 卡 role/version/updated/行数/反模式，其它 5 卡零改动也已由 git diff 独立确认。建议后续把该守卫收窄为「其余 5 卡不得含 ddd-strategic」。
  - `backend-developer.md:24/33-38` 仍保留既有「务实分级 L1/L2/L3 / §三 落地分级（默认参考）」，与 line 40「不套固定等级 / 骨架」并存；属 T746 明确范围外（不做全卡去栈重构、其它内容无意外删改，diff 未触碰该段），不判 FAIL，建议后续口径统一时评估。
  - `.nao-fleet/product.md:54` 仍记录 rd-fe20 / rd-be19 / updated 2026-12-30 与旧行数（rd-fe93）；按 AC4 `product.md` 零改动，属预期残留，留发布任务同步。

## 测试计划

- 测什么：
  - AC1：`backend-developer.md` 原 13/18/40/58 四个改写点、version 20、updated 2026-12-31、≤100 行、其它内容无意外删改。
  - AC2：`frontend-developer.md` 原 13/19/51/64 四个改写点 + 新增 `uiux-design.md` 按需指针、version 21、updated 2026-12-31、≤100 行、其它内容无意外删改。
  - AC3：case 61 diff 的 T736 期望同步（含 updated 逐卡期望）与 T745 扫描调整；T746 断言覆盖版本/updated/行数/旧串清零/新指针；变异 A/B/C 必红且还原复绿；实跑 check/check:agents/case 61/06/42；files=142 / functions=384 / 例数 87。
  - AC4：`git diff main...HEAD --stat` 与 `git show --stat 9a232e4` 范围；禁止面零改动；旧串实际 grep；PR 正文含文档同步节 + `Closes #609`；广播归 PM 待办。
- 不测什么：全量 `test:t4:full` / `npm test`（kickoff 门禁明确不跑）、文档站 build/check:links 与 user-view-check（无用户文档/页面改动，不适用）、视觉呈现人工验收、真实下游会话加载新卡（静态验收）。
- 风险评估：最高风险为「角色卡旧串残留/新指针缺失」与「改版未 bump 或超行预算」；以两卡逐行 diff、旧串精确 grep、case 61 真仓扫描 + 3 组变异负控 + 既有 T736/T745 变异覆盖缓解。次风险为 T745 守卫收窄遗漏（见发现）。

## 分层对齐

- 文档/配置层（两张角色卡 + case 61 + task 文件/task-idx）：逐行 diff、grep、frontmatter/行数解析、`check`。
- 契约/回归层：`--case 61`（T736/T745/T746 静态断言与变异）、`--case 06`（files/functions 契约）、`--case 42`（设计循环静态契约，含 rd-fe 卡指针）。
- 各态断言：成功态 = check / check:agents / 61 / 06 / 42 全 rc=0 + RESULT PASS；失败有输出 = T746 变异 A/B/C 必红并点名 `文件:旧串/缺新标记/version` 且每条还原复绿，T736 变异 A/B/C 与 T745 变异 A–E 全过；失败无输出 = 不适用：本单为静态文档/技能验收，无外部服务失败面；无凭据/超时 = 不适用：纯本地静态验证，零网络/零凭据。

## 数据通道

- 被测实现的数据通道 = 仓库内角色卡与测试脚本文本文件（`.agents/prompts/{backend-developer,frontend-developer}.md`、`tests/t4/cases/61-rule-carriers.sh`、任务目录与 `task-idx`），断言经 `git diff`、文件全文/行段、`grep`、`sed` frontmatter 解析、`wc -l` 与命令输出读取，不依赖全局变量。
- 子 shell / 子进程已实跑：`bash tests/t4/run.sh --case …`、`npm run …`、`gh pr view`；门禁运行前后 `git status --porcelain` 空（写本报告前），临时夹具/日志在 `/tmp` 或 t4 私有缓存（收尾已清理）。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline -5
git show --stat 9a232e4; git show --shortstat --oneline 9a232e4
git diff main...HEAD --name-status; git diff main...HEAD --stat
git diff main...HEAD -- .agents/prompts/backend-developer.md .agents/prompts/frontend-developer.md
git diff main...HEAD -- tests/t4/cases/61-rule-carriers.sh
git diff main...HEAD -- .nao-fleet/task-idx.md
git diff --name-only main...HEAD -- .agents/skills .agents/templates .agents/checklists .agents/common apps/document bin .agents/scripts .agents/roles.yaml .agents/workflows.yaml package.json .nao-fleet/product.md .nao-fleet/notes docs .agents/prompts/product-manager.md .agents/prompts/architecture-designer.md .agents/prompts/uiux-designer.md .agents/prompts/test-engineer.md .agents/prompts/infra-engineer.md
wc -l .agents/prompts/backend-developer.md .agents/prompts/frontend-developer.md
grep -nE '等级差异与代码骨架|「UI/UX 落地」|UI/UX 落地|骨架见技能包|骨架、场景速决、命名、误区|骨架、事务、事件、命名、误区|无项目约定时按其默认参考' .agents/prompts/backend-developer.md .agents/prompts/frontend-developer.md
grep -rnE '等级差异与代码骨架|「UI/UX 落地」|骨架见技能包|骨架、场景速决、命名、误区' .agents apps/document/content
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 42
gh pr view 610 --json state,isDraft,title,headRefName,baseRefName,body --jq '{state,isDraft,title,headRefName,baseRefName,body}'
```

## ② 实测数字

- 环境：静默工作区 `git status --porcelain` 空 · HEAD `9a232e4` · 分支 `chore/609-t746`。
- `check`：rc=0 / `check: OK · roles=7 · files=142`。
- `npm run check:agents`：rc=0。
- 注册用例：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = **87**；functions：`grep -cvE '^\s*(#|$)' .agents/scripts/fleet/functions.txt` = **384**（均不变）。
- 目标用例（均 `RESULT: PASS`，SKIP=0 · DEGRADE=0）：
  - `--case 61`：rc=0 · PASS=186 · FAIL=0 · NOTE=0（T746 真仓断言 + 夹具基线 + 变异 A/B/C 必红各条 + 还原复绿，另 T736 变异 A/B/C、T745 变异 A–E 全过；较 T745 的 178 增加 8 条）
  - `--case 06`：rc=0 · PASS=401 · FAIL=0 · NOTE=2（白名单 `06:static-contract`×2，`files=142`）
  - `--case 42`：rc=0 · PASS=45 · FAIL=0 · NOTE=0
- 两卡：`backend-developer.md` **87 行**（≤100），`version: 20`，`updated: 2026-12-31`；`frontend-developer.md` **94 行**（≤100），`version: 21`，`updated: 2026-12-31`。
- 旧串 grep（两卡、7 个 kickoff token）：输出为空 / 0 hits（`OLD_STRINGS_ZERO`）；`.agents` + `apps/document/content` 全仓扫描 kickoff 列表四组 token 亦 0 命中。
- 改动面：`git show --shortstat 9a232e4` = `3 files changed, 93 insertions(+), 24 deletions(-)`（两卡 + case61）；`git diff --shortstat main...HEAD` = `6 files changed, 113 insertions(+), 26 deletions(-)`（+ task-idx、T746 kickoff/workflow）。白名单外文件 0 改动（forbidden diff 空）；`files=142` 守恒（本单无新增机制文件）。
- PR #610：`OPEN` / `Draft=true` / head `chore/609-t746` / base `main`；正文含 `Closes #609`、`## 文档同步` 节、`## 调用点清单` 节；文档同步说明「仅角色卡内部指针同步，无用户文档/README 改动」与实况一致。

## 缺陷（闭环）

- 无（非阻塞观察见「三身份核对·发现」）

## ③ 逐 AC 结论

- **AC1**：PASS —— `backend-developer.md` 逐行 diff 仅 5 处（frontmatter + 原 13/18/40/58）：原 13 改为「项目采用 DDD 或任务启用 DDD 时按需读：栈无关原则、落地判据、反模式；未做战略梳理先读 `ddd-strategic.md`」；原 18 去掉「按其默认参考（DDD / 四层 / 落地分级）」并写明项目优先/未启用不强行套 DDD/默认四层/默认骨架；原 40 改为「先按项目现状与业务本质判断；启用 DDD 时读落地判据与反模式（不套固定等级 / 骨架）」，旧串「等级差异与代码骨架」清零；原 58 指针更新为实现细节→`backend-ddd-details.md`、命名/交付核对→`checklists/rd-be.md`；`version: 20`、`updated: 2026-12-31`、87 行 ≤100；其它段落无意外删改（diff 仅上述 hunk）。
- **AC2**：PASS —— `frontend-developer.md` 逐行 diff 仅预期 hunk：原 13 技能描述更新为按需/栈无关原则/落地判据/反模式/先读 `ddd-strategic.md`，新增精炼 `uiux-design.md` 按需指针（1 行）；原 19 去掉默认 DDD 分层/DI 强制，改项目优先/按需；原 51（现 52）改为读 `uiux-design.md` + frontend-design，不再指 `frontend-ddd-details.md「UI/UX 落地」`（旧串清零）；原 64（现 65）去掉「骨架见技能包」，改为项目现有框架/约定优先、仅启用 DDD 时按端口/用例组装与 DTO 边界落地、无固定组件骨架；`version: 21`、`updated: 2026-12-31`、94 行 ≤100；其它段落无意外删改。
- **AC3**：PASS —— case 61 diff：T736 扫描表由「7 卡统一 updated=2026-12-30」改为逐卡 `|ver|uexp` 期望（rd-be20/rd-fe21 + 2026-12-31，其余 5 卡保持原版本与 2026-12-30），仍覆盖 7 卡 role/version/updated/行数/反模式且收紧为逐卡日期；T745 扫描因两卡合法引入 `ddd-strategic` 而放宽（核心技能/模板/UI/文档/零越界断言仍在，见发现项收窄建议）；新增 `t746_scan` 覆盖两卡 version 20/21 + updated 2026-12-31 + 行数 ≤100 + 7 个旧串清零 + 新指针/新描述，含真仓/夹具基线/变异 A/B/C 必红与还原复绿。实跑 case 61 PASS=186、06 PASS=401（NOTE=2 白名单）、42 PASS=45，全 rc=0；check rc=0（roles=7 · files=142）、check:agents rc=0；functions=384、例数 87 守恒。
- **AC4**：PASS —— `main...HEAD` 6 文件 = 两张卡 + `tests/t4/cases/61-rule-carriers.sh` + T746 任务目录（kickoff/workflow）+ `task-idx`（PM 立项）；`git show --stat 9a232e4` = 仅两卡 + case61；其它角色卡/技能/模板/检查表/文档站/scripts/bin/roles.yaml/workflows.yaml/package.json/product.md/notes 0 改动；旧串 grep 0（两卡 7 token + 全仓 kickoff 四组 token）；PR #610 正文含「文档同步」节与 `Closes #609`，文档同步说明合理（无用户文档改动）。**广播项：`card rd-be v20` / `card rd-fe v21` 归 PM 验收后经 intercom 执行并留证；QA 本轮未代广播、未改卡。**

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按 kickoff 门禁与派单明确不跑，留发版前/批次 QA。
- PM 广播（`card rd-be v20` / `card rd-fe v21`）：AC4 待办归 PM 验收后执行；本轮 QA 未广播，待 PM 留证。
- 文档站 build/check:links 与 user-view-check：`docs-build=na`，不适用：本单无用户文档/页面改动（PR 文档同步节已说明）；`check:agents` 与静态用例已覆盖本单契约。
- 视觉/UI 呈现人工验收：不适用：纯角色卡/测试静态改动，无用户可见视觉。
- 非阻塞观察（不属 AC 失败）：T745 扫描对其它 5 卡守卫收窄、rd-be 卡既有 L1–L3/落地分级段并存、`product.md` 卡片版本基线待发布任务同步（见「发现」）。

## 结论（放行 / 不放行）

**放行。** AC1–AC4 全部 PASS，门禁 `check=0 · docs-build=na · repro=na · regression-test=0`（chore 必选 `qa-verify.md` + `check` 齐备），目标用例 61/06/42 全 PASS 且 T746 变异 A/B/C 与既有 T736/T745 变异均有效。已知残留：PM 验收后广播两卡版本并留证；全量测试归发版前；`product.md` 基线留发布任务；两处非阻塞观察见「发现」。
