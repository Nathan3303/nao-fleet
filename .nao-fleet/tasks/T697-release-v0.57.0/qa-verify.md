# QA 独立验收报告 · T697 准备 v0.57.0 发布

- 任务：T697（Issue #506）· 验证 HEAD `db4ade4`（分支 `feat/506-release-v0.57.0`，PR #507 Draft）· 验收人：qa · 日期：2026-12-25
- 环境：同机 4 核 · 工作区静默（跑前/跑后 `git status --porcelain` 均为空）· 无并行门禁进程 · 全量只跑 1 次

## ① 跑了什么命令（逐字）

1. `git status --porcelain` → 空；`git rev-parse HEAD` → `db4ade49aff09c99295011f7e43d20991a9c9410`
2. `bash .agents/scripts/nao-fleet.sh check` → rc=0
3. `npm run check:agents` → rc=0
4. `node apps/user-view-check/check.mjs` → rc=0
5. `npm run build --prefix apps/document` → rc=0
6. `npm run check:links --prefix apps/document` → rc=0
7. `npm run test:t4:full`（即 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`；全量只跑 1 次，墙钟 `date +%s` 前后实测）→ rc=0
8. 静态核对：`git diff c30b59e..HEAD --stat -- package.json package-lock.json`；`node -e` 读 `package.json` / `package-lock.json` 版本；`grep -n '|'` / awk 截断取 notes 正文查表格与内部编号；`gh pr view 507 --json body,title,state,isDraft,baseRefName,headRefName`；`git log --oneline v0.56.0..main`；`bash tests/t4/run.sh --list | tail -n +2 | wc -l`

## ② 实测数字

### 发布前全量门禁（HEAD `db4ade4`，静默工作区）

- `npm run test:t4:full`：**rc=0** · 墙钟 **867s**（14m27s）· 用例 **82/82 PASS**（`grep -cE '^  [0-9]+  PASS'` = 82；`^  [0-9]+  FAIL` = 0）· **FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17**（白名单 17/17）· 断言 `^  \[PASS\]` = **4402**、`^  \[FAIL\]` = **0**（裸 `[FAIL]` 命中 2 处均为 PASS 断言文本中的字面量描述，非失败断言）· 汇总行 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 缓存目录 `/tmp/nao-t4.OsWPm8`（已清理）· 跑后工作区仍干净
- `bash .agents/scripts/nao-fleet.sh check`：**rc=0** · `check: OK · roles=7 · files=127`（生效后端 `NAO_TERMINAL=app`）
- `npm run check:agents`：**rc=0**（`tsc -p tsconfig.agents.json` 无输出）
- `node apps/user-view-check/check.mjs`：**rc=0** · 扫描 37 个文件，未发现裸写机制路径
- `npm run build --prefix apps/document`：**rc=0** · `build complete in 3.85s`（旧产物已清理）
- `npm run check:links --prefix apps/document`：**rc=0** · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件

### 版本号与变更面

- `package.json` version = **0.57.0**；`package-lock.json` 顶层 version = **0.57.0**，`packages[""].version` = **0.57.0**
- `git diff c30b59e..HEAD --stat`：`package.json` 1+/1−；`package-lock.json` 2+/2−（仅两处版本字符串；依赖段未改动）
- 分支基于 main（merge-base = main = `c30b59e`），ahead 3 提交（`f0d5f83`、`c177e86`、`db4ade4`），`origin/feat/506-release-v0.57.0..HEAD` = 0（已推送）

### 发版说明与 PR 静态核对

- `.nao-fleet/tasks/T697-release-v0.57.0/release-notes-v0.57.0.md`：标题 `# v0.57.0`；状态行「待核验」；全文无 `|`（无表格）；用户正文（「本次更新」至「升级说明」）无 `Txxx` / `DEF-xx` / `#编号`，内部编号仅在末尾「技术细节（可略过）」段
- 覆盖 v0.56.0 之后用户可见变化：T695 用量可观测（预算告警 `NAO_USAGE_WARN_COST`、`--write` 同落 `token-usage.json`、`--history`）、T696 全量测试并行提速（默认 4 并发、`-j`/`T4_JOBS`、隔离、33min→14min 结果一致）、T694 观察清账（文档去重、PR 模板对齐、lockfile、并行隔离、文档站 `/skills` 入口）均已列
- PR #507（OPEN · Draft · base `main` · head `feat/506-release-v0.57.0`）：正文含 `## 文档同步` 一节与 `Closes #506`

## 逐 AC 结论

- **AC1：PASS**（含 2 条文档注记）——`package.json`=0.57.0，lockfile 双处=0.57.0 且依赖未动；notes 状态「待核验」、无表格、用户正文无内部编号、覆盖 v0.56.0 之后用户可见变化；PR 正文含「文档同步」节。
  - 注记 1：PR 正文「变更点」仍写「按 T682 先例只改 `package.json`，不动 lockfile」，与 `db4ade4` 实际同步 lockfile 矛盾；门禁段仍为旧 HEAD `c177e86` 且写「全量待 QA 执行」。建议合并前由 RD/PM 更新 PR 正文（非代码/产物阻塞）。
  - 注记 2：notes「本次更新」第 3 条出现 `package-lock.json` / `package.json` 文件名且偏维护向，按 `@.agents/common/release-notes.md §一.2` 建议下沉「技术细节」（不影响 AC1「无内部编号」判定）。
- **AC2：待发布后验证（当前不触发，前提合规）**——notes 状态保持「待核验」，未出现「已核验」；npm `latest`/integrity 核验待用户 `npm publish` 后由 PM 按唯一判据执行。
- **AC3：发布前部分 PASS；tag 待合并后**——分支基于 main、工作区干净、发布前各门禁全绿；`v0.57.0` tag 与 Release 尚未创建（合并前预期状态，合并后由 PM 指向 main 合并提交创建）。
- **AC4：PASS**——全量 rc=0、SKIP=0、DEGRADE=0、FAIL=0（82/82 PASS），无中止条件触发。
- **AC5：部分待 PM/发布后**——notes 为唯一权威落盘、标题裸 `v0.57.0`，Release 未建（建时须 `--notes-file` 同源）；`task-idx` 当前仅 T697 进行中行，归档行按流程由 PM 在验收通过后、合并前提交本分支；PR 含 `Closes #506`，Issue 自动关闭待合并。

## ③ 未覆盖项与理由

- 未执行 `npm publish`（恒由用户本地执行）；未执行 tag / GitHub Release 创建、PR 合并、Issue 关闭与 npm latest/integrity 核验（合并/发布后由 PM 执行，本次只验发布前状态）。
- 未处理 v0.55.0 tag/Release（PRD 明确非范围）。
- 全量未跑第二次、未并行复跑（遵守「全量只跑一次」；未跑 `npm test` 以免重复全量——其覆盖已由 `test:t4:full` + 单独 `check`/`check:agents` 等价覆盖）。
- 无视觉/UI 呈现变更，不涉及用户验收清单；未改功能代码，无缺陷入库。

## ④ 放行结论

**放行（发布前 QA PASS）**。发布前门禁 6 项全 rc=0，全量 82/82 PASS · SKIP=0 · DEGRADE=0 · NOTE=17，无阻塞缺陷。

已知残留（非阻塞，按序处理）：
- 合并前：RD/PM 更新 PR #507 正文（lockfile 已同步、全量门禁 HEAD `db4ade4` 与 QA 数字）；PM 验收通过后、合并前提交台账归档行（`task-idx` 删 T697 行 + `task-archive` 加归档行）。
- 合并后：PM 建 tag `v0.57.0` 指向 main 合并提交与同源 Release（标题裸 `v0.57.0`）；用户 `npm publish` 后按 AC2 核验，通过才回填 notes「已核验」并归档。
- 文案建议：notes「本次更新」文件名句可下沉「技术细节」。

---

三身份字段：
- 可否：能
- 范围外（未做）：`npm publish`、tag/Release 创建、合并与 Issue 关闭、npm latest/integrity 核验、v0.55.0 处理、全量二次复跑、视觉验收清单（无 UI 呈现变更）
- 发现：无阻塞缺陷；发现 2 条文档注记（PR #507 正文对 lockfile 与全量 HEAD 描述过期；notes 用户段含文件名/维护向文案）
