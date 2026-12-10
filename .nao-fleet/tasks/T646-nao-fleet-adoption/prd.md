# PRD · 本仓切换 `.nao-fleet`（T646）

- 任务：T646（Issue [#416](https://github.com/Nathan3303/nao-fleet/issues/416)）· 分支 `feat/646-nao-fleet-adoption` · 类型：docs+迁移
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：本仓建立 `.nao-fleet/`，迁入进行中的 T644/T645，T646 作为新布局首个任务；冻结 `docs/` 任务表。
- **给谁**：维护者、下游项目、后续 worktree。
- **成功标准**：`check` 新索引通过；`tasks status` 看到 T644/T645/T646；历史 docs 不搬不改。
- **不做什么**：不搬历史 prds/reports/adr/releases；不改产品文档；不实现 worktree。

## 一、问题证据

- T645 已提供解析/校验，但本仓仍是 legacy `docs/`；新任务无落点。
- 旧活跃 T644/T645 在 docs，`tasks status` 新布局下不可见。
- 指针仍写 `docs/tasks-state.md`，新会话会继续写旧文件。

## 二、目标指标

- `.nao-fleet/`：README、task-idx（3 个活跃任务）、task-archive、tasks/epics/discussions/local。
- `docs/` 任务表冻结：历史任务行保留，T644/T645 行移除（目录已迁）。
- `docs/tasks-state.md` 冻结：不再有活跃任务，顶部注明 legacy。
- 指针替换：`.agents/{prompts,common,skills,checklists}`、`AGENTS.md`、README/INSTALL。
- 文档站/INSTALL 新增 `.nao-fleet` 说明。

## 三、范围 / 非范围

- **范围内**：本仓骨架/迁移/index/冻结/指针/文档；legacy 兼容。
- **非范围**：历史 docs 迁移；`docs/prds|reports|adr|releases` 改名；worktree。

## 四、用户场景

- **维护者**：打开 `.nao-fleet/task-idx.md` 看全部活跃任务。
- **新会话**：角色卡指向 `.nao-fleet/task-idx.md`，不再写 docs。
- **下游**：`init` 已生成 `.nao-fleet`，本项目是样板。

## 五、业务规则

- **单写者**：`task-idx.md` 只由 PM 更新；角色发回执，不打卡。
- **历史冻结**：`docs/` 历史任务目录、版本、ADR 不改；只移除已迁活跃任务行。
- **新根优先**：`.nao-fleet/task-idx.md` 存在时，legacy `docs/tasks-state.md` 只读。
- **不双写**：T644/T645 迁入后，docs 中不再有对应目录/活跃行。

## 六、NFRs

- 零网络；迁移只移动目录 + 改索引。
- 可回滚：`git revert` 本 PR 即回 docs 布局。
- 链接不制造新历史：文档站/INSTALL 只新增说明。

## 七、AC

### 主路径

- **AC1**：Given 本仓，When `check`，Then rc=0 且新索引校验通过。
- **AC2**：Given `tasks status`，When 运行，Then 列出 T644/T645/T646。
- **AC3**：Given `docs/README`，When 查看任务段，Then 无 T644/T645 行，且有冻结说明。
- **AC4**：Given 角色卡/清单，When grep `docs/tasks-state`，Then 只出现在 legacy 说明/测试夹具。

### 负向闭环

- **AC5**：Given 新索引缺目录，When check，Then rc=1。
- **AC6**：Given docs 任务表新增行，When check docs 索引，Then 不再要求（历史冻结），但新索引必须登记。

### 异常

- **AC7**：Given 双根并存，When `tasks status`，Then 只读新根且不修改 docs。
- **AC8**：Given 旧仓无 `.nao-fleet`，When check/tasks，Then legacy 行为不变。

### 边界

- **AC9**：Given 历史 `docs/T*` 目录，When 迁移，Then 不移动、不改名。
- **AC10**：Given `.gitignore`，When init/迁移，Then 只忽略 `.nao-fleet/local/`。

### 设计一致性

- **AC11**：Given 文档站，When build，Then 新页面/链接通过。
- **AC12**：Given `cases/79/80`，When 跑，Then 覆盖迁移与冻结。

## 八、上线闭环

- **发布节奏**：MINOR（布局切换，legacy 兼容）。
- **回滚**：revert 本 PR；或 `git mv` 回 docs 并恢复索引。
- **台账 / 索引**：`.nao-fleet/task-idx.md` + 本目录。

## 九、变更治理

- **谁定**：PM 定迁移/冻结；RD 执行；QA 复核双根与链接。
- **怎么改**：新增任务只进 `.nao-fleet`；历史 docs 不再追加。
- **ADR**：T645 方案即决策；本任务只执行迁移。
