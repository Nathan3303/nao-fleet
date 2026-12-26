# PRD · workbench 参考页 + stale 扫 D 讨论 + check 快照提醒

- 任务：**T712**（Issue [#540](https://github.com/Nathan3303/nao-fleet/issues/540)）· 分支 `feat/540-workbench-ref-stale-d` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：对话结论（2026-12-26 用户「继续迭代」→ 推荐 A+B（C 顺带）→「按推荐走」）

## TL;DR

- **做什么**：① 文档站新增「PM 工作台命令」参考页（`workbench` 五模式：`acceptance [--json]`、`stale [--all]`、`release prep|verify`、`draft issue|kickoff|dispatch`；用途、退出码、状态标记、示例），加侧栏与 README/05-task-runtime 互链，用户视角；② `workbench stale` 本地巡检增加 D 讨论扫描：`.nao-fleet/discussions/D*/` 下状态 `open` 的讨论缺 artifacts 或缺 iteration gate 证据 → 列入候选修补项（复用 `acceptance D<n>` 规则；`decided`/`promoted`/`dropped` 不报）；`--all` 复用同一本地函数自动生效；③ `check` 增 warn-only 探针：存在在办任务（`task-idx.md` Tasks 有行）但顶部「PM 接续快照」区缺「当前阶段」行或值为空/占位时提示一句（不计 warn、不改 rc）。补针对性回归用例。
- **给谁**：使用 `workbench` 的 PM 与用户；维护者。
- **成功标准**：参考页可查且与实现逐字一致；stale 在本仓（D3 decided）无新增噪音，在临时 open 讨论缺 research 的夹具上列出候选修补项；check 探针在缺失/空快照夹具上提示且 rc 保持 0；既有用例不回归。
- **不做什么**：不改 `acceptance`/`release`/`draft` 行为；不让 `stale` 跨仓调 gh（`--all` 仍只读本地）；不改 `docs`/`chore` workflow 定义；不动历史讨论正文（D3 已 decided）。

## 五、业务规则

- 参考页放文档站参考手册组（页面路径 RD 按现有结构定，侧栏「参考手册」组加入），内容按用户视角与 `$NAO_SKILLS` 路径；不写内部编号；表格可用但默认列表承载。
- stale 的 D 讨论判定与 `acceptance D<n>` 同源（可复用其函数）：缺 `notes.md`/`research.md` 或 iteration 三 gate 证据未核 → `findings` 一行 `<D编号>\t<说明>`；只扫 `状态：open`（读 notes.md 头部状态行）；无 discussions 目录零输出；不改变 stale 既有输出节/rc。
- check 探针属 warn-only（同 PRD 结构 warn-only 口径：不计 warn、不改 rc、`-v` 可看明细）；判定：`task-idx.md` Tasks 段有任务行（非空）且快照区缺失或「当前阶段」字段缺失/为空 ⇒ 提示；Tasks 为空（空闲）不提示。
- 新增/改动函数须同步 `.agents/scripts/fleet/functions.txt`（如适用）并选用例；回归用例放既有 `tests/t4/cases/94-workbench.sh`（B）与 check 相关用例（C，如无合适则 94 内或最小新增）。

## 七、AC

验证接缝候选：`tests/t4/run.sh --case 94`（workbench）+ check 相关用例 + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 文档站，When 打开参考页，Then 列出 workbench 五模式用法/退出码/状态标记（✅/❌/未核/无记录）与示例（含 `acceptance --json` schema:1 字段、`stale --all`、`release prep/verify`、三种 `draft`）；侧栏可见；README 与 05-task-runtime 互链；user-view-check rc=0。

### 异常

- **AC2**：Given 临时仓有 open 讨论缺 `research.md`（或 iteration gate 未核），When `workbench stale`，Then 候选修补项点名该 D 缺产物/未核；Given 讨论为 `decided`（如本仓 D3），Then 不报；`--all` 各仓本地 stale 同样生效；`tests/t4/run.sh --case 94` PASS。

### 边界

- **AC3**：Given `task-idx.md` Tasks 非空且快照「当前阶段」缺失/为空，When `check`，Then 输出 warn-only 提示且 rc=0（不计 warn）；Given Tasks 为空（空闲）或快照齐全，Then 不提示；用例覆盖（含失败演练/变异）。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / 文档站 `build`·`check:links` / `user-view-check` / 目标用例（94、check 相关、62），Then 全部 rc=0（全量 `npm test` 归发版前）。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 参考页/文档与实际命令输出逐字一致（含 `-h`/JSON 字段）；PR 正文含「文档同步」节与 `Closes #540`；归档行随本 PR（PM 合前提交）。

## 八、上线闭环

- **发布节奏**：PATCH（文档 + 工作台小增强）→ 攒批后再发版。
- **回滚**：revert 本 PR 即可（无数据迁移）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；细节由 RD 按实现对齐后在 PR 说明。
- **怎么改**：后续改动走新任务 PR。
- **ADR**：不需要 —— 沿用既有 workbench/check 约定。
