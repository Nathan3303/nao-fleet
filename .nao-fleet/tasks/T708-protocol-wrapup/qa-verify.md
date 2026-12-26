# QA 独立验收 · T708 协议与工作流收尾（D 讨论补全 + 发布/模板统一 + Onboarding 串联）

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/531-protocol-wrapup` · 提交 `cd5d6ad` · 验收开始/结束工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T708-protocol-wrapup/prd.md` §五 / §七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 T708；全量 `npm test` 归发版前，本轮不跑

## 结论

**放行**：AC1–AC5 全部 PASS；无缺陷、无阻塞残留。全量 `npm test` / `test:t4:full` 按派单未跑（归发版前）。

## ① 跑了什么命令（逐字）

- `bash .agents/scripts/nao-fleet.sh check` → exit=0
- `npm run check:agents` → exit=0
- `bash tests/t4/run.sh --case 94` / `--case 96` / `--case 95` / `--case 06` / `--case 62` / `--case 60` → exit=0
- `bash .agents/scripts/nao-fleet.sh workbench acceptance D3` / `D99` / `T708`
- `node apps/user-view-check/check.mjs` → exit=0
- `npm --prefix apps/document run build` → exit=0 · `npm --prefix apps/document run check:links` → exit=0
- 独立夹具/变异探针（临时目录，trap 清理）：临时 git 仓 `D3-good`/`D4-nokw`（含关键字 vs 缺关键字）、`T967-custom`（overlay 自定义 gate）、`T980-docs`/`T982-feat`（draft 两类型）；临时克隆 `.agents/scripts` 后两处变异（缺关键字恒 ✅、未知 gate 恒 ✅）并还原复验
- 静态核对：`git diff --name-only ed45040..cd5d6ad`、`git diff --name-only ed45040..cd5d6ad -- .nao-fleet/discussions`、`git status --porcelain`、Onboarding 三处 grep、`qa.md` 清单条目计数

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

| 命令 | exit | 实测输出 / 数字 |
| :--- | :---: | :--- |
| `check` | 0 | `check: OK · roles=7 · files=130`；`find .agents -type f \| wc -l` = 130 |
| `check:agents` | 0 | `tsc -p tsconfig.agents.json` 零报错 |
| `--case 94` | 0 | PASS=187 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 96` | 0 | PASS=270 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 95` | 0 | PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 06` | 0 | PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2） |
| `--case 62` | 0 | PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `--case 60` | 0 | PASS=36 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| 本轮子集合计 | 0 | 6 例；PASS=1214 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2）；注册用例数 85 |
| `acceptance D3`（真仓） | 0 | `类型：iteration` · `- notes.md：✅ 存在` · `- research.md：❌ 缺失` · `gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅` · `缺产物：1 个` |
| `acceptance D99`（真仓） | 0 | `未找到讨论目录 D99` |
| `draft kickoff T980`（docs 夹具） | 0 | `workflow：docs（必需产物：kickoff.md, qa-verify.md；...）` + `契约提示：本类型免 prd.md（9 模块 PRD 不适用）` |
| `draft kickoff T982`（feat 夹具） | 0 | `workflow：feat（必需产物：kickoff.md, prd.md, qa-verify.md；...）`，无免 prd 提示 |
| `docs:build` | 0 | `build complete in 4.32s.` |
| `check:links` | 0 | `扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处` |
| `user-view-check` | 0 | `✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）` |
| 独立变异自证 | 0 | 缺关键字基线三 gate 未核 → 变异后三 gate ✅ → 还原回未核；未知 `custom-gate` 基线未核 → 变异后 ✅；两轮变异后真仓 `git status` 仍空 |

- 只读自证：acceptance D3/D99、draft T980/T982、变异探针前后真仓与夹具 `git status --porcelain` 均空；`acceptance T708` 既有 7 节（PR/分支/归档/QA 门禁/AC 列表/用量/验收评论草稿）+ workflow 契约节齐全。
- diff 核对：`ed45040..cd5d6ad` 共 14 文件（模板 2 + workbench + 技能/清单/文档/README + 用例 94/96/06）；`.nao-fleet/discussions`、`.agents/workflows.yaml`、`.agents/prompts/` 的 diff 均为空。
- Onboarding 三处同口径 `init → check → product-brief（product.md）→ 首任务` 各命中 1 处：`.agents/skills/nao-fleet/SKILL.md`、`apps/document/content/quickstart/install.md`、`README.md`；文档站页含 `$NAO_SKILLS/.agents/skills/nao-fleet-product-brief/SKILL.md` 用户视角路径。
- AC3 静态口径：release skill 含 `workbench release prep <任务号>` / `workbench release verify <版本号>` / `未核不写已核验` 与 `npm ci` / `--ignore-scripts` 防呆；`qa.md` 交付清单标题「完整 13 项」、勾选项 13、含「门禁数字机读口径」条。

## ③ 逐 AC 结论

- **AC1 PASS**：两份 discussion 模板存在，notes 含 `背景/候选选项/倾向/决策/未决`、research 含 `结论摘要/来源/适配三栏/未检索到`；真仓 D3 与夹具 D3 输出契约行逐字一致；缺关键字 D4 三 gate `未核（人工）`；D99 明确提示 rc=0。
- **AC2 PASS**：自定义 overlay gate `custom-gate` 与缺关键字夹具均输出 `未核（人工）`，未写成 ✅；独立变异证明改写成 ✅ 时断言必红、还原复绿；T 编号既有 7 节 / artifacts / gates（用例 94/95 与 `acceptance T708`）不回归。
- **AC3 PASS**：release skill 流程句、QA 清单门禁机读口径条、draft docs/chore 免 `prd.md` 提示与 feat 需 `prd.md` 两态均实测/静态命中；用例 96 含对应断言与变异自证。
- **AC4 PASS**：Onboarding 三处同口径句一致（各 1 处），user-view-check rc=0 无违规；D1–D3 历史文件 diff 为空。
- **AC5 PASS**：`check`、`check:agents`、受影响用例 94/95/96/06/62/60、文档站 build/check:links、user-view-check 全 rc=0；acceptance/draft 前后 `git status` 空；未改 workflows.yaml、角色卡与 D1–D3。

## ④ 未覆盖项与理由 · 发布建议

- 未覆盖：全量 `npm test` / `test:t4:full` —— 按 PM 派单「归发版前，本轮不跑」；已跑目标/受影响用例与全范围静态/文档门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（shell CLI 只读输出、模板与文档，无 UI 呈现）。
- 未覆盖：造数/探针数据回滚 —— 不适用（仅临时 git 仓夹具，trap 清理，无业务表写入）。
- 发布建议：放行交 PM 验收；无缺陷单，无需回归重跑。
