---
name: nao-fleet-task-runtime
description: 当需要操作 NaoFleet 的任务运行层时加载：读取任务 brief/memory、检查依赖、创建或清理 worktree、派发任务会话、恢复现场、查看 audit 日志和操作合并队列。PM 与角色角色都按本协议操作，避免记错命令或破坏任务现场。
---

# NaoFleet 任务运行层

先读 `.nao-fleet/task-idx.md` 与任务目录，再执行命令。**任务号、状态、分支、负责人以台账为准，不凭聊天记录猜测。**

## 何时加载

- PM 要接续任务、查依赖、派 `--task` 会话、恢复断点或操作合并队列。
- 角色要进入任务工作区、查看任务上下文、交任务前核对任务现场。
- 用户说“这个任务做到哪了 / 为什么被卡住 / 恢复一下 / 收掉工作区”。

## 任务现场入口

| 目的 | 命令 / 文件 |
| --- | --- |
| 看任务上下文 | `.pi/nao-fleet.sh tasks brief <T>` |
| 看/校验结构化记忆 | `.pi/nao-fleet.sh tasks memory <T>` · `--check` |
| 查依赖就绪 | `.pi/nao-fleet.sh tasks ready` / `tasks blocked`（`--json` 机读 schema:1，含 workflow/blocking） |
| 看会话与工作区 | `.pi/nao-fleet.sh status` |
| 看任务记录 | `.pi/nao-fleet.sh logs --audit --task <T>` |
| 派任务会话 | `.pi/nao-fleet.sh ensure <角色> --task <T>` |
| 恢复最近会话 | `.pi/nao-fleet.sh ensure --resume --task <T> <角色>` |
| 收任务会话 | `.pi/nao-fleet.sh close --task <T> <角色>` |
| 合并队列 | `.pi/nao-fleet.sh tasks land ...` |

## 工作区（worktree）

```bash
bash .agents/scripts/nao-worktree.sh create T647
bash .agents/scripts/nao-worktree.sh setup T647
bash .agents/scripts/nao-worktree.sh list
bash .agents/scripts/nao-worktree.sh path T647
bash .agents/scripts/nao-worktree.sh remove T647
.pi/nao-fleet.sh cleanup --worktrees
```

- `create` 建任务分支与独立目录；`setup` 按 `.nao-fleet/config.yaml` 的 `worktree.setup/shared_dirs/include` 初始化，可重复执行。
- `ensure --task` 有 worktree 就进 worktree；没有则回落主仓并明确告知，不假装隔离。
- 脏 worktree 默认拒绝删除；`--force` 必须先得到用户明确确认，不静默强删。
- 记录在 `.nao-fleet/local/worktrees.tsv`（本机状态，不提交）。

## 依赖与合并队列

- `deps.md`：`- blocked-by: T…` / `- blocks: T…`；未知依赖或环由 `check` 报错。
- 任务只有处于 **待验收** 才能进入 `tasks land <T>`；队列一次只放行一个 active。
- `tasks land --next` 取下一个，`--done <T>` / `--fail <T> [原因]` 收尾；它**不执行 git merge，也不替代 PM 验收**。
- `beforeLand/afterLand` hook 失败会阻断并写入 `.nao-fleet/local/hooks.log`；不要绕过失败。

## 恢复判断

1. 先看 `status` 和 `.nao-fleet/task-idx.md`，确认任务还在活跃台账。
2. 再看 `tasks brief <T>` 与 `tasks memory <T> --check`，确认目标/决策/下一步齐全。
3. `logs --audit --task <T>` 查最近事件；记录过期或无记录时就明说，不能编造。
4. 需要继续同一角色时用 `ensure --resume --task <T> <角色>`；无记录/多目标会报错，按报错处理后走新会话 `ensure --task`。
5. 任务收尾：先 PM 验收，再关闭派生会话、按需 `cleanup --worktrees`，最后更新 `task-idx.md` 并归档。

## 红线

- 只有 PM 更新 `task-idx.md` 的状态/负责人/分支；角色只交回执，不在索引上打卡。
- 不伪造 brief/memory/audit 结果；命令失败就保留失败语义。
- 不随便 `--force` 删除工作区或会话；不把合并队列当 git merge 工具。
- 操作完成后再跑一次 `.pi/nao-fleet.sh check`（若改了任务索引/依赖）。
