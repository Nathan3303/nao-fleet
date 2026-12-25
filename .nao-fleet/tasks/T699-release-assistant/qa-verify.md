# QA 验收 · T699 通用发布助手 workbench release

- 日期：2026-12-25 · 验收人：qa · 分支：`feat/512-release-assistant` · 交付提交：`e5233b1`
- 范围：独立验收 AC1–AC5（读 diff + 亲跑门禁 + 只读自证）；不执行 `npm publish` / `git tag` / `gh release create`，不改发版说明。

## ① 跑了什么命令（逐字）

- `bash .agents/scripts/nao-fleet.sh check`
- `npm run check:agents`
- `bash tests/t4/run.sh --case 95`
- `bash tests/t4/run.sh --case 94`
- `bash tests/t4/run.sh --case 06`
- `bash tests/t4/run.sh --case 62`
- `cd apps/document && npm run build`
- `cd apps/document && npm run check:links`
- `node apps/user-view-check/check.mjs`
- `bash .agents/scripts/nao-fleet.sh workbench release prep T699`（运行前后 `git status --porcelain` 比对）
- `bash .agents/scripts/nao-fleet.sh workbench release verify 0.57.0`（运行前后 `git status --porcelain` 比对）
- `bash .agents/scripts/nao-fleet.sh workbench -h`
- 临时目录手工校验配置非法键/空 `verify`：`kind: custom` + `verify: ""`；`kind: npm` + `extra: x`（`workbench stale` / `release verify`）
- 静态读 diff：`git show e5233b1 --stat` 及实现/用例/文档 diff；核对 `checklists/pm.md` 未改、`acceptance/stale` 分支未改。

## ② 实测数字

| 门禁 | rc | 结果数字 |
| :--- | :---: | :--- |
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=128` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过 |
| `tests/t4/run.sh --case 95` | 0 | PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `tests/t4/run.sh --case 94` | 0 | PASS=81 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `tests/t4/run.sh --case 06` | 0 | PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2 条：`06:static-contract` ×2） |
| `tests/t4/run.sh --case 62` | 0 | PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `apps/document` `npm run build` | 0 | build complete in 5.12s |
| `apps/document` `npm run check:links` | 0 | 扫描 118 文件（html 38）· 校验 303 个资源属性 |
| `node apps/user-view-check/check.mjs` | 0 | 扫描 37 文件，未发现裸写机制路径 |
| `workbench release prep T699` | 0 | 固定 5 节 · stderr 0 字节 · `git status --porcelain` 前后一致（空） |
| `workbench release verify 0.57.0`（真实 npm） | 1 | latest=0.57.0 与本地 tarball integrity 不一致 ⇒ 不通过，输出不含「已核验」；`git status` 前后一致（空） |
| 手工配置非法（空 `verify` / 未知键） | 1 | 点名 `release.verify 为空` / `release 下未知键`，stdout 无「已核验」 |

## ③ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按派单与项目约束归发版前，本轮不跑。
- 真实 `npm publish` / `git tag` / `gh release create`：红线禁止执行（只读助手不代跑）。
- 真实 gh 在线路径：用假 gh 夹具覆盖（PR / Release 标题 / draft 各态）；真实远端未写操作。
- 视觉/UI 呈现：本任务为 CLI + 文档，无 UI 呈现项。

## ④ 放行结论

**放行（PASS）**。AC1–AC5 全部通过；门禁全绿；无阻塞缺陷。

| AC | 结论 | 依据 |
| :--- | :---: | :--- |
| AC1 prep | PASS | 固定 5 节标题与顺序正确；夹具事实（发版说明待核验/无表格/标题一致、版本一致、PR #950 文档同步+Closes #512、门禁数字、归档·工作区）逐项一致；缺项/离线标「缺失/未核/n/a」且 rc=0、不含「通过」；连跑两次逐字一致；只读自证。 |
| AC2 npm verify | PASS | auto 与 `kind: npm` 命中；一致 ⇒ rc=0 回填行含 已核验/latest/integrity/字节数；latest 不一致、integrity 不一致 ⇒ rc=1 且不含「已核验」；npm view 失败 / npm pack 失败 ⇒ rc=2 标未核且不含「已核验」；`v` 前缀接受；只读。 |
| AC3 tag/none/custom | PASS | tag 存在且 main 祖先（gh 离线）⇒ rc=0 回填行；gh 在线标题裸版本非 draft ⇒ rc=0，标题非裸 / draft ⇒ rc=1；tag 缺 / 非 main 祖先 ⇒ rc=1；private 包 auto 判 tag；none ⇒「不适用」rc=0；custom rc=0 通过 / rc≠0 rc=1（命令内「已核验」不泄露）/ 缺 verify ⇒ rc=2 未核。 |
| AC4 config 负向闭环 | PASS | 未知 kind（`bogus`）与非法值（`NPM`）在加载时 fail loud，stderr 点名 `.nao-fleet/config.yaml:3` 与字段值，rc≠0；其他读 config 命令（`workbench stale`）同样 fail loud；空 `verify`/未知键也点名；无 `release:` 时行为不变；各未通过态断言不含「已核验」。 |
| AC5 设计一致性 | PASS | `check` / `check:agents` / 95 / 94 / 06 / 62 / 文档 build+links / user-view-check 全 rc=0；`workbench -h` 可见 release prep/verify 与 rc 说明；`pm-operations.md` 含用户侧视角原则 1 条 + release 指针；`fleet-config.md` 含 npm/tag/custom 三例；`05-task-runtime.md`、`README.md`、模板同步；`checklists/pm.md` 未改；`workbench acceptance/stale` 既有函数与输出分支未改。 |

### 观察（非缺陷）

- PRD §五写「`verify` 缺失/非法 ⇒ 配置加载 fail loud」，AC3 写「缺 `verify` ⇒ rc=2 未核」；RD 按 AC3 实现（缺 `verify` 进 verify 子命令判未核 rc=2，空值/未知键在配置加载 fail loud）。以 AC3 为准，建议后续统一 PRD §五措辞。
- 真实仓库 `verify 0.57.0` 因当前分支改动未发布导致本地 tarball 与 registry integrity 不一致 ⇒ rc=1，属预期（证明未发布改动不会被误判已核验）。
