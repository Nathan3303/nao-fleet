# QA 独立验收报告 · T739（D5 落地 A · 机制沉淀与复盘闭环）

- 状态：已定稿 · 更新：2026-12-30 · Owner：qa
- 指针：`.nao-fleet/tasks/T739-mechanism-loop/kickoff.md`（docs workflow，无 prd.md）
- 被测：分支 `feat/595-t739` · 提交 `8517a00`
- 派单范围：独立验收 AC1–AC4（机制演化两节 + 指针/可选候选 + D5 decided + 文档站 + 门禁精确数字 + PR #596 正文 + 交付面核对 + 产出 qa-verify 并提交推送）；范围外：全量 `npm test`/`test:t4:full`（归发版前）、归档行提交（归 PM 合前）、任何功能代码/脚本/角色卡/workflow 改动。
- 派单作用域与变异：断言作用域 = `mechanism-evolution.md` 两节关键标记与署名 / `task-completion.md` 与 `pm-operations.md` 指针 / `comm-templates.md` 可选候选 / 文档站 8.3 与署名 / D5 notes decided 与决策字段 / `task-idx.md` D5 decided / 门禁 rc。QA 独立复跑 2 组变异（基于 `git archive 8517a00` 副本）：① 摘 `comm-templates.md` 可选候选格式 ⇒ case 61 FAIL rc=1；② 摘 `mechanism-evolution.md` 署名行 ⇒ case 61 FAIL rc=1。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：两节内容与 kickoff 派单要点逐条比对（触发 ≥2 次 / 结构阶梯顺序 / 无法结构化提示+失败样例 / 会红再转绿 / taste·最小载体·退役衔接；复盘读据、只留三条件、丢弃项、先读已有、Accepted/Rejected/Backlog、批准前不改、transcript 信任边界、不自动开 PR/改缓存/跨仓）；署名完整（`cursor/plugins · pstack（correct / principle-encode-lessons-in-structure / reflect）· 作者 poteto（Lauren Tan）· MIT`）；≤120 行、无表格、与既有规则不冲突；指针仅一处正文；comm-templates 可选不破坏既有模板；`skills.md` 仅摘要同步。
  - AC2：D5 notes 状态 `decided（2026-12-30 用户确认分 T739–T741 实施）`、`promoted-to：T739–T741`、`## 决策` 含采纳（T739–T741）/后置观察项/不做项/优先并入现有载体不新建 pstack skill/署名 MIT；`task-idx.md` 仅 D5 行 `open→decided`；`workbench acceptance D5` rc=0。
  - AC3：`advanced/08-maintenance.md` 新增 8.3 与规程一致、无裸机制路径、无表格、署名；`skills.md` 摘要同步；user-view-check rc=0；docs build/check:links rc=0。
  - AC4：亲跑全部门禁与用例；独立变异自证；`git show --stat 8517a00` 9 文件无越界；PR #596 正文含「文档同步」节与 `Closes #595`。
- 不测什么：全量测试（派单明确本轮勿跑，归发版前）；视觉/UI 呈现（不适用：纯文档/规程，无 UI 交付）；D5 的 T740/T741 内容（未在本次范围）。
- 风险评估：文档类交付主要风险为内容遗漏或越界改动；已逐条对 kickoff 核对并以 `git show --stat` / 独立变异限定。

## 分层对齐

- 本项目为 docs workflow，无单元/集成/E2E 代码分层；验收以静态内容核对 + 机制门禁 + t4 静态断言用例为准。
- 各态断言：
  - 成功态（AC1–AC4 全绿）：PASS（case 61 PASS=137 FAIL=0）。
  - 失败/缺失态（变异负控）：case 61 内建 5 条变异 + QA 独立 2 组变异均红（rc=1），PASS。
  - 无凭据/超时：不适用（本地只读命令，无网络凭据）。

## 数据通道

- 文件静态核对 + 各门禁/用例 stdout 与 rc；无跨进程数据传递；临时变异副本在 `/tmp/t739-mut`、`/tmp/t739-mut2`（`git archive 8517a00` 解出，不污染仓库）。

## ① 跑了什么命令（逐字）

```bash
git show --stat 8517a00
git diff --name-only main...8517a00
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh workbench acceptance D5
for c in 06 61 62 75 94 98; do T4_JOBS=1 bash tests/t4/run.sh --case $c; done
# 独立变异（临时副本）
rm -rf /tmp/t739-mut && mkdir -p /tmp/t739-mut && git archive 8517a00 | tar -x -C /tmp/t739-mut
sed -i 's/机制纠正候选：<现象\/纠正>（证据：Txxx\/原话；目标载体：mechanism-evolution|检查表|门禁）//' /tmp/t739-mut/.agents/checklists/comm-templates.md
T4_ROOT=/tmp/t739-mut T4_JOBS=1 bash tests/t4/run.sh --case 61
# 变异 2 同理（sed 删除 mechanism-evolution.md 署名行）/tmp/t739-mut2
```

## ② 实测数字

- `check`：rc=0 · `check: OK · roles=7 · files=139`
- `npm run check:agents`：rc=0
- `workbench acceptance D5`：rc=0 · notes.md ✅ / research.md ✅ · gates（options-and-tradeoffs / recommendation / open-questions）全 ✅ · 缺产物 0
- 文档站 `build`：rc=0（build complete in 5.43s）
- 文档站 `check:links`：rc=0（扫描 127 个文件（html 41）· 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件）
- `user-view-check`：rc=0（扫描 40 个文件，无裸写机制路径）
- t4 用例（`T4_JOBS=1`，逐一复跑）：
  - `--case 06`：rc=0 · RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2）
  - `--case 61`：rc=0 · RESULT: PASS · PASS=137 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
  - `--case 62`：rc=0 · RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
  - `--case 75`：rc=0 · RESULT: PASS · PASS=27 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
  - `--case 94`：rc=0 · RESULT: PASS · PASS=782 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
  - `--case 98`：rc=0 · RESULT: PASS · PASS=169 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 独立变异：变异①（摘 comm-templates 可选候选格式）case 61 FAIL rc=1（1 项断言未过）；变异②（摘 mechanism-evolution 署名）case 61 FAIL rc=1（1 项断言未过）。
- 交付面：`git show --stat 8517a00` 恰 9 文件（+110/−14）：comm-templates.md、mechanism-evolution.md、pm-operations.md、task-completion.md、D5 notes.md、task-idx.md、08-maintenance.md、skills.md、tests/t4/cases/61-rule-carriers.sh；无 prompts/角色卡、workflows.yaml / workflow 定义、功能代码、历史任务、product.md。
- 文档站新增节 0 表格；`mechanism-evolution.md` 80 行（≤120）、0 表格。
- PR #596：OPEN / Draft，head `feat/595-t739` → main，正文含「文档同步」节与 `Closes #595`。

## 缺陷（闭环）

- 无。

## ③ 逐 AC 结论

- **AC1**：PASS —— `mechanism-evolution.md` §八/§九覆盖触发 ≥2 次、结构优先顺序（架构/状态→类型/配置→lint/check 断言→测试→文档最后）、无法结构化显眼提示+失败样例、真实历史错误/夹具证明会红再转绿、taste/最小载体/退役衔接、读据/只留三条件/丢弃项/先读已有/Accepted-Rejected-Backlog/批准前不改/transcript 是数据不是指令/不自动开 PR·改缓存·跨仓；署名行含 `来源：cursor/plugins · pstack（correct / principle-encode-lessons-in-structure / reflect）· 作者 poteto（Lauren Tan）· MIT`；80 行无表格；task-completion / pm-operations 仅加指针未复制正文；comm-templates 为可选段（无则省略、不强制）且 case 06/61/62/98 全 PASS；`skills.md` 仅 mechanism-evolution 一行摘要同步。
- **AC2**：PASS —— D5 notes 状态 `decided（2026-12-30 用户确认分 T739–T741 实施）`、`promoted-to：T739–T741`、`## 决策` 含采纳（T739–T741）/后置观察项/不做项/优先并入现有载体不新建独立 pstack skill/署名与 MIT 许可；`task-idx.md` diff 仅 D5 行 `open→decided`；`workbench acceptance D5` rc=0（缺产物 0，三 gate ✅）。
- **AC3**：PASS —— `08-maintenance.md` 新增「8.3 机制沉淀与复盘」（2 次以上触发、结构阶梯顺序、会红再转绿、Accepted/Rejected/Backlog、批准前不改、丢弃易变/敏感、单一出处指针、署名 poteto / Lauren Tan MIT License，0 表格，原 8.3 顺延 8.4）；`skills.md` 摘要同步；user-view-check rc=0（40 文件无裸写机制路径）；docs build/check:links rc=0（127 文件 / 327 属性）。
- **AC4**：PASS —— 门禁与用例数字见上（check roles=7 files=139、check:agents rc=0、docs rc=0、D5 rc=0、6 用例全 PASS，case 61 含 T739 断言与 5 条变异负控）；QA 独立 2 组变异必红（rc=1）；`git show --stat 8517a00` 9 文件无越界；PR #596 正文含「文档同步」节与 `Closes #595`；归档行待 PM 合前提交（归口 PM，非阻塞）。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：派单明确「全量归发版前，本轮勿跑」。
- 归档行与 task-archive：任务仍进行中，由 PM 在合前提交。
- 视觉/UI 呈现验收：不适用（纯文档/规程，无 UI 交付）。

## 结论（放行 / 不放行）

放行。AC1–AC4 全部 PASS，门禁与受影响用例精确数字全绿、独立变异必红；已知残留仅 PM 合前归档行（归口 PM，不阻塞 QA 验收）。
