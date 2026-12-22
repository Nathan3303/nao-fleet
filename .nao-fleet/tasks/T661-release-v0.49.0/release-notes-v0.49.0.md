# v0.49.0

- 版本：v0.49.0 · 发布日：2026-12-22 · 状态：已核验
- npm：`latest=0.49.0` · `dist.integrity = sha512-ku1a171TsWbrJYGYgqSct1Z1lHi5qof0mWhA4f+jygZ75wmPdwRVvViAINy/8RexWvRUTd3v/X6QqD52JYCpJw==`（与本地 tarball 逐字节一致）

## 本次更新

- **任务上下文包**：`tasks brief <T>` 输出固定字段，支持 `brief.md` 持久记录；`ensure --task` 自动注入。
- **任务依赖图**：`deps.md`（`blocked-by` / `blocks`）+ `tasks ready` / `tasks blocked`；未知/循环依赖接入 `check`。
- **Fleet outcome eval**：`tests/eval/run.sh` + 3 个端到端场景；缺证据不得 PASS，不改业务仓 HEAD。
- **worktree 生命周期**：`worktree` 配置（setup/shared_dirs/include）、`nao-worktree.sh setup/cleanup`、`status` 任务工作区节、`cleanup --worktrees`。
- **会话槽位扩容**：会话槽位由 2..9 扩到 2..99；旧 2..9 兼容。
- **恢复与续接**：`logs --audit` 审计摘要；`ensure --resume --task <T> <角色>` 恢复最近会话。
- **合并收尾队列**：`tasks land` 本地轻量队列，仅待验收任务可入队，串行 active、done/fail 留痕。
- **任务结构化记忆**：`tasks memory <T>` / `--check` 校验 brief 的决策/未决/下一步。
- 适用性说明：T658 由现有 config + `ensure --card` 覆盖关闭；T659 由现有 host 能力/就绪语义覆盖关闭；T660 由显式 `NAO_TASKS_ROOT` 覆盖关闭。

## 升级说明

- 怎么升级：
  ```bash
  pi install --local npm:nao-fleet@0.49.0
  pi update --extensions
  ```
- 需要做什么：
  - 可选在 `.nao-fleet/config.yaml` 增加 `worktree.setup/shared_dirs/include`。
  - 任务依赖写在任务目录 `deps.md`；任务交接可写 `brief.md`。
- 兼容性：旧 `.nao-fleet` 任务目录、2..9 会话名、旧 `docs/tasks-state.md` 继续兼容。

## 已知问题

- `tasks land` 目前只维护本地队列记录，不执行 git merge / PR 操作。
- 模板/角色卡 overlay 自定义另立需求。

## 技术细节（可略过）

- 任务：T650 任务上下文包 · T651 依赖图 · T652 outcome eval · T653 worktree 生命周期 · T654 槽位 2..99 · T655 恢复续接 · T656 合并队列 · T657 任务记忆 · T658–T660 关闭记录。
- 门禁：`check` rc=0；`npm run test:agents`；目标用例 06/28/40/44/62/78/79/80/81/82/83/84/85/86/87；全量 `npm test` 发布前 QA。
