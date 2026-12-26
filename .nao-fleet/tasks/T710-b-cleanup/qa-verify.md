# QA 独立验收 · T710 B 列表收尾（D3 research / product 现状能力 / workbench 文档 / task-idx 快照）

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/536-b-cleanup` · 提交 `950159b` · 验收前后工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T710-b-cleanup/kickoff.md`（AC1–AC5；docs 类型无 prd.md）· `.nao-fleet/tasks/T710-b-cleanup/workflow.txt`
- 派单范围：独立验收 T710；全量 `npm test` 归发版前，本轮不跑

## 结论

**放行**：AC1–AC5 全部 PASS；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无。

## ① 跑了什么命令（逐字）

- `git show --stat 950159b` / `git show 950159b -- <各变更文件>`（diff 静态核对）
- `wc -l .nao-fleet/product.md`；`grep -n '^## ' .nao-fleet/product.md`；`grep -nE '^\|' .nao-fleet/product.md`
- `git status --porcelain`（验收前后均空）
- `bash .agents/scripts/nao-fleet.sh workbench acceptance D3` → `exit=0`
- `bash .agents/scripts/nao-fleet.sh workbench acceptance T710`（落盘前/后）与 `... workbench acceptance T710 --json` → `exit=0`
- `bash .agents/scripts/nao-fleet.sh check` → `exit=0`
- `npm run check:agents` → `exit=0`
- `bash tests/t4/run.sh --case 06` → `exit=0`
- `bash tests/t4/run.sh --case 62` → `exit=0`
- `npm run docs:build`（即 `npm --prefix apps/document run build`）→ `exit=0`
- `npm --prefix apps/document run check:links` → `exit=0`
- `node apps/user-view-check/check.mjs` → `exit=0`
- `bash tests/t4/run.sh --list | tail -n +2 | wc -l` → `85`

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- `workbench acceptance D3`：`exit=0`；workflow 契约 `类型：iteration`、`notes.md ✅`、`research.md ✅`、`缺产物：0 个`；gates 3/3 ✅（`options-and-tradeoffs` / `recommendation` / `open-questions`）
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `check:agents`：`exit=0`（tsc 零报错）
- 注册用例数：85
- `--case 06`：`exit=0` · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2：`06:static-contract` ×2）
- `--case 62`：`exit=0` · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 目标用例子集合计：2 例 · PASS=595 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2
- `docs:build`：`exit=0`（`build complete in 3.89s`）· `check:links`：`exit=0`（扫描 118 文件 / html 38 · 校验 303 资源属性 · 外链 0 处）
- `user-view-check`：`exit=0`（扫描 37 个文件，未发现裸写机制路径）
- `acceptance T710 --json`（落盘前）：`exit=0`；合法单对象 JSON，`schema=1`；顶层键 `schema,task,workflow,workflow_type,artifacts,gates,gates_line,pr,branch,archive,qa,qa_line,qa_summary,acs,ac_lines,ac_draft,usage,usage_summary,draft`；`workflow` 键 `status,type,artifacts,gates,missing,line`；`workflow.artifacts[0]` 键 `name,status,present`；`workflow.gates[0]` 键 `name,status`；`pr` 键 `number,state,draft,mergeable,closes,summary,lines`；`branch` 键 `current,task_branch,unpushed,workspace,summary,lines`；`archive` 键 `task_idx,task_archive,summary`；`qa` 键 `line,summary,exit,pass,skip,degrade,note,fail`；`usage` 键 `summary,line,state`；`acs[0]` 键 `id,text`；镜像等值校验 `qa_line==qa.line`、`qa_summary==qa.summary`、`usage_summary==usage.summary` 均 true
- `acceptance T710`（落盘前）：`exit=0`；workflow 契约 `类型：docs`、`kickoff.md ✅`、`qa-verify.md ❌`、`缺产物：1 个`、gates `qa-verify.md ❌ · check 未核（人工） · docs-build 未核（人工）`
- `acceptance T710`（落盘后）：`exit=0`；workflow 契约 `类型：docs`、`kickoff.md ✅ 存在`、`qa-verify.md ✅ 存在`、`缺产物：0 个`、gates `qa-verify.md ✅ · check ✅ · docs-build ✅`；QA 门禁读到本文件数字 `exit=0 · PASS=399/196/595 · SKIP=0 · DEGRADE=0 · NOTE=2/0 · FAIL=0`
- 静态命题：`product.md` 75 行（≤120）· 10 个固定章节 · 无表格行（`^\|` 命中 0）· 变更记录追加 1 行（2026-12-26 现状能力补 T703–T709）· `task-idx.md` diff 仅顶部新增「PM 接续快照」12 行、既有内容零改动 · 变更文件 6 个，不含脚本 / workflows.yaml / 角色卡 / 历史 D 讨论正文

## ③ 未覆盖项与理由

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PM 派单归发版前，本轮不跑。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（纯文档与只读 CLI 输出，无 UI 呈现）。
- 未覆盖：造数/探针数据回滚 —— 不适用（无业务表写入，仅只读核对）。
- 残留风险：无已知残留；PR 合并由 RD 在 PM 授权后执行（不属本轮 QA 范围）。

## ④ 放行 / 不放行

- **放行**（交 PM 验收；无缺陷单）。

## 逐条 AC 结论

- **AC1 PASS**：`.nao-fleet/discussions/D3-pm-workbench/research.md` 按模板含编号/状态/关联、结论摘要、来源（9 条带链接 + 访问日期 2026-12-26，另列未展开线索）、适配三栏（做法/本仓适配点/代价与风险，列表承载符合 deliverable-docs §七）、未检索到；`workbench acceptance D3` rc=0 且 `research.md ✅`、`缺产物：0 个`、三 gate ✅。
- **AC2 PASS**：`product.md` 现状能力已补 T703–T709 新能力（`acceptance --json` schema:1、`stale --all`、`draft issue|kickoff|dispatch`、`release prep/verify`、workflow 六类 + `workflow.txt` + 契约节、D 型验收、Onboarding、usage 增强、t4 85 例）；变更记录追加 1 行；75 行、无表格、10 固定章节。
- **AC3 PASS**：`apps/document/content/advanced/05-task-runtime.md` 与 `README.md` 均有 `acceptance --json`（schema:1）字段说明与 `stale --all` 示例；字段名与 `acceptance T710 --json` 实测键逐项一致（含 `workflow.missing`/`line`、`qa` 8 键、`usage.state` 等）；用户视角路径；`user-view-check` rc=0。
- **AC4 PASS**：`.nao-fleet/task-idx.md` 顶部新增 `## PM 接续快照`（含当前阶段/当前 PRD/未决决策/待用户回答/下次唤醒条件/会话体检，引用块承载不参与解析），既有三索引内容零改动；`.nao-fleet/README.md` 已说明；`check` rc=0 且 `acceptance T710` 正常解析 task-idx。
- **AC5 PASS**：`check` rc=0（roles=7 · files=130）· `check:agents` rc=0 · `--case 06` PASS（399 PASS / NOTE=2 白名单）· `--case 62` PASS（196 PASS）· 文档站 build/check:links rc=0 · user-view-check rc=0；落盘本文件后 `workbench acceptance T710` 显示 `qa-verify.md ✅` 且缺产物归零。

- 修订：2026-12-26 初次独立验收，AC1–AC5 全 PASS 放行
