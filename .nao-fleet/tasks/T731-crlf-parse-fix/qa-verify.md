# QA 独立验收报告 · T731（修复 CRLF 任务索引仓解析失败）

- 状态：已定稿 · 更新：2026-12-29 · Owner：qa
- 指针：`.nao-fleet/tasks/T731-crlf-parse-fix/kickoff.md`（AC1–AC5）· `repro.md` · `fix-note.md`
- 被测：分支 `feat/579-t731-crlf` · 提交 `89ea1355c3927843ae90644ee1b87506ba504935`
- 派单范围：独立验收 T731 AC1–AC5（CRLF 临时仓夹具对照 LF 基线、只读/保留 CRLF、变异必红、目标与既有触及用例、文档同步、门禁与 PR 元数据）；未跑全量（归发版前）、未起真机 pi/herdr。
- 派单作用域与变异：断言作用域 = 独立 `/tmp` 夹具各入口关键 stdout 字段 + rc/stderr + LF 基线逐字节对比 + 夹具文件 CR 字节保留 + `git status`；变异 2 组（删去 `tasks-index.sh` 两处 `sub(/\r$/, "", $0)` 并去除 `trim` 中 `\r` ⇒ `tasks brief` 必红复现「任务目录不存在」、`workbench acceptance` 降级并点名「任务目录不存在」）。

## 门禁结果

- 门禁结果：repro=0 · regression-test=0 · check=0

## 测试计划

- 测什么：AC1/AC2 独立 `/tmp` 临时 git 仓夹具（`task-idx.md`、`task-archive.md`、`workflow.txt`、`deps.md`、`kickoff.md`、`brief.md`、`prd.md`、`qa-verify.md` 全转 CRLF）对照 LF 基线跑 `tasks status/brief/ready/ready --json/blocked/memory/land`、`workbench acceptance/stale/draft issue/release prep`、`check -v`、`ensure --task` 同源 `build_system_prompt`；AC3 归档目录与快照探针；AC4 用例 97 + 独立变异 + 既有触及用例；AC5 门禁、文档与 PR 元数据。
- 不测什么：全量测试（按项目约束归发版前/批次收尾）；真 pi/herdr 会话（本缺陷为纯文本解析，夹具离线运行）；UI 呈现（无 UI 改动，不适用用户验收清单）。
- 风险评估：最高风险为写入侧误转码污染用户仓 CRLF 文件；以夹具 `git status` 干净 + 文件仍含 CR 字节断言与只读实现复核缓解。

## 分层对齐

- 单元 / 夹具：`tests/t4/cases/97-crlf-task-layer.sh`（纯 shell 解析层 + 临时 git 仓夹具，对应 infrastructure 解析边界与 presentation CLI 输出契约）。
- 集成 / E2E：以真实 CLI 入口在临时仓执行（`tasks`/`workbench`/`check`/`ensure` 同源），不涉及真实 pi/herdr 进程。
- 各态断言：成功 = CRLF/LF 各入口 rc=0 且输出逐字一致（PASS）；失败有输出 = 去 CR 变异 `tasks brief` rc=1 输出「任务目录不存在」（PASS）；失败无输出/无副作用 = 全部入口跑完夹具 `git status` 无改动、CR 保留、acceptance/stale 无「任务目录不存在」（PASS）；无凭据 = 不适用（纯本地文件解析、零网络）；超时 = 不适用（无外部网络/会话调用）。

## 数据通道

- 被测实现数据传递 = 文件读取（`.nao-fleet` 任务层文本）+ 返回值/rc + stdout/stderr；临时夹具路径 `/tmp/qa-t731.*`（git 仓），子 shell/子进程场景已实跑；未跨进程传自定义数据。

## ① 跑了什么命令（逐字）

```bash
# 门禁与元数据
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --list | tail -n +2 | wc -l
git show --stat 89ea135
bash .agents/scripts/nao-fleet.sh check -v   # 由独立夹具入口覆盖（CRLF 快照探针）

# 目标与既有触及用例
bash tests/t4/run.sh --case 97
for c in 67 79 81 82 87 94 95 96 06; do bash tests/t4/run.sh --case "$c"; done

# 文档站与用户视角
npm run docs:build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs

# 独立 CRLF 夹具（/tmp/qa-t731.*，自建临时 git 仓；LF 基线 → .nao-fleet 全部文件 sed -i 's/$/\r/' 转 CRLF 并提交 → 复跑，逐入口 cmp rc/stdout/stderr）
# 入口：tasks status / brief T8 / brief T9 / ready / ready --json / blocked / memory T8 /
#       workbench acceptance T8 / acceptance T0（归档）/ stale / draft issue T8 / release prep T8 /
#       check -v / build_system_prompt（ensure --task 同源）/ tasks land T9（含重跑幂等）
# 变异：复制 scripts 到 /tmp，删去 tasks-index.sh 中 sub(/\r$/, "", $0) 并去除 \r 后复跑 brief/acceptance
# 只读：夹具跑完 git status --porcelain 行数 + 各文件 grep -c $'\r'
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=135`（`find .agents -type f | wc -l` = 135）
- `npm run check:agents`：rc=0
- `case 97`：rc=0 · `RESULT: PASS` · PASS=144 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- 既有触及用例：67 PASS=95 · 79 PASS=29 · 81 PASS=129 · 82 PASS=78 · 87 PASS=13 · 94 PASS=782 · 95 PASS=151 · 96 PASS=270 · 06 PASS=401（FAIL=0 / SKIP=0；06 NOTE=2 命中白名单）
- 用例清单：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = 86（与 `CASE_IDS` 登记同步）
- `functions.txt`：`grep -vc '^#\|^$' .agents/scripts/fleet/functions.txt` = 378（case 06 三向断言 PASS）
- 文档站 `build`：rc=0；`check:links`：rc=0（`✓ AC7 通过：扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处 · 图标 80 条 / 2 个唯一文件`）
- `user-view-check`：rc=0（`✓ 扫描 39 个文件，未发现裸写机制路径`）
- 独立 CRLF 夹具：15 组入口 LF/CRLF rc+stdout+stderr `cmp` 差异数 = 0；CRLF 下 status/brief×2/ready/ready --json/blocked/memory/acceptance×2/stale/draft/release prep/check -v/prompt/land/land 重跑 rc 均为 0；crlf stdout/stderr 含 CR 行 = 0；夹具 `git status --porcelain` 行数 = 0；`task-idx.md`/`task-archive.md`/`workflow.txt`/`deps.md`/`kickoff.md`/`brief.md`/`prd.md` 仍含 CR（grep -c = 14/3/1/1/5/13/6）；变异后 `tasks brief T8` rc=1 且含「任务目录不存在」、`workbench acceptance T8` rc=0 且含「任务目录不存在」；变异跑后真仓 `git status --porcelain` 行数 = 0
- `git show --stat 89ea135`：10 files changed, 370 insertions(+), 18 deletions(-)，与交付摘要一致
- `repro.md` 存在且现象/真实输出与修复目标一致；`fix-note.md` 含现象/复现/根因/改动点/回归证据/影响面（含回滚）
- 文档同步：`docs/INSTALL.md:266` 与 `apps/document/content/advanced/nao-fleet.md:31` 均为「任务层文本解析兼容 LF / CRLF：……只读，不改写磁盘文件」

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— 独立夹具 CRLF `task-idx.md`/`task-archive.md` 下 `tasks status/brief/ready/blocked/memory/land` 与 LF 基线 rc/stdout/stderr 逐字一致（配对差异 0），字段无 CR，任务/归档目录均识别正常；`land` 入队与重跑幂等 rc=0。
- **AC2**：PASS —— `workflow.txt` CRLF 识别 `fix`/`docs`，`deps.md` 阻塞关系与 `ready` 结果同 LF，`kickoff.md`/`brief.md`/`prd.md` 段落正常，`ready --json` 的 workflow 字段来自 CRLF 文件；`build_system_prompt`（`ensure --task` 同源路径）rc=0 且上下文包含去 CR 后的标题/目标/工作流/brief 段。
- **AC3**：PASS —— CRLF 夹具上 `workbench acceptance T8`、归档 `T0` 均 rc=0 且不含「任务目录不存在」，输出 AC/类型正常；`stale`、`draft issue`、`release prep` 正常；`check -v` 快照探针识别「有 3 个任务行，当前阶段已填」且索引校验通过。
- **AC4**：PASS —— `--case 97` 精确 PASS=144/FAIL=0/SKIP=0；独立变异复现原缺陷（brief rc=1「任务目录不存在」）；既有触及用例 67/79/81/82/87/94/95/96/06 全 PASS（06 NOTE=2 白名单）；用例清单 86、函数 378 守恒；文档同步与实现一致；夹具跑完文件仍 CRLF、git 干净（只读不写回）。
- **AC5**：PASS —— `check` rc=0（roles=7 · files=135）· `check:agents` rc=0 · 文档站 build/check:links rc=0 · `user-view-check` rc=0 · `git show --stat 89ea135` 与交付一致 · PR #580 正文含「文档同步」节、`Closes #579` 与 `Fixes #578`。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按项目约束本轮不跑，归发版前/批次收尾。
- 真机 pi/herdr 会话：本修复为任务层文本只读解析，夹具离线覆盖同源 CLI 入口，无需真机会话。
- 视觉/UI 呈现：无 UI 改动，不适用用户验收清单。

## 结论（放行 / 不放行）

放行。AC1–AC5 全部 PASS，门禁 `repro=0 · regression-test=0 · check=0`，独立夹具证实 LF/CRLF 同结果且只读不写回；已知残留仅全量测试归发版前执行。
