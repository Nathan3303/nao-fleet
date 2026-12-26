# QA 独立验收 · T703 workbench draft + 发布防呆提示

- 状态：已定稿 · 更新：2026-12-26 · Owner：qa
- 被测：分支 `feat/520-workbench-draft` · HEAD `b69d4b1` · 静默工作区（`git status --porcelain` 为空）
- 指针：`.nao-fleet/tasks/T703-workbench-draft/prd.md` §七（AC1–AC5）

## 结论

**放行**：AC1–AC5 全部 PASS，无缺陷、无已知残留（全量 `npm test` 归发版前，本轮按派单不跑）。

## ① 跑了什么命令（逐字）

- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `bash tests/t4/run.sh --case 96` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / `--case 14`
- `npm run docs:build` · `npm --prefix apps/document run check:links` · `node apps/user-view-check/check.mjs`
- 真仓只读试跑：`bash .agents/scripts/nao-fleet.sh workbench draft issue T703` · `draft kickoff T703` · `draft dispatch T703 rd-infra` · `workbench release prep T703`
- 用例计数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → `85`

## ② 实测数字（命令逐字见上；HEAD `b69d4b1`，静默工作区）

- `check`：rc=0；输出 `check: OK · roles=7 · files=128`
- `check:agents`：rc=0；`tsc -p tsconfig.agents.json` 无错
- `--case 96`：rc=0；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`；144 条断言 PASS（`[PASS]` 行计数 144），含变异自证 3 条 PASS
- `--case 94`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 81 PASS
- `--case 95`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 126 PASS
- `--case 62`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 196 PASS
- `--case 06`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=2，白名单 `06:static-contract` ×2）；断言 399 PASS；360 函数三向守恒通过
- `--case 14`：rc=0；PASS（SKIP=0 · DEGRADE=0 · NOTE=0）；断言 89 PASS
- `docs:build`：rc=0；`build complete in 5.75s`
- `check:links`：rc=0；`扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处`
- `user-view-check`：rc=0；`扫描 37 个文件，未发现裸写机制路径（rc=0）`
- 真仓只读：draft issue/kickoff/dispatch 与 release prep 全部 rc=0；运行前后 `git status --porcelain` 均为空（0 行）

## ③ 逐 AC 结论

- **AC1 PASS**：`draft issue` 输出 TL;DR + `AC1–AC5` 编号范围 + 优先级 Must + PRD 指针；`draft kickoff` 输出 `| 字段 | 内容 |` 与 10 字段逐字齐；`draft dispatch` 输出三段字段名逐字、三身份字段、`省 token：` 行、固定末句逐字且在末行；三模式 rc=0、确定性一致。
- **AC2 PASS**：缺任务目录 / 缺 `prd.md` 均输出骨架与「未找到 prd.md」占位且 rc=0、不编造；缺角色 / 缺任务号 / 未知子模式 / 多余参数 ⇒ stderr 提示 + rc=2。
- **AC3 PASS**：夹具 `package.json` 含 `prepack` 且缺 `node_modules/.bin/tsc` ⇒ `release prep` 恰 1 行提示（含 `npm ci` 与 `--ignore-scripts`）、rc=0、5 节仍齐；有 `tsc` 或非 `prepack` ⇒ 无提示；`nao-fleet-release/SKILL.md` 含对应说明。
- **AC4 PASS**：三 draft 运行前后 `git status` 不变；假 `gh`/`intercom` 桩零命中；输出仅草稿（不写已发送/已创建/已写入）；变异自证（删「数据通道：」并写成已发送）必红、正常夹具必绿；help 与计数（06 / 62 / `functions.txt` 360）同步。
- **AC5 PASS**：`check` / `check:agents` / 96 / 94 / 95 / 62 / 06 / 14 / 文档站 build / check:links / user-view-check 全 rc=0；`workbench -h` 可见 draft 用法；`05-task-runtime.md` 与 `README.md` 已同步；既有 acceptance/stale/verify 函数未改且 94/95 通过。

## ④ 未覆盖项与理由 · 发布建议

- 未覆盖：全量 `npm test` / `test:t4:full` —— 按 PM 派单「归发版前，本轮不跑」；已跑目标用例 96/94/95/62/06/14 与全范围静态/文档门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅 CLI stdout 与文档文本变更，无视觉呈现）。
- 未覆盖：真实网络/平台动作 —— 不适用（draft 设计离线只读，夹具桩验证零调用；prep 真仓试跑为只读）。
- 发布建议：放行交 PM 验收；无缺陷单，无需回归重跑。
