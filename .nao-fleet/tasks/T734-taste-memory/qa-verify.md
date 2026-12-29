# QA 独立验收报告 · T734（Taste 决策习惯记忆）

- 状态：已定稿 · 更新：2026-12-29 · Owner：qa
- 指针：`.nao-fleet/tasks/T734-taste-memory/prd.md` §五/§七 AC1–AC6 · `kickoff.md`
- 被测：分支 `feat/585-t734` · 提交 `9ccf47c7f95690469905d57ae6d29b3dbd448485`
- 派单范围：独立验收 T734（AC1–AC6：模板/规程、brief/ensure 注入、check warn-only lint、文档/D4/product 同步、门禁数字、无回归）；未跑全量（归发版前）、未改功能代码。
- 派单作用域与变异：断言作用域 = 独立夹具关键 stdout 行/条目/省略行 + rc + 基线（`9ccf47c^`）输出对比 + check 摘要/-v 明细 + git 状态；独立变异 2 组（去候选过滤、去配额截断）均使原断言必红；另用例 98 自带 3 组变异全过。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0
## 测试计划

- 测什么：AC1 模板/规程与 D4 决策 7 条对齐、≤120 行无表格、不改 prompts；AC2 独立夹具覆盖 shared/role 顺序与文件顺序、仅生效、候选/畸形/坏日期/缺证据/未知段跳过、配额截断与省略行、来源/日期保留、CRLF、无 taste/仅候选与基线逐字一致、`--role` 非法/缺值/多余/重复/别名/挂错子命令 rc=2、只读 git 干净；ensure 同源 `build_system_prompt` 常驻与 `--task` 单次注入且与 brief 同节、调用方传 `role_id`；AC3 check 夹具合法/CRLF/无 taste 零新输出、各类违规摘要+warn-only rc=0 不计 warn、10 类明细原因、别名文件名判未知、只读 md5 不变、既有输出与基线（仅 files 135→138 预期差）一致；AC4 文档/D4/product/侧栏/17 份规程/指针；AC5 门禁精确数字；AC6 无回归与 PR 元数据。
- 不测什么：全量 `npm test` / `test:t4:full`（按项目约束归发版前/批次收尾）；视觉/UI（无 UI 呈现改动，不适用用户验收清单）；真实 herdr pane 拉起（ensure 注入走同源函数 + 调用方静态核对，既有夹具覆盖）。
- 风险评估：最高风险为无 taste 时注入/check 回归或候选/超配额泄漏；以基线逐字对比 + 独立夹具正反断言 + 变异组 + 既有用例 61/75/81/94/95/96/97 缓解。

## 分层对齐

- 模板/规程与文档：纯文本静态核对；注入解析/渲染：脚本函数夹具（shell 层）；check lint：临时仓库副本夹具；门禁：`check`/`check:agents`/T4 用例/文档站/user-view-check/workbench。
- 各态断言：成功（有生效条目注入、合法零输出、违规 warn-only）、失败有输出（`--role` 非法 rc=2、lint 摘要/-v 明细）、失败无输出（无 taste/仅候选/合法 check 零新增）、无凭据/超时（不适用：纯本地文件、无外部服务）；结果均 PASS 且未中止。

## ① 跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --list
for c in 98 06 62 81 94 97; do bash tests/t4/run.sh --case "$c"; done
for c in 61 75 95 96; do bash tests/t4/run.sh --case "$c"; done
npm run docs:build
node apps/document/scripts/check-links.mjs
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh workbench acceptance D4
bash .agents/scripts/nao-fleet.sh workbench acceptance T734
git show --stat --format='%h %s' 9ccf47c
gh pr view 586 --json body,state,isDraft,headRefName,baseRefName,mergeable
bash /tmp/t734-qa-ac2-independent.sh   # 独立夹具：brief/ensure/CRLF/--role 各态 + 基线对比 + 变异 2 组
bash /tmp/t734-qa-ac3-independent.sh   # 独立夹具：check 合法/无 taste/违规/CRLF/-v/只读 + 基线对比
```

## ② 实测数字

- 环境：静默工作区 `git status --porcelain` 为空 · HEAD `9ccf47c`。
- `check`：rc=0 / `check: OK · roles=7 · files=138`（与基线对比仅 files 135→138 为新增 3 个机制文件预期差）。
- `npm run check:agents`：rc=0。
- 目标用例（all `RESULT: PASS`，SKIP=0/DEGRADE=0）：98=PASS 169/FAIL 0/NOTE 0 · 06=PASS 401/FAIL 0/NOTE 2（白名单 static-contract×2；`files=138`、functions 384 三向守恒）· 62=PASS 196 · 81=PASS 129 · 94=PASS 782 · 97=PASS 144；抽查 61=PASS 85 · 75=PASS 27 · 95=PASS 151 · 96=PASS 270。
- 注册用例：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = 87，末行为 98。
- 文档站 `build`：rc=0；`check:links`：rc=0（`扫描 127 个文件（html 41）· 校验 327 个资源属性 · 外链 0 处 · 图标 82 条 / 2 个唯一文件`）；构建产物含 `advanced/taste.html`。
- `user-view-check`：rc=0（`扫描 40 个文件，未发现裸写机制路径`）。
- `workbench acceptance D4`：rc=0（notes/research ✅ · 三 gates ✅ · 缺产物 0）；`T734`：rc=0（kickoff/prd ✅；qa-verify 已落盘）。
- 独立夹具 AC2：54/54 PASS。无 taste `brief` 与 `9ccf47c^` 逐字一致；`ensure` 系统提示除环境锚点路径归一化外与基线逐字一致；无 taste/仅候选零新增；shared 10 + role 5 截断、省略 3 条、候选/畸形/坏日期/缺证据/未知段不注入；brief/ensure `--task`/ensure 常驻 Taste 节逐字同源且仅一次；`--role` 别名/未知/缺值/多余/重复/`--role=qa`/挂 `tasks status` 均 rc=2；CRLF 与 LF 输出逐字一致；夹具 git 干净。
- 独立变异（自跑）：去候选过滤 ⇒ 候选泄漏；去配额截断 ⇒ 超配额条目注入且无省略行（原断言必红）。用例 98 变异 3 组（去候选过滤/去配额截断/去畸形跳过）全过。
- 独立夹具 AC3：35/35 PASS。无 taste/合法（含 CRLF 与 `qa.md`/`rd-infra.md`）零新增输出且与基线一致（仅 files 预期差）；违规夹具摘要恰 1 行、`check: OK`、rc=0、无 `warn=`、不计 warn；`-v` 覆盖 10 类原因与 `文件:行`（含未知文件名/别名 `infra.md` 判未知）；CRLF 与 LF 明细逐字一致且无 CR；taste 文件 md5 前后不变。
- `git show --stat 9ccf47c`：27 files changed, 924 insertions(+), 45 deletions(-)；无 `.agents/prompts/`、workflow 定义、历史任务、release-notes 改动。
- PR #586：`feat/585-t734` → `main`，OPEN，Draft=true，MERGEABLE；正文含 `## 文档同步` 节与 `Closes #585`。

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `taste-memory.md` 80 行（≤120）、0 表格，覆盖来源双轨/单写者/候选生效/2 次阈值/配额 240 字节/优先级红线/退役/非目标；两份模板含 `## 生效`/`## 候选` 与固定格式示例；条目格式可解析且与实现/文档一致；prompts 未改。
- **AC2**：PASS —— 独立夹具 54/54 + 用例 98/97 PASS；shared 先 role 后、文件顺序、仅生效、候选/畸形跳过、超配额截断+省略行、来源/日期保留、CRLF 兼容、无 taste/仅候选与基线一致、`--role` 非法 rc=2、只读 git 干净；`build_system_prompt` 所有调用方经 `host_system_prompt_file` 传 role，`ensure` 带任务/常驻均注入一次且与 brief 同节（Taste 标题唯一）。
- **AC3**：PASS —— 独立夹具 35/35；合法/无 taste 零输出、违规摘要 + `-v` 明细、warn-only rc=0 不改 warn、CRLF 一致、只读不改文件；既有 check 输出（除预期 `files=138`）与基线逐字一致。
- **AC4**：PASS —— `advanced/taste.md`（86 行，侧栏已加入并构建产物存在）、`taste-memory.md`、`05-task-runtime.md`、`comm-templates.md` 可选候选、`pm-operations.md`/`task-completion.md` 指针、`/skills` 17 行 = 实际 17 份扁平规程、README 指针均与实现逐字一致；D4 notes 状态 decided + promoted-to T734 + 决策 7 条，task-idx D4 行 decided，`workbench acceptance D4` rc=0 三 gate；product.md 100 行/10 章/0 表格/17 份/87 例/npm 0.65.1；user-view-check rc=0（40 文件）；文档站 build/check:links rc=0（127 文件/41 html）。
- **AC5**：PASS —— `check`/`check:agents`/文档站 build·check:links/user-view-check/用例 98·06·62·81·94·97 全 rc=0；`files=138`、functions=384 守恒、注册用例 87；变异 3+2 组通过；全量归发版前。
- **AC6**：PASS —— 无 taste 时 `brief`/`ensure`/`check` 输出与基线一致、同源/既有用例（61/75/81/94/95/96/97）不回归；未改角色卡/workflow/历史任务/发布说明；PR 正文含文档同步节与 `Closes #585`；归档行按派单待 PM 合前提交。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按项目约束与派单说明本轮不跑，归发版前/批次收尾。
- 视觉/UI 呈现：无用户可见视觉改动，不适用用户验收清单。
- 真实 herdr 拉起会话验证 ensure 注入：以同源 `build_system_prompt` 夹具 + 调用方传参静态核对 + 既有 ensure 用例覆盖，未实际新建 pane。
- 归档行：按分工由 PM 在验收通过后、合并前提交，本轮未核（非本轮交付）。

## 结论（放行 / 不放行）

放行。AC1–AC6 全部 PASS，门禁 `check=0 · docs-build=0 · regression-test=0`，独立夹具与变异自证覆盖各态；已知残留仅全量测试（发版前）与归档行（PM 合前）。
