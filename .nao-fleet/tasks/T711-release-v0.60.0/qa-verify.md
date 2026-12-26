# QA 独立验收 · T711 准备 v0.60.0 发布

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/538-release-v0.60.0` · 提交 `c1ed9d4` · 验收前工作区干净（`git status --short` 空）；PR #539（OPEN，Draft）
- 指针：`.nao-fleet/tasks/T711-release-v0.60.0/prd.md` §七 AC1–AC5 · `kickoff.md` · `release-notes-v0.60.0.md`
- 派单范围：独立验收 T711 + 发布前全量门禁（QA 执行，全量只跑一次）

## 结论

**放行**：AC1–AC5 全部 PASS（AC2/AC3/AC5 的发布后动作按设计待 PM 在合并/发布后执行，本 PR 无前置缺失）；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无。

## ① 跑了什么命令（逐字）

- `git status --short --branch`；`git log --oneline -3`；`git merge-base --is-ancestor origin/main HEAD`；`git diff --stat origin/main...HEAD`；`git diff c1ed9d4^..c1ed9d4 -- package.json package-lock.json`
- `node -p "require('./package.json').version"`；`node -p "JSON.stringify({top:require('./package-lock.json').version,pkg:require('./package-lock.json').packages[''].version})"`
- `gh pr view 539 --json title,body,baseRefName,headRefName,state`
- `git tag -l 'v0.60.0'`；`grep -n "T711\|T710" .nao-fleet/task-idx.md`；`tail -5 .nao-fleet/task-archive.md`
- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `node apps/user-view-check/check.mjs`
- `npm run build --prefix apps/document`
- `npm run check:links --prefix apps/document`
- `bash .agents/scripts/nao-fleet.sh workbench release prep T711`（落盘前后）
- `npm run test:t4:full`（全量只跑一次，墙钟 886s）
- 核对 `release-notes-v0.60.0.md` 全文（状态行 / 表格 / 用户正文编号 / 技术细节段）

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- `npm run test:t4:full`：exit=0 · PASS=85 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17 条：`06:static-contract`×2、`09:backend-gate`、`15:backend-gate`×3、`19:backend-gate`、`20:backend-gate`、`30`–`34:backend-gate` 各 1、`38:backend-gate`×2、`40:backend-gate`×2）· RESULT 行：`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 墙钟 886s（约 14.8 分钟）· 注册用例 85（最大编号 96，退役编号不连续属正常）
- `bash .agents/scripts/nao-fleet.sh check`：exit=0 · `check: OK · roles=7 · files=130`
- `npm run check:agents`：exit=0（tsc 零报错）
- `node apps/user-view-check/check.mjs`：exit=0（扫描 37 文件，未发现裸写机制路径）
- `npm run build --prefix apps/document`：exit=0（`build complete in 4.25s`）
- `npm run check:links --prefix apps/document`：exit=0（扫描 118 文件 / html 38 · 校验 303 资源属性 · 外链 0 处）
- `workbench release prep T711`：exit=0；notes 存在、状态「待核验」、无表格、标题 `v0.60.0`；版本一致 package.json=0.60.0 · package-lock.json=0.60.0；PR #539 OPEN、正文含「文档同步」与 `Closes #538`；归档·工作区：task-idx 有 T711 行、task-archive 归档行待 PM 合并前提交、工作区干净
- 静态核对：`package.json` 仅 version 一行变化；`package-lock.json` 仅顶层与 `packages[""].version` 两行变化（依赖零改动）；分支为 `origin/main` 祖先（based_on_main=0）；`v0.60.0` tag 尚未创建（合并后由 PM 打）

## ③ 未覆盖项与理由

- 未覆盖：npm 发布与发布后核验（`latest` / `dist.integrity` 与本地 tarball 比对）—— 属发布后动作，`npm publish` 由用户执行；当前 notes 状态「待核验」，未出现违规的「已核验」。
- 未覆盖：tag / GitHub Release 创建与归档行落盘 —— 按流程在 PR 合并后由 PM 执行；当前前置事实（v0.60.0 未打 tag、task-archive 缺 T711 归档行、Issue #538 待 `Closes #538` 合并自动关）均符合准备态。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（版本号与发版说明、只读 CLI 核对，无 UI 呈现）。
- 未覆盖：造数/探针数据回滚 —— 不适用（无业务表写入；t4 全量自带临时目录清理）。
- 残留风险：无已知残留。

## ④ 放行 / 不放行

- **放行**（交 PM 验收；无缺陷单；合并后按流程完成 tag/Release → 用户 publish → PM 核验并回填「已核验」）。

## 逐条 AC 结论

- **AC1 PASS**：`package.json` = 0.60.0；`package-lock.json` 顶层与 `packages[""].version` = 0.60.0，diff 仅两处版本行、依赖未动；`release-notes-v0.60.0.md` 状态行「待核验」、全文无表格、用户正文（本次更新 / 请留意 / 升级说明）无内部编号与内部实现细节、以用户可读语言覆盖六类 workflow、D 型讨论验收、workbench 草稿/机读/多仓巡检/发布核对、首次接手路径与修复项；内部任务号仅在「技术细节（可略过）」；PR #539 正文含「文档同步」节与 `Closes #538`（`workbench release prep T711` 抽取确认）。
- **AC2 PASS（发布后动作，当前无违反）**：notes 状态为「待核验」，未提前写「已核验」；BR5 核验判据（latest=0.60.0 + integrity 与本地 tarball 逐字节一致）与异常记录要求保留在发布流程中，待用户发布后由 PM 核验回填。
- **AC3 PASS（准备态）**：分支基于 `origin/main`；`v0.60.0` tag 未提前创建（合并后指向 main 合并提交）；本轮门禁全绿（full test exit=0 · check exit=0 · check:agents exit=0 · user-view-check exit=0 · 文档站 build/check:links exit=0）；本文件落盘前工作区干净。
- **AC4 PASS**：全量门禁 exit=0，SKIP=0、DEGRADE=0、FAIL=0、85/85 PASS，NOTE=17 全部命中白名单；未触发中止条件。
- **AC5 PASS（准备态）**：notes 与 Release 将同源（`--notes-file` 指向本任务目录 notes，标题裸 `v0.60.0`，待 PM 创建）；task-idx 已有 T711 行，归档行待 PM 合并前提交；PR 正文 `Closes #538` 将在合并时自动关闭 Issue；文档同步路径已随 PR 列明并核对无缺口。
