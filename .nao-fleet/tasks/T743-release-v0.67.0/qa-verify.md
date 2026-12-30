# QA 独立验收报告 · T743（更新产品基线并发布 v0.67.0）

- 状态：已定稿 · 更新：2026-12-31 · Owner：qa
- 指针：`.nao-fleet/tasks/T743-release-v0.67.0/prd.md` §七 AC · `kickoff.md` · `release-notes-v0.67.0.md`（PM 定稿，未改）
- 被测：分支 `feat/603-release-v0.67.0` · 提交 `0f82087`（RD 交付；本报告另行提交）
- 派单范围：发布准备验收 v0.67.0（AC1–AC6）+ 发布前全量门禁（`test:t4:full` 只跑一次、不并行）；只读核对 + 独立执行测试；不改 product.md / notes / 功能代码 / 测试 / 历史任务；不 `npm publish`、不合并、不建 tag/Release。
- 派单作用域与变异：验收对象为分支产物（`0f82087` 3 文件 + 前置 T736–T742 交付）；全量运行不改仓库文件（仅本报告与 `defects.md` 入库）；变异面由既有用例自带（case 61 规则载体/变异、case 74 模型优先级与非法值 fail loud、case 06 静态契约与 files/functions 守恒、case 18 codegraph 四态与变异、case 24 全局 PROMPT 变异负控）；本轮另对 3 个失败用例做独立最小复现（`--case 18` / `--case 32`）与根因定位。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=1

> feat 必选 gate 为 `qa-verify.md` + `check`；AC4 另要求文档站 build/check:links、user-view-check 与全量 `test:t4:full`。全量 rc=1（84/87 PASS，FAIL=3）⇒ `regression-test=1`；`repro=na`（无 fix repro 要求）。

## 测试计划

- 测什么：
  - AC1 / AC6：`product.md` 结构约束（105 行 ≤120、10 固定章、无表格）、T736–T742 事实与实现一致（`roles.yaml` 默认、`role-kernel.md`、7 卡 version/updated、行数、no-prose 审计数字）、已发布版本仍 0.66.0、事实源指针 D5/D6 + T743 notes 且保留历史、变更记录追加 1 行、非目标段未改；diff 仅 product.md/package*/（3 文件）。
  - AC2：package/lock 三处 0.67.0 且依赖未动；`--version`=0.67.0；notes 状态待核验、无表格、标题 v0.67.0、用户正文含默认模型提醒与覆盖方式且无内部痕迹；`release prep T743`；PR 正文「文档同步」节 + `Closes #603`；文档同步实际内容无旧口径残留。
  - AC3 / AC5（准备态）：分支基于 main、工作区干净、未提前打 tag；notes/Release 同源与裸 `v0.67.0` 标题、归档行归口。
  - AC4：`check`、`check:agents`、文档站 build/check:links、user-view-check、`test:t4:full` 全量与精确数字；T742 默认模型解析抽核；files=139 / functions=384 守恒。
- 不测什么：发布后项（用户 `npm publish`、npm latest/integrity 核验、tag/Release 创建、Issue 自动关闭）——本轮为准备态，归用户/PM；视觉/UI 呈现——不适用（无 UI 呈现变更）；真实外部 provider 实机拉起——不属本仓门禁（只读核对默认与命令串）。
- 风险评估：最高风险为 T742 默认模型变更与既有全量用例的耦合；本轮全量暴露 3 例失败（用例 18/24/32），已阻止放行并落缺陷台账。

## 分层对齐

- 配置/事实层（product.md、roles.yaml、role-kernel、角色卡 frontmatter、notes）：静态核对 + `check` / `release prep` / diff。
- 命令层（版本号、CLI `--version`、模型解析与覆盖优先级）：`--version` 实跑 + case 74（替身后端完整命令串断言）。
- 集成/契约（文档站、用户视角校验、agent TS、函数/文件守恒、codegraph 状态）：docs build / check:links / user-view-check / check:agents / case 06 / case 18。
- 端到端（真 herdr + 真 pi 生命周期）：case 32（本轮 FAIL，见 DEF-T743-03）。
- 各态断言：成功态（check / build / version / case 74 包内默认与覆盖）；失败有输出（case 74 未知角色/白名单 fail loud；check 对默认模型越白名单 fail loud——见 DEF-T743-02）；超时态（case 32 真 pi 就绪门 5s 超时——暴露 DEF-T743-03）；本任务无网络/无凭据门禁用例之外的凭据态。

## 数据通道

- 静态验收：Git 文件内容/diff 直接读取；`product.md`/notes/roles.yaml 经文件通道读取，`release prep` 实时解析 package.json/lock、notes 正文、PR（`gh` 只读）。
- 模型解析链路：`.agents/roles.yaml` → 配置合并（CLI `--role-model` / `-m` > `config.yaml roles.models` > 包内默认 > pi 默认）→ `ensure` 启动参数；case 74 通过 `T4_HERDR_CALL_LOG` 检查后端收到的 `exec pi` 命令串（子进程实跑）；case 32 经真 herdr pane 启动真 pi（私有 `PI_CODING_AGENT_DIR`）验证。
- 全量运行经 `npm run test:t4:full`（并行池逐例独立 `T4_CACHE_DIR`/`TMPDIR`），输出落临时日志 `/tmp/t743-t4-full.log`，不写仓库工作区。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git log --oneline main..HEAD; git merge-base --is-ancestor main HEAD
git tag --list v0.67.0
git diff --stat 0f82087^ 0f82087; git diff 0f82087^ 0f82087 -- package.json package-lock.json .nao-fleet/product.md
wc -l .nao-fleet/tasks/T743-release-v0.67.0/release-notes-v0.67.0.md .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md; grep -n '^|' .nao-fleet/product.md .nao-fleet/tasks/T743-release-v0.67.0/release-notes-v0.67.0.md
awk '/^## 技术细节/{exit} {print}' .nao-fleet/tasks/T743-release-v0.67.0/release-notes-v0.67.0.md
node bin/nao-skill.js --version
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash .agents/scripts/nao-fleet.sh workbench release prep T743
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
npm run test:t4:full > /tmp/t743-t4-full.log 2>&1   # 只跑一次；起跑前 pgrep 确认无并发 full
bash tests/t4/run.sh --case 18 > /tmp/t743-case18.log 2>&1
bash tests/t4/run.sh --case 32 > /tmp/t743-case32.log 2>&1
T4_KEEP_CACHE=1 bash tests/t4/run.sh --case 32 > /tmp/t743-case32-keep.log 2>&1
git show --stat 0f82087; gh pr view 604 --json title,body,baseRefName,headRefName,state,isDraft,commits
grep -rn "role-kernel.md" .agents/prompts/*.md; wc -l .agents/prompts/*.md
find .agents -type f | wc -l; find .agents -type f -printf '%s\n' | awk '{s+=$1} END {print s}'
grep -rn -E "不自带|不硬编码默认|不内置|默认模型.*不" README.md docs/INSTALL.md apps/document/content
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=139`（附 2 行信息：codegraph 齐备、生效后端 app）；`find .agents -type f | wc -l` = 139。
- `npm run check:agents`：rc=0（tsc 无错误）。
- `npm run test:t4:full`：**rc=1** · 总例数 87 · **PASS=84 · FAIL=3 · SKIP=0 · DEGRADE=0 · NOTE=17**（白名单命中 17 条：`06:static-contract`×2、`09/15/19/20/30/31/32/33/34/38/40:backend-gate` 等，明细见日志汇总）。
  - **FAIL 用例**：18（2 断言失败：I2 `warn=1` 未命中、check rc=1）、24（1 断言失败：AC2① 命令串 diff，实际多 `--model qwen3.8-flash`）、32（19 断言失败：真 herdr 场 `rd-fe`/`qa` 就绪门超时连带）；失败断言共 22。
  - 关键 PASS：case 06 PASS（401 断言；含 `T567-A: 清单行数 == 384`、`files=139` 守恒；NOTE=2 白名单）；case 74 PASS（39 断言：qa→`deepseek-v4.1-flash`、rd-fe→`glm-5.3-flash`、uiux-designer→`qwen3.8-flash`、pm/arch-designer/rd-be/rd-infra 不传 `--model`，config 覆盖与 CLI 优先级均 PASS）。
- 文档站 `build`：rc=0（`build complete in 7.00s`）；`check:links`：rc=0（`扫描 127 个文件（html 41）· 校验 327 个属性 · 外链 0 处`）。
- `user-view-check`：rc=0（扫描 40 个文件，未发现裸写机制路径）。
- `workbench release prep T743`：rc=0 —— notes 存在且状态待核验/无表格/标题 `v0.67.0`；版本一致 `package.json=0.67.0 · package-lock.json=0.67.0`；PR #604 含「文档同步」与 Closes #603；**notes 用户正文核对：✅ 无内部痕迹**；归档缺行/工作区干净（归档待 PM 合前、qa-verify 本轮补）。
- `nao-fleet --version`：`0.67.0`（rc=0）。
- 版本 diff：`0f82087` 仅 3 文件（product.md 9+++---、package-lock.json 4（顶层 + `packages[""]` 两处版本行）、package.json 2（版本行））；依赖段零改动。
- product.md：105 行（≤120）、10 个 `##` 固定章、0 表格行；非目标段未在 diff；已发布版本仍 `0.66.0（v0.67.0 发布核验后回填；以发版说明与 npm 为准）`；事实源含 D5/D6 + T743 notes 并保留 T735–T711 历史；变更记录 +1 行（确认人 用户确认 2026-12-30）。
- 真值核对：7 卡 version/updated = pm57 / arch19 / qa22 / rd-fe20 / rd-be19 / uiux11 / rd-infra13，均 `2026-12-30`；行数 pm142/arch97/uiux80/rd-fe93/rd-be87/qa86/rd-infra71 与 product.md 一致；7 卡均含 `@.agents/common/role-kernel.md` 常驻指针；`roles.yaml` 默认与 product.md/文档一致且其余 4 角色无 `model`。
- 分支/标签/工作区：`main`（18af708）为 HEAD 祖先（准备态基于 main）；QA 动手前 `git status --porcelain` 空；`git tag --list v0.67.0` 空；PR #604 OPEN/Draft/head=`feat/603-release-v0.67.0`/base=`main`。
- 文档同步实查：`reference/model-recommendations.md`、`advanced/fleet-config.md`、`faq.md`、`README.md`、`docs/INSTALL.md`、`quickstart/fleet.md`、`quickstart/troubleshoot.md`、`advanced/08-maintenance.md`、`advanced/05-task-runtime.md` 均为「包内 3 角色默认 + 其余继承 pi 默认 + 覆盖/5 层优先级」新口径；全仓 grep 无「不自带/不硬编码默认/不内置」旧话。

## 缺陷（闭环）

- **DEF-T743-01**（Open · P1 · rd-infra）用例 24：`uiux-designer` 期望命令串未同步 T742 新增 `--model qwen3.8-flash`（1 断言 FAIL）。
- **DEF-T743-02**（Open · P1 · rd-infra）用例 18 I2：`NAO_MODEL_WHITELIST='a,,b'` 触发 `check` 对包内默认模型的既有白名单校验（rc=1），夹具/期望未同步（2 断言 FAIL）。
- **DEF-T743-03**（Open · P1 · rd-infra）用例 32：真 herdr+真 pi 私有 `PI_CODING_AGENT_DIR` 无 provider 凭据，T742 后 `rd-fe`/`qa` 默认带 `--model` 启动失败致就绪门超时（19 断言 FAIL）；独立复现 `pi -p --model glm-5.3-flash` → rc=1 `No matching provider is authenticated`。
- 明细与复现/关闭条件见 `.nao-fleet/tasks/T743-release-v0.67.0/defects.md`。三例均为 T742（18af708）默认模型落地后既有全量用例未适配，非 T743 三文件引入；T743 红线禁改测试，修复归口待 PM 指派后需重跑全量。
- 观察（非缺陷，不阻断）：product.md 引用的 no-prose 审计总字节 `1,389,288` 是 T741 审计快照值（审计报告原文一致），当前 `.agents/**` 实为 `1,389,649` 字节（T742 roles.yaml +7 行注释 +361 字节）；agent-facing `94 / 527,742` 与当前一致。建议下次基线更新时刷新或标快照日期。

## ③ 逐 AC 结论

- **AC1**：PASS —— product.md 105 行 / 10 章 / 无表格（`wc -l`、`grep '^## '`/`^|'`）；diff 仅补现状能力 T736–T742 两条 + 已发布版本 0.66.0 待回填 + 事实源 D5/D6 与 T743 notes（历史 T735–T711 保留）+ 变更记录 1 行（用户确认 2026-12-30）；非目标段未改；事实与 role-kernel/7 卡/roles.yaml/文档一致（见 ② 真值核对；审计字节快照差异列观察）。
- **AC2**：PASS —— package.json 1 行 + package-lock 顶层/`packages[""]` 2 行 = 0.67.0，依赖未动；`--version`=0.67.0；notes 状态待核验/无表格/标题 `# v0.67.0`、用户正文含默认模型行为变更提醒 + `roles.models`/`--role-model`/`-m` 覆盖方式，`release prep` notes 用户正文核对 ✅、版本一致；PR 正文含「文档同步」节与 `Closes #603`（`release prep` 复核）。
- **AC3**：PASS（准备态）—— 基于 main、工作区干净、`v0.67.0` tag 不存在；notes 仍「待核验」未提前写已核验。发布后 latest/integrity 核验分支待用户 publish 后执行（见 ④）。
- **AC4**：**FAIL** —— 全量 `npm run test:t4:full` rc=1：87 例中 PASS=84 / FAIL=3（18/24/32）/ SKIP=0 / DEGRADE=0 / NOTE=17（白名单）；`check` rc=0、`check:agents` rc=0、文档站 build/check:links rc=0、user-view-check rc=0、files=139 与 functions=384 守恒、case 74 默认模型解析 PASS。按 AC4「若 SKIP≠0/DEGRADE≠0/失败 ⇒ 发布中止修复重跑」，本轮不放行（`defects.md` DEF-T743-01/02/03）。
- **AC5**：PASS（准备态）—— notes 标题裸 `v0.67.0`、PR 正文 `Closes #603`；归档行按派单由 PM 合前提交（当前 task-idx 仍在、task-archive 缺行属预期）；tag 指向 main 合并提交 / Release 与 notes 同源 / Issue 自动关闭待合并且发布后核验。
- **AC6**：PASS —— product.md 的 T736–T742 描述与实现/文档一致（未夸大；role-kernel / 7 卡版本行数 / 默认模型与 roles.yaml / no-prose 审计 agent-facing 数字均核）；未发布不写已发布（仍 0.66.0）；文档同步无缺口（见 ② 文档同步实查 + build/check:links/user-view-check）；审计总字节快照差异列观察（非当前值主张）。

## ④ 未覆盖项与理由

- 发布后核验（npm latest/dist.integrity/tarball 字节、tag 指向 main 合并提交、Release 标题与正文同源、Issue 自动关闭）：本轮为发布准备态，未 publish/未建 tag/未合并，归用户与 PM 在发布后执行；AC3 异常分支（latest≠0.67.0 或 integrity 不一致时不得写已核验）届时适用。
- 归档行：未由 QA 提交，按派单/红线由 PM 合前提交（含空闲快照）。
- 全量修复后复跑：本轮全量只跑一次（rc=1 已留证 `/tmp/t743-t4-full.log`）；待 3 个缺陷修复后需重跑全量复验（AC4 要求）。
- 视觉/UI 呈现：不适用（本版无 UI 呈现变更，仅版本号/产品基线/文档同步）。
- 真实外部 provider 实机拉起：不属本仓门禁范围；默认模型命令串由 case 74 替身后端验证，真 pi 在无凭据私有环境的失败已落 DEF-T743-03。

## 结论（放行 / 不放行）

**不放行。** 依据：AC4 未过 —— 发布前全量 `npm run test:t4:full` rc=1（87 例：PASS=84 / FAIL=3 / SKIP=0 / DEGRADE=0 / NOTE=17 白名单），失败用例 18 / 24 / 32（共 22 条断言）；AC1 / AC2 / AC3（准备态）/ AC5（准备态）/ AC6 与其余门禁（check、check:agents、文档站 build/check:links、user-view-check）均 PASS。三例根因为 T742 默认角色模型落地后既有全量测试未适配（非 T743 三文件引入），已全量入库为 DEF-T743-01/02/03（Open · P1）；按 AC4 须中止发布、修复测试并重跑全量复验后再放行。已知残留：发布后核验与归档行归 PM/用户；product.md 审计字节快照差异为非阻塞观察。
