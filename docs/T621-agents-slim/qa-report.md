# QA 报告 · T621 AGENTS.md 瘦身（#341）

- 更新：2026-12-03 · Owner：qa · 被测 HEAD 1767a96（复验）

## C · #341 T621 `097fc40` —— **不放行**（case 06 golden 未同步：99 vs 101）

- 体量与内容 ✓：`AGENTS.md` **30 行 / 3657 B**；无角色/流程细则正文（红线每条 1–2 行 + `@.agents/...` 指针）；不含「运行前提」（grep=0）。
- 信息零丢失 ✓：`角色卡版本纪律` → `.agents/README.md:16`（全文：bump version / updated / 广播 + 无「同批订正免 bump」例外）；`npm 发布成功判据` → `.agents/common/release-notes.md:70`（PUT 202 假成功 + 直连 registry + integrity 逐字节）；`全量放最后阶段` → `.agents/common/output-format.md:53`（含「验收轮不跑全量 / 中途需理由」）。
- `.agents/README.md` 25 行：目录总览（prompts/checklists/skills/common/templates/scripts/extensions/roles.yaml）+ 版本纪律全文 + 测试执行口径 ✓。
- 门禁：`check` rc=0 · roles=7 · **files=101**；`--case 53` PASS；**`--case 06` FAIL 2 项**：`CHECK_GOLD_LINE` 仍为 `files=99`，实测首行 `files=101`（新增 `.agents/README.md` + `docs/T621-agents-slim/README.md` 两个文本文件未登记）。属**未同步**（生产输出正确），修 golden 行 + 注释即绿。

