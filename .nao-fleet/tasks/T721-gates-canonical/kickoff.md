# 开工确认卡 · T721

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T721（Issue [#558](https://github.com/Nathan3303/nao-fleet/issues/558)） |
| 目标（一句话） | 定义 QA 报告 canonical「门禁结果」行；`workbench acceptance` gates 优先按 canonical 解析（精确 exit + 来源行），缺失回退启发式；`--json` 增 `gates_evidence`；同步检查表/参考页/用例。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/AC、派单与验收<br>2. **`rd-infra`**：解析实现 + 文档/检查表 + 用例 94 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T721-gates-canonical/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 94` / `95` / `62` / `06` PASS；全量归发版前 |
| 红线 | 只读（不写文件）；既有 `gates：` 文本格式与无 canonical 时输出逐字不变；不改 acceptance 的 QA 门禁节/draft/stale/release 行为；不改 workflow 定义/角色卡；不改历史任务/讨论/发布说明/product.md；新函数同步 functions.txt；守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27 确认清单 T720–T723；**待拍**：无 |
| 设计类 | 沿用既有 workbench 只读约定（格式见 PRD §五） |
| 发布节奏 | PATCH → 随 T724 v0.63.0 |
| 用户确认结论 | **2026-12-27 用户确认执行清单（含 T721）** |

## 变更记录（字段改动只追加，不改原文）

- 无
