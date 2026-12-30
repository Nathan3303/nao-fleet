# PRD · 更新产品基线并发布 v0.67.0（角色卡内核 / D5 落地 / 默认模型下发）

- 任务：**T743**（Issue [#603](https://github.com/Nathan3303/nao-fleet/issues/603)）· 分支 `feat/603-release-v0.67.0` · 类型：feat / 发布
- 状态：已定稿 · 更新：2026-12-30 · Owner：PM
- 来源：用户 2026-12-30 确认默认模型组合并「作为 NaoFleet 默认配置下发给下游仓（更新版本和文档站内容）」

## TL;DR

- **做什么**：① `.nao-fleet/product.md` 现状能力/事实源/变更记录同步（补 T736–T742：角色卡协作内核/栈解耦/反模式/瘦身；机制沉淀与复盘闭环；验证与评审证据；上下文预算/减法/读者负载/no-prose 只读审计；包内默认角色模型 qa=deepseek-v4.1-flash / rd-fe=glm-5.3-flash / uiux-designer=qwen3.8-flash 与文档站同步；已发布版本写 `0.66.0（v0.67.0 发布核验后回填；以发版说明与 npm 为准）`；事实源指针补 D5/D6 与 T743 notes（保留历史）；保持 10 章/列表/无表格/≤120 行）。② 版本 0.66.0 → 0.67.0（仅 `package.json` + `package-lock.json` 三行，依赖不动；MINOR：新增默认模型行为+协议内核升级）。③ 发版说明 `release-notes-v0.67.0.md`（PM 已写，状态待核验；用户正文过 notes 核对 ✅ 无内部痕迹；显式提醒默认模型变更与覆盖方式）。④ 发布前全量门禁（QA，87 例，约 15–30 分钟）；合并后 tag `v0.67.0` 指向 main 合并提交、Release 同源；用户 `npm publish` 后 `workbench release verify 0.67.0` 核验并回填（notes 已核验 + product.md 已发布版本 → 0.67.0 + 变更记录回填行）。
- **给谁**：升级 NaoFleet 的下游用户与维护者。
- **成功标准**：product.md 事实/版本一致且约束通过；版本 3 行=0.67.0；全量 87 例 PASS、SKIP=0、DEGRADE=0；notes 过 release prep notes 核对；tag/Release 同源；npm latest=0.67.0 且 integrity 与本地 tarball 一致后回填「已核验」。
- **不做什么**：不替用户 `npm publish`；不改功能代码/脚本/测试；不改 workflow 定义/角色卡；不改历史任务/讨论/发布说明；不删旧 tag/Release；不做 no-prose 全仓清理。

## 五、业务规则

- product.md 遵循 product-brief 约束（10 章、列表、无表格、≤120 行）；本 PR 已发布版本写 `0.66.0（v0.67.0 发布核验后回填；以发版说明与 npm 为准）`，npm publish 核验后由发布后回填提交改 `0.67.0`（同提交改 notes 与 product.md 该行 + 变更记录追加回填事实）。
- 版本号只改 `package.json` + `package-lock.json` 三行；SemVer MINOR（新增包内默认角色模型 + 角色卡内核/协议能力；无破坏性 API；默认模型行为变更在 notes 高亮提醒）。
- notes 落 `.nao-fleet/tasks/T743-release-v0.67.0/release-notes-v0.67.0.md`（状态待核验）；用户正文必须通过 `workbench release prep T743` notes 用户正文核对 ✅ 无内部痕迹（避免内部文件名/路径/任务号/内部术语）；内部细节放技术细节节；Release 标题裸 `v0.67.0`、正文 `--notes-file` 同源。
- 发布前全量 `npm run test:t4:full` rc=0 且 SKIP=0/DEGRADE=0（QA 执行，87 例，只跑一次不并行）；tag 指向 main 合并提交；npm 核验前禁写「已核验」；已 push tag 不删。
- PR 正文含「文档同步」节与 `Closes #603`；归档行随本 PR（PM 合前提交，含空闲快照）。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看 `product.md`，Then 现状能力补 T736–T742（角色卡协作内核/栈解耦/反模式；机制沉淀与复盘；验证与评审证据；上下文预算/减法/no-prose 只读审计；包内默认角色模型 3 个 + 其余继承 pi 默认/覆盖方式）；已发布版本写 0.66.0（待 v0.67.0 核验回填）；事实源指针补 D5/D6 与 v0.67.0 notes 并保留历史；变更记录追加 1 行（确认人 用户确认 2026-12-30）；≤120 行 / 10 固定章 / 无表格；非目标段未改。

### 异常

- **AC2**：Given 版本与 notes，When 查看，Then `package.json` 与 `package-lock.json`（顶层 + `packages[""]`）= 0.67.0 且依赖未动；notes 状态待核验、无表格、标题 v0.67.0；用户正文含默认模型变更提醒与覆盖方式、无内部文件名/路径/任务号/内部术语；`workbench release prep T743` notes 用户正文核对 ✅ 无内部痕迹；PR 正文含「文档同步」节与 `Closes #603`。
- **AC3**：Given 发布后核验，When latest≠0.67.0 或 integrity 不一致，Then 不得写「已核验」并记录实际值报用户；准备态：分支基于 main、工作区干净、tag 未提前创建。

### 边界

- **AC4**：Given 发布前全量门禁，When QA 执行，Then `test:t4:full` rc=0（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）+ `check`/`check:agents`/文档站 build·check:links/user-view-check 全 rc=0；若 SKIP≠0/DEGRADE≠0/失败 ⇒ 发布中止修复重跑。

### 负向闭环

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.67.0`；tag 指向 main 合并提交；Issue 由 `Closes #603` 自动关闭；归档行由 PM 合前提交（含空闲快照）。

### 设计一致性

- **AC6**：Given 交付，When 检查，Then product.md 事实与实现/文档一致（T736–T742 描述无夸大；默认模型与 roles.yaml 一致；未发布不写已发布）；文档同步无缺口。

## 八、上线闭环

- **发布节奏**：MINOR（0.66.0 → 0.67.0）。
- **回滚**：未 push 撤销；已 push tag 不删。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR；product.md 已发布版本由发布后回填提交更新为 0.67.0。

## 九、变更治理

- **谁定**：PM；product.md 事实同步随发布（用户已确认默认模型下发 + 更新版本/文档站）；notes 文案 PM 定稿。
- **怎么改**：发布后事实按 BR5 走发布提交或下一任务 PR。
- **ADR**：不需要 —— 常规 SemVer 发布 + 产品基线事实同步。
