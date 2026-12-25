# QA 独立验收报告 · T698 PM 工作台 workbench

- 任务：T698（Issue #510）· 分支 `feat/510-workbench` · 复验 HEAD `b7f3f9a`（RD 修复提交 `b7f3f9a`，原交付 `e2b099a`）· QA 日期 2026-12-25
- 环境：GNU bash 5.3.20 · Node v24.22.3 · 工作区静默（跑前/跑后 `git status --porcelain` 为空）
- **结论**：**放行**（AC1–AC5 全 PASS；DEF-698-01 已修复并 Closed；门禁全 rc=0）

## ① 跑了什么命令（逐字，本轮复验在 HEAD `b7f3f9a`）

1. `bash .agents/scripts/nao-fleet.sh check`
2. `npm run check:agents`
3. `bash tests/t4/run.sh --case 94`
4. `bash tests/t4/run.sh --case 06`
5. `bash tests/t4/run.sh --case 62`
6. `bash tests/t4/run.sh --list | tail -n +2 | wc -l`
7. `npm --prefix apps/document run build`
8. `npm --prefix apps/document run check:links`
9. `node apps/user-view-check/check.mjs`
10. `bash .agents/scripts/nao-fleet.sh workbench stale`（真仓只读复测，前后 `git status --porcelain` 对比）
11. 独立探针：假 `gh`（`exit 4`）+ 2 个已合并任务 T931/T932 跑 `workbench stale`（DEF-698-01 原复现场景）

## ② 实测数字（HEAD `b7f3f9a`，静默工作区）

- 命令 1：**rc=0** · `check: OK · roles=7 · files=128`
- 命令 2：**rc=0**（`tsc -p tsconfig.agents.json` 无输出）
- 命令 3：**rc=0** · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS 断言 **81** / FAIL **0**（`grep -c '^  \[PASS\]'` = 81；`grep -c '^  \[FAIL\]'` = 0；较 `e2b099a` +7）
- 命令 4：**rc=0** · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` · PASS 断言 **399** / FAIL **0**
- 命令 5：**rc=0** · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS 断言 **196** / FAIL **0**
- 命令 6：用例数 **83**（`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → 83）
- 命令 7：**rc=0** · `build complete in 4.65s`
- 命令 8：**rc=0** · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处
- 命令 9：**rc=0** · 扫描 37 个文件，未发现裸写机制路径
- 命令 10：**rc=0** · 本地/在线巡检输出正常；跑前后 `git status --porcelain` 均为空 ⇒ 只读成立
- 命令 11：**rc=0** · 在线复核输出 4 条：`T931 · Issue #931：未核（离线）`、`T931 · PR（feat/931-x）：未核（离线）`、`T932 · Issue #932：未核（离线）`、`T932 · PR（feat/932-x）：未核（离线）`；无漏任务、无「未核」写成 ✅/通过

## ③ 逐 AC 重判（基于 HEAD `b7f3f9a`）

- **AC1：PASS** —— 固定 7 节齐全，夹具事实与输出一致（PR OPEN/Draft=否/MERGEABLE/Closes #510、分支 0 未推送+干净、归档状态、QA 门禁 `exit=0 · PASS=42 · SKIP=1 · DEGRADE=0 · NOTE=2`、AC1/AC2 逐条、用量 `calls=3 · token=150 · cost=0.020000 USD`），rc=0、连跑输出一致（由用例 94 夹具回归）。
- **AC2：PASS** —— 缺 `qa-verify.md` / 无 `token-usage.json` / 无 gh 或假 gh 调用失败：对应项「未核」「无记录」，其余节照出，rc=0，未核不写成 ✅/通过；用法错误 rc=2 + stderr（用例 94 回归）。
- **AC3：PASS** —— 本地巡检逐条点名（分支缺失/0 提交/task-idx 残留/归档缺行/缺 kickoff·qa-verify），顺序确定；干净夹具「无残留」rc=0（用例 94 回归）。
- **AC4：PASS** —— 在线假 gh 列出 Issue 仍 Open 与 PR 缺 Closes；离线/失败态标「未核（离线）」且不写成通过；原漏列缺陷 DEF-698-01 已由 `b7f3f9a` 修复，独立探针确认 gh 失败 + 2 个已合并任务时 4 条在线项逐条标未核、无漏、rc=0（用例 94 新增回归断言）。
- **AC5：PASS** —— 上述门禁全 rc=0；`--help` 顶层与 `workbench -h` 可见；真仓 workbench 运行前后 `git status` 空；`pm-operations.md` 1 句接入；`checklists/pm.md` G1 计数段未动；README 与 `05-task-runtime.md` 各 1 处同步、user-view-check rc=0；`usage`/`tasks` 语义未改。

## ④ 未覆盖项与理由

- 按派单说明不跑全量 `npm test`（留发版前）；本轮复验跑目标用例 94 + 契约用例 06/62 及全部静态/文档门禁。
- 未用真实未认证 GitHub 凭据（以假 gh `exit 4` 模拟失败态）；真实在线态已用当前 gh 只读复测 `stale` rc=0。
- 无 UI 呈现变更，不涉及用户验收清单；未代 RD 修改功能代码。

## ⑤ 缺陷与放行结论

- **DEF-698-01**：已修复（`b7f3f9a`）并独立 Verify → **Closed**；详见同目录 `defects.md`。无遗留阻塞缺陷。
- **放行**：AC1–AC5 全 PASS，本轮门禁 9 项全 rc=0（用例 94 PASS=81 / 06 PASS=399 NOTE=2 / 62 PASS=196，FAIL=0；`files=128`；用例总数 83），同意 PM 进入验收与合并流程。
