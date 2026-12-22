# 开工确认卡 · T653

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T653（Issue [#440](https://github.com/Nathan3303/nao-fleet/issues/440)） |
| 目标（一句话） | 补齐 T647 未完成的 setup/shared_dirs/include、status 展示和 cleanup --worktrees。 |
| 角色链 | `pm → rd-infra → qa` |
| AC 指针 | `.nao-fleet/tasks/T653-worktree-lifecycle/prd.md` §七 |
| 门禁 | `check` rc=0 · 目标用例（开工时补） · 全量 `npm test` 归 QA |
| 红线 | 不自动 fetch/rebase；不自动 push 或合并；不删除脏 worktree（除非显式 --force）；零敏感值；不破坏 legacy 兼容 |
| 待澄清 / 待拍 | **已拍**：进入任务库，按优先级排序。**待拍**：具体范围与 AC 开工前定稿。 |
| 设计类 | 不适用（CLI/文档/测试） |
| 发布节奏 | MINOR（用户可见/工作流能力变化） |
| 用户确认结论 | **2026-12-22 用户同意按推演方向重排任务库**（具体 PRD 待开工） |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 定范围与验收 |
| rd-infra | pi | 默认 | 实现与测试 |
| qa | pi | 默认 | 独立复核 |

## 执行路线（可选 · 多角色）

1. `pm` → PRD / AC / 范围 → 用户确认
2. `rd-infra` → 实现 / 用例 → 自测绿
3. `qa` → 目标用例 + 回归 → 放行
4. `pm` 验收 → 合并 → 发布
