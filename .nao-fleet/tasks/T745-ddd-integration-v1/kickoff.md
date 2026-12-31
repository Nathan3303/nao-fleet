# 开工确认卡 · T745

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T745（Issue [#607](https://github.com/Nathan3303/nao-fleet/issues/607)） |
| 目标（一句话） | DDD 融入 v1：新增战略技能与领域模板、战术骨架瘦身并归位 UI/UX 段、加可达指针与文档站，零默认门禁。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD 定稿 / 验收 / 归档行随 PR<br>2. **`rd-infra`**：全部机制/模板/检查表/文档站/测试改动 + 开 PR（`Closes #607`）+ 合并<br>3. **`qa`**：独立验收 AC1–AC6（静态断言/计数/文档站/user-view/指针与零越界）+ 放行 |
| AC 指针 | `.nao-fleet/tasks/T745-ddd-integration-v1/prd.md` §七（AC1–AC6） |
| 门禁 | `check` rc=0（files 按实际，预计 143）· `npm run check:agents` rc=0 · `--case 61` / `--case 06`（及触及静态用例）PASS · `npm run build --prefix apps/document` + `check:links --prefix apps/document` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · 全量 `test:t4:full` 不在本单 |
| 红线 | 不改 `.agents/prompts/**` 角色卡（无 version bump）· 不新增角色/workflow/gate/config 字段/脚本/CLI · 不改 roles.yaml/workflows.yaml/scripts/bin/package.json/product.md/历史任务/notes/发布说明 · 不发布 · 不自动 init `.nao-fleet/domain/` · 战术技能不写死语言/框架/库骨架 · 无内容丢失（UI 段归位到 uiux-design.md、反模式保留） |
| 设计类 | 不适用：机制文档/技能/模板改造；文档站页面按用户文风与 user-view-check 校验 |
| 用户确认结论 | **2026-12-31 用户确认 DDD 融入方案并「可以编排任务了」**（同意保留反模式、去栈化、UI/UX 归位、按需无默认门禁、不改角色卡） |

## 交付要点（不替代 PRD）

1. `.agents/skills/ddd-strategic.md`：按需规程（frontmatter description；触发/不启用；五步战略流程+人工确认；术语表/上下文地图/不变量格式；角色搭配；与战术技能/模板/ADR/PRD 关系；反模式）。
2. `backend-ddd-details.md`、`frontend-ddd-details.md`：瘦身栈无关（≤45 行，推荐 25–40 行）；保留原则/误区/检查项；删 Go/Vue 骨架；声明项目优先/按需/先读 ddd-strategic；frontend 去掉 UI Tokens/UX Playbook 整段。
3. `uiux-design.md`：新增「Design Tokens 与 UX Playbook 落地」节，承接原 UI 段判据（tokens.css / ux-playbook.md 单一事实、按栈落地表、红线、ui-tokens-check、templates/ui 指针），与既有内容去重不冲突。
4. `.agents/templates/domain/{glossary.md.example,context-map.yaml.example}`（示例标注、可解析/可复制；不自动 init）；`.agents/templates/README.md` 索引；`.agents/templates/task/prd.md.example` 可选「领域语言与不变量（按需）」节。
5. 指针：`skills/nao-fleet-workflow/SKILL.md`、`checklists/architecture-designer.md`、`checklists/qa.md`、`checklists/rd-be.md`、`checklists/rd-fe.md`、`skills/README.md`；PM 触发、无默认 gate、不改角色卡。
6. 文档站：`content/skills.md`（按需规程 17→18 + DDD 三份描述更新）、新增 `content/advanced/ddd.md`、`.vitepress/config.mts` 导航加入；用户语言；`user-view-check` 通过。
7. 测试：静态断言加在既有 case（优先 case 61；若新增 case 须在回执说明并同步总例数；默认不新增 = 仍 87）；同步所有写死 files/文档计数的断言（grep 全 tests）；`check:agents` / docs links / user-view-check 实际数回执。
8. PR 正文含「文档同步」节 + `Closes #607`；任务台账归档行/空闲快照 PM 合前提交。

## 变更记录（字段改动只追加，不改原文）

- 无
