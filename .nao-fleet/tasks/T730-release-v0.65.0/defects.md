# 缺陷台账 · T730（更新产品基线并发布 v0.65.0）

- 任务：T730 · 更新：2026-12-28 · Owner：pm
- 被测基线：分支 `feat/576-release-v0.65.0` · 提交 `1e55e213b57a5798dd49756b7e0f726e0a868e6d`
- 关联产物：`kickoff.md` · `prd.md` · `qa-verify.md`

## 缺陷清单

### DEF-T730-01

- 严重级别：P1（发布阻塞：AC2 不过）
- 状态：Open
- owner：pm
- 发现时点：QA / 验收阶段 · 2026-12-28
- 现象与判据：`.nao-fleet/tasks/T730-release-v0.65.0/release-notes-v0.65.0.md` 用户正文出现内部测试路径（文件路径），违反 AC2「本次更新/请留意无内部文件名/路径/内部任务号/内部术语」及 `release-notes.md` §一.2：
  - L12（`## 本次更新`）：`tests/t4/run.sh`（两处）与「文档版本契约校验把任务/讨论证据与任务级 QA 证据…」内部口径；
  - L19（`## ⚠️ 请留意`）：`tests/t4/run.sh` / `bash tests/t4/run.sh`（两处）。
  - 机器核对 `workbench release prep T730` 仍输出「notes 用户正文核对：✅ 无内部痕迹（rc=0）」，因 `workbench_notes_lint` 词表未包含 `tests/` 等文件路径前缀（漏检，非合规依据）。
- 期望修复：把 L12/L19 中的内部路径与内部实现口径改写为用户能看懂的结果描述（或下沉到「技术细节（可略过）」），保证「本次更新」「请留意」无文件名/路径/内部任务号/内部术语；不改版本号、依赖或功能代码。
- 关闭条件：PM 修正 notes 后 QA 复验用户正文逐行扫描清零，并复跑 `workbench release prep T730` rc=0；不要求重跑全量（notes 文档改动不影响已通过门禁）。
- 复验证据：待修复 / 待复验。

## 状态流转

| 状态 | 触发者 | 触发条件 | 证据 |
| :--- | :--- | :--- | :--- |
| Open | QA | 发现缺陷并入库 | 现象与判据 |
| Fixed | RD/PM | 同任务分支修复并回执 | 返工回执 + 修复 commit |
| Verified | QA | 复验通过 | 复验回执 + commit/命令/结果 |
| Closed | QA / PM | QA 报告或 PM 验收确认 | `qa-verify.md` / 验收记录 |
| Won't Fix | PM | 用户/范围确认不改 | 理由 + 确认人 |
