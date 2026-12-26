# `.nao-fleet` 任务层（layout 1）

> 本目录只放舰队的任务/Epic/讨论文档，随 Git 提交；项目自己的 `docs/` 不受影响。
> 契约正文：本文件。结构变更必须升 `layout` 并提供迁移；新增顶层目录需同批改 `check`。

## 目录

- `task-idx.md`：唯一索引，三段（Tasks / Epics / Discussions），一行一条；顶部另有「PM 接续快照」区（引用块 `>` 承载，不参与索引解析，重开会话先读，骨架见 `$NAO_SKILLS/.agents/templates/project/tasks-state.md.example`）。
- `task-archive.md`：已合并/已关闭/已发布索引，一行一条。
- `tasks/T<数字>-<slug>/`：任务产物。
- `epics/E<数字>-<slug>/`：Epic（只做聚合，不写代码）。
- `discussions/D<数字>-<slug>/`：待立项/方案讨论。
- `local/`：本机状态（worktree 映射、会话 sidecar、临时），**gitignore**。

## 索引语法

每行固定 6 段，用 ` · ` 分隔：

```text
- T645 · 任务模型收敛 · 进行中 · pm · feat/645-task-model · tasks/T645-task-model/
```

`task-archive.md` 5 段：

```text
- T645 · 任务模型收敛 · 已合并 · 2026-12-10 · tasks/T645-task-model/
```

- 标题只写短名；背景、结论、AC 一律进实体目录。
- 状态：T = 待开工/进行中/待验收/已合并/已发布/已关闭；E = 进行中/已完成/已取消；D = open/decided/promoted/dropped。
- 分支无则写 `—`。
- 完整 ID 唯一；`T645` 与 `E645` 可共存；编号归档不复用。

## 文件分工

- `tasks/.../kickoff.md`：开工卡（必需）。
- `tasks/.../deps.md`：任务依赖（可选；`blocked-by` / `blocks`，`tasks ready` / `blocked` 读取）。
- `tasks/.../prd.md`：仅当任务 `workflow.txt` 声明类型的 `artifacts` 含 `prd.md` 时必需（如 `feat`/`refactor`；`docs`/`chore` 不含，`tasks brief` 不要求；未声明/未知类型保持旧口径要求 `prd.md`）。`tasks brief` 只要求启动期产物（`artifacts` ∩ {`kickoff.md`, `prd.md`, `notes.md`, `research.md`}）；`qa-verify.md`/`fix-note.md` 等完成期产物由 `workbench acceptance`/`stale` 的 workflow 契约节按完整 `artifacts` 核对。
- `tasks/.../roadmap.md`：复杂多阶段任务可选；简单多角色任务写在 kickoff 的可选「执行路线」。
- `tasks/.../impl-<role>.md` + `qa-verify.md`：交付前必需。
- `tasks/.../adr-*.md` / `research.md` / `cases.md` / `design.md` / `followups.md` / `review.md`：按需。
- `epics/.../epic.md`：目标/非目标/指标/子任务/依赖/发布归属。
- `discussions/.../notes.md`：背景/选项/倾向/未决；决策后升级为 T/E 或标 decided/dropped。

## 单写者

`task-idx.md` 的状态/负责人/分支只由 PM 更新。角色完成时发回执，不在索引或开工卡上打勾。

## 父目录 / 多仓任务根

默认任务根是调用方仓根下的 `.nao-fleet/`。在父目录或跨仓场景用 `NAO_TASKS_ROOT=/路径/.nao-fleet` 显式指定，**不自动向上查找**，避免误把上级目录当舰队。
