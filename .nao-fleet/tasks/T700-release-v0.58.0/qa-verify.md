# QA 独立验收报告 · T700 准备 v0.58.0 发布

- 任务：T700（Issue #514）· 复验 HEAD `dbb97ece142d648f5b286830d586eba5187e5b88`（分支 `feat/514-release-v0.58.0`，PR [#515](https://github.com/Nathan3303/nao-fleet/pull/515) Draft）· 验收人：qa · 日期：2026-12-25
- 首轮验收：HEAD `fc7cd94` 全量门禁用例 23 FAIL（阻塞项 `DEF-700-01`）；RD 修复提交 `dbb97ec` 后本报告为**独立复验**结果
- 环境：GNU bash / Node（随仓工具链）· 工作区静默（跑前/跑后 `git status --porcelain` 均为空）· 无并行门禁进程 · 全量重跑仅 1 次
- **最终结论：放行**（AC1–AC5 通过/待发布后闭环；全量门禁 84/84 PASS，SKIP=0、DEGRADE=0、FAIL=0；`DEF-700-01` 已 Closed）

## ① 跑了什么命令（逐字，本轮复验在 HEAD `dbb97ec`）

1. `git status --porcelain` → 空；`git log --oneline -4`；`git show --stat dbb97ec`；`git show dbb97ec -- tests/t4/cases/23-ensure-pm-update-check.sh`；`git show dbb97ec -- .agents/scripts/fleet/lib/workbench.sh`
2. 守卫作用域静态核对：`awk` 提取 `workbench_release_verify()` 函数体；遍历 `.agents/scripts/fleet/lib/*.sh` grep 非注释行 `npm view|gh release` 与 `curl|wget`
3. 变异正控（每步后 `cp` 还原并 `git diff --stat` 为空）：
   - 基线 `bash tests/t4/run.sh --case 23`
   - 在 `.agents/scripts/fleet/lib/status.sh` 末尾注入 `npm view nao-fleet version >/dev/null 2>&1 || true` 后跑 `bash tests/t4/run.sh --case 23`
   - 在 `.agents/scripts/fleet/lib/workbench.sh` 的 `workbench_release_verify()` 函数体内注入 `curl -s https://example.com >/dev/null 2>&1 || true` 后跑 `bash tests/t4/run.sh --case 23`
4. 目标用例：`bash tests/t4/run.sh --case 23` · `--case 95` · `--case 94` · `--case 06` · `--case 62`
5. `bash .agents/scripts/nao-fleet.sh check`
6. `npm run check:agents`
7. `node apps/user-view-check/check.mjs`
8. `npm run build --prefix apps/document`
9. `npm run check:links --prefix apps/document`
10. `bash .agents/scripts/nao-fleet.sh workbench release prep T700`
11. `npm run test:t4:full`（即 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`；全量重跑仅 1 次，墙钟 `date +%s` 前后实测）

## ② 实测数字（HEAD `dbb97ec`，静默工作区）

### 守卫作用域与变异正控

- 修复 diff 仅两文件：`tests/t4/cases/23-ensure-pm-update-check.sh`（+32/−4 行）与 `.agents/scripts/fleet/lib/workbench.sh`（+2 行注释）
- 作用域确为**函数体级**：`awk '/^workbench_release_verify\(\)/{f=1} f{print} f&&/^}/{exit}'` 精确提取函数体（796–952 行）；豁免仅针对该函数体内 `npm view` / `gh release`；`curl|wget` 仍在常量块外全局扫描（含该函数体）；注释行不参与代码扫描
- 静态扫描复核：非注释 `npm view|gh release` 仅出现于 `workbench.sh` 的 `workbench_release_verify` 函数体（L824/L825/L827/L901/L911）；其它 lib 文件 0 处；非注释 `curl|wget` 全部 lib 0 处
- 基线用例 23：rc 0 · 断言通过 109 / 失败 0 · `RESULT: PASS`（SKIP 0 · DEGRADE 0 · NOTE 0 · 白名单 0）
- 变异 1（`status.sh` 注入 `npm view`）：用例 23 失败、rc 非 0；命中 `AC7 除常量块与 workbench_release_verify 外无 npm view / gh release…（实际=5994: npm view nao-fleet version …）`；还原后 diff 空
- 变异 2（`workbench_release_verify` 内注入 `curl`）：用例 23 失败、rc 非 0；命中 `AC7 fleet 内除常量块外全局无 curl / wget…（实际=10104: curl -s …）` 与 `AC7 作用域内仍禁 curl / wget（期望=0 实际=1）`；还原后 diff 空
- 结论：豁免未放宽红线，正控/负控均按预期翻转

### 发布前全量门禁（重跑 1 次）

- `npm run test:t4:full`：**rc=0** · 墙钟 **876s**（14m36s）· 用例 **84/84 PASS**（汇总行 `84 PASS` / `FAIL·MISSING·NOT_RUN` 0；`^===== 用例 ` = 84）· **FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17**（白名单 17/17 命中）· 断言 `^  \[PASS\]` = **4626**、`^  \[FAIL\]` = **0** · 汇总行 `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 缓存目录 `/tmp/nao-t4.xx84NS`（已清理）· 跑后工作区仍干净
  - 首轮失败用例 23 本次 PASS；用例 94（T698 workbench）与 95（T699 release assistant）均 PASS

### 其余门禁与目标用例

- `bash .agents/scripts/nao-fleet.sh check`：**rc=0** · `check: OK · roles=7 · files=128`（生效后端 `NAO_TERMINAL=app`）
- `npm run check:agents`：**rc=0**（`tsc -p tsconfig.agents.json` 无输出）
- `node apps/user-view-check/check.mjs`：**rc=0** · 扫描 37 个文件，未发现裸写机制路径
- `npm run build --prefix apps/document`：**rc=0** · `build complete in 4.12s`（旧产物已清理）
- `npm run check:links --prefix apps/document`：**rc=0** · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件
- `bash .agents/scripts/nao-fleet.sh workbench release prep T700`：**rc=0** · 发版说明「存在：是 / 状态：待核验 / 无表格 / 标题版本：v0.58.0」；版本一致 `package.json=0.58.0 · package-lock.json=0.58.0`；PR #515 OPEN、正文含「文档同步」与 `Closes #514`；门禁数字解析为 `exit=0 · PASS=84 · SKIP=0 · DEGRADE=0 · NOTE=17 · FAIL=0`；台账仍有 T700 行（待归档流程）、task-archive 缺归档行（待 PM 合并前补）
- 目标用例：`--case 23` rc=0（断言通过 109 / 失败 0）· `--case 95` rc=0（235 / 0）· `--case 94` rc=0（316 / 0）· `--case 06` rc=0（715 / 0，NOTE 2 白名单 2）· `--case 62` rc=0（911 / 0）

### 版本面与发版说明（沿用首轮核对，HEAD `dbb97ec` 未新增改动）

- `package.json` version = **0.58.0**；`package-lock.json` 顶层与 `packages[""]` version = **0.58.0**；相对 origin/main 仅版本行变化，依赖未动；无功能代码改动（本次修复只改测试守卫与注释）
- 分支基于 main（merge-base = origin/main = `2335753`）；工作区干净；tag `v0.58.0` 尚未创建（合并前预期）
- 发版说明：标题 `# v0.58.0`、状态「待核验」、无表格、用户正文无内部编号、覆盖 v0.57.0 之后用户可见变化（workbench / release 配置）
- PR #515 正文含「文档同步」一节与 `Closes #514`；文档站 `05-task-runtime.md` / `fleet-config.md`、README 已含 `workbench` / `release` 说明

## 逐 AC 结论（复验重判）

- **AC1：PASS**（含 2 条非阻塞注记）——版本号两处 0.58.0 且依赖未动；notes 状态「待核验」、无表格、用户正文无内部编号、覆盖 v0.57.0 之后用户可见变化；PR 正文含「文档同步」一节与 `Closes #514`。
  - 注记 1：notes 用户正文含 `workbench` / `release.kind` / `.nao-fleet/config.yaml` 等面向用户的命令/配置名（非内部编号），按 AC1 判据通过。
  - 注记 2：notes「技术细节」仍写门禁「83/83 PASS」，实际全量用例为 **84/84 PASS**（T699 新增用例 95 后总数 84）；建议 PM 合并前改为 84/84，非 AC 阻塞。
- **AC2：待发布后验证（当前不触发，前提合规）**——notes 状态保持「待核验」，未出现「已核验」；npm `latest` / integrity 核验待用户 `npm publish` 后由 PM 按唯一判据执行。
- **AC3：PASS**（发布前部分）——分支基于 main、工作区干净、其余门禁全 rc=0；tag `v0.58.0` 待合并后由 PM 指向 main 合并提交创建（合并前预期状态）。
- **AC4：PASS**——全量门禁 rc=0、84/84 PASS、FAIL=0、SKIP=0、DEGRADE=0、NOTE=17；无中止条件触发。
- **AC5：部分待 PM/发布后（当前无违背）**——notes 为唯一权威落盘、标题裸 `v0.58.0`；Release 未建（建时须 `--notes-file` 同源）；`task-idx` 仅 T700 进行中行，归档行按 T692 新规待 PM 验收通过后、合并前随本分支提交；PR 正文含 `Closes #514`，Issue 自动关闭待合并。

## ③ 未覆盖项与理由

- 未执行 `npm publish`、`git tag`、`gh release create`（红线：由用户 / PM 执行）；npm latest / integrity 核验、tag 指向 main 合并提交、Release 正文同源一致性待发布阶段验证。
- 未修改发版说明中的门禁计数（PM 定稿范围，已在注记 2 报给 PM）；未修改功能代码；无 UI 呈现变更 / 造数探针（不适用）。

## ④ 放行结论与发布建议

- **放行。** `DEF-700-01` 已 Fixed（`dbb97ec`）→ Verify（本报告）→ Closed；全量门禁与其余门禁全绿。
- **合并前待 PM / RD 动作**：PM 验收通过 → 补 `task-archive` 归档行随本分支提交 → 授权 RD squash 合并 → 打 tag `v0.58.0` 指向 main 合并提交 → 建 Release（标题裸 `v0.58.0`，`--notes-file .nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md`）→ 用户执行 `npm publish` → PM 用 `workbench release verify 0.58.0` 核验并回填 notes 状态与实测值。
- 建议顺手修正：notes「技术细节」门禁数字 83/83 → 84/84（与本次全量实测一致）。
- 已知残留：首轮失败证据目录 `/tmp/nao-t4.3lPlgz` 保留（仅本地 /tmp）；其余缓存已清理。
