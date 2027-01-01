# QA 独立验收报告 · T755（同步 QA 角色卡视觉验收旧禁令措辞）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T755-qa-card-visual-acceptance/kickoff.md`（AC1–AC3）· T753 已落地口径（`design-loop.md` / `uiux-design.md` / `visual-evidence.md.example` / `checklists/qa.md`）
- 被测：分支 `chore/627-t755-qa-card` · 提交 `b1392a3`（交付 `b1392a3`；本报告同分支追加提交）
- 派单范围：独立静态验收 T755 AC1–AC3（QA 卡旧视觉验收禁令措辞同步 + version bump + tests 断言/变异 + product 卡版本事实）；只跑 `check` / `check:agents` / `--case 61` / `06` / `98` / `42`，**不跑全量**，不改 qa 卡/测试/product/其它文件（除新增本报告），不广播/不合并/不发布。
- 派单作用域与变异：作用域 = `git diff main...HEAD` 6 文件（`test-engineer.md` 2 行 + frontmatter 2 行、`61-rule-carriers.sh` +54 行、`product.md` 2 行、task-idx/kickoff/workflow）+ qa 卡全文/旧禁令 grep + product 行数/章节/表格计数；变异 = T755 case 内 A（恢复旧禁令）/ B（version 22）/ C（product qa22）3 组必红并还原复绿，既证真仓也证夹具基线。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=na · regression-test=0

> chore 任务：docs-build=na（未改文档站）；repro=na（无复现脚本）；regression-test=0（定向用例 case 61/06/98/42 全 PASS；验收轮不跑全量，归口发版前）。

## 测试计划

- 测什么：AC1 qa 卡 24/66 两处旧禁令改写为新口径（截图证据/无头截图鼓励、diff 仅 baseline/参考、硬阻断/rubric/截图矩阵/独立评审核对、BR4 降级「未验证实际视觉/未核」不得假通过、用户验收清单仍须产出可异步抽检、指向 test-design/design-loop/uiux-design）、旧禁令串清零、version 23/updated 2027-01-01/86 行 ≤100、无其它删改且其它卡未动；AC2 case61 期望表 v23/updated 与 T755 断言、变异 A/B/C 必红+还原、T745–T754 断言仍有效、product 113 行/10 章/无表格/qa23 updated 2027-01-01/已发布 0.68.0/变更记录 1 行、check/check:agents/case 61/06/98/42、files=145/functions=384/例数 87；AC3 范围仅允许文件、不广播/不合并/不发布。
- 不测什么：全量 `npm test` / `test:t4:full`（不跑，归口发版前）；未改的文档站/机制/代码/脚本/模板/检查表/其它角色卡（范围外，靠 range diff 核对）；视觉呈现（非 UI 呈现交付）。
- 风险评估：最高风险为「旧禁令措辞残留/改错语义」与「其他角色卡或 product 事实被误改」；已以 qa 卡全文 + 旧禁令 grep 0 + product 结构计数 + range diff 6 文件 + case61 变异 A/B/C 实跑覆盖。

## 视觉证据

- 不适用：本任务只改角色卡文案、静态测试与 product 事实，不新增/改 UI 呈现，不改文档站，不产出 `design.md` / `visual/` 截图，无用户验收清单交付。

## 分层对齐

- 单元：case61 T755 静态断言 `t755_scan`（qa 卡标记 16 项 + 旧禁令 4 项 + 版本/updated/行数 + product 标记/无 qa22/行数/章节/表格）；T755 变异 A/B/C。
- 集成：`check`（roles=7 · files=145）· `check:agents`（tsc）· case06 契约守护（files=145 / functions=384 三向守恒 / 卡文件缺失负控 / 别名 / manifest）· case98 product 同步 · case42 设计循环静态契约（qa 四项）。
- 端到端：`git diff main...HEAD --stat` + `git show --stat b1392a3` 范围核对；product 全文行/章/表格计数。
- 夹具：case61 `$LAB/t755-mut` 整副本（cp `.agents` + product.md），退出由 run.sh 清理 `/tmp/nao-t4.*`；未污染真仓。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：成功＝真仓 `t755_scan` 空 + case61 PASS=227 FAIL=0；失败有输出＝变异 A 命中 `禁旧禁令(不做浏览器自动化)`、B 命中 `缺标记(version: 23)`、C 命中 `缺标记(card version pm58 / arch19 / qa23)`（均含具体违规串，PASS）；失败无输出＝还原后 `t755_scan` 为空复绿（3 组均 PASS）；无凭据＝不适用（纯本地静态断言无凭据路径）；超时＝不适用（无网络/超时路径）。

## 数据通道

- 被测实现为 Markdown 角色卡/product 文本 + shell 测试；case61 `t755_scan <根>` 根路径经**参数**传入，读文件经 `grep` / `wc` / `sed` 子进程、违规清单经 **stdout 返回值**回传；`T755_MUT` 夹具经 `cp` / `printf >>` / `sed -i` 落 `/tmp` 文件，再由 `t755_scan` 读取。
- 无跨子 shell 全局变量传值；`$(t755_scan "$T4_ROOT")` / `$(t755_scan "$T755_MUT")` 子 shell 场景已在 case61 实跑 PASS。

## ① 跑了什么命令（逐字）

```bash
git status --short && git log --oneline -3
git diff main...HEAD --stat
git show --stat --oneline b1392a3
git diff main...HEAD -- .agents/prompts/test-engineer.md .nao-fleet/product.md tests/t4/cases/61-rule-carriers.sh
cat .agents/prompts/test-engineer.md
wc -l .agents/prompts/test-engineer.md .nao-fleet/product.md
grep -rnE "不做浏览器自动化|不做无头浏览器|不做无头|截图对比" .agents/prompts/test-engineer.md
grep -c '^## ' .nao-fleet/product.md && grep -c '^|' .nao-fleet/product.md
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --list | tail -n +2 | wc -l
for c in 61 06 98 42; do bash tests/t4/run.sh --case "$c"; done
```

## ② 实测数字

- 环境：HEAD `b1392a3`；跑门禁用例时工作区静默（`git status --porcelain` 0 行）；之后仅新增本报告并提交。
- `bash .agents/scripts/nao-fleet.sh check`：rc=0 → `check: OK · roles=7 · files=145`。
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无输出）。
- `bash tests/t4/run.sh --case 61`：rc=0 → `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`，PASS=227 · FAIL=0；含 T755 真仓/夹具基线/变异 A/B/C 及 3 组还原、T745–T754 既有断言/变异全 PASS。
- `bash tests/t4/run.sh --case 06`：rc=0 → `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）`，PASS=401 · FAIL=0；其中 files=145、functions=384 三向守恒均 PASS。
- `bash tests/t4/run.sh --case 98`：rc=0 → `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）`，PASS=169 · FAIL=0。
- `bash tests/t4/run.sh --case 42`：rc=0 → `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）`，PASS=45 · FAIL=0。
- 例数：`--list` 共 87 例（不变）；缓存目录 `/tmp/nao-t4.*` 每例已清理。
- `git diff main...HEAD --stat`：6 文件 / +79 −8 —— `.agents/prompts/test-engineer.md`(+4−4)、`.nao-fleet/product.md`(+2−1)、`tests/t4/cases/61-rule-carriers.sh`(+54−1)、`.nao-fleet/task-idx.md`(+5−1)、`T755/kickoff.md`(+15)、`T755/workflow.txt`(+1)；`git show --stat b1392a3`：3 文件（test-engineer.md / product.md / 61-rule-carriers.sh）。未触及其它角色卡／技能／模板／检查表／文档站／scripts/bin/roles/workflows/package/版本/历史/发布说明。
- qa 卡：86 行（≤100）；`version: 23`、`updated: 2027-01-01`；旧禁令 grep 4 串 0 命中（rc=1）；仅第 24/66 行正文 + frontmatter version/updated 改动。
- product.md：113 行（≤120）、10 章、0 表格、qa23 / qa 2027-01-01 / 已发布 0.68.0 / 变更记录追加 1 行（确认人 用户确认（2027-01-01））；无 qa22 残留。

## 缺陷（闭环）

- 无。

## ③ 逐 AC 结论

- **AC1**：PASS —— `.agents/prompts/test-engineer.md` 86 行 v23 updated 2027-01-01（diff 仅 frontmatter 2 行 + 正文 2 行）；第 24 行旧「不做浏览器自动化」改为新口径：允许/鼓励 Playwright / `webapp-testing` / 项目已有工具无头截图作自检与独立视觉评审证据（截图矩阵与证据落任务目录 `visual/`）、像素/token diff 仅 baseline/参考不作审美唯一裁判、按硬阻断/质量维度/截图矩阵/独立视觉评审核对、指向 `design-loop.md` §六与 `uiux-design.md`、无浏览器/无看图按 BR4 降级「未验证实际视觉/未核」不得假通过、仍须产出用户验收清单可异步抽检、指向 `test-design.md`「视觉/UI 呈现验证」；第 66 行红线改为缺截图证据/截图矩阵/未做硬阻断与独立评审核对/无浏览器假称通过，保留用户验收清单红线；旧禁令 grep 0 命中；其余内容未删改，其它角色卡未改（range diff 仅此卡）。
- **AC2**：PASS —— case61 期望表 `test-engineer.md|qa|23|2027-01-01`（L436）；新增 T755 断言 `t755_scan`（旧禁令清零 4 串 + 新标记 16 项 + version/updated/行数 + product 标记/无 qa22/行数/章节/无表格）+ 变异 A（恢复旧禁令）必红、B（version 22）必红、C（product qa22）必红并还原复绿（实跑全 PASS，含既有 T745–T754 断言/变异）；product.md 113 行/10 章/无表格/qa23 updated 2027-01-01/已发布 0.68.0/变更记录 1 行；case98 无需改动且 PASS；`check` rc=0（roles=7 files=145）、`check:agents` rc=0、case 61/06/98/42 全 PASS（227/401/169/45，FAIL=0）；files=145、functions=384、例数 87 不变。
- **AC3**：PASS —— `git diff main...HEAD` 6 文件全在允许集（qa 卡 + case61 + product.md + T755 任务文件/task-idx；未动 case98，符合「按实际」）；`b1392a3` 3 文件；未改其它卡/机制/代码/脚本/模板/检查表/文档站/README/docs/INSTALL/package/版本/历史/发布说明；未发布、未跑全量。**广播 `card qa v23` 归 PM 验收后执行（QA 未代广播，待 PM）**；归档行/空闲快照待 PM 合前提交。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：未跑，轻量静态验收轮不跑全量，归口批次收尾/发版前由 PM 安排。
- 未触及文件的回归（文档站/其它卡/机制脚本）：未单独跑，理由为 range diff 未改动，非本任务范围。
- 视觉呈现/用户验收清单：不适用（非 UI 呈现交付）。

## 结论（放行 / 不放行）

**放行**。AC1–AC3 全部 PASS，`check` / `check:agents` / case 61/06/98/42 全 rc=0 且精确数字与基线一致（files=145 / functions=384 / 例数 87），范围 6 文件合规，无缺陷、无未核项；已知残留仅「全量归口发版前」与「PM 验收后广播 `card qa v23`、合前提交归档行/快照」，均不阻塞本任务验收。不广播、不合并、不发布，待 PM 后续处理。

## 三身份与补充

- **可否**：可以放行（QA 卡措辞与 T753 新口径一致，测试断言/变异有效，product 事实同步，门禁全绿）。
- **范围外**：广播 `card qa v23`、合并、发布、全量测试、归档行/空闲快照（归 PM/发版前）。
- **发现**：qa 卡第 24/66 两处与 T753 `design-loop.md` §六 / `uiux-design.md` / `test-design.md` 指向一致，无旧禁令残留；T755 变异 A/B/C 均能咬住真实回退（旧禁令/版本未 bump/product 回退）；product 结构与版本事实无漂移。
