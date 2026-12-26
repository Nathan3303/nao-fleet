# QA 独立验收 · T709 workbench 小增强（acceptance --json + stale --all）

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/533-workbench-mini` · 提交 `28c4776` · 验收前后真仓 `git status --porcelain` 为空
- 指针：`.nao-fleet/tasks/T709-workbench-mini/prd.md` §五/§七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 T709；全量 `npm test` / test:t4:full 归发版前，本轮不跑

## 结论

**放行**：AC1–AC5 全部 PASS；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `bash .agents/scripts/nao-fleet.sh check` → `exit=0`
- `npm run check:agents` → `exit=0`
- `bash tests/t4/run.sh --case 94` / `--case 95` / `--case 96` / `--case 06` / `--case 39` / `--case 40` / `--case 62` → 均 `exit=0`
- `npm --prefix apps/document run build` → `exit=0`；`npm --prefix apps/document run check:links` → `exit=0`
- `node apps/user-view-check/check.mjs` → `exit=0`
- 真仓只读探针：`bash .agents/scripts/nao-fleet.sh workbench acceptance T709`（文本）与 `... acceptance T709 --json`；`... workbench stale` 与 `... stale --all`；`... workbench -h`
- 用法错探针：`workbench --json`、`workbench acceptance T709 --json --bogus`、`workbench stale --all --bogus`、`workbench bogus --json`
- 静态核对：`git show --stat 28c4776`、`git diff 28c4776^ 28c4776 --name-only`、`git status --porcelain`、`bash tests/t4/run.sh --list | tail -n +2 | wc -l`、`find .agents -type f | wc -l`
- 夹具与变异：用例 94 内置临时 git 仓夹具（含 `t709-main/api/clean/gone` 与旧 `.agents/fleet.yaml`）及 scripts 克隆副本三处变异（伪造 PASS=42、缺路径写成 ✅ 通过、漏最后一仓），由本轮亲跑 `--case 94` 实际执行

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- `check`：`exit=0 · check: OK · roles=7 · files=130`；`find .agents -type f | wc -l` = 130（与 `files=` 一致）
- `check:agents`：`exit=0`（tsc 零报错）
- 注册用例数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = 85（本任务未新增用例号，扩展 94）
- `--case 94`：`exit=0 · PASS=289 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 95`：`exit=0 · PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 96`：`exit=0 · PASS=270 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 06`：`exit=0 · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）
- `--case 39`：`exit=0 · PASS=111 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 40`：`exit=0 · PASS=52 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）
- `--case 62`：`exit=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- 目标用例子集合计：7 例 · PASS=1443 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=4（白名单 4）
- `docs:build`：`exit=0`（`build complete in 4.69s`）· `check:links`：`exit=0`（扫描 118 文件 / html 38 · 校验 303 资源属性 · 外链 0）
- `user-view-check`：`exit=0`（扫描 37 文件，未发现裸写机制路径）
- 真仓只读探针：`acceptance T709` 与 `--json` 均 `exit=0`、stderr 0 字节；JSON 可解析为单对象 `schema=1/task=T709`、`workflow.status=ok/type=feat`、`artifacts` 3 项（`qa-verify.md` 缺失如实标 ❌）、`qa_summary=未核（缺 qa-verify.md）`、`usage_summary=无记录`、`acs=AC1..AC5`、`draft` 含草稿头；`stale` 保持「本地巡检 / 在线复核」两节 `exit=0`；`stale --all`（本仓无联动清单）输出「无联动仓」`exit=0`
- 用法错探针 4 条：均 `exit=2`、stdout 0 字节、stderr 有提示（含指路）
- 只读自证：真仓 `git status --porcelain` 验收前后均为 0 行；真实 `acceptance`/`--json`/`stale`/`--all` 前后一致
- 函数清单：`functions.txt` 非注释行数 366 = 头 `total: 366`（`--case 06` 三向守恒 PASS）

## ③ 逐 AC 结论

- **AC1 PASS**：夹具任务 `acceptance T900 --json` 输出单个合法 JSON（无杂行），`schema/task/workflow/artifacts/gates/QA 门禁数字/AC/usage/draft` 与文本版事实一致（用例 94 T709 组逐字段断言）；rc=0、stderr 空；连跑两次输出逐字一致。
- **AC2 PASS**：`stale --json`、`acceptance --json` 缺任务号/多余参数、`--bogus` 未知旗标、未知子模式 + `--json` 均 stderr 提示 + rc=2 + stdout 空；缺 qa-verify/离线/无 token-usage/未声明 workflow 在 JSON 中分别标未核、无记录、undeclared，不伪造 PASS/artifacts/gates。
- **AC3 PASS**：`stale --all` 夹具三仓逐仓分组（`仓 <code>（<path>）`）：脏仓点名分支缺失、干净仓「无残留」、缺路径仓「未核（路径不存在）」且不伪造无残留；无 collaborations/空 repos ⇒「无联动仓」rc=0；旧 `.agents/fleet.yaml` 兼容并输出弃用 warn；gh PATH 桩计数 0（不跨仓调 gh）；三仓运行前后 `git status` 不变。
- **AC4 PASS**：既有 `acceptance`（无 --json）固定 7 节 + workflow 契约节与 `stale`（无 --all）两节输出/rc 不回归；只读自证成立；用例 94 变异自证三向（伪造 `qa.pass=42`、缺路径写成「✅ 通过」、漏最后一仓）均被原断言抓红，真实脚本未改动。
- **AC5 PASS**：`check` rc=0（roles=7 · files=130）· `check:agents` rc=0 · 用例 94/95/96/06/39/40/62 全 PASS · 文档站 build/check:links rc=0 · user-view-check rc=0；`workbench -h` 含 `--json` 与 `--all`；`README.md` 与 `apps/document/content/advanced/05-task-runtime.md` 已同步；`git diff --name-only 28c4776^ 28c4776` 9 文件且不含 workflows.yaml/角色卡。
- 设计一致性备注：`manifest.sh` 新增 lenient 仅由 `stale --all` 传入，默认严格契约路径不变（用例 39/06 回归通过）。未发现需落缺陷的问题（`defects.md` 无需创建）。

## ④ 未覆盖项与理由 · 发布建议

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PM 派单归发版前，本轮不跑。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（纯 shell CLI 只读输出与文档，无 UI 呈现）。
- 未覆盖：造数/探针数据回滚 —— 不适用（仅临时 git 仓夹具，无业务表写入）。
- 残留风险：无已知残留；PR 待 RD 创建/推送（不属本轮 QA 范围）。
- **放行 / 不放行：放行**（交 PM 验收；无缺陷单）。

- 修订：2026-12-26 初次独立验收，AC1–AC5 全 PASS 放行
