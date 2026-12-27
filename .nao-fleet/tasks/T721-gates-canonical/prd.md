# PRD · QA 门禁标准行与 workbench acceptance 门禁可核解析

- 任务：**T721**（Issue [#558](https://github.com/Nathan3303/nao-fleet/issues/558)）· 分支 `feat/558-t721` · 类型：feat
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户确认任务清单 T720–T723；主线：门禁与验收证据）

## TL;DR

- **做什么**：
  1. 定义 QA 报告 canonical「门禁结果」行并写进 QA 检查表：
     `- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0`
     - 行首允许 `- ` / `* `，标签 `门禁结果`（全角/半角冒号均可）；
     - 条目以 `·`（兼容 `,` `，` `;` `；`）分隔，形如 `<gate>=<value>`；`<gate>` 为 workflow gates 中可机读的固定四类：`check` / `docs-build` / `repro` / `regression-test`（顺序不敏感，缺项允许）；
     - `<value>`：非负整数 exit code（`0` → ✅；`>0` → ❌）；`na` / `未跑` / `未适用`（大小写不敏感）→ `未核（未跑）`；其它非法值 → 该 gate `未核（格式无效）`（不崩、不影响其它 gate）；
     - 一行内重复 gate → 取首个并注明？简化为取首个；多行 canonical → 取第一行（并可在 evidence raw/line 体现）；
     - 未知 gate 键忽略（未来扩展）。
  2. `workbench acceptance` gates 解析（`workbench_gates_line`）改为「canonical 优先，缺失回退既有启发式」：
     - 对每个 gate：若 canonical 行含该 gate → 用 canonical 判定（✅/❌/未核（未跑）/未核（格式无效））；否则沿用既有启发式（check/docs-build 的 exit/rc 匹配、repro 文件存在、regression-test 关键字、qa-verify 文件存在、D 三 gate 等）；
     - 既有 `gates：…` 文本格式与符号保持不变（仅 canonical 引入的 `未核（未跑）` 属新增自然结果）；既有 acceptance/draft/stale 行为与 rc 不回归；
     - 无 canonical 行时输出与改动前逐字一致；
     - 文本可追加一行「门禁依据：…」？**不做新文本行**（避免破坏既有输出断言）；evidence 细节仅进 JSON（见下）。
  3. `workbench acceptance --json`：新增 `gates_evidence` 对象（键为 gate 名，含 workflow gates 逐项；D 讨论三 gate 同样给 entries，source none/heuristic 也可）：
     ```json
     "gates_evidence": {
       "check": {"status":"ok","value":0,"source":"canonical","file":"qa-verify.md","line":12,"raw":"check=0"},
       "repro": {"status":"ok","value":null,"source":"heuristic","file":"repro.md","line":null,"raw":null},
       "docs-build": {"status":"unverified","value":null,"source":"none","file":null,"line":null,"raw":null}
     }
     ```
     - status 枚举：`ok` / `fail` / `not_run` / `invalid` / `unverified` / `missing`（artifact 缺如 qa-verify.md 可 `missing`）；
     - source：`canonical` / `heuristic` / `none`；
     - `line` 为 qa-verify.md 中的真实 1-based 行号（canonical 命中时），其余 `null`；`file` 相对任务目录文件名（如 `qa-verify.md` / `repro.md`）；
     - 不破坏 schema:1 既有键，新增键写入参考页 schema 表。
  4. 文档/清单：`.agents/checklists/qa.md` 的「门禁数字机读口径」补 canonical 行格式与示例（保留既有 `<命令> → exit=<n>` 兼容口径）；参考页 `/reference/workbench` 更新 acceptance gates 说明 + `gates_evidence` 字段表 + canonical 行格式/回退规则；`05-task-runtime.md` 如有 gates 字段说明同步；README 若提及则补一句。
- **给谁**：QA（统一门禁写法）、PM/脚本（稳定机读门禁与证据）、下游仓（同样格式）。
- **成功标准**：canonical 行存在时四 gate 状态/数字准确、非法值不崩；缺失 gate 回退启发式；无 canonical 行输出逐字不变；`--json` `gates_evidence` 与实际一致且旧字段不变；用例 94 各态 + 变异通过；文档同步。
- **不做什么**：不改 `workflow` artifacts/gates 定义；不改 `qa-verify` 既有门禁数字解析（acceptance 的 QA 门禁节）；不做新文本输出节；不写文件；不改历史任务/讨论/发布说明/product.md；不新增外部依赖。

## 五、业务规则

- canonical 行解析限 `qa-verify.md`（QA 报告）；标签正则 `(^|[[:space:]])([-*][[:space:]]+)?门禁结果[：:]`（允许缩进/列表符号）；只认该文件一级或任意位置？按行匹配即可，但必须是一行以（可选空白+-/*+空白）后接 `门禁结果：`（避免正文叙述误命中？可放宽：行内出现 `门禁结果：` 后紧跟 `gate=value` 列表）。实现自行定但测试须含误命中防呆（普通叙述提到「门禁结果」不含 `key=val` 不算）并写进参考页。
- 分词：按 `·` 或 `,`/`，`/`;`/`；` split；trim；每段匹配 `^([a-z][a-z0-9-]*)[[:space:]]*=[[:space:]]*([A-Za-z0-9_-]+)$`（key 小写化比较）。
- 状态映射：0→ok；整数>0→fail；na/未跑/未适用/n-a（大小写不敏感）→not_run；其它→invalid（该 gate 标 `未核（格式无效）` 并按 invalid 记录，不回退启发式）；canonical 行存在但无该 gate → 回退启发式（若启发式无证据则未核/unverified、source none/heuristic 视实现）。
- 文本 `gates：` 的 `未核（未跑）`/`未核（格式无效）` 为 canonical 新增状态；其它既有状态保持（✅/❌/未核（人工））。
- 变异/失败演练至少 2 组：去掉 canonical 判定 ⇒ canonical fail 夹具（`check=2` 无旧文本）不会 ❌ 必红；把 canonical 缺失时回退去掉 ⇒ 回退夹具红。
- 新函数（如适用）同步 `.agents/scripts/fleet/functions.txt`；用例放 `tests/t4/cases/94-workbench.sh`（及必要 62/06 计数同步）。

## 七、AC

验证接缝候选：`--case 94` + `--case 95` + `--case 62` + `--case 06` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given `qa-verify.md` 有 canonical 行（如 `- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0`），When `workbench acceptance <任务>`，Then 四 gate 全 ✅；Given `check=2` 且文中无旧 exit 文本，Then `check ❌`；Given `repro=na`，Then `repro 未核（未跑）`；Given 非法值 `check=abc`，Then `check 未核（格式无效）` 不崩、其它 gate 正常；Given canonical 缺 `repro` 而目录有 `repro.md`，Then 回退启发式 `repro ✅`；Given 无 canonical 行，Then 输出与改动前逐字一致；`--case 94` PASS（精确数字）。

### 异常

- **AC2**：Given `acceptance --json`，When 解析，Then 合法单对象含 `gates_evidence`（每 gate `status`/`value`/`source`/`file`/`line`/`raw`），canonical 条目的 line 为真实行号、value 为整数、raw 为原段；启发式条目 source=heuristic、value=null；无证据 source=none、status=unverified；旧 schema:1 既有键与语义不变；与文本 gates 状态一致；`--case 95`/`62` 不回归。

### 边界

- **AC3**：Given 文档，When 查看 `.agents/checklists/qa.md`、`/reference/workbench`、`05-task-runtime`、README，Then canonical 行格式/状态映射/回退规则/`gates_evidence` 字段表齐全且与实现逐字一致；用户视角 `$NAO_SKILLS`；user-view-check rc=0；文档站 build/check:links rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；变异 ≥2 组通过；functions.txt 守恒；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有 acceptance/draft/stale 输出与 rc 不回归（仅 canonical 优先 + JSON 新键）；PR 正文含「文档同步」节与 `Closes #558`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 随 T724 v0.63.0。
- **回滚**：revert 本 PR（无数据迁移；只读解析增强）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；canonical 行格式与 JSON 字段名按本 PRD，细节由 RD 在 PR 说明并写入参考页。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 workbench 只读约定。
