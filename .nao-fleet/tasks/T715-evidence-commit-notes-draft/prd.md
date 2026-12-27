# PRD · 验收证据绑定 commit + workbench draft release-notes

- 任务：**T715**（Issue [#546](https://github.com/Nathan3303/nao-fleet/issues/546)）· 分支 `feat/546-t715` · 类型：feat
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户「我同意」= 推荐 A + B；借鉴 supervisor-mesh 证据绑定 + PM 发布说明草稿减负）

## TL;DR

- **做什么**：
  - **A 验收证据绑定 commit**：`workbench acceptance <任务号>` 从 `qa-verify.md` 解析「被测/提交」记录的提交 hash，与当前分支 HEAD 比对，并在输出与 `--json` 中给「证据提交」状态：
    - ✅ 一致（证据提交 = 当前 HEAD）；
    - ⚠️ 证据过期（仅文档/台账变更：`evidence_sha..HEAD` 变更文件全部为 `.nao-fleet/` 或 `docs/` 或 `*.md` 等非代码路径，给出文件数）；
    - ⚠️ 证据过期（代码等变更：存在脚本/源码/测试/构建/包配置变更，需 QA 复验，给出文件数/示例路径）；
    - 未记录（`qa-verify.md` 未写提交 hash ⇒ 人工核）；未核（非 git 仓/无法解析 ⇒ 如实标，不报错）；无 `qa-verify.md` 保持既有「无记录」口径。
    - 只读、不改既有 rc；`--json` 增对应字段（schema 兼容：可加字段不破坏现有键，参考页 schema 表同步）。
  - **B `workbench draft release-notes <任务号> <版本号>`**：只读 stdout 草稿（绝不写文件/不 publish/不调 gh）：以「上一 tag..HEAD」的提交主题 + 对应任务号生成发版说明草稿骨架（标题 `# v<版本>`、头部 版本/发布日/状态「待核验」/npm 待核验后回填、`## 本次更新`（按提交主题去重列出，草稿提示请 PM 改写成用户语言）、`## ⚠️ 请留意` 占位、`## 升级说明`、`## 技术细节（可略过）`（任务清单/提交范围））；无上一 tag 时降级（说明未找到上一 tag，取最近 N 条或提示）；版本号/任务号不合法给用法错误（rc=2 或既有 draft 用法错 rc，与 draft 其它子命令一致）；参数与 `draft issue|kickoff|dispatch` 一致补进 `-h`、参考页、README 互链；含用户正文不出现内部文件名的草稿提醒（生成内容中的任务号放在技术细节）。
- **给谁**：PM 验收（证据是否过期一眼可见）；PM 写发版说明（草稿减负）。
- **成功标准**：T714 式场景（全量跑在旧 commit，之后仅改 notes/台账）被标「证据过期（仅文档/台账变更）」；改脚本后标「代码变更需复验」；一致时 ✅；draft release-notes 在本仓可产出 v0.62.0 草稿骨架且零写入（git status 前后不变）；既有 acceptance/draft/stale 输出与 rc 不回归；用例 94/95/62/06 + 参考页 + user-view-check 绿。
- **不做什么**：不改 `acceptance` 既有 rc/门禁判定/AC 事实口径；不自动批准/合并/发版；不写发版说明文件；不改 workflow 定义/角色卡；不改历史任务/讨论/发布说明；不增外部依赖。

## 五、业务规则

- A 的提交解析优先级：`qa-verify.md` 行中「被测…提交 `<hex7-40>`」模式；兼容独立 `HEAD=<hex>` 写法；取第一个 7–40 位十六进制 token 并校验 `git rev-parse`（解析失败 → 未核/未记录，不崩）。
- 过期分类：`git diff --name-only <evidence>..HEAD`（若 evidence 不可达/非祖先 → 标「不可比（需人工）」）；全部路径匹配 `.nao-fleet/*`、`docs/*`、`*.md` ⇒ 仅文档/台账；任一其它路径（`.agents/scripts/`、`bin/`、`tests/`、`package*.json`、`apps/` 源码等）⇒ 代码等变更需复验；零文件且 hash 不同（如 rebase 等）按不可比或说明实际。
- 输出位置：acceptance 文本在「workflow 契约」节（或 QA 门禁节后）追加一行「证据提交：…」；`--json` 增 `qa_evidence` 对象（至少 `sha` / `head` / `status` / `changed_files` / `note`，字段名以实现为准并写入参考页 schema 表；不破坏既有 schema:1 键，新增键在参考页列明）。
- B 的只读硬约束：全部 stdout；不调用写文件；发现错误 `release-notes` 子命令用法/参数错 rc 与既有 draft 用法错一致（参考现有 `workbench draft` 入口与帮助提示）；生成草稿不含「已核验」字样（状态待核验）。
- 新增函数同步 `.agents/scripts/fleet/functions.txt`；回归用例放 `tests/t4/cases/94-workbench.sh`（A/B 各夹具含失败演练/变异）；参考页 `/reference/workbench` 补 A 状态说明与 B 用法/示例；README 工作台提及补一句（如已有列表）。

## 七、AC

验证接缝候选：`tests/t4/run.sh --case 94` / `95` / `62` / `06` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given `qa-verify.md` 记录提交 = 当前 HEAD，When `acceptance`，Then 输出/JSON 标「证据提交：✅ 一致」；Given 记录提交为旧 commit 且之后仅改 `.nao-fleet/`/docs/`*.md`，Then 标「⚠️ 证据过期（仅文档/台账变更 ×N 文件）」；Given 之后改了脚本/测试等，Then 标「⚠️ 证据过期（代码等变更 ×N 文件，需 QA 复验）」；Given 未记录 hash / 非 git / 无 qa-verify，Then 分别「未记录（人工）」「未核」「保持无记录」且 rc 不回归；`--case 94` PASS。

### 异常

- **AC2**：Given `workbench draft release-notes <任务号> <X.Y.Z>`，When 在含上一 tag 的仓运行，Then 只读 stdout 输出草稿骨架（标题 `# v<X.Y.Z>`、状态待核验、本次更新/请留意/升级说明/技术细节，含自上一 tag..HEAD 的提交主题/任务号）；当上下文中只出现用户可见语言在「本次更新」草稿提示由 PM 改写；无上一 tag 时给出降级说明不崩；参数缺失/版本非法给用法错误（rc 既有 draft 用法错一致）；运行前后 `git status --porcelain` 不变；`--case 94` PASS（PASS/SKIP/DEGRADE/NOTE 精确数字）。

### 边界

- **AC3**：Given 文档，When 查看 `/reference/workbench`、`-h`、README，Then 有 A 状态标记说明 + `--json` 新字段说明 + B 用法与示例；用户视角 `$NAO_SKILLS`；user-view-check rc=0；文档站 build/check:links rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；含失败演练/变异（如去掉过期判定 ⇒ 旧提交夹具仍误标一致；draft 写文件 ⇒ 只读断言红）；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有 `acceptance`/`draft`/`stale` 行为与 rc 口径不回归；functions.txt 守恒；PR 正文含「文档同步」节与 `Closes #546`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 攒批后再发版。
- **回滚**：revert 本 PR（无数据迁移；仅只读输出增强）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；细节（JSON 字段名/输出措辞）由 RD 按实现对齐后在 PR 说明，参考页逐字对齐。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 workbench 只读约定。
