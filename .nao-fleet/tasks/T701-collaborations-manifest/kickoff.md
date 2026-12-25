# 开工确认卡 · T701

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T701（Issue [#516](https://github.com/Nathan3303/nao-fleet/issues/516)） |
| 目标（一句话） | 联动仓 manifest 从 `.agents/fleet.yaml` 迁到 `.nao-fleet/collaborations.yaml`（旧路径兼容 + 弃用 warn），并让 PM 可按用户自然语言写入该配置。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：改 manifest 路径解析/兼容/报错文案 + 用例迁移 + skill/文档同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5（新路径/旧路径兼容/并存/非法报错 + 门禁），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T701-collaborations-manifest/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · `--case 39` · `--case 40`（及受影响用例）rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不改 manifest schema / 校验规则 / 放置键语义 · 不改历史冻结文档（docs/adr、prds、reports、releases、tasks-archive）· 不做舰队-仓解耦 · PM 写配置只写 `.nao-fleet/collaborations.yaml`（草案确认后） |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-25「同意联动仓 manifest，名字和位置改到 `.nao-fleet/collaborations.yaml`，用户跟 PM 交流时 PM 写配置」；schema 三问已拍：复数文件名 `collaborations.yaml` · 顶层键保持 `repos:` · 可选字段都加（`version: 1` 默认 1、`description`、`default_branch` 默认 main）；**待拍**：无 |
| 设计类 | 不适用：配置路径 + 文案/文档 |
| 发布节奏 | MINOR（配置路径变更 + 兼容期） |
| 用户确认结论 | **2026-12-25 用户确认「开工」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
