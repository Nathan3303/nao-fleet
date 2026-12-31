# QA 独立验收报告 · T750（准备并发布 v0.68.0）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T750-release-v0.68.0/prd.md` §七 AC · `kickoff.md` · `release-notes-v0.68.0.md`（PM 定稿，未改）
- 被测：分支 `feat/617-release-v0.68.0` · 全量复验 HEAD `3ba04e819277a0fe4f66fb4cab0314cb949a9d3f`（RD 交付 `3ba04e8`，相对 main 共 8 文件；QA 报告提交在其后）
- 派单范围：发布准备验收 v0.68.0（0.67.0 → 0.68.0；T745–T749；AC1–AC6）——静态核对 product.md / 版本 / notes / PR / 文档同步 / AC6，唯一一次发布前全量 `npm run test:t4:full`（87 例）与全部门禁，产出 qa-verify.md 并路径级提交 push；不改 product.md / notes / 功能 / 测试 / 历史任务；不合并、不 publish、不建 tag/Release。
- 派单作用域与变异：验收对象为当前分支准备态全量产物（`main...HEAD` 8 文件：product.md、package.json、package-lock.json、T750 任务文档与 task-idx）；全量运行前后工作区均干净，仅本报告落盘；变异面由全量套件自带（case 06 契约/函数清单三向守恒与负控、case 61 T749 变异 A–D、case 74 非法角色/白名单、case 98 变异 3 组等）；本轮未改测试/生产代码。
- 可否：能（放行）｜范围外（未做）：未合并、未建 tag/Release、未执行 `npm publish`、未改 product.md/notes/功能/测试/历史任务；归档行未提交（按派单由 PM 合前提交）｜发现：无。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> feat 必选 gate 为 `qa-verify.md` + `check`；AC4 另要求 docs build/check:links、user-view-check、全量 `test:t4:full`。`repro=na`（本任务无 fix repro）；全量 `test:t4:full` rc=0（87/87 PASS，SKIP=0/DEGRADE=0）⇒ `regression-test=0`。

## 测试计划

- 测什么：
  - AC1 / AC6：product.md 111 行 ≤120 / 10 固定章 / 无表格；现状能力 T745–T749 与仓内真值一致（DDD 战略技能与领域模板、rd-be v21 / rd-fe v22 / pm v58、按需规程 20 份、显式触发两技能与署名、默认模型与文档站）；已发布版本保持 0.67.0（待回填）；事实源指针补 D7、发版说明指向 T750 notes 并保留 T711–T743 历史；变更记录 +1 行（T748 + 发布准备，用户确认 2026-12-31）；非目标段未改。
  - AC2：package.json 与 package-lock.json 顶层/`packages[""]`=0.68.0 且依赖未动；`nao-fleet --version`=0.68.0；notes 状态待核验 / 无表格 / 标题 v0.68.0 / 用户正文含显式触发、DDD 默认不启用、角色卡版本提醒且无内部痕迹；`workbench release prep T750` rc=0；PR #618 正文含「文档同步」节与 `Closes #617`；文档同步清单逐项真实存在且口径一致。
  - AC3 / AC5（准备态）：分支基于 main、工作区干净、`v0.68.0` tag 未创建；notes 标题裸 `v0.68.0`、PR `Closes #617`；归档行按派单待 PM 合前提交。
  - AC4：`check` / `check:agents` / 文档站 build·check:links / user-view-check 全 rc=0；发布前全量 `npm run test:t4:full` 只跑一次不并行、rc=0、87 例 PASS、FAIL=0 / SKIP=0 / DEGRADE=0、NOTE 全白名单；files=144 / functions=384 守恒；抽核 case 06/61/74/98 与模型断言（18/24/32 用例全量覆盖）。
- 不测什么：发布后动作（用户 `npm publish`、npm latest/integrity/tarball、tag/Release 同源、Issue 自动关闭、发布后回填与任务会话 close）——准备态归用户/PM；视觉/UI 呈现——不适用（无 UI 呈现变更）；真实外部 provider 实机拉起——不属本仓门禁。
- 风险评估：最高风险为发布前全量门禁与版本/notes/基线不一致；缓解=静态核对 + 唯一一次全量复验 + `release prep`；实测全绿、无阻塞。

## 分层对齐

- 配置/事实层（product.md、package.json/lock、roles.yaml、7 卡 frontmatter、notes、skills 清单）：静态核对 + `check` + `release prep` + diff。
- 命令/契约层（CLI `--version`/`--help`、角色模型默认、函数清单）：case 06 契约守护（files=144、functions=384 三向守恒 + 负控）、case 74 按角色模型（⓪ 包内默认 qa/rd-fe/uiux-designer）。
- 集成/文档层（文档站 130 文件/335 属性、user-view 41 文件、静态断言、T749 技能与 D7、Taste/CRLF）：docs build / check:links / user-view-check / case 61/98/97。
- 端到端/生命周期（真 herdr + 真 pi 生命周期）：全量 case 32 PASS（含 NOTE 白名单）。
- 各态断言（全量中均为 PASS/SKIP，无 FAIL）：成功态=87 例 PASS、各门禁 rc=0；失败有输出=case 74 非法角色/白名单、case 18 四态/白名单、case 61 T749 变异 A–D 必红；失败无输出=case 35 无 stash 零输出；无凭据=case 26 无凭据不重试；超时=case 26 超时才重试、case 29 就绪门超时 fail loud。

## 数据通道

- 静态验收全部经 Git 文件/diff/命令输出读取：版本号取自 package.json / package-lock.json，`--version` 取 CLI 实际输出，`release prep` 实时只读解析 notes/版本/PR（gh 只读），文档校验读取文件系统与构建产物。
- 全量运行经 `npm run test:t4:full` 并行池逐例独立夹具/TMPDIR，日志落 `/tmp/t750-t4-full.log`，rc 落 `/tmp/t750-t4-full.rc`；运行前后 `git status --porcelain` 均为空（静默工作区），且起跑前 `pgrep` 确认无其它 full 进程、全程只启动一份。
- 子 shell/子进程场景由全量套件实跑覆盖（含 case 26/27/32 等）；本轮未改造数/探针类真实业务数据（无数据库/无生产数据）。

## ① 跑了什么命令（逐字）

```bash
git status --short --branch; git log --oneline -5; git tag --list v0.68.0
git merge-base --is-ancestor main HEAD
git show --stat 3ba04e8; git show --format= -- .nao-fleet/product.md package.json package-lock.json
wc -l .nao-fleet/product.md; grep -n '^#' .nao-fleet/product.md; grep -n '^|' .nao-fleet/product.md
node -e 'const p=require("./package.json"),l=require("./package-lock.json"); console.log(p.version, l.version, l.packages[""].version)'
node bin/nao-skill.js --version; node bin/nao-skill.js --help
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run build --prefix apps/document
npm run check:links --prefix apps/document
bash .agents/scripts/nao-fleet.sh workbench release prep T750
gh pr view 618 --json number,title,headRefName,baseRefName,isDraft,body,state
bash tests/t4/run.sh --list | tail -n +2 | wc -l
find .agents -type f | wc -l; find .agents/skills -maxdepth 1 -name '*.md' ! -name README.md | wc -l; find .agents/skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l
# 唯一一次全量（后台运行、日志留存、无并行第二份）
nohup bash -c 'npm run test:t4:full > /tmp/t750-t4-full.log 2>&1; echo $? > /tmp/t750-t4-full.rc' >/dev/null 2>&1 &
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=144`
- `npm run check:agents`：rc=0（tsc 无报错）
- 发布前全量 `npm run test:t4:full`：HEAD `3ba04e8` · 工作区静默 · rc=0 · 87 例 · PASS=87 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（NOTE 白名单=17，全部 `06:static-contract`×2 + `backend-gate`×15）；日志 `/tmp/t750-t4-full.log`；`grep -c '^RESULT: PASS$'` → `87`；`grep -c '\[FAIL\]'` 命中行均为 PASS 断言内的说明文字（无实际 FAIL）
- 全量断言：`grep -c '\[PASS\]' /tmp/t750-t4-full.log` → `6408`
- 文档站 `npm run build --prefix apps/document`：rc=0（build complete）
- 文档站 `npm run check:links --prefix apps/document`：rc=0 · `扫描 130 个文件（html 42）· 校验 335 个资源属性 · 外链 0 处 · 图标 84 条 / 2 个唯一文件`
- `node apps/user-view-check/check.mjs`：rc=0 · `扫描 41 个文件，未发现裸写机制路径`
- `node bin/nao-skill.js --version`：rc=0 · `0.68.0`；`--help` 顶部 `nao-fleet v0.68.0`
- 版本三处：package.json=`0.68.0` · package-lock.json 顶层=`0.68.0` · `packages[""]`=`0.68.0`；`3ba04e8` 仅 3 文件 +7/−6，依赖未动
- `workbench release prep T750`：rc=0 · notes 存在=是 / 状态=待核验 / 表格=无表格 / 标题版本=v0.68.0（与文件名一致）；版本一致 0.68.0；PR #618 OPEN · 正文含「文档同步」=是 · 含 Closes #=是（#617）；notes 用户正文核对=✅ 无内部痕迹；工作区=干净；task-idx 仍存在 T750 行、task-archive 缺行（待 PM 合前提交）
- 计数守恒：`find .agents -type f | wc -l` → `144`；case 06 `T567-A: 384 三向守恒… PASS`（`functions.txt` total=384）；注册用例 `run.sh --list | tail -n +2 | wc -l` → `87`
- 技能计数：按需规程扁平 `.md`（排除 README）=`20`；随包技能 `SKILL.md` 目录=`15`（与 `package.json` `pi.skills`=15 一致）
- 抽核：case 61 `T749 真仓：两技能/PM 卡 v58/role-kernel/skills 20 份/D7 decided/product 全过` PASS + 变异 A–D 必红/还原复绿 PASS；case 74 `⓪ qa → --model deepseek-v4.1-flash` / `rd-fe → glm-5.3-flash` / `uiux-designer → qwen3.8-flash` PASS；case 06 golden `check: OK · roles=7 · files=144` 与函数清单 384 PASS；case 98 PASS；用例 18/24/32 在全量中 PASS。

## 缺陷（闭环）

- 无。

## ③ 逐 AC 结论

- **AC1**：PASS —— `.nao-fleet/product.md` 111 行（≤120）、10 个固定章、0 表格；现状能力含 T745–T749（`ddd-strategic.md`、栈无关后端/前端 DDD 参考、UI/UX 判据归位、领域模板与 PRD 可选节、rd-be v21 / rd-fe v22 / pm v58、显式触发 `in-your-own-words.md` / `show-me-your-work.md`、D7 记录、按需规程 20 份、MIT/pstack 署名）；已发布版本 `0.67.0（v0.68.0 发布核验后回填…）`；事实源指针含 D7、发版说明为 T750 notes 且保留 T711–T743 历史；变更记录 +1 行（T748 + 发布准备 v0.68.0，确认人 用户确认 2026-12-31）；`git show 3ba04e8 -- .nao-fleet/product.md` 仅 4 处 hunk，非目标段未改（且 diff 无其它文件/代码）。
- **AC2**：PASS —— 版本三处均 `0.68.0`、依赖未动；`nao-fleet --version`=0.68.0；notes 状态待核验 / 无表格 / 标题 `# v0.68.0` / 用户正文含显式触发技能、DDD 默认不启用、角色卡版本递增提醒，用户正文无内部文件名/路径/任务号/内部痕迹（`release prep` 核对 ✅）；`workbench release prep T750` rc=0（notes 核对 ✅、版本一致、PR #618 含「文档同步」+ `Closes #617`）；PR 文档同步清单 12 个文件均存在，`/skills` 20 份、`/advanced/ddd`、默认模型口径与 roles.yaml/README/INSTALL/模型推荐页一致，CLI 帮助版本一致。
- **AC3**：PASS（准备态）—— `git merge-base --is-ancestor main HEAD` rc=0（分支基于 main 最新）；`git status --porcelain` 空（全量前后）；`git tag --list v0.68.0` 无输出（未提前创建）；notes 仍「待核验」未写已核验。发布后 latest/integrity 异常分支待 publish 后适用。
- **AC4**：PASS —— 全量 `npm run test:t4:full` rc=0：87 例 · PASS=87 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（全白名单）；`check` rc=0（roles=7 · files=144）· `check:agents` rc=0 · 文档站 build/check:links rc=0（130 文件/335 属性/外链 0）· user-view-check rc=0（41 文件）；files=144 / functions=384 守恒；全量只跑一次不并行、静默工作区、日志留存。
- **AC5**：PASS（准备态）—— notes 标题裸 `v0.68.0`、PR #618 正文含 `Closes #617`、notes 未提前标已核验；归档行按派单由 PM 合前提交（当前 task-idx 仍存在 T750 行、task-archive 缺行属预期）；tag 指向 main 合并提交 / Release 与 notes 同源 / Issue 自动关闭 / 发布后任务会话 close 待合并且发布后核验。
- **AC6**：PASS —— product.md 事实与实现/文档一致（T745–T749 描述无夸大；显式触发 skills 均声明不自动/不设门禁，DDD 默认不启用且不新增 gate/config/workflow/脚本/CLI；未发布不写已发布）；文档同步无缺口（`/skills` 20 份、`/advanced/ddd`、导航、model 默认模型、README/INSTALL/faq/fleet-config/workbench/taste/08-maintenance/05-task-runtime/docs nav/CLI help 均核对）。

## ④ 未覆盖项与理由

- 发布后动作：用户 `npm publish`、npm latest/dist.integrity/tarball 核验、product.md 已发布版本回填、notes 改「已核验」、tag/Release 同源校验、Issue 自动关闭复核、任务会话 close —— 准备态不适用，归用户/PM（发布后按 AC3/AC5 执行）。
- 归档行（task-archive 加行 + task-idx 删行）：未由 QA 提交，按派单/红线由 PM 合前提交（含空闲快照）。
- 视觉/UI 呈现：不适用（本任务无 UI 呈现变更，仅版本号与产品基线静态同步）。
- 真实外部 provider 实机拉起：不适用（不属本仓发布门禁；全量已覆盖本仓夹具与真 herdr/pi 生命周期）。

## 结论（放行 / 不放行）

**放行。** 依据：发布前全量 `npm run test:t4:full` rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 全白名单），`check` / `check:agents` / 文档站 build·check:links / user-view-check 全 rc=0，files=144 / functions=384 守恒；AC1–AC6 全 PASS（AC3/AC5 为准备态）。已知残留：归档行由 PM 合前提交；合并后 tag/Release 同源与用户 `npm publish` 后核验回填归 PM/用户（非本轮发布前阻塞）。
