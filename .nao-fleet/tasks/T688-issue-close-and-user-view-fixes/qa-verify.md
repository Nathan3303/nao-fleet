# T688 QA 独立验收报告

- 任务：T688（Issue #486）· Issue 收尾闭环条目 + `user-view-check` 两处小修
- 分支：`feat/486-issue-close-and-user-view-fixes`
- 被验收提交：`57a82ca wip(688): 补合并后关 Issue 核对并修 user-view-check 清理与 verbose 说明`
- 变更面：`.agents/checklists/pm.md`（新增独立段 `## 收尾核对（两通道中立 · 完整 1 项）`）· `apps/user-view-check/check.mjs`（`fail()` 抛 `ExitError` 走 `finally` 清理 + 预置/init 产出分列 + 临时目录业务回调）· `apps/user-view-check/README.md`（口径同步）
- 验收方式：逐条读 diff/实现核 AC1–AC5 + 亲跑门禁与目标 t4 用例 + 异常路径实测 + AC4 当场变异/恢复；只新增本报告，未改任何被测功能文件

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
node apps/user-view-check/check.mjs --verbose
TMPDIR=/tmp/qa688-tmp node apps/user-view-check/check.mjs --bogus-arg
TMPDIR=/tmp/qa688-tmp node apps/user-view-check/check.mjs /tmp/qa688-no-such-path-xyz
# AC4 变异：将 apps/document/content/skills.md:133 的
# `$NAO_SKILLS/.agents/skills/pm-operations.md` 改回裸写 `.agents/skills/pm-operations.md`
node apps/user-view-check/check.mjs   # 预期 rc=1；随后原样恢复
node apps/user-view-check/check.mjs   # 预期 rc=0
bash tests/t4/run.sh --case 60
bash tests/t4/run.sh --case 06
```

辅助核对（只读）：`awk` 提取 `## 收尾核对` 与 `## 硬性红线` 段计数；`diff` 对比 `b3871a4` 与 HEAD 的红线段（`## 硬性红线` 到 `## 收尾核对` / `## 交付检查清单` 之间）；`grep -c '清单计数'` 核 G1 输出；`git status --porcelain` 核工作区干净。

## 二、实测数字

门禁执行时 HEAD=`57a82ca`，`git status --porcelain` 为空。

| 门禁 | rc | 精确数字 / 输出 |
|---|---|---|
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=125`；G1「清单计数」提示 0 条 |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过（0 错误） |
| `node apps/user-view-check/check.mjs` | 0 | `✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）`；摘要「共 24 项（夹具预置 9 项 + init 产出 15 项）」 |
| `node apps/user-view-check/check.mjs --verbose` | 0 | 预置节 9 项（`.git/`、`.pi/settings.json`、物化 shim 及父目录）· init 产出节 15 项 · 9+15=24 · 扫描 37 文件 |
| AC2 未知参数（`--bogus-arg`） | 2 | 输出 `✗ 未知参数：--bogus-arg`；`/tmp/qa688-tmp` 残留 0 |
| AC2 夹具创建后异常（扫描路径不存在） | 2 | 输出 `✗ 扫描路径不存在：/tmp/qa688-no-such-path-xyz`；临时夹具已删，`/tmp/qa688-tmp` 残留 0，全局 `/tmp/nao-user-view-check-*` 残留 0 |
| AC4 变异（skills.md:133 改回裸写） | 1 | 点名 `apps/document/content/skills.md:133: .agents/skills/pm-operations.md — 包内扁平按需读规程（机制路径）`；发现 1 处 |
| AC4 恢复后 | 0 | `✓ 扫描 37 个文件，未发现裸写机制路径（rc=0）`；`git status --porcelain` 空 |
| `bash tests/t4/run.sh --case 60` | 0 | PASS=36（`grep -c '^  \[PASS\]'`）· SKIP=0 · DEGRADE=0 · NOTE=0 · `RESULT: PASS` |
| `bash tests/t4/run.sh --case 06` | 0 | PASS=399 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）· `RESULT: PASS` |

AC1 结构核对：

- `## 收尾核对（两通道中立 · 完整 1 项）` 段存在，位于 `## 硬性红线（完整 18 项）` 之后、`## 交付检查清单` 之前。
- 段内 `- [ ]` 行恰 1 条，文案含「合并后在 Issue 上同步并关闭」「两通道中立」与复核命令 `gh issue list --state open`。
- `## 硬性红线` 段与基线 `b3871a4` 逐字一致（`diff` 无输出），`- [ ]` 计数 = 18，编号/计数未变。

## 三、逐条 AC 判定

- **AC1 PASS**：独立段存在且恰 1 条 `- [ ]` 核对项，含合并后同步并关闭 Issue 与 `gh issue list --state open` 复核命令；红线段与基线逐字一致、18 项计数未变；`check` rc=0 且 G1 零提示（`grep -c '清单计数'` = 0），t4 用例 60 PASS=36。
- **AC2 PASS**：`fail()` 由 `process.exit()` 改为抛 `ExitError`，`main` 的 catch 设置 `process.exitCode` 后经 `finally` 清理 `fixture.tmp`；临时目录创建后立刻通过回调登记 `fixture = { tmp }`，覆盖 init 夹具后续失败路径（含 `spawnSync` 失败/缺预期产出）。亲跑参数错误与「夹具已建后扫描路径不存在」两态：均 rc=2、stderr 一行错误、TMPDIR 与全局 `/tmp` 均无 `nao-user-view-check-*` 残留。
- **AC3 PASS**：`--verbose` 分两节输出「夹具预置项（非 init 产出，9 项）」与「init 产出项（15 项）」，预置节含 `.pi/settings.json`、物化 shim、`.git/`；摘要「共 24 项（夹具预置 9 项 + init 产出 15 项）」自洽；普通输出摘要同口径（24 = 9 + 15），不再合称 24 项 init 产出。
- **AC4 PASS**：当场把 `skills.md:133` 改回裸写 ⇒ rc=1 并点名 `apps/document/content/skills.md:133: .agents/skills/pm-operations.md`；原样恢复后 rc=0，工作区 `git status --porcelain` 为空（未留改动）。判定未放宽。
- **AC5 PASS**：`bash .agents/scripts/nao-fleet.sh check` rc=0（roles=7/files=125）· `npm run check:agents` rc=0 · `node apps/user-view-check/check.mjs` rc=0（扫描 37 文件）；README 的退出码说明、夹具预置/产出分列、异常清理口径与实现一致；受影响 t4 用例 60（36 PASS）与 06（399 PASS，NOTE=2 白名单）均 PASS。

## 四、未覆盖项与理由 / 风险

- 全量 `npm test`：按项目 AGENTS.md「全量放批次收尾/发版前」及 PM 派单明确本轮不跑；本轮以目标用例 60/06 + 门禁 + 异常路径/变异实测覆盖变更面。
- init 夹具内部失败（`nao-skill.js init` 非零退出）未通过篡改被测 CLI 强制触发；已读实现确认临时目录在 `mkdtempSync` 后立即登记、所有后续抛出均经 `finally` 清理，并以「夹具创建后扫描路径不存在」实测同一清理路径。无阻塞风险。
- 视觉/UI 采集：不适用（静态清单 + CLI 脚本）。
- 未发现阻塞或非阻塞缺陷。

## 五、放行 / 不放行

**放行**。AC1–AC5 全部 PASS；四道门禁 rc=0 且数字可复核（`check` roles=7/files=125、G1 0 条；`check:agents` 0 错误；`user-view-check` 37 文件 rc=0；t4 60 PASS=36、06 PASS=399）；三态（0/1/2）与 AC4 变异自证均通过，异常退出无 `/tmp` 残留。全量回归留待发版前执行。
