# QA 独立验收报告 · T735（更新产品基线并发布 v0.66.0）

- 状态：已定稿 · 更新：2026-12-29 · Owner：qa
- 指针：`.nao-fleet/tasks/T735-release-v0.66.0/prd.md` §七 AC1–AC6 · `kickoff.md` · `release-notes-v0.66.0.md`
- 被测：分支 `feat/587-release-v0.66.0` · 提交 `619f09fc731885b113953c41052b0f107654de04`（功能/文档/版本交付 `e72b035`，测试契约修复 `619f09f`）
- 派单范围：独立验收 T735 AC1–AC6（product.md 事实同步 / 版本 3 行 / notes 用户正文 / PR 元数据 / 准备态）+ 发布前全量门禁（QA 亲自执行；首轮全量暴露 DEF-T735-01，RD 修复后本轮按只跑一次原则复跑一次全量）；未执行 `npm publish`、tag、Release、npm 核验回填与归档行提交（归 PM / 用户）。
- 派单作用域与变异：断言作用域 = `package.json`/`package-lock.json` 版本 3 字段 · notes 用户正文（`## 技术细节` 之前逐行扫描）· product.md 行数/章节/表格与事实逐条 · 文档字段与实现逐字 · 全量门禁 rc 与精确计数；无功能代码改动、无新增测试变异；全量内用例 97 / 98 的变异自证 PASS。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：AC1 product.md 事实/结构/非目标段；AC2 版本 3 行、依赖未动、notes 状态/标题/无表格/用户正文无内部痕迹、`release prep`、PR 元数据；AC3 分支基线/工作区干净/tag 未提前创建/未写「已核验」；AC4 发布前全量 `test:t4:full` 与 check/check:agents/user-view-check/文档站 build/check:links/release prep；AC5 notes 单源与合前归档准备；AC6 事实与实现/文档一致性；DEF-T735-01 修复复验（用例 73/98/06 与全量重跑）。
- 不测什么：`npm publish`、tag/Release 创建与 npm 核验回填（发布后由 PM/用户执行）；真实发布后 npm integrity 比对（未发布）；视觉/UI（无 UI 改动，不适用用户验收清单）。
- 风险评估：最高风险为发布前全量门禁非绿；首轮已命并用例 73 静态契约缺陷（DEF-T735-01），修复为 `tests/t4/cases/98-taste.sh` 2 行（改用 `"${T4_NAO_UNSET_ARGS[@]}"`）；修复后目标用例 73/98/06 与全量 87 例全 PASS。其余风险（notes 夹带内部痕迹 / 提前写「已核验」/ product.md 事实夸大）经逐行扫描 + `release prep` + 实现/文档对照复核，均未命中。

## 分层对齐

- 静态核验层：product.md / package* 版本 / notes / PR / 文档指针逐字核对（对应发布准备与文档契约），并核对 `619f09f` diff 仅 1 文件 2 行。
- 回归层：`npm run test:t4:full` 全量 87 例（含用例 97 CRLF 任务层解析、用例 98 Taste 决策习惯记忆与既有契约用例），覆盖单元/夹具/集成/E2E 替身与真机 herdr/PI；修复后实测 87 PASS。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：全量内各态由现有用例覆盖；最终汇总 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）`（FAIL=0、SKIP=0、DEGRADE=0）；本任务无新增功能断言。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程数据传递；门禁自身经文件/参数/返回值与退出码传递。

## ① 跑了什么命令（逐字）

```bash
# 元数据与静态核对
git status --short
git fetch origin --quiet
git log --oneline -4
git rev-parse HEAD origin/feat/587-release-v0.66.0
git show --stat 619f09f
git diff 619f09f^ 619f09f -- tests/t4/cases/98-taste.sh
grep -rn -- '-u NAO_SKILLS' tests/t4/cases/*.sh | grep -vE ':[0-9]+:[[:space:]]*#' | grep -v 'T4_NAO_UNSET_ARGS'
git branch --show-current
git log --oneline -3
git rev-parse HEAD origin/main
git merge-base HEAD origin/main
git rev-list --count origin/main..HEAD
git merge-base --is-ancestor origin/main HEAD
git tag --list 'v0.66.0' | wc -l
git ls-remote --tags origin v0.66.0 | wc -l
git show --stat e72b035
git diff e72b035^ e72b035 -- package.json package-lock.json
git diff e72b035^ e72b035 -- .nao-fleet/product.md
git diff e72b035^ e72b035 -- docs/INSTALL.md
wc -l .nao-fleet/product.md
grep -c '^## ' .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md
grep -n '^|' .nao-fleet/product.md
sed -n '1,20p' .nao-fleet/tasks/T735-release-v0.66.0/release-notes-v0.66.0.md | grep -nE '(docs/|\.agents|\.nao-fleet|apps/|T[0-9]{2,4}|tasks/[A-Za-z]|[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+\.(md|sh|js|mjs|ts)|/home/|/Users/|internal|内部)'
grep -n '已核验' .nao-fleet/tasks/T735-release-v0.66.0/release-notes-v0.66.0.md
grep -c '^|' .nao-fleet/tasks/T735-release-v0.66.0/release-notes-v0.66.0.md
ls .agents/skills/*.md | wc -l
ls .agents/templates/taste/
bash tests/t4/run.sh --list | tail -5
gh pr view 588 --json title,body,state,isDraft,headRefName,baseRefName

# 目标复跑（修复后）
bash tests/t4/run.sh --case 73
bash tests/t4/run.sh --case 98
bash tests/t4/run.sh --case 06
bash .agents/scripts/nao-fleet.sh check

# 发布前全量（修复后单次执行，无第二份并行）
npm run test:t4:full
npm run check:agents
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh workbench release prep T735
npm run build --prefix apps/document
npm run check:links --prefix apps/document
```

## ② 实测数字

- 被测 HEAD：`619f09fc731885b113953c41052b0f107654de04`；修复 diff 仅 `tests/t4/cases/98-taste.sh` 1 文件 2 行（`run_check_to()` 改用 `"${T4_NAO_UNSET_ARGS[@]}"`，与 `tests/t4/lib.sh:235-239` 单点清除口径一致；未改功能/其它测试/notes/product）。
- 目标复跑（修复后，墙钟合计 135s）：`--case 73` RESULT: PASS（断言通过 11 条 · 无 SKIP / DEGRADE / NOTE）；`--case 98` RESULT: PASS（断言通过 169 条 · 无 SKIP / DEGRADE / NOTE）；`--case 06` RESULT: PASS（断言通过 401 条 · NOTE 2 条白名单 · 无 SKIP / DEGRADE）。
- `npm run test:t4:full`：rc=0 · 墙钟 987s（16m27s）· 87 例（87/87 PASS）· 断言 PASS=6263 / FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17）· 汇总行 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）`。
- NOTE 白名单明细（17）：`06:static-contract` ×2、`09:backend-gate`、`15:backend-gate` ×3、`19:backend-gate`、`20:backend-gate`、`30:backend-gate`、`31:backend-gate`、`32:backend-gate`、`33:backend-gate`、`34:backend-gate`、`38:backend-gate` ×2、`40:backend-gate` ×2。
- `check`：rc=0 · `check: OK · roles=7 · files=138`
- `npm run check:agents`：rc=0
- `user-view-check`：rc=0 · `✓ 扫描 40 个文件，未发现裸写机制路径（rc=0）`
- 文档站 `build`：rc=0（`build complete in 4.34s`）；`check:links`：rc=0 · `✓ AC7 通过：扫描 127 个文件（html 41）· 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件`
- `workbench release prep T735`：rc=0 · notes 存在/状态 待核验/无表格/标题 v0.66.0（与文件名一致） · 版本一致 package.json=0.66.0 · package-lock.json=0.66.0 · PR #588 OPEN 含「文档同步」是 / `Closes #587` 是 · `notes 用户正文核对：✅ 无内部痕迹` · 归档/工作区节：task-idx 仍存在 T735 行、task-archive 缺归档行、工作区干净（归档行待 PM 合前提交属预期）。
- 用例数：`bash tests/t4/run.sh --list` 汇总一致 = 87（含 97、98）。
- 版本 3 字段：`package.json` `0.66.0` · `package-lock.json` 顶层 `0.66.0` · `packages[""]` `0.66.0`；`git show --stat e72b035` = 4 files changed, 11 insertions(+), 7 deletions(-)；package 两文件 diff 仅版本 3 行，依赖未动。
- product.md：`wc -l` = 101（≤120）· `##` 章节 = 10 · 表格行 = 0；notes：标题 `# v0.66.0` · 状态 待核验 · 表格行 0 · 用户正文（技术细节前）内部痕迹命中 0 · 「已核验」命中 0。
- 规程/技能：`.agents/skills/*.md` = 18 个（含 README ⇒ 扁平规程 17 份）；taste 模板 `_shared.md.example` / `role.md.example` 均在。
- 准备态：`origin/main` = `6ab124ec01faf24ac4c741491d35a222f3d48258`，`merge-base HEAD origin/main` 为其祖先（基于 main）· 工作区 0 改动 · `v0.66.0` tag 本地 0 / 远端 0。

## 缺陷（闭环）

- DEF-T735-01 · P0（阻塞发布）· **Closed**（Fixed → Verified → Closed）· owner rd-infra · 复验通过 —— 首轮全量门禁 `test:t4:full` 用例 73 静态断言命中 `tests/t4/cases/98-taste.sh:255` 裸写 `env -u ... -u NAO_SKILLS`，违反「所有调用点经 `T4_NAO_UNSET_ARGS`」契约，导致全量未通过。修复提交 `619f09fc731885b113953c41052b0f107654de04`：仅 `tests/t4/cases/98-taste.sh` 2 行，改为 `env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}"`；无裸 `-u NAO_SKILLS`。复验证据：用例 73 断言通过 11 条、用例 98 断言通过 169 条、用例 06 断言通过 401 条（NOTE 2 条白名单）、`check` rc=0（files=138）；全量重跑 rc=0 · 87/87 PASS · 断言 PASS=6263 / FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 墙钟 987s。详见 `defects.md`。

## ③ 逐 AC 结论

- **AC1**：PASS —— `wc -l .nao-fleet/product.md` = 101（≤120）、10 章、表格行 0；现状能力含 Taste 条目（`.nao-fleet/taste/_shared.md` + `<role>.md` 文件、`tasks brief --role` / `ensure` 注入与 shared 10 / role 5 上限、`check` warn-only lint、规程 `taste-memory.md` 17 份、测试 87 例）；已发布版本 `0.65.1（v0.66.0 发布核验后回填；以发版说明与 npm 为准）`；事实源指针更新为 `.nao-fleet/tasks/T735-release-v0.66.0/release-notes-v0.66.0.md` 并保留 T732–T711 历史；变更记录追加 1 行含「确认人：用户确认（2026-12-29）」；diff 仅命中现状能力 1 行 / 事实源指针 1 行 / 变更记录 1 行，非目标段未改。
- **AC2**：PASS —— 版本 3 字段均 0.66.0、依赖未动（`git show --stat e72b035` + diff 仅版本行）；notes 状态「待核验」、无表格、标题 `# v0.66.0`、用户正文逐行扫描内部文件名/路径/内部任务号/内部术语命中 0、无「已核验」；`workbench release prep T735` rc=0 且 notes 用户正文核对 ✅ 无内部痕迹、版本一致；PR #588 正文含「文档同步」节与 `Closes #587`（base `main`）。
- **AC3**：PASS（准备态）—— 分支基于 `origin/main`（`merge-base` 为其祖先，超前提交含 `619f09f`）、工作区干净、`v0.66.0` tag 本地/远端均 0；未发布态 notes 写「待核验」、product.md 写 0.65.1，无提前写「已核验」违规；发布后 latest≠0.66.0 或 integrity 不一致时禁写已核验的规则已由 notes/PRD 约束。
- **AC4**：PASS —— 修复 DEF-T735-01 后 `npm run test:t4:full` rc=0 · 87 例全 PASS（87/87）· 断言 PASS=6263 / FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 墙钟 987s（16m27s）；目标复跑 `--case 73` 断言通过 11 条、`--case 98` 断言通过 169 条、`--case 06` 断言通过 401 条（NOTE 2 条白名单）；`check` rc=0（`check: OK · roles=7 · files=138`）、`check:agents` rc=0、`user-view-check` rc=0（40 文件）、文档站 build rc=0 / check:links rc=0（127 文件 / 41 html / 外链 0）、`release prep T735` rc=0。
- **AC5**：PASS（合前准备态）—— notes 为待发布单源文件（`--notes-file` 就绪）、标题裸 `v0.66.0`、PR 含 `Closes #587`（合并自动关单）；tag/Release 创建与同源比对、归档行（task-idx 删 T735 + task-archive 加归档行含空闲快照）按流程由 PM 在合前/发布阶段完成，当前缺归档行属预期。
- **AC6**：PASS —— product.md Taste 描述与实现一致（共享 10 / 角色 5 配额、240 字节、候选/畸形不注入、warn-only 不改 rc 见 `.agents/skills/taste-memory.md:29/56/61-62` 与 `.agents/scripts/fleet/lib/check.sh:1401-1402/1540/1595`）、规程 17 份与 `apps/document/content/skills.md:3/133` 一致、用例 87 与 `--list` 一致、未发布不写已发布；`docs/INSTALL.md` 新增 Taste 目录 / `--role` 注入 / check 提示面说明与实现一致，文档同步无缺口。测试修复 `619f09f` 仅恢复用例契约一致性，不改变功能/文档事实。

## ④ 未覆盖项与理由

- `npm publish`、tag、GitHub Release、`workbench release verify 0.66.0` 与发布后回填（notes 已核验 + product.md 0.65.1→0.66.0 + 变更记录回填）：发布后动作，归 PM / 用户，QA 不执行。
- 归档行与空闲快照：按流程由 PM 在验收通过后、合并前提交，本轮未做。
- 视觉/UI 呈现：无 UI 改动，不适用用户验收清单。

## 结论（放行 / 不放行）

**放行**。AC1–AC6 准备态全部 PASS；修复 DEF-T735-01（`619f09f`）后发布前全量门禁 rc=0（87/87 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 墙钟 987s），其余门禁全 rc=0。已知残留 = 发布后 tag/Release/npm 核验回填与合前归档行由 PM/用户按流程完成。
