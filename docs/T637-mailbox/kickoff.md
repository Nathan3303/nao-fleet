# 开工确认卡 · T637

> 字段集与正文见 @.agents/checklists/deliverable-docs.md §十一。

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T637（Issue [#390](https://github.com/Nathan3303/nao-fleet/issues/390)） |
| 目标（一句话） | 提供宿主无关的文件邮箱基线（send / list / read / ack / purge），作为 P2 异宿主回执的前置。 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer` 须写理由）<br>1. **`pm`**：定信封与协议，维护台账，验收。<br>2. **`rd-infra`**：实现独立脚本与测试，不动一级命令表。<br>3. **`qa`**：复核隔离、幂等、清理与非法输入。跳过 arch：协议面小且已由 ADR 定界。 |
| AC 指针 | `docs/T637-mailbox/prd.md` §七（AC1–AC10） |
| 门禁 | `check` rc=0 · 新增 `cases/72` · `--case 06/62` 不回归 · 全量 `npm test` 归 QA |
| 红线 | 不改 `nao-fleet.sh` 一级命令表与帮助分级；不依赖 pi-intercom；邮箱不落业务仓。 |
| 待澄清 / 待拍 | **已拍**：文件邮箱做基线、独立脚本、无唤醒。**待拍**：跨机邮箱（非范围）。 |
| 设计类 | 不适用（CLI 与协议，无界面） |
| 发布节奏 | MINOR（新增独立入口与协议） |
| 用户确认结论 | **2026-12-10 用户「继续」**（按路线进入 P1） |

## 变更记录（字段改动只追加，不改原文）

- 无
