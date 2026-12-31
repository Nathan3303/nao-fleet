# QA 独立验收报告 · T745（DDD 融入 v1）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T745-ddd-integration-v1/prd.md` §五/§七 AC1–AC6 · `kickoff.md`
- 被测：分支 `feat/607-t745-ddd-v1` · 提交 `ca7f827`（PR #608 OPEN/Draft，`feat/607-t745-ddd-v1` → `main`）
- 派单范围：独立验收 T745 AC1–AC6（范围守恒 / 技能质量 / 模板 / 可达与边界 / 文档站 / 静态断言与计数）；定向跑门禁与目标用例，**不跑全量 `test:t4:full`**；未改技能/模板/文档/测试/生产代码（仅新增本报告）；不合并、不发布、不建 tag、不改 kickoff/prd。
- 派单作用域与变异：断言作用域 = 文件内容/行数（整文件子串 + 行数区间）/ YAML 解析 / git diff 路径面 / `check` 摘要 / 文档站扫描计数 / user-view 扫描计数；变异 = case 61 T745 变异 A–E（重加 Go 骨架 / 漏 UI 判据 / 删 rd‑be 指针 / 缺 YAML `forbidden_dependencies` / 文档站漏复制命令）实跑必红且还原复绿，另 case 98 自带 3 组变异、case 61 既有载体/指针/判据变异全过。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> feat 必选 gate = `qa-verify.md` + `check`；AC 另要求 docs build / check:links、user-view-check、目标用例。`repro=na`（无 fix repro）；`regression-test=0` 指目标用例 06/61/98/42 全 PASS（**非全量**）。跑门禁时静默工作区：`git status --porcelain` 空、同一工作区无并行门禁，HEAD `ca7f827`。

## 三身份核对（可否 / 范围外 / 发现）

- **可否（可行性）**：可行 —— AC1–AC6 全部 PASS；实现符合「按需、项目优先、零默认门禁」；`check` / `check:agents` / docs build+check:links / user-view-check / 目标用例全 rc=0。前提：本单不改角色卡（见范围外）。
- **范围外**：全量 `test:t4:full`（按项目约束与派单归发版前/批次收尾）；发布/合并/tag；`.agents/prompts/**`（零改动红线，无 version bump）；`.nao-fleet/product.md`（PRD §八留发布任务）；视觉/UI 呈现人工验收（无用户可见视觉变更，不适用）。
- **发现（不阻塞本单，建议后续）**：
  - `.agents/prompts/backend-developer.md:13/18/40/58` 仍指向旧 `backend-ddd-details.md` 的「骨架 / 落地分级 L1–L3 / 等级差异 / 命名」；`.agents/prompts/frontend-developer.md:13/51/64` 仍指向旧 `frontend-ddd-details.md` 的「骨架 / 场景速决 / 命名 / UI/UX 落地（该节已迁至 `uiux-design.md` §六）」。两卡正文仍保留各自落地分级/命名速查可兜底，且本单红线禁止改角色卡，故不判 AC 失败；建议后续另立角色卡更新任务（bump version + 广播）修正这些指针。
  - case 61 对「角色卡零改动」是间接守卫（扫 `.agents/prompts` 是否出现 `ddd-strategic`，非逐文件零 diff、无该条变异）；本单逐文件零改动由 AC6 `git diff` 独立核对。列为测试覆盖残留（不阻塞：未授权角色卡改动会在 diff 验收面暴露）。

## 测试计划

- 测什么：
  - AC1：`ddd-strategic.md` 结构/触发与不启用/五步+人工确认/产物与单一事实/角色搭配/反模式/指针、无写死栈；两份战术技能 ≤45 行、栈无关、反模式关键判据保留、声明项目优先/按需/先读战略技能；UI 原判据在 `uiux-design.md` 完整保留且无重复冲突。
  - AC2：领域模板字段齐/示例标注/YAML 可解析；templates README 索引与按需复制指针（$NAO_SKILLS、不自动生成）；PRD 模板可选节且保留 10 个顶层 `##`。
  - AC3：workflow SKILL / arch / qa / rd-be / rd-fe 检查表 / skills README 的 DDD 触发/指针/QA 验证要点；PM 触发、按需、无新 gate/config/workflow/脚本/CLI；prompts 与 roles/workflows/scripts/bin/package.json/product.md 零改动。
  - AC4：`skills.md` 17→18 且三份 DDD 描述与实况一致；`advanced/ddd.md` 用户视角、路径 `$NAO_SKILLS`、模板复制命令；nav 可达；build/check:links/user-view-check。
  - AC5：case 06/98/61 diff 无弱化；files=142 / functions=384 / 例数 87 / 文档 130·335 / user-view 41 与实况一致；目标用例实跑；case 61 变异 A–E。
  - AC6：`ca7f827` 与 `main...HEAD` 改动面仅在 PRD AC6 允许文件内；无越界文件。
- 不测什么：全量 `test:t4:full` / `npm test`（派单与项目约束）、发布/合并、视觉呈现人工验收（不适用）、真实下游项目初始化（模板只静态验证与 YAML 解析）。
- 风险评估：最高风险为「写死 files/文档计数漂移」与「静态断言空转/弱化」；以 `check` 实测、`find .agents -type f` 交叉核对、文档站 check:links/user-view 实测输出、case 61 5 组变异负控 + 还原复绿缓解。次风险为旧角色卡指针残留（已列发现项）。

## 分层对齐

- 配置/文档层（技能、模板、检查表、workflow SKILL、文档站、task 产物）：纯文本静态核对 + `check` + `check:agents` + docs build/check:links + user-view-check。
- 契约/回归层（t4 用例）：`--case 06`（files 计数/functions 守恒/契约）、`--case 61`（T745 静态断言 + 变异）、`--case 98`（/skills 18 份与基线）、`--case 42`（受影响静态契约）。
- 各态断言：成功态 = 全部门禁 rc=0 + 目标用例 PASS；失败有输出 = T745 变异 A–E 必红并点名 `文件:token`（含还原复绿），case 06/98 既有负控 PASS；失败无输出 = 不适用：本单为静态文档/技能验收，无外部服务失败面（既有 check 非法 frontmatter 负控由 case 06 PASS 覆盖）；无凭据/超时 = 不适用：纯本地静态验证，零网络/零凭据。

## 数据通道

- 被测实现的数据通道 = 仓库内文本/配置/模板文件（`.agents/**`、`apps/document/**`、`tests/t4/cases/**`、`.nao-fleet/task-idx.md`、任务目录），断言经文件内容、行数、`python3 yaml.safe_load`、`git diff` 路径面与命令输出读取，不依赖全局变量。
- 子 shell / 子进程已实跑：`bash tests/t4/run.sh --case …`、`npm run …`、`node apps/user-view-check/check.mjs`、`python3 -c …`、`gh pr view`；门禁运行前后 `git status --porcelain` 空（写本报告前），临时夹具/日志均在 `/tmp`，docs 构建产物在 git 忽略目录 `.vitepress/dist` 内。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline -5
git show --stat ca7f827; git diff main...HEAD --stat; git diff main...HEAD --name-status
git diff --name-only main...HEAD -- .agents/prompts .agents/roles.yaml .agents/workflows.yaml .agents/scripts bin package.json .nao-fleet/product.md .nao-fleet/notes docs
bash .agents/scripts/nao-fleet.sh check
bash .agents/scripts/nao-fleet.sh check -v
npm run check:agents
bash tests/t4/run.sh --list | tail -n +2 | wc -l
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 98
bash tests/t4/run.sh --case 42
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
python3 -c "import yaml,json; d=yaml.safe_load(open('.agents/templates/domain/context-map.yaml.example',encoding='utf-8')); print('YAML_OK', sorted(d['contexts'].keys())); [print(k, sorted(v.keys())) for k,v in d['contexts'].items()]"
find .agents -type f | wc -l
find .agents/skills -maxdepth 1 -type f -name '*.md' | wc -l
awk '/^## 二、按需读规程/{f=1;next} f&&/^## /{exit} f&&/^\| `\$NAO_SKILLS\/\.agents\/skills\//{n++} END{print "skills_table_rows="n}' apps/document/content/skills.md
ls -ld .nao-fleet/domain
gh pr view 608 --json body,state,isDraft,title,headRefName,baseRefName --jq '{state,isDraft,title,headRefName,baseRefName,body}'
```

## ② 实测数字

- 环境：静默工作区 `git status --porcelain` 空 · HEAD `ca7f827`（短 sha）· 分支 `feat/607-t745-ddd-v1`。
- `check`：rc=0 / `check: OK · roles=7 · files=142`；`find .agents -type f | wc -l` = **142**（一致）。
- `npm run check:agents`：rc=0。
- `functions`：`.agents/scripts/fleet/functions.txt` 非注释行 `grep -cvE '^\s*(#|$)'` = **384**（未改，`main...HEAD` 对 `.agents/scripts` 零 diff）。
- 注册用例：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = **87**（未新增 case 编号）。
- 目标用例（均 `RESULT: PASS`，SKIP=0 · DEGRADE=0）：
  - `--case 61`：rc=0 · PASS=178 · FAIL=0 · NOTE=0（含 T745 真仓全过 + 夹具基线绿 + 变异 A–E 必红各条 + 每条还原复绿）
  - `--case 06`：rc=0 · PASS=401 · FAIL=0 · NOTE=2（白名单 `06:static-contract`×2；实测 `files=142`，T594 副本 `files=143` 正控）
  - `--case 98`：rc=0 · PASS=169 · FAIL=0 · NOTE=0
  - `--case 42`：rc=0 · PASS=45 · FAIL=0 · NOTE=0
- 文档站：`build` rc=0（`build complete in 4.69s`，产物含 `.vitepress/dist/advanced/ddd.html`）；`check:links` rc=0（`扫描 130 个文件（html 42）· 校验 335 个资源属性 · 外链 0 处 · 图标 84 条 / 2 个唯一文件`）。
- `user-view-check`：rc=0（`扫描 41 个文件，未发现裸写机制路径`）。
- 技能行数/计数：`ddd-strategic.md` 95 行；`backend-ddd-details.md` 32 行；`frontend-ddd-details.md` 32 行；`uiux-design.md` 87 行；`.agents/skills/*.md` = 19 个（含 `README.md` ⇒ 扁平按需规程 18 份）；`content/skills.md` 第二节表行 = **18**、`18 份` 出现于 description/正文/标题/说明共 4 处；`advanced/ddd.md` 80 行。
- YAML：`context-map.yaml.example` 解析成功，contexts=`['example-ordering']`，字段含 `owns/publishes/consumes/forbidden_dependencies/acl`。
- 改动面：`git show --shortstat ca7f827` = `20 files changed, 497 insertions(+), 203 deletions(-)`；`git diff --shortstat main...HEAD` = `24 files changed, 587 insertions(+), 206 deletions(-)`；白名单外文件命中 0（`NO_OUT_OF_SCOPE_FILES`）；`.agents/prompts`、`roles.yaml`、`workflows.yaml`、`scripts/`、`bin/`、`package.json`、`product.md`、`notes`、`docs/` 的 `main...HEAD` diff 为空；7 张角色卡 version 仍为 pm57 / arch19 / uiux11 / rd-fe20 / rd-be19 / qa22 / rd-infra13（无 bump，零 diff）。
- 未生成下游领域目录：`.nao-fleet/domain` 不存在。
- PR #608：`OPEN` / `Draft=true` / head `feat/607-t745-ddd-v1` / base `main`；正文含 `Closes #607`、`## 文档同步` 节、`## 调用点清单` 节，门禁/变更点与实测一致。

## 缺陷（闭环）

- 无（范围外发现项见「三身份核对·发现」，不阻塞本单 AC）

## ③ 逐 AC 结论

- **AC1**：PASS —— `.agents/skills/ddd-strategic.md`（95 行，frontmatter description；启用/不启用判据、五步战略流程 + 人工确认关口、产物与单一事实、角色搭配、与战术/模板/ADR 关系、反模式、开始前 3 问；无代码块/无 Go/Vue 等栈绑定，grep 栈名 0 命中；来源写明「社区实践共识…不引用未核实链接」无编造）。`backend/frontend-ddd-details.md` 各 32 行（≤45），含栈无关原则/落地判据/反模式，无 Gin/Gorm/Viper/Testcontainers/Vue/React/Vitest/MSW/VTU 骨架；均声明「默认参考 / 仅…按需读 / 项目优先 / 先读 ddd-strategic」；反模式关键判据在位（DDD≠微服务、仅核心域、默认不 ES/CQRS、不为列表加载整聚合；DTO 仅 Infra 经 Mapper 进 Domain、业务规则不进 store/组件、Store 不跨仓储编排）。UI 原判据整节迁入 `.agents/skills/uiux-design.md` §六（tokens.css/ux-playbook.md 单一事实、按技术栈落地三情形、红线、ui-tokens-check.sh、templates/ui 指针），与旧节逐条等价且 §一–§五无重复冲突；`rd-fe.md` 的 UI 落地指针已改指 `uiux-design.md`。
- **AC2**：PASS —— `templates/domain/glossary.md.example`（术语/定义/所属上下文/易混概念/禁用别名 + 示例标注 + 使用说明）；`context-map.yaml.example` 可解析（`YAML_OK`，contexts/owns/publishes/consumes/forbidden_dependencies/acl 齐备）；`templates/README.md` 有 domain 索引 + 按需复制到 `.nao-fleet/domain/` 的 `$NAO_SKILLS` 指针 + 「不自动生成」；`templates/task/prd.md.example` 新增可选 `### 领域语言与不变量（按需）`，顶层 `##` 仍为 10（TL;DR + 九模块），既有断言（case 61 模板模块数、case 06）全过。
- **AC3**：PASS —— `nao-fleet-workflow/SKILL.md:47-48` 有 DDD PM 触发/按需/不启用/「不新增 gate / config / workflow / 脚本 / CLI」；`checklists/architecture-designer.md` 增「DDD 战略协作（按需）」；`checklists/qa.md` 增「DDD 独立验证（启用 DDD 时按需核对）」含术语漂移/不变量测试/跨上下文越界/独立验证；`checklists/rd-be.md`、`rd-fe.md` 增「DDD 技能读取（按需 · 项目优先）」；`skills/README.md` 增 DDD 按需规程索引与边界说明；指针精炼不复述正文。`.agents/prompts/**`、`roles.yaml`、`workflows.yaml`、`scripts/`、`bin/`、`package.json`、`product.md` 零改动（diff 空、无 version bump，见 ②）。
- **AC4**：PASS —— `apps/document/content/skills.md` 按需规程 17→18（description/正文/标题/说明 4 处 + 表行 18 条 = 实际扁平规程 18 份），新增 `ddd-strategic.md` 行并同步 frontend/backend/uiux 三份描述；新增 `content/advanced/ddd.md`（80 行，用户视角：何时用/不启用、角色搭配、项目与任务产物、模板复制命令 `$NAO_SKILLS/...`、触发与验证、非默认门禁/不编造模型，无内部术语堆砌与裸 `.agents/` 路径）；`.vitepress/config.mts` 侧栏加入 `/advanced/ddd` 且构建产物 `advanced/ddd.html` 存在；docs build rc=0、check:links rc=0（130 文件/335 属性/外链 0）、user-view-check rc=0（41 文件）。
- **AC5**：PASS —— 测试 diff：`06` 仅 `CHECK_GOLD_LINE` files 139→142（含 T745 溯源注释）；`98` 同步 `/skills` 18 份并修正 T743 发布后遗留的 npm 版本基线断言 0.66.0→0.67.0（PR 变更点已披露，属 tests/t4/cases 断言同步，非弱化）；`61` 新增 T745 静态断言（17 组 specs + 行数预算 + 禁栈/禁旧技术令牌 + UI 判据归位 + PRD 10 模块 + 旧计数/旧描述残留 + 零越界面 + 不自动生成 domain + YAML 真解析）与变异 A–E。实跑 `61` PASS=178、`06` PASS=401（NOTE=2 白名单）、`98` PASS=169、`42` PASS=45，全 rc=0；`check` rc=0（roles=7 · files=142）、`check:agents` rc=0；files=142 / functions=384 / 例数 87 / 文档 130·335 / user-view 41 全与实况一致；未跑全量（按 AC5，留后续）。
- **AC6**：PASS —— `main...HEAD` 24 文件均在允许改动面内（技能 4 + 检查表 4 + workflow SKILL + skills README + templates 4 + task-idx + T745 任务目录/kickoff/prd/workflow + 文档站 3 + tests 3 + 本报告），无越界文件；`.agents/prompts/**`、`roles.yaml`、`workflows.yaml`、`scripts/`、`bin/`、`package.json`、`product.md`、`notes`、历史任务 0 改动；PR #608 含「文档同步」节与 `Closes #607`，变更点/门禁与实况一致。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按项目「全量放批次收尾/发版前、验收轮不跑」与派单明确要求，本轮不跑，留后续发版/批次 QA。
- 角色卡旧指针修正：`.agents/prompts/backend-developer.md` / `frontend-developer.md` 仍引用已瘦身/迁出的小节；本单红线「不改角色卡（无 version bump）」禁止处理，建议后续另立任务修正并广播。
- 角色卡零改动的静态触发面：case 61 仅以「prompts 无 `ddd-strategic` 串」间接守卫，无组合变异；逐文件零改动由 AC6 `git diff` 人工/命令核对（本轮已核 diff 空）。
- 视觉/UI 呈现人工验收：不适用：本单无用户可见视觉界面变更（仅机制文档与文档站为用户文风文本；`user-view-check` 已过）。
- 合并 / 发布 / tag：不属 QA 验收范围（合并由 RD 在 PM 验收后执行；本单不发布）。

## 结论（放行 / 不放行）

**放行。** AC1–AC6 全部 PASS，门禁 `check=0 · docs-build=0 · repro=na · regression-test=0`（feat 必选 `qa-verify.md` + `check` 齐备），目标用例 06/61/98/42 全 PASS 且 case 61 变异 A–E 有效。已知残留：全量 `test:t4:full` 归发版前/批次 QA；角色卡旧指针与静态守卫残留归后续任务（不阻塞本单）；`product.md` 计数 17 份按 PRD §八留发布任务。
