# 缺陷台账 · T735（更新产品基线并发布 v0.66.0）

- 任务：T735 · 更新：2026-12-29 · Owner：qa
- 被测基线：分支 `feat/587-release-v0.66.0` · 提交 `e72b035efb9d549df45fdf42760db2972ded4f6c`
- 关联产物：`kickoff.md` · `prd.md` · `qa-verify.md` · `release-notes-v0.66.0.md`

## 缺陷清单

### DEF-T735-01

- 严重级别：P0（阻塞发布）
- 状态：Open
- owner：rd-infra
- 发现时点：QA 发布前全量门禁 · 2026-12-29
- 现象与判据：`npm run test:t4:full` rc=1（87 例：86 PASS / 1 FAIL · 墙钟 983s）；用例 73「夹具忽略宿主 NAO_FLEET（#381）」断言 `② 无裸 -u NAO_SKILLS（所有调用点经 T4_NAO_UNSET_ARGS）` 失败，命中 `tests/t4/cases/98-taste.sh:255`：`( cd "$CL" && env -u NAO_FLEET -u NAO_SKILLS -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \`。该行绕过单点清除数组 `T4_NAO_UNSET_ARGS`（`tests/t4/lib.sh:235-239`），违反用例 73 的静态契约；用例 73 其余 11 条断言 PASS、用例 98 自身 PASS。根因为 T734 提交 `6ab124e` 新增用例 98 时裸写 `-u NAO_SKILLS`。
- 期望修复：将 `tests/t4/cases/98-taste.sh:255` 的 `env -u NAO_FLEET -u NAO_SKILLS ...` 改为使用 `"${T4_NAO_UNSET_ARGS[@]}"`（保留其余 `-u NAO_TASKS_STATE -u NAO_TASKS_ROOT` 与 `T4_HERDR_UNSET_ARGS` 语义一致），使用例 73 与用例 98 同时 PASS。处置注意：T735 红线「不改功能代码/脚本/测试」，需 PM 确认由 RD 在 T735 分支修复（扩大红线条目）或另立任务修复后再重跑全量。
- 关闭条件：用例 73 与用例 98 PASS；`npm run test:t4:full` 重跑 rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）；由 QA 复验。
- 复验证据：待修复后复验。

## 状态流转

| 状态 | 触发者 | 触发条件 | 证据 |
| :--- | :--- | :--- | :--- |
| Open | QA / PM | 发现缺陷并入库 | 现象与判据 |
| Fixed | RD | 同任务分支修复并回执 | 返工回执 + 修复 commit |
| Verified | QA | 复验通过 | 复验回执 + commit/命令/结果 |
| Closed | QA / PM | QA 报告或 PM 验收确认 | `qa-verify.md` / 验收记录 |
| Won't Fix | PM | 用户/范围确认不改 | 理由 + 确认人 |

> 返工与复验循环：QA 不放行 → RD 同任务分支修复（不另开分支/任务，超范围另立任务）→ QA 复验 → 放行后 PM 才验收。
