# 开工确认卡 · T696

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T696（Issue [#504](https://github.com/Nathan3303/nao-fleet/issues/504)） |
| 目标（一句话） | 全量测试结构性提速（runner 并行池 / 热点用例优化），墙钟 ≤ 60% 基线且结果与基线一致、断言不弱化。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：runner 并行/热点优化 + 隔离 + 用例/README 同步 + 自查<br>3. **`qa`**：独立验收 AC1–AC5（全量一次 + 变异 + 兼容选项复跑），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T696-t4-full-speedup/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 全量 `npm run test:t4:full` rc=0（SKIP=0/DEGRADE=0/NOTE=17 白名单）· `--fast` / `--case 06` / `--case 62` / `--list` rc=0 · 文档站 build/check:links 与 user-view-check rc=0（若涉文档站） |
| 红线 | 不改产品脚本/机制行为 · 不放宽或删除断言 · 不改用例编号 · 不改 `test:t4:full` 判定语义 · 不删用例 · 全量套件勿并行跑多份（单次约 35 分钟；提速后按新时间） |
| 待澄清 / 待拍 | **已拍**：用户授权处理方向 7（2026-12-24）+ 无人值守托管；**待拍**：无 |
| 设计类 | 不适用：测试基建 |
| 发布节奏 | PATCH |
| 用户确认结论 | **2026-12-24 用户授权 + 无人值守托管**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
