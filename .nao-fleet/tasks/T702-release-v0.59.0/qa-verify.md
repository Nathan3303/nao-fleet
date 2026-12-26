# QA 独立验收报告 · T702 准备 v0.59.0 发布（含 0.58.0 跳过说明）

- 任务：T702（Issue #518）· 分支 `feat/518-release-v0.59.0` · PR [#519](https://github.com/Nathan3303/nao-fleet/pull/519)（Draft）· 验收 HEAD `f76a031702965fb333337453ea3d30658bd1d585` · 验收人：qa · 日期：2026-12-26
- 环境：GNU bash / Node（随仓工具链）· 工作区跑前/跑后均为空 · 无并行门禁进程 · 发布前全量门禁**仅跑 1 次**
- **最终结论：放行**（AC1/AC3/AC4 PASS；AC2 待发布后按唯一判据核验；AC5 为待 PM 合并前/发布后闭环的预期未完成项，无违背）

## ① 跑了什么命令（逐字）

1. `git status --short --branch`；`git log --oneline -5`；`git rev-parse HEAD`；`git rev-parse main`；`git merge-base HEAD main`；`git diff main --stat`；`git diff main -- package.json package-lock.json .nao-fleet/task-idx.md .nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md`；`git show --stat 9b4e234 f76a031`；`git tag --list 'v0.58.0' 'v0.59.0'`；`git ls-remote --tags origin 'v0.58.0' 'v0.59.0'`
2. `node -e "const p=require('./package.json'),l=require('./package-lock.json');console.log(p.version,l.version,l.packages[''].version)"`
3. 发版说明核对：`grep -n '|' .nao-fleet/tasks/T702-release-v0.59.0/release-notes-v0.59.0.md`；用户正文（1–28 行）`grep -nE 'T[0-9]+|#[0-9]+|[0-9a-f]{7,}'`；`grep -n "状态\|0.58\|跳过\|未发布" .nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md`
4. PR 核对：`gh pr view 519 --json title,body,baseRefName,headRefName,state,isDraft,mergeStateStatus`
5. 发布前全量门禁（QA 亲自执行，全量仅 1 次）：
   - `npm run test:t4:full`（`date +%s` 前后计墙钟）
   - `bash .agents/scripts/nao-fleet.sh check`
   - `npm run check:agents`
   - `node apps/user-view-check/check.mjs`
   - `npm run build --prefix apps/document`
   - `npm run check:links --prefix apps/document`
6. 发布助手自查：`bash .agents/scripts/nao-fleet.sh workbench release prep T702`
7. 跑后复核：`git status --porcelain`

## ② 实测数字

### 发布前全量门禁（HEAD `f76a031`，静默工作区）

- `npm run test:t4:full`：**rc=0** · 墙钟 **940s**（15m40s）· 用例 **84/84 PASS**（`^===== 用例 ` = 84）· **FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17**（NOTE 白名单 17/17 命中）· 断言 `^  [PASS]` = **4659**、`^  [FAIL]` = **0** · 汇总行 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 缓存目录 `/tmp/nao-t4.HUgRSI`（已清理）· 跑后工作区干净
- `bash .agents/scripts/nao-fleet.sh check`：**rc=0** · `check: OK · roles=7 · files=128`
- `npm run check:agents`：**rc=0**（`tsc -p tsconfig.agents.json` 无报错）
- `node apps/user-view-check/check.mjs`：**rc=0** · 扫描 37 个文件，未发现裸写机制路径
- `npm run build --prefix apps/document`：**rc=0** · `build complete in 3.96s`
- `npm run check:links --prefix apps/document`：**rc=0** · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件

### 版本面 / notes / PR / 分支

- `package.json` version = **0.59.0**；`package-lock.json` 顶层与 `packages[""].version` = **0.59.0**；相对 main 的 lockfile diff 仅 4 行版本号（依赖未动）；`package.json` diff 仅 version 1 行
- 分支基于 main（merge-base HEAD main = main = `3e4fcc17f68981ee35bd313ab300a46e4c725e7b`）；工作区干净；`v0.59.0` tag 尚未创建（合并前预期）；`v0.58.0` tag 仍保留（origin `d59d9f6`）
- 发版说明 v0.59.0：标题 `# v0.59.0`、状态「待核验」、**无表格**（0 处 `|`）、用户正文（1–28 行）**无内部编号/哈希**（技术细节段按规范承载 T698/T699/T701/T702 与门禁计数 84/84）、覆盖 T698 `workbench` / T699 `release` 助手 / T701 `.nao-fleet/collaborations.yaml` 用户可见变化、注明 0.58.0 未发布已跳过
- 发版说明 v0.58.0：状态改为「未发布（2026-12-25 决定跳过发布，由 v0.59.0 一次带完；tag v0.58.0 与 GitHub Release 保留，npm 未发布）」+ npm 行说明
- PR #519：OPEN / Draft / base `main` / head `feat/518-release-v0.59.0` / mergeStateStatus `CLEAN`；正文含「文档同步」一节与 `Closes #518`
- `workbench release prep T702`（rc=0）：notes 存在/状态「待核验」/无表格/标题版本一致；版本一致 `package.json=0.59.0 · package-lock.json=0.59.0`；PR 含「文档同步」与 `Closes #518`；`task-idx` 仍有 T702 进行中行、`task-archive` 缺归档行；工作区干净

## 逐 AC 结论

- **AC1：PASS** —— `package.json`/`package-lock.json` = 0.59.0 且依赖未动；v0.59.0 notes 状态「待核验」、无表格、用户正文无内部编号、覆盖 T698/T699/T701 可见变化并注明 0.58.0 跳过；v0.58.0 notes 标「未发布」+ 跳过说明；PR 正文含「文档同步」与 `Closes #518`。
- **AC2：待发布后验证（当前不触发，前提合规）** —— notes 状态保持「待核验」，未出现「已核验」；npm latest/integrity 核验待用户 `npm publish` 后由 PM 按唯一判据执行，不一致时不得写「已核验」。
- **AC3：PASS（发布前部分）** —— 分支基于 main（merge-base = `3e4fcc1`）、工作区干净、全部门禁 rc=0；`v0.59.0` tag 待 PM 在合并后指向 main 合并提交创建（合并前预期）。
- **AC4：PASS** —— 全量门禁 rc=0、84/84 PASS、FAIL=0、SKIP=0、DEGRADE=0、NOTE=17；无中止条件触发。
- **AC5：部分待 PM/发布后（当前无违背）** —— notes 为唯一权威落盘、标题裸 `v0.59.0`；Release 尚未创建（创建时须 `--notes-file .nao-fleet/tasks/T702-release-v0.59.0/release-notes-v0.59.0.md` 同源，标题裸 `v0.59.0`）；`task-archive.md` 归档行与 `task-idx.md` T702 进行中行清理按 T692 新规待 PM 验收通过后、合并前随本分支提交；Issue #518 由 PR 正文 `Closes #518` 在合并时自动关闭。

## ③ 未覆盖项与理由

- 未执行 `npm publish`、`git tag`、`gh release create`（红线：由用户 / PM 执行）；npm latest / integrity 核验、tag 指向 main 合并提交、Release 正文与 notes 同源一致性、Issue 自动关闭待发布阶段验证。
- 未修改功能代码与发版说明文案；无 UI 呈现变更 / 造数探针（不适用）。

## ④ 放行结论与发布建议

- **放行。** 发布前全量门禁与其余门禁全绿，AC1/AC3/AC4 通过，AC2/AC5 为预期发布后闭环项。
- **合并前待 PM / RD 动作**：PM 验收通过 → 补 `.nao-fleet/task-archive.md` 归档行并清理 `task-idx.md` T702 进行中行（随本分支提交）→ 授权 RD squash 合并 → PM 打 tag `v0.59.0` 指向 main 合并提交 → 建 Release（标题裸 `v0.59.0`，`--notes-file .nao-fleet/tasks/T702-release-v0.59.0/release-notes-v0.59.0.md`）→ 用户执行 `npm publish`（注意干净 worktree 先 `npm ci` 或 `--ignore-scripts`）→ PM 跑 `workbench release verify 0.59.0` 核验并回填 notes 状态与实测值。
- 已知残留：无阻塞项；全量门禁缓存目录已清理，工作区干净。
