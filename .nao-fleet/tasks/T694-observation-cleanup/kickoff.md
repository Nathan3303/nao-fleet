# 开工确认卡 · T694

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T694（Issue [#500](https://github.com/Nathan3303/nao-fleet/issues/500)） |
| 目标（一句话） | 清掉本轮 5 项观察 + 文档站交叉链接收尾（08-maintenance 重复段、PR 模板头注释与两份对齐、lockfile 版本、case27 并行 flaky、文档站链接）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：5 项小修 + 自查<br>3. **`qa`**：独立验收 AC1–AC5（含 case27 并行/变异复跑），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T694-observation-cleanup/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `bash tests/t4/run.sh --case 27`（并行两份）rc=0 · 文档站 `build` / `check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不改产品脚本行为 · 不改既有用例编号/不放宽断言 · 不做 runner 重写 · 两份 PR 模板正文一致（除自用头注释） |
| 待澄清 / 待拍 | **已拍**（2026-12-24 用户「处理所有已记观察和未启动的方向列表中的 6/7/8 三项」＋「我要去睡觉了，交给你来值守，推进任务完成」）；**待拍**：无（无人值守，PM 自主裁定并记台账） |
| 设计类 | 不适用：小修与文档 |
| 发布节奏 | PATCH |
| 用户确认结论 | **2026-12-24 用户授权：处理所有已记观察 + 方向 6/7/8；无人值守托管**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
