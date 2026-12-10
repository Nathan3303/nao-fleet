# PRD · 任务模型收敛与 `.nao-fleet` 任务层（T645）

- 任务：T645（Issue [#414](https://github.com/Nathan3303/nao-fleet/issues/414)）· 分支 `feat/645-task-model` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：把任务/批次/讨论拆成 `T`/`E`/`D`；新增 `.nao-fleet/` 任务层，索引一行一条，描述进实体目录。
- **给谁**：维护者、下游项目、后续 worktree。
- **成功标准**：新布局可校验、可查询；旧 `docs/` legacy 继续可跑；开工卡有可选执行路线。
- **不做什么**：不迁移历史 docs；不实现 worktree；不引入数据库。

## 一、问题证据

- 「批次索引」每行其实是一个任务；T612 叫「批次」只是包了几件事。
- 任务目录塞进 `docs/`，与项目产品文档混住；下游项目被 T6xx 目录污染。
- 索引里混接续快照/纪律/待办；一行索引被正文淹没。
- T 号无分配器；下游可能继承上游号。
- 开工卡只有角色链，没有阶段/并行/闸门顺序。

## 二、目标指标

- `.nao-fleet/`：`README.md`（layout 1）、`task-idx.md`（三段一行）、`task-archive.md`、`tasks/`、`epics/`、`discussions/`、`local/`。
- `T/E/D` 前缀独立编号；完整 ID 唯一；`E645` 与 `T645` 可共存。
- `check`：新布局校验 + legacy 兼容 + 双根警告。
- `init`：生成骨架；`local/` gitignore。
- 开工卡可选执行路线：阶段/角色/产出/闸门；不打卡。

## 三、范围 / 非范围

- **范围内**：`.nao-fleet` 契约/模板/解析/校验/`init`；开工卡可选 Roadmap；用例 79。
- **非范围**：历史 docs 迁移（T646）；本仓新任务切换（T646）；worktree（T647）。
- **非范围**：改任务闸门/回执语义；仅改路径与索引形态。

## 四、用户场景

- **维护者**：`task-idx.md` 一行看全活跃任务；描述进目录。
- **下游项目**：`init` 生成 `.nao-fleet`，不碰 `docs/`。
- **PM**：按 Epic 子任务与依赖派活；按回执更新状态。
- **未来 worktree**：task_id ↔ 目录 ↔ 分支稳定。

## 五、业务规则

- **索引只做索引**：一行一条，字段固定；正文进实体目录。
- **单写者**：`task-idx.md` 状态/owner/branch 只由 PM 更新；角色不改索引、不打卡。
- **编号**：每前缀本地序列；完整 ID 唯一；归档不复用；跨仓 `repo#T645`。
- **双根**：`.nao-fleet/task-idx.md` 存在 ⇒ 新布局优先；`docs/` legacy 只读并 warn。
- **开工卡 Roadmap**：可选段，不改 10 字段；一行一阶段；不写状态/勾选。

## 六、NFRs

- 零网络；零新依赖（awk/shell）。
- 无 `.nao-fleet` ⇒ 行为与改动前一致。
- 索引解析严格：坏行 `文件:行` 报错。
- 可回滚：删 `.nao-fleet` 即回 legacy。

## 七、AC

### 主路径

- **AC1**：Given 新布局 fixture，When `check`，Then rc=0 且索引↔目录一致。
- **AC2**：Given `task-idx.md`，When `tasks status`，Then 输出活跃任务一行一条。
- **AC3**：Given `init`，When 运行，Then 生成骨架且 `.nao-fleet/local/` 被 gitignore。
- **AC4**：Given 多角色开工卡，When 含执行路线，Then 阶段/角色/产出/闸门可读。

### 负向闭环

- **AC5**：Given 幽灵索引行，When check，Then 必红并点名。
- **AC6**：Given 重复完整 ID，When check，Then 必红。
- **AC7**：Given 目录无索引行，When check，Then 必红。
- **AC8**：Given Epic 引用不存在的 T，When check，Then 必红。

### 异常

- **AC9**：Given 索引语法坏行，When 解析，Then `文件:行` 报错。
- **AC10**：Given 双根并存，When check，Then warn 且新根优先。

### 边界

- **AC11**：Given 无 `.nao-fleet`，When check/tasks，Then legacy 行为不变。
- **AC12**：Given 可选 Roadmap 缺省，When cases/54，Then 10 字段仍守恒。

### 设计一致性

- **AC13**：Given `check`，When 跑，Then `.agents` 文件数/函数数与清单同步。
- **AC14**：Given `cases/79`，When 跑，Then 覆盖解析/校验/init/Roadmap。

## 八、上线闭环

- **发布节奏**：MINOR（新布局，默认 legacy 兼容）。
- **回滚**：删 `.nao-fleet/`；或回退 PR。
- **台账 / 索引**：本目录 + `docs/README.md` + `docs/tasks-state.md`。

## 九、变更治理

- **谁定**：PM 定布局/编号/索引；RD 实现；QA 复核双根与 legacy。
- **怎么改**：新增实体/字段先改本 PRD + 解析器 + 用例；未知顶层目录拒绝。
- **ADR**：本 PRD 即决策记录；后续结构变更走 layout 版本。
