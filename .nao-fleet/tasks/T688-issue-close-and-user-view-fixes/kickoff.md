# 开工确认卡 · T688

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T688（Issue [#486](https://github.com/Nathan3303/nao-fleet/issues/486)） |
| 目标（一句话） | 把「合并后关 Issue」写进 PM 检查清单，并修 `user-view-check` 的 `fail()` 清理与 `--verbose` 夹具说明。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改 checklists/pm.md + user-view-check 两处小修 + README 同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5（含异常路径与反例复跑），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T688-issue-close-and-user-view-fixes/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · 相关 t4 用例（若有涉及 06/62 计数）rc=0 · 全量 `npm test` 归 QA（发版前） |
| 红线 | 不改角色卡 · 不改 github-flow.md · 不增联网 check 探针 · 不放宽 fail-closed / 白名单语义 · 红线 18 项编号计数不动 |
| 待澄清 / 待拍 | **已拍**：做 3+4（2026-12-24 用户「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」）；**待拍**：无 |
| 设计类 | 不适用：清单条目 + CLI 小修，无界面设计稿 |
| 发布节奏 | PATCH → 随 v0.55.0 |
| 用户确认结论 | **2026-12-24 用户确认「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 2026-12-24 · AC1 落点由「已发生且无闸」子列表改为独立段 `## 收尾核对（两通道中立 · 完整 1 项）`（避 G1 清单计数冲突；范围不变）· PM 与 rd-infra 协商，PM 拍板 B
