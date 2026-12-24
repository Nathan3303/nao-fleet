# T695 独立验收报告（QA）

- 结论：**放行**（AC1–AC5 全 PASS；缺陷 0；全量 `npm test` 按派单留待发版前）
- 验收对象：分支 `feat/502-usage-observability` · HEAD `d1668f91ad9ad4349bc462638a441d28074d1b59` · RD 提交 `d1668f9`
- 工作区状态：静默（`git status --porcelain` 0 行）· Node v24.22.3 · GNU bash 5.3.20
- 验收日期：2026-12-25

## ① 执行命令（逐字）

1. `bash .agents/scripts/nao-fleet.sh check`
2. `npm run check:agents`
3. `bash tests/t4/run.sh --case 93`
4. `bash tests/t4/run.sh --case 92`
5. `bash tests/t4/run.sh --case 06`
6. `bash tests/t4/run.sh --case 62`
7. `cd apps/document && npm run build`
8. `cd apps/document && npm run check:links`
9. `node apps/user-view-check/check.mjs`
10. 独立探针：临时目录无 `.nao-fleet` 跑 `usage --history` / `usage --history --json`
11. 变异自证：临时副本跑用例 93 基线，再分别（M1）令预算告警条件恒假、（M2）令坏 JSON 解析失败静默 `continue`，各复跑用例 93

## ② 实测数字

- 命令 1：rc=0 · `check: OK · roles=7 · files=127`（无 `warn=`/`!` 提示）
- 命令 2：rc=0（`tsc -p tsconfig.agents.json` 无输出）
- 命令 3：rc=0 · PASS=78 FAIL=0 SKIP=0 DEGRADE=0 NOTE=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`
- 命令 4：rc=0 · PASS=69 FAIL=0 SKIP=0 DEGRADE=0 NOTE=0 · `RESULT: PASS`
- 命令 5：rc=0 · PASS=399 FAIL=0 SKIP=0 DEGRADE=0 NOTE=2（均 `06:static-contract` 白名单）· `RESULT: PASS`
- 命令 6：rc=0 · PASS=185 FAIL=0 SKIP=0 DEGRADE=0 NOTE=0 · `RESULT: PASS` · usage 子篇 19 行（cap=20）
- 命令 7：rc=0 · `build complete in 3.83s`
- 命令 8：rc=0 · `扫描 118 个文件（html 38）· 校验 303 个资源属性`
- 命令 9：rc=0 · `扫描 37 个文件，未发现裸写机制路径`
- 命令 10：无 `.nao-fleet` 目录 ⇒ 提示「暂无历史记录」rc=0；`--history --json` 合法空结构 `schema=1,tasks=0,total=0/0` rc=0
- 命令 11：基线 rc=0；M1 rc=1（4 条 AC2 告警断言红，如「stderr 恰 1 行告警 期望=1 实际=0」）；M2 rc=1（3 条 AC3 断言红，如「坏 JSON ⇒ rc=1 期望=1 实际=0」）

## ③ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：派单明确「全量归发版前，本轮不跑」；本轮以逐任务目标用例 + 文档站/用户视角门禁 + 变异自证放行。
- 无真实终端/LLM 链路：本任务只涉及只读文件系统 CLI 与文档，不涉及 herdr/pi 联机行为，不适用。
- 无 UI 呈现类改动：仅文档/CLI，用户验收清单不适用。

## ④ 逐 AC 判定与放行

- **AC1 PASS**：`--write` 生成 `token-usage.md` 与合法 `token-usage.json`；JSON 与 `--json` stdout 逐字节一致；含 task/window/roles/total；第二次运行 md5 与 mtime 均不变、无重复条目（用例 93 + 读实现确认 `writeIfChanged` 同源 payload）。
- **AC2 PASS**：超阈 stderr 恰 1 行（含阈值与合计）、stdout 与基准逐字一致、rc=0；等于/未超无告警；`abc`/`-1` stderr 点名 `NAO_USAGE_WARN_COST`、stdout 空、rc=2；历史汇总同受阈值约束。
- **AC3 PASS**：有记录输出每任务行 + 合计行（文本与 `--json` schema=1 数值精确）；无文件/无目录提示 + rc=0；坏 JSON 与缺 `total.calls/cost` 点名文件 + rc=1 + stdout 空；移坏文件后复绿。
- **AC4 PASS**：`checklists/pm.md` 收尾核对段为「完整 2 项」且含 `usage <编号> --write` 条目；`pm-operations.md` §五含指针；README 与 `05-task-runtime.md` 同步 `--history`/`NAO_USAGE_WARN_COST`/`token-usage.json`；`check` 零提示、`user-view-check` rc=0。
- **AC5 PASS**：`check`/`check:agents`/用例 93/92/06/62/文档站 build/check:links/user-view-check 全 rc=0；既有 `usage` 选项与默认语义经用例 92 回归；`usage -h` 自篇可见 `--history`、`NAO_USAGE_WARN_COST`、`token-usage.json`。
- **放行依据**：全部门禁 rc=0，目标用例全绿，变异自证显示告警与坏文件判据承重；无已知残留缺陷。
- **QA 清单**：未过：无；其余 pass（静默工作区 + HEAD 已记，断言作用域含输出行/rc/落盘 md5+mtime，变异自证已实跑）。
