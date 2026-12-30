# QA 独立验收报告 · T742（本仓角色默认模型配置 qa/rd-fe）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T742-role-model-config/kickoff.md`（chore workflow，无 prd.md）
- 被测：分支 `feat/601-t742` · 提交 `8d85049`（RD 交付提交；分支含 PM 立项 `task-idx.md` / `workflow.txt`）
- 派单范围：独立验收 T742——包内默认与事实、模型解析验证、文档一致性、目标用例与门禁、PR 正文核对；不跑全量（归 T743 发版前）、不发布、不改功能代码。
- 派单作用域与变异：只读核对 + 实跑现有门禁/目标用例；`--case 74` 自带夹具变异（未知角色、白名单不命中 fail loud；config 覆盖与 CLI 优先级互证），另核对分支 diff 文件面与全仓 grep 残留。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=na

> chore 任务仅 `qa-verify.md` + `check` 为门禁；另按派单执行 docs-build / check:links / T4 目标用例。

## 测试计划

- 测什么：
  - AC1 包内 `roles.yaml` 精确映射与其余角色无 `model`；顶部注释；`config.yaml` 缺席；分支 diff 范围（9 文件交付 + PM 2 文件，无禁改项）。
  - AC2 模型解析：`--case 74` 实跑经 herdr-double 断言 `qa→deepseek-v4.1-flash`、`rd-fe→glm-5.3-flash`、`uiux-designer→qwen3.8-flash`、`pm/arch-designer/rd-be/rd-infra` 不传 `--model`；临时 `config.yaml roles.models` 覆盖仍优先、`--role-model`/`-m` 优先级不变；三个 id 在 opencode-go models-store 只读存在。
  - AC3 文档一致性：5 个文档变更 diff + 全仓残留 grep + 页面优先级 5 层 + docs build/check:links + user-view-check。
  - AC4 测试：`--case 74/78/06/62/17` 实跑 PASS、files=139 / functions=384 守恒。
  - AC5 PR #602 标题/正文「文档同步」节与 `Closes #601`。
- 不测什么：全量 `npm test`（按派单归 T743 发版前）；真实外部 provider 实机拉起（只读核对 models-store）；视觉/UI 呈现（不适用，本单无 UI 呈现变更）；发版/tag（不在本单）。
- 风险评估：中低端默认模型 id 依赖 OpenCode Go provider；文档已说明其它 provider 用 `roles.models`/CLI 覆盖，且不改包内 `roles.yaml`。

## 分层对齐

- 配置层（`roles.yaml` 解析 + `load_manifest`/`config_apply_manifest`）：`--case 74` ⓪/①/③b、`--case 78` 解析/合并/无文件零变化 PASS。
- 命令层（`ensure` 参数解析与优先级、白名单）：`--case 74` ②/③/④ PASS。
- 集成/契约（静态契约、模板/帮助/函数守恒）：`--case 06/62/17` PASS；`check` / `check:agents` rc=0。
- 各态断言：成功（`--case 74` ⓪/①/②/③/③b rc=0）；失败有输出（未知角色、白名单不命中点名）；无配置（`--case 78` ⑤ 无文件零变化）；超时态不在本单范围（未触达）。

## 数据通道

- 模型取值自包内 `.agents/roles.yaml` 经 `load_manifest` 解析到 `ROLE_MODEL[]`，再与 `.nao-fleet/config.yaml` 的 `roles.models`、CLI `-m`/`--role-model` 按 `ROLE_MODEL_CLI > MODEL > ROLE_MODEL` 合并（`ensure.sh:622`），最终经 `host_spawn_cmd` 拼成 `exec pi ... --model <id>`；`--case 74` 通过 `T4_HERDR_CALL_LOG` 检查后端收到的真实命令串（子进程实跑）。

## ① 跑了什么命令（逐字）

```bash
git show --stat --oneline 8d85049
git diff --stat main...HEAD && git diff --name-status main...HEAD
test ! -e .nao-fleet/config.yaml
awk -F': *' '/^  [a-z][a-z0-9-]*:$/{r=$1; sub(/^  /,"",r)} /^    model:/{print r "=" $2}' .agents/roles.yaml
node -e '...models-store.json 只读检索 deepseek-v4.1-flash / glm-5.3-flash / qwen3.8-flash...'
grep -rn "不自带\|不硬编码\|不写死\|不配置模型\|不写 *= *宿主默认\|无默认模型\|没有默认模型" README.md docs/INSTALL.md apps/document/content/
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run docs:build
npm --prefix apps/document run check:links
bash tests/t4/run.sh --case 74
bash tests/t4/run.sh --case 78
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 17
gh pr view 602 --json title,body,state,headRefName,isDraft
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=139`
- `npm run check:agents`：rc=0（tsc 无错误）
- `--case 74`：RESULT: PASS · PASS=39 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 78`：RESULT: PASS · PASS=50 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 06`：RESULT: PASS · PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2：`06:static-contract`×2）；含 files=139、functions=384 三向守恒 PASS
- `--case 62`：RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `--case 17`：RESULT: PASS · PASS=49 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 文档站 `build`：rc=0（`build complete in 8.25s`）
- 文档站 `check:links`：rc=0（`扫描 127 个文件（html 41）· 校验 327 个资源属性 · 外链 0 处`）
- `user-view-check`：rc=0（扫描 40 个文件，未发现裸写机制路径）
- 包内默认解析（独立 awk 核对）：`uiux-designer=qwen3.8-flash`、`rd-fe=glm-5.3-flash`、`qa=deepseek-v4.1-flash`（其余 4 角色无 `model`）
- models-store 只读：三个 id 均存在于 `opencode-go.models`（`deepseek-v4.1-flash`、`glm-5.3-flash`、`qwen3.8-flash`）
- 分支 diff：10 文件 = 交付 `8d85049` 9 文件 + PM 立项 `task-idx.md`/`workflow.txt`；`.nao-fleet/config.yaml` 不存在；无 package.json/package-lock.json/product.md/角色卡/脚本/CLI/workflow 定义/历史任务改动
- 残留 grep：文档/README/INSTALL 仅命中 `nao-fleet.md:108` 的「不写 = 宿主默认工具集」（`tools` 字段，与模型无关）；历史任务 T723/T724 文档未改（属历史记录，不在本单范围）

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `.agents/roles.yaml` 精确写 `uiux-designer=qwen3.8-flash` / `rd-fe=glm-5.3-flash` / `qa=deepseek-v4.1-flash`，其余 4 角色无 `model`；顶部注释说明包内默认与覆盖/白名单；`git show --stat 8d85049` 含删除 `.nao-fleet/config.yaml`；现仓不存在 `.nao-fleet/config.yaml`；diff 无禁改项。
- **AC2**：PASS —— `--case 74` 39 断言全 PASS：包内 3 角色默认映射、其余 4 角色不传 `--model`、临时 `config.yaml roles.models.qa` 覆盖包内默认、`--role-model` 高于 config/`-m`、`-m` 覆盖 `roles.yaml` 默认、非法角色/白名单 fail loud；独立 awk 解析一致；三个 id 在 opencode-go models-store 存在。
- **AC3**：PASS —— `model-recommendations.md` 已改为包内 3 角色中低端默认 + 其余继承 pi 默认 + 下游 provider 缺失时 config/CLI 覆盖 + 5 层优先级（`--role-model` > `-m` > config `roles.models` > 包内 `roles.yaml` > pi 默认），无「不自带/不硬编码默认」残留；`fleet-config.md`/`faq.md`/`README.md`/`docs/INSTALL.md` 同步；全仓残留 grep 仅 `tools` 字段与历史任务记录；docs build rc=0、check:links rc=0（127 文件/327 属性）、user-view-check rc=0（40 文件）。
- **AC4**：PASS —— `--case 74` PASS（39 断言，夹具改用无默认角色 `pm` 注入并补包内默认/覆盖/优先级断言）；`--case 78` PASS；`--case 06` PASS（NOTE=2 均在白名单）；`--case 62` PASS；`--case 17` PASS；files=139、functions=384 守恒；`check` rc=0（roles=7 files=139）、`check:agents` rc=0。
- **AC5**：PASS（归档行除外待 PM） —— PR #602 标题已更新、正文含「文档同步」节与 `Closes #601`，Draft；归档行按派单由 PM 合前提交。

## ④ 未覆盖项与理由

- 全量 `npm test` 未跑：按派单明确归 T743 发版前，本轮不跑。
- 真实下游/其他 provider 实机拉起未做：只读核对 models-store 与文档口径；非本单门禁要求。
- 视觉/UI 呈现：不适用（本单无 UI 呈现变更）。
- 归档行：未由 QA 添加，按派单/红线归 PM 合前提交。

## 结论（放行 / 不放行）

放行。AC1–AC4 全 PASS、AC5 除 PM 归档行外满足；目标用例与全部门禁 rc=0，无缺陷、无残留矛盾；已知残留仅全量归 T743、归档行由 PM 合前提交。
