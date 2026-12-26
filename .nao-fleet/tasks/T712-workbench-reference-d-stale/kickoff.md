# 开工确认卡 · T712

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T712（Issue [#540](https://github.com/Nathan3303/nao-fleet/issues/540)） |
| 目标（一句话） | 文档站加「PM 工作台命令」参考页；`workbench stale` 增扫 open D 讨论缺产物/gate 未核；`check` 增快照区 warn-only 提醒。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：范围/AC、派单与验收<br>2. **`rd-infra`**：参考页 + stale/check 小改动 + 回归用例 + 自查<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | `.nao-fleet/tasks/T712-workbench-reference-d-stale/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 目标用例（`--case 94` · check 相关 · `--case 62`）PASS；全量 `npm test` 归发版前 |
| 红线 | 行为只增不改（stale/check 既有输出节与 rc 口径不变）· 不改 `acceptance`/`release`/`draft` · 不改 workflow 定义/角色卡 · 不改历史讨论正文 · 新函数同步 functions.txt（如适用）· 守卫改动带失败演练 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26「按推荐走」= A+B+C；**待拍**：无 |
| 设计类 | 复用现有 workbench/check 约定，无需新设计文档 |
| 发布节奏 | PATCH → 攒批后再发版 |
| 用户确认结论 | **2026-12-26 用户确认「按推荐走」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
