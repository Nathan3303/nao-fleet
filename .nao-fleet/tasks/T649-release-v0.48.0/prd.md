# PRD · 准备 v0.48.0 发布（T649）

- 任务：T649（Issue [#426](https://github.com/Nathan3303/nao-fleet/issues/426)）· 分支 `feat/649-release-v0.48.0` · 类型：release
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：把 v0.47.0 之后合并的 T639–T648 打成 v0.48.0：版本号、发版说明、任务记录。
- **给谁**：下游用户、维护者。
- **成功标准**：版本号 0.48.0；发版说明覆盖整批；check/用例不回归；npm publish 由用户执行。
- **不做什么**：不自动 `npm publish`；不升级下游六仓（等发布核验后另行）；不搬历史 docs。

## 一、问题证据

- v0.47.0 已发布并核验（tag `v0.47.0` → `2d474bf`；npm `latest=0.47.0`；`dist.integrity = sha512-3AtcT/cnNIYS64w+wHI/uBeZBWXSPIPTjqLRbrhUwkzI0nC2DHvr+cAt9LDEAnYnncHxWOw0xGD+DLs84ZSIcQ==`，与本地 tarball 401,258 B 逐字节一致）。
- main 上 T639–T648 已合并但 package.json 仍是 0.47.0；无 v0.48.0 发版说明。

## 二、目标指标

- `package.json` / `package-lock.json` 版本 = 0.48.0。
- 发版说明：`.nao-fleet/tasks/T649-release-v0.48.0/release-notes-v0.48.0.md`，状态待核验。
- T649 进 `.nao-fleet/task-idx.md`；发版后归档。
- 下游六仓当前 pin：nao-guesthouse/nao-todo-server/nue-ui = 0.44.0；nao-todo = 0.45.0；nao-poker = 0.46.0；nao-omarchy-plugins 无 settings；部分仓有脏工作区，**本单不动**。

## 三、范围 / 非范围

- **范围内**：版本 bump、发版说明、任务文档、门禁复跑。
- **非范围**：npm publish（用户）；下游升级（发布后）；tag/Release（QA full + 用户发布节点）。
- **非范围**：新功能；修复。

## 四、用户场景

- 下游用户：升级后获得角色模型、协议 SKILL、支持矩阵、宿主层插件、配置、`.nao-fleet` 任务层、worktree。
- 维护者：按发版说明核对本次更新与不兼容。

## 五、业务规则

- 版本号只在该 release 任务改；发版说明唯一权威份在任务目录。
- 状态在 npm 核验前只能写「待核验」；不提前写已发布。
- 不兼容项必须显式写：配置路径迁移、任务目录迁移、插件命令归宿主。

## 六、NFRs

- 发版说明面向用户先行、内部细节下沉；正文不用表格。
- 不改运行时行为；只改版本与文档。
- 可回滚：revert 本 PR。

## 七、AC

### 主路径

- **AC1**：Given package.json，When 读取，Then version=0.48.0（lock 同步）。
- **AC2**：Given 发版说明，When 读，Then 覆盖 T639–T648 的用户可见变化、升级、不兼容、技术细节。
- **AC3**：Given `.nao-fleet/task-idx.md`，When 读，Then T649 活跃。

### 负向闭环

- **AC4**：Given 发版说明状态，When npm 未核验，Then 不写「已发布/已核验」。
- **AC5**：Given 历史 docs，When 本 PR，Then 不移动/不改写历史任务目录。

### 异常

- **AC6**：Given check，When 跑，Then rc=0 且计数不变（118/323）。
- **AC7**：Given case 06/79/80，When 跑，Then 不回归。

### 边界

- **AC8**：Given 下游六仓，When 本 PR，Then 不修改。
- **AC9**：Given `.nao-fleet/local/`，When git status，Then 不出现。

### 设计一致性

- **AC10**：Given `npm run test:agents`，When 跑，Then rc=0。
- **AC11**：Given 文档站/INSTALL，When 本 PR，Then 不引入新链接错误（本轮不改站点）。

## 八、上线闭环

- **发布节奏**：MINOR（0.47.0 → 0.48.0）。
- **发布步骤**：QA full → PR 合并 → tag v0.48.0 → GitHub Release → 用户 `npm publish` → 回填 integrity → 下游升级。
- **回滚**：revert 本 PR；不改变已发布 0.47.0。

## 九、变更治理

- **谁定**：PM 定版本/说明；RD 改版本；QA 跑 full。
- **怎么改**：发布后再改走新 PATCH；已 push tag 不删。
