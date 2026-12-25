# QA 独立验收报告 · T696 全量测试结构性提速

- 任务：T696（Issue #504）· 交付提交 `b8d4c3c` · 分支 `feat/504-t4-full-speedup`
- 验收人：qa · 日期：2026-12-25
- 环境：4 核（nproc=4）· GNU bash 5.3.20 · `XDG_RUNTIME_DIR=/run/user/1000` · 同机对照基线取自 T690（1989.135s）/ T693（2146s）记录
- 判定口径：按 PM 裁定 **82 例**（基线 81 + T695 新增用例 93）验收 AC1

## ① 跑了什么命令（逐字）

| # | 命令 | rc |
| :-- | :--- | :-- |
| 1 | `npm run test:t4:full`（全量只跑 1 次，墙钟用 `date +%s` 前后实测） | 0 |
| 2 | `bash tests/t4/run.sh --fast` | 0 |
| 3 | `bash tests/t4/run.sh --fast -j4 -t`（变异注入态：临时改坏 `tests/t4/cases/81-task-brief.sh` 第 94 行断言期望 `"- 任务：T1 · demo task"` → `"- 任务：T1 · MUTATED-QA"`） | 1 |
| 4 | `git checkout -- tests/t4/cases/81-task-brief.sh` 后 `bash tests/t4/run.sh --fast`（还原复绿） | 0 |
| 5 | `bash tests/t4/run.sh --case 06` | 0 |
| 6 | `bash tests/t4/run.sh --case 62` | 0 |
| 7 | `bash tests/t4/run.sh --list` | 0 |
| 8 | `bash tests/t4/run.sh --preflight` | 0 |
| 9 | `bash tests/t4/run.sh -j 0` / `-j abc` / `--jobs=0` / `--jobs=x` / `-j` | 1 / 1 / 1 / 1 / 1 |
| 10 | `T4_JOBS=0 bash tests/t4/run.sh --list` / `T4_JOBS=abc bash tests/t4/run.sh --list` | 1 / 1 |
| 11 | `bash .agents/scripts/nao-fleet.sh check` | 0 |
| 12 | `npm run check:agents` | 0 |

静态核对：`git diff --name-only b8d4c3c^ b8d4c3c` 仅 `tests/t4/run.sh`、`tests/README.md`；用例脚本 0 改动、0 断言删除（`grep -c '^-.*t4_assert'` = 0）；`CASE_IDS` 82 例与父提交一致、`tests/t4/cases/*.sh` 82 个；`--list` 用例行 82（+1 标题行 = 83 行）；全量输出头部顺序与 `CASE_IDS` 逐项一致（order_match=True）。

## ② 实测数字

### 全量 `npm run test:t4:full`（AC1）

- 墙钟：**862s**（14m22s）
- 用例：**82/82 PASS** · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17/17）
- 断言：行首 `[PASS]` 4402 条、`[FAIL]` 0 条
- 汇总行：`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · rc=0
- 缓存目录 `/tmp/nao-t4.1xcmIL（已清理）`，工作区无残留

### 墙钟对照（AC2）

| 口径 | 基线 | 改动后（QA 实测） | 占比 | 降幅 | ≤60% |
| :--- | ---: | ---: | ---: | ---: | :-- |
| 对 T690 `-t` 串行记录（81 例） | 1989.135s | 862s | **43.34%** | 56.66% | 达标 |
| 对 T693 QA 全量记录 | 2146s | 862s | **40.17%** | 59.83% | 达标 |

- 与 RD 自报 850s 相差 12s（+1.4%），属同机正常波动，量级一致。
- 对照依据：PRD §五允许「基线（T690/T693 记录或当场串行复测）」，本次未串行复测（遵守「全量只跑 1 次」省时纪律）。

### 快档与兼容选项（AC4）

| 命令 | rc | 用例结果 | 备注 |
| :--- | :-- | :--- | :--- |
| `--fast` | 0 | 26 PASS · 跳过 56 例 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2/2） | 61s；`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` |
| `--case 06` | 0 | 1 PASS · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2/2） | 96s |
| `--case 62` | 0 | 1 PASS · SKIP=0 · DEGRADE=0 · NOTE=0 | 5s |
| `--list` | 0 | 82 用例行（+1 标题 = 83 行） | |
| `--preflight` | 0 | 前置探测正常 | bwrap 网络隔离 / strace / pi CLI 可用 |

- 分类自检：`--fast` 起跑分类自检（并集=CASE_IDS、无重叠、无未知）未报错，正常进入执行。
- 非法并行度：`-j 0` / `-j abc` / `--jobs=0` / `--jobs=x` / `T4_JOBS=0` / `T4_JOBS=abc` 均 rc=1 且提示 `并行度非法: <值>（需…）`；`-j` 缺参 rc=1 提示 `-j/--jobs 缺少参数值`。

### 变异自证（AC3）

- 注入：改坏 case81 一条断言期望 → `bash tests/t4/run.sh --fast -j4 -t`：rc=**1**，**25 PASS / 1 FAIL**，case81 标 `FAIL`，`RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）`；`-t` per-case 计时仍输出（26 条 `[TIMING] 用例 NN …s` + `[TIMING] 合计 174.834s · 26 例`）。
- 还原：`git checkout` 后 `bash tests/t4/run.sh --fast` → rc=0、26 PASS（复绿），`git status` 干净。

### 机制体检（AC5）

- `bash .agents/scripts/nao-fleet.sh check`：rc=0，`check: OK · roles=7 · files=127`
- `npm run check:agents`：rc=0
- `tests/README.md` 已同步：默认并行度 4 / `-j N`/`--jobs`/`T4_JOBS` 用法与非法值 rc=1 / 每例独立 `T4_CACHE_DIR` 与 `TMPDIR` 隔离 / 排序确定性 / `EXCLUSIVE_CASES=(27 32)` / 82 例（快档跳过 56 例）/ 性能 850s vs 1989.135s。

## 逐 AC 结论

| AC | 结论 | 依据 |
| :--- | :-- | :--- |
| AC1 全量结果一致 | **PASS** | 82/82 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17/17）· `RESULT: PASS` · rc=0（按 PM 裁定 82 例） |
| AC2 墙钟 ≤60% 基线 | **PASS** | 862s = 43.34%（vs T690 1989.135s）· 40.17%（vs T693 2146s） |
| AC3 变异必红 + 计时 | **PASS** | 改坏 case81 ⇒ 1 FAIL + rc=1；还原复绿 rc=0；`-t` 26 条 per-case 行 + 合计 174.834s 照常输出 |
| AC4 兼容与分类自检 | **PASS** | `--fast`/`--case 06`/`--case 62`/`--list`/`--preflight` 均 rc=0 语义一致；分类自检通过；仅改 runner/README，未删用例、未改用例编号、未放宽断言 |
| AC5 设计一致性与文档 | **PASS** | `check` rc=0 · `check:agents` rc=0 · README 与实现一致（默认 4 / `-j/--jobs/T4_JOBS` / 隔离 / 82 例 / 性能数字） |

### 数据通道 / 各态断言 / 作用域+变异

- 数据通道：每例 worker 使用独立 `$T4_CASE_CACHE_ROOT/<id>`（`nao-t4.XXXX/<id>`）与 `TMPDIR=$T4_CASE_RUN_META/tmp-<id>`；runner 元数据在 run 级 `t4.XXXXXX` 临时根；日志落 run 根 + 用例自己 cache；断言取 stdout/rc 与落盘产物（输出按 CASE_IDS 顺序冲刷，实测顺序一致）。
- 各态断言：全量 82/82 PASS（862s，rc=0）；快档 26 PASS/56 跳过（61s，rc=0）；单例 06/62 PASS；兼容选项与非法参数 rc 精确；变异态 81 FAIL 且 rc=1；均给出 PASS/FAIL/SKIP 精确数字，无中止。
- 作用域+变异：断言作用域 = 全量汇总 + per-case 结果 + rc + 墙钟；变异自证改坏一例断言必 FAIL 且 rc≠0，还原必绿。

## ③ 未覆盖项与理由

- 基线未当场串行复测（约 33–36 分钟）：按 PRD §五采用 T690/T693 同机记录，且遵守 PM「全量只跑 1 次」纪律。
- 全量未做第二次重复运行（确定性只以一次全量 + 顺序核对 + 快档/还原复跑佐证）：PM 省时纪律。
- 未跑 `-j 1` 串行对照（耗时等同基线）；`-t` per-case 计时在快档变异跑验证，未在全量再加 `-t`（`npm run test:t4:full` 字面命令不含 `-t`，与改动前一致）。
- 未验证无 `XDG_RUNTIME_DIR` 环境下 case27 的 TMPDIR 回落分支（本机已设 `XDG_RUNTIME_DIR`）；未跑文档站 build/links（本次未触文档站）。

## ④ 放行结论

**放行（PASS）**。AC1–AC5 全部通过，无阻塞缺陷、无残留。

残留说明（非阻塞）：
- `tests/README.md` 性能数字 850s 为 RD 自报，QA 同机复测 862s（+1.4%），占比仍远低于 60%，建议不改文档或由 RD 按需微调。
- PRD §七 AC1 文字仍为 81/81；按 PM 裁定以 82/82 验收，PRD 未由 QA 改动（留 PM 归档口径）。

---

三身份字段：
- 可否：能
- 范围外（未做）：基线串行复测、全量二次重复、`-j 1` 串行对照、无 XDG_RUNTIME_DIR 环境演练、文档站构建/链接检查
- 发现：无缺陷；观测项 2 条（README 850s vs 实测 862s 波动 1.4%；PRD AC1 旧文字 81/81 待 PM 口径归档）
