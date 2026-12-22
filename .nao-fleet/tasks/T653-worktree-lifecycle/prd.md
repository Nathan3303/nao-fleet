# PRD · worktree 生命周期收尾（T653）

- 任务：T653 · 类型：feat
- 状态：待开工 · 更新：2026-12-22 · Owner：PM

## TL;DR

- **做什么**：补齐 T647 未完成的 setup/shared_dirs/include、status 展示和 cleanup --worktrees。
- **不做什么**：不自动 fetch/rebase；不自动 push 或合并。

## 一、问题证据

- 当前任务库重排结论：该任务服务于「任务运行层 → 并行交付 → 可配置边界」主线。

## 二、目标指标

- worktree setup 命令与配置
- 共享依赖目录/include 处理
- `status` 展示任务 worktree 关联
- `cleanup --worktrees` 安全清理

## 三、范围 / 非范围

- **范围内**：worktree setup 命令与配置
- **非范围**：
- 不自动 fetch/rebase
- 不自动 push 或合并
- 不删除脏 worktree（除非显式 --force）

## 四、用户场景

- PM：按任务库推进并保持验收权。
- RD：按明确边界实现并留下可复现证据。
- 下游维护者：获得可预测的工作流能力。

## 五、业务规则

- 幂等：重复 setup/cleanup effect=0
- dirty 保护优先于清理
- worktree 元数据仅在本机 local/ 或仓库 local/ 保存

## 六、NFRs

- 零敏感值、零绝对家目录路径。
- 幂等；失败 fail loud，不静默降级。
- 无该能力时现有行为不回归。

## 七、AC

- AC1: create 后 setup 可重复执行
- AC2: status 能看出任务/WT/会话对应
- AC3: dirty worktree 默认拒绝清理并点名
- AC4: cleanup 连跑两次第二次 effect=0
