# QA 独立验收报告 · T732（更新产品基线并发布 v0.65.1）

- 状态：已定稿 · 更新：2026-12-29 · Owner：qa
- 指针：`.nao-fleet/tasks/T732-release-v0.65.1/prd.md` §七 AC1–AC6 · `kickoff.md` · `release-notes-v0.65.1.md`
- 被测：分支 `feat/581-release-v0.65.1` · 提交 `1c391dc7e729fc6729729ca797d96b5e5a194ff4`
- 派单范围：独立验收 T732 AC1–AC6（product.md 事实同步 / 版本 3 行 / notes 用户正文 / PR 元数据 / 准备态）+ 发布前全量门禁（QA 亲自执行，全量只跑一次）；未执行 `npm publish`、tag、Release、npm 核验回填与归档行提交（归 PM / 用户）。
- 派单作用域与变异：断言作用域 = `package.json`/`package-lock.json` 版本 3 字段 · notes 用户正文（`## 技术细节` 之前逐行扫描）· product.md 行数/章节/表格与事实逐条 · 文档字段与实现逐字 · 全量门禁 rc 与精确计数；无功能代码改动、无新增测试变异；全量内用例 97 的「去 CR 变异必红」自证 PASS。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：AC1 product.md 事实/结构/非目标段；AC2 版本 3 行、依赖未动、notes 状态/标题/无表格/用户正文无内部痕迹、`release prep`、PR 元数据；AC3 分支基线/工作区干净/tag 未提前创建/未写「已核验」；AC4 发布前全量 `test:t4:full` 与 check/check:agents/user-view-check/文档站 build/check:links/release prep；AC5 notes 单源与合前归档准备；AC6 事实与实现/文档一致性。
- 不测什么：`npm publish`、tag/Release 创建与 npm 核验回填（发布后由 PM/用户执行）；真实发布后 npm integrity 比对（未发布）；视觉/UI（无 UI 改动，不适用用户验收清单）。
- 风险评估：最高风险为 notes 用户正文夹带内部痕迹或已发布事实提前写「已核验」；以逐行扫描 + `workbench release prep` notes 核对 + 实际 npm/tag 均不存在复核缓解。

## 分层对齐

- 静态核验层：product.md / package* 版本 / notes / PR / 文档指针逐字核对（对应发布准备与文档契约）。
- 回归层：`npm run test:t4:full` 全量 86 例（含用例 97 CRLF 任务层解析与既有契约用例），覆盖单元/夹具/集成/E2E 替身与真机 herdr/PI。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：全量 `test:t4:full` 汇总 RESULT: PASS（SKIP=0 / DEGRADE=0）覆盖五态；本任务无新增功能断言。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程数据传递；门禁自身经文件/参数/返回值与退出码传递。

## ① 跑了什么命令（逐字）

```bash
# 元数据与静态核对
git status --short
git branch --show-current
git log --oneline -3
git tag -l 'v0.65.*'
gh pr view 582 --json title,state,isDraft,body,headRefName,baseRefName,closingIssuesReferences
git show --stat 1c391dc
git fetch origin --quiet
git merge-base --is-ancestor origin/main HEAD
git rev-list --count origin/main..HEAD
git tag -l v0.65.1 | wc -l
git ls-remote --tags origin v0.65.1 | wc -l
wc -l .nao-fleet/product.md
grep -c '^## ' .nao-fleet/product.md
grep -c '^|' .nao-fleet/product.md
awk '/^## 技术细节/{exit} {print NR": "$0}' .nao-fleet/tasks/T732-release-v0.65.1/release-notes-v0.65.1.md | grep -nE 'T[0-9]{3}|#[0-9]+|\.agents|tests/|\.sh|\.md|apps/|docs/|scripts/|nao-fleet\.sh|workbench\.sh|tasks\.sh|session\.sh|check\.sh|functions\.txt|issue|PR '
grep -n '已核验' .nao-fleet/tasks/T732-release-v0.65.1/release-notes-v0.65.1.md
node -e 'const p=require("./package.json"),l=require("./package-lock.json"); console.log(p.version,l.version,l.packages[""].version)'
git diff 1c391dc^ 1c391dc -- package.json package-lock.json
git diff 1c391dc^ 1c391dc -- .nao-fleet/product.md
git show --name-only --format='' 0f75e56
sed -n '260,270p' docs/INSTALL.md
sed -n '25,36p' apps/document/content/advanced/nao-fleet.md
bash tests/t4/run.sh --list | tail -n +2 | wc -l

# 门禁
export NAO_FLEET=/home/nathan/Projects/nao-fleet NAO_SKILLS=/home/nathan/Projects/nao-fleet
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh workbench release prep T732
npm run test:t4:full    # 单次执行（无第二份并行），rc=0，墙钟 1612s
npm run build --prefix apps/document
npm run check:links --prefix apps/document
```

## ② 实测数字

- 被测 HEAD：`1c391dc7e729fc6729729ca797d96b5e5a194ff4`（全量门禁在 `1c391dc` 上执行；启动前 `git status --porcelain` 0 行，单次全量无第二份并行，同工作区无其他会话跑门禁）。
- `npm run test:t4:full`：rc=0 · 墙钟 1612s（26m52s）· 86 例 RESULT: PASS（86/86）· PASS 断言行 6094 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17）· 汇总行 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）`。
- NOTE 白名单明细（17）：`06:static-contract` ×2、`09:backend-gate`、`15:backend-gate` ×3、`19:backend-gate`、`20:backend-gate`、`30:backend-gate`、`31:backend-gate`、`32:backend-gate`、`33:backend-gate`、`34:backend-gate`、`38:backend-gate` ×2、`40:backend-gate` ×2。
- `check`：rc=0 · `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- `user-view-check`：rc=0 · `✓ 扫描 39 个文件，未发现裸写机制路径`
- 文档站 `build`：rc=0（`build complete in 4.94s`）；`check:links`：rc=0 · `✓ AC7 通过：扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件`
- `workbench release prep T732`：rc=0 · notes 存在/状态 待核验/无表格/标题 v0.65.1 · 版本一致 package.json=0.65.1 · package-lock.json=0.65.1 · PR #582 OPEN 含「文档同步」是 / `Closes #581` 是 · `notes 用户正文核对：✅ 无内部痕迹` · 归档/工作区节：task-idx 仍存在 T732 行、task-archive 缺归档行、工作区干净（执行时 qa-verify 未落盘，门禁显示未核属预期）。
- 用例数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = 86（含 97）。
- 版本 3 字段：package.json `0.65.1` · package-lock 顶层 `0.65.1` · `packages[""]` `0.65.1`；`git show --stat 1c391dc` = 3 files changed, 8 insertions(+), 7 deletions(-)，diff 仅版本行 + product.md，依赖未动。
- product.md：`wc -l` = 97 · `##` 章节 = 10 · 表格行 = 0；notes：标题 `# v0.65.1` · 状态 待核验 · 表格行 0 · 用户正文（技术细节前）内部痕迹命中 0 · `已核验` 命中 0。
- 准备态：`origin/main` 是 HEAD 祖先（基于 main，超前 2 条提交）· 工作区 0 改动 · `v0.65.1` tag 本地 0 / 远端 0。

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— product.md 97 行 ≤120、10 章、表格 0；任务层含「任务层文本解析兼容 LF/CRLF（只读忽略行尾 CR，不改写磁盘文件；覆盖 task-idx/task-archive/workflow.txt/deps.md 与 workbench/check/ensure 读取入口）」；测试现状「86 例，含 97 CRLF 任务层」；已发布版本 `0.65.0（v0.65.1 发布核验后回填；以发版说明与 npm 为准）`；事实源指针更新为 T732 notes 并保留 T730–T711 历史；变更记录追加 1 行含「确认人：用户确认（2026-12-28）」；diff 仅命中现状能力/事实源/变更记录，非目标段未改。
- **AC2**：PASS —— 版本 3 字段均 0.65.1、依赖未动（diff 仅版本行与 product.md）；notes 状态待核验、无表格、标题 `# v0.65.1`、用户正文逐行扫描无内部文件名/路径/任务号/术语（`NO_INTERNAL_MATCH`）、无「已核验」；`workbench release prep T732` rc=0 且 notes 用户正文核对 ✅ 无内部痕迹、版本一致；PR #582 正文含「文档同步」节与 `Closes #581`。
- **AC3**：PASS（准备态）—— 分支基于 `origin/main`（is-ancestor 通过，超前 2 提交）、工作区干净、`v0.65.1` tag 本地/远端均未创建；未发布态 notes 写待核验、product.md 写 0.65.0，无提前写「已核验」违规；发布后 latest≠0.65.1 或 integrity 不一致时禁写已核验的规则已由 notes 状态约束。
- **AC4**：PASS —— `npm run test:t4:full` rc=0 · 86/86 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 全白名单 · 断言 PASS 6094 · 墙钟 1612s；`check` rc=0、`check:agents` rc=0、`user-view-check` rc=0、文档站 build rc=0 / check:links rc=0、`release prep T732` rc=0。
- **AC5**：PASS（合前准备态）—— notes 为待发布单源文件（`--notes-file` 就绪）、标题裸 `v0.65.1`、PR 含 `Closes #581`（合并自动关单）；tag/Release 创建、归档行（task-idx 删 T732 + task-archive 加归档行含空闲快照）按流程由 PM 在合前/发布阶段完成，当前缺归档行属预期。
- **AC6**：PASS —— product.md CRLF 描述与 T731 实现（`0f75e56` 改 tasks-index/tasks/workbench/check/session 读取边界去 CR）及文档 `docs/INSTALL.md:266`、`apps/document/content/advanced/nao-fleet.md:31` 一致，无夸大；未发布不写已发布；PR「文档同步」核对的文档现行文案已确认；无文档缺口。

## ④ 未覆盖项与理由

- `npm publish`、tag、GitHub Release、`workbench release verify 0.65.1` 与发布后回填（notes 已核验 + product.md 0.65.0→0.65.1 + 变更记录回填）：发布后动作，归 PM / 用户，QA 不执行。
- 归档行与空闲快照：按流程由 PM 在验收通过后、合并前提交，本轮未做。
- 视觉/UI 呈现：无 UI 改动，不适用用户验收清单。
- 全量墙钟 1612s 高于 PRD 预估 15–18 分钟（26m52s），无功能失败，仅记录实际耗时供排期参考。

## 结论（放行 / 不放行）

放行。AC1–AC6 准备态全部 PASS，发布前全量门禁 rc=0（86/86 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单），其余门禁全 rc=0；已知残留 = 发布后 tag/Release/npm 核验回填与合前归档行由 PM/用户按流程完成。
