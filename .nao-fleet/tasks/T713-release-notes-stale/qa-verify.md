# QA 独立验收 · T713 参考页措辞 + stale 扫发布说明待核验 + 快照刷新

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/542-t713-cleanup` · 提交 `edaed0f` · PR #543（Draft，OPEN）· 验收前工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T713-release-notes-stale/prd.md` §五/§七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 T713（参考页措辞 + `workbench stale` 发布说明待核验 + 快照核对）；全量 `npm test` / `test:t4:full` 归发版前，本轮不跑
- 测试计划（范围 / 风险 / 不测）：测参考页与 acceptance 实跑一致、stale 各态夹具与 `--all`、门禁与文档站 build/check:links/user-view-check；风险点：文案与实现偏差、stale 既有输出节/rc 回归、tag/状态判定误报、夹具污染真仓。不测：全量 `npm test`（发版前）、视觉/UI 呈现（纯文档文案，无视觉改造）、业务表造数回滚（临时夹具，无业务表）
- 分层对齐：shell/CLI 回归（cases 94 · 95 · 62 · 06）+ 文档站 build/check:links + user-view-check；无 DB/网络层
- 数据通道：文件静态核对 + 夹具/命令 stdout 输出 + rc；无跨进程数据传递

## 结论

**放行**：AC1–AC5 全部 PASS（AC3 归档态按派单由 PM 合前提交）；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --porcelain`；`git log --oneline -5`；`git show --stat edaed0f`；`git diff --name-only origin/main...HEAD`
- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `bash tests/t4/run.sh --case 94` / `--case 95` / `--case 62` / `--case 06`
- `npm --prefix apps/document run build`；`npm --prefix apps/document run check:links`；`node apps/user-view-check/check.mjs`
- `NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench acceptance T644` / `T713` / `D3`；`... workbench stale`
- `gh pr view 543 --json number,title,headRefName,headRefOid,baseRefName,isDraft,body`
- QA 独立临时夹具（`/tmp` 私有 git 仓，已清理）：stale 待核验+tag / 待核验无 tag / 已核验+tag / 行内状态 / 非 git / 无 tasks / `--all` 联动仓与非 git 仓；2 组变异副本（去 tag 判定 / 去状态判定）+ 还原复绿

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- 实测时点：HEAD `edaed0f` · `git status --porcelain` 空 · 本轮门禁串行执行
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `check:agents`：`exit=0`（tsc 零报错）
- `--case 94`：`exit=0 · PASS=369 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`（其中 T713 断言 29 条 PASS；含 2 组变异自证 + 复位）
- `--case 95`：`exit=0 · PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 62`：`exit=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 06`：`exit=0 · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 `06:static-contract`×2）
- 目标用例合计 4 例：`PASS=1090 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）
- 文档站 `build`：`exit=0`（`build complete in 3.87s`）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 校验 311 个资源属性 / 外链 0 处）
- `user-view-check`：`exit=0`（扫描 38 文件，未发现裸写机制路径）
- 独立夹具：stale 三态/行内状态/确定性/只读/非 git/无 tasks/`--all` 共 17 项断言 PASS · FAIL=0；变异 2 组 8 项 PASS（去 tag ⇒ T901 误报；去状态 ⇒ T902 误报；还原输出逐字一致）
- 只读自证：夹具运行前后 `git status` 不变；本仓 `stale` `exit=0` 且 `发布说明待核验` 0 行

## ③ 逐 AC 结论

- **AC1 PASS**：参考页 `apps/document/content/reference/workbench.md` 措辞与实跑一致 —— `acceptance T644`（未声明）输出固定 7 节后仍追加 `== workflow 契约 ==` 且标 `workflow：未声明（跳过契约核对）`（`exit=0`）；`acceptance T713`（声明 `feat`）输出 `类型：feat`、产物逐项状态/gates/缺产物（`exit=0`）；`acceptance D3` 按 `类型：iteration` 输出（`exit=0`）；示例/字段/退出码未改；stale 说明补发布说明待核验口径。
- **AC2 PASS**：独立临时夹具实测：待核验+tag `v9.9.9` → 候选修补项点名 `- T900 · 发布说明待核验（.nao-fleet/tasks/T900-pending-tag/release-notes-v9.9.9.md；tag v9.9.9 已存在）`，行内状态版本同样点名；待核验无 tag 不报；已核验+tag 不报；非 git 仓不崩且跳过；无 tasks 目录输出 `- 无残留`；`--all` 联动仓点名 T900/T903、无 tag/已核验不报、无 git 仓 `- 无残留` 不崩；既有 `== 本地巡检 ==` / `== 在线复核 ==` 两节与 `rc=0` 不变、无新输出节、不伪造 ✅/通过；本仓（v0.60.0 已核验+tag 存在）零 `发布说明待核验` 噪音；`--case 94` PASS（369/0）。
- **AC3 PASS**：`task-idx.md` 顶部「PM 接续快照」当前为 `当前阶段：进行中：T713（参考页措辞/stale 扫发布说明待核验/快照刷新）`，Tasks 行 `T713 … 进行中 · rd-infra · feat/542-t713-cleanup · tasks/T713-release-notes-stale/`；正文引用块不参与索引解析，`check` `exit=0` 无回归；归档行/空闲态按派单由 PM 合并前提交。
- **AC4 PASS**：`check` / `check:agents` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check` 全部 `exit=0`；`--all` 联动仓夹具发布说明待核验可点名、他仓无 git 不崩；未触发中止/降级。
- **AC5 PASS**：PR #543 正文含 `## 文档同步` 节与 `Closes #542`（`headRefOid=edaed0f…`，标题与分支匹配）；参考页改动仅措辞/说明，文档站 build/check:links 与 user-view-check 绿；归档行按派单待 PM 合前提交。

## ④ 未覆盖项与理由 · 放行 / 不放行

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PRD/派单归发版前，本轮不跑；已跑目标 4 例与全部门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（本轮仅参考页 Markdown 文案与 CLI 输出/只读巡检，无视觉或交互呈现改造）。
- 未覆盖：造数/探针类业务表回滚与孤儿扫描 —— 不适用（仅 `/tmp` 临时 git 夹具，无业务表写入；夹具目录已清理）。
- 残留风险：无阻塞残留；PR #543 待 PM 验收，归档行与空闲态快照待 PM 合并前提交。
- **放行 / 不放行**：**放行**（交 PM 验收；缺陷 0 条；已知残留仅上述流程待办）。
