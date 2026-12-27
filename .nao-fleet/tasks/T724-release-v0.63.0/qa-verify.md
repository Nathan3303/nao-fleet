# QA 独立验收报告 · T724（更新产品基线并发布 v0.63.0）

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 指针：`.nao-fleet/tasks/T724-release-v0.63.0/prd.md` §七 AC · `kickoff.md` · `release-notes-v0.63.0.md`
- 被测：分支 `feat/564-release-v0.63.0` · 提交 `805de91374e8039a0b7fb33e7a39cc11eb24602a`
- 派单范围：独立验收 AC1–AC6 + 执行发布前全量门禁（只跑一次，不并行）；不执行 `npm publish`，不打 tag/Release，不合并 PR，不改功能/脚本/测试代码。范围外：npm 发布后核验回填、tag/Release、归档行（PM/用户合并后动作）。
- 派单作用域与变异：静态断言作用域 = `package.json` + `package-lock.json` 3 行版本号、notes 用户正文（本次更新/请留意）逐行、`product.md` 90 行/10 章/0 表格与逐条事实、2 处文档同步与实现逐字、门禁 rc 与计数；无功能代码改动。变异自证：由 T4 用例内自带变异负控覆盖（全量 85 例中 84 例 PASS；失败项为 `workbench -h` 精确文本断言，见缺陷）；QA 未对被测仓做代码变异。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=1

## 测试计划

- 测什么：AC1 产品基线事实同步与格式约束；AC2 版本三行、notes 状态/表格/标题/用户正文、release prep、PR 正文；AC3 准备态（基线/干净/无 tag/未写已核验）；AC4 发布前全量门禁（全量 T4 + 各检查命令）；AC5 notes 与 Release 同源准备态/归档待合前；AC6 基线事实与实现/文档一致性。
- 不测什么：`npm publish` 及发布后 `workbench release verify` 回填（用户/PM 发布后）；tag、GitHub Release、归档行提交（PM 合并前后动作）；UI 视觉呈现（本单仅静态文档文本改动，不适用）。
- 风险评估：最高风险为发布前全量门禁失败 → 已命中（T724-DEF-01，用例 96）。按 AC4「失败 ⇒ 发布中止修复重跑」处理；其余入口核对均通过。

## 分层对齐

- 静态契约/文档核对（版本号、notes、product.md、PR 元数据）+ CLI 帮助断言（用例 96）+ 全量 t4 回归套件（85 例）；无源码/测试/构建配置改动。
- 各态断言：全量实测 PASS=84 例 / FAIL=1 例 / SKIP=0 / DEGRADE=0 / NOTE=17（白名单）；`check`、`check:agents`、`user-view-check`、文档站 `build`/`check:links`、`release prep` 均 PASS。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程数据传递。被测数据经文件读写（`.nao-fleet/product.md`、`package*.json`、任务目录文档）与 `gh pr view` 元数据读取；未依赖全局状态。

## ① 跑了什么命令（逐字）

```bash
cd <仓库根>
git status --short
git branch --show-current
git log --oneline -3
git log --oneline -1 origin/main
git tag --list 'v0.63.0'
git merge-base --is-ancestor origin/main HEAD
git show --stat --oneline 805de91
git show --shortstat --oneline 805de91
git show 805de91 -- .nao-fleet/product.md apps/document/content/advanced/nao-fleet.md docs/INSTALL.md package.json package-lock.json
wc -l .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md
grep -c '^## ' .nao-fleet/product.md
grep -c '^|' .nao-fleet/product.md
grep -n '0\.6[23]\.0' package.json package-lock.json
git diff origin/main...HEAD -- .agents/scripts/fleet/lib/help.sh tests/t4
git ls-files .nao-fleet/tasks/T724-release-v0.63.0/
ls .agents/templates/task/
ls apps/document/content/reference/model-recommendations.md
gh pr view 565 --json title,body,headRefName,baseRefName,state,isDraft
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run build --prefix apps/document
npm run check:links --prefix apps/document
bash .agents/scripts/nao-fleet.sh workbench release prep T724
bash tests/t4/run.sh --list | tail -n +2 | wc -l
T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh
bash .agents/scripts/nao-fleet.sh workbench -h
sed -n '585,610p' tests/t4/cases/96-workbench-draft.sh
grep -n "draft" .agents/scripts/fleet/lib/help.sh
```

> 全量命令等价于 `npm run test:t4:full`（`package.json` 脚本即 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`）；输出落 `/tmp/t724-t4-full.log`，失败证据缓存 `/tmp/nao-t4.4pmHRD`。

## ② 实测数字

- `check`：rc=0 · `check: OK · roles=7 · files=134`
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无错误）
- `node apps/user-view-check/check.mjs`：rc=0 · 扫描 39 个文件，未发现裸写机制路径
- 文档站 `build`：rc=0（build complete in 4.40s）
- 文档站 `check:links`：rc=0 · 扫描 124 个文件（html 40）· 校验 319 个资源属性
- `workbench release prep T724`：rc=0 · notes 用户正文核对 ✅ 无内部痕迹 · 版本一致 0.63.0 · notes 状态待核验/无表格/标题 v0.63.0 · PR #565 含「文档同步」与 `Closes #564` · 归档行/qa-verify 待就位（预期）
- 全量 `test:t4:full`：**rc=1** · RESULT: FAIL · 用例数=85（`run.sh --list` 85 行）· PASS=84 · FAIL=1 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单命中 17 条）· 断言 5764 PASS / 1 FAIL（共 5765）· 墙钟 925s
- 失败用例：`96 FAIL 工作台 draft 只读草稿（T703）…`；失败断言：`AC5 workbench -h 可见 draft 用法（未包含: workbench draft issue|kickoff|dispatch <任务号> [角色]）`
- 版本号：`package.json:3`、`package-lock.json:3`、`package-lock.json:9`（顶层 + `packages[""]`）= 0.63.0；变更仅这 3 行版本，依赖未动
- `product.md`：`wc -l`=90（≤120）· `##` 章节=10 · 表格行=0
- RD 变更：`git show --shortstat --oneline 805de91` → `5 files changed, 14 insertions(+), 12 deletions(-)`（仅 product.md、2 处文档同步、package.json、package-lock.json；任务目录文件在立项提交）
- 准备态：分支 `feat/564-release-v0.63.0`，`origin/main`=16c738d 为 HEAD 祖先（rc=0）；工作区干净；本地/远端 `v0.63.0` tag 均不存在；无 `v0.63.0` Release；notes 状态=待核验；product.md 已发布版本=0.62.0（待核验回填），未写已核验

## 缺陷（闭环）

- **T724-DEF-01**（Open · 严重 · P0）：T4 用例 96 旧断言与 `workbench -h` 新 draft 用法行不匹配（`help.sh:267` 含 `acceptance-comment`，`tests/t4/cases/96-workbench-draft.sh:601` 断言旧子串），导致发布前全量 rc=1。根因提交 `f134ad9`（T718，已在 `origin/main` 基线）；T724 的 `805de91` 未触及 `help.sh`/`tests/t4`。待 RD 修复（更新断言或调整帮助行）后 QA 复验并重跑全量。详见 `defects.md`。

## ③ 逐 AC 结论

- **AC1**：PASS —— `product.md` 90 行 / 10 固定章 / 0 表格；现状能力补 T718（notes 正文核对、draft acceptance-comment）、T721（canonical 门禁结果行 + `gates_evidence`，`workbench.sh:399/745`）、T722（`templates/task/{qa-verify,fix-note,repro}.md.example` 存在 + `tasks.sh:868` 模板与门禁段）、T723（`reference/model-recommendations.md` 存在 + 文档站/INSTALL 链接）；已发布版本 `0.62.0（v0.63.0 发布核验后回填…）`；事实源指针含 T724 notes 并保留 T717/T714/T711 历史；变更记录追加 1 行且含确认人；非目标段 diff 为空。
- **AC2**：PASS —— `package.json`/`package-lock.json` 三行 = 0.63.0 且依赖未动；notes 标题 `# v0.63.0`、状态待核验、无表格；用户正文（本次更新/请留意）逐行核对无内部文件名/路径/内部任务号/实现术语，`workbench release prep T724` rc=0 且 notes 用户正文核对 ✅ 无内部痕迹、版本一致 0.63.0；PR #565 正文含「文档同步」节与 `Closes #564`。
- **AC3**：PASS —— 准备态：分支基于 `origin/main`（16c738d 为祖先，rc=0）、工作区干净、`v0.63.0` tag 未创建（本地/远端 0 条）、无 GitHub Release；notes 状态待核验、product.md 仅写 0.62.0 待回填，无违规「已核验」。
- **AC4**：FAIL —— `test:t4:full` rc=1（85 例：84 PASS / 1 FAIL，SKIP=0，DEGRADE=0，NOTE=17）；失败项 T724-DEF-01。其余门禁 `check`/`check:agents`/`user-view-check`/文档站 `build`·`check:links`/`release prep` 均 rc=0。按 AC4 失败即发布中止，需修复后重跑全量。
- **AC5**：PASS（准备态）—— notes 待发布、与 Release 同源待 PM 发布时使用，标题裸 `v0.63.0`；归档行由 PM 合前提交（当前 task-archive 缺行属预期，release prep 已如实报缺）；tag/Release/Issue 自动关闭为发布后动作，未提前执行。
- **AC6**：PASS —— product.md 新补能力逐条与实现/文档一致（T718/T721/T722/T723 均可在代码/模板/文档站找到对应）；文档同步 2 处：`advanced/nao-fleet.md` 任务目录产物改为 workflow 产物 + `$NAO_SKILLS/.agents/templates/task/` 指针与 `tasks brief` 注释，`docs/INSTALL.md` 模型提示补 `reference/model-recommendations.md` 链接（目标文件存在且文档站 build/check:links 通过）；未发布仍写 0.62.0，无夸大。

## ④ 未覆盖项与理由

- 全量门禁修复后重跑：按派单「全量只跑一次，禁止并行两份」与 AC4 修复后重跑原则，本次只跑一次已失败，待 T724-DEF-01 修复后由 QA 重新安排全量；当前不自行修代码/测试。
- `npm publish` / `workbench release verify 0.63.0` / product.md 回填 0.63.0 / tag / GitHub Release / 归档行 / Issue 自动关闭：非 QA 职责或发生在合并与用户发布之后（用户/PM 执行）。
- UI 视觉呈现：不适用（本单无 UI 呈现改动，仅文档/基线/版本静态改动）。

## 结论（放行 / 不放行）

**不放行**。AC4 要求发布前全量 `test:t4:full` rc=0（85 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0），实测 rc=1（85 例 84 PASS / 1 FAIL，失败为 T724-DEF-01）。按 AC4「失败 ⇒ 发布中止修复重跑」：**发布中止**，待 RD 修复 T724-DEF-01 后 QA 复验并重跑全量通过，再放行；其余 AC1/AC2/AC3/AC5（准备态）/AC6 均通过。已知残留：T724-DEF-01（P0，阻塞发布）。
