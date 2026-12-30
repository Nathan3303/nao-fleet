# QA 独立验收报告 · T738（记录讨论 D6 · Pi 上下文压缩：原生 vs 插件）

- 状态：已定稿 · 更新：2026-12-30 · Owner：qa
- 指针：`.nao-fleet/tasks/T738-d6-pi-compaction/kickoff.md`（docs workflow，无 prd.md）
- 被测：分支 `feat/592-t738` · 提交 `9878c0d`
- 派单范围：独立验收 T738 交付（notes.md / research.md / task-idx.md D6 行 + `workbench acceptance D6` + 门禁精确数字 + PR #594 正文）；范围外：全量测试（归发版前）、归档行提交（归 PM 合前）、任何代码/脚本改动。
- 派单作用域与变异：断言作用域 = notes/research 要点逐条对 kickoff + 来源/局限 + 索引行 + acceptance D6 + 各门禁 rc；无代码改动。变异自证由门禁用例内建负控承担：`--case 06`（T594 负控、T572 演练等）与 `--case 62`（变异①–⑤）均命中。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：notes.md / research.md 模板字段齐全（编号 D6 / 状态 open / 关联 / 背景 / 候选 A–G 及权衡 / 倾向 B + C·D 试点 / 决策待拍 / 未决 5 项 / 下一步；research 结论摘要 / 来源 / 适配三栏 / 未检索到）；原生机制要点（reserveTokens=16384、keepRecentTokens=20000、modelOverrides、摘要格式、工具结果 2000 字符截断、`session_before_compact`、本机 settings 无 compaction 块、无独立摘要模型/recall）；插件分类与代表（原生调参、摘要模型路由、evidence-preserving proper-compact、确定性 pi-vcc/pi-compact、中途计时 pi-midrun-compact、重型/其它 pi-press/pi-lcm/pi-smart-compact）；榜单局限；「插件未安装/未实测、版本兼容需 smoke/源码核对」；来源链接/版本日期/本机 pi 1.12.0 docs 路径；未决 5 项；不编造/不夸大。
  - AC2：`task-idx.md` Discussions 段仅新增 D6 一行（D5 后，`open`）；Tasks/Epics/快照未动；`workbench acceptance D6` rc=0（notes/research ✅ · 缺产物 0 · 三 gate ✅）。
  - AC3：门禁精确数字（check / check:agents / 文档站 build+check:links / user-view-check / t4 06·62）；`git show --stat 9878c0d` 恰 3 文件 +96；PR #594 正文含「文档同步」节与 `Closes #592`；归档行待 PM 合前提交。
- 不测什么：全量测试 `npm test` / `test:t4:full`（按派单归发版前）；视觉/UI 呈现（不适用：纯文档）；插件实装/实测（讨论记录本身声明的局限）。
- 风险评估：文档类交付主要风险为内容失实/超出讨论口径或误改索引其它区；已逐条对 kickoff 静态核对并核对来源仓库/版本日期，另以 `git show` 限定交付变更面。

## 分层对齐

- 本项目为 docs workflow，无单元/集成/E2E 代码分层；验收以静态内容核对 + 机制门禁命令为准。
- 各态断言：
  - 成功态（AC1/AC2/AC3 全绿）：PASS。
  - 失败/缺失态由门禁负控覆盖：`--case 06` 与 `--case 62` 内建变异负控均 PASS（见上）。
  - 无凭据/超时：不适用（本地只读命令，无网络凭据）。

## 数据通道

- 文件静态核对（notes.md / research.md / task-idx.md / task-archive.md / git show / PR 正文）+ 各门禁命令 stdout 与 rc；无跨进程数据传递，无需子 shell 场景验证。

## ① 跑了什么命令（逐字）

```bash
git status --short
git log --oneline -3
git show --stat 9878c0d
git show 9878c0d -- .nao-fleet/task-idx.md
git show d3638c9 --stat
git show d3638c9 -- .nao-fleet/task-idx.md
git diff main --stat
gh pr view 594 --json number,title,state,isDraft,body,baseRefName,headRefName
bash .agents/scripts/nao-fleet.sh check
bash .agents/scripts/nao-fleet.sh workbench acceptance D6
npm run check:agents
node apps/user-view-check/check.mjs
npm --prefix apps/document run build
npm --prefix apps/document run check:links
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
# PI_DIR = 本机 pi 1.12.0 安装根（绝对家目录路径不入库，此处以变量代称）
grep -nE "reserveTokens|keepRecentTokens|2000|modelOverrides|session_before_compact" "$PI_DIR/docs/compaction.md" "$PI_DIR/docs/settings.md"
ls "$PI_DIR/examples/extensions/custom-compaction.ts"
for r in earendil-works/pi sharaf-nassar/proper-pi-extensions DavidEasden/pi-compact neruok/pi-compaction-model thgilciffart/pi-compaction a-canary/pi-compaction-rank; do gh repo view "$r" --json nameWithOwner,url -q '"\(.nameWithOwner) \(.url)"'; done
npm view proper-compact version time --json
npm view pi-compact version time --json
```

## ② 实测数字

- `check`：rc=0 · `check: OK · roles=7 · files=139`
- `workbench acceptance D6`：rc=0 · notes.md ✅ research.md ✅ · gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅ · 缺产物：0 个
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无报错）
- `node apps/user-view-check/check.mjs`：rc=0（扫描 40 个文件，未发现裸写机制路径）
- 文档站 `build`：rc=0（vitepress v1.6.4 · build complete in 9.77s）；`check:links`：rc=0（扫描 127 个文件 html 41 · 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件）
- `tests/t4/run.sh --case 06`：RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（static-contract 白名单命中 2）
- `tests/t4/run.sh --case 62`：RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `git show --stat 9878c0d`：3 files changed, 96 insertions(+)
  - `.nao-fleet/discussions/D6-pi-compaction/notes.md` +46
  - `.nao-fleet/discussions/D6-pi-compaction/research.md` +49
  - `.nao-fleet/task-idx.md` +1
- `task-idx.md` diff（9878c0d）：仅 Discussions 段 D5 后追加 `- D6 · Pi 上下文压缩：原生 vs 插件 · open · pm · — · discussions/D6-pi-compaction/`；Tasks/Epics/快照无改动。（分支上更早的立项提交 d3638c9 由 PM 添加 T738 Tasks 行与状态快照，属立项动作，不在交付提交内。）
- PR #594（OPEN, Draft, base=main, head=feat/592-t738）：正文含「## 文档同步」节与 `Closes #592`
- 来源核验：pi 1.12.0 文档确认 `reserveTokens=16384` / `keepRecentTokens=20000` / 触发条件 / 2000 字符截断 / `session_before_compact` / `modelOverrides` / 摘要格式（Goal、Constraints & Preferences、Progress、Key Decisions、Next Steps、Critical Context + 文件列表）；`custom-compaction.ts` 存在；本机 `~/.pi/agent/settings.json` 无 `compaction` 块；6 个 GitHub 仓库均存在；npm `proper-compact` 0.5.0（2026-12-29）、`pi-compact` 0.12.1（2026-12-26）与交付记录一致。

## 缺陷（闭环）

无。

## ③ 逐 AC 结论

- **AC1**：PASS —— notes.md 含 编号 D6 / 状态 open / 关联 / promoted-to — / 背景（1M 模型、默认 16k/20k、当前模型摘要、2k 截断、无 recall）/ 候选 A–G 及权衡 / 倾向 B 基线 + 按痛点试点 C/D、E 选择性参考、F 不推荐、避免多扩展叠加、审源码锁版本单会话试 / 决策待拍（open）/ 未决 5 项齐全 / 下一步；research.md 含 编号 D6 / 状态 open / 关联 / 结论摘要 / 来源（本机 pi 1.12.0 compaction.md·settings.md·custom-compaction.ts、上游仓库链接、当前 settings 无 compaction 块、插件链接与 npm 版本日期、`a-canary/pi-compaction-rank` 及其 pi 0.85.1 / node 25.1.0 / 本地 27B / LLM legs 未跑 / 质量未评分局限）/ 适配三栏（原生调参、摘要模型路由、proper-compact、确定性无 LLM、中途计时、不适用/不采纳）/ 未检索到（未安装与未实测、质量未评分、版本与 pi 1.12.0 兼容需 smoke/源码核对、未做真实 LLM 对照）；要点逐条对 kickoff 一致，无编造/夸大。
- **AC2**：PASS —— `task-idx.md` 交付提交仅 +1 行（D6 行位于 D5 后，状态 open，格式对齐）；Tasks/Epics/快照未动；`workbench acceptance D6` rc=0（notes.md ✅ research.md ✅ · 缺产物 0 · 三 gate ✅）。
- **AC3**：PASS —— 门禁全绿并附精确数字（check rc=0 roles=7 files=139 · check:agents rc=0 · docs build/check:links rc=0 127 文件/327 属性 · user-view-check rc=0 40 文件 · case 06 PASS 401/0/0/0/2 · case 62 PASS 196/0/0/0/0）；`git show --stat 9878c0d` 与交付一致（3 文件 +96）；PR #594 正文含「文档同步」节与 `Closes #592`；`task-archive.md` 尚无 T738 行，归档行待 PM 合前提交（符合派单口径）。

## ④ 未覆盖项与理由

- 全量测试（`npm test` / `test:t4:full`）：按派单归发版前执行，本轮未跑。
- 归档行提交：归 PM 合前处理，本轮未核其已提交。
- 视觉/UI 呈现：不适用（纯文档交付）。
- 插件实装/实测与摘要质量基准：讨论记录明确记为未检索到/局限，不属本轮验收范围。

## 结论（放行 / 不放行）

放行。AC1–AC3 全部 PASS，check / docs-build / check:agents / user-view-check / 目标用例 06·62 / acceptance D6 全绿且精确数字已亲跑核实；已知残留仅 PM 合前归档行与发版前全量测试（各有明确归口）。
