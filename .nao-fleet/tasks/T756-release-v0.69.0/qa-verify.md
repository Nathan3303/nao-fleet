# QA 独立验收报告 · T756（准备并发布 v0.69.0）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T756-release-v0.69.0/prd.md` §五/§七 AC · `kickoff.md`
- 被测：分支 `feat/629-release-v0.69.0` · 提交 `6c6031a`（全量复验 HEAD `6c6031a`）
- 派单范围：发布准备验收 v0.69.0（0.68.0 → 0.69.0：T751 文档站审计优化、T752 D8 记录、T753 视觉验收闭环 v1、T754 文档站视觉验收指南、T755 QA 卡 v23；AC1–AC6）；发布前全量 `npm run test:t4:full`（87 例，只跑一次不并行）+ 目标门禁/静态核对；不改 product.md/notes/功能/测试/角色卡/历史任务，不 publish、不合并、不建 tag/Release。
- 派单作用域与变异：全量用例 87 例覆盖机制契约、文档站/产物、角色卡/模板与发布助手；变异自证由既有用例承担并在本轮全量实跑通过 —— case61（T753 6 组 + T755 3 组变异，PASS=227）、case98（Taste 变异 3 组，PASS=169）、case06（夹具/守护双向负控，PASS=401）、case74（PASS=39）。断言作用域为整段/行/字段（用例内逐个断言，含负控翻红点名）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：`product.md` 行数/章节/表格/已发布版本/现状能力（T751、T753–T755、D8）/事实源指针/变更记录/非目标段未改，与仓内真值比对。
  - AC2：版本三行与依赖未动、CLI `--version`；notes 状态/表格/标题/用户正文内容与无内部痕迹；`workbench release prep T756`；PR 正文「文档同步」节 + `Closes #629`；文档同步清单 vs 实际。
  - AC3/AC5（准备态）：merge-base 与 main、工作区干净、tag 未提前创建、PR 正文；发布后动作（tag/Release/npm/close）不在本轮。
  - AC4：发布前全量 `test:t4:full`（87 例）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check；files=145/functions=384 守恒。
  - AC6：product.md 描述与实现/文档一致性抽核（模型推荐、视觉验收、FAQ/术语/skills、旧路径、QA 卡 v23）。
- 不测什么：`npm publish` 后 latest/integrity/tarball 核验与回填（用户执行 publish，属发布后）；tag/Release 创建与同源核对；合并/Issue 自动关闭/归档行提交/会话 close（均属发布后 PM 动作）；不跑第二份全量（派单红线：只跑一次不并行）。
- 风险评估：最高风险 = 全量 87 例能力缺口导致 SKIP/DEGRADE 或失败；缓解 = 起跑前确认无并行 full 进程、静默工作区、单次 full 并在日志留存精确汇总；结果全绿。

## 视觉证据（UI 呈现类任务必填；非 UI 任务写「不适用：<理由>」）

- 不适用：本任务为发布准备（产品基线同步 + 版本号 + 发版说明 + 发布前门禁），无 UI 呈现变更（diff 仅 product.md/package*.json）；文档站指南页由全量 case 与文档站 build/check:links 校验。

## 分层对齐

- 单元/集成/端到端/夹具：本仓以 shell/Node 回归用例承载；全量 87 例含静态契约、CLI 集成、herdr 真机整轮（case32）、夹具负控/变异自证；其中 case61/06/74/98 分别覆盖规则载体、契约守护、角色模型、Taste 记忆。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：由全量用例承担并在日志中各态 PASS（典型：case14 BLOCKED/夹具失败态、case26 超时/无凭据不重试、case37/38 失败无输出、case68 失败零会话）；本轮无新增断言，未改动测试。

## 数据通道

- 被测实现的数据传递走文件 / 参数 / 返回值：`check` 读 `.agents/roles.yaml`/角色卡/文本契约；版本读 `package.json`/`package-lock.json`；`workbench release prep` 读任务目录 notes、PR（gh）与 package 版本；全量用例走临时夹具/参数/退出码。静态核对命令均实跑；子 shell 场景（check/test 脚本）实跑通过。

## ① 跑了什么命令（逐字）

```bash
# 准备态 / 静态核对
git status --porcelain
git branch --show-current
git merge-base HEAD main
git rev-parse --short HEAD
git tag --list v0.69.0
git show --format=fuller 6c6031a -- package.json package-lock.json .nao-fleet/product.md
node -e 'const p=require("./package.json");const l=require("./package-lock.json");console.log("pkg",p.version);console.log("lock",l.version,"root",l.packages&&l.packages[""]&&l.packages[""].version)'
node bin/nao-skill.js --version
wc -l .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md
grep -n '^|' .nao-fleet/product.md
grep -n '^|' .nao-fleet/tasks/T756-release-v0.69.0/release-notes-v0.69.0.md
gh pr view 630 --json number,title,headRefName,baseRefName,state,isDraft,body
bash tests/t4/run.sh --list | tail -n +2 | wc -l
export NAO_SKILLS=/home/nathan/Projects/nao-fleet && find "$NAO_SKILLS/.agents" -type f | wc -l
grep -n 'total:' .agents/scripts/fleet/functions.txt

# 门禁
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash .agents/scripts/nao-fleet.sh workbench release prep T756
npm run docs:build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs

# 发布前全量（仅执行一次，起跑前确认无其它 full 进程；日志 /tmp/t756-t4-full.log）
npm run test:t4:full > /tmp/t756-t4-full.log 2>&1
```

## ② 实测数字

- 静默工作区：`git status --porcelain` 空（0 行）；全量跑前 HEAD=`6c6031a`；起跑前 `pgrep -af 'tests/t4/run.sh|test:t4:full'` 无其它进程，active marker 均 stale。
- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=145`；`find .agents -type f | wc -l` → 145（一致）。
- `npm run check:agents`：rc=0（tsc 无错误）。
- `npm run test:t4:full`：rc=0 · 汇总 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 汇总表 87 例全 PASS（`grep -c '^  [0-9][0-9]  PASS' → 87`）· 断言 `[PASS]` 6430 行（`grep -c '\[PASS\]' /tmp/t756-t4-full.log → 6430`）· FAIL=0（汇总无 FAIL；日志中 2 处 `[FAIL]` 字样为 case14 断言文本，非失败断言）· SKIP=0 · DEGRADE=0 · NOTE=17 全在白名单（06:static-contract×2、09/15×3/19/20/30/31/32/33/34/38×2/40×2:backend-gate）。逐例抽核：case06 PASS（PASS=401）· case61 PASS（PASS=227，含 T753/T755 变异）· case74 PASS（PASS=39）· case98 PASS（PASS=169）· case42/32 等全 PASS。日志：`/tmp/t756-t4-full.log`。
- 文档站 `npm run docs:build`：rc=0（VitePress build complete）；`npm --prefix apps/document run check:links`：rc=0 · `扫描 133 个文件（html 43）· 校验 343 个资源属性 · 外链 0 处 · 图标 86 条 / 2 个唯一文件`。
- `node apps/user-view-check/check.mjs`：rc=0 · `扫描 42 个文件，未发现裸写机制路径`。
- `bash .agents/scripts/nao-fleet.sh workbench release prep T756`：rc=0 · 发版说明存在/状态待核验/无表格/标题 v0.69.0（与文件名一致）· 版本一致 `package.json=0.69.0 · package-lock.json=0.69.0` · PR #630 OPEN 正文含「文档同步」=是、含 Closes #n=是（#629）· notes 用户正文核对：✅ 无内部痕迹 · 工作区干净 · task-idx 仍有 T756 行、task-archive 缺归档行（PM 合前提交，见遗留）。
- 其它：`node -e` 版本 → `pkg 0.69.0 / lock 0.69.0 root 0.69.0`；`node bin/nao-skill.js --version` → `0.69.0`（rc=0）；`wc -l .nao-fleet/product.md` → 116；`grep '^## '` → 10 章；无表格；`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → 87；functions.txt `total: 384`（case06 三向校验随全量通过）。
- 文档同步抽核：`apps/document/content/advanced/visual-acceptance.md` 存在且导航含 `/advanced/visual-acceptance`；`reference/model-recommendations.md` 明确默认组合=推荐组合与三模型；`faq.md`/`glossary.md` 含视觉验收/视觉证据；`skills.md` 含 20 份规程与 ddd/视觉验收指针；`advanced/fleet-config.md`/`quickstart/troubleshoot.md`/`faq.md`/`advanced/nao-fleet.md` 为 `.nao-fleet/` 当前口径并注明 legacy；README/INSTALL 无 0.68/0.69 硬编码；`advanced/05-task-runtime.md`、`08-maintenance.md`、`taste.md`、`workbench.md`、`ddd.md` 均在。

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `product.md` 116 行 ≤120 / 10 固定章 / 无表格；现状能力含 T751 与视觉验收闭环 v1（D8/T753–T755：截图自检≤3 轮/截图矩阵/rubric/独立评审/四检查表/visual-evidence 模板/`/advanced/visual-acceptance`/QA 卡 v23 updated 2027-01-01/UIUX 保持 qwen3.8-flash 与后置项）；已发布版本=`0.68.0（v0.69.0 发布核验后回填；以发版说明与 npm 为准）`；事实源指针含 D8、visual-evidence 模板、`/advanced/visual-acceptance`、T756 notes 且保留 T750 及更早历史；变更记录追加 1 行（确认人 用户确认 2027-01-01）；`git show 6c6031a` 确认「非目标」段未改。
- **AC2**：PASS —— package.json/package-lock 顶层与 `packages[""]`=0.69.0，diff 仅 3 行版本号、依赖未动；CLI `--version`=0.69.0；notes 状态待核验/无表格/标题 `# v0.69.0`；用户正文含流程变化、无新 CLI/配置/依赖、无浏览器降级标未核、QA 卡 v23、后置项，且 prep 核对 ✅ 无内部痕迹；`workbench release prep T756` rc=0（版本一致/PR 含文档同步+Closes #629）；文档同步清单 vs 实际抽核无缺口。
- **AC3**：PASS（准备态）—— `git merge-base HEAD main` = main `c13d440`；工作区干净；`git tag --list v0.69.0` 空；PR 正文含「文档同步」节 + `Closes #629`。发布后 npm latest/integrity 核验与回填属发布后动作，本轮未执行（见未覆盖项）。
- **AC4**：PASS —— 全量 `test:t4:full` rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 全白名单）+ `check` rc=0（roles=7 · files=145）+ `check:agents` rc=0 + 文档站 build/check:links rc=0 + user-view-check rc=0（42 文件）；files=145 / functions=384 守恒；case61/98/74/06 全 PASS。
- **AC5**：PASS（可核部分）—— notes 与标题 v0.69.0 已核、`Closes #629` 在 PR 正文；Release 同源/tag 指向 main 合并提交/Issue 自动关闭/归档行（含空闲快照）/任务会话 close 均属发布后动作，本轮未核（PM 归口；归档行 prep 显示待 PM 合前提交）。
- **AC6**：PASS —— product.md 描述与仓内实现/文档抽核一致（模型推荐页默认组合=推荐组合+理由、视觉验收新口径/降级/后置项、FAQ/术语/skills、旧路径当前 `.nao-fleet/` 口径+legacy、QA 卡 v23 updated 2027-01-01）；未发布不写已发布（仍写 0.68.0 待回填）。

## ④ 未覆盖项与理由

- 发布后 npm 核验（latest=0.69.0 / integrity / tarball 字节）与 product.md/notes 回填：用户尚未执行 `npm publish`，归发布后 PM 核验回填。
- tag `v0.69.0`、GitHub Release 创建与同源核对、Issue #629 自动关闭、task-archive 归档行（PM 合前提交）、任务会话 close：均属发布/合并后动作，本轮按派单不执行、不核；`workbench release prep T756` 已提示 task-archive 缺归档行与 qa-verify 门禁待本报告落盘后复跑。
- 视觉/UI：不适用（本任务无 UI 呈现变更）。
- 未跑第二份全量：派单红线只跑一次不并行，已满足。

## 结论（放行 / 不放行）

**放行**。发布准备 v0.69.0 的 AC1–AC4、AC6 及 AC3/AC5 可核部分全部 PASS；发布前全量 `npm run test:t4:full` 87 例全 PASS（FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单）且目标门禁全 rc=0。已知残留均归发布后 PM：用户本地 `npm publish` 后核验回填（latest/integrity/tarball）、tag/Release 同源、归档行合前提交与任务会话 close。
