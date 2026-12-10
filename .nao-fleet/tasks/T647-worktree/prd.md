# PRD · worktree 任务工作区（T647）

- 任务：T647（Issue [#420](https://github.com/Nathan3303/nao-fleet/issues/420)）· 分支 `feat/647-worktree` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：给任务一个独立 git worktree，`ensure <角色> --task <T>` 自动在 worktree 里拉起；提供 create/list/path/remove。
- **给谁**：需要并行任务的 PM/RD；后续多任务工作流。
- **成功标准**：worktree 与 task 一一对应；sidecar 本地化；ensure cwd 正确；删除有保护。
- **不做什么**：不建 UI；不自动 setup 依赖；不做合并队列。

## 一、问题证据

- 同仓多任务并行会互相改文件；当前 ensure 只有仓/任务元数据，没有任务级工作区。
- 手动 `git worktree` 后路径靠人记，ensure 仍落主仓；状态/验收易串。

## 二、目标指标

- `nao-worktree.sh create/list/path/remove`。
- sidecar `.nao-fleet/local/worktrees.tsv`（gitignored）。
- 默认路径 `$NAO_FLEET_META_DIR/nao-fleet/worktrees/<repo-key>/<task>`。
- `ensure --task` 自动 cwd；无 worktree 回落主仓。
- 删除脏 worktree 拒绝；`--force` 明确删除。

## 三、范围 / 非范围

- **范围内**：git worktree 生命周期、sidecar、ensure 解析、文档、用例 80。
- **非范围**：setup/shared dirs/include（后续）、合并队列、Orca 适配。
- **非范围**：自动 fetch/rebase；不替用户解决依赖安装。

## 四、用户场景

- **PM**：`worktree create T647`，然后 `ensure rd-be --task T647`。
- **RD**：在 worktree 改代码，回执带 commit。
- **QA**：同一 worktree 跑验收。
- **清理**：合并后 `worktree remove T647`；脏目录拒绝。

## 五、业务规则

- **任务级**：一个 T 一个 worktree；不按角色拆。
- **失败早**：未知任务/路径占用/分支存在/git 不可用 ⇒ 建任何会话前报错。
- **本地状态**：worktree 路径只进 sidecar，不进索引/Git。
- **不静默**：ensure 找不到 worktree 时回落主仓（兼容），但不声称已隔离。
- **删除保护**：脏 worktree 默认拒绝；`--force` 才删。

## 六、NFRs

- 零网络；只调用本地 git。
- 无 worktree 时 ensure 行为不变。
- sidecar 损坏/缺失 fail loud。

## 七、AC

### 主路径

- **AC1**：Given 活跃任务，When create，Then 生成 worktree + 分支 + sidecar。
- **AC2**：Given 已创建，When list/path，Then 输出路径与分支。
- **AC3**：Given ensure --task，When worktree 存在，Then cwd 指向 worktree。
- **AC4**：Given remove，When 干净，Then 目录与记录消失。

### 负向闭环

- **AC5**：Given 未知任务，When create，Then rc≠0。
- **AC6**：Given 重复 create，When 运行，Then rc≠0 且不重复建。
- **AC7**：Given 脏 worktree，When remove，Then 拒绝；`--force` 才删。

### 异常

- **AC8**：Given 非 git 仓，When create，Then fail loud。
- **AC9**：Given sidecar 缺失，When ensure --task，Then 回落主仓（不阻塞）。

### 边界

- **AC10**：Given 无 --task，When ensure，Then 行为不变。
- **AC11**：Given `.nao-fleet/local/`，When git status，Then 不出现。

### 设计一致性

- **AC12**：Given `check`，When 跑，Then rc=0；`.agents` 文件数/函数数同步。
- **AC13**：Given `cases/80`，When 跑，Then 覆盖 create/list/remove/脏保护/ensure 静态。

## 八、上线闭环

- **发布节奏**：MINOR（新增任务工作区命令）。
- **回滚**：删 sidecar/目录；`git worktree remove`；代码回退。
- **台账 / 索引**：`.nao-fleet/task-idx.md` + 本目录。

## 九、变更治理

- **谁定**：PM 定路径/保护；RD 实现；QA 复核。
- **怎么改**：新增字段先改 sidecar/命令/用例；路径默认不轻易变。
- **ADR**：不需要 —— 方案在 T645/T647 文档中定界。
