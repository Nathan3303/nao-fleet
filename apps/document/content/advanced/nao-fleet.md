---
title: 任务目录 .nao-fleet
description: 舰队任务文档放 .nao-fleet/task-idx.md 与 tasks/epics/discussions，不再污染项目 docs。
---

# 任务目录 `.nao-fleet`

新任务的文档不再写进项目 `docs/`，统一放仓库根 `.nao-fleet/`，随 Git 提交。项目自己的产品文档仍留在 `docs/`。

```text
.nao-fleet/
├── task-idx.md          # 活跃索引：Tasks / Epics / Discussions，一行一条
├── task-archive.md      # 已完成索引，一行一条
├── tasks/T<号>-<slug>/  # 任务产物
├── epics/E<号>-<slug>/  # Epic：目标 / 子任务 / 依赖 / 发布归属
├── discussions/D<号>-<slug>/  # 待立项讨论
└── local/               # 本机状态（worktree 映射 / sidecar），gitignore
```

## 索引

一行一条，描述性正文进各自目录：

```text
- T645 · 任务模型收敛 · 进行中 · pm · feat/645-task-model · tasks/T645-task-model/
```

- `T` 任务、`E` Epic、`D` 讨论；编号按前缀独立，完整 ID 唯一。
- 状态/负责人/分支只由 PM 更新；角色完成发回执，不在索引上打卡。
- 完成后从 `task-idx.md` 移到 `task-archive.md`，只留一行。

## 任务目录放什么

- `kickoff.md`（必需）
- `prd.md`（feat/docs）
- `impl-<role>.md` + `qa-verify.md`（交付前）
- `adr-*.md`、`research.md`、`cases.md`、`design.md`、`followups.md`、`review.md`
- `release-notes-v*.md`（发版归属任务）

## 开工卡执行路线

多角色任务在 `kickoff.md` 加可选段：

```markdown
## 执行路线（可选 · 多角色）

1. `pm` → PRD / AC / 开工卡 → 用户确认
2. `arch-designer` → 契约 / ADR → PM 接受
3. `rd-fe` + `rd-be`（并行）→ 实现 + 自测 → 自测绿
4. `qa` → qa-verify.md → AC 全过
5. `pm` 验收 → `rd-infra` 合并 → 合并闸门
```

不写状态、不打勾；状态只在 `task-idx.md`。Epic 的 `roadmap.md` 管任务之间，任务执行路线管一个任务内的角色阶段。

## 兼容

旧仓没有 `.nao-fleet/` 时继续用 `docs/tasks-state.md`；两者并存时 `.nao-fleet` 优先，旧文件只读。
