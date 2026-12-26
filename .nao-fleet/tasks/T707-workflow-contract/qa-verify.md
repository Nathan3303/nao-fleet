# QA 验证报告 · T707 workflow 契约收口

- 任务：**T707** · 分支 `feat/529-workflow-contract` · 验收提交 `6fab896`（含 `8fe4b37`）· 环境：仓内 `nao-fleet@0.59.0`，`NAO_TERMINAL=app`，离线工作台 `NAO_WORKBENCH_OFFLINE=1`
- 验收范围：PM 派单圈定 AC1–AC5；全量 `npm test` 归发版前，本轮不跑。
- 结论：**放行**（AC1–AC5 全 PASS；无阻断缺陷）

## ① 跑了什么命令（逐字）

1. `bash .agents/scripts/nao-fleet.sh check`
2. `npm run check:agents`
3. `bash .agents/scripts/nao-fleet.sh tasks brief T707`
4. `NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench acceptance T707`
5. `bash tests/t4/run.sh --case 06` / `--case 62` / `--case 94` / `--case 95` / `--case 96`
6. `npm run docs:build`
7. `npm --prefix apps/document run check:links`
8. `node apps/user-view-check/check.mjs`
9. 独立夹具探针（临时目录，跑完删除）：`bash /tmp/qa-t707-fixture.sh`
   - 自建 14 个任务夹具（chore/docs/feat/未声明/未知/iteration/fix 各态），逐项跑 `tasks brief <编号>` 与 `workbench acceptance <编号>`，前后取 `git status --porcelain`
   - 临时克隆 `.agents/scripts` 做两处变异：`exit!=0` 写成 `✅`、未知 gate 写成 `✅`，实跑对照
10. 静态核对：`git diff 11a408c..HEAD --name-only`、`git diff 11a408c..HEAD -- .agents/workflows.yaml .agents/prompts/ | wc -l`、`bash tests/t4/run.sh --list | tail -n +2 | wc -l`

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

| 命令 | rc | 实测输出 / 数字 |
| :--- | :---: | :--- |
| `check` | 0 | `check: OK · roles=7 · files=128`；`find .agents -type f \| wc -l` = 128（同口径） |
| `check:agents` | 0 | `tsc -p tsconfig.agents.json` 零报错 |
| `--case 06` | 0 | PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2） |
| `--case 62` | 0 | PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 94` | 0 | PASS=154 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 95` | 0 | PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 96` | 0 | PASS=229 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| 本轮子集合计 | 0 | 5 例（注册用例）；PASS=1104 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2 |
| `docs:build` | 0 | `build complete in 4.65s.` |
| `apps/document check:links` | 0 | `✓ AC7 通过：扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件` |
| `node apps/user-view-check/check.mjs` | 0 | `✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）` |
| 全量 `tests/t4/run.sh --list` | 0 | 用例数 = 85（本次未新增用例编号） |

**独立夹具探针实测**：

- brief：`T980 chore` rc=0（AC=`—（workflow: chore 无 prd.md）`，文档=`kickoff.md`）· `T981 docs` rc=0 · `T982 feat 有 kickoff+prd 无 qa-verify` rc=0 · `T983 feat 缺 prd` rc=1（`缺必需文件: prd.md`）· `T984 feat 缺 AC` rc=1（`缺字段: AC（prd.md 的 ## 七、AC 段）`）· `T985 未声明缺 prd` rc=1（`缺必需文件: prd.md`）· `T986 未知类型` rc=1（`缺必需文件: prd.md`）· `T987 iteration notes+research` rc=0（AC=`—（workflow: iteration 无 prd.md）`，文档=`notes.md / research.md`）
- gates（均 rc=0；顺序按 `workflows.yaml` gates）：
  - `T988` docs exit=0：`gates：qa-verify.md ✅ · check ✅ · docs-build ✅`
  - `T989` docs exit 非 0：`gates：qa-verify.md ✅ · check ❌ · docs-build ❌`
  - `T990` docs 无门禁信号：`gates：qa-verify.md ✅ · check 未核（人工） · docs-build 未核（人工）`
  - `T980` chore 无 check 信号：`gates：qa-verify.md ✅ · check 未核（人工）`
  - `T991` fix 全绿：`gates：repro ✅ · regression-test ✅ · check ✅`
  - `T992` fix 缺 repro/回归：`gates：repro ❌ · regression-test 未核（人工） · check ✅`
  - `T993` iteration 未知 gate：`gates：options-and-tradeoffs 未核（人工） · recommendation 未核（人工） · open-questions 未核（人工）`
- 只读自证：夹具 `git status --porcelain` 前=`[]` 后=`[]`；真仓运行 brief/acceptance/门禁前后 `git status --porcelain` 为空。
- 变异自证（独立复跑）：
  - 把 `exit!=0` 分支改成写成 `✅` 后，`T989` 输出 `check ✅ · docs-build ✅`（原断言 `check ❌` 必红）→ 用例 94 中该项 PASS 佐证。
  - 把未知 gate 写成 `✅` 后，`T993` 输出 `options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅`（原断言 `未核（人工）` 必红）→ 用例 94 变异断言 PASS。
  - 用例 96 变异：把未声明分支的 `prd.md` 校验放过，`T974` 不再报 `缺必需文件: prd.md`，原断言必红，实测 PASS。
- 真仓：`tasks brief T707` rc=0（feat：`- 文档：kickoff.md / prd.md`，AC 正常解析，无 `qa-verify.md` 不报错）；`workbench acceptance T707` rc=0，既有 7 节齐全，`类型：feat`，`gates：qa-verify.md ❌ · check 未核（人工）`，`缺产物：1 个`。
- 静态核对：`git diff 11a408c..HEAD --name-only` 为 10 个预期文件；`.agents/workflows.yaml` 与 `.agents/prompts/` diff 行数 = 0；四份文档（`.nao-fleet/README.md` / `deliverable-docs.md` / `nao-fleet-workflow/SKILL.md` / `05-task-runtime.md`）均按「artifacts ∩ 启动期产物」口径同步。

## 逐 AC 判定

| AC | 判定 | 依据 |
| :--- | :---: | :--- |
| AC1 | **PASS** | 夹具 chore/docs 无 prd rc=0、AC 显示无 prd 说明、不报缺 prd/AC；真仓 T707 brief rc=0；`ensure --task` 经 `tasks_brief_render` 同通道（`ensure.sh:33`） |
| AC2 | **PASS** | feat/未声明缺 prd 仍报 `缺必需文件: prd.md`；feat 缺 AC 报 `缺字段: AC`；未知类型旧口径；feat 无 qa-verify rc=0；acceptance 仍按完整 artifacts 点名缺 `qa-verify.md` |
| AC3 | **PASS** | check/docs-build exit=0/非0/缺失或解析不到分别 ✅/❌/未核（人工）；repro 有/无文件 ✅/❌；regression-test 有/无回归字样 ✅/未核（人工）；iteration 三未知 gate 恒未核（人工）；顺序与 `workflows.yaml` 一致；rc=0 |
| AC4 | **PASS** | 夹具与真仓 `git status --porcelain` 前后为空；既有 acceptance 7 节/artifacts ✅❌/stale/draft（用例 94/95/96）不回归；两处变异均使原断言必红 |
| AC5 | **PASS** | `check` rc=0（roles=7 · files=128）· `check:agents` rc=0 · 用例 94/95/96/06/62 全 PASS（共 PASS=1104）· docs `build`/`check:links` rc=0 · `user-view-check` rc=0；四份文档口径同步；未改 workflows.yaml 定义与角色卡 |

## ③ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按项目规范与 PM 派单「全量归发版前」，本轮不跑。
- 真实 `ensure --task` 拉起会话端到端：需派生真实会话；本轮以代码路径核对（`ensure.sh:33` 复用 `tasks_brief_render`）+ `tasks brief` 实跑覆盖同一渲染通道，不额外起会话。
- 视觉/UI 呈现验证：不适用——本任务仅 CLI 只读校验与文档文本变更，无 UI 呈现变更。
- 持久化造数/孤儿扫描：不适用——探针全部使用 `/tmp` 临时仓/临时目录并在结束时删除，不写业务表/数据库。
- 无其他未覆盖项。

## ④ 放行 / 不放行

**放行。** AC1–AC5 全部 PASS，无阻塞/严重缺陷，无已知代码残留；全量 `npm test` 与发版前 `test:t4:full` 按规范留待发版前批次执行。
