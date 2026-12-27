# QA 独立验收 · T716 tasks ready/blocked --json + stale 待验收缺 qa-verify.md

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/548-t716` · 提交 `6d719c2` · PR #549（Draft，OPEN）· 验收前工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T716-ready-json-stale-qa/prd.md` §五/§七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 AC1–AC5（C `tasks ready|blocked --json` 各态 + 文本零回归 + 变异；F `workbench stale` 待验收缺 QA 报告各态 + `--all` + 变异；文档同步；门禁；既有输出与 rc 回归）；全量 `npm test` / `test:t4:full` 归发版前，本轮不跑
- 测试计划（范围 / 风险 / 不测）：测 AC1–AC5 的主路径/异常/边界/负向与至少 2 组变异（C、F 各 1 组）、文档与帮助逐字核对、门禁精确数字与既有 acceptance/draft/stale 抽检；风险点：JSON 字段/合法性、文本回归、非法参数 rc/stdout、stale 误报或漏报、既有输出节/rc 回归、夹具污染真仓。不测：全量 `npm test`/`test:t4:full`（发版前）、视觉/UI 呈现（纯 CLI 与 Markdown 文档，无视觉改造）、业务表造数回滚（仅 `/tmp` 临时 git 夹具，无业务表写入）
- 分层对齐：shell/CLI 回归（cases 82 · 94 · 95 · 62 · 06）+ 文档站 build/check:links + user-view-check；无 DB/网络层
- 数据通道：文件静态核对 + 夹具/命令 stdout + JSON 校验 + rc + 基线输出 diff + `git status` 只读自证；无跨进程数据传递
- 作用域 + 变异：断言作用域 = 夹具关键 stdout/JSON 字段 + rc + 文本回归对比；独立复跑变异 2 组（C：去 `workflow`/`blocking` 字段；F：去「待验收」状态过滤）

## 结论

**放行**：AC1–AC5 全部 PASS（AC5 归档行按派单由 PM 合前提交）；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --porcelain`；`git rev-parse HEAD`；`git log --oneline -3`；`git show --stat 6d719c2`；`gh pr view 549 --json number,title,headRefName,headRefOid,isDraft,state,body`
- `bash .agents/scripts/nao-fleet.sh check`；`npm run check:agents`
- `for c in 82 94 95 62 06; do bash tests/t4/run.sh --case $c; done`
- `npm --prefix apps/document run build`；`npm --prefix apps/document run check:links`；`NAO_SKILLS="$PWD" node apps/user-view-check/check.mjs`
- `bash .agents/scripts/nao-fleet.sh tasks -h`；`bash .agents/scripts/nao-fleet.sh workbench -h`
- 独立 AC1 夹具（`/tmp` 临时目录，已清理）：`tasks ready --json` / `tasks blocked --json` → `python3 -m json.tool` + 字段核对；`tasks ready|blocked` 文本与 `c36144d` 基线脚本 diff；非法参数 6 探针（`ready extra` / `--json ready` / `ready --json --json` / `blocked --json extra` / `blocked extra` / `ready --bogus`）；未知依赖错误态 `tasks ready --json`
- 独立 AC2 夹具（`/tmp` 私有 git 仓，已清理）：`NAO_WORKBENCH_OFFLINE=1 NAO_FLEET=<仓> bash .agents/scripts/nao-fleet.sh workbench stale` 及 `--all`；与 `c36144d` 基线 stale 输出 diff；本仓 `workbench stale` 与基线 diff
- 变异副本（`/tmp` 克隆 `.agents`）：C 去 `tasks.sh` 的 `workflow: f[7], ` 与 `blocking: []`；F 去 `workbench.sh` 的 `$st == "待验收"` 过滤；原脚本复位复跑
- 回归抽查：本仓 `workbench acceptance T715`（与 `c36144d` 基线 diff）、`--json` 既有 schema:1；`workbench draft issue T716`；`tasks stale`
- `head -1 .agents/scripts/fleet/functions.txt`；`grep -c '^' .agents/scripts/fleet/functions.txt`

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- 实测时点：HEAD `6d719c2` · `git status --porcelain` 空 · 本轮门禁串行执行
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `check:agents`：`exit=0`（tsc 零报错）
- `--case 82`：`exit=0 · PASS=78 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 94`：`exit=0 · PASS=509 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 95`：`exit=0 · PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 62`：`exit=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 06`：`exit=0 · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 `06:static-contract`×2）
- 目标用例合计 5 例：`PASS=1308 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 2）
- 文档站 `build`：`exit=0`（`build complete in 4.64s`）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 校验 311 个资源属性 / 外链 0 处 / 图标 78 条 2 文件）
- `user-view-check`（`NAO_SKILLS="$PWD"` 视角）：`exit=0`（扫描 38 文件，未发现裸写机制路径）
- 帮助：`tasks -h` 20 行、`workbench -h` 20 行，均含新规则/`--json` 说明
- AC1 独立夹具：`ready --json` `rc=0`、stdout 441B、stderr 0、`python3 -m json.tool` `rc=0`，顶层键 `['schema','mode','items']`、`schema=1`、`mode=ready`，items 3 项（T1/T4/T5）、每项 8 键 `['id','title','status','owner','branch','path','workflow','blocking']`；T1 `workflow=feat`、`blocking=[]`；T4（空文件）/T5（缺文件）`workflow=未声明`；`blocked --json` `rc=0`、stdout 208B、stderr 0、`json.tool rc=0`、T2 `blocking=[{'id':'T1','status':'待开工'}]`；`ready`/`blocked` 文本与 `c36144d` 基线逐字一致（stdout `diff` 空、rc 同为 0、stderr 空）；6 个非法参数探针全部 `rc=2` 且 stdout 0B、stderr 点名；未知依赖 `rc=1`、stdout 0B、stderr 点名「未知依赖任务: T99」
- AC2 独立夹具：`stale` `rc=0`、stderr 0、仅 2 节（`== 本地巡检 ==` / `== 在线复核 ==`）；T901 命中 `- T901 · 待验收缺 qa-verify.md（.nao-fleet/tasks/T901-noqa/qa-verify.md）`；T902（有 `qa-verify.md`）/T903（进行中）/T906（待开工）不报本条；T905（目录缺失）不报本条且保留既有 `- T905 · 任务目录缺失（…）`；运行前后 `git status` 不变；连跑两次输出逐字节一致；`--all` `rc=0`、stderr 0、联动仓分组 1、T901 点名 1 行；本仓 `stale` `rc=0`、新规则行 0 条、输出与 `c36144d` 基线逐字一致
- 变异自证（独立复跑）：C 组去 `workflow`/`blocking` 字段（锚点各 1 处）→ `ready --json` 仍为合法 JSON 但 item 键仅 6 个（缺 `workflow`/`blocking`），`blocked --json` 因 `blocking` 缺失无有效 JSON（原字段断言必红）；原脚本复位后 8 键完整。F 组去「待验收」过滤（锚点 1 处）→ T903、T906 被误报 `待验收缺 qa-verify.md`（原 not_contains 断言必红）；原脚本复位后仅 T901 命中
- 回归抽查：`workbench acceptance T715` `rc=0` 且输出与 `c36144d` 基线逐字一致；`draft issue T716` `rc=0`；`tasks stale` `rc=0`；`functions.txt` 头 total=371、case 06 三向守恒 `371` PASS

## ③ 逐 AC 结论

- **AC1 PASS**：独立夹具实测 `ready/blocked --json` 均为单个合法 JSON 对象（`json.tool` 通过），`schema=1`、`mode` 正确、items 字段完整且顺序稳定含 `workflow`/`blocking`；有 `workflow.txt` 去空白取声明值、缺/空文件标「未声明」；blocked `blocking` 含 `{id,status}`、ready 恒 `[]`；无 `--json` 文本与改动前基线逐字一致；6 个非法参数 `rc=2` 且 stdout 空；未知依赖错误态不输出半截 JSON；`--case 82` PASS（78/0）。
- **AC2 PASS**：独立夹具实测待验收缺 `qa-verify.md` 点名且格式为 `<任务号> · 待验收缺 qa-verify.md（.nao-fleet/tasks/<dir>/qa-verify.md）`；有报告/非待验收/目录缺失均不报本条（目录缺失仍由既有规则点名）；本仓零新噪音且与基线逐字一致；仅 2 个既有输出节、`rc=0` 不变、只读且确定性；`--all` 复用同一逻辑生效；`--case 94` PASS（509/0）。
- **AC3 PASS**：参考页 `apps/document/content/reference/workbench.md` stale 说明含新规则；`tasks -h`/`workbench -h` 均含 `--json` 字段/用法与 stale 新规则（各 20 行）；`README.md`、`docs/INSTALL.md`、文档站 `05-task-runtime.md`/`advanced/nao-fleet.md` 与 task-runtime SKILL 的字段名/示例与实现逐字一致；用户视角 `$NAO_SKILLS` 下 `user-view-check` `rc=0`；文档站 `build`/`check:links` `rc=0`。
- **AC4 PASS**：`check` / `check:agents` / `--case 82`·`94`·`95`·`62`·`06` / 文档站 `build`·`check:links` / `user-view-check` 全 `rc=0`；`--case 06` NOTE=2 属白名单 `06:static-contract`；C/F 变异各 1 组独立复跑均使原断言必红并复位；`functions.txt` 371 守恒（case 06 PASS）。
- **AC5 PASS**：既有 `tasks ready|blocked` 文本、`workbench stale` 输出节/文案/rc、`acceptance T715` 输出与 `c36144d` 基线逐字一致，`draft` 抽检 `rc=0`；PR #549 正文含 `## 文档同步` 节与 `Closes #548`（head `6d719c2`，Draft/OPEN）；`task-idx.md` 含 T716 进行中行，归档行按派单待 PM 合前提交；QA 未修改功能代码。

## ④ 未覆盖项与理由 · 放行 / 不放行

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PM 派单与项目约定归发版前，本轮不跑；已跑目标 5 例与全部门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅 CLI 只读输出增强与 Markdown 文档/帮助同步，无视觉或交互呈现改造）。
- 未覆盖：造数/探针类业务表回滚与孤儿扫描 —— 不适用（仅 `/tmp` 临时 git 夹具与临时目录，无业务表写入；夹具已清理）。
- 残留风险：无阻塞残留；PR #549 待 PM 验收/合并，归档行待 PM 合前提交。
- **放行 / 不放行**：**放行**（交 PM 验收；缺陷 0 条）。
