# QA 独立验收报告 · T698 PM 工作台 workbench

- 任务：T698（Issue #510）· 分支 `feat/510-workbench` · 验收 HEAD `e2b099a`（RD 提交 `e2b099a`）· QA 日期 2026-12-25
- 环境：GNU bash 5.3.20 · Node v24.22.3 · 工作区静默（跑前/跑后 `git status --porcelain` 为空）
- **结论**：**放行**（AC1–AC5 PASS；门禁全 rc=0；发现 1 个一般缺陷 DEF-698-01，非阻塞但建议修复）

## ① 跑了什么命令（逐字）

1. `bash .agents/scripts/nao-fleet.sh check`
2. `npm run check:agents`
3. `bash tests/t4/run.sh --case 94`
4. `bash tests/t4/run.sh --case 06`
5. `bash tests/t4/run.sh --case 62`
6. `bash tests/t4/run.sh --list | tail -n +2 | wc -l`
7. `npm --prefix apps/document run build`
8. `npm --prefix apps/document run check:links`
9. `node apps/user-view-check/check.mjs`
10. `bash .agents/scripts/nao-fleet.sh workbench acceptance T697`、`workbench stale`（真仓只读实测，前后 `git status --porcelain` 对比）
11. 额外独立探针：假 `gh`（`exit 4`，未认证/失败态）跑 `workbench acceptance T901`、`workbench stale`（2 条已合并任务 `T931`/`T932`）

## ② 实测数字（HEAD `e2b099a`，静默工作区）

- 命令 1：**rc=0** · `check: OK · roles=7 · files=128`
- 命令 2：**rc=0**（`tsc -p tsconfig.agents.json` 无输出）
- 命令 3：**rc=0** · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS 断言 **74** / FAIL **0**（`grep -c '^  \[PASS\]'` = 74；`grep -c '^  \[FAIL\]'` = 0）
- 命令 4：**rc=0** · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` · PASS 断言 **399** / FAIL **0**
- 命令 5：**rc=0** · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS 断言 **196** / FAIL **0**
- 命令 6：用例数 **83**（`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → 83）
- 命令 7：**rc=0** · `build complete in 3.81s`
- 命令 8：**rc=0** · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处
- 命令 9：**rc=0** · 扫描 37 个文件，未发现裸写机制路径
- 命令 10：acceptance rc=0（固定 7 节 + T697 AC 逐条 + 草稿）；stale rc=0（本地巡检 + 在线 gh 复核）；跑前后 `git status --porcelain` 均为空 ⇒ 只读成立
- 命令 11：acceptance rc=0 且 PR 各字段均「未核（离线）」、无 ✅/通过；stale rc=0 但仅输出 `T931 · Issue #931：未核（离线）`，`T932` 整条缺失 ⇒ 缺陷 DEF-698-01

## ③ 逐 AC 结论

- **AC1：PASS** —— 夹具任务 `T900`（prd §七 AC 列表 / qa-verify 门禁数字 / token-usage.json / 归档行 / 分支干净）+ 假 gh：固定 7 节齐全（PR/分支/归档/QA 门禁/AC 列表/用量/验收评论草稿），PR OPEN·Draft=否·可合并=MERGEABLE·Closes #510、分支 0 未推送且干净、归档已删 idx 有 archive、门禁 `exit=0 · PASS=42 · SKIP=1 · DEGRADE=0 · NOTE=2`、AC1/AC2 逐条、用量 `calls=3 · token=150 · cost=0.020000 USD`，rc=0，连跑两次输出一致。
- **AC2：PASS** —— 缺 `qa-verify.md` / 无 `token-usage.json` / 无 gh 或假 gh 调用失败：对应项标「未核（缺 qa-verify.md）」「无记录」「未核（离线）」，其余 7 节照出，rc=0；全输出无任何「未核」被写成 ✅/通过；用法错误（缺子模式/缺任务号/未知子模式）rc=2 + stderr。
- **AC3：PASS** —— 本地夹具覆盖分支缺失、0 提交、task-idx 残留已归档行、归档缺行、缺 kickoff.md/qa-verify.md，逐条点名任务号+原因/路径并按任务号排序；连跑输出一致；干净夹具打印「无残留」rc=0。
- **AC4：PASS（夹具两态）+ DEF-698-01** —— 假 gh 在线列出 `T930 · Issue #520 仍 Open` 与 `T930 · PR #521 正文缺 Closes #520`；离线开关与假 gh 失败态均标「未核（离线）」且 rc=0、不写成通过。额外探针发现：gh 存在但调用失败且 ≥2 条已合并任务时，`break` 导致后续任务在线项漏列（见 `defects.md`，不误报通过，非阻塞）。
- **AC5：PASS** —— 上述门禁全 rc=0；`--help` 顶层含 workbench、`workbench -h` 显示 acceptance/stale 用法与退出码；真仓运行 acceptance/stale 前后 `git status --porcelain` 一致为空；`pm-operations.md` 增 1 句接入；`git diff 1999f04..e2b099a --stat -- .agents/checklists/pm.md` 为空（G1 计数段未动）；README 与 `apps/document/content/advanced/05-task-runtime.md` 各 1 处同步且 user-view-check rc=0；`usage`/`tasks` 语义未改。

## ④ 未覆盖项与理由

- 按派单说明不跑全量 `npm test`（留发版前）；本轮执行 AC 目标用例 94 + 契约用例 06/62 及全部静态/文档门禁。
- 无 UI 呈现变更，不涉及用户验收清单；未改功能代码，未代 RD 修缺陷。
- 未测试真实未认证 GitHub 凭据与网络超时（用假 gh `exit 4` 模拟失败态；真实在线态已用当前 gh 只读实测 T697/T697 stale）。

## ⑤ 缺陷与放行建议

- **缺陷**：DEF-698-01（一般/P2，Open，owner rd-infra）— 未认证/失败 gh + 多已合并任务时 `workbench stale` 在线复核仅标首个未核、其余被跳过；详见同目录 `defects.md`。不误报通过且 rc=0，**不阻塞本任务验收**；建议合并前或紧随的小修中补齐「剩余任务逐条标未核」，并补用例 94 断言。
- **放行**：AC1–AC5 全 PASS，门禁 10 项全 rc=0（74/399/196 断言 PASS、FAIL=0、文件数 128、用例总数 83），同意 PM 进入验收评论与合并流程；合并前请 PM 忽略 DEF-698-01 或要求 RD 补修后再合并（由 PM 决策）。
