# PRD · 准备 v0.56.0 发布

- 任务：**T693**（Issue [#498](https://github.com/Nathan3303/nao-fleet/issues/498)）· 分支 `feat/498-release-v0.56.0` · 类型：chore / 发布
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户指令「发」）

## TL;DR

- **做什么**：把版本从 0.55.0 升到 0.56.0（MINOR），发版说明覆盖 v0.54.0 之后全部改动（T683–T688 + T690/T691/T692），跑发布前全量门禁，合并后打 tag v0.56.0、建 Release，用户 `npm publish` 后核验 npm。
- **给谁**：升级 NaoFleet 的用户与维护者。
- **成功标准**：`package.json` = 0.56.0；全量门禁 rc=0 且 SKIP=0/DEGRADE=0；tag 指向 main 合并提交；npm latest=0.56.0 且 integrity 与本地 tarball 一致后 notes 状态改「已核验」。
- **不做什么**：不替用户执行 `npm publish`；不改功能代码；不删已 push 的 tag。

## 一、问题证据

- v0.55.0 已按用户决定关闭未发布（tag/Release 保留，npm latest 仍 0.54.0）；main 已合入 T683–T688 + T690/T691/T692（`v0.54.0..main` 14 个提交），`package.json` 为 0.55.0。
- v0.56.0 需一次性覆盖 npm 0.54.0 之后的全部用户可见变化（含 v0.55.0 批次 + 产品交接 skill、usage 命令、文档技能页、用户视角校验）。
- 文档同步：README 与文档站已随 T689（usage 说明）与 T691（product-brief 条目、15 个技能计数）更新；发布 PR 正文按规矩列「文档同步」一节核对。

## 二、目标指标

- 版本：0.55.0 → 0.56.0（MINOR）。
- 发布后核验：`npm view nao-fleet dist-tags.latest` = 0.56.0 且 `dist.integrity` 与本地 `npm pack` tarball 逐字节一致。
- 文档同步：README / 文档站无缺口（列出已更新路径）；notes 落归属任务目录。

## 三、范围 / 非范围

- **范围内**：`package.json` 版本号、`release-notes-v0.56.0.md`（待核验 → 核验后回填）、发布前全量门禁、tag/Release、归档（按 T692 新规随本 PR 提交）。
- **非范围**：`npm publish` —— 理由：恒由用户执行。
- **非范围**：功能代码改动 —— 理由：发布准备不含新功能。
- **非范围**：重写 v0.55.0 的 notes/删除 v0.55.0 tag —— 理由：历史事实保留。

## 四、用户场景

- **用户升级**：按 notes 执行 `pi install --local npm:nao-fleet@0.56.0` + `pi update --extensions`。
- **维护者核验**：PM 在用户 publish 后跑 `npm view` 比对 integrity 与 `npm pack` 字节。
- **状态行**：先「待核验」，核验后回填实测值。

## 五、业务规则

- 版本号：MINOR（新增随包 skill 与命令，无破坏性变更）。
- notes 落 `.nao-fleet/tasks/T693-release-v0.56.0/release-notes-v0.56.0.md`，Release 标题裸 `v0.56.0`，正文同源（`--notes-file`）。
- 发布前：全量门禁 `npm run test:t4:full` rc=0 且 SKIP=0/DEGRADE=0（QA 执行）；PR 已合并；tag 指向 main 合并提交。
- npm 核验前禁止写「已核验」；核验唯一判据 = latest + integrity 与本地 tarball 逐字节一致。
- 已 push tag 不删。

## 六、NFRs

- **可回滚**：发布前 revert 单条；已 push tag 不删。
- **零伪造**：核验数字来自真实 `npm view` 输出。
- **兼容**：无破坏性变更；npm 0.54.0 → 0.56.0（跳过未发布的 0.55.0，notes 写明）。
- **文档同步**：PR 必含「文档同步」一节。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA 执行，SKIP=0/DEGRADE=0）+ `check` + `check:agents` + 文档站 `build`/`check:links` + `user-view-check`（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看，Then `package.json` = 0.56.0，含 `release-notes-v0.56.0.md`（状态「待核验」、无表格、正文无内部编号、覆盖 v0.54.0 之后用户可见变化、注明 0.55.0 跳过）与「文档同步」一节。

### 异常

- **AC2**：Given 发布后核验，When latest ≠ 0.56.0 或 integrity 不一致，Then 不得写「已核验」，记录实际值并报用户（走下一个 PATCH，不删 tag）。

### 边界

- **AC3**：Given 发布前检查，When 看 tag 与 main，Then `v0.56.0` 指向 main 合并提交；工作区干净；门禁全绿。

### 负向闭环

- **AC4**：Given 全量门禁结果，When SKIP≠0 或 DEGRADE≠0 或失败，Then 发布中止、修复重跑，不得写成发布成功。

### 设计一致性

- **AC5**：Given notes 与 Release，When 对比，Then 同源一致、标题裸 `v0.56.0`；归档行随本任务分支提交（T692 新规）；Issue 由 PR 正文 `Closes #498` 自动关闭。

## 八、上线闭环

- **发布节奏**：MINOR（0.56.0）。
- **回滚**：未 push 撤销；已 push tag 不删，下一个 PATCH 修正。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行 + 归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM；版本号与 notes 文案 PM 定稿。
- **怎么改**：发布后事实（npm 核验结果等）按 BR5 走发布提交或下一任务 PR，不单独直落 main。
- **ADR**：不需要 —— 理由：常规 SemVer 发布。
