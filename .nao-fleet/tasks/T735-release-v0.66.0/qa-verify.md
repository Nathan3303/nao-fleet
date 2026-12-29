# QA 独立验收报告 · T735（更新产品基线并发布 v0.66.0）

- 状态：已定稿 · 更新：2026-12-29 · Owner：qa
- 指针：`.nao-fleet/tasks/T735-release-v0.66.0/prd.md` §七 AC1–AC6 · `kickoff.md` · `release-notes-v0.66.0.md`
- 被测：分支 `feat/587-release-v0.66.0` · 提交 `e72b035efb9d549df45fdf42760db2972ded4f6c`
- 派单范围：独立验收 T735 AC1–AC6（product.md 事实同步 / 版本 3 行 / notes 用户正文 / PR 元数据 / 准备态）+ 发布前全量门禁（QA 亲自执行，全量只跑一次）；未执行 `npm publish`、tag、Release、npm 核验回填与归档行提交（归 PM / 用户）。
- 派单作用域与变异：断言作用域 = `package.json`/`package-lock.json` 版本 3 字段 · notes 用户正文（`## 技术细节` 之前逐行扫描）· product.md 行数/章节/表格与事实逐条 · 文档字段与实现逐字 · 全量门禁 rc 与精确计数；无功能代码改动、无新增测试变异；全量内用例 98 的「变异 3 组必红」自证 PASS，用例 73 命中的静态断言暴露用例 98 裸用 `-u NAO_SKILLS`（见 DEF-T735-01）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=1

## 测试计划

- 测什么：AC1 product.md 事实/结构/非目标段；AC2 版本 3 行、依赖未动、notes 状态/标题/无表格/用户正文无内部痕迹、`release prep`、PR 元数据；AC3 分支基线/工作区干净/tag 未提前创建/未写「已核验」；AC4 发布前全量 `test:t4:full` 与 check/check:agents/user-view-check/文档站 build/check:links/release prep；AC5 notes 单源与合前归档准备；AC6 事实与实现/文档一致性。
- 不测什么：`npm publish`、tag/Release 创建与 npm 核验回填（发布后由 PM/用户执行）；真实发布后 npm integrity 比对（未发布）；视觉/UI（无 UI 改动，不适用用户验收清单）。
- 风险评估：最高风险为发布前全量门禁非绿（已实测命中：用例 73 静态断言失败，阻塞发布）；其余风险（notes 夹带内部痕迹 / 提前写「已核验」/ product.md 事实夸大）经逐行扫描 + `release prep` + 实现/文档对照复核，均未命中。

## 分层对齐

- 静态核验层：product.md / package* 版本 / notes / PR / 文档指针逐字核对（对应发布准备与文档契约）。
- 回归层：`npm run test:t4:full` 全量 87 例（含用例 97 CRLF 任务层解析、用例 98 Taste 决策习惯记忆与既有契约用例），覆盖单元/夹具/集成/E2E 替身与真机 herdr/PI；实测 86 PASS / 1 FAIL。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：全量内各态由现有用例覆盖；本次汇总 `RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）`（FAIL=1、SKIP=0、DEGRADE=0），失败项为用例 73 静态 lint，非功能路径失败；本任务无新增功能断言。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程数据传递；门禁自身经文件/参数/返回值与退出码传递。

## ① 跑了什么命令（逐字）

```bash
# 元数据与静态核对
git status --short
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

# 门禁
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh workbench release prep T735
npm run test:t4:full    # 单次执行（无第二份并行），rc=1，墙钟 983s
npm run build --prefix apps/document
npm run check:links --prefix apps/document
```

## ② 实测数字

- 被测 HEAD：`e72b035efb9d549df45fdf42760db2972ded4f6c`（全量门禁在 `e72b035` 上执行；启动前 `git status --porcelain` 0 行，单次全量无第二份并行）。
- `npm run test:t4:full`：rc=1 · 墙钟 983s（16m23s）· 87 例（86 PASS / 1 FAIL）· 断言 PASS=6262 / FAIL=1 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17）· 汇总行 `RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）`。
  - 唯一失败用例：`73  FAIL  夹具忽略宿主 NAO_FLEET（#381）：单点清两变量 / 无裸 -u NAO_SKILLS / 正控读夹具 + 负控读真仓`。
  - 失败断言（1 条）：`[FAIL] ② 无裸 -u NAO_SKILLS（所有调用点经 T4_NAO_UNSET_ARGS）（期望= 实际=/home/nathan/Projects/nao-fleet/tests/t4/cases/98-taste.sh:255:  ( cd "$CL" && env -u NAO_FLEET -u NAO_SKILLS -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \）`；用例 73 其余 11 条断言 PASS，用例 73 汇总 `RESULT: FAIL (1 项断言未过)`。
  - 其余 86 例全部 `RESULT: PASS`（含用例 98 Taste PASS、用例 97 CRLF PASS）。
- NOTE 白名单明细（17）：`06:static-contract` ×2、`09:backend-gate`、`15:backend-gate` ×3、`19:backend-gate`、`20:backend-gate`、`30:backend-gate`、`31:backend-gate`、`32:backend-gate`、`33:backend-gate`、`34:backend-gate`、`38:backend-gate` ×2、`40:backend-gate` ×2。
- `check`：rc=0 · `check: OK · roles=7 · files=138`
- `npm run check:agents`：rc=0
- `user-view-check`：rc=0 · `✓ 扫描 40 个文件，未发现裸写机制路径（rc=0）`
- 文档站 `build`：rc=0（`build complete in 4.11s`）；`check:links`：rc=0 · `✓ AC7 通过：扫描 127 个文件（html 41）· 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件`
- `workbench release prep T735`：rc=0 · notes 存在/状态 待核验/无表格/标题 v0.66.0（与文件名一致） · 版本一致 package.json=0.66.0 · package-lock.json=0.66.0 · PR #588 OPEN 含「文档同步」是 / `Closes #587` 是 · `notes 用户正文核对：✅ 无内部痕迹` · 归档/工作区节：task-idx 仍存在 T735 行、task-archive 缺归档行、工作区干净（执行时 qa-verify 未落盘，门禁数字显示未核属预期）。
- 用例数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` 语义口径与汇总一致 = 87（含 97、98）。
- 版本 3 字段：`package.json` `0.66.0` · `package-lock.json` 顶层 `0.66.0` · `packages[""]` `0.66.0`；`git show --stat e72b035` = 4 files changed, 11 insertions(+), 7 deletions(-)；package 两文件 diff 仅版本 3 行，依赖未动。
- product.md：`wc -l` = 101（≤120）· `##` 章节 = 10 · 表格行 = 0；notes：标题 `# v0.66.0` · 状态 待核验 · 表格行 0 · 用户正文（技术细节前）内部痕迹命中 0 · 「已核验」命中 0。
- 规程/技能：`.agents/skills/*.md` = 18 个（含 README ⇒ 扁平规程 17 份）；taste 模板 `_shared.md.example` / `role.md.example` 均在。
- 准备态：`origin/main` = `6ab124ec01faf24ac4c741491d35a222f3d48258`，`merge-base HEAD origin/main` = 同值（基于 main，超前 3 提交）· 工作区 0 改动 · `v0.66.0` tag 本地 0 / 远端 0。

## 缺陷（闭环）

- DEF-T735-01 · P0（阻塞发布）· Open · owner rd-infra —— 发布前全量门禁 `test:t4:full` 用例 73 静态断言失败：`tests/t4/cases/98-taste.sh:255` 裸写 `env -u NAO_FLEET -u NAO_SKILLS ...`，违反「所有调用点经 `T4_NAO_UNSET_ARGS`」契约（用例 73 的判据 `② 无裸 -u NAO_SKILLS`），导致 87 例中 1 FAIL、全量 rc=1。期望修复：将用例 98 该调用点改为使用 `"${T4_NAO_UNSET_ARGS[@]}"`（或等价的单点清除数组），使用例 73 / 98 同绿且全量重跑 rc=0；须经 PM 确认 T735 红线「不改测试」的处置（修复归 RD 同任务分支或另立任务）后复验。详见 `defects.md`。

## ③ 逐 AC 结论

- **AC1**：PASS —— `wc -l .nao-fleet/product.md` = 101（≤120）、10 章、表格行 0；现状能力含 Taste 条目（`.nao-fleet/taste/_shared.md` + `<role>.md` 文件、`tasks brief --role` / `ensure` 注入与 shared 10 / role 5 上限、`check` warn-only lint、规程 `taste-memory.md` 17 份、测试 87 例）；已发布版本 `0.65.1（v0.66.0 发布核验后回填；以发版说明与 npm 为准）`；事实源指针更新为 `.nao-fleet/tasks/T735-release-v0.66.0/release-notes-v0.66.0.md` 并保留 T732–T711 历史；变更记录追加 1 行含「确认人：用户确认（2026-12-29）」；diff 仅命中现状能力 1 行 / 事实源指针 1 行 / 变更记录 1 行，非目标段未改。
- **AC2**：PASS —— 版本 3 字段均 0.66.0、依赖未动（`git show --stat e72b035` + diff 仅版本行）；notes 状态「待核验」、无表格、标题 `# v0.66.0`、用户正文逐行扫描内部文件名/路径/内部任务号/内部术语命中 0、无「已核验」；`workbench release prep T735` rc=0 且 notes 用户正文核对 ✅ 无内部痕迹、版本一致；PR #588 正文含「文档同步」节与 `Closes #587`（base `main`）。
- **AC3**：PASS（准备态）—— 分支基于 `origin/main`（`merge-base` = `6ab124e`，超前 3 提交）、工作区干净、`v0.66.0` tag 本地/远端均 0；未发布态 notes 写「待核验」、product.md 写 0.65.1，无提前写「已核验」违规；发布后 latest≠0.66.0 或 integrity 不一致时禁写已核验的规则已由 notes/PRD 约束。
- **AC4**：FAIL —— `npm run test:t4:full` rc=1 · 87 例（86 PASS / 1 FAIL）· 断言 PASS=6262 / FAIL=1 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 墙钟 983s；唯一失败用例 73 的静态断言命中 `tests/t4/cases/98-taste.sh:255` 裸 `-u NAO_SKILLS`（DEF-T735-01）。其余门禁均 rc=0：`check` rc=0（`check: OK · roles=7 · files=138`）、`check:agents` rc=0、`user-view-check` rc=0（40 文件）、文档站 build rc=0 / check:links rc=0（127 文件 / 41 html / 外链 0）、`release prep T735` rc=0。按 AC4「若 SKIP≠0/DEGRADE≠0/失败 ⇒ 发布中止修复重跑」，**发布中止**，不补跑第二份全量。
- **AC5**：PASS（合前准备态）—— notes 为待发布单源文件（`--notes-file` 就绪）、标题裸 `v0.66.0`、PR 含 `Closes #587`（合并自动关单）；tag/Release 创建与同源比对、归档行（task-idx 删 T735 + task-archive 加归档行含空闲快照）按流程由 PM 在合前/发布阶段完成，当前缺归档行属预期。
- **AC6**：PASS —— product.md Taste 描述与实现一致（共享 10 / 角色 5 配额、240 字节、候选/畸形不注入、warn-only 不改 rc 见 `.agents/skills/taste-memory.md:29/56/61-62` 与 `.agents/scripts/fleet/lib/check.sh:1401-1402/1540/1595`）、规程 17 份与 `apps/document/content/skills.md:3/133` 一致、用例 87 与 `--list` 一致、未发布不写已发布；`docs/INSTALL.md` 新增 Taste 目录 / `--role` 注入 / check 提示面说明与实现一致，文档同步无缺口。

## ④ 未覆盖项与理由

- `npm publish`、tag、GitHub Release、`workbench release verify 0.66.0` 与发布后回填（notes 已核验 + product.md 0.65.1→0.66.0 + 变更记录回填）：发布后动作，归 PM / 用户，QA 不执行。
- 归档行与空闲快照：按流程由 PM 在验收通过后、合并前提交，本轮未做。
- 视觉/UI 呈现：无 UI 改动，不适用用户验收清单。
- 全量重跑：因 AC4 失败需先修复 DEF-T735-01 后重跑；本轮按「全量只跑一次、失败即中止」未执行第二份。

## 结论（放行 / 不放行）

**不放行**。AC1 / AC2 / AC3 / AC5 / AC6 准备态 PASS，但 AC4 发布前全量门禁 FAIL（`test:t4:full` rc=1，87 例中 86 PASS / 1 FAIL，DEF-T735-01：用例 73 静态断言命中 `tests/t4/cases/98-taste.sh:255` 裸 `-u NAO_SKILLS`），按 AC4 发布中止；须先修复该测试契约缺陷并重跑全量 87 例全 PASS（FAIL=0 / SKIP=0 / DEGRADE=0）后由 QA 复验放行。已知残留：发布后 tag/Release/npm 核验回填与合前归档行仍待 PM/用户按流程完成。
