# QA 验收报告 · T684 文档站「随包技能」页

- 状态：已定稿 · 更新：2026-12-24 · Owner：qa
- 指针：PRD `.nao-fleet/tasks/T684-skills-catalog/prd.md` §七 AC1–AC5 · 交付提交 `82131c5` · 分支 `feat/477-skills-catalog`
- 结论：**放行**（AC1–AC5 全 PASS；已知残留：无阻塞项）

## 一、范围与不测

- 测：AC1–AC5 逐条核对（14 个随包 skill、15 份按需读规程、7 个通用技能来源/许可、5 个宿主插件隔离、导航与术语表入口）；文档站门禁（`check` / `build` / `check:links`）。
- 不测：`npm test` 全量（按项目 AGENTS.md「全量放批次收尾/发版前，验收轮不跑」及 PM 派单说明）；未改 `.agents/skills/` 正文与 `package.json`，不重复做技能行为回归。
- 接缝确认：同意 PRD 候选接缝 `npm run build --prefix apps/document` + `npm run check:links --prefix apps/document`，并加跑 `check` 静态体检。

## 二、环境与命令（逐字）

- 环境：HEAD `82131c5`，分支 `feat/477-skills-catalog`，工作区静默（`git status --porcelain` 为空，单会话独占）。
- ① `bash .agents/scripts/nao-fleet.sh check` → `exit=0`，输出：`check: OK · roles=7 · files=125`
- ② `npm run build --prefix apps/document` → `exit=0`，输出：`build complete in 4.25s.`，生成 `apps/document/.vitepress/dist/skills.html`（含「随包技能一览」）
- ③ `npm run check:links --prefix apps/document` → `exit=0`，输出：`✓ AC7 通过：扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件（前缀与文件成对）`
- 说明：首次将 `check:links` 与 `build` 并行执行，因 `build` 先清理 `dist` 导致 `check:links` 报「产物目录不存在」`exit=1`；`build` 完成后按顺序复跑得上述 `exit=0`，属调度顺序问题，非交付缺陷。

## 三、逐 AC 结果

- **AC1 PASS**：`skills.md` 含 14 个 `####` 条目（`grep -c '^#### '` = 14），覆盖 PRD 列出的 14 个技能 id；`- 职责：` 14 条、`- 何时用：` 14 条、`- 归属：` 14 条；归属均为「NaoFleet 自有」（7）或「通用」（7）。
- **AC2 PASS**：页面规则明写「若某个通用技能缺来源记录，页面写『来源见 `.agents/skills/README.md`』，不编造作者或链接」；核实 7 个通用技能在 `.agents/skills/README.md` 均有记录，页面未杜撰来源。
- **AC3 PASS**：单列「二、按需读规程（15 份扁平文档）」一节，逐条列出 15 个 `.agents/skills/<name>.md` 指针（`grep -c '^| \`.agents/skills/'` = 15；15 个文件均存在），并明写「不进模型自动发现」「不是 skill 包（不在 `pi.skills` 清单里）」。
- **AC4 PASS**：随包 skill 清单 14 条不含 5 个宿主插件；插件仅在「三、宿主插件 ≠ 随包技能」段点名并给 `/plugins` 指针。7 个通用技能来源链接与许可逐条对齐 `.agents/skills/README.md`：architecture（Anthropic / knowledge-work-plugins / Apache-2.0）、api-designer（Jeffallan / claude-skills / MIT）、frontend-design（Anthropic / skills / Apache-2.0）、brand-guidelines（Anthropic / skills / Apache-2.0）、doc-coauthoring（Anthropic / skills / Apache-2.0，含上游缺 LICENSE.txt 说明）、grill-me（Matt Pocock / mattpocock-skills / MIT）、webapp-testing（Anthropic / skills / Apache-2.0）；各技能目录 `LICENSE.txt` / `SKILL.md` frontmatter 一致。
- **AC5 PASS**：参考手册侧栏恰 1 条 `/skills`（`config.mts:45`），`glossary.md`「随包技能」条恰 1 条 `/skills` 链接（`glossary.md:38`）；`build` 与 `check:links` 均 `exit=0`。

## 四、未覆盖项与理由 / 放行结论

- 未覆盖：`npm test` 全量（理由：项目 AGENTS.md 规定验收轮不跑全量，放批次收尾/发版前）。
- 未覆盖：视觉/UI 呈现人工验收（理由：纯静态文档页，无视觉呈现验收项；四判据不适用）。
- 未覆盖：造数/探针类回滚与孤儿扫描（理由：只读文档核对与站点构建，无造数）。
- 清单核对：已读 `checklists/qa.md`；未过项：无。
- **放行**：AC1–AC5 全 PASS，三项门禁 `exit=0`；已知残留：无。
- 修订：2026-12-24 首次验收报告。
