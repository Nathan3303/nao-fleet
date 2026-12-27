# 开工确认卡 · T722

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T722（Issue [#560](https://github.com/Nathan3303/nao-fleet/issues/560)） |
| 目标（一句话） | 补齐六类 workflow 产物模板（qa-verify 含 canonical 门禁行 / fix-note / repro 等）；`tasks brief` 增「模板与门禁」段与模板指针；checklists/文档同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/AC、派单与验收<br>2. **`rd-infra`**：模板 + brief 段 + checklists/文档 + 用例 81 等 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T722-workflow-templates/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 81` / `94` / `95` / `62` / `06` PASS；全量归发版前 |
| 红线 | 只读/纯文档+模板+brief 渲染段（不写文件、不新增外部依赖）· 既有 brief 输出段逐字不回归（仅末尾新增段）· 不改 workflows.yaml/check 判定/角色卡 · 不改历史任务/讨论/发布说明/product.md · 新函数同步 functions.txt · 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27 确认清单 T720–T723；**待拍**：无 |
| 设计类 | 沿用既有模板/契约约定 |
| 发布节奏 | PATCH → 随 T724 v0.63.0 |
| 用户确认结论 | **2026-12-27 用户确认执行清单（含 T722）** |

## 变更记录（字段改动只追加，不改原文）

- 无
