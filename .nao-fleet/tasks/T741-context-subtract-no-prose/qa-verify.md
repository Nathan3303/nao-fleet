# QA 独立验收报告 · T741（D5 落地 C：上下文纪律、减法与 no-prose 轻量审计）

- 状态：已定稿 · 更新：2026-12-30 · Owner：qa
- 指针：`.nao-fleet/tasks/T741-context-subtract-no-prose/kickoff.md`（docs 类型，无 prd.md）
- 被测：分支 `feat/599-t741` · 提交 `a2cc1479599cf81d2c08eedcc031eadbc64ec52b`
- 派单范围：独立验收 AC1–AC4（公共口径 / 规程 / 文档站 / 只读统计报告 / 断言与门禁）；本轮不做全仓清理、不发布、不跑全量。
- 派单作用域与变异：断言作用域 = 公共口径/规程/文档站/只读报告关键标记 + 署名 + 统计数字 + 用例/门禁；用例 61 的 6 组变异（A–F）全红并逐组还原复绿，QA 另独立抽查 1 组（engineering-defaults 署名删除 ⇒ 必红）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：AC1 上下文预算节与 role-kernel 短指针/署名；AC2 engineering-defaults 两节、mechanism-evolution §十、no-prose-audit.md 数字复算与只读边界、`.agents/**` 仅 4 载体变更；AC3 文档站 §8.4/§8.5 顺延与用户视角门禁；AC4 全范围门禁 + 用例 06/61/62/75/94/98 + 用例 61 新增断言与变异 + PR #600 正文。
- 不测什么：全量 `npm test` / `test:t4:full`（按派单「全量归发版前，本轮勿跑」）；全仓 no-prose 清理（本轮明文不做）；无 UI 呈现项。
- 风险评估：低。变更均为纯文档/规程/断言/只读报告，无脚本/CLI/功能代码改动；主要风险为统计口径漂移或漏改载体，已通过独立复算与 `git diff-tree` 核对覆盖。

## 分层对齐

- 静态断言：`tests/t4/cases/61-rule-carriers.sh` 增 T741 段 20 条断言（关键标记 + 署名 + 无表格 + 报告落任务目录且不进 `.agents` + 6 组变异/还原）。
- 契约/机制：`check`（roles=7 files=139）、`check:agents`、`functions.txt` 非注释行 384 守恒。
- 文档门禁：docs `build`、`check:links`、`user-view-check`。
- 各态断言：静态断言 + 受影响用例 + 门禁 rc 均 PASS，无 FAIL/SKIP 中止（06 的 NOTE=2 为既有白名单）。

## 数据通道

- 文件静态核对（diff / grep / find / wc）+ 命令 stdout 与 rc；无跨进程数据传递。

## ① 跑了什么命令（逐字）

```bash
git show --stat --oneline a2cc147
git diff-tree --no-commit-id --name-only -r a2cc147 | sort
find .agents -type f | wc -l
find .agents -type f -printf '%s\n' | awk '{s+=$1} END {print s}'
for d in common skills checklists templates prompts extensions scripts; do n=$(find ".agents/$d" -type f | wc -l); b=$(find ".agents/$d" -type f -printf '%s\n' | awk '{s+=$1} END {print s+0}'); echo "$d files=$n bytes=$b"; done
find .agents -maxdepth 1 -type f | wc -l
find .agents -maxdepth 1 -type f -printf '%s\n' | awk '{s+=$1} END {print s}'
for d in common skills checklists templates prompts; do n=$(find ".agents/$d" -type f \( -name '*.md' -o -name '*.example' \) | wc -l); b=$(find ".agents/$d" -type f \( -name '*.md' -o -name '*.example' \) -printf '%s\n' | awk '{s+=$1} END {print s+0}'); echo "$d text_files=$n text_bytes=$b"; done
find .agents -type f \( -name '*.md' -o -name '*.example' -o -name '*.txt' -o -name '*.yaml' \) | wc -l
find .agents/skills -name 'LICENSE.txt' -printf '%s\n' | awk '{s+=$1} END {print s}'
grep -vE '^\s*(#|$)' .agents/scripts/fleet/functions.txt | wc -l
wc -l .agents/common/role-kernel.md
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm run docs:build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
for c in 06 61 62 75 94; do bash tests/t4/run.sh --case $c; done
bash tests/t4/run.sh --case 98
# QA 独立变异抽查（临时目录，不写工作区）
T=$(mktemp -d /tmp/qa-t741-mut.XXXX); cp .agents/common/engineering-defaults.md "$T/ed.md"; grep -vF -- '参考：pstack（cursor/plugins · skills/principle-subtract-before-you-add、principle-laziness-protocol）· 作者 poteto（Lauren Tan）· MIT' "$T/ed.md" > "$T/ed.mut"; rm -rf "$T"
gh pr view 600 --json number,title,state,isDraft,headRefName,baseRefName,body
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=139`
- `npm run check:agents`：rc=0
- 文档站 `docs:build`：rc=0；`check:links`：rc=0（扫描 127 个文件 html 41 · 校验 327 个资源属性 · 外链 0 · 图标 82 条 / 2 个唯一文件）
- `node apps/user-view-check/check.mjs`：rc=0（扫描 40 个文件 · 0 违规）
- `--case 06`：RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（既有白名单）
- `--case 61`：RESULT: PASS · PASS=166 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（含 T741 段 20 条断言、变异 A–F 6/6 必红且逐组还原复绿）
- `--case 62`：RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 75`：RESULT: PASS · PASS=27 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 94`：RESULT: PASS · PASS=782 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 98`：RESULT: PASS · PASS=169 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 机制计数：`files=139` 不变；`functions.txt` 非注释行 `384` 守恒；`role-kernel.md` 44 行（≤~50）
- 只读报告独立复算（与 `no-prose-audit.md` 逐项一致）：`.agents/**` 139 文件 / 1,389,288 字节；common 6/41,262、skills 49/347,566、checklists 9/86,099、templates 34/54,030、prompts 7/62,690、extensions 2/19,679、scripts 27/770,647、根目录 4/6,716；五主目录 `.md`+`.example` 94/527,742；含 txt/yaml 文本 106/611,172；LICENSE.txt 7/56,769；`functions.txt` 391 行 / 19,945 字节
- 变更面：提交 `a2cc147` 恰 7 文件；`.agents/**` 仅 4 个载体（output-format / role-kernel / engineering-defaults / mechanism-evolution），未触 prompts、scripts、CLI、workflow 定义、workflows.yaml、历史任务、产品基线
- 独立变异抽查：engineering-defaults 署名行删除后必红（基线命中、变异缺失）——通过
- PR #600：OPEN / Draft=true · head `feat/599-t741` → base `main` · 正文含「文档同步」节与 `Closes #599`

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `output-format.md` 新增「上下文预算（上下文窗口纪律）」：大输出/长文件/重复读取/大 fan-out 交子代理或摘要、主线程留结论/证据指针/必要片段、不塞原始大 payload、先定位行段、多阶段落盘、互链 comm-templates「worker 省 token 纪律」不双写；署名 `principle-guard-the-context-window` · poteto（Lauren Tan）· MIT。`role-kernel.md` 44 行、仅 1 条短指针对应细则，署名齐全。
- **AC2**：PASS —— `engineering-defaults.md` §三 先减后加/最小改动、§四 降低读者负载内容与署名（两项 pstack skill）齐；`mechanism-evolution.md` §十 no-prose 轻量法覆盖盘点/分类/机械强制/删除测试/先只读报告/全仓清理另立任务经用户批准/不得就地删改大段/不自动 PR·改缓存并署名；`no-prose-audit.md` 仅只读统计、命令可复跑、数字经 QA 独立复算逐项一致（139/1,389,288 等）、候选 9 项（5–10 内）均基于实际抽样附理由且明确本轮不清理；`.agents/**` 仅 4 载体改动。
- **AC3**：PASS —— `08-maintenance.md` 增 §8.4 用户视角说明（上下文预算/先减后加/降低读者负载/机制文本轻量审计），无裸机制路径/无表格/署名 poteto（Lauren Tan）· MIT；原 §8.4 顺延为 §8.5 无断链；`user-view-check` rc=0（40 文件）、docs `build`/`check:links` rc=0。
- **AC4**：PASS —— `check` rc=0（roles=7 files=139）· `check:agents` rc=0 · `--case 06/61/62/75/94/98` 全 PASS（精确数字见上）· case 61 含 T741 新增断言与 6 组变异负控，QA 独立抽查 1 组必红 · PR #600 正文含「文档同步」节与 `Closes #599` · files 139 不变 / functions 384 守恒。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按派单口径「全量归发版前，本轮勿跑」未执行，归发版前批次收尾。
- 全仓 no-prose 清理/删除测试：本轮范围明确仅只读统计，另立任务经用户批准后执行。
- 视觉/UI 验收：不适用（纯机制文本与文档站文字，无 UI 呈现项）。
- 已知残留：PR #600 仍为 Draft、归档行待 PM 合前提交（按流程归 PM/RD）。

## 结论（放行 / 不放行）

**放行**。AC1–AC4 全部 PASS，门禁与用例精确数字可复现，无缺陷；仅余全量测试归发版前与归档行归 PM 合前提交两项已知残留。
