# 开工确认卡 · T728

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T728（Issue [#572](https://github.com/Nathan3303/nao-fleet/issues/572)） |
| 目标（一句话） | 机制反馈闭环：`workbench draft feedback [<任务号>]` 只读草稿（对齐 mechanism 模板 + 去重/确认/提交提示）、`feedback.source_repo` 配置、协议/模板/文档同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/AC、派单与验收<br>2. **`rd-infra`**：draft feedback + 配置项 + 协议/文档/模板 + 用例 94/配置 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T728-feedback-loop/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 94` / 配置相应用例 / `--case 96` / `--case 62` / `--case 06` PASS；全量归发版前 |
| 红线 | 只读草稿/配置（draft 不写文件/不调 gh 写/不联网；不自动提跨仓 Issue）· 既有 draft/acceptance/stale/release 行为与 rc 不回归 · 不改 mechanism 模板章节语义（只补工具提示）· 不改 workflow 定义/角色卡（不 bump）· 不改历史任务/讨论/发布说明/product.md · 新函数同步 functions.txt · 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户「再迭代两个版本」v0.65.0；**待拍**：无 |
| 设计类 | 沿用既有 workbench 只读与 config 约定（细节见 PRD §五） |
| 发布节奏 | PATCH → 随 v0.65.0 |
| 用户确认结论 | **2026-12-28 用户确认「再迭代两个版本」** |

## 变更记录（字段改动只追加，不改原文）

- 无
