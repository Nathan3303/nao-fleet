# 开工确认卡 · T629（台账改造：断电 / 会话全灭后的战况重建）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T629（Issue [#354](https://github.com/Nathan3303/nao-fleet/issues/354)） |
| 目标（一句话） | 台账收成单副本窄看板 + 新增只读命令 `nao-fleet tasks`，把 git 当进度证据读出来，让断电后新开的 PM 一条命令就知道断在哪。 |
| 角色链 | `pm` → `rd-infra` → `qa`（不派 `arch-designer` / `uiux-designer`：纯 shell 只读命令 + 文档，无架构选型与界面变更）<br>1. **`pm`**：PRD / 台账收窄 / `deliverable-docs.md` §十一 与模板 / 验收<br>2. **`rd-infra`**：`fleet/lib/tasks.sh`（解析 + 正向反向 git 证据 + 严格报错）+ `tests/t4/cases/` + `check` 探针 warn-only<br>3. **`qa`**：独立验收（目标用例 + 全量 + 放行结论） |
| AC 指针 | `docs/T629-ledger-redesign/prd.md` §七（AC1–AC12） |
| 门禁 | `check` rc=0 · 目标用例 `tests/t4/cases/`（严格解析负控必须红）· 全量 `npm test` 归 QA · `tasks stale` 在真仓退出码 0 · G-B 指针闸不点名 |
| 红线 | 不改 `check` 的 rc 纪律（探针保持 warn-only）· 不碰 `docs/tasks-archive.md` · 不引入网络调用（禁自动 fetch）· 不碰 `core.sh` 的 `NAO_UPDATE_MSG` · 不碰 T628 的文档 |
| 待澄清 / 待拍 | **已拍**：2026-12-03 A′ 字段 + A″ 读取器；**已拍**：2026-12-03 严格解析（不可解析行 ⇒ 点名 + 非 0）；**待拍**：无 |
| 设计类 | 不适用（纯 CLI 输出与 markdown 表，无界面 / 交互 / 视觉变更） |
| 发布节奏 | MINOR（0.43.0 → 0.44.0）—— 新增 `tasks` 命令 + 台账表结构变更，属能力新增 |
| 用户确认结论 | **2026-12-03 用户「开工 629」**（含开工闸门：现在开工；开场前置 = `check` rc=0，已复核） |

## 变更记录（字段改动只追加，不改原文）

- 2026-12-03 · 「用户确认结论」由「待确认」回填为开工；「任务号」补 Issue #354 · 用户拍板
