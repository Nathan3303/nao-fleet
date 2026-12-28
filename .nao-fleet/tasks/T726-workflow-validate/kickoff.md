# 开工确认卡 · T726

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T726（Issue [#568](https://github.com/Nathan3303/nao-fleet/issues/568)） |
| 目标（一句话） | 已知 gate 词表单源 + overlay/内置 workflow 契约校验（未知 gate warn-only、重复项/结构错报错）+ `tasks workflow --validate` + 文档/用例同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/AC、派单与验收<br>2. **`rd-infra`**：校验实现 + --validate + check warn-only + 文档/help/用例 88 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T726-workflow-validate/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 88` / `06` / `62` / `94` PASS；全量归发版前 |
| 红线 | 只读校验（不写文件）· 既有 `tasks workflow <type>`/check 输出与 rc 不回归（无未知 gate 时零新输出）· 不改内置 workflow 定义 · 不白名单限制 artifacts · 不改 workbench_gates_line 判定语义 · 不改角色卡/历史任务/发布说明/product.md · 新函数同步 functions.txt · 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户「再迭代两个版本」；**待拍**：无 |
| 设计类 | 沿用既有 overlay/workflow 约定（细节见 PRD §五） |
| 发布节奏 | PATCH → 随 v0.64.0 |
| 用户确认结论 | **2026-12-28 用户确认「再迭代两个版本」** |

## 变更记录（字段改动只追加，不改原文）

- 无
