# 开工确认卡 · T644

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T644（Issue [#412](https://github.com/Nathan3303/nao-fleet/issues/412)） |
| 目标（一句话） | 新增 `.agents/fleet.config.yaml` v1，把角色子集/别名/模型/start/超时/台账收进一份项目配置。 |
| 角色链 | `pm` → `rd-infra` → `qa`（配置层，跳过 `arch-designer`）<br>1. **`pm`**：定字段与优先级。<br>2. **`rd-infra`**：解析/合并/接入 + 用例 78。<br>3. **`qa`**：复核默认零漂移、非法 fail loud、文档口径。 |
| AC 指针 | `docs/T644-fleet-config/prd.md` §七（AC1–AC13） |
| 门禁 | `check` rc=0 · `--case 78` · `--case 06/18/70/76/77` 不回归 · 全量 `npm test` 归 QA |
| 红线 | 无文件时零行为漂移；不替代 pin / 联动仓 manifest / AGENTS.md；未知键拒绝。 |
| 待澄清 / 待拍 | **已拍**：v1 字段与优先级；配置只读仓根。**待拍**：overlay / 门禁档位（后续任务）。 |
| 设计类 | 不适用（CLI + 文档） |
| 发布节奏 | MINOR（默认零变化） |
| 用户确认结论 | **2026-12-10 用户「可以，我同意」**（同意 T644 v1） |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

> agent 只能是 `pi`；model 留空 = 宿主默认。

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 字段与优先级 |
| rd-infra | pi | 默认 | 实现与测试 |
| qa | pi | 默认 | 独立复核 |
