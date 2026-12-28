# QA 独立验收报告 · T730（更新产品基线并发布 v0.65.0）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T730-release-v0.65.0/prd.md` §七 AC1–AC6 · `kickoff.md`
- 被测：分支 `feat/576-release-v0.65.0` · 提交 `8019e331b0f083278c4d7109415291bdcd3f68db`（notes 修复 DEF-T730-01；代码/版本基线 `1e55e213b57a5798dd49756b7e0f726e0a868e6d` · PR #577 · Draft）
- 派单范围：独立验收 AC1–AC6（product.md 事实同步与约束 / 版本 3 行与 notes 用户正文重点复核 / 准备态 / 发布前全量门禁只跑一次 / Release 与归档待发布项）+ DEF-T730-01 复验；未改功能代码、notes 或版本；未执行 tag/Release/npm publish。
- 派单作用域与变异：断言作用域 = 版本号 3 行（`package.json` + `package-lock.json` 顶层与 `packages[""]`）逐行 diff / notes 用户正文逐行扫描（本次更新 + 请留意，至下一个 `##`）/ product.md 行数章节表格与事实逐条 / 文档字段与实现逐字 / 门禁 rc 与计数。无功能代码改动，变异以数据/文档面分歧实测：notes 用户正文 L12/L19 的 `tests/t4/run.sh` 绕过 `workbench_notes_lint`（词表无 `tests/` 前缀）被 QA 独立扫描命中（1 类 2 行 4 处）⇒ 必红；product.md 非目标段 diff 为 0、版本号仅 3 行 diff、依赖 0 行 diff 为正控。
- 测试环境：Linux 7.3.11-1-omarchy x86_64 · GNU bash 5.3.20 · Node v24.22.3 · 机制包 version `0.65.0`。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> 按 T730 workflow（feat：gates `qa-verify.md` / `check`）保留适用项；无 repro gate 写 `na`；`docs-build` 含文档站 build + check:links；`regression-test` = 发布前全量 `npm run test:t4:full`。

## 测试计划

- 测什么：
  - AC1：product.md 现状能力补 T728（draft feedback / feedback.source_repo / 外循环 triage）与 T729（模型文档口径 / tests/t4/run.sh 执行位 / E2-1 证据豁免）；已发布 0.64.0 待核验回填；事实源指针含 v0.65.0 notes 并保留历史；变更记录 1 行含确认人；95 行 ≤120 / 10 固定章 / 无表格；非目标段未改。
  - AC2（重点，含复验）：notes 用户正文（本次更新/请留意）逐行独立扫描无内部文件名/路径/内部任务号/内部术语；`workbench release prep T730` rc=0 与 notes 核对行；版本 3 行=0.65.0 且依赖 0 行改动；notes 状态待核验/无表格/标题 v0.65.0；PR #577 正文含「文档同步」节与 `Closes #576`；无「已核验」违规。
  - AC3：准备态——分支基于 origin/main、工作区干净、本地/远端无 v0.65.0 tag；发布后核验异常分支（latest≠0.65.0 / integrity 不一致）本轮未触发。
  - AC4：发布前全量门禁（QA 亲自执行，全量只跑一次不并行）：`test:t4:full` rc 与 85 例各态精确计数、`check`、`check:agents`、`user-view-check`、文档站 build/check:links、`workbench release prep T730`。
  - AC5/AC6：notes 与 Release 同源待发布、标题裸 v0.65.0；tag 指向 main 合并提交/Issue 自动关闭/归档行与空闲快照属合并与发布环节；product.md 与实现/文档一致、文档同步无缺口。
- 不测什么：真实 `npm publish`（用户执行）、tag/Release 创建与 npm registry 核验（发布后回填）；合后归档行/空闲快照提交（PM 合前）；视觉/UI 呈现（无 UI 呈现改动，不适用）。
- 风险评估：最高风险为 notes 用户正文残留内部痕迹（自动化词表漏检）与发布门禁降级（SKIP/DEGRADE）。已用人工逐行独立扫描 + `workbench release prep` 双重核对；全量门禁一次实跑至完成并记录各态计数。

## 分层对齐

- 契约/静态：product.md 约束与事实、版本 3 行 diff、notes 正文独立扫描、文档同步 grep、PR 元数据、E2-1 豁免断言与可执行位静态核对。
- 单元/用例：全量 85 例（含 T728 新增 case 94 workbench feedback 各态与 case 78 配置校验、T729 case 06 E2-1 边界/变异断言）。
- 集成/CLI：`nao-fleet.sh check`、`workbench release prep T730`、`check:agents`（tsc）、`user-view-check`、文档站 build/check:links。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：全量 85 例 PASS、SKIP=0、DEGRADE=0、NOTE=17（全部白名单）；无中止。notes 用户正文故障态（内部路径残留）以独立扫描复现并入库 DEF-T730-01。
- 视觉验收四判据：不适用（无 UI 呈现改动）。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程业务数据传递。核对通过 git diff / 文件读取 / 命令 stdout+rc 完成；全量门禁单进程完整执行（14:40:42 → 14:57:54）。

## ① 跑了什么命令（逐字）

```bash
cd /home/nathan/Projects/nao-fleet
git status --short
git branch --show-current
git log --oneline -5
git tag -l 'v0.65.0'
git ls-remote --tags origin v0.65.0
git merge-base HEAD origin/main
git rev-parse origin/main
git show --stat 1e55e21
git show --stat --oneline 8019e33
git show 8019e33 -- .nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md
git diff 3717a93..1e55e21 -- package.json package-lock.json
git diff 3717a93..1e55e21 -- .nao-fleet/product.md
git show --stat --oneline 3717a93 f487df9 30a6b38 960ba92
gh pr view 577 --json title,state,isDraft,body,headRefName,baseRefName,url
wc -l .nao-fleet/product.md
grep -n '^#' .nao-fleet/product.md
grep -n '^|' .nao-fleet/product.md
node -e "const p=require('./package.json'),l=require('./package-lock.json');console.log(p.version,l.version,l.packages&&l.packages['']&&l.packages[''].version)"
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh workbench release prep T730
npm run build --prefix apps/document
npm run check:links --prefix apps/document
npm run test:t4:full
nl -ba .nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md | sed -n '1,25p'
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- 文档站 `build`：rc=0（`build complete in 4.37s`）
- 文档站 `check:links`：rc=0（扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件）
- `user-view-check`：rc=0（扫描 39 个文件，无裸写机制路径）
- `workbench release prep T730`：rc=0（复验输出：标题 v0.65.0 · 状态待核验 · 无表格 · 版本一致 0.65.0 · PR #577 含「文档同步」与 Closes #576 · 工作区干净 · 缺归档行属预期 · notes 用户正文核对：`✅ 无内部痕迹`；首轮同命令曾因词表缺 `tests/` 前缀漏检，见 DEF-T730-01）
- `npm run test:t4:full`：rc=0 · 85 例全 PASS（用例 01–96 共 85 例 · PASS=85 · FAIL=0）· SKIP=0 · DEGRADE=0 · NOTE=17（全部命中白名单：`06:static-contract`×2、`09:backend-gate`×1、`15:backend-gate`×4、`19:backend-gate`×1、`20:backend-gate`×1、`30:backend-gate`×1、`31:backend-gate`×1、`32:backend-gate`×1、`33:backend-gate`×1、`34:backend-gate`×1、`38:backend-gate`×2、`40:backend-gate`×2）· `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 墙钟 14:40:42 → 14:57:54（17 分 12 秒）；基线提交 `1e55e21`，全量仅跑一次未重跑（DEF-T730-01 修复 `8019e33` 仅改 notes 文档）
- 版本：`package.json=0.65.0` · `package-lock.json` 顶层 `=0.65.0` · `packages[""]=0.65.0`；`git show --stat 1e55e21` 仅 3 文件（product.md / package.json / package-lock.json），version diff 仅 3 行，依赖 0 行改动
- product.md：95 行 · 10 个固定章标题 · 表格 grep 0 行 · 变更记录新增 1 行含「确认人：用户确认（2026-12-28）」· 事实源指针含 T730 notes 并保留 T727/T724/T717/T714/T711 历史
- 准备态：`git status --short` 空 · HEAD 基于 `origin/main`（merge-base=960ba92 = origin/main）· 本地/远端 `v0.65.0` tag 均不存在（0 条）
- PR #577：OPEN · isDraft=true · head=`feat/576-release-v0.65.0` · base=`main` · 正文含「## 文档同步」节与 `Closes #576`
- notes 用户正文独立扫描（复验 `8019e33`）：本次更新 L8–L12、请留意 L16–L19 逐行扫描 0 处内部文件名/路径（含 `tests/`、`scripts/`、`.sh`、`.md` 等）/内部任务号/内部实现术语；`8019e33` 已将 `tests/t4/run.sh` 与内部口径改为用户措辞（L12/L19），内部路径仅保留在允许的 `技术细节（可略过）` L30；`git show --stat 8019e33` 仅 `release-notes-v0.65.0.md` 1 文件（2 行改写）
- 复验门禁：`workbench release prep T730` rc=0（标题 v0.65.0 · 状态待核验 · 无表格 · 版本一致 0.65.0 · PR 含「文档同步」+ Closes #576 · notes 用户正文核对 ✅ 无内部痕迹）· `check` rc=0（`roles=7 · files=135`）· 工作区干净

## 缺陷（闭环）

- **DEF-T730-01**（P1 · **Closed**）· `.nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md` L12/L19 用户正文含内部文件路径 `tests/t4/run.sh`（4 处）与内部实现口径；`workbench_notes_lint` 词表漏 `tests/` 前缀导致 prep 误报「✅ 无内部痕迹」。修复提交 `8019e33` 后 QA 复验通过：用户正文逐行扫描清零、技术细节 L30 保留允许内部口径、prep/check rc=0，状态 Closed（详见 `defects.md`）。
- **OBS-01**（观察项，不阻塞）· `workbench_notes_lint` 词表缺 `tests/`、`scripts/` 等路径前缀，建议另立任务补词表与回归用例。

## ③ 逐 AC 结论

- **AC1**：PASS —— product.md 95 行（≤120）/ 10 固定章 / 无表格；diff 仅动现状能力、事实源指针、变更记录：现状能力补 T728（draft feedback / `feedback.source_repo` / 外循环 triage，与 `.agents/scripts/fleet/lib/workbench.sh`、`config.sh`、`mechanism-evolution.md` §七一致）与 T729（三页模型口径、`tests/t4/run.sh` mode `-rwxr-xr-x` 100755、E2-1 `tests/t4/cases/06-contract-guards.sh:610` 豁免）；已发布版本写 `0.64.0（v0.65.0 发布核验后回填…）`；事实源含 T730 notes 并保留历史；变更记录追加 1 行含确认人；非目标段 0 行改动。
- **AC2**：PASS（复验）—— 版本 3 行=0.65.0 且依赖未动（diff 仅 3 行）✓；notes 状态待核验、无表格、标题 `# v0.65.0` ✓；`workbench release prep T730` rc=0 且输出 notes 核对 ✅ ✓；PR #577 含「文档同步」节与 `Closes #576` ✓；无「已核验」违规 ✓；**原 FAIL 项 DEF-T730-01 经 `8019e33` 修复后复验通过：L8–L12/L16–L19 用户正文 0 内部路径/内部口径，内部细节仅在 L30 技术细节允许区**。
- **AC3**：PASS（准备态）—— 分支基于 origin/main（merge-base=960ba92=origin/main）、工作区干净、本地与远端均无 `v0.65.0` tag；发布后「latest≠0.65.0 或 integrity 不一致不得写已核验」为发布后核验环节，本轮未触发且 notes 状态保持待核验。
- **AC4**：PASS —— 全量 `npm run test:t4:full` rc=0（85 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 全白名单 · RESULT: PASS · 17分12秒）；`check` rc=0（roles=7 · files=135）、`check:agents` rc=0、user-view-check rc=0（39 文件）、文档站 build rc=0 / check:links rc=0（124 文件 / 319 属性）、release prep rc=0。
- **AC5**：未核（准备态符合，发布/合并环节待办）—— notes 标题裸 `v0.65.0`、状态待核验、单一道上权威落盘；PR 正文含 `Closes #576`；Release 创建、tag 指向 main 合并提交、归档行与空闲快照（PM 合前提交）尚未发生，待发布/合前复核。
- **AC6**：PASS —— product.md 对 T728/T729 描述无夸大（命令/配置/协议/执行位/豁免均与实现与文档一致，未把待发布写成已发布，已发布版本仍记 0.64.0 待回填）；文档同步经 T728/T729 提交核对（README、INSTALL、文档站三页模型口径、workbench/fleet-config/05-task-runtime、Issue 模板、协议/skills）且 build/check:links/user-view-check 全 rc=0，无缺口。

## ④ 未覆盖项与理由

- 发布后项（tag 指向 main 合并提交、GitHub Release 与 notes 同源、Issue #576 自动关闭、npm latest/integrity/tarball 核验与 product.md/notes 回填、归档行与空闲快照）：未到发布/合并时点，归 PM/RD 后续步骤与 QA 发布后核验；本轮仅核对准备态。
- 真实 `npm publish`：按红线由用户本地执行，QA 不执行。
- 视觉/UI 呈现：不适用：无 UI 呈现改动。
- `workbench_notes_lint` 词表未覆盖 `tests/` 等路径前缀：记为 OBS-01 观察项，修复另立任务，不阻塞本单放行。
- 全量重跑：未重跑（`8019e33` 仅改 notes 文档，PM 指示无需重跑；全量数字沿用 1e55e21 85/85 PASS 一次实跑结果）。

## 结论（放行 / 不放行）

**放行**。AC1/AC2/AC3/AC4/AC6 全部 PASS，AC5 准备态符合且发布/合并后项待 PM/RD/QA 按流程闭环；DEF-T730-01 已由 `8019e33` 修复并经 QA 复验 Closed。全量门禁 85/85 PASS（SKIP=0 · DEGRADE=0 · NOTE=17 白名单，仅 1e55e21 跑一次）；复验门禁 prep/check rc=0。已知残留：OBS-01 notes lint 词表缺路径前缀（观察项，另立任务）；发布后 tag/Release/npm 核验与归档行按流程待办。
