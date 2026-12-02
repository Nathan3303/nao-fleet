# 开工确认卡 · T607（BR5 机械闸文档口径对齐）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T607（Issue [#319](https://github.com/Nathan3303/nao-fleet/issues/319)） |
| 目标（一句话） | 把 `github-flow.md` BR5 里「`check` 见 `git stash list` 非空 ⇒ 一条 warn」改成与实现一致的**年龄阈值**口径（默认 6h、当天回填静默、`0`=立即、非法值按 `0`、非仓零输出），并指向 `tests/t4/cases/35` 作判据载体 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer`：只改技能正文一句话，无架构/契约变更；跳过 `uiux-designer`：无界面）<br>1. **`pm`**：核实事实（已做：实现存在、用例 110 处断言）、定范围与 AC、合并前验收<br>2. **`rd-infra`**：只改 `.agents/skills/github-flow.md` 的 BR5 一句，并复跑 `--case 35` 证明行为未动<br>3. **`qa`**：核对 AC1–AC4（文档四要素齐、`check` rc=0 files 不变、diff 只 1 文件、`--case 35` PASS） |
| AC 指针 | Issue [#319](https://github.com/Nathan3303/nao-fleet/issues/319) 正文「## AC」（AC1–AC4；docs-only 不另写 PRD，沿用 BR3 立项例外口径） |
| 门禁 | `check` rc=0 · `files=75` 不变 · `git diff --name-only` = 仅 `.agents/skills/github-flow.md` · `--case 35` PASS · 不跑全量（docs-only，全量归发版前） |
| 红线 | 不改任何代码/用例/其它文档 · 不改 `check_stash_residue` 实现或默认阈值 · 不为「让文档好写」放宽或收紧判据 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-02「开 T607」；PM 已核实原登记为误判（「新鲜 stash 静默」≠「零实现」），按「改文档对齐实现」推进（而非补闸）· **待拍**：无 |
| 设计类 | 不适用（技能文本，无界面/交互/视觉） |
| 发布节奏 | 不单独发版（docs-only），随下一个 feat/fix 的 notes 提一句 |
| 用户确认结论 | **2026-12-02 用户原话「开 T607」** ⇒ 开工闸门已过 |

## 变更记录（字段改动只追加，不改原文）

- 2026-12-02 · 任务重定义：原登记（2026-12-01）称「BR5 声称的机械闸不存在」，经实测为**误判** —— `check_stash_residue` 实现完整（`check.sh:114`），当时零输出是「新鲜 stash 按设计静默」；本卡按「文档口径对齐实现」重定义，并在台账与归档留痕更正。

## 开工确认（PM 2026-12-02 填）

- **交付物 1**：`.agents/skills/github-flow.md` BR5 的机械闸括注改为四要素口径 —— ① **最老一条** ② **默认 6 小时**（`NAO_STASH_WARN_HOURS`）③ **当天回填静默** ④ **`0` = 立即 / 非法值按 `0` 并点名 / 非仓目录零输出**；并加一句判据指针 `tests/t4/cases/35`。
- **交付物 2**：台账 `docs/tasks-state.md` 与归档 `docs/tasks-archive.md` 各留一行「PM 误判更正」（避免同类误判复发）。
- **不做**：改实现、改默认阈值、加新用例、动其它文档。
- **验收方式**：QA 勾 AC1–AC4 + 我给的两向 grep（旧表述 0 命中 / 四要素各 ≥1）+ `--case 35` PASS。
- 2026-12-02 · QA 复核后更正 AC4 口径：归档侧留痕**随批次归档时写**（本单未发版、无归档段），本 PR 内以台账行 + 本节记录为留痕；原 AC4「台账与归档各一行」表述过强。
