# PRD · 观察清账与文档站收尾

- 任务：**T694**（Issue [#500](https://github.com/Nathan3303/nao-fleet/issues/500)）· 分支 `feat/500-observation-cleanup` · 类型：feat / 维护
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「处理所有已记观察和未启动的方向列表中的 6/7/8 三项」；无人值守托管）

## TL;DR

- **做什么**：清掉本轮 5 项观察 + 方向 8 文档站交叉链接收尾：① `08-maintenance.md` 重复段；② PR 模板头注释路径错 + 两份模板正文对齐；③ `package-lock.json` 版本滞后；④ `case27` 活 cache 正控并行 flaky；⑤ 文档站新页交叉链接补齐。
- **给谁**：维护者看文档不迷惑；测试并行跑不假红；文档站入口完整。
- **成功标准**：5 项各自修完、给出真实命令数字；门禁（check / check:agents / 文档站 build·check:links / user-view-check / case27 并行验证）rc=0。
- **不做什么**：不改产品行为；不改既有用例编号；不做 runner 重写。

## 一、问题证据

- `apps/document/content/advanced/08-maintenance.md`：第 23 行与第 27 行各有一个同名小节 `## 发版交给 PM / rd-infra 的 release skill`（内容重复）。
- `.github/pull_request_template.md` 头注释写规范源为 `.agents/templates/github/pull_request_template.md.example`（实际在 `.agents/templates/project/github/...`）；两份模板正文有 3 处既有差异（空行 / 「设计与决策」vs「PRD」行 / 门禁命令示例）。
- `package-lock.json` 第 3、9 行 `version` 仍为 0.53.0，`package.json` 已 0.56.0（T682/T693 先例未动 lockfile）。
- `tests/t4/cases/27-*.sh` 的「孤儿 sweep 夹具：活 cache 判据正控」用 `sleep 5 &` + 50×0.1s 扫 `/proc`，两份全量并行时在 CPU 竞争下会假红（T687/T690 QA 记录）。
- 文档站 `/skills` 仅 glossary 有 1 处入口（其他页未链）；新 skill `nao-fleet-product-brief` 在文档站/README 的入口需核对。

## 二、目标指标

- 5 项观察全部清零（逐项给 diff 或命令证据）；文档站交叉链接 ≥1 处新增（如首页/FAQ/05-task-runtime → /skills 或 product-brief 相关），`check:links` rc=0。
- case27 并行验证：两份 case27 同时跑（或并行全量）不再假红。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 0.5 人天 = 4。

## 三、范围 / 非范围

- **范围内**：`08-maintenance.md` 去重；两份 PR 模板（头注释 + 正文统一）；`package-lock.json` 版本号同步；`tests/t4/cases/27` 正控夹具加固（如重试轮询/更长窗口/更稳判据）；文档站交叉链接补齐。
- **非范围**：不改产品脚本行为 —— 理由：本任务清账。
- **非范围**：不做全量测试并发化/runner 重写 —— 理由：那是 T696（方向 7）。
- **非范围**：不改既有用例编号/不放宽断言 —— 理由：门禁保真。

## 四、用户场景

- **读者**：看「第 8 章 维护与质量」只读到一份发版说明；文档站从相关页能点到「随包技能一览」。
- **QA/RD**：并行跑测试不因 case27 假红；改 PR 模板时按头注释能找到真实规范源。
- **发布者**：`package-lock.json` 版本与 `package.json` 一致。

## 五、业务规则

- 08-maintenance 只保留 1 个 release skill 小节，不丢内容（取其一，保持信息完整）。
- 两份 PR 模板：除「本仓库自用」头注释外正文一致；头注释路径指向真实文件 `.agents/templates/project/github/pull_request_template.md.example`。
- `package-lock.json` 顶层与 `packages[""].version` 同步为 0.56.0（不动依赖版本）。
- case27 正控修复：保持断言语义与「变异必红」性质，不降低检测力；优先消除时序竞争（如等待条件轮询/超时放宽/用进程存在判据）。
- 文档站交叉链接：只加链接不改正文语义；新增链接须 user-view-check/check-links 通过。

## 六、NFRs

- **可回滚**：小修 + 夹具加固，单条 revert 可退。
- **保真**：case27 断言力度不降。
- **兼容**：check / check:agents / 文档站 build·check:links / user-view-check 不回归。
- **可核**：每项给命令或 grep 证据。

## 七、AC

验证接缝候选：`bash tests/t4/run.sh --case 27`（+ 并行两份）、`bash .agents/scripts/nao-fleet.sh check`、`npm run check:agents`、文档站 `build` / `check:links`、`node apps/user-view-check/check.mjs`（待 QA 确认）。

### 主路径

- **AC1**：Given `08-maintenance.md`，When grep 标题 `发版交给 PM / rd-infra 的 release skill`，Then 命中恰 1 处（去重完成），其余内容完整。

### 异常

- **AC2**：Given 两份 PR 模板，When 对比正文与头注释，Then 头注释指向 `.agents/templates/project/github/pull_request_template.md.example`（真实存在）；除自用头注释外正文一致（diff = 0）。

### 边界

- **AC3**：Given `package-lock.json`，When grep `"version": "0.56.0"` 前两处，Then 顶层与 `packages[""]` 均为 0.56.0（与 package.json 一致）；依赖版本未改。

### 负向闭环

- **AC4**：Given `case27` 活 cache 正控加固，When 并行跑两份 `bash tests/t4/run.sh --case 27`（或 QA 模拟负载下复跑），Then 均 rc=0、无假红；且把 `T4_CACHE_DIR` 活判据破坏时正控仍必红（变异自证）。

### 设计一致性

- **AC5**：Given 文档站，When 查看新增交叉链接（≥1 处，如首页/FAQ/角色页 → `/skills`），Then 链接可点；`npm run build --prefix apps/document` / `check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `check` rc=0 · `check:agents` rc=0。

## 八、上线闭环

- **发布节奏**：PATCH。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM。
- **怎么改**：改模板须两份同步并保持头注释指向真实路径；改夹具不得弱化断言。
- **ADR**：不需要 —— 理由：清账小修，无架构取舍。
