# QA 独立验收报告 · T740（D5 落地 B · 验证与评审证据强化）

- 状态：已定稿 · 更新：2026-12-30 · Owner：qa
- 指针：`.nao-fleet/tasks/T740-verification-review/kickoff.md`（docs 类型，无 prd.md）· PR #598
- 被测：分支 `feat/597-t740` · 提交 `c1bbc90`
- 派单范围：独立验收 T740（AC1–AC4）并产出本报告；全量测试不跑（按项目 AGENTS.md 留发版前）。
- 三身份核对：数据通道 = 只读仓库文档/断言脚本 + 临时 worktree 变异副本（无业务数据写入）；各态断言 = 正控真仓扫描 + 4 组内建变异负控 + 1 组 QA 独立变异负控；作用域 + 变异 = 10 载体关键标记与署名逐项（见下）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=na

## 测试计划

- 测什么：AC1 内核/检查表/技能/模板的关键标记、先红后绿与署名；AC2 refactor 契约固定/等价证明/回退、blast-radius、interrogate 与署名；AC3 文档站用户视角说明（无裸机制路径、新增节无表格、署名）与构建/链接/用户视角校验；AC4 门禁精确数字、case 61 断言覆盖 10 载体与署名、独立变异必红、提交文件面边界、PR 描述。
- 不测什么：全量 `npm test` / `npm run test:t4:full`（按口径留发版前，派单明示不跑）；无 UI 呈现/造数类变更，相关项不适用。
- 风险评估：主要风险为「断言空转/只改文案未落对载体」→ 以真仓扫描 + 内建 4 组变异 + QA 独立 1 组变异覆盖。

## 分层对齐

- 静态契约层：`tests/t4/cases/61-rule-carriers.sh` T740 段扫描 10 个载体（`.agents` 8 个 + 文档站 2 个）的关键标记与署名；纯文件系统夹具、零网络。
- 机制门禁层：`nao-fleet.sh check`、`check:agents`、文档站 `build` / `check:links`、`user-view-check`。
- 未采用 DDD 分层/回归 suite（docs 任务无产品代码行为变更）。

## 数据通道

- 断言数据：直接读真仓文件内容（`grep -qF` 逐标记）与副本夹具变异后对比；不依赖数据库与跨进程业务数据。
- 文档站校验：VitePress 构建产物 + `check-links.mjs` 扫描生成 HTML 资源属性；`user-view-check` 扫描 `apps/document/content` 文本文件。

## ① 跑了什么命令（逐字）

```bash
# 工作区/提交面
git show --stat --oneline c1bbc90
git show c1bbc90 --name-only --pretty=format:
git diff --name-only c1bbc90~1 c1bbc90 -- .agents/workflows.yaml .agents/prompts .agents/scripts bin .nao-fleet/product.md
git status --short

# 门禁
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm run docs:build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs

# T4 受影响用例（逐例直跑；全量未跑）
bash tests/t4/run.sh --case 06
bash tests/t4/cases/61-rule-carriers.sh
bash tests/t4/cases/62-*.sh
bash tests/t4/run.sh --case 75
bash tests/t4/run.sh --case 94
bash tests/t4/run.sh --case 98
bash tests/t4/run.sh --case 42
bash tests/t4/run.sh --case 60
bash tests/t4/run.sh --case 81
bash tests/t4/run.sh --case 93
bash tests/t4/run.sh --case 96

# QA 独立变异（临时 git worktree @ c1bbc90，摘掉 qa.md 的「先红后绿」后跑 case 61；跑完移除）
git worktree add --detach /tmp/t740-qa-mut c1bbc90
grep -vF '先红后绿' /tmp/t740-qa-mut/.agents/checklists/qa.md > /tmp/t740-qa-mut/.agents/checklists/qa.md.tmp && mv /tmp/t740-qa-mut/.agents/checklists/qa.md.tmp /tmp/t740-qa-mut/.agents/checklists/qa.md
T4_ROOT=/tmp/t740-qa-mut bash tests/t4/cases/61-rule-carriers.sh
git worktree remove --force /tmp/t740-qa-mut
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：exit=0 → `check: OK · roles=7 · files=139`
- `npm run check:agents`：exit=0（tsc 无报错）
- `npm run docs:build`：exit=0 → `build complete in 8.78s.`
- `npm --prefix apps/document run check:links`：exit=0 → `扫描 127 个文件（html 41）· 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件`
- `node apps/user-view-check/check.mjs`：exit=0 → `扫描 40 个文件，未发现裸写机制路径`
- `bash tests/t4/run.sh --case 06`：exit=0 · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2）· functions 384 守恒（case 内断言 PASS）
- `bash tests/t4/cases/61-rule-carriers.sh`：exit=0 · PASS=147 · FAIL=0（T740 段 10 载体标记/署名 + 变异 A–D 必红并还原复绿）
- `bash tests/t4/cases/62-*.sh`：exit=0 · PASS=196 · FAIL=0
- `bash tests/t4/run.sh --case 75`：exit=0 · PASS=27 · FAIL=0
- `bash tests/t4/run.sh --case 94`：exit=0 · PASS=782 · FAIL=0
- `bash tests/t4/run.sh --case 98`：exit=0 · PASS=169 · FAIL=0
- 触达抽检：`42` exit=0 PASS=45；`60` exit=0 PASS=36；`81` exit=0 PASS=129；`93` exit=0 PASS=78；`96` exit=0 PASS=270（均 FAIL=0）
- QA 独立变异 E：临时 worktree 摘掉 `.agents/checklists/qa.md` 的「先红后绿」→ case 61 exit=1，`6 项断言未过`，首条 `.agents/checklists/qa.md:先红后绿` 缺失点名（正控真仓同 scan 必绿）；还原/清理后主仓 `git status --short` 为空
- `git show --stat c1bbc90`：11 files changed, 121 insertions(+), 4 deletions(-)，仅 `.agents` 8 文件 + 文档站 2 文件 + `tests/t4/cases/61-rule-carriers.sh`；未触碰 prompts / workflows.yaml / 脚本 / CLI / 历史任务 / product.md
- PR #598：Draft，正文含「## 文档同步」节与 `Closes #597`

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1 PASS**：`role-kernel.md` 43 行（≤~65），第 28–32 行含「验证真实产物 / 代理指标不算 / 可验证小单元 + 署名」；`qa.md:28–35` 含真实产物验证、先红后绿（不便宜不硬造/替代验证）、逐单元验证 + 署名；`pm.md:92` 仅改原条目补证据形态指针（未增条目、不重复细则）；`test-design.md:16–21` 含失败用例/测试行为/小步顺序 + 署名，`DDD 分层对齐表`（第 32 行）保留；`fix-note.md.example:5,35` 含条件项「先红后绿证据（可写 N/A）」与署名；署名均含 `pstack` / `poteto（Lauren Tan）` / `MIT`。
- **AC2 PASS**：`nao-fleet-workflow/SKILL.md:49–55` 含 refactor 先固定行为契约、小步/等价证明、reader-load 无收益回退（`workflows.yaml` 未改）；`architecture-designer.md:51–57` 含 blast-radius（影响面不止 diff、跨仓消费者、等价夹具证明）+ 署名；`github-flow.md:114–117` 含 interrogate 对抗式复核（只保留真实运行/测试证明发现、未证明列观察不阻断、报告不改实现、不强制多模型）+ 署名；单一出处无明显双写。
- **AC3 PASS**：`05-task-runtime.md` 新增 5.9 节（无表格、无裸 `.agents/` 路径，含真实产物/先失败后通过/重构等价回退/影响面与对抗式复核）与 `08-maintenance.md` 新增段均含署名 `pstack` / `poteto / Lauren Tan` / `MIT License`；`user-view-check` 40 文件 rc=0；docs build/links rc=0（127 文件 / 327 属性）。注：`05-task-runtime.md` 条纹留的表为存量内容，本次新增节无表格。
- **AC4 PASS**：全部门禁精确数字见上；case 61 T740 段 `T740_SPECS` 覆盖 10 载体关键标记 + 署名，内建 4 组变异 A–D 必红复绿，QA 独立变异 E 必红；提交 11 文件边界正确；PR 正文含文档同步节与 `Closes #597`。归档行当前仍为「进行中」，按派单由 PM 合前提交（非本次 QA 范围）。

## ④ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：按项目 AGENTS.md 与派单「全量勿跑」，留批次收尾/发版前。
- 视觉/UI 呈现人工验收清单：不适用（无 UI 呈现变更）。
- 造数/探针类回滚与孤儿扫描：不适用（纯文档/静态断言，无业务表写入）。
- 归档行更新（`task-idx.md`）：派单明确「归档行待 PM 合前提交」，不属 QA 改动面。

## 结论（放行 / 不放行）

**放行**。AC1–AC4 全 PASS，门禁与受影响用例精确数字全部通过，独立变异验证断言非空转；已知残留：全量测试按口径留发版前、归档行由 PM 合前提交。
