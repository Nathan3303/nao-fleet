# QA 独立验收报告 · T753（v1 设计验收闭环：规程 / 模板 / 检查表 / 静态断言）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T753-uiux-acceptance-v1/prd.md` §五/§七（AC1–AC5）· `kickoff.md` · `.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md`
- 被测：分支 `feat/623-t753-uiux-acceptance-v1` · 提交 `3ec138b`（交付 `3ec138b`；本报告同分支追加提交）
- 派单范围：独立验收 T753 AC1–AC5（D8 v1 规程/模板/检查表/静态断言），只跑目标门禁与指定用例，不跑全量；不合并/不发布。
- 派单作用域与变异：case 61 `T753_SPECS` 12 文件 token 断言 + 4 文件旧禁令清零 + `design-loop.md` 行数预算 + D8 不得回 open；变异 6 组（A 恢复禁令 / B 删模板 / C 删≤3 轮 / D 删 rubric 硬阻断 / E 删 PM 门 / F D8 回 open）必红并还原复绿；实跑 case 61 PASS。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=na · regression-test=0

> docs-build=na：本任务不改 docs 内容（T754 后接）；repro=na：feat 任务无复现脚本门禁；regression-test=0：定向回归 case 06/61/98/42/74 全 PASS（不跑全量）。

## 测试计划

- 测什么：AC1 规程口径翻转与保留项（test-design / qa / design-loop / uiux-design）；AC2 四检查表职责与 `qa-verify.md.example` 视觉证据块；AC3 visual-evidence 模板 / README 索引 / D8 decided / task-idx / acceptance D8；AC4 case 61 静态断言与 6 组变异、case 06 gold files=145、case 98 product 版本同步、例数/functions 守恒；AC5 diff 范围与红线核对。
- 不测什么：全量 `npm test` / `test:t4:full`（验收轮不跑全量，攒批/发版前跑）；docs build/links（未改 docs）；UI 呈现截图（本任务为机制文本/测试改造，非 UI 交付）。
- 风险评估：最高风险为「旧禁令换写法残留」或「断言空转/口径漂移」；已以全 skills/checklists/templates 文本 grep + 变异 A–F 必红自证覆盖。

## 视觉证据

- 不适用：本任务不改 UI 呈现（仅规程/模板/检查表/静态断言），不产出 `design.md` / `visual/` 截图；视觉验收闭环本身为交付内容，已由 AC1–AC3 文本断言与 case 61 静态断言核对。

## 分层对齐

- 单元：静态 token 断言（case 61 `T753_SPECS` + `t753_scan`）。
- 集成：真仓 `check` / `acceptance D8` / case 06 契约守护 / case 98 product 同步。
- 端到端：`workbench acceptance D8` 汇总（notes/research ✅、三门 ✅、缺产物 0）。
- 夹具：case 61 `T753_MUT` 整副本变异 + 还原 6 组；只读真仓，改动仅落 `/tmp` 缓存夹具，退出已清理。
- 各态断言：成功＝真仓扫描空 + 整副本基线绿（PASS）；失败有输出＝变异 A–F 逐项输出点名违规（PASS）；失败无输出＝还原后 scan 为空（PASS）；无凭据＝不适用（纯本地静态断言无凭据路径）；超时＝不适用（无网络/超时路径）。

## 数据通道

- 被测实现为文件文本承载的规程/检查表/模板/测试脚本；case 61 `t753_scan <root>` 根路径经**参数**传入，读文件经 `grep` 子进程、结果经 **stdout 返回值**回传；变异夹具经 `cp` / `sed` / `grep -v` 落 **文件** 到 `$LAB/t753-mut`，再由 `t753_scan` 读取。
- 无跨子 shell 全局变量传值（`T753_SPECS` 为只读常量数组）；`$(t753_scan "$T4_ROOT")` / `$(t753_scan "$T753_MUT")` 子 shell 场景已在 case 61 实跑并 PASS（4 项 T753 真仓/基线/6 变异/6 还原）。

## ① 跑了什么命令（逐字）

```bash
git diff main...HEAD --stat
git diff main...HEAD -- .agents/skills/test-design.md .agents/checklists/qa.md .agents/skills/design-loop.md
git diff main...HEAD -- .agents/skills/uiux-design.md .agents/checklists/uiux-designer.md .agents/checklists/rd-fe.md .agents/checklists/pm.md .agents/templates/task/qa-verify.md.example
grep -rnE "不做浏览器自动化|不做无头|截图 diff|截图对比" .agents/skills .agents/checklists .agents/templates
wc -l .agents/skills/design-loop.md .agents/skills/uiux-design.md
bash .agents/scripts/nao-fleet.sh check
npm run -s check:agents
bash .agents/scripts/nao-fleet.sh workbench acceptance D8
bash tests/t4/run.sh --list | tail -n +2 | wc -l
find .agents -type f | wc -l
for c in 06 61 98 42 74; do bash tests/t4/run.sh --case "$c"; done
```

## ② 实测数字

- 环境：HEAD `3ec138b`；跑门禁时工作区静默（`git status --porcelain` 0 行）；之后仅新增本报告并提交。
- `check`：rc=0 → `check: OK · roles=7 · files=145`；`find .agents -type f | wc -l` → `145`（交叉一致）。
- `npm run -s check:agents`：rc=0（无输出）。
- `workbench acceptance D8`：rc=0 → notes.md ✅ / research.md ✅；gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅；缺产物 0 个。
- `case 06`：RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）。
- `case 61`：RESULT: PASS · PASS=219 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0；含 T753 真仓 / 夹具基线 / 6 变异（A 恢复禁令、B 删模板、C 删≤3 轮、D 删 rubric 硬阻断、E 删 PM 证据门、F D8 回 open）各必红 + 还原复绿，T747/T749 既有断言仍通过。
- `case 98`：RESULT: PASS · PASS=169 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0。
- `case 42`：RESULT: PASS · PASS=45 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0。
- `case 74`：RESULT: PASS · PASS=39 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0。
- 例数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → `87`（不变）；functions：`.agents/scripts/fleet/functions.txt` `# total: 384` 且 case 06 三向守恒 PASS（384 不变）。
- 交付 diff（`3ec138b` 前）：`18 files changed, 347 insertions(+), 22 deletions(-)`；本报告追加 1 文件 → 最终 19 文件。
- 旧禁令 grep（skills/checklists/templates）：0 命中。
- 行数：`design-loop.md` 109（≤120）；`uiux-design.md` 99（其中报告骨架要求 ≤80 行与 9 项保留，L11–L23）。
- 范围核对：`git diff --name-only main...HEAD | grep -E "prompts/|workflows.yaml|product.md|package.json|apps/document|\.agents/scripts"` → 0 命中。

## 缺陷（闭环）

- 无。
- 已知范围外观察（不判 FAIL）：`.agents/prompts/test-engineer.md:24,66` 仍留旧「不做浏览器自动化 / 截图对比」措辞；T753 红线不改角色卡，PM 另立小任务同步角色卡（v23 + 广播）收口，归口「PM 另单收口」。

## ③ 逐 AC 结论

- **AC1**：PASS —— `test-design.md:44-48` 改为允许无头截图证据 / diff 仅参考不作审美唯一裁判 / BR4 未核 / 用户清单并行；`qa.md:17-36` 同口径且无旧禁令；`design-loop.md:38-44` 保留 R1–R6 / S1–S5 / CP1–CP3 与 S4 截图自检循环「最多 3 轮」+ 矩阵（屏幕×状态×视口×主题）+ 超限列剩余差异不得写通过 + 无浏览器降级；`design-loop.md:63-83` S5 材料信封含截图矩阵/基线 + 盲评 + 无图未核 + rubric 硬阻断/质量维度/问题格式/PASS-REJECT；原四判据在 §六（L71–L76）；行数 109≤120。`uiux-design.md:89-99` compact design plan/防默认复核 + Design Baseline/design-preferences；9 项骨架与报告 ≤80 行保留（L11–L23）。
- **AC2**：PASS —— `checklists/uiux-designer.md:24-31` 基线/compact plan/视觉契约/外视/偏好与异步抽检；`rd-fe.md:61-68` 自检≤3 轮/矩阵/`visual/`/剩余差异/降级/tokens；`qa.md:28-36` 硬阻断/rubric/矩阵完整性/独立评审/无证据未核/用户清单；`pm.md:143-150` 证据门/缺证据打回/Critical·Major/冲突保守/第三方/异步抽检；`qa-verify.md.example:25-29` 单源视觉证据块（github-flow 未改，不双写）；skills/checklists/templates 旧禁令 0 命中。
- **AC3**：PASS —— `.agents/templates/task/visual-evidence.md.example` 存在且含截图矩阵/自检轮次与剩余差异/独立外视评审/QA 硬阻断/用户异步抽检/未核降级；`templates/README.md` 增索引；D8 `notes.md` 状态 decided、`promoted-to：T753–T754`、追加 2027-01-01 用户确认（T753+T754 立即做、T755/T756 后置、qwen3.8-flash 保持观察）；`task-idx.md` D8 行 decided + T753 行；`acceptance D8` rc=0、缺产物 0。
- **AC4**：PASS —— `tests/t4/cases/61-rule-carriers.sh` 新增 T753 静态断言（关键标记/禁令清零/四检查表/模板/D8 decided/行数/≤3 轮/矩阵/rubric/PM 门）+ 6 组变异 A–F 必红并还原，T745–T749 保留仍 PASS；case 61 实跑 PASS=219；`06-contract-guards.sh:930` CHECK_GOLD_LINE files=145；测试内 144 已同步（仅无关 262144/md5 命中）；case 06/98/42/74 PASS；例数 87 / functions 384 不变。
- **AC5**：PASS —— `git diff main...HEAD --stat` 18 文件全部在 PRD 允许清单（3 skills + 4 checklists + templates/README + visual-evidence + qa-verify + D8 notes + task-idx + tests 06/61/98 + T753 kickoff/prd/workflow）；未改角色卡（无 version bump）/运行时脚本/CLI/config/workflow/模型/文档站/product/package/版本/历史任务/旧讨论；未发布；无外部原文复制/新依赖。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：未跑；验收轮按规则不跑全量，留待批次收尾/发版前。
- docs build / check:links：未跑；本任务不改 docs 内容，T754 文档站后接（`docs-build=na`）。
- 角色卡旧禁令措辞（`prompts/test-engineer.md:24,66`）：范围外未改；PM 另单收口（v23 + 广播）。
- 视觉截图证据：不适用（本任务非 UI 呈现交付）。

## 结论（放行 / 不放行）

放行。AC1–AC5 全 PASS，目标门禁与定向用例精确数字全绿（check rc=0 files=145 · check:agents rc=0 · acceptance D8 rc=0 · case 06/61/98/42/74 PASS），无阻塞缺陷；已知残留仅「角色卡旧措辞同步」范围外观察项，归口 PM 另单收口；未跑全量/未发布，符合派单边界。
