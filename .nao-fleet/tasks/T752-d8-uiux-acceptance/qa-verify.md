# QA 独立验收报告 · T752（记录讨论 D8——LLM UI/UX 设计与多角色视觉验收闭环）

- 状态：已定稿（**放行**，返工复验通过） · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T752-d8-uiux-acceptance/kickoff.md`（AC1–AC3；docs 无 prd.md）
- 被测：分支 `docs/621-t752-d8-uiux-acceptance` · 提交 `1db7761`（初验 `2a30d46`；返工复验含 T752-QA-01 订正）
- 派单范围：独立验收 T752（Issue #621，docs，PR #622 Draft）：D8 `notes.md` / `research.md` 落盘、`task-idx.md` D8 行、`workbench acceptance D8`、`check` / `check:agents` / docs build / check:links / user-view-check / `--case 06` / `--case 62`；不跑全量、不实现、不创建后续任务、不合并/发布；只新增/更新本报告。返工复验 `1db7761`（仅 `research.md` L65 一行订正）：核对 diff 范围 + 字段与 models-store 一致 + 复跑 `workbench acceptance D8` / `check`。
- 派单作用域与变异：断言作用域 = D8 两个文件全文逐条对照 kickoff、`task-idx.md` Discussions 段与 diff 文件面、门禁全量输出与精确计数（整文件/整段/指定字段）。变异自证 3 组（临时副本 `/tmp/qa752-mut`，已清理，仓库零改动）：① 删 `research.md` ⇒ `workbench acceptance D8` 的 `research.md：❌ 缺失` / 缺产物 1 个；② 清空 `notes.md` 候选选项段关键字（改标题为「方案对比」）⇒ `options-and-tradeoffs` 由 ✅ 变「未核（人工）」；③ 临时 `task-idx.md` 把 D8 状态 `open` 改 `bogus` ⇒ `NAO_TASKS_ROOT=… check` 退出码 1 并点名 `task-idx.md:107: D8 状态非法: bogus`。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=na
- 返工复验 HEAD=`1db7761`：`check` rc=0（roles=7 · files=144）· `workbench acceptance D8` rc=0（notes/research ✅ · 三门 ✅ · 缺产物 0）；前次全部门禁数字保留（见 ②；本轮仅 docs 1 行订正，无需重跑 docs build/用例）。

## 测试计划

- 测什么：AC1 对照 kickoff 逐项核对 D8 `notes.md` / `research.md`（头字段、现状基础与缺陷、A/B/C/D 方案与代价、倾向/决策、多角色闭环、rubric/截图矩阵/视觉证据块、T-UIUX-1～4 标待用户确认、6 项未决、来源链接/日期/要点/适配三栏/局限，以及仓内事实：`roles.yaml` 模型与 `~/.pi/agent/models-store.json` 实际字段）；AC2 `task-idx.md` D8 行与 `workbench acceptance D8`；AC3 全部门禁实跑 + diff 范围 + 未实现/未立项边界。**初验主发现**：`research.md:65` 声称 models-store 三个默认模型的 `input`/`modalities` 均含 `text`/`image`，实测该文件无 `modalities` 键（0 处），仅 `input:["text","image"]` 成立（模型支持图片的核心结论无误，但字段名属事实不符）；RD 已在 `1db7761` 订正为「三个默认模型 `input` 均含 `text`、`image`」，返工复验确认与文件一致。
- 不测什么：全量测试套件（`npm test` / `test:t4:full`）——docs 任务派单明确不跑，留待批次收尾/发版前；外部网页在线复核（派单核对链接/日期/要点与局限声明，不做逐链接抓取）；功能/视觉呈现（无实现代码与页面改动）；T-UIUX 后续任务（明确不立项）。
- 风险评估：主要风险为讨论记录与仓内事实/调研来源失真、或越界改机制文件；以逐条对照、实测 `roles.yaml` / models-store、全量 diff 与门禁命令缓解。

## 分层对齐

- 内容层：`notes.md` / `research.md` 逐条对照 kickoff 与模板（头部字段/三门标题/列表结构）；索引层：`task-idx.md` Discussions 段解析（`workbench acceptance D8` + 变异验证）；门禁层：`check` / `check:agents` / docs build / check:links / user-view-check / case 06 / case 62。
- 各态断言：成功态 = 全部门禁 rc=0 且精确数字一致；失败态（有输出）= 变异① 缺产物 / 变异② 门禁降为未核 / 变异③ `check` 退出码 1 点名行；失败态（无输出）/ 无凭据 / 超时 = 不适用（纯本地静态文档与本地校验脚本，无鉴权、无外网调用）。
- 数据通道：被测对象为静态 Markdown（`.nao-fleet/discussions/D8-…/{notes,research}.md`）→ `workbench acceptance D8` 读取 `NAO_TASKS_ROOT`（默认当前仓 `.nao-fleet`）下文件路径并输出状态；`check` 经 `NAO_TASKS_ROOT` 解析 `task-idx.md` → 输出 rc/失败行；文档站读取 `apps/document/content/**` 构建输出再被 check-links 扫描；亚 command 无跨进程隐式全局依赖。模型事实经 Node 直接读取 `~/.pi/agent/models-store.json` 取得，无缓存/代理指标。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain
git log --oneline main..HEAD
git diff main...HEAD --stat
git diff main...HEAD --name-only
git diff main...HEAD --numstat
git show --stat --oneline 2a30d46
git diff main...HEAD -- .nao-fleet/task-idx.md
git show 1db7761 --stat --oneline
git show 1db7761 -- .nao-fleet/discussions/D8-uiux-visual-acceptance/research.md
git diff 5b3b259..1db7761 --stat
git diff 5b3b259..1db7761 --name-only
gh pr view 622 --json number,title,state,isDraft,headRefName,baseRefName,body
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash .agents/scripts/nao-fleet.sh workbench acceptance D8
bash .agents/scripts/nao-fleet.sh workbench acceptance T752
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -n "qwen3.8-flash\|glm-5.3-flash\|deepseek-v4.1-flash" .agents/roles.yaml
node -e '<读取 ~/.pi/agent/models-store.json，统计 modalities 出现次数并输出三模型 input 字段>'
git diff main...HEAD | grep -nE '/home/|/Users/|PRIVATE KEY|sk-[A-Za-z0-9]{8,}'
# 变异自证（均在 /tmp/qa752-mut 临时副本，护栏 NAO_TASKS_ROOT，已清理）：
# ① rm <tmp>/.nao-fleet/discussions/D8-uiux-visual-acceptance/research.md
#    NAO_TASKS_ROOT=/tmp/qa752-mut/.nao-fleet bash .agents/scripts/nao-fleet.sh workbench acceptance D8
# ② 清空 notes.md「候选选项」段并把标题改为「方案对比」
#    NAO_TASKS_ROOT=/tmp/qa752-mut/.nao-fleet bash .agents/scripts/nao-fleet.sh workbench acceptance D8
# ③ sed 改 <tmp>/.nao-fleet/task-idx.md 中 D8 状态 open → bogus
#    NAO_TASKS_ROOT=/tmp/qa752-mut/.nao-fleet bash .agents/scripts/nao-fleet.sh check
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=144`
- `npm run check:agents`：rc=0
- `workbench acceptance D8`：rc=0 / `notes.md：✅ 存在` · `research.md：✅ 存在` · `gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅` · `缺产物：0 个`
- `npm --prefix apps/document run build`：rc=0（`build complete in 7.75s`）
- `npm --prefix apps/document run check:links`：rc=0 / `✓ AC7 通过：扫描 130 个文件（html 42）· 校验 335 个资源属性 · 外链 0 处 · 图标 84 条 / 2 个唯一文件（前缀与文件成对）`
- `node apps/user-view-check/check.mjs`：rc=0（`扫描 41 个文件，未发现裸写机制路径`）
- `--case 06`：RESULT: PASS · PASS=401（`grep -c '\[PASS\]'`）· FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）
- `--case 62`：RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 用例数（`run.sh --list | tail -n +2 | wc -l`）：**87**；`functions.txt` 守恒 **384**（case 06 三向断言 PASS）
- 范围 diff：交付 `2a30d46` = 5 文件 **+240 −2**（D8 `notes.md` +90 / `research.md` +88、`task-idx.md` +5 −2、`tasks/T752-…/{kickoff.md +56, workflow.txt +1}`）；当前 `main...HEAD`（`1db7761`）= 6 文件 **+334 −2**（上述 5 文件 + QA 报告 `qa-verify.md` +94）；订正提交 `1db7761` = 1 文件 **+1 −1**（仅 `research.md` L65），`git diff 5b3b259..1db7761 --stat` 同上、无其它改动
- 模型事实实测：`roles.yaml` `uiux-designer=qwen3.8-flash`（L35）· `rd-fe=glm-5.3-flash`（L40）· `qa=deepseek-v4.1-flash`（L49）；`~/.pi/agent/models-store.json` 三者 `input` 均为 `["text","image"]`，全文 `modalities` 出现 **0 次**；`1db7761` 后 `research.md:65` 表述为「三个默认模型 `input` 均含 `text`、`image`」，与文件一致
- 返工复验（`1db7761`，工作区干净）：`check` rc=0（`roles=7 · files=144`）；`workbench acceptance D8` rc=0（notes/research ✅ · 三门 ✅ · 缺产物 0）；`git show 1db7761` 仅 `research.md` L65 一处 +1/−1
- PR #622：OPEN / Draft / head `docs/621-t752-d8-uiux-acceptance` / base `main` / body 含 `Closes #621`；工作区干净、未推送 0、HEAD `2a30d46`
- 敏感值复核：diff 中绝对家目录/私钥/API key 形态 grep 0 命中（grep 无匹配退出码 1，非门禁失败）
- 变异自证：① `research.md：❌ 缺失` + `缺产物：1 个`；② `gates：options-and-tradeoffs 未核（人工）`（原 ✅）；③ `check` 退出码 1 且输出 `task-idx.md:107: D8 状态非法: bogus`

## 缺陷（闭环）

- **T752-QA-01**（轻微 / P3 · **Fixed → Verified**，修复提交 `1db7761`）：原问题：`.nao-fleet/discussions/D8-uiux-visual-acceptance/research.md:65` 写「三个默认模型 `input`/`modalities` 均含 `text`、`image`」，实测 `~/.pi/agent/models-store.json` 中 `modalities` 键 **0 处存在**，三个模型仅有 `input: ["text","image"]`。**复验证据**：`git show 1db7761` 仅 L65 一行改为「三个默认模型 `input` 均含 `text`、`image`」（+1/−1，无其它改动）；实测三者 `input` 均 `["text","image"]`、`modalities` 0 次；返工复验 `workbench acceptance D8` rc=0、`check` rc=0。已关闭。

## ③ 逐 AC 结论

- **AC1**：**PASS**（初验 T752-QA-01 已由 `1db7761` 订正并 Verified；其余逐项 PASS）：① 头字段：`notes.md:5–8` 编号 D8 / open / promoted-to — / 关联含 2027-01-01，`research.md:5–7` 同（关联含 2027-01-01）；② 现状基础与缺陷：notes「现状基础与缺陷」覆盖 design-loop（R1–R6/S1–S5/CP1–CP3/灰模/参考→概念/无上下文外视/四判据/九遍修法）、uiux-design（9 项/BR4/无障碍/反 AI 味/UX Playbook）、frontend-design、webapp-testing、QA 四判据/用户清单、`ui-tokens-check.sh`；缺陷覆盖 `qa.md`/`test-design.md` 禁止面与缺截图矩阵/自检退出条件/rubric/实现后独立视觉门/baseline 均核对在位（文件均存在且口径相符）；③ A/B/C/D 对比与代价齐全（notes「候选选项」）；④ 倾向/决策：先 B 最小闭环、qwen3.8-flash 保持观察、人工异步抽检/例外裁决；⑤ 多角色闭环完整：设计基线前置、RD 自检 ≤3 轮超限列差异不得写通过、无上下文 UIUX 盲评（有图才判/无证据=未核）、QA 硬检查、PM 证据门、用户异步抽检/baseline；⑥ rubric 硬阻断 + 质量维度 + 问题格式；⑦ 截图矩阵（屏×态含 hover/focus/disabled × 视口 320/375/768/1280 × 主题）；PR/qa-verify 视觉证据块与 `visual/` 落点；diff 仅基线/参考非审美裁判；无浏览器降级标未核；⑧ T-UIUX-1～4 明确【待用户确认，不立项，不创建任务】，`task-idx` 中 T-UIUX 0 命中；⑥ 未决 6 项、下一步待用户确认；⑨ research 12 个外部来源链接/日期（Anthropic 2025-11-12、Callstack 2026-10-08 等）/要点与 kickoff 一致，含仓内依据与适配三栏；局限如实（工程博客非严格实验、benchmark 图生代码≠审美、未实测、未逐字全文、阈值待校准），无「未检索到」编造（「未检索到」段写「无」并指回局限/未决）；⑩ 返工复验：L65 已为「三个默认模型 `input` 均含 `text`、`image`」，与 `~/.pi/agent/models-store.json` 一致（`modalities` 0 处），无残留不实字段。
- **AC2**：PASS —— `task-idx.md:107` 在 D7 后新增 `- D8 · LLM UI/UX 设计与多角色视觉验收闭环 · open · pm · — · discussions/D8-uiux-visual-acceptance/`（D7 在 L106）；`workbench acceptance D8` rc=0 且 notes/research ✅ · 三门 ✅ · 缺产物 0（变异验证见上）；D8 保持 open、promoted-to —；T-UIUX 0 命中（未创建任务），其它历史讨论/索引无越界改动。
- **AC3**：PASS —— 实跑 `check` rc=0（roles=7 files=144）· `check:agents` rc=0 · docs build rc=0 · check:links rc=0（130 文件/html 42/335 属性/外链 0/图标 84/2 唯一文件）· user-view-check rc=0（41 文件）· `--case 06` PASS（401 PASS / 0 FAIL / NOTE=2 白名单）· `--case 62` PASS（196 PASS / 0 FAIL / NOTE=0）· 例数 87 / functions 384 不变 · `git diff main...HEAD --stat` 仅 D8 两文件 + `task-idx.md` + T752 `kickoff.md`/`workflow.txt` + QA 报告 `qa-verify.md`（订正 `1db7761` 仅 `research.md` L65 +1/−1；未改代码/脚本/角色卡/技能/模板/检查表/文档站/product/角色模型/历史讨论/发布说明）；PR #622 Draft 含「文档同步」节 + `Closes #621`；归档行与空闲快照未在本轮（按 kickoff 待 PM 合前提交，属预期非缺陷）。

## ④ 未覆盖项与理由

- 全量测试套件（`npm test` / `test:t4:full`）：不适用 —— docs 任务派单明确不跑全量，归批次收尾/发版前。
- 外部网页链接在线可达性与原文逐字核验：不适用/未核 —— 本轮按 kickoff 核对链接/日期/要点一致与局限声明，未做逐链接抓取（`research.md` 已如实声明「未逐字审阅所有引用全文」）。
- 功能/交互/视觉呈现验证：不适用 —— 本次仅讨论记录与索引，无实现代码与页面改动，无用户验收清单需求。
- 归档行/空闲快照：未做 —— 属 PM 合前职责（kickoff 红线），不属 QA 交付。

## 结论（放行 / 不放行）

**放行**：AC1–AC3 全部 PASS；初验唯一缺陷 T752-QA-01 已由 `1db7761` 修复并复验关闭，订正仅 `research.md` L65 一行（字段描述与 `~/.pi/agent/models-store.json` 一致：`input` 含 `text`/`image`，`modalities` 0 处）；返工复验 `workbench acceptance D8` rc=0、`check` rc=0，前次全部门禁实跑数字保留（仅 docs 1 行订正，无需重跑 build/用例）。三身份：**可否 = 能（AC1–AC3 全 PASS，无开放缺陷）**；**范围外（未做） = 2 项**（全量套件按派单不跑；归档/快照归 PM 合前）；**发现 = 1 项已关**（T752-QA-01，轻微/P3，`1db7761` Fixed→Verified，未开机制 Issue）。
