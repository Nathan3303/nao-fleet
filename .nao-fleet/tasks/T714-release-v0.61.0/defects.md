# T714 缺陷台账

## DEF-714-01 · release notes 用户正文含文件名 / 内部属性名（违反发版说明硬约束，AC2）

| 字段 | 内容 |
| :--- | :--- |
| 状态 | **Closed**（Open → Fixed → Verify → Closed） |
| 严重度 | 严重 |
| 优先级 | P1（阻塞 v0.61.0 发布放行） |
| 发现者 / 归属 | qa / pm |
| 环境版本 | 分支 `feat/544-release-v0.61.0` · 发现于 `c6627c5` · 修复于 `258da16` · 复验 2026-12-27 |
| 关联 AC | PRD §七 AC2；PRD §五「用户正文不写内部任务号/文件名/属性名」；`@.agents/common/release-notes.md` §一.2 |

**复现步骤**

1. 查看 `.nao-fleet/tasks/T714-release-v0.61.0/release-notes-v0.61.0.md` 第 1–28 行（「技术细节（可略过）」段之前的用户正文）。
2. 核对文件名 / 内部属性名 / 内部术语。

**预期**：用户正文（技术细节段之前；状态行元数据除外）不出现文件名、内部属性名、内部术语；需要保留的内部细节统一下沉「技术细节（可略过）」段。

**实际（HEAD `c6627c5`）**：

- L10：`notes.md` / `research.md`（文件名）、`open` / `decided` / `dropped`（内部状态值）、`gate`（内部术语）
- L13：`task-idx.md`（文件名）、`warn-only`（内部术语）
- L14：`workflow.txt`（文件名）
- L20：`release-notes-v<版本>.md`（文件名）、`- 状态：待核验`（内部属性行）
- L8：`schema:1`（内部字段名；与 CLI 旗标相邻，建议下沉）

**已满足部分**：状态行「待核验」、无表格、无内部任务编号（T 编号仅在技术细节段）、正文最前有「本次更新」、覆盖 T712/T713 可见变化。

**影响范围**：发版说明面向用户的硬约束违规 ⇒ AC2 FAIL，阻塞 v0.61.0 发布放行。

**修复建议**：改写为不含内部文件名 / 属性名的用户措辞，或将文件名与判定口径移入「技术细节（可略过）」段（保留用户能理解的「未完成讨论 / 发布说明回填提醒」后果描述）。

**修复（PM `258da16`，仅改 notes 文件）**

- `release-notes-v0.61.0.md`：本次更新 / ⚠️ 请留意段改写为面向用户的措辞（去掉 `notes.md` / `research.md` / `open` / `decided` / `dropped` / `gate` / `task-idx.md` / `warn-only` / `workflow.txt` / `release-notes-v*` / `- 状态：待核验` / `schema:1` 等）；内部实现口径移入「技术细节（可略过）」段。
- `git show --stat 258da16`：`1 file changed, 12 insertions(+), 10 deletions(-)`，仅 notes 文件；代码/其它文件未动。

**Verify（QA 独立复验 2026-12-27，HEAD `258da16`）**

- notes 用户正文（技术细节段之前，状态行元数据除外）逐项扫描：无内部编号 / 文件名 / 内部属性名 / 内部术语（`awk` 扫描 0 命中；`workflow` 仅作功能名「workflow 契约」出现）；无表格（`^|` = 0）；状态仍「待核验」；标题 `v0.61.0`；覆盖 T712/T713 可见变化。
- `bash .agents/scripts/nao-fleet.sh check` → exit=0（`check: OK · roles=7 · files=130`）
- `bash .agents/scripts/nao-fleet.sh workbench release prep T714` → exit=0（发版说明段：状态待核验 / 无表格 / 标题 v0.61.0，无告警；门禁解析 PASS=85 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17）
- 全量 `test:t4:full` 数字沿用 `c6627c5`（85/85 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 17/17 · 墙钟 902s）；`258da16` 仅改 notes，未重跑全量。
- 结论：缺陷清零，关闭。
