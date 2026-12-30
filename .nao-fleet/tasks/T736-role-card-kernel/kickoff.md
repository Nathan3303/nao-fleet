# 开工确认卡 · T736

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T736（Issue [#589](https://github.com/Nathan3303/nao-fleet/issues/589)） |
| 目标（一句话） | 角色卡内核优化：公共协作内核单源 + 7 卡接入、栈解耦、反模式、去重瘦身、版本 bump/广播、断言与文档同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD 口径/派单/验收/归档<br>2. **`rd-infra`**：内核/7 卡/技能默认口径/断言/文档 + 广播 + 自查<br>3. **`qa`**：独立核对 AC1–AC5（含行数/规则不丢/栈解耦/静态断言）+ 门禁 |
| AC 指针 | `.nao-fleet/tasks/T736-role-card-kernel/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0（含常驻角色卡 frontmatter/指针豁免/行数阈值）· `check:agents` rc=0 · 文档站 build/check:links rc=0 · `user-view-check` rc=0 · 目标用例（`--case 06` / `17` / `61` / `73` / `75` / `98` 及触达）PASS；全量归发版前 |
| 红线 | 本轮不发布（不改 package.json 版本、不建发版任务）· 不改功能源码/脚本/CLI/测试框架（只加静态断言与同步失配断言）· 不改 workflow 定义/taste 功能/历史任务/讨论/发布说明/product.md · 不丢角色红线/Gate/交互约束/发布治理（移出的内容必须在 skills/checklists 有唯一落点）· 不引入 persona/图标/JSON context-manager/领域泛化 KPI · 不硬编码模型/tools · 新增 common 文件同步 files 138→139/case06 golden；functions 守恒（若变同步） |
| 待澄清 / 待拍 | **已拍**：单任务；公共内核方案 A（新增 `.agents/common/role-kernel.md`）；行数预算非 PM ≤100 / PM ≤180；允许改默认口径技能（engineering-defaults、backend/frontend-ddd-details、test-design 等适用口径） |
| 设计类 | 不适用：角色卡/协议/提示词内核优化 |
| 发布节奏 | 本轮不发布（待后续用户决定） |
| 用户确认结论 | **2026-12-30 用户确认开工（单任务 / 方案 A / 预算 / 允许改技能口径）** |

## 变更记录（字段改动只追加，不改原文）

- 无
