# QA 独立验收 · T704 workflow 预设补齐（docs / chore / refactor）

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/523-workflow-presets` · HEAD `982a4e3` · 工作区干净（验收开始时 `git status --short` 为空）
- 指针：`.nao-fleet/tasks/T704-workflow-presets/prd.md` §五 / §七（AC1–AC5）
- 派单范围：独立验收 T704；全量 `npm test` 归发版前，本轮不跑

## 结论

**放行**：AC1–AC5 全部 PASS，无缺陷、无阻塞残留。CLI `--list` 守卫修改范围精确，`logs --list` 能力未回归。全量 `npm test` / `test:t4:full` 按派单未跑（归发版前）。

## ① 跑了什么命令（逐字）

- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `bash tests/t4/run.sh --case 91`
- `bash tests/t4/run.sh --case 02` / `--case 06` / `--case 62` / `--case 88` / `--case 89` / `--case 90`
- `bash .agents/scripts/nao-fleet.sh tasks workflow --list`
- `bash .agents/scripts/nao-fleet.sh tasks workflow docs` / `chore` / `refactor`
- `bash .agents/scripts/nao-fleet.sh logs rd-infra --list`
- `bash .agents/scripts/nao-fleet.sh tasks --list` · `tasks brief --list`（守卫负向验证）
- `bash .agents/scripts/nao-fleet.sh tasks land --list`（放行范围验证）
- 变异自证：备份 `.agents/workflows.yaml` → 改 `docs.roles` 含 `ghost` → `bash .agents/scripts/nao-fleet.sh check` → 还原 → `git diff --quiet` + 再跑 `check`
- 文档站：`npm --prefix apps/document run build` · `npm --prefix apps/document run check:links` · `node apps/user-view-check/check.mjs`

## ② 实测数字（HEAD `982a4e3`，变异还原后工作区干净）

- `check`：rc=0；`check: OK · roles=7 · files=128`
- `check:agents`：rc=0；`tsc -p tsconfig.agents.json` 无错
- `--case 91`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`；断言 66 PASS / 0 FAIL
- `--case 02`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 25 PASS / 0 FAIL
- `--case 06`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=2，白名单 `06:static-contract` ×2）；断言 399 PASS / 0 FAIL
- `--case 62`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 196 PASS / 0 FAIL
- `--case 88`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 16 PASS / 0 FAIL
- `--case 89`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 18 PASS / 0 FAIL
- `--case 90`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 15 PASS / 0 FAIL
- 文档站 `build`：rc=0；`build complete in 3.88s`
- `check:links`：rc=0；`扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处`
- `user-view-check`：rc=0；`扫描 37 个文件，未发现裸写机制路径（rc=0）`
- CLI 实测：`tasks workflow --list` rc=0（`chore/docs/feat/fix/iteration/refactor` 恰 6 类）；`tasks workflow docs|chore|refactor` 均 rc=0 且字段逐字匹配；`logs rd-infra --list` rc=0（列出 9 条会话）；`tasks --list` rc=1、`tasks brief --list` rc=1（logs 守卫未放宽）；`tasks land --list` rc=0（合并队列）
- 变异自证：改坏 `docs.roles` 为 `[pm, ghost, qa]` 后 `check` rc=1，输出 `workflow: ERR	docs	未知角色: ghost`（并点名 `chore` 同错）；还原后 `git diff --quiet -- .agents/workflows.yaml` 通过、`check` rc=0

## ③ 逐 AC 结论

- **AC1 PASS**：`.agents/workflows.yaml` 的 `docs` / `chore` / `refactor` 的 description、deliverable、allow_code、roles、artifacts、gates 与 PRD §五逐字一致；`tasks workflow --list` 恰列 6 类；`tasks workflow docs|chore|refactor` 可读且输出字段逐字一致；`check` rc=0。代码核读 `nao-fleet.sh` `--list` 分支：仅 `CMD=tasks` 且 `TARGETS[0]` 为 `workflow`/`land` 时作为位置参数放行，其余命令仍走 `_need_logs`；`logs rd-infra --list` rc=0，`tasks --list` / `tasks brief --list` 仍 rc=1。
- **AC2 PASS**：用例 91 覆盖新预设上的未知角色（`ghost`）、重复类型（`chore`）、非法 deliverable（`X`）、allow_code 非布尔（`yes`）四类非法定义，均 rc≠0 且点名（`未知角色: ghost` / `重复类型: chore` / `deliverable 非法（T|D）: X` / `allow_code 非法（true|false）: yes`）；另做内置文件变异：改坏 `docs.roles` 后 `check` rc=1 且点名 `未知角色: ghost`，还原后 rc=0。校验未因新增类型放宽。
- **AC3 PASS**：`nao-fleet-workflow/SKILL.md` 选型规则新增 `docs`（纯文档/文案/文档站/不含产品代码行为变更）、`chore`（维护/发布准备/配置迁移/台账清账/无产品行为变更）、`refactor`（结构改造/不改外部行为）判据，并同步「何时加载 / 执行顺序 / 常见检查 / 冲突处理」；`README.md`、`docs/INSTALL.md`、文档站 `overlay.md` / `06-customization.md` / `skills.md` 与 `.nao-fleet/product.md` 均列举 6 类。历史冻结文档未改：`.nao-fleet/tasks/T676-release-v0.53.0/kickoff.md`（含旧三类描述）不在 diff 中；PRD 定义旧三类属规格原文，保留。非阻塞观察：角色卡 `.agents/prompts/product-manager.md` 的按需技能指针仍写「feat/fix/iteration」——按开工卡红线「不改角色卡」未动，建议后续单列同步，不影响本 AC。
- **AC4 PASS**：`git show 982a4e3 -- .agents/workflows.yaml` 仅 `+` 行新增三预设，既有 `feat` / `fix` / `iteration` 定义零删改（逐字未变）；用例 91 已更新为六类断言并补齐三新预设字段、未知类型拒绝与旧三预设未变断言，实测 66 PASS / 0 FAIL；受影响用例 02/06/62/88/89/90 全 PASS。
- **AC5 PASS**：`check` rc=0 · `check:agents` rc=0 · 文档站 `build` rc=0 / `check:links` rc=0 · `user-view-check` rc=0；用例 88/89/90 的 overlay 覆盖/新增 workflow 校验示例仍通过；用例 91 中 overlay 覆盖 `iteration`、D 缺省 `allow_code=false` 等既有示例仍 PASS。

## ④ 未覆盖项与理由 · 发布建议

- 未覆盖：全量 `npm test` / `test:t4:full` —— 按 PM 派单「归发版前，本轮不跑」；已跑目标用例 91 及受影响用例 02/06/62/88/89/90 与全范围静态/文档门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅机制 YAML、CLI 参数分支、文档文本与测试变更，无视觉呈现）。
- 未覆盖：真实外部网络/发布动作 —— 不适用（本任务无发布与外部依赖）。
- 非阻塞观察（残留）：① 角色卡 `.agents/prompts/product-manager.md` 指针仍为旧三类（红线不改角色卡，待后续任务同步）；② PRD §六 写 `tasks workflow --list/--type`，实际 CLI 接口为 `tasks workflow <类型>`（AC1 指定的 `--list` 与 `<类型>` 均通过，属既有接口口径差异）。
- 发布建议：放行交 PM 验收；无缺陷单，无需回归重跑。
