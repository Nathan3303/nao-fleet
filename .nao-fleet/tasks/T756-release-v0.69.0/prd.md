# PRD · 准备并发布 v0.69.0（视觉验收闭环 v1 + 文档站指南 + QA 卡 v23）

- 任务：**T756**（Issue [#629](https://github.com/Nathan3303/nao-fleet/issues/629)）· 分支 `feat/629-release-v0.69.0` · 类型：feat / 发布
- 状态：已定稿 · 更新：2027-01-01 · Owner：PM
- 来源：用户 2027-01-01「做完我回来发版」→「准备发版」；v0.68.0 之后 main 已含 T751–T755（HEAD `c13d440`）

## TL;DR

- **做什么**：① `.nao-fleet/product.md` 事实同步：已发布版本写 `0.68.0（v0.69.0 发布核验后回填；以发版说明与 npm 为准）`；现状能力补 T751（文档站审计优化）、T753–T755（视觉验收闭环 v1/文档站指南/QA 卡 v23）与 D8 记录；事实源讨论指针补 D8、文档站指针补 `/advanced/visual-acceptance`、发版说明指针换 T756 notes（保留历史）；变更记录追加 1 行（T751–T755 + 发布准备 v0.69.0）；保持 10 章/无表格/≤120 行。② 版本 0.68.0 → 0.69.0（仅 `package.json` + `package-lock.json` 三行，依赖不动；MINOR：新增视觉验收闭环 v1 规程/模板/文档页/QA 卡同步；无破坏性 API）。③ 发版说明 `release-notes-v0.69.0.md`（PM 已写，状态待核验；用户正文过 notes 核对；显式说明流程变化/无新 CLI/无浏览器降级/QA 卡 v23/后置项）。④ 发布前全量门禁（QA，87 例，只跑一次不并行）；合并后 tag `v0.69.0` 指向 main 合并提交、Release 同源；用户 `npm publish` 后 `workbench release verify 0.69.0` 核验并回填（notes 已核验 + product.md 已发布版本 → 0.69.0 + 变更记录回填行）；完成后 close 任务会话。
- **给谁**：升级 NaoFleet 的下游用户与维护者。
- **成功标准**：product.md 事实/版本一致且约束通过；版本三行=0.69.0；全量 87 例 PASS · FAIL=0 · SKIP=0 · DEGRADE=0；notes 过 release prep notes 核对；tag/Release 同源；npm latest=0.69.0 且 integrity/tarball 字节一致后回填「已核验」。
- **不做什么**：不替用户 `npm publish`；不改功能代码/脚本/测试/角色卡/技能/模板；不改历史任务/讨论/旧发布说明；不删旧 tag/Release；不新增功能；不做视觉验收 v2 工具化/模型切换（后置）。

## 五、业务规则

- product.md 遵循 10 固定章/列表/无表格/≤120 行；本 PR 已发布版本写 `0.68.0（v0.69.0 发布核验后回填；以发版说明与 npm 为准）`，npm publish 核验后由发布后回填提交改 `0.69.0`（同提交改 notes 与 product.md 该行 + 变更记录追加回填事实）。
- 版本号只改 `package.json` + `package-lock.json` 三行；SemVer MINOR（0.68.0 → 0.69.0；新增视觉验收闭环 v1 机制/模板/文档指南/QA 卡同步，无破坏性 API、无新运行时命令/配置/依赖、默认模型不变）。
- notes 落 `.nao-fleet/tasks/T756-release-v0.69.0/release-notes-v0.69.0.md`（状态待核验）；用户正文必须通过 `workbench release prep T756` notes 用户正文核对 ✅ 无内部痕迹；内部细节放技术细节节；Release 标题裸 `v0.69.0`、正文 `--notes-file` 同源。
- 发布前全量 `npm run test:t4:full` rc=0 且 FAIL=0/SKIP=0/DEGRADE=0（QA 执行，87 例，只跑一次不并行）；tag 指向 main 合并提交；npm 核验前禁写「已核验」；已 push tag 不删。
- PR 正文含「文档同步」节与 `Closes #629`；归档行随本 PR（PM 合前提交，含空闲快照）。
- 发布后收尾：PM tag/Release 后通知用户本地 npm publish；核验回填并编辑 Release notes 同源；按用户要求 close 本次 rd-infra / QA 会话与残留终端。

## 七、AC

验证接缝：`npm run test:t4:full`（QA）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check + `workbench release prep T756`。

### 主路径

- **AC1**：Given 发布 PR，When 查看 `product.md`，Then 现状能力已含 T751（文档站模型推荐理由/旧路径修正/DDD/显式技能说明）与 T753–T755（视觉验收闭环 v1/文档站 `/advanced/visual-acceptance`/QA 卡 v23）、D8 记录指针与 `/advanced/visual-acceptance` 指针且与仓内真值一致；已发布版本写 0.68.0（v0.69.0 核验后回填）；事实源指针换 T756 notes 并保留历史；变更记录追加 1 行（确认人 用户确认 2027-01-01）；≤120 行/10 固定章/无表格；非目标段未改。

### 异常

- **AC2**：Given 版本与 notes，When 查看，Then `package.json` 与 `package-lock.json`（顶层 + `packages[""]`）= 0.69.0 且依赖未动；`nao-fleet --version`=0.69.0；notes 状态待核验、无表格、标题 v0.69.0；用户正文含流程变化/无新 CLI/无浏览器降级/QA 卡 v23/后置说明且无内部文件名/路径/任务号/内部术语；`workbench release prep T756` notes 用户正文核对 ✅ 无内部痕迹、版本一致；PR 正文含「文档同步」节与 `Closes #629`。
- **AC3**：Given 发布后核验，When latest≠0.69.0 或 integrity 不一致，Then 不得写「已核验」并记录实际值报用户；准备态：分支基于 main、工作区干净、tag 未提前创建。

### 边界

- **AC4**：Given 发布前全量门禁，When QA 执行，Then `test:t4:full` rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）+ `check`/`check:agents`/文档站 build·check:links/user-view-check 全 rc=0；files=145/functions=384 守恒；若 SKIP≠0/DEGRADE≠0/失败 ⇒ 发布中止修复重跑。

### 负向闭环

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.69.0`；tag 指向 main 合并提交；Issue 由 `Closes #629` 自动关闭；归档行由 PM 合前提交（含空闲快照）；发布完成后任务会话已 close。

### 设计一致性

- **AC6**：Given 交付，When 检查，Then product.md 事实与实现/文档一致（T751/T753–T755 描述无夸大；视觉验收新口径/降级/后置项准确；未发布不写已发布）；文档同步无缺口（文档站 `/advanced/visual-acceptance`、模型推荐、FAQ/术语/skills 与 QA 卡 v23 一致）。

## 八、上线闭环

- **发布节奏**：MINOR（0.68.0 → 0.69.0）。
- **回滚**：未 push 撤销；已 push tag 不删。
- **台账/索引**：task-idx 本批行 + 归档行随本 PR；product.md 已发布版本由发布后回填提交更新为 0.69.0；发布后 close 会话。

## 九、变更治理

- **谁定**：PM；product.md 事实同步随发布（用户已确认准备发版）；notes 文案 PM 定稿。
- **怎么改**：发布后事实按发布提交或下一任务 PR。
- **ADR**：不需要 —— 常规 SemVer 发布 + 产品基线事实同步。
