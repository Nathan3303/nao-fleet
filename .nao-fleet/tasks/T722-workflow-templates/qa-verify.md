# QA 独立验收报告 · T722（Workflow 产物模板统一与 tasks brief 模板指针）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T722-workflow-templates/prd.md` §七 AC1–AC5 · `kickoff.md`
- 被测：分支 `feat/560-t722` · 提交 `65a2c92`（PR #561 · Draft）
- 派单范围：独立验收 T722（模板 + `tasks brief` 模板与门禁段 + checklists/文档同步 + 门禁与变异 + QA 报告落盘）；全量 `npm test` / `test:t4:full` 不跑（归发版前）。
- 派单作用域与变异：断言作用域 = `tasks brief` 新增段与既有段基线对比、模板文件内容、指针存在性、命令 rc；独立抽查变异 3 组（去模板段 / 去模板指针 / 去 canonical 行）均命中必红。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> 按 T722 workflow（feat：gates `qa-verify.md` / `check`）保留适用项；无 repro gate 写 `na`。
> 映射：`0` 通过 · 正整数 失败 · `na` / `未跑` 未核（未跑）· 其它非法值未核（格式无效）。

## 测试计划

- 测什么：AC1 模板齐全/内容/映射/无敏感路径；AC2 六类 workflow + 未声明 + 未知 + 缺模板夹具的 brief 输出、既有段逐字基线、用例 81；AC3 清单指针与文档/README 同步、docs 站 build/check:links、user-view-check；AC4 全部门禁 rc 与精确数字、变异 ≥2 组、functions.txt 守恒；AC5 改动边界、PR 正文、归档行状态。
- 不测什么：全量 `npm test` / `test:t4:full`（派单明确归发版前，本轮勿跑）；视觉/UI 呈现（纯 CLI/文档任务，不适用）；真实用户仓安装（本任务不改安装/入口）。
- 风险评估：最高风险为 brief 既有输出被新段改写或模板指针失效；已用旧版本脚本对同夹具做逐字基线 diff，并逐个校验指针文件真实存在。

## 分层对齐

- 单元/契约：case 81 断言模板内容、六类 workflow 映射、未声明/未知/缺模板各态与变异自证。
- 集成/CLI：真实 `nao-fleet.sh tasks brief` 夹具实跑（mktemp 临时目录，已清理），并与 `65a2c92^` 旧脚本同夹具输出对比。
- 文档/用户视角：文档站 build/check:links、user-view-check、文档代码块与 brief 实际输出逐字比对。
- 各态断言：成功（六类/未声明/未知/缺模板 rc=0）PASS；失败有输出（缺任务/缺字段/缺必需文件 rc≠0 点名，case 81）PASS；失败无输出 SKIP（不适用：错误均点名输出）；无凭据 SKIP（本地只读渲染，无外部凭据）；超时 SKIP（同步渲染无超时分支）。

## 数据通道

- 被测实现读取任务目录 `workflow.txt` / `kickoff.md` / `prd.md` / `brief.md` 与 `$NAO_FLEET/.agents/workflows.yaml`（文件通道），经 stdout 与退出码返回；无跨进程数据传递。子 shell 夹具实跑覆盖读文件与缺文件路径。

## ① 跑了什么命令（逐字）

```bash
export NAO_SKILLS="$PWD" NAO_FLEET="$PWD"
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run docs:build
npm --prefix apps/document run check:links
bash tests/t4/run.sh --case 81
bash tests/t4/run.sh --case 94
bash tests/t4/run.sh --case 95
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 06
bash .agents/scripts/nao-fleet.sh workbench acceptance T722
# 独立夹具（mktemp 临时目录，已清理）：六类 workflow + 未声明 + 未知 brief，
# 与 git archive 65a2c92^ 的旧脚本输出逐字基线比对；删除副本 qa-verify.md.example 验缺模板；
# 独立变异 3 组：去 `## 模板与门禁`、去 prd.md 指针映射、去 canonical 门禁行
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=134`
- `npm run check:agents`：rc=0
- `bash tests/t4/run.sh --case 81`：rc=0 · RESULT: PASS · PASS=129 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 94`：rc=0 · RESULT: PASS · PASS=681 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 95`：rc=0 · RESULT: PASS · PASS=151 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 62`：rc=0 · RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 06`：rc=0 · RESULT: PASS · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2：`06:static-contract` ×2）
- 文档站 `npm run docs:build`：rc=0（build complete in 4.49s）
- `npm --prefix apps/document run check:links`：rc=0（扫描 121 个文件，html 39 · 校验 311 个资源属性 · 外链 0 处）
- `node apps/user-view-check/check.mjs`：rc=0（扫描 38 个文件，未发现裸写机制路径）
- `functions.txt`：`# total: 375` 守恒（本提交未改该文件）
- 独立夹具：六类 workflow 均 rc=0 且指针文件全部 `PTR_OK`；未声明/未知 rc=0；feat/未声明/未知旧段与 `65a2c92^` 逐字一致；05-task-runtime 两块示例与 brief 实际输出逐字匹配，workbench 示例逐字匹配；删模板副本输出 `缺模板（$NAO_SKILLS/.agents/templates/task/qa-verify.md.example）` 且 rc=0
- 独立变异：去模板段 heading 计数 0；去 prd.md 指针计数 0；去 canonical 门禁行计数 0（三组均令对应断言必红）
- 变更边界：`git diff --name-only 65a2c92^ 65a2c92` 17 文件，未改 `workflows.yaml` / `check` / 角色卡 / 历史任务与发布说明；新模板无绝对家目录路径/真实数据命中
- PR #561：正文含「文档同步」节与 `Closes #560`（workbench acceptance 实测 `正文含 Closes #n：是（#560）`）

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— 3 个新模板存在且含 canonical 门禁行、`被测：分支 … · 提交 <sha>`、fix-note 7 节、repro 环境/前置数据/`repro.*` 说明；既有 kickoff/prd/discussion 模板指针与六类 workflow artifacts/gates 映射一致；模板无 `/home/` 等绝对路径/真实数据；user-view-check rc=0。
- **AC2**：PASS —— 六类 workflow 夹具 brief rc=0，末尾 `## 模板与门禁` 类型/产物/门禁/模板指针齐全且指针文件真实存在；未声明/未知旧口径提示且 rc=0；缺模板标 `缺模板（…）`；旧段与 `65a2c92^` 逐字一致；`--case 81` PASS=129；94/95/62/06 均 PASS。
- **AC3**：PASS —— qa/rd-infra/deliverable-docs/task-completion 仅加指针；05-task-runtime/workbench 示例与 brief 实际输出逐字一致；README 同步且统一 `$NAO_SKILLS`；user-view-check rc=0；docs build/check:links rc=0。
- **AC4**：PASS —— `check` rc=0（roles=7 files=134）、`check:agents` rc=0、case 81/94/95/62/06 全 PASS（06 NOTE=2 白名单）、docs build/check:links rc=0、user-view-check rc=0；变异 3 组通过；functions.txt 375 守恒。
- **AC5**：PASS —— 既有 brief 旧段逐字不回归；未改 workflows.yaml/check/角色卡；PR 正文含「文档同步」与 `Closes #560`。残留：归档行尚未落盘（`workbench acceptance` 显示 task-archive 缺归档行），按派单说明由 PM 合前提交，非本验收阻断。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按派单与 AGENTS.md 约定归发版前，本轮未跑。
- 视觉/UI 呈现：不适用（纯 CLI 与文档变更，无界面呈现）。
- 真实用户仓安装/升级：不适用（本任务不改安装器/入口；user-view-check 已覆盖用户视角路径）。

## 结论（放行 / 不放行）

放行。AC1–AC5 均 PASS，目标门禁与文档门禁全绿、变异 ≥2 组命中；已知残留两项：全量测试归发版前，归档行按派单由 PM 合前提交。
