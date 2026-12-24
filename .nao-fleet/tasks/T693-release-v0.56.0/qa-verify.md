# QA 发布前验收 · T693（准备 v0.56.0 发布）

- 任务：T693 · Issue #498 · 分支 `feat/498-release-v0.56.0` · PR #499（Draft）
- 被测提交：`377356c`（`chore(693): 版本号升至 0.56.0`）；QA 仅新增本报告，未改功能代码
- 环境：Linux 本仓工作区，`NAO_TERMINAL=app`，Node/npm 项目锁定依赖，日期 2026-12-24
- 验收依据：`.nao-fleet/tasks/T693-release-v0.56.0/prd.md` §七 AC1–AC5

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run build --prefix apps/document
npm run check:links --prefix apps/document
npm run test:t4:full
bash tests/t4/run.sh --list
grep -c '\[PASS\]' /tmp/t693-t4-full.log
```

附加只读核对：`git status --porcelain`、`git log --oneline main..HEAD`、`git diff --stat main..HEAD`、`git show main:package.json`、`git ls-remote --tags origin v0.56.0`、`gh pr view 499 --json ...`、`grep -n 'T693' .nao-fleet/task-idx.md`。

## 二、实测数字

- `bash .agents/scripts/nao-fleet.sh check` → rc=0 · `check: OK · roles=7 · files=127`
- `npm run check:agents` → rc=0（`tsc -p tsconfig.agents.json` 无输出）
- `node apps/user-view-check/check.mjs` → rc=0 · 扫描 37 个文件，未发现裸写机制路径（临时夹具 24 项用户仓路径，`.agents/` 下 0 项）
- `npm run build --prefix apps/document` → rc=0 · vitepress build complete in 4.04s
- `npm run check:links --prefix apps/document` → rc=0 · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件
- `npm run test:t4:full` → rc=0 · 用例 81 / 81 PASS（`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = 81）· 断言 PASS 行 4323（`grep -c '\[PASS\]'` = 4323）· `SKIP=0 · DEGRADE=0 · NOTE=17`（NOTE 均命中白名单 17/17）
  - 汇总尾行：`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）`
  - 未并行执行，仅跑一次；缓存目录已清理
- 分支/工作区：当前分支 `feat/498-release-v0.56.0`；`git merge-base --is-ancestor main HEAD` rc=0（基于 main）；`git status --porcelain` 空；`main..HEAD` 2 条提交（`377356c`、`70c029b`），`git diff --stat main..HEAD` 5 文件 +138 −1（仅 `package.json` 版本行 + T693 文档/台账，无功能代码）

### 逐 AC 结论

- **AC1 — PASS**：`package.json` version = `0.56.0`（main 为 `0.55.0`）；`release-notes-v0.56.0.md` 存在，状态行「待核验」，无表格（正文无 `|` 表格）；面向用户正文无任务/Issue 编号，内部编号仅出现在末尾「技术细节（可略过）」段（符合 `.agents/common/release-notes.md` §一.2）；覆盖 v0.54.0 之后全部用户可见变化（product-brief 技能、随包技能一览页、文档站用户视角+自动校验、usage 命令、流程/测试稳定性），并注明 0.55.0 未发布已跳过；PR #499 正文含「文档同步」一节与 `Closes #498`。
- **AC2 — PASS（发布后待执行）**：当前 notes 状态为「待核验」，未提前写「已核验」；PRD/PR 已写明唯一核验判据（latest=0.56.0 且 dist.integrity 与本地 `npm pack` tarball 逐字节一致，不一致则记录实际值并走下一 PATCH、不删 tag）。
- **AC3 — PASS（tag 属合并后待办）**：当前工作区干净、分支基于 main、全部门禁 rc=0；`v0.56.0` 本地与远端均尚未创建（`git ls-remote --tags origin v0.56.0` 无输出），按流程由 PM 在本 PR 合并后打 tag 指向 main 合并提交，验收时点无提前打 tag 违规。
- **AC4 — PASS**：全量门禁 rc=0 且 SKIP=0、DEGRADE=0、NOTE=17 全白名单；未出现失败或需中止发布的情形。
- **AC5 — PASS（Release / 归档行属后续时点待办）**：notes 为唯一权威落盘，Release 待合并后按 `--notes-file` 同源创建、标题口径为裸 `v0.56.0`；PR 正文 `Closes #498` 已存在（合并自动关单）；归档行按 T692 新规由 PM 在验收通过后、合并前提交本分支——当前 `task-idx.md` 保留 T693「进行中」行、`task-archive.md` 未含 T693，属时点未到，非缺陷。

## 三、未覆盖项与理由

- 无功能代码改动，无需额外代码级回归；既有全量套件已覆盖。
- 发布后项未执行（属后续阶段）：`npm publish`（恒由用户本地执行）、npm 核验、tag 创建与推送、GitHub Release 创建、Issue 自动关闭复核、T692 归档行提交。理由：本任务时点为发布前 QA 验收，PR 尚未合并。

## 四、放行 / 不放行

- **结论：放行**（发布前门禁全绿；AC1–AC5 当前时点全部通过）。
- **已知残留（均为合并后/发布后待办，不阻断放行）**：
  - PM 验收通过后、授权合并前：按 T692 新规提交台账归档行（`task-idx.md` 删 T693 行 + `task-archive.md` 加已合并行）并 push 分支。
  - PR 合并后：打 `v0.56.0` tag 指向 main 合并提交（现已确认不存在）；用 `--notes-file` 创建标题为裸 `v0.56.0` 的 Release；复核 Issue #498 自动关闭。
  - 用户执行 `npm publish` 后：PM 按唯一判据核验 latest 与 integrity，回填 notes 状态与实测值，才能写「已核验」。
- **发布建议**：可进入 PM 验收与合并闸门；合并后按上述顺序发布，任何门禁异常按 AC4 中止而非写成发布成功。
