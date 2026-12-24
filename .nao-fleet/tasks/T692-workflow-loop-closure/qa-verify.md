# T692 QA 独立验收报告

- 任务：T692（Issue [#496](https://github.com/Nathan3303/nao-fleet/issues/496)）· 流程闭环：PR `Closes #<n>` 约定 + 台账归档时点前移
- 分支：`feat/496-workflow-loop-closure`
- 被验收提交：`7b3b276 wip(692): PR Closes 约定与台账归档时点前移（规范/模板/清单/PM 手册）`
- 变更面：`.agents/skills/github-flow.md` · `.agents/skills/pm-operations.md` · `.agents/checklists/pm.md` · `.github/pull_request_template.md` · `.agents/templates/project/github/pull_request_template.md.example`
- 验收方式：逐条读 diff 与规范正文核 AC1–AC5 + 亲跑全部门禁与目标用例 + grep 旧口径残留核对；只新增本报告，未改任何被测文件

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 60
```

辅助核对（只读）：

```bash
git show --stat 7b3b276
git diff 7b3b276~1 7b3b276 -- .agents/prompts/    # 0 文件
git diff 7b3b276~1 7b3b276 -- .agents/checklists/pm.md .agents/skills/github-flow.md .agents/skills/pm-operations.md
diff -u .github/pull_request_template.md .agents/templates/project/github/pull_request_template.md.example
git show 7b3b276~1:.github/pull_request_template.md / 7b3b276~1:.agents/templates/project/github/pull_request_template.md.example  # 既有差异基线
grep -rnE '<旧口径 6 组模式>' .agents/
python3  # 按段统计 pm.md 的 `- [ ]` 条数（硬性红线 / 收尾核对 / 交付 / fix）
```

## 二、实测数字

门禁执行时 HEAD=`7b3b276`，`git status --porcelain` 为空。

| 门禁 | rc | 精确数字 / 输出 |
|---|---|---|
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=127`；G1「清单计数」提示 0 条 |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过（0 错误） |
| `npm run build --prefix apps/document` | 0 | `build complete in 4.46s.`（已清理旧产物，渲染完成） |
| `npm run check:links --prefix apps/document` | 0 | `✓ AC7 通过：扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件（前缀与文件成对）` |
| `node apps/user-view-check/check.mjs` | 0 | `✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）` |
| `bash tests/t4/run.sh --case 06` | 0 | PASS=399（`grep -c '^  \[PASS\]'`）· FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）· `RESULT: PASS` |
| `bash tests/t4/run.sh --case 60` | 0 | PASS=36 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 · `RESULT: PASS` |

清单计数（G1 对齐）：

- `## 硬性红线（完整 18 项）`：实际 `- [ ]` = 18，期望 18
- `## 收尾核对（两通道中立 · 完整 1 项）`：实际 1，期望 1
- `## 交付检查清单（完整 40 项 · 仅 feat）`：实际 40，期望 40
- `## \`fix\` 通道核对（完整 8 项 · 仅 fix）`：实际 8，期望 8

旧口径 grep 残留（面 = `.agents/`）：

| 模式 | 命中 |
|---|---|
| `归档.{0,30}下一任务` | 0 |
| `下一任务.{0,10}PR.{0,30}归档` | 0 |
| `合并后.{0,10}暂存` | 0 |
| `暂存.{0,20}归档` | 0 |
| `归档.{0,30}发布提交` | 0 |
| `发布提交或.{0,10}下一` | 1（`pm-operations.md:124`，新口径限定「发布后事实」仍走 BR5，属该留项） |
| `合并后.{0,10}归档` | 1（`pm-operations.md:119`「不再等到合并后才归档」= 新口径否定式，非旧口径） |

其他核对数字：

- `.agents/prompts/` 改动文件数 = 0（角色卡与 version 均未动）。
- 两份 PR 模板改动后 `Issue` 行逐字一致；整体 `diff` 仍为 3 处既有差异（头注释路径 / `设计与决策` vs `PRD` 行 / 门禁示例行），与改动前基线完全一致，未新增差异。
- grep 命中的 `docs/tasks-archive.md:392` 属历史归档记录（不在 `.agents/`，PRD 非范围），本次未改。

## 三、逐条 AC 判定

- **AC1 PASS**：`github-flow.md` 阶段 6 写「PM 逐条核 AC 并在 PR 评论（有 Issue 的核正文 `Closes #<n>`）」、阶段 8 写「复核 Issue 已关」；「PR 模板与 Reviewer」节新增 `Closes` 约定——有 Issue 的 PR 正文**必须**写 `Closes #<n>`、PM 验收评论前核对缺则打回补、降级无 Issue 写「降级：无 Issue」；`checklists/pm.md` 合并前核对项（第 102 行）与收尾核对段（第 61 行）均同步同一口径；`pm-operations.md` 验收闭环/合并闸门同步核对 `Closes #<n>`。
- **AC2 PASS**：`github-flow.md` 阶段 6/8 明确归档行在验收通过后、合并前随任务分支提交并 push；BR5 标题与正文收窄为「仅限合并后 / 发布后才产生的事实」，保留 `npm` 核验 / Release 标题核验 / 角色卡广播登记 / 会话交接快照，并显式写「**台账归档行不属 BR5**」；`pm-operations.md` §一 验收闭环/合并闸门与 §五 交付归档同步新时点与归档动作（`task-idx` 删本任务行 + `task-archive` 加已合并行，PM 提交本任务分支并 push）。`.agents/` 内旧口径（归档随下一任务 PR / 合并后暂存）grep 0 命中，仅余上表两条合法新口径表述。
- **AC3 PASS**：`.github/pull_request_template.md` 与 `.agents/templates/project/github/pull_request_template.md.example` 的 `Issue` 行均为 `- Issue：Closes #<id>（有 Issue 时必填，合并自动关单；降级无 Issue 写「降级：无 Issue」）`，逐字一致。既有差异 3 处（改动前即存在，本次未新增）：① 头注释（仓内自用同步提示 vs PM 复制指引）；② `设计与决策：docs/ARCHITECTURE.md… / docs/prds/…` vs `PRD：docs/<任务号>-<slug>/prd.md…`；③ 门禁示例（仓内 `bash .pi/nao-fleet.sh check` + `<其他门禁命令>` 两行 vs 通用 `<命令>` 一行）。
- **AC4 PASS**：`checklists/pm.md` 合并前核对项含「**归档行已提交在分支并推送**（`task-idx` 删本任务行 + `task-archive` 加已合并行）」与「**PR 正文含 `Closes #<n>`**（有 Issue 必填；降级无 Issue 写「降级：无 Issue」）」两项；收尾核对段仍恰 1 条 `- [ ]`，文案改为自动关单优先（PR 正文 `Closes #<n>`）+ 未自动关则合并后手工关（`gh issue close <n>`）+ `gh issue list --state open` 复核。G1 计数 18/1/40/8 全部对齐，`check` 零提示，case 60（PASS=36）通过。
- **AC5 PASS**：`check` rc=0（roles=7 · files=127）· `check:agents` rc=0 · 文档站 `build` rc=0 · `check:links` rc=0（118 文件 / 303 属性 / 0 外链）· `user-view-check` rc=0（37 文件）；目标用例 `--case 06` rc=0（PASS=399，NOTE=2 白名单）与 `--case 60` rc=0（PASS=36）；`.agents/prompts/` 零改动（角色卡 version 未变）。

## 四、未覆盖项与理由 / 风险

- 全量 `npm test` / `test:t4:full`：按项目 `AGENTS.md`「全量放批次收尾 / 发版前，验收轮不跑」及 PM 派单明确本轮不跑，故未执行；本轮以 4 项静态门禁 + 受影响的契约/清单用例 06、60 + grep 核对覆盖变更面。
- 视觉/UI 呈现验收：不适用（机制规范/模板/清单文案改动，无 UI 呈现）。
- 历史归档 `docs/tasks-archive.md:392` 保留旧描述（属历史快照，不在本次 `.agents/` 清理范围）。
- 未发现阻塞或需返工的残留缺陷。

## 五、放行 / 不放行

**放行**。AC1–AC5 全部 PASS；门禁全绿且数字可复核（`check` roles=7/files=127、G1 零提示；`check:agents` 0 错误；文档站 build / check:links rc=0；`user-view-check` 37 文件 rc=0；case 06 PASS=399/NOTE=2、case 60 PASS=36）；旧口径在 `.agents/` 零残留、角色卡零改动、两份模板同步一致。全量回归留待发版前按流程执行。
