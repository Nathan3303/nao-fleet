# 开工确认卡 · T731

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T731（Issue [#579](https://github.com/Nathan3303/nao-fleet/issues/579) · 修复源 Issue [#578](https://github.com/Nathan3303/nao-fleet/issues/578)） |
| 目标（一句话） | 修复 CRLF 任务索引仓：任务层文本解析去行尾 CR，使 `tasks brief` / `ensure --task` / `workbench acceptance` 等与 LF 行为一致。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：修复口径/派单/验收/归档<br>2. **`rd-infra`**：解析层去 CR + CRLF 夹具用例 + fix-note + 文档<br>3. **`qa`**：独立验收 AC1–AC5 + repro/regression-test/check 门禁 |
| AC 指针 | 本卡（fix 类型 = kickoff + fix-note + qa-verify，无 prd.md）：AC1 `tasks_index_parse`/`tasks_index_parse_archive` 及索引相关解析去行尾 CR（CRLF 的 task-idx/task-archive 夹具与 LF 同结果：`tasks status`/`brief`/`ready`/`blocked`/`land` 等正常、字段无 `\r`、目录可识别）；AC2 任务层其它文本解析兼容 CRLF：`workflow.txt`（去 CR 后类型正确识别）、`deps.md`（ready/blocked 与 LF 一致）、`tasks brief` 模板段正常；`ensure --task` 任务上下文包生成不再因目录不存在失败（可经 brief/ensure 干跑或既有测试路径验证）；AC3 `workbench acceptance`/`stale` 等读取 task-idx/archive/workflow.txt 的入口在 CRLF 夹具上正常（不再「任务目录不存在」；既有输出节/rc 不回归）；AC4 回归用例（新增/扩既有用例：CRLF 夹具与 LF 同结果；变异/失败演练：去掉去 CR 逻辑 ⇒ 夹具必红；文档同步 `docs/INSTALL`/相关页面如有说明）；AC5 门禁 check/check:agents/目标用例 + repro/regression-test/check + 全量归发版前 + 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 目标用例（含 CRLF 夹具与既有 tasks/workbench/ensure 相关用例，QA 确认口径）PASS · 文档站 build/check:links rc=0 · `user-view-check` rc=0；全量归发版前 |
| 红线 | 只读解析修复（不改输入文件写回/不引入自动转码）· 既有 LF 行为/输出/rc 不回归 · 不改 workflow 定义/角色卡 · 不改历史任务/讨论/发布说明/product.md · 新函数同步 functions.txt · 守卫改动带失败演练 · CRLF 夹具不得污染真仓（用 /tmp 临时仓） |
| 待澄清 / 待拍 | **已拍**：用户确认修复（下游反馈已确认开 Issue #578） |
| 设计类 | 沿用既有任务层解析约定，无需新设计文档 |
| 发布节奏 | PATCH（缺陷修复）→ 随下一版或单独 patch |
| 用户确认结论 | **用户确认修复（下游反馈已确认）** |

## 修复范围要点（供派单/QA）

- 根因：`tasks-index.sh` 的 `tasks_index_parse` / `tasks_index_parse_archive` awk `split` 后 `trim()` 仅去空格/Tab，未去行尾 `\r`，末段（目录）带 `\r` 导致 `[[ -d ]]` 判不存在；`workbench`/`ensure`/`tasks` 同源复用。
- 建议统一：解析入口先 `sub(/\r$/, "", $0)`（或 trim 含 `\r`）；同时排查同类任务层文本读取（`tasks.sh` 直接 awk/读 `workflow.txt`、deps 解析、`check_snapshot_phase`、`workbench.sh` 相关行解析、`task-archive` 校验等），确保 CRLF 与 LF 行为一致；不改磁盘文件。
- 夹具：在 `/tmp` 临时仓把 `.nao-fleet/` 文本转为 CRLF（`sed -i 's/$/\r/'` 或等效），跑 `tasks status/brief/ready/blocked/land`（按需）、`workbench acceptance`/`stale`、deps/workflow.txt；删除去 CR 逻辑的变异 ⇒ 断言必红。
- fix workflow 要求：本任务目录已有 `repro.md`（复现记录）；RD 产出 `fix-note.md`（现象/复现指针/根因/改动点/回归证据/影响面）；QA 产出 `qa-verify.md`（canonical 门禁结果行 `repro=0 · regression-test=0 · check=0` 或按实际）。
