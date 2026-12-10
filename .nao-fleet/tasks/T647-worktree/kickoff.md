# 开工确认卡 · T647

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T647（Issue [#420](https://github.com/Nathan3303/nao-fleet/issues/420)） |
| 目标（一句话） | 给任务独立 git worktree；`ensure --task` 自动 cwd；create/list/path/remove 可管理。 |
| 角色链 | `pm` → `rd-infra` → `qa`（CLI + git）<br>1. **`pm`**：定路径/sidecar/删除保护。<br>2. **`rd-infra`**：脚本 + ensure 解析 + 用例 80。<br>3. **`qa`**：worktree 生命周期 + 脏保护 + ensure 静态。 |
| AC 指针 | `.nao-fleet/tasks/T647-worktree/prd.md` §七（AC1–AC13） |
| 门禁 | `check` rc=0 · `--case 80/79` · `--case 06/67` 不回归 · 全量 `npm test` 归 QA |
| 红线 | 不自动 fetch/rebase；不把 worktree 路径写进索引/Git；脏目录默认拒绝删除。 |
| 待澄清 / 待拍 | **已拍**：任务级 worktree；sidecar 本地；无 worktree 回落主仓。**待拍**：setup/shared dirs（后续）。 |
| 设计类 | 不适用（CLI + git） |
| 发布节奏 | MINOR（新增任务工作区） |
| 用户确认结论 | **2026-12-10 用户「合并，然后做 647」** |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 路径与保护 |
| rd-infra | pi | 默认 | 实现与测试 |
| qa | pi | 默认 | 独立复核 |

## 执行路线（可选 · 多角色）

1. `pm` → PRD / 命令面 / 保护规则 → 用户确认
2. `rd-infra` → worktree 脚本 + ensure 解析 + 用例 80 → 自测绿
3. `qa` → create/list/remove/脏保护 + 静态 → 放行
4. `pm` 验收 → `rd-infra` 合并 → 合并闸门
