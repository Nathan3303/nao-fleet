# 外部技能来源与许可

本目录随包技能合计 15 个：NaoFleet 自有 8 个（目录式，登记在 `package.json` 的 `pi.skills`）不在此清单；外部随包技能 7 个如下。完整清单见文档站 `skills.md`。

本目录下以下技能来自上游仓库，**正文逐字保留**（仅 frontmatter 增 `license` / `source` / `updated` / `modified`；`grill-me` 另改 `name`）。每目录附上游许可全文（`LICENSE.txt`）。

- `grill-me` · 来源 https://github.com/mattpocock/skills/tree/main/skills/productivity/grilling · 许可 MIT · 上游 commit `fe3b143d813e0d9f0b22531e4e4c5f239745d643`
- `doc-coauthoring` · 来源 https://github.com/anthropics/skills/tree/main/skills/doc-coauthoring · 许可 Apache-2.0（上游该目录未附 `LICENSE.txt`；采用的是同仓 `skills/frontend-design/LICENSE.txt` 的 Apache 全文） · 上游 commit `6e83444ffacecd38b93d1be8381967de84a427f6`
- `brand-guidelines` · 来源 https://github.com/anthropics/skills/tree/main/skills/brand-guidelines · 许可 Apache-2.0 · 上游 commit `6e83444ffacecd38b93d1be8381967de84a427f6`
- `webapp-testing` · 来源 https://github.com/anthropics/skills/tree/main/skills/webapp-testing · 许可 Apache-2.0 · 上游 commit `6e83444ffacecd38b93d1be8381967de84a427f6`
- `frontend-design` · 来源 https://github.com/anthropics/skills/tree/main/skills/frontend-design · 许可 Apache-2.0 · 上游 commit `6e83444ffacecd38b93d1be8381967de84a427f6`
- `architecture` · 来源 https://github.com/anthropics/knowledge-work-plugins/tree/main/engineering/skills/architecture · 许可 Apache-2.0 · 上游 commit `7c79abd1e3d642ae1c56c128d65c9e818d121c33`
  正文改 1 行：CONNECTORS 相对链接（见上）
- `api-designer` · 来源 https://github.com/Jeffallan/claude-skills/tree/main/plugin/skills/api-designer · 许可 MIT · 上游 commit `111c923e6f2dd4ce293265af55662f1c36deb823`

## 两种形态（别混）

`skills/` 下有**两类**文件，语义不同：

- **目录式**（`<name>/SKILL.md`，可带 `references/`、`scripts/`）：**pi 技能** —— 只有登记进 `package.json` 的 `pi.skills` 才会被模型自动发现（按 `description` 决定何时加载）。新增/改名前先看清单。
- **扁平 `.md`**（`pm-to-spec.md`、`github-flow.md` 等）：**参考文档** —— 不进 `pi.skills`，靠角色卡里的 `@.agents/skills/<file>.md` 指针在需要时读取。它们不进模型自动发现面，属「按需读」。

判定口径：**要让模型自己想起来用 ⇒ 目录式 + 登记；只在某角色按流程读 ⇒ 扁平 + 卡内指针。**

## DDD 按需规程（扁平，不自动发现）

- `ddd-strategic.md` · 战略技能：触发 / 不启用判据、领域故事与边界、术语表与上下文地图、聚合与不变量、人工确认关口、角色搭配与反模式；PM 触发、按需启用，不新增默认 gate / config / workflow / 脚本 / CLI。项目或任务启用 DDD 时先读。
- `backend-ddd-details.md` · 后端战术参考：栈无关原则、落地判据与反模式；仅项目已采用 DDD 或战略阶段确认需要时按需读，项目现有栈 / 架构优先。
- `frontend-ddd-details.md` · 前端战术参考：栈无关原则、落地判据与反模式；同上；UI/UX 判据归位 `uiux-design.md`。

领域模板与任务 PRD 可选节见 `@.agents/templates/domain/` 与 `@.agents/templates/task/prd.md.example`。
