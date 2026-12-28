# QA 独立验收报告 · T729（OBS-1 文档漂移清理 + tests/t4/run.sh 执行位）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T729-obs1-cleanup/kickoff.md`（chore，无 prd.md）
- 被测：分支 `feat/574-t729` · 提交 `fd3d909`（含 `75f783d` + `fd3d909`）
- 派单范围：独立验收 AC1–AC3 与 PM 裁决的 E2-1 扫描面追加豁免；未跑全量（归发版前）；未改 T728 qa-verify 原文。
- 派单作用域与变异：断言作用域 = 三页关键句 + `tests/t4/run.sh` git mode 100755 + `tests/t4/cases/06-contract-guards.sh` E2 prune/边界断言 + 门禁 rc。既有 E2-1②/③ 双向漂移变异与 E2-1④「截至」标注变异保留并在 case 06 实跑通过；新增豁免/边界断言有效（旧 prune 下 `.nao-fleet/(tasks|discussions)/` 命中 242 个 md，且 T728 `qa-verify.md` 含 pi 版本提及；新 prune 后为 0，`.nao-fleet/task-idx.md` 仍为 1 且在 `E2_DOC_FILES` 内）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：三页旧口径清零、五层模型优先级与可选 `NAO_MODEL_WHITELIST` 口径逐字对齐实现/参考页、互链有效、改动仅限三页。
  - AC2：`tests/t4/run.sh` git mode 100755、内容未改；`./tests/t4/run.sh --list` / `--case 06` 直接执行与 `bash tests/t4/run.sh` 一致。
  - AC3：`check`、`check:agents`、docs build/check:links、user-view-check、case 06/62/74 精确数字；PR #575 正文与 Draft 状态；工作区仅 5 文件变更。
  - PM 裁决项：E2-1 prune 仅追加 `.nao-fleet/tasks/` 与 `.nao-fleet/discussions/`；根级 task-idx 仍在扫描面；T728 原文未改。
- 不测什么：全量 `npm test` / `test:t4:full`（归发版前，开工卡明示本轮勿跑）；视觉/UI 呈现（本任务无 UI 呈现）；文档站其余页面漂移（范围外，只记录不扩修）。
- 风险评估：低。主要风险为文档口径与实现漂移、prune 过宽弱化契约守护；已用实现源码逐项核对 + 旧/新 prune 计数对照 + 基线 case 06 变异断言缓解。

## 分层对齐

- 单元 / 集成 / 端到端 / 夹具：本任务为文档 + shell 测试基础设施，不涉及应用分层代码；case 06 内含副本夹具变异（E2-1②/③/④）与静态契约断言；本报告只跑目标用例与静态门禁。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：适用于本仓测试运行器的做法落在既有 t4 断言与门禁；本次实跑均 PASS/SKIP，无中止。
- 视觉验收四判据：不适用：无 UI 呈现改动。

## 数据通道

- 文档为静态 md 读取；执行位通过 git index mode 与文件系统权限核对；`run.sh` 通过命令行参数（`--list`/`--case`）与退出码/汇总行传递结果；`case 06` 通过 git ls-files 输出与临时夹具副本验证扫描面与变异。子进程场景（直接执行 vs `bash` 执行）已实跑。

## ① 跑了什么命令（逐字）

```bash
git diff 0f0b4f2..HEAD --stat
git diff 0f0b4f2..HEAD -- apps/document/content/quickstart/fleet.md apps/document/content/quickstart/troubleshoot.md apps/document/content/faq.md tests/t4/cases/06-contract-guards.sh
git ls-files -s tests/t4/run.sh
git rev-parse 0f0b4f2:tests/t4/run.sh HEAD:tests/t4/run.sh
git diff 0f0b4f2..HEAD -- .nao-fleet/tasks/T728-feedback-loop/qa-verify.md | wc -l
grep -nE '白名单|NAO_MODEL_WHITELIST|role-model|roles\.models|优先级|默认模型' apps/document/content/quickstart/fleet.md apps/document/content/quickstart/troubleshoot.md apps/document/content/faq.md
grep -nE '宿主默认|白名单里|白名单在|roles\.yaml 的白名单|只接受|默认 > 宿主' apps/document/content/quickstart/fleet.md apps/document/content/quickstart/troubleshoot.md apps/document/content/faq.md
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
./tests/t4/run.sh --list >/tmp/t729-list-direct.txt 2>&1
bash tests/t4/run.sh --list >/tmp/t729-list-bash.txt 2>&1
./tests/t4/run.sh --case 06 >/tmp/t729-c06-direct.txt 2>&1
bash tests/t4/run.sh --case 06 >/tmp/t729-c06-bash.txt 2>&1
bash tests/t4/run.sh --case 62 >/tmp/t729-c62.txt 2>&1
bash tests/t4/run.sh --case 74 >/tmp/t729-c74.txt 2>&1
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
gh pr view 575 --json title,isDraft,body,headRefName,state
git ls-files -- '*.md' | grep -vE '<新/旧 E2_DOC_PRUNE_RE>' | wc -l   # 旧 358 / 新 116；tasks|discussions 旧 242 / 新 0；task-idx 仍 1
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- `./tests/t4/run.sh --list`：rc=0；与 `bash tests/t4/run.sh --list` 输出 diff=0 行
- `./tests/t4/run.sh --case 06`：rc=0 · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）；与 `bash tests/t4/run.sh --case 06` 结果同（仅随机临时目录/会话号不同：PASS=401 · FAIL=0 · SKIP=0 · NOTE=2）
- `bash tests/t4/run.sh --case 62`：rc=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 74`：rc=0 · PASS=16 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 文档站 `build`：rc=0（`build complete in 4.53s`）
- 文档站 `check:links`：rc=0（扫描 124 文件（html 40）· 校验 319 资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件）
- `user-view-check`：rc=0（扫描 39 个文件，未发现裸写机制路径）
- `git ls-files -s tests/t4/run.sh`：`100755 0068c4dd462f73800c85aa2adf4273e2099dcfd1 0 tests/t4/run.sh`；`0f0b4f2` 与 `HEAD` blob 均为 `0068c4dd...`（内容未改，仅 mode 100644→100755）
- 分支净变更 5 文件：三页文档 + `tests/t4/run.sh`（mode only）+ `tests/t4/cases/06-contract-guards.sh`；T728 `qa-verify.md` diff=0 行
- PR #575：state OPEN · isDraft=true · head=feat/574-t729；正文含「## 文档同步」节与 `Closes #574`
- 扫描面独立对照：旧 prune 下 `E2_DOC_FILES` 含 `.nao-fleet/(tasks|discussions)/` 242 篇（其中 T728 `qa-verify.md` 含 pi 版本提及）；新 prune 下 0 篇，`E2_DOC_FILES` 共 116 篇（≥40），`.nao-fleet/task-idx.md` 仍命中 1 篇

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— 三页旧表述 grep 无残留；模型优先级五层逐字对齐 `reference/model-recommendations.md` §优先级（`ensure` 实现：`ROLE_MODEL_CLI` > `MODEL` > `ROLE_MODEL`，`config_apply_manifest` 以 config `roles.models` 覆盖包内 `roles.yaml`；全空不传 `--model`）；`NAO_MODEL_WHITELIST` 口径与 `check_model`（未设放行）+ `nao-fleet.sh -m/--role-model` 解析校验 + `check.sh` 对 `ROLE_MODEL` 校验一致；三页互链 `/reference/model-recommendations`、`/advanced/fleet-config` 且 check:links rc=0；除三页 + 测试文件外无其它文档改动。
- **AC2**：PASS —— `git ls-files -s` 为 100755；blob 与改前一致（内容未改）；`./tests/t4/run.sh --list` 与 `--case 06` 直接执行 rc=0，与 `bash tests/t4/run.sh` 结果一致。
- **AC3**：PASS —— 上述门禁均 rc=0：check（roles=7 files=135）· check:agents · case 06（PASS=401/FAIL=0/NOTE=2）· case 62（PASS=196）· case 74（PASS=16）· docs build/check:links（124 文件/319 属性）· user-view-check（39 文件）；`git show --stat` 核对 5 文件且 run.sh mode-only；PR #575 正文含「文档同步」与 `Closes #574`。
- **PM 裁决项复核（E2-1 扫描面）**：PASS —— `E2_DOC_PRUNE_RE` 仅追加 `\.nao-fleet/(tasks|discussions)/`；注释说明证据类豁免依据并点明根级 task-idx/task-archive 仍受控；既有 E2-1②/③ 双向变异与 E2-1④「截至」变异断言保留且通过；新增两条断言实测有效（旧 prune 该目录 242 篇→新 prune 0 篇；task-idx 仍在扫描面 1 篇）；T728 `qa-verify.md` 原文未改；`bash tests/t4/run.sh --case 06` rc=0，PASS=401 · FAIL=0 · NOTE=2，与 RD 报数一致。

## ④ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：未跑，归发版前批次（开工卡明示本轮勿跑）。
- 文档站其余页面模型/白名单旧口径：范围外，本任务只清理三页，其它页如发现漂移另立任务（仅记录不扩修）。
- 视觉/UI 呈现与浏览器自动化：不适用（无 UI 呈现改动）。

## 结论（放行 / 不放行）

放行。AC1–AC3 与 PM 裁决项全部 PASS，门禁与精确数字齐全；已知残留：文档站其它页若有同类旧口径属另立任务范围，全量回归归发版前。
