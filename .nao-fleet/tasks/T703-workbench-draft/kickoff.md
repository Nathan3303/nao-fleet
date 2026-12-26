# 开工确认卡 · T703

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T703（Issue [#520](https://github.com/Nathan3303/nao-fleet/issues/520)） |
| 目标（一句话） | workbench 增 `draft` 子命令（issue/kickoff/dispatch 三种只读草稿）+ 发布防呆提示（prep 在缺 node_modules 且 prepack 需 tsc 时提示先 npm ci / --ignore-scripts）与 release skill 同步。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：实现 workbench draft 三子模式 + prep 提示 + help/文档/用例/计数同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5，给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T703-workbench-draft/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 新/受影响用例 rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 纯 stdout 只读（不写文件/不调 gh/不调 intercom/不合并/不打 tag）· 不改既有 acceptance/stale/release verify 输出契约 · 不改角色卡 · 不改 checklists/pm.md G1 计数段 · 不改 prepack 脚本 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-26 选「下一批 A 三件小批次」→ 立项；**待拍**：无 |
| 设计类 | 不适用：CLI 只读子命令 + 文档 |
| 发布节奏 | MINOR → 随下一版本 |
| 用户确认结论 | **2026-12-26 用户选择「A · 三件小批次（推荐）」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
