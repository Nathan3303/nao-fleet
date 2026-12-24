# PRD · 准备 v0.55.0 发布

- 任务：**T689**（Issue [#488](https://github.com/Nathan3303/nao-fleet/issues/488)）· 分支 `feat/488-release-v0.55.0` · 类型：chore / 发布
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」）

## TL;DR

- **做什么**：按 SemVer 把版本从 0.54.0 升到 0.55.0（MINOR），写 release notes、补用户可见文档同步、跑全量门禁、打 tag / 建 Release，发布后核验 npm。
- **给谁**：升级 NaoFleet 的用户与维护者。
- **成功标准**：`package.json` = 0.55.0；全量门禁 rc=0 且 SKIP=0/DEGRADE=0；tag 指向 main 合并提交；npm latest=0.55.0 且 integrity 与本地 tarball 一致后 notes 状态改「已核验」。
- **不做什么**：不替用户执行 `npm publish`；不发破坏性 MAJOR；不删已 push 的 tag。

## 一、问题证据

- `v0.54.0`（tag 在 5a23b54）之后 main 已合入 8 个提交（T683–T688 + 台账清账），`package.json` 仍为 0.54.0、npm latest 仍 0.54.0，需要按节奏发 MINOR（新增 `usage` 命令）。
- 用户可见文档缺少 `usage` 命令说明（README 命令示例与文档站均未提），需在发布 PR 的「文档同步」中补齐。

## 二、目标指标

- 版本：0.54.0 → 0.55.0（MINOR，新增 `usage` 命令）。
- 发布后核验：`npm view nao-fleet dist-tags.latest` = 0.55.0 且 `dist.integrity` 与本地 `npm pack` tarball 逐字节一致。
- 文档同步：README 与文档站各补 1 处 `usage` 用法；release notes 落归属任务目录。

## 三、范围 / 非范围

- **范围内**：`package.json` 版本号、`release-notes-v0.55.0.md`（待核验 → 核验后回填）、README/文档站 `usage` 说明、发布门禁跑全量、tag/Release、台账归档。
- **非范围**：`npm publish` —— 理由：恒由用户在本地执行（skill 不代跑）。
- **非范围**：重写 v0.54.0 以前的旧文档 —— 理由：历史冻结。
- **非范围**：修改功能代码 —— 理由：本任务是发布准备，不含新功能。

## 四、用户场景

- **用户升级**：按 release notes 的升级命令执行 `pi install --local npm:nao-fleet@0.55.0` + `pi update --extensions`。
- **维护者核验**：PM 在用户 publish 后跑 `npm view`，比对 integrity 与 `npm pack` 字节。
- **页面状态**：release notes 状态行先「待核验」，核验后回填实测值。

## 五、业务规则

- 版本号：MINOR（新增包级命令与文档能力，无破坏性变更）。
- release notes 落 `.nao-fleet/tasks/T689-release-v0.55.0/release-notes-v0.55.0.md`，Release 标题裸 `v0.55.0`，正文 = 同文件（`--notes-file`）。
- Release 前：PR 已合并、tag 指向 main 合并提交、工作区干净、全量门禁 rc=0 且 SKIP=0/DEGRADE=0。
- npm 核验前状态行禁止写「已核验」；核验用唯一判据（latest + integrity 逐字节一致）。
- 已 push 的 tag 不删；异常发下一个 PATCH。

## 六、NFRs

- **可回滚**：发布前 revert 单条；已 push 的 tag 不删。
- **零伪造**：核验数字必须来自真实 `npm view` 输出；未核验写「待核验」。
- **兼容**：无破坏性变更；升级命令向后兼容。
- **文档同步**：PR 必含「文档同步」一节，列 README / 文档站改动路径。

## 七、AC

验证接缝候选：`npm run test:t4:full`（QA 执行，SKIP=0/DEGRADE=0）+ `npm run check:agents` + `bash .agents/scripts/nao-fleet.sh check` + 文档站 `build`/`check:links`（待 QA 确认）。

### 主路径

- **AC1**：Given 发布 PR，When 查看，Then `package.json` 版本 = 0.55.0，含 `release-notes-v0.55.0.md`（状态「待核验」、无表格、用户可读）与文档同步改动（README + 文档站各 1 处 `usage` 说明）；PR 正文含「文档同步」一节。

### 异常

- **AC2**：Given 发布后核验阶段，When `npm view` 的 latest 不是 0.55.0 或 integrity 与本地 tarball 不一致，Then 不得把 notes 状态改成「已核验」，记录实际值并报用户（走下一个 PATCH 修正，不删 tag）。

### 边界

- **AC3**：Given 发布前检查，When 看 tag 与 main，Then `v0.55.0` 指向 main 合并提交；`git status --porcelain` 空；`npm pack` 前门禁已全绿。

### 负向闭环

- **AC4**：Given 全量门禁结果，When 输出含 SKIP≠0 或 DEGRADE≠0 或失败项，Then 发布中止，修复后重跑；不得把不干净结果写成发布成功。

### 设计一致性

- **AC5**：Given release notes 与 GitHub Release，When 对比，Then 同源一致（同一文件 `--notes-file`）；标题为裸 `v0.55.0`；`docs/README.md` 无需加行（新布局只登记 task-idx）；归档行与台账一致。

## 八、上线闭环

- **发布节奏**：MINOR（0.55.0）。
- **回滚**：未 push → 撤销提交；已 push tag → 不删，下一个 PATCH 修正。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；发布完成后归档。

## 九、变更治理

- **谁定**：PM；版本号与 notes 文案 PM 定稿。
- **怎么改**：发布后事实（npm 核验、Release）随发布提交或下一个任务 PR 带回，不单独直落 main。
- **ADR**：不需要 —— 理由：常规 SemVer 发布。
