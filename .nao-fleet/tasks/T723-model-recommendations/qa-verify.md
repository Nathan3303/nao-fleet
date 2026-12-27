# QA 独立验收报告 · T723（文档站角色与模型推荐搭配页）

- 状态：待确认 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T723-model-recommendations/kickoff.md`
- 被测：分支 `feat/562-t723` · 提交 `e22458e`（初验 `16248e4`，DEF-1 修复 `e22458e` 复验）
- 派单范围：独立验收 T723（AC1–AC4 + PR 校验）+ DEF-1 复验；未做：全量 `npm test` / `test:t4:full`（归发版前）。
- 派单作用域与变异：静态断言作用域 = 页面关键口径逐条对实现源码/help + 侧栏/互链 + 无表格 + 4 文件 diff + 门禁 rc；无代码改动，无需代码变异；DEF-1 已以 `config.sh:250-253` 反事实核对并闭环。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：AC1 页面内容齐全/无品牌硬编码/无表格；AC2 配置方式、优先级、白名单、拉起 `--model` 与实现逐条核对；AC3 侧栏/互链/user-view-check/build/check:links；AC4 门禁精确数字与 diff 面；AC5 PR 正文。
- 不测什么：全量套件（发版前）；视觉呈现（纯文档页，无浏览器自动化）。
- 风险评估：最高风险为页面口径与实现漂移（已核出 DEF-1，其余逐条一致）。

## 分层对齐

- 本轮为文档静态核对 + 门禁命令执行，无单元/集成/E2E 分层代码。
- 各态断言：门禁各态均 PASS/SKIP 不中止（case 06 NOTE=2，06/62/74 无 FAIL）；无失败态需处理。

## 数据通道

- 文件静态核对（页面 vs `config.sh` / `ensure.sh` / `nao-fleet.sh` / `host-pi.sh` / `check.sh` / `roles.yaml`）+ 命令 stdout/rc；无跨进程数据传递。

## ① 跑了什么命令（逐字）

```bash
git status --short && git branch --show-current && git log --oneline -3   # 静默：空输出；HEAD=e22458e
git show --stat e22458e && git show e22458e -- apps/document/content/reference/model-recommendations.md
git show --stat 16248e4
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
node apps/user-view-check/check.mjs apps/document/content/reference/model-recommendations.md
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 74
gh pr view 563 --json title,state,isDraft,body,baseRefName,headRefName
```

## ② 实测数字

- 静默工作区：门禁前 `git status --porcelain` 为空；HEAD `e22458e`（复验）；初验 HEAD `16248e4`。
- `check`：rc=0 · `check: OK · roles=7 · files=134`
- `npm run check:agents`：rc=0（tsc 无错）
- 文档站 `build`：rc=0（vitepress build complete 4.06s）
- 文档站 `check:links`：rc=0 · `扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件`
- `user-view-check`：rc=0 · `扫描 39 个文件，未发现裸写机制路径`（新增页单文件复跑 rc=0；新页前内容 md=38 → 现 39，含新页）
- `--case 06`：PASS · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单命中 2：static-contract）
- `--case 62`：PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 74`：PASS · PASS=16 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `git show --stat e22458e`：仅 1 文件（model-recommendations.md）1 行改动；页面第 32 行已改为「键写角色 id（…，推荐）；写别名会被归一到角色 id」，同页「别名/alias」仅 1 处。
- `git show --stat 16248e4`：仅 4 文件（README.md、config.mts、fleet-config.md、model-recommendations.md），新增页 89 行；`|` 字符 0、品牌词（deepseek/claude/gpt/gemini/opencode/qwen）0。
- 页面互链：`/advanced/fleet-config`、`/faq`、`/quickstart/fleet`；`.pi/nao-fleet.sh` 与 `$NAO_SKILLS/.agents/scripts/nao-fleet.sh` 等价路径均可达。

## 缺陷（闭环）

- DEF-1（Fixed `e22458e` → Verify PASS → Closed）：页面第 32 行措辞已与 `config.sh:250-253` 的别名归一行为一致，不夸大（确标「推荐」）；复验门禁全绿（详见 `defects.md`）。
- OBS-1（观察项，不阻断）：`quickstart/fleet.md:60`、`quickstart/troubleshoot.md:26`、`faq.md:70` 仍写「roles.yaml 白名单」或优先级漏 `config.yaml`，属本单 4 文件之外的既有文档漂移，不在 AC3 范围；建议另立文档清理任务。

## ③ 逐 AC 结论

- **AC1**：PASS —— 默认继承 pi 默认/不硬编码（页 8/14–16 行）；`roles.models`、`--role-model`、`-m`、优先级 5 层、`NAO_MODEL_WHITELIST`（未设置不校验/逗号 glob/CLI 解析期校验/配置与 roles.yaml 由 check 校验）、拉起追加 `--model`（`host-pi.sh:21`）、七角色能力画像、踩坑齐备；无品牌/型号硬编码；无表格。
- **AC2**：PASS —— 逐条与源码一致：优先级 `ROLE_MODEL_CLI > MODEL > ROLE_MODEL`（`ensure.sh:617`）；白名单 `check_model`（`ensure.sh:11-24`）与 `check.sh:1248-1254`；配置名 `.nao-fleet/config.yaml`；`--model` 注入（`host-pi.sh:21`）；`roles.models` 键别名经 `config.sh:250-253` 归一，页面第 32 行已同步（DEF-1 Closed）。
- **AC3**：PASS —— 侧栏加入（`config.mts:45`）；`fleet-config.md:51` 与 `README.md:36` 互链；`user-view-check` rc=0（39 文件含新页）；build/check:links rc=0。
- **AC4**：PASS —— 上述门禁全绿精确数字；`16248e4` 仅 4 文件纯文档。
- **AC5**：PASS —— PR #563（Draft，main ← feat/562-t723）正文含「文档同步」节与 `Closes #562`；归档行待 PM 合前提交。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：未跑，按攒批/发版前口径归 QA 发版前；视觉呈现项：不适用（纯文档内容页，无浏览器自动化）。

## 结论（放行 / 不放行）
放行。AC1–AC5 全绿；DEF-1 已 Verify 关闭（修复 `e22458e`，页面第 32 行与实现一致，复验门禁全绿）。已知残留：OBS-1（其它文档页既有口径漂移，不阻断本单，建议另立清理任务）；全量归发版前。

