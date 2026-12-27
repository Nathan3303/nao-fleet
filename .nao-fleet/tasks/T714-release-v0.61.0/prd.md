# PRD · 更新产品基线并准备 v0.61.0 发布

- 任务：**T714**（Issue [#544](https://github.com/Nathan3303/nao-fleet/issues/544)）· 分支 `feat/544-release-v0.61.0` · 类型：feat / 发布
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户「1 + 2」= 更新 product.md 事实 + 发 v0.61.0）

## TL;DR

- **做什么**：① `.nao-fleet/product.md` 事实更新（现状能力补 T710–T713 新能力：`/reference/workbench` 参考页、stale 扫 open D 讨论与「发布说明待核验（tag 已存在）」、check 快照 warn-only 探针；已发布版本写 0.60.0 并标「v0.61.0 发布核验后回填」；事实源指针更新到 workbench 参考页与 v0.61.0 发版说明；变更记录追加 1 行；保持 ≤120 行 / 10 固定章节 / 无表格）；② 版本 0.60.0 → 0.61.0（仅 `package.json` + `package-lock.json` 两处版本行，依赖不动）；③ 发版说明 `release-notes-v0.61.0.md` 覆盖 v0.60.0 之后 T712/T713 用户可见变化（状态待核验）；④ 发布前全量门禁（QA）、合并、tag `v0.61.0` 指向 main 合并提交、Release 同源；用户 `npm publish` 后 `workbench release verify 0.61.0` 核验并回填（含 product.md 已发布版本 → 0.61.0）。
- **给谁**：升级 NaoFleet 的用户与维护者。
- **成功标准**：product.md 事实与实现/版本一致且格式约束通过；`package.json` + lockfile = 0.61.0；全量 85/85 PASS、SKIP=0、DEGRADE=0；tag/Release 同源；npm latest=0.61.0 且 integrity 与本地 tarball 一致后回填「已核验」。
- **不做什么**：不替用户 `npm publish`；不改功能代码/脚本；不改 workflow 定义/角色卡；不改历史任务/讨论/发布说明；不删旧 tag/Release。

## 五、业务规则

- product.md 更新遵循 nao-fleet-product-brief 约束：固定 10 章节、列表承载、无表格、≤120 行；本次仅事实更新，用户已确认（2026-12-27「1 + 2」）。
- product.md 的已发布版本：本 PR 写 `0.60.0（v0.61.0 发布核验后回填）`；npm publish 核验通过后由发布后回填提交改为 `0.61.0`（同提交改 notes 状态与 product.md 该行，并在变更记录追加回填事实）。
- 版本号只改 `package.json` + `package-lock.json` 两处版本行；SemVer MINOR（新增参考页与 stale/check 能力，无破坏性变更）。
- notes 落 `.nao-fleet/tasks/T714-release-v0.61.0/release-notes-v0.61.0.md`（状态「待核验」，用户正文不写内部任务号/文件名/属性名）；Release 标题裸 `v0.61.0`，正文 `--notes-file` 同源。
- 发布前全量 `npm run test:t4:full` rc=0 且 SKIP=0/DEGRADE=0（QA 执行，约 14 分钟）；tag 指向 main 合并提交；npm 核验前禁止写「已核验」；已 push tag 不删。
- PR 正文含「文档同步」节与 `Closes #544`；归档行随本 PR（PM 合前提交）。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看 `product.md`，Then 现状能力含 T710–T713（参考页 `/reference/workbench`、stale 扫 open D 讨论、stale 扫发布说明待核验（tag 已存在）、check 快照 warn-only、task-idx 顶部快照）、已发布版本写 `0.60.0（v0.61.0 发布核验后回填）`、事实源指针含 workbench 参考页与 T714 notes、变更记录追加 1 行（确认人 用户确认 2026-12-27）；≤120 行 / 10 固定章节 / 无表格。

### 异常

- **AC2**：Given 发布版本与 notes，When 查看，Then `package.json` 与 `package-lock.json`（顶层 + `packages[""]`）= `0.61.0` 且依赖未动；notes 状态「待核验」、无表格、用户正文无内部编号、覆盖 T712/T713 可见变化；PR 正文有「文档同步」节与 `Closes #544`。
- **AC3**：Given 发布后核验，When latest≠0.61.0 或 integrity 不一致，Then 不得写「已核验」并记录实际值报用户；准备态：分支基于 main、工作区干净、tag 未提前创建。

### 边界

- **AC4**：Given 发布前全量门禁，When QA 执行，Then `test:t4:full` rc=0（85 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）+ `check`/`check:agents`/文档站 build·check:links/user-view-check 全 rc=0；若 SKIP≠0/DEGRADE≠0/失败 ⇒ 发布中止修复重跑。

### 负向闭环

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.61.0`；tag 指向 main 合并提交；Issue 由 `Closes #544` 自动关闭；归档行由 PM 合前提交（含快照空闲态）。

### 设计一致性

- **AC6**：Given 交付，When 检查，Then product.md 事实与当前实现/文档站一致（`/reference/workbench` 存在并被 README/05-task-runtime 互链）；无事实夸大（未发布不写已发布）。

## 八、上线闭环

- **发布节奏**：MINOR（0.60.0 → 0.61.0）。
- **回滚**：未 push 撤销；已 push tag 不删。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR；product.md 已发布版本由发布后回填提交更新为 0.61.0。

## 九、变更治理

- **谁定**：PM；product.md 事实更新已获用户确认（2026-12-27「1 + 2」）；notes 文案 PM 定稿。
- **怎么改**：发布后事实按 BR5 走发布提交或下一任务 PR。
- **ADR**：不需要 —— 常规 SemVer 发布 + 产品基线事实同步。
