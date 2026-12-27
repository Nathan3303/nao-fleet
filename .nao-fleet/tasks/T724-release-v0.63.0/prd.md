# PRD · 更新产品基线并发布 v0.63.0

- 任务：**T724**（Issue [#564](https://github.com/Nathan3303/nao-fleet/issues/564)）· 分支 `feat/564-release-v0.63.0` · 类型：feat / 发布
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户确认清单：T720–T723 做完后发版）

## TL;DR

- **做什么**：① `.nao-fleet/product.md` 事实同步（现状能力补 T718/T721/T722/T723 新能力：release prep notes 正文核对、draft acceptance-comment、canonical 门禁结果行 + `gates_evidence`、workflow 产物模板 + brief 模板指针、模型推荐页；机制沉淀规程已在 T720 主线；已发布版本写 `0.62.0（v0.63.0 发布核验后回填；以发版说明与 npm 为准）`；事实源指针更新（保留旧版历史指针）；变更记录追加 1 行（确认人 用户确认 2026-12-27）；保持 10 固定章 / 列表 / 无表格 / ≤120 行）。② 版本 0.62.0 → 0.63.0（仅 `package.json` + `package-lock.json` 三行版本，依赖不动）。③ 发版说明 `release-notes-v0.63.0.md`（PM 已写，状态待核验；用户正文无内部文件名/属性名/内部术语/内部任务号，须通过 T718 notes 正文核对 ✅ 无内部痕迹）。④ 发布前全量门禁（QA）；合并后 tag `v0.63.0` 指向 main 合并提交、Release 同源；用户 `npm publish` 后 `workbench release verify 0.63.0` 核验并回填（notes 状态已核验 + product.md 已发布版本 → 0.63.0 + 变更记录回填行）。
- **给谁**：升级 NaoFleet 的用户与维护者。
- **成功标准**：product.md 事实与实现/版本一致且约束通过；版本号 3 行 = 0.63.0；全量 85/85 PASS、SKIP=0、DEGRADE=0；notes 过 release prep notes 核对（✅ 无内部痕迹）；tag/Release 同源；npm latest=0.63.0 且 integrity 与本地 tarball 一致后回填「已核验」。
- **不做什么**：不替用户 `npm publish`；不改功能代码/脚本/测试；不改 workflow 定义/角色卡；不改历史任务/讨论/发布说明；不删旧 tag/Release；不顺带修 OBS-1（既有 quickstart/faq 旧表述，另行处理）。

## 五、业务规则

- product.md 遵循 product-brief 约束（10 章、列表、无表格、≤120 行）；本 PR 已发布版本写 `0.62.0（v0.63.0 发布核验后回填；以发版说明与 npm 为准）`，npm publish 核验后由发布后回填提交改 `0.63.0`（同提交改 notes 与 product.md 该行 + 变更记录追加回填事实）。
- 版本号只改 `package.json` + `package-lock.json` 三行；SemVer MINOR（新增能力，无破坏性变更；JSON 仅增字段 schema 仍 1）。
- notes 落 `.nao-fleet/tasks/T724-release-v0.63.0/release-notes-v0.63.0.md`（状态待核验）；用户正文必须通过 `workbench release prep T724` 的「notes 用户正文核对」✅ 无内部痕迹；内部细节在技术细节节；Release 标题裸 `v0.63.0`、正文 `--notes-file` 同源。
- 发布前全量 `npm run test:t4:full` rc=0 且 SKIP=0/DEGRADE=0（QA 执行，约 14–18 分钟，只跑一次不并行）；tag 指向 main 合并提交；npm 核验前禁写「已核验」；已 push tag 不删。
- PR 正文含「文档同步」节与 `Closes #564`；归档行随本 PR（PM 合前提交，含空闲快照）。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看 `product.md`，Then 现状能力补 T718/T721/T722/T723 能力、已发布版本写 0.62.0（待 v0.63.0 核验回填）、事实源指针含 v0.63.0 notes 并保留历史、变更记录追加 1 行；≤120 行 / 10 固定章 / 无表格。

### 异常

- **AC2**：Given 版本与 notes，When 查看，Then `package.json` 与 `package-lock.json`（顶层 + `packages[""]`）= 0.63.0 且依赖未动；notes 状态待核验、无表格、标题 v0.63.0；`workbench release prep T724` notes 用户正文核对 ✅ 无内部痕迹；PR 正文含「文档同步」节与 `Closes #564`。
- **AC3**：Given 发布后核验，When latest≠0.63.0 或 integrity 不一致，Then 不得写「已核验」并记录实际值报用户；准备态：分支基于 main、工作区干净、tag 未提前创建。

### 边界

- **AC4**：Given 发布前全量门禁，When QA 执行，Then `test:t4:full` rc=0（85 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）+ `check`/`check:agents`/文档站 build·check:links/user-view-check 全 rc=0；若 SKIP≠0/DEGRADE≠0/失败 ⇒ 发布中止修复重跑。

### 负向闭环

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.63.0`；tag 指向 main 合并提交；Issue 由 `Closes #564` 自动关闭；归档行由 PM 合前提交（含空闲快照）。

### 设计一致性

- **AC6**：Given 交付，When 检查，Then product.md 事实与实现/文档一致（T718/T721/T722/T723 描述无夸大；未发布不写已发布）；文档同步无缺口。

## 八、上线闭环

- **发布节奏**：MINOR（0.62.0 → 0.63.0）。
- **回滚**：未 push 撤销；已 push tag 不删。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR；product.md 已发布版本由发布后回填提交更新为 0.63.0。

## 九、变更治理

- **谁定**：PM；product.md 事实同步随发布（用户已确认清单与发版）；notes 文案 PM 定稿。
- **怎么改**：发布后事实按 BR5 走发布提交或下一任务 PR。
- **ADR**：不需要 —— 常规 SemVer 发布 + 产品基线事实同步。
