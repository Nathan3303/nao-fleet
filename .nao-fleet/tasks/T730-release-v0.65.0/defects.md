# 缺陷台账 · T730（更新产品基线并发布 v0.65.0）

- 任务：T730 · 更新：2026-12-28 · Owner：pm
- 被测基线：分支 `feat/576-release-v0.65.0` · 代码/版本基线 `1e55e213b57a5798dd49756b7e0f726e0a868e6d` · notes 修复提交 `8019e331b0f083278c4d7109415291bdcd3f68db`
- 关联产物：`kickoff.md` · `prd.md` · `qa-verify.md`

## 缺陷清单

### DEF-T730-01

- 严重级别：P1（发布阻塞：AC2 不过）
- 状态：Closed（Fixed → Verified → Closed）
- owner：pm
- 发现时点：QA / 验收阶段 · 2026-12-28
- 现象与判据：`.nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md` 用户正文出现内部测试路径（文件路径），违反 AC2「本次更新/请留意无内部文件名/路径/内部任务号/内部术语」及 `release-notes.md` §一.2：
  - L12（`## 本次更新`）：`tests/t4/run.sh`（两处）与「文档版本契约校验把任务/讨论证据与任务级 QA 证据…」内部口径；
  - L19（`## ⚠️ 请留意`）：`tests/t4/run.sh` / `bash tests/t4/run.sh`（两处）。
  - 机器核对 `workbench release prep T730` 仍输出「notes 用户正文核对：✅ 无内部痕迹（rc=0）」，因 `workbench_notes_lint` 词表未包含 `tests/` 等文件路径前缀（漏检，非合规依据）。
- 期望修复：把 L12/L19 中的内部路径与内部实现口径改写为用户能看懂的结果描述（或下沉到「技术细节（可略过）」），保证「本次更新」「请留意」无文件名/路径/内部任务号/内部术语；不改版本号、依赖或功能代码。
- 关闭条件：PM 修正 notes 后 QA 复验用户正文逐行扫描清零，并复跑 `workbench release prep T730` rc=0；不要求重跑全量（notes 文档改动不影响已通过门禁）。
- 复验证据：修复提交 `8019e33`（仅 `.nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md`，2 行改写）· `git show --stat 8019e33` 1 文件 · 用户正文 L8–L12/L16–L19 独立逐行扫描 0 内部文件名/路径/任务号/实现术语（内部路径仅在技术细节 L30 允许出现）· `workbench release prep T730` rc=0（标题 v0.65.0 / 状态待核验 / 无表格 / 版本一致 0.65.0 / PR 含文档同步+Closes / notes 核对 ✅）· `check` rc=0（roles=7 · files=135）· QA 复验通过（2026-12-28）。

## 观察项（不阻塞本单）

- **OBS-01**：`workbench_notes_lint` 词表未覆盖 `tests/`、`scripts/` 等仓库路径前缀，可能导致用户正文内部路径漏检（本单 DEF-T730-01 即被漏检）；建议另立任务补词表/回归用例，不阻塞 T730。

## 状态流转

| 状态 | 触发者 | 触发条件 | 证据 |
| :--- | :--- | :--- | :--- |
| Open | QA | 发现缺陷并入库 | 现象与判据（本缺陷 2026-12-28） |
| Fixed | RD/PM | 同任务分支修复并回执 | 修复 commit `8019e33` + PM 返工回执 |
| Verified | QA | 复验通过 | 复验证据见上（2026-12-28） |
| Closed | QA / PM | QA 报告或 PM 验收确认 | 本报告 `qa-verify.md` 结论放行 |
| Won't Fix | PM | 用户/范围确认不改 | 理由 + 确认人 |
