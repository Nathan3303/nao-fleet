# 开工确认卡 · T617（引入 7 个外部技能）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T617 · Issue [#332](https://github.com/Nathan3303/nao-fleet/issues/332) · 分支 `feat/332-import-skills` |
| 目标（一句话） | 把 6 个外部技能引入机制包（另更新 `frontend-design`），随包分发给所有下游仓，并按 Apache-2.0 / MIT 要求保留许可与来源 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer`：无架构选型，纯内容引入；跳过 `uiux-designer`：不是界面实现）<br>1. **`pm`**：核上游许可与体量、定落地规格与裁剪纪律、写 Issue AC、合并前验收<br>2. **`rd-infra`**：克隆四个上游仓 → 拷入 `.agents/skills/` → 补 frontmatter 三字段与 `modified` 声明 → 更新 `pi.skills` 与计数断言<br>3. **`qa`**：核「正文与上游逐字一致（除 frontmatter）」、许可文件齐、`pi` 能发现新技能、`check` 与目标用例绿 |
| AC 指针 | Issue [#332](https://github.com/Nathan3303/nao-fleet/issues/332) 正文 AC1–AC6 |
| 门禁 | `check` rc=0 · `files=` 与 `cases/06` golden 同步 · `--case 06/53/54/61` PASS · 上游 diff 证据（除 frontmatter 外为空） |
| 红线 | 不改技能正文（只加 frontmatter 字段）· 不改既有 14 个技能 · 不因引入技能改机制行为 · 必须保留 `LICENSE.txt` 与可复现的上游 commit |
| 待澄清 / 待拍 | **已拍（用户 2026-12-02）**：指定引入 `grill-me` · `doc-coauthoring` · `architecture` · `brand-guidelines` · `frontend-design`（更新）· `api-designer` · `webapp-testing` 七项 · **待拍**：无 |
| 设计类 | 不适用（技能文本与清单，无界面/交互/视觉规范变更） |
| 发布节奏 | 随下个 MINOR（0.43.0） |
| 用户确认结论 | **2026-12-02 用户原话「引入 grill-me, doc-coauthoring, architecture, brand-guidelines, frontend-design（更新）, api-designer, webapp-testing 这几个 SKILL」** ⇒ 开工闸门已过 |

## 变更记录（字段改动只追加，不改原文）

- 无

## 开工确认（PM 2026-12-02 填 · 用户已指定清单）

- **交付物 1 · 6 个新技能目录**（`.agents/skills/<name>/`）：`grill-me` · `doc-coauthoring` · `brand-guidelines` · `webapp-testing` · `architecture` · `api-designer`；`SKILL.md` 正文**逐字保留**，frontmatter 增 `license` / `source` / `updated` / `modified`（Apache-2.0 §4(b) 要求声明修改）。
- **交付物 2 · 许可与来源**：每个目录带上游 `LICENSE.txt`（Apache-2.0 全文 / MIT 原文）；新建 `.agents/skills/README.md` 登记七条「来源 + 许可 + 上游 commit」。
- **交付物 3 · 清单与计数**：`package.json` 的 `pi.skills` 追加 6 条（`frontend-design` 已在列）；`check` 的 `files=` 与 `tests/t4/cases/06` golden 同步。
- **交付物 4 · `frontend-design` 更新**：正文已与上游一致（仅 frontmatter 差异），刷新 `updated` 即可。
- **不做**：改技能正文 · 改既有 14 个技能 · 为技能改机制行为 · 引入上游 `evals/`、`docs/` 等非技能资产。
- **验收方式**：QA 逐条勾 AC1–AC6，重点「与上游 diff 只含 frontmatter」与「`pi` 能发现 6 个新技能」。
