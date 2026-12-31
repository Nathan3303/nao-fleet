# QA 独立验收报告 · T743（更新产品基线并发布 v0.67.0）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T743-release-v0.67.0/prd.md` §七 AC · `kickoff.md` · `release-notes-v0.67.0.md`（PM 定稿，未改）
- 被测：分支 `feat/603-release-v0.67.0` · 全量复验 HEAD `dd25fbc`（含 T744 修复 `947c322` + main 同步 merge `ca6c945`；RD 交付 `0f82087`，product.md 标注提交 `dd25fbc`）
- 派单范围：发布准备复验（全量重跑）——重跑全量 `npm run test:t4:full`（只跑一次、不并行）+ 门禁 + 静态核对同步结果；更新 qa-verify / defects 并 push；不改 product.md / notes / 测试 / 生产代码；不合并、不 publish、不建 tag/Release。
- 派单作用域与变异：验收对象为当前分支全量产物（`main...HEAD` 10 文件：版本号 3 行、product.md 基线、T743 任务产物、task-idx）；全量运行不改工作区（仅本报告与 defects.md 更新）；变异面由全量套件自带（case 06 静态契约、case 18 codegraph 四态/变异、case 24 AC3 全局 PROMPT 变异、case 32 ⑦'/⑦'' 反证、case 61/74 等）；本轮未改测试/生产。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> feat 必选 gate 为 `qa-verify.md` + `check`；AC4 另要求 docs build/check:links、user-view-check、全量 `test:t4:full`。`repro=na`（本任务无 fix repro）；全量 `test:t4:full` rc=0（87/87 PASS）⇒ `regression-test=0`。

## 测试计划

- 测什么：
  - AC4 全量发布前门禁：`npm run test:t4:full` rc=0、87 例全 PASS、FAIL=0 / SKIP=0 / DEGRADE=0、NOTE 白名单；`check`、`check:agents`、文档站 build/check:links、user-view-check rc=0；files=139 / functions=384 守恒；`release prep T743`、`--version`。
  - AC1 / AC6：product.md 105 行 ≤120 / 10 固定章 / 无表格 / `T741 快照：` 标注；现状能力 T736–T742 事实（role-kernel、7 卡版本/行数、默认模型与 roles.yaml、no-prose 审计数字）、已发布版本仍 0.66.0、事实源 D5/D6 + T743 notes + 历史、变更记录 +1 行、非目标段未改。
  - AC2：package.json 与 package-lock 顶层/`packages[""]`=0.67.0 且依赖未动；`--version`=0.67.0；notes 待核验/无表格/标题 v0.67.0/用户正文含默认模型变更提醒与覆盖方式、`release prep` 核对 ✅；PR #604 含「文档同步」节 + `Closes #603`；文档同步无旧口径。
  - AC3 / AC5（准备态）：分支含 main 最新（`947c322`）、工作区干净、`v0.67.0` tag 未提前创建；notes 标题裸 `v0.67.0`、归档行待 PM 合前提交。
  - 缺陷闭环：DEF-T743-01/02/03 复验证据（T744 `92c5863` + 本轮全量）。
- 不测什么：发布后项（用户 `npm publish`、npm latest/integrity/tarball、tag/Release、Issue 自动关闭）——准备态归用户/PM；视觉/UI 呈现——不适用（无 UI 呈现变更）；真实外部 provider 实机拉起——不属本仓门禁。
- 风险评估：上一轮唯一风险为全量 3 例失败（已由 T744 修复并合入 main）；本轮全量复验 87/87 通过、缺陷已关闭；其余准备态项静态核对一致。

## 分层对齐

- 配置/事实层（product.md、roles.yaml、role-kernel、7 卡 frontmatter、notes）：静态核对 + `check` / `release prep` / diff。
- 命令层（版本号、CLI `--version`、默认模型解析与覆盖）：`--version` + 全量 case 74（39 断言）。
- 集成/契约（文档站、用户视角校验、agent TS、函数/文件守恒、codegraph 状态、T744 三处测试适配）：docs build / check:links / user-view-check / check:agents / 全量 case 06/18/24/32。
- 端到端（真 herdr + 真 pi 生命周期）：全量 case 32 PASS。
- 各态断言：成功态（全量 87 例 PASS、门禁 rc=0）；失败有输出（case 74 非法角色/白名单、case 18 四态/白名单、case 32 ⑦'/⑦'' 反证）；NOTE 白名单（17 条来源已核）；上一轮红态（18/24/32）→ T744 修绿 → 本轮全量绿。

## 数据通道

- 静态验收经 Git 文件/diff/命令输出读取；version 从 package.json/package-lock 读取，`release prep` 实时解析版本、notes、PR（gh 只读）。
- 全量运行经 `npm run test:t4:full` 并行池逐例独立 `T4_CACHE_DIR`/`TMPDIR`，日志落临时文件 `/tmp/t743-t4-full-rerun.log`，工作区零写入（运行前后 `git status --porcelain` 空）。
- 模型/夹具通道：case 74 经 `T4_HERDR_CALL_LOG` 检查 `exec pi` 命令串；case 32 经私有 `PI_CODING_AGENT_DIR` 的 `settings.json`/`auth.json` + 真 herdr pane（T744 适配后全 PASS）。

## ① 跑了什么命令（逐字）

```bash
git branch --show-current; git status --porcelain; git log --oneline -8; git merge-base --is-ancestor main HEAD
git tag --list v0.67.0; git diff --stat main...HEAD; git log --oneline -1 -- tests/t4/cases/32-real-herdr-roundtrip.sh
head -6 .nao-fleet/tasks/T743-release-v0.67.0/release-notes-v0.67.0.md; grep -n '"version"' package.json; sed -n '1,12p' package-lock.json
pgrep -af "test:t4:full|tests/t4/run.sh" | grep -v pgrep
npm run test:t4:full > /tmp/t743-t4-full-rerun.log 2>&1
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node bin/nao-skill.js --version
bash .agents/scripts/nao-fleet.sh workbench release prep T743
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
find .agents -type f | wc -l
wc -l .nao-fleet/product.md; grep -n '^## ' .nao-fleet/product.md; grep -c '^|' .nao-fleet/product.md; grep -n 'T741 快照' .nao-fleet/product.md
gh pr view 604 --json state,isDraft,headRefName,baseRefName,title
```

## ② 实测数字

- **`npm run test:t4:full`：rc=0 · 总例数 87 · PASS=87 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单命中 17 条）**；日志 `/tmp/t743-t4-full-rerun.log`。NOTE 白名单明细：`06:static-contract`×2、`09:backend-gate`、`15:backend-gate`×3、`19:backend-gate`、`20:backend-gate`、`30:backend-gate`、`31:backend-gate`、`32:backend-gate`、`33:backend-gate`、`34:backend-gate`、`38:backend-gate`×2、`40:backend-gate`×2。上一轮失败用例 18/24/32 本轮均 PASS；case 06 PASS（含 `files=139`、`T567-A: 清单行数 == 384` 守恒）、case 74 PASS。
- `check`：rc=0 / `check: OK · roles=7 · files=139`（附信息行：codegraph 齐备、生效后端 app）；`find .agents -type f | wc -l` = 139。
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无错误）。
- 文档站 `build`：rc=0（`build complete in 4.70s`）；`check:links`：rc=0（`扫描 127 个文件（html 41）· 校验 327 个属性 · 外链 0 处`）。
- `user-view-check`：rc=0（扫描 40 个文件，未发现裸写机制路径）。
- `nao-fleet --version`：`0.67.0`（rc=0）。
- `workbench release prep T743`：rc=0 —— notes 存在/状态待核验/无表格/标题 `v0.67.0`；版本一致 `package.json=0.67.0 · package-lock.json=0.67.0`；PR #604 OPEN 含「文档同步」与 Closes #603；**notes 用户正文核对：✅ 无内部痕迹**；工作区干净；task-idx 仍在 / task-archive 缺行（归 PM 合前提交）。
- 同步/静态核对：分支含 main 最新 `947c322`（merge `ca6c945`；`merge-base --is-ancestor main HEAD` rc=0）；`git log -1 -- tests/t4/cases/32-real-herdr-roundtrip.sh` = `947c322`（T744 三测试修复已在分支）；`git tag --list v0.67.0` 空；`git status --porcelain` 空；`main...HEAD` 10 文件（product.md 9、package-lock 4、package.json 2、T743 任务产物、task-idx），无生产代码/测试/notes 越界（T744 测试修复已在 main 侧）。
- product.md：105 行（≤120）/ 10 个 `##` 固定章 / 0 表格行；第 54 行已标注 `no-prose 轻量法（只读审计 T741 快照：139 文件 / 1,389,288 字节；agent-facing md+example 94 / 527,742 字节）`；已发布版本 0.66.0 待 v0.67.0 回填；事实源含 D5/D6 + T743 notes 并保留历史。
- 全量复验前红态对照：上一轮失败三例（18/24/32）→ T744 `92c5863` 复验三例 PASS → 本轮全量 87/87 PASS（红→绿闭环；历史失败数字见 defects.md）。

## 缺陷（闭环）

- **DEF-T743-01**（case 24）：**Closed** —— Fixed `947c322`（T744）；QA 复验 `92c5863`（`--case 24` PASS 79 断言）；本轮全量 case 24 PASS（87/87）。
- **DEF-T743-02**（case 18）：**Closed** —— Fixed `947c322`（T744）；QA 复验 `92c5863`（`--case 18` PASS 67 断言）；本轮全量 case 18 PASS（87/87）。
- **DEF-T743-03**（case 32）：**Closed** —— Fixed `947c322`（T744）；QA 复验 `92c5863`（`--case 32` PASS 97 断言）；本轮全量 case 32 PASS（87/87）。
- 无新增缺陷；观察项已解决（product.md 已于 `dd25fbc` 标注 `T741 快照：`，105 行/10 章/无表格，见 defects.md）。

## ③ 逐 AC 结论

- **AC1**：PASS —— product.md 105 行 / 10 固定章 / 0 表格；现状能力补 T736–T742（role-kernel/7 卡版本行数/默认模型/机制沉淀/验证评审/审计快照）；已发布版本仍 0.66.0（待回填）；事实源 D5/D6 + T743 notes + 历史保留；变更记录 +1 行（用户确认 2026-12-30）；非目标段未改（`main...HEAD` 仅 10 文件，product.md diff 9 行变更）。
- **AC2**：PASS —— package.json 1 行 + package-lock 顶层/`packages[""]` 2 行 = 0.67.0，依赖未动；`--version`=0.67.0；notes 状态待核验/无表格/标题 `# v0.67.0`、用户正文含默认模型行为变更提醒 + `roles.models`/`--role-model`/`-m` 覆盖方式，`release prep` notes 用户正文核对 ✅ 且版本一致；PR #604 正文含「文档同步」节与 `Closes #603`。
- **AC3**：PASS（准备态）—— 分支含 main 最新 `947c322`（merge `ca6c945`）、工作区干净、`v0.67.0` tag 不存在；notes 仍「待核验」未提前写已核验。发布后 latest≠0.67.0/integrity 不一致分支待 publish 后适用（见 ④）。
- **AC4**：PASS —— 全量 `npm run test:t4:full` rc=0：87 例 · PASS=87 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（全白名单）；`check` rc=0（roles=7 files=139）· `check:agents` rc=0 · 文档站 build/check:links rc=0（127 文件/327 属性）· user-view-check rc=0（40 文件）· files=139 / functions=384 守恒；上一轮 3 例失败已修复复验并关闭（DEF-T743-01/02/03 Closed）。
- **AC5**：PASS（准备态）—— notes 标题裸 `v0.67.0`、PR 正文 `Closes #603`；归档行按派单由 PM 合前提交（当前 task-idx 仍在、task-archive 缺行属预期）；tag 指向 main 合并提交 / Release 与 notes 同源 / Issue 自动关闭待合并且发布后核验。
- **AC6**：PASS —— product.md 事实与实现/文档一致（role-kernel、7 卡 version/updated/行数、roles.yaml 默认模型、no-prose 审计数字已标注 T741 快照，无夸大）；默认模型与 roles.yaml 一致；未发布不写已发布（仍 0.66.0）；文档同步无缺口（`release prep` + docs build/check:links + user-view-check）。

## ④ 未覆盖项与理由

- 发布后核验（npm publish/latest=0.67.0、dist.integrity/tarball 字节、tag 指向 main 合并提交、Release 标题/正文同源、Issue 自动关闭）：本轮为发布准备态，未 publish/未合并，归用户与 PM 发布后执行；届时若 latest≠0.67.0 或 integrity 不一致不得写已核验。
- 归档行：未由 QA 提交，按派单/红线由 PM 合前提交（含空闲快照）。
- 视觉/UI 呈现：不适用（本版无 UI 呈现变更，仅版本号/产品基线/文档同步）。
- 真实外部 provider 实机拉起：不属本仓门禁范围；默认模型解析由全量 case 74 替身后端验证，真 pi 生命周期由 case 32 覆盖。

## 结论（放行 / 不放行）

**放行。** 依据：发布前全量 `npm run test:t4:full` rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单），`check` / `check:agents` / 文档站 build·check:links / user-view-check 全 rc=0，files=139 / functions=384 守恒；AC1–AC6 全 PASS（AC3/AC5 准备态）；DEF-T743-01/02/03 已复验关闭、无新增缺陷。已知残留：发布后核验与归档行归 PM/用户（非本轮阻塞）。
