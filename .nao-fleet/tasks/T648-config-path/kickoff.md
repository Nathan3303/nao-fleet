# 开工确认卡 · T648

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T648（Issue [#423](https://github.com/Nathan3303/nao-fleet/issues/423)） |
| 目标（一句话） | 配置规范路径迁到 `.nao-fleet/config.yaml`，旧 `.agents/fleet.config.yaml` 兼容。 |
| 角色链 | `pm` → `rd-infra` → `qa`（路径/模板/文档）<br>1. **`pm`**：定路径与兼容规则。<br>2. **`rd-infra`**：config_load/init/模板/用例。<br>3. **`qa`**：双路径/优先级/不覆盖。 |
| AC 指针 | `.nao-fleet/tasks/T648-config-path/prd.md` §七（AC1–AC12） |
| 门禁 | `check` rc=0 · `--case 78` · `--case 06/79` 不回归 · 文档站三检 |
| 红线 | 不双写；不覆盖已有配置；不改字段/优先级。 |
| 待澄清 / 待拍 | **已拍**：新路径优先、旧路径兼容。**待拍**：无。 |
| 设计类 | 不适用 |
| 发布节奏 | MINOR（路径变更 + 兼容） |
| 用户确认结论 | **2026-12-10 用户「做」** |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 路径与兼容 |
| rd-infra | pi | 默认 | 实现与测试 |
| qa | pi | 默认 | 独立复核 |

## 执行路线（可选 · 多角色）

1. `pm` → 路径/兼容规则 → 用户确认
2. `rd-infra` → config_load + init + 模板 + 用例 → 自测绿
3. `qa` → 双路径/不覆盖/摘要 → 放行
4. `pm` 验收 → `rd-infra` 合并 → 合并闸门
