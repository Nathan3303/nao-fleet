# PRD · 准备 v0.59.0 发布（含 0.58.0 跳过说明）

- 任务：**T702**（Issue [#518](https://github.com/Nathan3303/nao-fleet/issues/518)）· 分支 `feat/518-release-v0.59.0` · 类型：chore / 发布
- 状态：已定稿 · 更新：2026-12-25 · Owner：PM
- 来源：对话结论（2026-12-25 用户「要不直接发 59 吧，58 不发了」）

## TL;DR

- **做什么**：把版本从 0.58.0 升到 0.59.0（MINOR），发版说明覆盖 v0.57.0 之后全部改动（T698/T699 workbench + release 助手、T701 collaborations.yaml），注明 0.58.0 跳过；v0.58.0 notes 状态改「未发布」；跑发布前全量门禁，合并后打 tag v0.59.0、建 Release，用户 `npm publish` 后核验 npm。
- **给谁**：升级 NaoFleet 的用户与维护者。
- **成功标准**：`package.json`/`package-lock.json` = 0.59.0；全量门禁 rc=0 且 SKIP=0/DEGRADE=0；tag 指向 main 合并提交；npm latest=0.59.0 且 integrity 与本地 tarball 一致后 notes 状态改「已核验」。
- **不做什么**：不替用户执行 `npm publish`；不改功能代码；不删 v0.58.0 tag/Release（保留标未发布）。

## 一、问题证据

- v0.58.0 已决定不发布（用户 `npm publish` 在干净 worktree 因缺 tsc 失败后决定跳过）；npm latest 仍 0.57.0；main 在 v0.58.0 tag（`ea6ee3b`）之后合入 T701（`3e4fcc1`），`package.json` 仍 0.58.0，需发 v0.59.0（一次带完 0.58.0 + T701 的变化，MINOR）。
- 上次发布踩坑记录：干净 worktree `npm publish` 触发 `prepack` → `test:agents` → `tsc`（需 `node_modules`）；本次发布说明里写明「发布前在干净 worktree 先 `npm ci`，或使用 `--ignore-scripts`（门禁已由 QA 跑过）」。

## 二、目标指标

- 版本：0.58.0 → 0.59.0（MINOR）。
- 发布后核验：`npm view nao-fleet dist-tags.latest` = 0.59.0 且 `dist.integrity` 与本地 `npm pack` tarball 逐字节一致。
- 文档同步：README / 文档站与 v0.59.0 行为一致（workbench / release / collaborations）；notes 落任务目录；v0.58.0 notes 标未发布。

## 三、范围 / 非范围

- **范围内**：`package.json` 与 `package-lock.json` 版本 → 0.59.0；`release-notes-v0.59.0.md`（待核验 → 核验后回填）；把 `.nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md` 状态改为「未发布」+ 跳过说明；发布前全量门禁；tag/Release；归档行随本 PR（T692 新规）。
- **非范围**：`npm publish`（用户执行）；功能代码改动；删 v0.58.0 tag/Release（保留不跟踪，用户已定）。
- **非范围**：处理 v0.55.0（保留不跟踪）。

## 四、用户场景

- **用户升级**：按 notes 执行 `pi install --local npm:nao-fleet@0.59.0` + `pi update --extensions`。
- **维护者核验**：PM 在用户 publish 后跑 `workbench release verify 0.59.0`（在 tag 对应代码状态）并回填 notes。
- **状态行**：先「待核验」，核验后回填实测值。

## 五、业务规则

- 版本号：MINOR（workbench 命令族 + release 配置键 + collaborations.yaml 迁移，无破坏性变更）。
- notes 落 `.nao-fleet/tasks/T702-release-v0.59.0/release-notes-v0.59.0.md`，Release 标题裸 `v0.59.0`，正文同源（`--notes-file`）。
- 发布前：全量 `npm run test:t4:full` rc=0 且 SKIP=0/DEGRADE=0（QA 执行，约 14 分钟）；PR 已合并；tag 指向 main 合并提交。
- npm 核验前禁止写「已核验」；唯一判据 = latest + integrity 与本地 tarball 逐字节一致。
- 已 push tag 不删；v0.58.0 notes 标「未发布」而 tag/Release 保留。

## 六、NFRs

- **可回滚**：发布前 revert 单条；已 push tag 不删。
- **零伪造**：核验数字来自真实 `npm view` 输出。
- **兼容**：无破坏性变更；npm 0.57.0 → 0.59.0（0.58.0 跳过，notes 写明）。
- **文档同步**：PR 必含「文档同步」一节。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA 执行，SKIP=0/DEGRADE=0）+ `check` + `check:agents` + 文档站 `build`/`check:links` + `user-view-check`（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看，Then `package.json`/`package-lock.json` = 0.59.0；含 `release-notes-v0.59.0.md`（状态「待核验」、无表格、正文无内部编号、覆盖 T698/T699/T701 用户可见变化、注明 0.58.0 跳过）；`release-notes-v0.58.0.md` 状态改为「未发布」并注明跳过；PR 正文含「文档同步」与 `Closes #518`。

### 异常

- **AC2**：Given 发布后核验，When latest ≠ 0.59.0 或 integrity 不一致，Then 不得写「已核验」，记录实际值并报用户。

### 边界

- **AC3**：Given 发布前检查，When 看 tag 与 main，Then `v0.59.0` 指向 main 合并提交；工作区干净；门禁全绿。

### 负向闭环

- **AC4**：Given 全量门禁结果，When SKIP≠0 或 DEGRADE≠0 或失败，Then 发布中止、修复重跑。

### 设计一致性

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.59.0`；归档行随本任务分支提交；Issue 由 PR 正文 `Closes #518` 自动关闭。

## 八、上线闭环

- **发布节奏**：MINOR（0.59.0）。
- **回滚**：未 push 撤销；已 push tag 不删，下一个 PATCH 修正。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；版本号与 notes 文案 PM 定稿。
- **怎么改**：发布后事实按 BR5 走发布提交或下一任务 PR。
- **ADR**：不需要 —— 理由：常规 SemVer 发布。
