# T687 QA 独立验收报告

- 任务：T687 · 新增 `nao-fleet.sh usage <任务号>` 用量统计命令 + `apps/user-view-check` 接入 pages.yml CI
- 分支：`feat/484-usage-command-and-ci`
- 被验收提交：`9aad8e7 wip(687): 新增 usage 命令与 user-view-check CI 接线`
- 变更面：`.agents/scripts/fleet/lib/sessions.sh`（`cmd_usage`）· `.agents/scripts/nao-fleet.sh`（参数分发/守卫）· `.agents/scripts/fleet/lib/help.sh`（`FLEET_COMMANDS` / `FLEET_CMD_DESC` / `usage` 自篇）· `.agents/scripts/fleet/functions.txt`（+cmd_usage，total 343→344）· `.github/workflows/pages.yml`（paths + build step）· `tests/t4/cases/92-usage-command.sh`（新增）· `tests/t4/run.sh`（登记 92）· `tests/t4/cases/06-contract-guards.sh`、`tests/t4/cases/62-help-tiered.sh`（计数同步）
- 验收方式：逐条读实现/diff 核 AC1–AC5 + 亲跑门禁 + 独立夹具手工复算/幂等/变异；只新增本报告，未修改任何被测功能文件

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --case 92
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
node apps/user-view-check/check.mjs
```

独立手工复核（临时仓 + 夹具 JSONL，不改仓库文件）：

```bash
# 自建 1 派生（rd-infra，含窗口外 05:00 消息）+ 1 常驻（pm，含窗外 02:55/06:00 消息）
# 1) 连跑两次 usage --since/--until 比对 stdout；2) --json 用 node JSON.parse
# 3) --write 连跑两次比对 sha256 与 mtime
# 4) 异态：坏行 JSONL / 缺失会话目录，检查 rc 与 stdout 字节数
```

## 二、实测数字

门禁执行时 HEAD=`9aad8e7`，`git status --porcelain` 为空（静默工作区）。

| 门禁 | rc | 精确数字 / 输出 |
|---|---|---|
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=125` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过（0 错误） |
| `bash tests/t4/run.sh --case 92` | 0 | PASS=69（`grep -c '^  \[PASS\]'`）· SKIP=0 · DEGRADE=0 · NOTE=0 · `RESULT: PASS` |
| `bash tests/t4/run.sh --case 06` | 0 | PASS=399 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）· `RESULT: PASS` |
| `bash tests/t4/run.sh --case 62` | 0 | PASS=185 · SKIP=0 · DEGRADE=0 · NOTE=0 · `RESULT: PASS` |
| `node apps/user-view-check/check.mjs` | 0 | `✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）` |

独立手工复核数字：

- 夹具输出：`pm 2 50 9 500 0 3 0.005000` / `rd-infra 2 150 30 1500 5 7 0.015000` / `合计 4 200 39 2000 5 10 0.020000`；`--json` 解析成功 `schema=1`、`total={"calls":4,...,"cost":0.02}`。
- 同输入连跑两次 stdout `cmp -s` 一致（rc=0/0，exit 0）。
- `--write` 连跑两次：文件 sha256 相同、mtime 未变（内容不变不重写），rc=0/0。
- 变异自证（手工，不只看 RD 用例）：注入坏行 ⇒ `rc=1`，stdout=0 字节，stderr 点名 `<bad.jsonl>:1`；移除后恢复；缺失会话目录 ⇒ `rc=1`，stdout=0 字节，stderr 点名缺失目录路径。

## 三、逐条 AC 判定

- **AC1 PASS**：夹具（1 派生 rd-infra + 1 常驻 pm）带显式 `--since/--until` 运行 usage，stdout 分角色行与合计行数字与夹具逐字段一致；派生会话窗口外消息仍整份计入，常驻会话窗口外（02:55/06:00）不计；`pm=2/50/9/500/0/3/0.005`、`rd-infra=2/150/30/1500/5/7/0.015`、`合计=4/200/39/2000/5/10/0.020`。cost 只取 `usage.cost.total`，夹具 `cost.input/output/cacheRead/cacheWrite` decoy 未参与相加（`9.99` 不出现在 stdout，`0.020000` 非明细和）。`--json` 合法（schema=1）且字段同口径；`--write` 生成/更新任务目录 `token-usage.md`，合计行一致、内容不变不重写。
- **AC2 PASS**：会话目录不存在 ⇒ rc=1，stderr 点名缺失路径并说明不存在，stdout 空；JSONL 坏行 ⇒ rc=1，stderr 点名 `文件:行` 与 JSONL 解析失败，stdout 空；移除坏行后复绿且数字与主路径一致。五态（成功 / 无记录 / 坏行 / 目录缺失 / 无参数）均 PASS，无 FAIL/中止。
- **AC3 PASS**：无派生会话且未给 `--since`（T903 夹具仅有常驻 pm）⇒ rc=1，stderr 输出「不可判定」、点名任务号与未计入常驻会话 `pm`、说明缺 `--since` 导致窗口不可判定；stdout 空，不输出伪造 0。另有「空目录无记录」态同样 rc=1 + 不可判定说明 + stdout 空。
- **AC4 PASS**：`.github/workflows/pages.yml` 的 `build` job 含 `run: node apps/user-view-check/check.mjs` step（恰 1 处、位于 build 内、无 `continue-on-error`，失败即 job 失败）；push 与 pull_request 两条 `paths` 列表逐项一致且均含 `'apps/user-view-check/**'`（已读全文件核对：各 7 项且顺序一致）。`usage` 登记在 `FLEET_COMMANDS` / `FLEET_CMD_DESC` 且 `nao-fleet.sh -h` 顶层可见，`usage -h` 自篇含用法行与 `--since`/`--until`/`--json`/`--write` 说明。
- **AC5 PASS**：`check` rc=0、`check:agents` rc=0、新增用例 92 rc=0（69 PASS）；既有 `--case 06`（399 PASS，函数清单 344 三向守恒）与 `--case 62`（185 PASS，一级命令数 10）rc=0，计数同步非掩盖；`usage --json` 合法 JSON；diff 未改会话记录格式，既有子命令语义与 `FLEET_COMMANDS` 顺序（新增 usage 追加在末尾）未破坏。

## 四、未覆盖项与理由 / 风险

- 全量 `npm test` / `test:t4:full`：按项目 AGENTS.md「全量放批次收尾/发版前，验收轮不跑」及 PM 派单明确本轮不跑，故未执行；本次以目标用例 92 + 受影响契约用例 06/62 + `check` + 独立夹具复核覆盖变更面。既有基线的 `--fast` 未分类 81–91 属既有基线，非本单引入。
- 视觉/UI 呈现验收：不适用（纯 CLI 命令 + CI 配置，无 UI 呈现）。
- 未发现阻塞残留缺陷。

## 五、放行 / 不放行

**放行**。AC1–AC5 全部 PASS；六道门禁 rc=0 且数字可复核（`check` roles=7/files=125；`check:agents` 0 错误；case 92 PASS=69/SKIP=0/DEGRADE=0/NOTE=0；case 06 PASS=399/NOTE=2 白名单；case 62 PASS=185；user-view-check 37 文件 rc=0）；幂等（同输入 stdout 逐字一致、`--write` 内容不变不重写）与变异自证（坏行/缺目录必红且无伪造输出）均通过。全量回归留待发版前按流程执行。
