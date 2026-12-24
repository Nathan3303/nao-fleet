# 开工确认卡 · T687

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T687（Issue [#484](https://github.com/Nathan3303/nao-fleet/issues/484)） |
| 目标（一句话） | 新增 `nao-fleet.sh usage <任务号>` 按任务统计 token 用量，并把 `apps/user-view-check` 接进 `pages.yml` CI。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：实现 usage 命令 + 回归用例 + CI 接线，跑自查<br>3. **`qa`**：独立验收 AC1–AC5、复跑门禁与用例，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T687-usage-command-and-ci/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 新增 t4 用例（`bash tests/t4/run.sh --case <nn>`）rc=0 · `bash tests/t4/run.sh --case 06` rc=0 · 全量 `npm test` 归 QA（发版前） |
| 红线 | 不改 Pi 会话记录格式 · 不改既有子命令语义 · 不改 provider 判断 · 只用读侧会话 JSONL · pages.yml 两条 paths 列表保持一致 |
| 待澄清 / 待拍 | **已拍**：做 1+2（2026-12-24 用户「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」）；**待拍**：无 |
| 设计类 | 不适用：算式命令与 CI 接线，无界面设计稿 |
| 发布节奏 | MINOR（新增命令）→ 随 v0.55.0 |
| 用户确认结论 | **2026-12-24 用户确认「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
