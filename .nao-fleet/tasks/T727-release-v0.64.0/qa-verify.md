# QA 独立验收报告 · T727（更新产品基线并发布 v0.64.0）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T727-release-v0.64.0/prd.md` §七 AC · `kickoff.md` · `release-notes-v0.64.0.md`
- 被测：分支 `feat/570-release-v0.64.0` · 提交 `57123be2f5307c88b8379b940f1dbe3bce6e756a`（被测基线 `2452d23` = `origin/main`，分支领先 2 提交、落后 0）
- 派单范围：独立验收 T727（产品基线事实同步 + 发布 v0.64.0；发布前全量门禁由 QA 执行）；逐条核 AC1–AC6；产出 `qa-verify.md` 并回执。不执行 `npm publish`，不打 tag/Release，不合并 PR，不改功能代码。范围外：发布后核验回填、tag/Release、合前归档行。
- 派单作用域与变异：断言作用域 = 版本号 3 行（`package.json` 1 行 + `package-lock.json` 顶层与 `packages[""]` 2 行）/ notes 用户正文（本次更新、请留意）逐行扫描 / `product.md` 93 行·10 固定章·0 表格与事实逐条 / 文档字段与实现逐字 / 门禁 rc 与计数；无功能代码改动。变异自证：由 T4 用例内自带变异负控覆盖（全量 85 例全 PASS）；QA 未对被测仓做代码变异。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：AC1 `product.md` 事实同步与约束（行数/章节/无表格/非目标段未改）；AC2 版本 3 行=0.64.0、依赖未动、notes 状态与标题/无表格/用户正文无内部痕迹、`release prep` 自检、PR 正文「文档同步」与 `Closes #570`；AC3 准备态（基于 main、工作区干净、tag 未创建）；AC4 发布前全量 `test:t4:full` 与其余门禁全 rc=0；AC5 负向闭环准备态；AC6 事实与实现/文档一致。
- 不测什么：`npm publish` 与发布后 `workbench release verify 0.64.0` 回填（用户/PM 发布后）；tag、GitHub Release、归档行提交（PM 合并前后动作）；UI 视觉呈现（本单仅静态文档/基线/版本改动，不适用）。
- 风险评估：最高风险为版本/notes 与实际发布不同源或全量门禁出现 SKIP/DEGRADE；已用 `workbench release prep T727` 自检与全量 `T4_REQUIRE_FULL=1` 门禁实测覆盖，无残留阻塞风险；发布后核验回填为唯一已知残留环节。

## 分层对齐

- 静态契约/文档核对（版本号、notes、product.md、PR 元数据）+ CLI 自检（`release prep`、`tasks workflow --validate`）+ 文档站构建与链接检查 + 全量 t4 回归套件（85 例）；无源码/构建配置改动。
- 各态断言：全量门禁实测 PASS=85 例 / FAIL=0 例 / SKIP=0 / DEGRADE=0 / NOTE=17（白名单）；断言 5832 PASS / 0 FAIL；`check`、`check:agents`、`user-view-check`、文档站 `build`/`check:links`、`release prep` 均 rc=0。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程数据传递。被测数据经文件读写（`.nao-fleet/product.md`、`package*.json`、任务目录文档）与 `gh pr view` 元数据读取；未依赖全局状态。

## ① 跑了什么命令（逐字）

```bash
cd <仓库根>
git status --short
git log --oneline -3
git branch --show-current
git rev-parse HEAD
git show --stat 57123be
git show 57123be -- package.json package-lock.json
git show 57123be -- .nao-fleet/product.md
git fetch origin main -q; git merge-base --is-ancestor origin/main HEAD; echo "ancestor_rc=$?"
git tag -l 'v0.64.0'; git ls-remote --tags origin 'refs/tags/v0.64.0'
gh pr view 571 --json title,body,headRefName,baseRefName,isDraft,state
sed -n '1,25p' .nao-fleet/tasks/T727-release-v0.64.0/release-notes-v0.64.0.md
bash .agents/scripts/nao-fleet.sh workbench release prep T727
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run build --prefix apps/document
npm run check:links --prefix apps/document
bash .agents/scripts/nao-fleet.sh tasks workflow --validate
bash .agents/scripts/nao-fleet.sh tasks -h | grep -n 'workflow'
bash tests/t4/run.sh --list | tail -n +2 | wc -l
npm run test:t4:full
```

> 全量命令即 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`（只跑一次、未并行两份）；输出日志 `/tmp/pi-bash-1c9783bafb6b646a.log`。

## ② 实测数字

- `check`：rc=0 · `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0（`> nao-fleet@0.64.0 check:agents`）
- `user-view-check`：rc=0 · 扫描 39 个文件，未发现裸写机制路径
- 文档站 `build`：rc=0（`build complete in 5.33s`）；`check:links`：rc=0 · 扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处
- `workbench release prep T727`：rc=0 · notes 状态待核验/无表格/标题 v0.64.0 · 版本一致 package.json=0.64.0 · package-lock.json=0.64.0 · PR #571 含「文档同步」=是、Closes #570=是 · 归档行待 PM 合前提交（预期）· **notes 用户正文核对：✅ 无内部痕迹**
- `tasks workflow --validate`：rc=0 · `workflow 校验：OK（6 类型）`
- 发布前全量：**`npm run test:t4:full` rc=0 · RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）· 用例数=85（`--list` 85 行）· PASS=85 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 · 断言 5832 PASS / 0 FAIL · 墙钟 1119s**（NOTE 明细：06:static-contract ×2、09:backend-gate、15:backend-gate ×3、19:backend-gate、20:backend-gate、30:backend-gate、31:backend-gate、32:backend-gate、33:backend-gate、34:backend-gate、38:backend-gate ×2、40:backend-gate ×2）
- 静态核对：`product.md` 93 行 / 10 固定章 / 0 表格；版本 3 行 = 0.64.0（`git show --stat 57123be` 改 3 文件 8+/6-，仅 product.md 及 package 两文件）；notes 标题 `# v0.64.0`、状态 `待核验`、0 表格；PR #571 Draft/OPEN，base `main`、head `57123be`；准备态：`origin/main`（`2452d23`）为祖先 rc=0、领先 2 落后 0、工作区干净、本地与远端 `v0.64.0` tag 均 0 条。
- 依赖未动：`git show 57123be -- package.json` 仅 version 1 行；`package-lock.json` 仅顶层与 `packages[""]` 各 1 行 version（共 3 行）。

## 缺陷（闭环）

无

## ③ 逐 AC 结论

- **AC1**：PASS —— `product.md` 93 行 ≤120 / 10 固定章 / 0 表格；现状能力补 T725（返工循环/阻塞升级模板 + 缺陷模板，`.agents/checklists/comm-templates.md` 四类 + `.agents/templates/task/defects.md.example`）与 T726（`tasks workflow --validate`、`check` 未知 gate warn-only、已知 gate 同源，`.agents/scripts/fleet/lib/tasks.sh:349`、`core.sh:406`、`check.sh:1243/1257`）；已发布 npm 版本写 `0.63.0（v0.64.0 发布核验后回填…）`；事实源指针含 T727 notes 并保留 T724/T717/T714/T711 历史；变更记录追加 1 行含「确认人：用户确认（2026-12-28）」；diff 仅命中目标段（`@@ -39,8 +39,9 @@` / `@@ -49,7 +50,7 @@` / `@@ -74,7 +75,7 @@` / `@@ -89,3 +90,4 @@`），非目标段未改。
- **AC2**：PASS —— `package.json`、`package-lock.json` 顶层与 `packages[""]` 均 = 0.64.0，依赖未动（3 行）；notes 标题 `# v0.64.0`、状态待核验、无表格；用户正文（本次更新/请留意）逐行扫描无内部文件名/路径/内部任务号/内部术语，`workbench release prep T727` rc=0 且 notes 用户正文核对 ✅ 无内部痕迹；PR #571 正文含「文档同步」节与 `Closes #570`；notes 与 product.md 均无违规「已核验」。
- **AC3**：PASS —— 准备态：分支基于 `origin/main`（`2452d23` 为祖先，领先 2 落后 0）、工作区干净、`v0.64.0` tag 本地/远端均未创建；notes 状态待核验、product.md 仅写 0.63.0 待回填，无违规「已核验」。
- **AC4**：PASS —— 发布前全量 `npm run test:t4:full` rc=0 · RESULT PASS · 85 例全 PASS（85/0）· FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 断言 5832 PASS / 0 FAIL · 墙钟 1119s；`check`、`check:agents`、`user-view-check`、文档站 `build`/`check:links`、`workbench release prep T727` 全 rc=0。
- **AC5**：PASS（准备态）—— notes 状态待核验、标题裸 `v0.64.0`，与后续 Release 同源待 PM 发布时使用；归档行由 PM 合前提交（当前 `task-archive.md` 缺 T727 行属预期，`release prep` 已如实报缺；`task-idx.md` 仍含 T727 行）；tag/Release/Issue 自动关闭为发布后动作，未提前执行。
- **AC6**：PASS —— `product.md` 新补 T725/T726 能力逐条与实现/文档一致：`comm-templates.md` 含返工通知/返工回执/复验回执/阻塞升级四类、`defects.md.example` 存在、协作/任务运行文档站页面含返工/升级/缺陷台账说明；`tasks workflow --validate` 实跑 rc=0、`check.sh` warn-only、`help.sh` 含 `workflow --validate` 且 `tasks -h` 行数合规；文档同步无缺口（PR 正文「文档同步」节逐项对应）；未发布仍写 0.63.0 待回填，无夸大。

## ④ 未覆盖项与理由

- `npm publish` / `workbench release verify 0.64.0` / product.md 回填 0.64.0 / notes 状态改「已核验」/ tag / GitHub Release / 归档行 / Issue 自动关闭：非 QA 职责或发生在合并与用户发布之后（用户/PM 执行），本报告仅验收发布准备态。
- UI 视觉呈现：不适用（本单无 UI 呈现改动，仅静态文档/基线/版本更新）。

## 结论（放行 / 不放行）

**放行**。AC1–AC6 全部核对通过；发布前全量 `npm run test:t4:full` rc=0（85 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 断言 5832/0 · 墙钟 1119s），其余门禁全 rc=0。已知残留：npm publish 后仍需由用户/PM 执行 `workbench release verify 0.64.0` 并回填 notes 状态/product.md 已发布版本/变更记录；归档行由 PM 合前提交。
