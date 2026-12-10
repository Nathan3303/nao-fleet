# docs 索引

> 这里是**唯一入口**。找某次任务的全部产物（PRD / 架构评审 / 决策 / 实现报告 / QA 复核 / 发版说明），按任务号进目录即可，不再去六个类别目录里拼。

## 一、任务批次

> 规则：2026-11-27（T579）起，每个任务一个目录 `docs/<任务号>-<slug>/`，产物扁放其中。
> 新任务在此表**加一行**；目录与表行必须一一对应（缺一行或多一行都算异常）。

| 任务号 | 目录 | 一句话 | Issue/PR |
| :--- | :--- | :--- | :--- |
| T579 | `docs/T579-docs-per-task/` | docs 按任务分割 + 一级索引（本规矩的样板） | [#237](https://github.com/Nathan3303/nao-fleet/issues/237) |
| T580 | `docs/T580-kickoff-card/` | 开工确认卡表格化 + 台账按批次分割（模板 + `check` 最小断言） | [#238](https://github.com/Nathan3303/nao-fleet/issues/238) |
| T605 | `docs/T605-help-tiered/` | 帮助分级：顶层只列一级命令 + `&lt;命令&gt; -h` 各成篇 | [#307](https://github.com/Nathan3303/nao-fleet/issues/307) |
| T606 | `docs/T606-assertion-witness/` | 判据类用例须带「位置/形态」正控（qa.md 第 5 项 + rd-infra 指针） | [#309](https://github.com/Nathan3303/nao-fleet/issues/309) |
| T609 | `docs/T609-pi-entry/` | 入口迁移：`.pi/nao-fleet.sh`（链入包）+ 下游仓去机制文件 | [#313](https://github.com/Nathan3303/nao-fleet/issues/313) |
| T612 | `docs/T612-auto-backend/` | 批次：后端形态自判（`NAO_TERMINAL` 未设时按证据推断）+ 入口探针误报修正 + 开工卡角色链 | [#316](https://github.com/Nathan3303/nao-fleet/issues/316) |
| T607 | `docs/T607-stash-gate-doc/` | BR5 机械闸文档口径对齐（stash 滞留 warn 是按年龄阈值，不是「非空即报」） | [#319](https://github.com/Nathan3303/nao-fleet/issues/319) |
| T613 | `docs/T613-pi-gitignore/` | 机制接管 `.pi/.gitignore`：pin 与入口不进项目历史（只追加，永不替换）+ check 探针 | [#321](https://github.com/Nathan3303/nao-fleet/issues/321) |
| T616 | `docs/T616-engineering-defaults/` | 工程默认口径（性能先定预算 / 表优于分支）+ rd-infra 守卫两原则 + PM 卡 v47 两模式 | [#326](https://github.com/Nathan3303/nao-fleet/issues/326) |
| T617 | `docs/T617-import-skills/` | 引入 7 个外部技能（grill-me / doc-coauthoring / architecture / brand-guidelines / frontend-design 更新 / api-designer / webapp-testing） | [#332](https://github.com/Nathan3303/nao-fleet/issues/332) |
| T625 | `docs/T625-card-resident/` | 角色卡去「短常驻」标记（一律常驻） | [#348](https://github.com/Nathan3303/nao-fleet/issues/348) |
| T624 | `docs/T624-worker-hats/` | worker 三身份字段（可行性预审 / 边界守卫 / 发现者开单权） | [#347](https://github.com/Nathan3303/nao-fleet/issues/347) |
| T623 | `docs/T623-doc-sync-gate/` | 收尾补「文档同步」闸门（无站点则跳过并写明） | [#344](https://github.com/Nathan3303/nao-fleet/issues/344) |
| T620 | `docs/T620-card-budget/` | 角色卡行数预算 200 → 300（不为压缩丢信息） | [#336](https://github.com/Nathan3303/nao-fleet/issues/336) |
| T621 | `docs/T621-agents-slim/` | AGENTS.md 瘦身（机制条款移入 `.agents/`） | [#340](https://github.com/Nathan3303/nao-fleet/issues/340) |
| T622 | `docs/T622-templates-reorg/` | 模板去重与重分类（project/task/ui） | [#342](https://github.com/Nathan3303/nao-fleet/issues/342) |
| T619 | `docs/T619-ref-audit/` | 引用结构优化：技能两形态说明 / 悬空引用注释 / PM 卡阶段导航 / 模板索引 | [#334](https://github.com/Nathan3303/nao-fleet/issues/334) |
| T627 | `docs/T627-case06-hermetic/` | `cases/06` 去宿主 stash 依赖（hermetic 副本） | [#351](https://github.com/Nathan3303/nao-fleet/issues/351) |
| T626 | `docs/T626-test-duration/` | 测试时长评估（结论：维持现状，不改测试结构） | [#350](https://github.com/Nathan3303/nao-fleet/issues/350) |
| T628 | `docs/T628-mechanism-feedback/` | 机制缺陷回流：Issue 模板 + 权限域边界（裁定 B：worker 仅本仓，跨仓经 PM） | [#360](https://github.com/Nathan3303/nao-fleet/issues/360) · [#361](https://github.com/Nathan3303/nao-fleet/pull/361) |
| T629 | `docs/T629-ledger-redesign/` | 台账收窄 + 只读 `tasks` 命令（git 作进度证据层）+ 断电恢复规程 | [#354](https://github.com/Nathan3303/nao-fleet/issues/354) · [#355](https://github.com/Nathan3303/nao-fleet/pull/355) |
| T615 | `docs/T615-tui-default-session/` | herdr TUI 默认会话（不导出 `HERDR_SESSION` + socket 在配置根）⇒ 归一化为 default | [#324](https://github.com/Nathan3303/nao-fleet/issues/324) |
| T618 | `docs/T618-pin-probe/` | `check` 补「声明缺失 / 未物化」探针（声明不进 Git 的静默降级） | [#333](https://github.com/Nathan3303/nao-fleet/issues/333) |
| T604 | `docs/T604-rule-carriers/` | 规则载体三分类（常驻 / 闸 / 清单）+ 触发式指针 + 载体覆盖率机判 | [#286](https://github.com/Nathan3303/nao-fleet/issues/286) |
| T603 | `docs/T603-env-predicate/` | 环境判据分层（前提缺失⇒SKIP）+ app 形态后端身份随进程（派发第二跳不再 exit 3） | [#301](https://github.com/Nathan3303/nao-fleet/issues/301) |
| T587 | `docs/T587-home-banner/` | 首页 Hero 下纯装饰动画（动画 WebP + 静态降级） | [#249](https://github.com/Nathan3303/nao-fleet/issues/249) |
| T588 | `docs/T588-favicon/` | 站点图标 404 修复 + 图标守卫（本版发版说明在此） | [#250](https://github.com/Nathan3303/nao-fleet/issues/250) |
| T590 | `docs/T590-favicon/` | favicon 重设计（3 方向 + A 案落地：`>_` 图标 + apple-touch + dev 注入修复） | [#256](https://github.com/Nathan3303/nao-fleet/issues/256) |
| T593 | `docs/T593-home-hero/` | 首页 Hero 走查提案 + 实现（CTA 主次 / 终端内容 / 导航箭头 / 基准小修） | [#261](https://github.com/Nathan3303/nao-fleet/issues/261) |
| T594 | `docs/T594-rename/` | 仓库改名 nao-fleet（包名去 scope + env/bin 别名 + CI base，本版发版说明在此） | [#262](https://github.com/Nathan3303/nao-fleet/issues/262) |
| T589 | `docs/T589-criteria-check/` | 判据体检：7 类不可达判据静态拦截 + 反例夹具（本版发版说明在此） | [#253](https://github.com/Nathan3303/nao-fleet/issues/253) |
| T595 | `docs/T595-multirepo-naming/` | 多仓同名解阻塞（方案 F · A 步）+ 设计（本版发版说明在此） | [#273](https://github.com/Nathan3303/nao-fleet/issues/273) |
| T634 | `docs/T634-fleet-start/` | 新增 `start` 命令：先 check（红即停）→ ensure pm（本版发版说明在此） | [#375](https://github.com/Nathan3303/nao-fleet/issues/375) |
| T635 | `docs/T635-start-ghost-false-online/` | `start` 假在线（残留窗口）+ 就绪门不识别进程已退出 + `close` 同名歧义不按仓过滤 | [#379](https://github.com/Nathan3303/nao-fleet/issues/379) |
| T636 | `docs/T636-host-adapter/` | 宿主适配层 P0：能力契约 + 就绪判据去 pi 化（完整路线与 ADR 同目录） | [#386](https://github.com/Nathan3303/nao-fleet/issues/386) · [#387](https://github.com/Nathan3303/nao-fleet/pull/387) · [#388](https://github.com/Nathan3303/nao-fleet/pull/388) |
| T637 | `docs/T637-mailbox/` | 宿主无关回执基线：文件邮箱（P1） | [#390](https://github.com/Nathan3303/nao-fleet/issues/390) · [#391](https://github.com/Nathan3303/nao-fleet/pull/391) |
| T638 | `docs/T638-t4-nao-fleet/` | T4 夹具同时清 `NAO_FLEET` / `NAO_SKILLS`（单点数组 + 回归用例） | [#381](https://github.com/Nathan3303/nao-fleet/issues/381) · [#395](https://github.com/Nathan3303/nao-fleet/pull/395) |
| T639 | `docs/T639-role-models/` | 按角色模型（P3 · pi-only）：roles.yaml 默认 + `--role-model` + 开工卡派驻表 | [#397](https://github.com/Nathan3303/nao-fleet/issues/397) · [#398](https://github.com/Nathan3303/nao-fleet/pull/398) |
| T640 | `docs/T640-skill-packaging/` | 知识层 SKILL 化（P4 · pi-only）：协议入口 + 首条读卡降级 + 宿主指南 | [#400](https://github.com/Nathan3303/nao-fleet/issues/400) · [#401](https://github.com/Nathan3303/nao-fleet/pull/401) |
| T641 | `docs/T641-test-matrix/` | 支持级别与测试矩阵（P5 · pi-only）：三档定义 + pi 证据矩阵 + 未支持宿主拒绝 | [#403](https://github.com/Nathan3303/nao-fleet/issues/403) · [#404](https://github.com/Nathan3303/nao-fleet/pull/404) |
| T642 | `docs/T642-fleet-form/` | 理清舰队形态：文档站首页 + 仓库文档口径统一（一仓一支队 / 7 个常驻会话 / PM 唯一调度） | [#406](https://github.com/Nathan3303/nao-fleet/issues/406) · [#407](https://github.com/Nathan3303/nao-fleet/pull/407) |
| T643 | `docs/T643-host-plugins/` | 插件管理下沉到宿主层：能力需求进 hosts.yaml，pi 插件清单/安装/检查归适配器 | [#408](https://github.com/Nathan3303/nao-fleet/issues/408) · [#410](https://github.com/Nathan3303/nao-fleet/pull/410) |
| T644 | `docs/T644-fleet-config/` | 项目级运行配置 v1：roles.enabled/aliases/models · layout.start · ready_timeout · tasks_state | [#412](https://github.com/Nathan3303/nao-fleet/issues/412) · [#413](https://github.com/Nathan3303/nao-fleet/pull/413) |
| T645 | `docs/T645-task-model/` | 任务模型收敛：`.nao-fleet` 任务层 + T/E/D 索引 + 可选执行路线 | [#414](https://github.com/Nathan3303/nao-fleet/issues/414) · [#415](https://github.com/Nathan3303/nao-fleet/pull/415) |
| T631 | `docs/T631-t4-gate-app-form/` | app 形态下 t4 发版闸门不可达：用例 27 判据由「形态」改「端点可判定」（本版发版说明在此） | [#364](https://github.com/Nathan3303/nao-fleet/issues/364) |

## 二、版本

> 规则：发版说明由 **PM 在发布时点名归属任务**，落该任务目录的 `release-notes-v<X.Y.Z>.md`；同一版本全仓只有**一份权威**，这里只登记路径。

| 版本 | 权威路径 | 发布日期 |
| :--- | :--- | :--- |
| v0.47.0 | `docs/T636-host-adapter/release-notes-v0.47.0.md` | 2026-12-10 |
| v0.46.1 | `docs/T635-start-ghost-false-online/release-notes-v0.46.1.md` | 2026-12-09 |
| v0.46.0 | `docs/T634-fleet-start/release-notes-v0.46.0.md` | 2026-12-08 |
| v0.45.1 | `docs/T631-t4-gate-app-form/release-notes-v0.45.1.md` | 2026-12-07 |
| v0.45.0 | `docs/T628-mechanism-feedback/release-notes-v0.45.0.md` | 2026-12-06 |
| v0.44.0 | `docs/T629-ledger-redesign/release-notes-v0.44.0.md` | 2026-12-04 |
| v0.43.0 | `docs/T617-import-skills/release-notes-v0.43.0.md` | 2026-12-03 |
| v0.42.0 | `docs/T613-pi-gitignore/release-notes-v0.42.0.md` | 2026-12-02 |
| v0.41.0 | `docs/T612-auto-backend/release-notes-v0.41.0.md` | 2026-12-02 |
| v0.40.0 | `docs/T609-pi-entry/release-notes-v0.40.0.md` | 2026-12-01 |
| v0.39.0 | `docs/T605-help-tiered/release-notes-v0.39.0.md` | 2026-12-01 |
| v0.38.0 | `docs/T604-rule-carriers/release-notes-v0.38.0.md` | 2026-11-30 |
| v0.37.4 | `docs/T595-multirepo-naming/release-notes-v0.37.4.md` | 2026-11-29 |
| v0.37.3 | `docs/T595-multirepo-naming/release-notes-v0.37.3.md` | 2026-11-29 |
| v0.37.2 | `docs/T595-multirepo-naming/release-notes-v0.37.2.md` | 2026-11-28 |
| v0.37.1 | `docs/T589-criteria-check/release-notes-v0.37.1.md` | 2026-11-28 |
| v0.37.0 | `docs/T594-rename/release-notes-v0.37.0.md` | 2026-11-27 |
| v0.36.0 | `docs/T588-favicon/release-notes-v0.36.0.md` | 2026-11-27 |

## 三、决策时间线

> 规则：新 ADR 进任务目录（`adr-<topic>.md`），并在此段登记一行；`docs/adr/README.md` 保留为历史索引，不再追加。

| 日期 | 决策 | 任务号 | 状态 |
| :--- | :--- | :--- | :--- |
| 2026-12-10 | [文件邮箱作为宿主无关回执基线](T637-mailbox/adr-mailbox.md) | T637 | 已接受 |
| 2026-12-09 | [宿主适配层与能力契约](T636-host-adapter/adr-host-adapter.md) | T636 | 已接受（待落地） |
| 2026-12-01 | [后端形态自判：身份键推断 · TUI 优先](T612-auto-backend/adr-auto-backend-detection.md) | T612 | 已接受（待落地） |
| 2026-11-27 | [docs 按任务分割 + 一级索引](T579-docs-per-task/adr-docs-per-task.md) | T579 | 已接受（待落地） |
| 2026-12-01 | [后端形态自判（`NAO_TERMINAL` 未设时按身份键推断）](T612-auto-backend/adr-auto-backend-detection.md) | T612 | 已接受（待落地） |

## 四、历史（冻结）

- **PRD**：`docs/prds/`（49 篇 · 索引 `docs/prds/README.md`，不再追加）
- **实现/评审/QA 报告**：`docs/reports/`（167 篇，无索引，按任务号 grep）
- **ADR**：`docs/adr/`（26 篇 · 索引 `docs/adr/README.md`，不再追加）
- **发版说明**：`docs/releases/`（71 篇，`v<版本>.md`）
- **设计稿**：`docs/designs/`（4 篇）· **调研**：`docs/research/`（2 篇）
- **活文件（不属于任何任务，位置不变）**：`docs/tasks-state.md` · `docs/tasks-archive.md` · `docs/INSTALL.md` · `docs/ARCHITECTURE.md`

> 冻结含义：历史文件不改名、不迁移、不建软链；既有 Issue / PR 里的老链接继续有效。
