# T717 缺陷台账

## DEF-717-01 · release notes 用户正文含内部术语 `schema:1` / `schema`（违反 AC2，T714 `DEF-714-01` 同类复发）

- 状态：**Open**（New → Open；待 PM 修复后 QA Verify → Closed）
- 严重度：严重
- 优先级：P1（阻塞 v0.62.0 发布放行）
- 发现者 / 归属：qa / pm
- 环境版本：分支 `feat/550-release-v0.62.0` · 发现于 `159dfe8`（2026-12-27）
- 关联 AC：PRD §七 AC2；PRD §五「notes 用户正文不得出现内部文件名/属性名/内部任务号/内部术语（避免 … `schema:1` 等内部实现细节，放技术细节节）」；T714 `DEF-714-01` 先例
- 文件：`.nao-fleet/tasks/T717-release-v0.62.0/release-notes-v0.62.0.md`

**复现步骤**

1. 查看 `release-notes-v0.62.0.md` 中「技术细节（可略过）」之前的用户正文（`## 本次更新` 与 `## ⚠️ 请留意`）。
2. 运行 `awk '/^## 技术细节/{exit} {print}' .nao-fleet/tasks/T717-release-v0.62.0/release-notes-v0.62.0.md | grep -nE 'schema|qa-verify|\.nao-fleet|\.md\b|workbench_|T[0-9]{3}'`。

**预期**：用户正文（`## 本次更新` 与 `## ⚠️ 请留意`，技术细节段之前）不出现内部文件名 / 路径 / 内部函数或属性名 / 内部任务号 / 内部术语；`schema:1` / `schema` 等内部格式细节只出现在「技术细节（可略过）」段（面向用户的命令名 `--json` 与公开 JSON 字段名 `qa_evidence` 可保留）。

**实际（HEAD `159dfe8`）**：

- L8：`（\`qa_evidence\`，schema 仍为 1，向后兼容）`
- L10：`输出单个合法 JSON 对象（schema:1）`
- L17：`新增 JSON 字段向后兼容（schema 仍为 1）`

共 3 行命中 `schema`（其中 1 处字面 `schema:1`）。已满足部分：状态行「待核验」、无表格、标题 `v0.62.0`、内部任务号（T715 等）/ 文件名 / 内部函数名在用户正文 0 命中、内部细节主体在技术细节节。

**影响范围**：发版说明面向用户硬约束违规 ⇒ AC2 FAIL，阻塞 v0.62.0 发布放行（须修复并由 QA 复验后才可 PM 验收/打 tag/npm 发布）。

**修复建议**：将 L8 / L10 / L17 的 `schema` 相关表述改为用户可理解措辞（如「新增字段向后兼容，旧版解析不受影响」），把 `schema` 版本口径（如 schema 仍为 1）下沉到「技术细节（可略过）」段；仅改 notes 文件，不改功能代码/测试/其它文档。

**Verify（待 QA 修复后执行）**：notes 用户正文内部词扫描 0 命中（`schema` / `schema:1` / 内部任务号 / 文件名 / 内部属性名）+ `bash .agents/scripts/nao-fleet.sh check` exit=0 + `bash .agents/scripts/nao-fleet.sh workbench release prep T717` exit=0；全量门禁数字沿用 `159dfe8`（仅 notes 变更，按 T714 复验口径）。
