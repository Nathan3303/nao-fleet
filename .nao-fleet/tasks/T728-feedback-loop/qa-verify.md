# QA 独立验收报告 · T728（机制反馈闭环：draft feedback + feedback.source_repo + 外循环口径）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T728-feedback-loop/prd.md` §五/§七 AC1–AC5 · `kickoff.md`
- 被测：分支 `feat/572-t728` · 提交 `5de501455c54497ac19389b4fc213f43c5b84401`（PR #573 · Draft）
- 派单范围：独立验收 AC1–AC5（draft feedback 各态 / `feedback.source_repo` 配置 / 文档协议模板逐字一致 / 门禁精确数字与变异抽查 / PR 正文）；不跑全量（归发版前），不改功能代码，不合并/不打 tag。
- 派单作用域与变异：断言作用域 = 夹具关键 stdout/stderr 行、rc、`git status --porcelain` 前后快照、文档逐字 token、门禁精确数字；独立抽查变异 3 组（漏模板节 / 源仓覆盖失效 / draft 写文件）均命中必红；用例 94 自带 3 组变异亦 PASS。
- 测试环境：Linux 7.3.11-1-omarchy x86_64 · GNU bash 5.3.20 · Node v24.22.3 · 机制包 `package.json` version `0.64.0`；夹具注入假 `gh`（记录调用）与假 `pi`（`9.9.9-qa`），受限 PATH 验证无 `pi`/`git`/`node` 降级。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

> 按 T728 workflow（feat：gates `qa-verify.md` / `check`）保留适用项；无 repro gate 写 `na`；`docs-build` 含文档站 build + check:links。

## 测试计划

- 测什么：
  - AC1：`workbench draft feedback` 无任务号 stdout 纯 Issue 正文（顶部 HTML 注释去重命令/用户确认提示/提交示例 + 六节 + 两段代码块 + 版本/OS/pi/宿主自动字段），无家目录/凭证，只读且不调 `gh`。
  - AC2：`feedback.source_repo` 未配置默认、配置覆盖、空/多斜杠/空格/非法字符/未知键非法值 `文件:行` + 期望格式 rc=1（draft 与 check）；有任务/未知任务/多余参数/非法任务号 rc 与文案；无 pi/git/node 降级；帮助同步。
  - AC3：pm-operations / mechanism-evolution / mechanism 模板 / reference/workbench / fleet-config / 05-task-runtime / README / INSTALL / config 示例与实现逐字一致；`$NAO_SKILLS` 用户视角；user-view-check、文档站 build/check:links。
  - AC4：check / check:agents / case 94 / 78 / 96 / 62 / 95 / 06、文档站、user-view-check 全 rc=0；`functions.txt` 378 守恒；变异 ≥2 组；既有 draft/acceptance/stale/release 抽检不回归。
  - AC5：PR #573 正文「文档同步」节与 `Closes #572`；归档行状态（PM 合前提交）；改动边界（只增 feedback 子命令与配置项）。
- 不测什么：全量 `npm test` / `npm run test:t4:full`（派单与 AGENTS.md 约定归发版前，本轮勿跑/勿并行）；真实 `gh` 在线提交与源仓 triage 实务（本任务只读草稿，禁止调 gh 写）；真实 npm 发布/tag/Release（非本任务）；视觉/UI 呈现（纯 CLI 与文档，不适用）。
- 风险评估：最高风险为配置校验漏判/覆盖不生效、只读草稿产生写入或调用 gh、以及文档与实现文案漂移；以独立夹具（默认/覆盖/5 类非法/降级/任务上下文）、`git status` 快照 + gh spy、文档逐字 token 核对、3 组独立变异与 8 道门禁覆盖。

## 分层对齐

- 契约/静态：case 06 函数清单三向守恒（378）、case 62 帮助分级（workbench -h 20 行）、文档/协议/模板逐字 token 与 PR 元数据。
- 单元/用例：case 78 配置解析/合并/非法 fail loud（50 断言）、case 94 workbench 全量（782 断言，含 T728 feedback 各态与 3 组变异）。
- 集成/CLI：真实 `nao-fleet.sh workbench draft feedback` 在临时 git 夹具逐态实跑（默认/覆盖/非法/降级/任务上下文/只读），并抽检既有 draft issue / acceptance-comment / release-notes / stale / acceptance 输出与 rc。
- 文档/用户视角：文档站 build/check:links、user-view-check（39 文件）、`$NAO_SKILLS` 路径核对。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：成功（默认/覆盖/有任务/降级）rc=0 + 关键 stdout PASS；失败有输出（多余参数/非法任务号/非法配置 rc=1/2 + stderr 点名）PASS；失败无输出（非法配置/多余参数 stdout 空）PASS；无凭据（假 pi/受限 PATH 无 pi/git/node）降级 rc=0 PASS；超时（`pi --version` 有 5s 上限，无网络路径；本轮以假 pi 与降级路径覆盖，无超时分支实测——不适用：只读本地命令）。

## 数据通道

- 文件静态核对 + 夹具/命令 stdout/stderr + rc + `git status --porcelain` 前后快照；配置经 `.nao-fleet/config.yaml` 文件 → `config_load` 解析到 `CFG_FEEDBACK_SOURCE_REPO` → stdout 去重/提交示例；无跨进程数据传递。子 shell 夹具（独立临时 repo 与 PATH spy）已实跑。

## ① 跑了什么命令（逐字）

```bash
cd <仓库根>
git status --short
git branch --show-current
git rev-parse HEAD
git show --stat --oneline 5de5014
gh pr view 573 --json title,body,headRefName,baseRefName,state,isDraft

bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm --prefix apps/document run build
npm --prefix apps/document run check:links

bash tests/t4/run.sh --case 94
bash tests/t4/run.sh --case 78
bash tests/t4/run.sh --case 96
bash tests/t4/run.sh --case 95
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 06

grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt
git show --shortstat --oneline 5de5014

# 独立夹具（临时目录 /tmp/qa-t728*.XXXXXX，已清理）：
#   repo: git init → task-idx(T900) + T900-qa/prd.md + 提交；假 gh 记录调用、假 pi 打印 9.9.9-qa
#   逐态实跑：无任务号 / T900 / T999-nope / T900 extra / 'bad!' / 配置覆盖 acme/widgets /
#             5 类非法配置（空/多斜杠/空格/非法字符/未知键）/ 非法配置下 check /
#             受限 PATH（无 pi/git/node）/ workbench -h / 既有 draft issue·acceptance-comment·release-notes·stale·acceptance
# 独立变异 3 组（git clone --no-hardlinks 到 /tmp/qa-t728mut*.XXXXXX，不改仓库）：
#   A 改模板节标题 / B 去掉 source_repo 覆盖 / C 函数内写文件 → 各自目标断言翻红后清理
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- `bash tests/t4/run.sh --case 94`：rc=0 · RESULT: PASS · PASS=782 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 78`：rc=0 · RESULT: PASS · PASS=50 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 96`：rc=0 · RESULT: PASS · PASS=270 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 95`：rc=0 · RESULT: PASS · PASS=151 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 62`：rc=0 · RESULT: PASS · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0（`workbench -h` 20 行）
- `bash tests/t4/run.sh --case 06`：rc=0 · RESULT: PASS · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `06:static-contract` ×2）
- 文档站 `npm --prefix apps/document run build`：rc=0（build complete in 10.12s）
- `npm --prefix apps/document run check:links`：rc=0（扫描 124 个文件（html 40）· 校验 319 个资源属性 · 外链 0 处）
- `node apps/user-view-check/check.mjs`：rc=0（扫描 39 个文件，未发现裸写机制路径）
- `functions.txt`：清单行数 378（`grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt` → 378），header `total: 378`，case 06 三向守恒 PASS
- 变更面：`git show --shortstat --oneline 5de5014` → 16 files changed, 402 insertions(+), 25 deletions(-)
- 独立夹具实测（默认/覆盖/非法/降级/任务上下文）：
  - 默认无任务号：rc=0 · stderr 空 · 去重命令与提交示例均 `Nathan3303/nao-fleet` · 用户确认提醒/未确认红线/六节/`## 复现（命令 + 输出）`/两段 ```` ```text ```` /机制版本 `0.64.0`/宿主行/pi `pi 9.9.9-qa`/OS `Linux 7.3.11-1-omarchy x86_64`/提交前自检 全命中；`$HOME` 命中 0；gh spy 0 次；`git status --porcelain` 前后一致。
  - 有任务 T900：rc=0 · 影响面首行 `- 发现于任务 T900（分支 \`feat/900-qa\`，提交 \`<sha短>\`；QA 反馈夹具）`；只读且 gh 0 次。
  - 未知任务 T999-nope：rc=0 · `- 发现于任务 T999-nope（未找到任务目录，已省略分支/提交/标题）`（与既有 draft 子命令未知任务 rc=0 骨架口径一致）。
  - 多余参数 `T900 extra`：rc=2 · stdout 空 · stderr `[fleet] workbench draft feedback 只接受一个任务号…`；非法任务号 `bad!`：rc=2 · stdout 空 · stderr `任务号非法…`。
  - 覆盖配置 `feedback.source_repo: acme/widgets`：rc=0 · 去重与提交示例均 `acme/widgets`、默认源仓出现 0 次 · gh 0 次。
  - 非法配置（draft 与 check）：空值/`a/b/c`/`owner/repo x`/`owner/re!po`/未知键均 rc=1、stdout 空、stderr 点名 `<repo>/.nao-fleet/config.yaml:3:` 与期望格式（空值 `期望 owner/repo`、未知键 `feedback 下未知键`）；check 同 rc=1 同点名。
  - 受限 PATH（无 pi/git/node）：无任务号 rc=0 · `pi 版本：<待填>`、OS 仍输出、机制版本 awk 降级仍 `0.64.0`；有任务 T900 rc=0 · 分支取台账、省略提交、保留标题。
  - 帮助：`workbench -h` rc=0 · 20 行 · stderr 空 · 含 `workbench draft feedback [<任务号>]` 与 feedback 注意说明。
  - 既有抽检：`workbench draft issue T900` rc=0（首行 `工作台 · Issue 草稿 · T900（仅草稿，未创建）`）；`draft acceptance-comment T900` rc=0；`draft release-notes T900 0.64.0` rc=0；`stale` rc=0；`acceptance T900` rc=0；stderr 空；`git status` 前后一致。
- 独立变异（临时克隆副本，不改仓库；每组目标断言翻红）：
  - A 模板节标题被改（`## 影响面` → `## 影响面改`）：输出精确节命中 0 → 模板节断言必红。
  - B 去掉源仓覆盖（`repo` 固定默认）：覆盖配置下 `acme/widgets` 命中 0、默认源仓出现 → 覆盖断言必红。
  - C 函数体写入 `.nao-fleet-mutation-leak`：夹具出现泄漏文件且 `git status --porcelain` 变化 → 只读断言必红；清理后复位。
- PR #573：`gh pr view` 正文含「## 文档同步」节与 `Closes #572`（实测均 true），head `feat/572-t728`、base `main`、Draft。

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— 独立夹具无任务号 rc=0、stderr 空、stdout 纯 Issue 正文；顶部注释含默认源仓去重命令/用户确认提醒/未确认红线/提交示例；六节与两段代码块齐全；机制版本=机制包 `package.json` version `0.64.0`、OS/宿主/pi 自动字段正确；无 `$HOME` 命中；gh spy 0 次、`git status` 前后一致；`--case 94` PASS=782。
- **AC2**：PASS —— 配置覆盖 `acme/widgets` 生效且默认源仓 0 命中；未配置默认 `Nathan3303/nao-fleet`；空值/多斜杠/空格/非法字符/未知键均 rc=1 点名 `config.yaml:3:` + 期望格式（check 同）；有任务/未知任务/多余参数/非法任务号 rc 与文案符合参考页；受限 PATH 无 pi/git/node 降级 rc=0；`workbench -h` 20 行含新用法；`--case 78` PASS=50、`--case 96` PASS=270。
- **AC3**：PASS —— pm-operations（机制反馈外循环 + 未确认红线）、mechanism-evolution（工具步骤 + 源仓 triage + 禁止自动改自身）、mechanism.md（顶部工具提示，六节不变）、reference/workbench（用法/示例/退出码/只读/未知任务口径/反引号说明）、fleet-config 与 INSTALL（字段/格式/默认/非法 fail loud/check 同错）、05-task-runtime（`$NAO_SKILLS` 路径）、README 与 config 示例、workbench `-h` 与实测输出逐字一致；user-view-check rc=0（39 文件）；文档站 build/check:links rc=0（124 文件/319 属性）。
- **AC4**：PASS —— check rc=0（roles=7 files=135）、check:agents rc=0、case 94/78/96/95/62/06 全 rc=0（06 NOTE=2 白名单）、functions.txt 378 三向守恒、docs build/check:links rc=0、user-view-check rc=0；变异独立 3 组 + 用例内 3 组均必红；既有 draft/acceptance/stale/release 抽检不回归；全量按派单归发版前未跑。
- **AC5**：PASS —— 既有 draft/acceptance/stale/release 输出与 rc 抽检不回归，改动仅新增 feedback 子命令与配置项（16 文件 +402/-25）；PR #573 正文含「文档同步」节与 `Closes #572`；归档行按派单待 PM 合前提交（当前未提交）。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按派单与 AGENTS.md 约定归发版前，本轮勿跑/勿并行，未跑。
- 真实 `gh issue create/list` 在线提交与源仓 triage 实务：本任务为只读草稿，硬性禁止调用 gh 写/联网；已用 PATH spy 断言零调用，在线动作归 PM 用户确认后人工/外循环。
- 真实 `pi --version` 环境值：以假 `pi` 验证透传、受限 PATH 验证缺失占位；真实 pi 版本输出不影响草稿结构。
- 视觉/UI 呈现：不适用（纯 CLI 与文档文案变更，无界面）。
- 归档行：按派单由 PM 验收通过后、合并前随本分支提交，非本验收阻断。

## 结论（放行 / 不放行）

放行。AC1–AC5 全部 PASS；8 道门禁全 rc=0 且精确数字与 PR 一致；独立夹具与 3 组变异均验证断言承重；文档/协议/模板与实现逐字一致。已知残留：全量测试归发版前，归档行待 PM 合前提交。检查清单未过项：无。
