# 开工确认卡 · T686

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T686（Issue [#481](https://github.com/Nathan3303/nao-fleet/issues/481)） |
| 目标（一句话） | 把 worker 三条省 token 读侧纪律写进 comm-templates（单源）并在 PM 派发协议给指针。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改 comm-templates.md 与 pm-operations.md 两处文案 + 自查<br>3. **`qa`**：独立验收：AC1–AC5、契约用例 06 与门禁数字，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T686-worker-token-discipline/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `bash tests/t4/run.sh 06` rc=0 · 全量 `npm test` 归 QA（发版前） |
| 红线 | 不改角色卡（避免 version bump 与广播）· 不改测试与脚本 · 不降 reasoning 档位/模型 · 三条纪律正文只落 comm-templates.md 一处 |
| 待澄清 / 待拍 | **已拍**：写第 1、2、4 条进派单模板/检查清单（2026-12-24 用户同意）；**待拍**：无 |
| 设计类 | 不适用：纯机制文案，无界面设计稿 |
| 发布节奏 | PATCH（机制文档小改） |
| 用户确认结论 | **2026-12-24 用户「我同意你把第 1、2 和 4 条写进 worker 派单模板或检查清单」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
