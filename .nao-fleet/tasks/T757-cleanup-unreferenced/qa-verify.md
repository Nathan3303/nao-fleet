# QA 独立验收报告 · T757（清理无引用/过期内容：epic 模板索引 / start 下一步旧路径 / pm-routing 旧路径）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T757-cleanup-unreferenced/kickoff.md`（AC1–AC4）· `fix-note.md` · Issue #631 · PR #632
- 被测：分支 `fix/631-t757-cleanup-unreferenced` · 提交 `9785c83`（`9785c83b4397ba35c14410d9bfe9d48f09bc7b8e`）
- 派单范围：独立验收 AC1–AC4 + 目标门禁（`check` · `check:agents` · `--case 68/61/06/42/98`）· 不跑全量 · 不发布 · 不改功能代码/README/技能/测试/任务文件（除本报告）· 不删分支。

## 三身份与派单三段

- **三身份·可否**：**可验收（放行）** —— AC1–AC4 全部 PASS，目标门禁全 rc=0，无阻断缺陷。
- **三身份·范围外**：全量 87 例未跑（按派单红线，仅目标门禁）· 文档站 build/check:links 未跑（本单无文档站改动）· 发布/tag/合并/分支删除不在范围 · 视觉验收不适用（纯文本/脚本/测试改动）· 未改 `product.md`/版本/角色卡/历史/legacy 说明。
- **三身份·发现**（均非本单阻断、不改）：
  1. `tests/t4/cases/61`（T747/T749/T755）与 `98`（AC4）在 main 基线仍期望 `已发布 npm 版本：0.68.0`，而 T756 已把 `product.md` 回填 `0.69.0`（`git show main:.nao-fleet/product.md` 第 60 行 = `0.69.0`；main 的 case61 第 895/932/1138 行与 case98 第 366 行仍为 `0.68.0`）⇒ 本单仅将期望同步为 `0.69.0`（逐 token 替换，未删/弱化断言），合理且必要。
  2. `.agents/templates/README.md` 顶部总述「分类 = 模板产物的落点：`project/`…`task/`…`ui/`…」仍只列三类（既有措辞，未含 `domain/`、`nao-fleet/`、`discussion/`）—— 属既有文档瑕疵，非本单 AC 范围，未阻断。
  3. `ensure.sh` legacy 分支对**显式** `NAO_TASKS_STATE` 指向仓外绝对路径的极端场景不做相对化（默认 legacy `docs/tasks-state.md` 与默认/显式绝对的新布局路径均输出相对 `.nao-fleet/task-idx.md`）—— 边缘输入场景，非默认路径，记录为已知边界。
- **派单三段·数据通道**：`ensure.sh::cmd_start` 从 `core.sh` 计算的 `TASKS_STATE`/`TASKS_LAYOUT` 读取，内联变量 `tasks_display` 经 `printf '%s'` 输出（`ensure.sh:653-659,688,694`）；`pm-routing.md`/`templates/README.md` 为静态文本；测试通过夹具文件（`.nao-fleet/task-idx.md` 存在/移走）与整副本变异驱动，子 shell 实跑通过。
- **派单三段·各态断言**：新布局成功态（`下一步：读 .nao-fleet/task-idx.md`，case68 PASS）· legacy 态（`下一步：读 docs/tasks-state.md`，case68 AC2b PASS）· check 红态/失败有输出（rc≠0 + 摘要点名，零 spawn，PASS）· 幂等在线态（`start 档案已在线`，PASS）· 用法错误态（`start qa`/`start --card` rc≠0，PASS）· 无凭据/超时不适用（`start` 无网络/凭据依赖）。
- **派单三段·作用域+变异**：断言作用域为整行/字段级（如 case68 断言完整提示行、case61 `grep -qF` 精确 token/整行锚 `^## nao-fleet/` + 8 模板 token + 文件内无 `docs/prds`/无 `docs/tasks-state.md`）；**变异自证**（case61 实跑，3/3 必红+还原复绿）：A 删 README `epic.md.example` 行 ⇒ `templates/README.md:缺模板(epic.md.example)`；B 恢复 pm-routing `docs/prds` ⇒ `pm-routing.md:旧路径(docs/prds)`；C 恢复 ensure 写死旧提示 ⇒ `ensure.sh:写死旧路径`。正控 = 整副本基线必绿（`T757 夹具基线：整副本必绿` PASS）。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：`templates/README.md` 新增 `nao-fleet/` 分类节、列全 8 模板（含 `epic.md.example`）用途/何时用、不删模板、`files=145` 不变。
  - AC2：`ensure.sh` `cmd_start` 两处下一步提示按 `TASKS_LAYOUT` 输出相对路径（新布局 `.nao-fleet/task-idx.md` / legacy `docs/tasks-state.md`）、无写死 `docs/tasks-state.md` 残留、无新函数（functions=384）；case68 新布局 + legacy 断言、其它断言未弱化。
  - AC3：`pm-routing.md:24` 改当前决策留痕口径、无 `docs/prds` 残留、未误改历史/legacy 说明。
  - AC4：case61 T757 静态断言 + 3 变异、既有断言保留；case68/61/98 对 `product 0.69.0` 同步合理无漏；`check`/`check:agents`/目标 case 全 PASS；例数 87/functions 384 不变；diff 范围仅允许文件；未做分支修剪/删除；未跑全量/未发布。
- 不测什么：全量 87 例（派单红线不跑全量）；文档站 build/check:links（无 `apps/document` 改动）；发布/tag/合并/分支删除（范围外）；视觉验收（无 UI 呈现）。
- 风险评估：最高风险 = start 下一步路径在真实新布局仓仍输出旧台账或绝对路径，以及静态断言空转；缓解 = 实读 `core.sh` 布局判定 + case68 新/旧布局夹具双向实跑 + case61 三向变异必红+还原复绿 + 实跑 diff/范围核对。

## 视觉证据（UI 呈现类任务必填；非 UI 任务写「不适用：<理由>」）

- 不适用：本单改动为模板索引文档、shell 提示路径、技能文案与测试断言，无 UI 呈现变更。

## 分层对齐

- 单元/集成/端到端/夹具：本单为静态契约/文案与 shell 提示路径修复，由 T4 用例承担 —— case68（start 命令集成夹具，新布局/legacy/失败/幂等/用法边界）、case61（规则载体静态扫描 + T757 三向变异自证）、case06（契约与计数守恒：files=145 / functions=384 / 例数 87）、case42/98（设计循环契约 / Taste 回归）。
- 各态断言：见上「派单三段·各态断言」，均已实跑 PASS。

## 数据通道

- 见上「派单三段·数据通道」；另 `check` 读 `.agents/**` 文件与 `roles.yaml`，测试读真实仓库/temp 夹具文件与 `functions.txt`，均为文件/参数/退出码通道，子 shell 实跑通过。

## ① 跑了什么命令（逐字）

```bash
git status --short
git branch --show-current
git log -1 --format='%H %s'
git diff main...HEAD --stat
git diff main...HEAD --name-status
git diff main...HEAD -- .agents/templates/README.md .agents/scripts/fleet/lib/ensure.sh .agents/skills/pm-routing.md
git diff main...HEAD -- tests/t4/cases/68-start-command.sh tests/t4/cases/61-rule-carriers.sh tests/t4/cases/98-taste.sh
git diff main...HEAD -- .nao-fleet/task-idx.md
git show main:.nao-fleet/product.md | grep -n '已发布 npm 版本'
grep -rn '0\.68\.0' tests/t4/cases/*.sh
sed -n '45,75p' .agents/scripts/fleet/lib/core.sh
grep -n 'TASKS_STATE\|TASKS_LAYOUT' .agents/scripts/fleet/lib/core.sh .agents/scripts/fleet/lib/ensure.sh
grep -n 'docs/tasks-state.md\|task-idx.md' .agents/scripts/fleet/lib/ensure.sh
grep -rn 'docs/prds' .agents/skills/pm-routing.md
ls .agents/templates/nao-fleet/
git show main:tests/t4/cases/61-rule-carriers.sh | grep -n '0\.68\.0'
git show main:tests/t4/cases/98-taste.sh | grep -n '0\.68\.0'
export NAO_SKILLS="$PWD"
bash .agents/scripts/nao-fleet.sh check; echo "RC=$?"
npm run check:agents; echo "RC=$?"
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt
find .agents -type f | wc -l
for c in 68 61 06 42 98; do bash tests/t4/run.sh --case "$c"; done
git status --short
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=145`（`find .agents -type f | wc -l` → 145，一致）。
- `npm run check:agents`：rc=0（tsc 无错误）。
- `bash tests/t4/run.sh --list | tail -n +2 | wc -l` → **87**（例数不变）。
- `.agents/scripts/fleet/functions.txt` 有效清单行 `grep -vcE '^[[:space:]]*(#|$)'` → **384**（case06 三向守恒 PASS，functions 不变）。
- 目标用例（均实跑、各自独立 cache 清理）：
  - `--case 68`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` · PASS=24 · FAIL=0（含 `AC1 绿态：下一步提示（新布局读 .nao-fleet/task-idx.md）`、`AC2b legacy 布局：下一步提示读 docs/tasks-state.md`、幂等/失败零会话/用法守卫断言）。
  - `--case 61`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` · PASS=235 · FAIL=0（T757 真仓/夹具基线/变异 A/B/C 及还原全 PASS）。
  - `--case 06`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` · PASS=401 · FAIL=0 · NOTE=`06:static-contract`×2（白名单）；files=145 / functions=384 / 例数 87 守恒。
  - `--case 42`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` · PASS=45 · FAIL=0。
  - `--case 98`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` · PASS=169 · FAIL=0（`AC4 product npm 版本同步 0.69.0（T756 发布后基线）` PASS，其余断言均保留）。
- diff 范围：`git diff main...HEAD --stat` → **10 files changed, 178 insertions(+), 11 deletions(-)**：`.agents/templates/README.md`(+13) · `.agents/scripts/fleet/lib/ensure.sh`(+8/−2) · `.agents/skills/pm-routing.md`(+1/−1) · `tests/t4/cases/61-rule-carriers.sh`(+64/−2) · `68-start-command.sh`(+20/−1) · `98-taste.sh`(+1/−1) · `.nao-fleet/task-idx.md`(+3/−3) · T757 `kickoff.md`/`fix-note.md`/`workflow.txt`（新增）—— 无角色卡/其它脚本/文档站/product/版本/历史/legacy 说明改动。
- 关键静态核对：`ls .agents/templates/nao-fleet/` → 8 模板文件实存（brief/config/deps/epic/notes/README/task-archive/task-idx 均 `.example`）；`grep -rn 'docs/prds' .agents/skills/pm-routing.md` → 无命中（rc=1）；`grep -n 'docs/tasks-state.md' .agents/scripts/fleet/lib/ensure.sh` → 无命中（rc=1）；当前 `tests/t4/cases/*.sh` 无 `0.68.0` 命中。
- 分支核对：`git branch --show-current` = `fix/631-t757-cleanup-unreferenced`；分支列表未被本单删除（无分支修剪操作）；工作区在写本报告前 `git status --short` 为空。

## 缺陷（闭环）

- 无（未发现阻断/一般缺陷；三身份·发现 3 条为非阻断观察，未改代码）。

## ③ 逐 AC 结论

- **AC1**：PASS —— `.agents/templates/README.md` 新增 `## nao-fleet/（任务层 .nao-fleet/）` 分类节，表格列全 8 模板（`README.md.example`、`config.yaml.example`、`task-idx.md.example`、`task-archive.md.example`、`brief.md.example`、`deps.md.example`、`epic.md.example`、`notes.md.example`）并各含用途/何时用；`epic.md.example` 已引用且模板未删；`files=145` 不变。
- **AC2**：PASS —— `ensure.sh::cmd_start` 以 `TASKS_STATE` 初始化 `tasks_display`，`TASKS_LAYOUT=nao-fleet` 时去 `$PWD/` 前缀、残留绝对路径回落 `.nao-fleet/task-idx.md`；两处提示改为 `printf … 读 %s … "$tasks_display"`；legacy 默认 `TASKS_STATE=docs/tasks-state.md` 输出相对旧路径；无写死旧路径残留（`grep` rc=1）；未新增函数（functions=384）；case68 新布局断言 `.nao-fleet/task-idx.md` + AC2b legacy 断言 `docs/tasks-state.md`，diff 仅改 1 条并新增 3 条，其它断言未弱化，AC2b 也验证幂等跳过。
- **AC3**：PASS —— `.agents/skills/pm-routing.md:24` 改为读 `.nao-fleet/tasks/`（PRD/ADR/设计/报告）· `.nao-fleet/task-idx.md`（任务/讨论索引）· 项目既有决策文档（如 `docs/adr/`）按需；无 `docs/prds` 残留；diff 仅此 1 行，未误改其它历史/legacy 说明。
- **AC4**：PASS —— case61 新增 `t757_scan`（README `^## nao-fleet/` + 8 模板 token + ensure `TASKS_LAYOUT`/`下一步：读 %s`/无 `docs/tasks-state.md` + pm-routing 无 `docs/prds` 且含当前指针）与三变异（A/B/C 必红+还原复绿）实跑全 PASS；既有断言保留（diff 仅替换 0.68.0→0.69.0 token）；case98 仅同步期望 token；`check` rc=0（roles=7 · files=145）· `check:agents` rc=0 · `--case 68/61/06/42/98` 全 PASS（PASS=24/235/401/45/169）；例数 87 / functions=384 不变；diff 仅允许 10 文件；未做分支修剪/删除；未改角色卡/其它脚本/文档站/product/版本/历史/legacy 说明；未跑全量/未发布。

## ④ 未覆盖项与理由

- 全量 87 例回归未跑：派单红线「目标门禁，不跑全量」；已按攒批口径只跑目标 5 例（68/61/06/42/98）。
- 文档站 `docs:build` / `check:links` 未跑：本单无 `apps/document` 改动（不适用，记 `docs-build=na`）。
- `repro` 门禁未单独跑：fix 无独立 `repro.md`，复现/修复证据在 `kickoff.md` 与 `fix-note.md`；已实跑目标用例与变异自证（记 `repro=na`）。
- 发布/tag/Release/合并/分支删除：不在派单范围，未执行。
- 视觉/UI：不适用（无 UI 呈现变更）。
- 已知边界：legacy 布局下显式 `NAO_TASKS_STATE` 传仓外绝对路径时提示会回显该用户输入路径（默认两布局均输出相对路径；非阻断，记于三身份·发现）。

## 结论（放行 / 不放行）

**放行**。T757 AC1–AC4 全部 PASS，目标门禁 `check`（rc=0 · roles=7 · files=145）、`check:agents`（rc=0）、`--case 68/61/06/42/98`（全 PASS，FAIL=0）均通过，T757 三向变异必红+还原复绿，例数 87 / functions=384 不变，diff 严格限定允许范围且未做分支修剪/删除。已知残留：全量回归与文档站 gate 按派单未跑（PM 攒批/发版前归口）；两条既有/边缘文档性观察已记入三身份·发现，非阻断。
