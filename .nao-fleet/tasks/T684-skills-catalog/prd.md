# PRD · 文档站补齐「随包技能一览」与第三方技能来源标注

- 任务：**T684**（Issue [#477](https://github.com/Nathan3303/nao-fleet/issues/477)）· 分支 `feat/477-skills-catalog` · 类型：docs / feat
- 状态：待确认 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户指令「补，另外通用的 SKILL 需要标注哪里获取的」）

## TL;DR

- **做什么**：文档站新增一页「随包技能」，列全 14 个随包 skill 与 15 份按需读规程，并为通用技能标来源。
- **给谁**：使用 NaoFleet 的用户与进入项目的新角色。
- **成功标准**：页面能从参考手册侧栏进入；14 个 skill 逐条有职责 + 何时用 + 归属，7 个通用技能逐条有作者 / 来源链接 / 许可；站点构建与链接检查通过。
- **不做什么**：不把那 15 份扁平规程打包成 skill，不改 `.agents/skills/` 下任何技能正文。

## 一、问题证据

- 文档站只有 `advanced/06-customization.md` 一张表覆盖 4 个 PM 操作 skill；其余 3 个自有 skill、7 个通用技能与 15 份按需规程没有成体系说明。
- 通用技能只在 `glossary.md`「随包技能」举了 4 个名字，来源（作者 / 仓库 / 许可）无处可查，只能翻仓内 `.agents/skills/README.md`。
- 反证（不是问题的那部分）：`/plugins` 已讲清 5 个 pi 宿主插件，不需重写，只需把「插件 ≠ 技能」的区分写进新页。

## 二、目标指标

- 文档站覆盖的随包 skill 数：4/14 → 14/14。
- 通用技能来源可查率：0/7 → 7/7（作者或组织 + 来源链接 + 许可）。
- 发现入口：参考手册侧栏 + 术语表「随包技能」条目各 1 处链接。
- 优先级结论：战略筛子通过（贡献文档可发现性、3 个月内不做会持续抬高上手成本）；MoSCoW = Should；RICE = (Reach 1 × Impact 2 × Confidence 100%) / Effort 0.5 人天 = 4；Kano 不适用：非体验类。

## 三、范围 / 非范围

- **范围内**：新增文档页 `apps/document/content/skills.md`；`config.mts` 的侧栏「参考手册」加入口；`glossary.md`「随包技能」补链接；内容覆盖 14 个 skill 与 15 份扁平规程。
- **非范围**：把那 15 份扁平规程改成目录式 skill 并登记 `pi.skills` —— 理由：判定标准是「按角色读 ⇒ 扁平」，打包会增加每次会话上下文开销与误触发范围。
- **非范围**：改 `.agents/skills/` 下任何正文、`package.json` 的 `pi.skills` 清单与回归用例 02 —— 理由：本次只做文档呈现，不动技能本体。
- **非范围**：重写 `plugins.md` —— 理由：宿主插件说明已存在，新页只给指针。

## 四、用户场景

- **新用户画像**：刚装好舰队，想知道自带哪些能力、哪些是自己能直接说的，哪些是角色内部流程。
- **关键路径**：侧栏参考手册 / 术语表 → `/skills` → 看 NaoFleet 自有 skill → 看通用技能与来源 → 顺指针去 `/plugins` 或角色卡。
- **审计者**：核对通用技能的来源与许可时能直接点开链接。
- **页面状态清单**：纯静态页，无加载态 / 空态 / 错误态 / 成功后跳转。

## 五、业务规则

- 技能事实源唯一：来源、许可、上游 commit 以 `.agents/skills/README.md` 与各 skill 目录的 `LICENSE.txt` / `SKILL.md` frontmatter 为准，不凭记忆写。
- 页面分三类：随包 skill（14 个，pi 可自动发现）· 按需读规程（15 份扁平 md，由角色卡指针触发）· 宿主插件（5 个，指向 `/plugins`）。
- 通用技能每条必须给出：作者 / 组织 · 来源仓库链接 · 许可；缺记录时显式写「来源见 `.agents/skills/README.md`」，不编造。
- 不搬运上游正文整段；每条一句职责 + 一句何时用足够。

## 六、NFRs

- **可回滚**：新增页 + 两处入口，`git revert` 单条可回退。
- **零静默**：技能来源缺字段时页面显式说明，不留空。
- **兼容**：纯静态页，无新依赖、不改构建脚本；站点构建与链接检查保持通过。
- **检索**：条目名沿用技能英文 id，锚点可 grep、可链接。

## 七、AC

验证接缝候选：`npm run build --prefix apps/document` + `npm run check:links --prefix apps/document`（待 QA 确认）。

### 主路径

- **AC1**：Given 打开 `/skills`，When 查看页面，Then 列出 14 个随包 skill（nao-fleet / nao-fleet-protocol / nao-fleet-workflow / nao-fleet-task-runtime / nao-fleet-customize / nao-fleet-release / user-guide-writing / architecture / api-designer / frontend-design / brand-guidelines / doc-coauthoring / grill-me / webapp-testing），每条含职责一句 + 何时用一句 + 归属（NaoFleet 自有 / 通用）。

### 异常

- **AC2**：Given 某通用技能缺来源记录，When 编写条目，Then 页面显式写「来源见 `.agents/skills/README.md`」，不编造作者或链接。

### 边界

- **AC3**：Given 15 份扁平规程（pm-operations / pm-routing / pm-to-spec / github-flow / research / task-completion / design-loop / uiux-design / test-design / codegraph / commit / parallel-dev / arch-patterns / frontend-ddd-details / backend-ddd-details），When 页面呈现，Then 单列一节逐条给指针，并写明它们不进模型自动发现、不是 skill 包。

### 负向闭环

- **AC4**：Given 页面成稿，When 核对，Then 5 个宿主插件不混进随包 skill 清单（只以 `/plugins` 指针出现），且 7 个通用技能的来源链接 / 许可与 `.agents/skills/README.md` 逐条一致。

### 设计一致性

- **AC5**：Given 站点导航与术语表，When 看参考手册侧栏与 `glossary.md`，Then 各有 1 条通往 `/skills` 的链接；站点构建与链接检查 rc=0。

## 八、上线闭环

- **发布节奏**：PATCH —— 理由：纯文档页，无行为或契约变化。
- **回滚**：`git revert <sha>` 单条 —— 回退后站点回到无 `/skills` 页的形态。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行（新布局只在该文件登记，`docs/README.md` 历史冻结不再加行）。

## 九、变更治理

- **谁定**：PM；文档事实以 `.agents/skills/README.md` 与各 skill 的 `LICENSE.txt` 为准。
- **怎么改**：新增 / 更名 skill 时同批更新 `/skills` 页与 `.agents/skills/README.md`，缺一视为未完成。
- **ADR**：不需要 —— 理由：文档呈现变更，无架构取舍。
