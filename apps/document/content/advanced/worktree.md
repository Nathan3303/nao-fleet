---
title: worktree 任务工作区
description: 用 nao-worktree.sh 给任务开独立 git worktree；ensure --task 自动进入。
---

# worktree 任务工作区

同一仓并行多个任务时，用 git worktree 给每个任务一份独立目录；`ensure --task` 会自动把角色会话放进对应 worktree。

## 命令

```bash
bash .agents/scripts/nao-worktree.sh create T647
bash .agents/scripts/nao-worktree.sh list
bash .agents/scripts/nao-worktree.sh path T647
bash .agents/scripts/nao-worktree.sh remove T647
```

- `create`：默认分支 `feat/<编号>-<slug>`，base 优先 `origin/main`，否则 `main`/`HEAD`。
- 路径默认 `$NAO_FLEET_META_DIR/nao-fleet/worktrees/<repo-key>/<task>`，不写进仓库。
- `remove`：脏 worktree 默认拒绝；`--force` 才删。
- 记录在 `.nao-fleet/local/worktrees.tsv`（gitignored）。

## 和 ensure 配合

```bash
bash .agents/scripts/nao-worktree.sh create T647
.pi/nao-fleet.sh ensure rd-be --task T647
```

- 有 worktree ⇒ 角色 cwd 指向该目录。
- 无 worktree ⇒ 回落主仓（兼容），不会假装已隔离。
- 显式 `@repo` 优先于 worktree。

## 边界

- 不自动 `fetch`/`rebase`；base 由你决定。
- 不自动安装依赖；新 worktree 是干净 checkout，需要自己的 `node_modules` 等。
- 一个任务一个 worktree；任务内多角色共享它，按文件范围分工。
