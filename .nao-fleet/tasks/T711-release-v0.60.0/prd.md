# PRD · 准备 v0.60.0 发布

- 任务：**T711**（Issue [#538](https://github.com/Nathan3303/nao-fleet/issues/538)）· 分支 `feat/538-release-v0.60.0` · 类型：chore / 发布
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：对话结论（2026-12-26 用户「继续把 b 的列表都完成吧，做完再发版」）

## TL;DR

- **做什么**：版本 0.59.0 → 0.60.0（MINOR）；notes 覆盖 v0.59.0 之后 10 个提交（T703、产品基线、T704–T710）；发布前全量门禁；合并后 tag/Release；用户 `npm publish` 后核验。
- **给谁**：升级 NaoFleet 的用户与维护者。
- **成功标准**：`package.json` + `package-lock.json` = 0.60.0；全量 85/85 PASS、SKIP=0、DEGRADE=0；tag 指向 main 合并提交；npm latest=0.60.0 且 integrity 与本地 tarball 一致后回填「已核验」。
- **不做什么**：不替用户 `npm publish`；不改功能代码；不删旧 tag/Release。

## 五、业务规则

- 版本号 MINOR（新增 workflow 类型/workbench 能力，无破坏性变更）；版本只改 `package.json` + `package-lock.json` 两处版本行（依赖不动）。
- notes 落 `.nao-fleet/tasks/T711-release-v0.60.0/release-notes-v0.60.0.md`（状态待核验，发布后回填）；Release 标题裸 `v0.60.0`，正文 `--notes-file` 同源。
- 发布前全量 `npm run test:t4:full` rc=0 且 SKIP=0/DEGRADE=0（QA 执行，约 14 分钟）；PR 已合并；tag 指向 main 合并提交。
- npm 核验前禁止写「已核验」；唯一判据 = latest + integrity 与本地 tarball 逐字节一致（发布会后 PM 用 `workbench release verify 0.60.0` 核验）。
- 已 push tag 不删。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看，Then `package.json`/`package-lock.json`=0.60.0、notes 状态「待核验」无表格用户可读覆盖本次更新、PR 正文有「文档同步」节与 `Closes #538`。

### 异常

- **AC2**：Given 发布后核验，When latest≠0.60.0 或 integrity 不一致，Then 不得写「已核验」，记录实际值并报用户。

### 边界

- **AC3**：Given 发布前检查，When 看 tag 与 main，Then `v0.60.0` 指向 main 合并提交；工作区干净；门禁全绿。

### 负向闭环

- **AC4**：Given 全量门禁，When SKIP≠0 或 DEGRADE≠0 或失败，Then 发布中止、修复重跑。

### 设计一致性

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.60.0`；归档行随本 PR；Issue 由 `Closes #538` 自动关闭。

## 八、上线闭环

- **发布节奏**：MINOR（0.60.0）。
- **回滚**：未 push 撤销；已 push tag 不删。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；notes 文案 PM 定稿。
- **怎么改**：发布后事实按 BR5 走发布提交或下一任务 PR。
- **ADR**：不需要 —— 常规 SemVer 发布。
