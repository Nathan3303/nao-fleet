# QA 独立验收报告 · T744（默认角色模型后全量用例 18/24/32 夹具/期望适配）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T744-default-model-test-fixtures/kickoff.md`（fix workflow，无 prd.md）· `fix-note.md` · 缺陷依据 `.nao-fleet/tasks/T743-release-v0.67.0/defects.md`（DEF-T743-01/02/03）
- 被测：分支 `fix/605-t744` · 提交 `563add3`（RD 交付；本报告另行提交）
- 派单范围：复验 T744（Issue #605，fix P1）——适配 T742 默认角色模型后的 3 个全量失败用例；只核对/复验 `tests/t4` 夹具与期望 + fix-note，不改生产语义；**不跑全量 `test:t4:full`**（留 T743 复验轮，只跑一次不并行）。
- 派单作用域与变异：验收对象为分支 `563add3` 改动（3 个测试文件 + fix-note）；只读审查 diff + 定向实跑；用例自带变异/反证（case 24 AC3 全局 PROMPT 变异负控、case 18 四态/变异、case 32 ⑦'/⑦'' 反证）均实跑通过；未改仓库测试/生产文件。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=0 · regression-test=0

> fix workflow gates = `repro` / `regression-test` / `check`；`repro=0` = 修复前失败已独立复现（T743 轮实跑 18/24/32 均 FAIL），修复后同用例绿；`regression-test=0` = 本轮目标回归用例（18/24/32/74/06）全 PASS；**全量 `test:t4:full` 按派单留 T743 复验轮**；`docs-build=na`（本单无文档改动）。

## 测试计划

- 测什么：
  - AC2 范围/越界：`git show --stat 563add3` 与 `git diff main...HEAD` 文件面；生产 `.agents/**`、文档、版本号、product.md、notes、历史任务零改动。
  - AC1/AC3 红→绿与防削弱：逐 hunk 审查 18/24/32 diff 是否仅适配 T742 默认模型口径且保留原判据（case 24 提示卡/路径通道/逐字重建不弱化；case 18 `warn=1`+`codegraph !` 不掩蔽+`rc=0` 保留；case 32 真 herdr+真 pi 生命周期/布局/幂等/迁移/close 忙闲/几何场断言保留，仅补测试凭据 + `NAO_UPDATE_ON_ENSURE=0`）。
  - AC4 实跑复验：`--case 18` / `24` / `32` 各 PASS；`--case 74`（默认模型语义回归）与 `--case 06`（files=139 / functions=384 守恒）PASS；`check` / `check:agents` rc=0；DEF-T743-01/02/03 关闭证据。
- 不测什么：全量 `npm run test:t4:full`（按派单留 T743 复验轮）；发布/tag/npm publish/合并（不在本单）；视觉/UI 呈现（不适用，无 UI 改动）。
- 风险评估：仅测试夹具改动、风险低；主要风险为「为绿而削弱断言」或「测试凭据外泄到用户 `~/.pi`」——已逐 hunk 核对 + case 32 ⑧ 用户目录快照断言 PASS 规避。

## 分层对齐

- 测试夹具/期望层：case 18（check 白名单夹具）、case 24（ensure 命令串逐字重建期望）、case 32（真 herdr+pi 私有 agent-dir 夹具）。
- 命令/契约回归：case 74（包内默认模型 + 覆盖优先级）、case 06（静态契约 + files/functions 守恒）、`check` / `check:agents`。
- 各态断言：成功态（3 目标用例 + 74/06 PASS）；失败有输出（case 74 未知角色/白名单 fail loud；case 18 白名单越界红态由旧证据/变异证明）；无凭据/超时态（case 32 ⑦'/⑦'' 无 settings 信任超时、桩 pi 不就绪反证 PASS；测试凭据仅本地假 key 不联网）；RED→GREEN（修复前 T743 实跑 18/24/32 FAIL，修复后 PASS）。
- 数据通道：`roles.yaml` 默认模型 → `ensure` 拼接 `--model` 进入启动命令串（case 74/24 经 `T4_HERDR_CALL_LOG`/split-window 命令串校验）；case 32 经真 herdr pane 启动真 pi（私有 `PI_CODING_AGENT_DIR` 的 `settings.json` + `auth.json` 文件通道）；check 模型白名单经环境变量 `NAO_MODEL_WHITELIST` 传入。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline main..HEAD
git show --stat 563add3; git show --name-only --format= 563add3; git show --numstat --format= 563add3
git diff main...HEAD --stat; git diff main...HEAD --name-status
git diff main...HEAD -- .agents package.json package-lock.json .nao-fleet/product.md README.md docs apps
git tag --list v0.67.0
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
find .agents -type f | wc -l
bash tests/t4/run.sh --case 18 > /tmp/t744-case-18.log 2>&1
bash tests/t4/run.sh --case 24 > /tmp/t744-case-24.log 2>&1
bash tests/t4/run.sh --case 74 > /tmp/t744-case-74.log 2>&1
bash tests/t4/run.sh --case 06 > /tmp/t744-case-06.log 2>&1
bash tests/t4/run.sh --case 32 > /tmp/t744-case-32.log 2>&1
gh pr view 606 --json title,body,baseRefName,headRefName,state,isDraft,commits
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=139`；`find .agents -type f | wc -l` = 139。
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无错误）。
- `--case 18`：rc=0 · RESULT: PASS · **PASS=67 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0**（I2 `warn=1`、`codegraph !` 行、check rc=0 全 PASS）。
- `--case 24`：rc=0 · RESULT: PASS · **PASS=79 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0**（含 `AC2① 包内默认角色模型：uiux-designer 命令行带 --model qwen3.8-flash`、逐字重建 diff 为空、`--append-system-prompt`/路径通道/AC3 变异负控全 PASS）。
- `--case 32`：rc=0 · RESULT: PASS · **PASS=97 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=1**（白名单 `32:backend-gate`；含测试凭据夹具自检、rd-fe/qa 就绪、布局 A、迁移、幂等、close 忙闲、60×20/40×8、⑦'/⑦'' 反证全 PASS；整轮 wall clock 31474ms ≤ 90s）。
- `--case 74`：rc=0 · RESULT: PASS · **PASS=39 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0**（包内默认 qa/rd-fe/uiux 与其余角色无 `--model`、config/CLI 覆盖优先级全 PASS，默认模型语义未变）。
- `--case 06`：rc=0 · RESULT: PASS · **PASS=401 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2**（白名单 `06:static-contract`×2；含 `T567-A: 清单行数 == 384` 与 `files=139` 守恒 PASS）。
- 修复前红态（T743 轮同仓实跑，日志 `/tmp/t743-t4-full.log`）：case 18 FAIL（2 断言）、case 24 FAIL（1 断言）、case 32 FAIL（19 断言）→ 修复后同三例全 PASS（红→绿成立）。
- 范围核对：`563add3` 仅 4 文件（3 个测试 + fix-note.md，共 +75/−7）；`main...HEAD` 7 文件 = 上述 4 + PM 立项 `task-idx.md` / `kickoff.md` / `workflow.txt`；`git diff main...HEAD -- .agents package.json package-lock.json .nao-fleet/product.md README.md docs apps` 输出 0 行（生产/文档/版本/基线/notes/历史任务零改动）；工作区干净；`v0.67.0` tag 不存在。
- 防削弱逐 hunk：case 18 仅白名单值纳入 3 个默认模型 + 注释（3+/1−），3 条 I2/原断言全保留；case 24 `expected_inner` 增可选 `model` 并原位拼 `--model`，新增 1 条显式模型断言、原 `diff_assert` 改为含 model 的逐字重建，提示卡/路径通道/变异断言未删；case 32 纯新增（11+/0−：auth.json 假凭据 + 夹具断言 + `NAO_UPDATE_ON_ENSURE=0` 三处），无原断言删改。
- PR #606：OPEN / base=`main` / head=`fix/605-t744`；正文含「文档同步」节（说明无用户文档改动）与 `Closes #605`。

## 缺陷（闭环）

- **DEF-T743-01**（case 24）：**Fixed（`563add3`）→ Verified** —— `--case 24` PASS 79 断言，显式断言并逐字重建 `uiux-designer --model qwen3.8-flash`，其余判据未弱化；可关闭（全量 87/87 留 T743 复验轮最终收口）。
- **DEF-T743-02**（case 18）：**Fixed（`563add3`）→ Verified** —— `--case 18` PASS 67 断言，白名单夹具纳入 3 个默认模型后保留空条目 `warn=1`、`codegraph !` 不掩蔽与 `rc=0`；`check` 生产校验语义零改动；可关闭。
- **DEF-T743-03**（case 32）：**Fixed（`563add3`）→ Verified** —— `--case 32` PASS 97 断言，私有 agent-dir 预置测试凭据（假 key 不联网、不写用户 `~/.pi`，⑧ 快照断言 PASS）+ `NAO_UPDATE_ON_ENSURE=0`，真 herdr+pi 生命周期与布局/幂等/忙闲/几何场原断言全保留；可关闭。
- 无新增缺陷。

## ③ 逐 AC 结论

- **AC1**：PASS —— 三例修复前失败有 T743 实跑证据（18/24/32 = 2/1/19 断言 FAIL），修复后 `--case 18/24/32` 分别 PASS（67/79/97 断言，FAIL=0），且 diff 未放宽原判据，红→绿成立。
- **AC2**：PASS —— `563add3` 仅 3 个 `tests/t4/` 文件 + `fix-note.md`；`main...HEAD` 另含 PM 立项 3 文件；生产 `.agents/**`/文档/版本号/product.md/notes/历史任务零改动（定向 diff 0 行）；工作区干净。
- **AC3**：PASS —— 逐 hunk 审查 + 实跑：case 24 保留 `--append-system-prompt`/提示卡逐字一致/路径通道/AC3 变异负控；case 18 保留 `warn=1` + `codegraph !` 不掩蔽 + `rc=0` 且未改 check 语义；case 32 纯新增（11+/0−）保留真 herdr+pi 生命周期/布局/幂等/迁移/close 忙闲/40×8·60×20 断言与 ⑦'/⑦'' 反证。
- **AC4**：PASS —— 目标用例 18/24/32 全 PASS；`--case 74`（默认模型语义回归）PASS 39 断言、`--case 06` PASS 401 断言（files=139 / functions=384 守恒）；`check` rc=0（roles=7 files=139）、`check:agents` rc=0；DEF-T743-01/02/03 复验关闭证据齐备（全量 87 例按派单留 T743 复验轮）。

## ④ 未覆盖项与理由

- 全量 `npm run test:t4:full`：按派单明确留 T743 复验轮执行（只跑一次、不并行）；若届时仍有失败则对应缺陷 Reopen，T743 仍不放行。
- 发布/合并/tag/npm publish：不在本单范围（红线禁）。
- 视觉/UI 呈现：不适用（仅测试夹具/期望改动，无用户可见 UI 变化）。
- 真实外部 provider 联网调用：未做（测试凭据为本地假 key、不联网；真 pi 生命周期验证已由 case 32 覆盖）。

## 结论（放行 / 不放行）

**放行（T744）**。目标用例 18/24/32 全 PASS（67/79/97 断言，FAIL=0），回归用例 74/06 PASS，`check`/`check:agents` rc=0，范围无越界、无断言削弱；DEF-T743-01/02/03 复验通过可关闭。已知残留：全量 `test:t4:full` 87 例按派单留 T743 复验轮作最终发布放行门槛（届时失败则 Reopen）。
