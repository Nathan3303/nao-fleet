# 修复说明 · T757（内容审计收口：模板索引 / start 下一步旧路径 / pm-routing 旧路径）

- 状态：已定稿 · 更新：2027-01-01 · Owner：rd-infra
- 指针：`kickoff.md` · `repro.md`（本单为内容审计收口，复现见 `kickoff.md` 与下方证据）

## 现象

内容审计发现三处过期/无引用内容：① `.agents/templates/README.md` 缺 `nao-fleet/` 分类节，`epic.md.example` 等任务层模板无索引；② `.agents/scripts/fleet/lib/ensure.sh` 的 `start` 下一步提示写死 `docs/tasks-state.md`，新布局（`.nao-fleet/task-idx.md`）下提示指错台账；③ `.agents/skills/pm-routing.md` 仍写旧 `docs/prds` 路径。

## 复现

- 步骤/命令与真实输出见同目录 `kickoff.md`；最小条件：新布局仓（存在 `.nao-fleet/task-idx.md`）执行 `nao-fleet.sh start` 时提示仍指向 `docs/tasks-state.md`。
- 另：main 基线在 T756 回填 `product.md` 已发布版本为 `0.69.0` 后，case61（T747/T749/T755）与 case98（AC4 product npm 版本）仍断言 `0.68.0`，导致本单要求实跑的 `--case 61` / `98` 基线即红；本次仅同步测试期望到 `0.69.0`（不改 product/版本/历史）。

## 根因

- 模板索引按落点分类维护，`nao-fleet/` 目录落地时漏补索引节，`epic.md.example` 未被 README 引用。
- `cmd_start` 两处下一步提示直接打印固定字面量 `docs/tasks-state.md`，未使用 `core.sh` 已算出的 `TASKS_LAYOUT` / `TASKS_STATE`。
- `pm-routing.md` 的 PM 可自做调研条款停留在旧 `docs/prds` 口径。
- 旧测试未随 T756 产品基线同步，属既有 stale assertion。

## 改动点

- `.agents/templates/README.md`：新增 `## nao-fleet/（任务层 .nao-fleet/）` 分类节，列出全部 8 个模板（`brief.md.example`、`config.yaml.example`、`deps.md.example`、`epic.md.example`、`notes.md.example`、`README.md.example`、`task-archive.md.example`、`task-idx.md.example`）及用途/何时用；`epic.md.example` 成为被引用，不删模板。
- `.agents/scripts/fleet/lib/ensure.sh:653-659,688,694`：`cmd_start` 用 `TASKS_STATE` 计算 `tasks_display`；`TASKS_LAYOUT=nao-fleet` 时相对化为 `.nao-fleet/task-idx.md`（不输出绝对家目录路径），legacy 保持 `docs/tasks-state.md`；不新增函数（functions.txt 不变）。
- `.agents/skills/pm-routing.md:24`：改为 `.nao-fleet/tasks/`（PRD/ADR/设计/报告）· `.nao-fleet/task-idx.md`（任务/讨论索引）· 项目既有决策文档（如 `docs/adr/`）按需。
- `tests/t4/cases/68-start-command.sh`：夹具补新布局 `.nao-fleet/task-idx.md`，AC1 断言下一步提示 `.nao-fleet/task-idx.md`；新增 AC2b legacy 断言（移走索引后提示回落 `docs/tasks-state.md`），不弱化其它断言。
- `tests/t4/cases/61-rule-carriers.sh`：新增 T757 静态扫描（README nao-fleet 节与 8 模板行 / ensure.sh 按 layout 且无写死旧串 / pm-routing 无 `docs/prds`）+ 三条变异（删 README epic 行 / 恢复 pm-routing `docs/prds` / 恢复 ensure 写死旧提示，均必红并还原）；同步 T747/T749/T755 对 product 已发布版本断言 `0.68.0 → 0.69.0`。
- `tests/t4/cases/98-taste.sh:366`：同步 AC4 product npm 版本期望 `0.68.0 → 0.69.0`。

## 为何不改别处

- 不删 `epic.md.example`、不改其它模板/脚本/角色卡/文档站/product/版本/历史与 legacy 说明：按派单范围只收口三处内容与必要测试断言。
- ensure.sh 不新增函数、不改 start 其它行为：用 `cmd_start` 内联变量，保持 `functions=384` 与 `files=145`。
- 不新增依赖、不发布、不跑全量。

## 回归证据

- 先红后绿（变异，case61）：临时副本删 README `epic.md.example` 行 ⇒ `templates/README.md:缺模板(epic.md.example)`；追加 `docs/prds` ⇒ `pm-routing.md:旧路径(docs/prds)`；追加写死 `docs/tasks-state.md` ⇒ `ensure.sh:写死旧路径`；三条均还原后复绿。
- 新/旧布局（case68）：新布局夹具断言 `下一步：读 .nao-fleet/task-idx.md`；legacy 夹具断言 `下一步：读 docs/tasks-state.md`；均 PASS。
- 门禁实跑：
  - `bash .agents/scripts/nao-fleet.sh check` → rc=0，`check: OK · roles=7 · files=145`
  - `npm run check:agents` → rc=0
  - `bash tests/t4/run.sh --case 68` → PASS（SKIP=0 · DEGRADE=0 · NOTE=0）
  - `bash tests/t4/run.sh --case 61` → PASS（含 T757 真仓/基线/三条变异全 PASS）
  - `bash tests/t4/run.sh --case 06` → PASS（SKIP=0 · DEGRADE=0 · NOTE=2，files=145 / functions=384 / 例数 87 守恒）
  - `bash tests/t4/run.sh --case 42` → PASS
  - `bash tests/t4/run.sh --case 98` → PASS（AC4 product npm 版本同步 0.69.0）

## 回滚与影响面

- 回滚方式：`git revert` 本提交。
- 影响面：`templates/README.md`（仅文档索引）、`ensure.sh` 的 `start` 下一步提示文案路径（新布局输出 `.nao-fleet/task-idx.md`，legacy 输出 `docs/tasks-state.md`，行为语义不变）、`pm-routing.md` 调研口径、测试 68/61/98；无数据迁移与兼容破坏。
