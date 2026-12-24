# T690 QA 独立验收报告

- 任务：T690 · 测试套件健康与提速（Issue #490）
- 分支：`feat/490-test-suite-health`
- 被验收提交：`559c51f`（实现）+ `cc476c0`（实施报告 `report.md`）
- 变更面：`tests/t4/lib.sh`（启动期 `unset NAO_SKILLS` / `T4_PKG_VERSION` 复用）· `tests/t4/cases/73-fixtures-ignore-host-root.sh`（新增 ③b 启动期中和 + ③c 显式优先级正控）· `tests/t4/run.sh`（`FAST_CASES` 补登 81–91 + 四组分类自检加严）· `tests/t4/lib-backend.sh`（无 ESC 跳过去色 / 目录已存在跳过 `mkdir`）· `tests/README.md` 口径同步
- 验收方式：逐条读 diff 核 AC1–AC5 + 亲跑门禁（按 PM 省时纪律全量只跑一次，其余状态单例）+ 分类自检变异自证；只新增本报告，未修改任何被测/功能代码

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --fast
env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 18
env -u NAO_FLEET NAO_SKILLS=/nonexistent-target bash tests/t4/run.sh --case 18
env -u NAO_FLEET NAO_SKILLS="$PWD" bash tests/t4/run.sh --case 18
bash tests/t4/run.sh --case 73
env -u NAO_FLEET NAO_SKILLS="$PWD" bash tests/t4/run.sh --case 73
env -u NAO_FLEET NAO_SKILLS=/nonexistent-target bash tests/t4/run.sh --case 73
env NAO_SKILLS="$PWD" T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh -t
bash tests/t4/run.sh --list --fast   # 静态清点：CASE_IDS 81 / 四组并集与互斥
```

分类自检变异（在 `tests/t4/.qa-mut-run.sh` 临时副本上做，做完即删；仓库文件零残留）：

```bash
# 变异1：删掉 FAST_CASES 的 81 行
bash tests/t4/.qa-mut-run.sh --fast
# 变异2：把 82 改成 81（重复 + 缺 82）
bash tests/t4/.qa-mut-run.sh --fast
# 变异3：把 91 改成 99（未知编号 + 缺 91）
bash tests/t4/.qa-mut-run.sh --fast
```

## 二、实测数字

门禁执行时分支 `feat/490-test-suite-health`，`git status --porcelain` 为空；`NAO_SKILLS` / `NAO_FLEET` 宿主未导出。

| 门禁 | rc | 精确数字 / 输出 |
|---|---|---|
| `bash tests/t4/run.sh -t`（`NAO_SKILLS="$PWD"` 导出真仓，`T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1`） | 0（收口 `RESULT: PASS` 后 runner `exit 0`；后台启动未另回写 `$?`） | **81/81 PASS**（汇总 PASS 行 81 · 非 PASS 行 0）· **FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17**（白名单 17）· 断言 `[PASS]` 合计 **4321** · `[TIMING] 合计 2146.339s · 81 例`（81 条 per-case TIMING）· 墙钟 21:38:49→22:14:38 ≈ **2149s** · 无 WIPED/LOG_LOST/读数不完整 |
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=125` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json`（0 错误） |
| `bash tests/t4/run.sh --fast` | 0 | **26/26 PASS** · SKIP=0 · DEGRADE=0 · NOTE=2（`31:backend-gate`、`34:backend-gate`）· 墙钟 **148s**；起跑打印「只跑白名单 26 例」「跳过 55 例（真机类/重档）：…」「本档未覆盖（快档绿 ≠ 全绿）：真机类 4 · 替身重档 25 · 单价超限 26」 |
| `env -u NAO_SKILLS -u NAO_FLEET bash tests/t4/run.sh --case 18` | 0 | `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` |
| `env -u NAO_FLEET NAO_SKILLS=/nonexistent-target bash tests/t4/run.sh --case 18` | 0 | `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` |
| `env -u NAO_FLEET NAO_SKILLS="$PWD" bash tests/t4/run.sh --case 18` | 0 | `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0）` |
| `bash tests/t4/run.sh --case 73` | 0 | `RESULT: PASS` · 11 条 `[PASS]` 断言全过（含 ③b `files=126` 读夹具、③c `files=125` 显式真仓生效） |
| `env -u NAO_FLEET NAO_SKILLS="$PWD" bash tests/t4/run.sh --case 73` | 0 | `RESULT: PASS`（同 11 条断言，③b/③c 均 PASS） |
| `env -u NAO_FLEET NAO_SKILLS=/nonexistent-target bash tests/t4/run.sh --case 73` | 0 | `RESULT: PASS`（同 11 条断言，③b/③c 均 PASS） |

分类自检与变异自证：

- 静态清点（`--list --fast` + `run.sh` 解析）：`CASE_IDS=81`、`FAST_CASES=26`、`FAST_SKIP_REAL=4`、`FAST_SKIP_DOUBLE=25`、`FAST_SKIP_PRICE=26`；总项 81、并集 81、重复 0、缺登记 0、未知 0；`tests/t4/cases/*.sh` 81 个、与 `CASE_IDS` 一一对应。
- 变异 1（删 81）⇒ **rc=1**，stderr 点名：`参数错误: 快档分类缺失用例 81 —— 新增用例必须在 run.sh 的 FAST_CASES 或 FAST_SKIP_* 中登记（AC9：禁止静默漏测）`。
- 变异 2（82→81）⇒ **rc=1**，stderr 同时点名缺失 82 + `参数错误: 用例 81 在 FAST_CASES / FAST_SKIP_* 中重复或重叠（白名单自相矛盾）`。
- 变异 3（91→99）⇒ **rc=1**，stderr 同时点名缺失 91 + `参数错误: 快档分类含未知用例 99（不在 CASE_IDS 中）`。
- 恢复后真实 `--fast` 起跑分类段正常打印（26 例白名单 / 跳过 55 例 / 未覆盖清单），临时副本删除、`git status` 零残留。

AC3 基线/报告复核（读原始日志与 `report.md`）：

- `/tmp/t690-baseline-clean.log`：`[TIMING] 合计 1989.135s · 81 例`（81 条）、`SKIP=0 · DEGRADE=0 · NOTE=18`、`RESULT: PASS`；基线工作树 `/tmp/naobaseline` 位于 `c339d26` 干净树。
- `/tmp/t690-after-real.log`：`[TIMING] 合计 2098.384s · 81 例`（81 条）、`SKIP=0 · DEGRADE=0 · NOTE=17`、`RESULT: PASS`。
- 本 QA 单跑（负载更高）`2146.339s`，与报告结论一致（PASS/SKIP/DEGRADE 结论一致；未宣称提速收益；报告已给 per-case 表并要求结构性提速另立任务）。`report.md` 行 73/82 的控制台总计与原始日志逐字一致。

变更审读（AC5「无既有断言放宽」）：

- `git show --stat 559c51f`：5 文件 `+82 −23`；`tests/t4/cases/73` 仅 `+20 −1`，唯一删行是注释行（补写 T690 说明），断言只增不减（新增 ③b/③c）。
- `tests/t4/lib.sh` 仅加 `unset NAO_SKILLS` + `T4_PKG_VERSION` 复用（原 `PKG_VERSION` 计算保留为回退）；`lib-backend.sh` 仅等价微优化（无 ESC 时输出等价、目录存在时跳过 `mkdir`）；`run.sh` 分类自检加严（新增未知编号与组间互斥检查）未删除既有检查；无用例编号改动、无用例删除、无断言放宽。
- `tests/t4/README.md` 已同步：全量 81 例、快档白名单 26 例、`--fast` 跳过 55 例、包根环境隔离口径（`unset NAO_FLEET` + `unset NAO_SKILLS`，正负控在 cases/06 / cases/73）；与 `run.sh` 及实测输出一致。

## 三、逐条 AC 判定

- **AC1 PASS**：导出 `NAO_SKILLS=<真仓>` 全量 `-t` 一次实测 **81/81 PASS、rc=0、SKIP=0、DEGRADE=0**（NOTE=17 均为白名单），无假红。不导出全量按 PM 省时纪律本轮未重复跑（RD 报告 §2.1 已在干净副本给 81/81 PASS 同口径数字）；不导出态由 QA 单例 `--case 18` / `--case 73` 复验 rc=0 PASS，与导出态结果一致。
- **AC2 PASS**：`--fast` rc=0、26/26 PASS，无「未分类用例 81–91」硬错；起跑即打印跳过 55 例清单与三组未覆盖清单；分类自检四组并集 = `CASE_IDS`（81）、无重叠/重复/未知；三向变异（缺失/重复/未知）均 rc=1 并点名。
- **AC3 PASS**：全量 `-t` 实测 per-case 81 行 + 总墙钟 `2146.339s · 81 例`；`report.md` 含基线与改动后 per-case 对照表、总墙钟基线 `1989.135s` → `2098.384s`（原始日志可核）、并明确不宣称提速收益与结构性优化另立任务；三次（基线/报告后跑/QA 单跑）结论一致。
- **AC4 PASS**：`NAO_SKILLS` 指向不存在目录 / 指向真仓 / 不导出三态下 `--case 18` 与 `--case 73` 均 rc=0 PASS；`case 73` 新增 ③b（宿主 `NAO_SKILLS`/`NAO_FLEET`=真仓经 `lib.sh` 启动中和仍读夹具 `files=126`）与 ③c（显式 `env NAO_SKILLS=真仓` 优先级不被破坏 `files=125`）正负控均过；不导出时原结果不变。
- **AC5 PASS**：`bash .agents/scripts/nao-fleet.sh check` rc=0（`roles=7 · files=125`）· `npm run check:agents` rc=0；`tests/README.md` 与新分类/隔离口径一致；diff 核无既有断言放宽、无用例删除/编号变更、无产品/机制行为改动。

## 四、未覆盖项与理由 / 风险

- 不导出态全量复跑：按 PM 派单省时纪律「全量只跑一次，其余状态用单例」未执行；已以导出态全量 + 三态单例（case 18/73）+ RD 报告干净副本全量证据覆盖，风险低。
- 已知残留（非本任务改动面）：`cases/27` 活 cache 正控对并行负载敏感（RD 报告已记录）；本次单跑 case27 **PASS**，未抖红。
- 视觉/UI 呈现验收：不适用（测试基建改动，无 UI 呈现）。
- 无阻塞缺陷。

## 五、放行 / 不放行

**放行**。AC1–AC5 全部 PASS；全量单跑 81/81 PASS（SKIP=0 · DEGRADE=0 · NOTE=17 白名单）+ `--fast` 26/26 PASS + `check` rc=0（roles=7/files=125）+ `check:agents` rc=0；分类自检变异三向必红且恢复零残留；无既有断言放宽；既有 flaky 项 case27 本轮单跑 PASS。合并按流程由 RD 在 PM 授权后执行，QA 不催合。
