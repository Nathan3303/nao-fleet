# 开工确认卡 · T755

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T755（Issue [#627](https://github.com/Nathan3303/nao-fleet/issues/627)） |
| 目标（一句话） | 收口 T753 观察：同步 `test-engineer.md`（qa 卡）24/66 旧视觉验收禁令措辞，bump qa v22→v23 + updated 2027-01-01，PM 验收后广播 `card qa v23`；同步测试与 product 卡版本事实。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/验收/验收后广播 `card qa v23`/归档行随 PR<br>2. **`rd-infra`**：改 qa 卡 + tests 断言/变异 + product.md 卡版本事实（+必要计数）；开 PR（`Closes #627`）+ 合并<br>3. **`qa`**：独立静态验收 AC1–AC3 + 目标门禁 |
| AC 指针 | ——（chore 无 prd；AC 见下）<br>**AC1 qa 卡**：`.agents/prompts/test-engineer.md`（现 86 行 v22 updated 2026-12-30）24/66 旧禁令措辞改为 T753 口径：允许/鼓励 Playwright/`webapp-testing`/项目工具无头截图作为自检与独立评审证据；像素/token diff 仅 baseline/参考回归不作审美唯一裁判；按硬阻断/质量维度/截图矩阵/独立评审核对，无证据/无看图按 BR4 降级标「未验证实际视觉/未核」不得假通过；用户验收清单仍须产出（可异步抽检）。保留其余职责/红线/文案；version 22→23，updated `2027-01-01`，≤100 行。不改其它角色卡。<br>**AC2 测试与基线**：`tests/t4/cases/61-rule-carriers.sh` 角色卡期望表/相关断言同步 qa v23 updated 2027-01-01；补/改 T755 静态断言（qa 卡无旧禁令串、含截图证据/降级/用户清单/新口径关键标记、行数/版本）+ ≥1 组变异（恢复旧禁令或版本未 bump 必红+还原）；保留既有 T745–T754 断言/变异有效；`.nao-fleet/product.md` 角色卡事实段同步 qa 版本 v23/updated 2027-01-01（保持 10 章/无表格/≤120 行；已发布版本仍 0.68.0；是否追加变更记录 1 行按既有口径最小，确认人 用户确认 2027-01-01）；`check` rc=0（roles=7 files=145）· `check:agents` rc=0 · case 06/61/98/42 等触及 PASS；files=145/functions=384/例数 87 不变。<br>**AC3 范围/广播**：仅改 `test-engineer.md` + tests（61/98 触及）+ product.md + 任务目录/task-idx；不改其它卡/技能/模板/检查表/文档站/scripts/bin/roles/workflows/package/版本/历史/发布说明；不发布/不跑全量；PM 验收后广播 `card qa v23（摘要）`（RD 不自行广播）；归档行/快照 PM 合前提交。 |
| 门禁 | `check` rc=0（roles=7 · files=145）· `npm run check:agents` rc=0 · `--case 61` / `--case 06` / `--case 98` / `--case 42`（及触及）PASS · 不跑全量/不发布 |
| 红线 | 不改其它角色卡/机制/代码/脚本/模板/检查表/文档站/README/docs/INSTALL/product 其它段/版本号；不发布；RD 不广播；不跑全量；qa 卡只做旧措辞同步不做全卡重写 |
| 用户确认结论 | **2027-01-01 用户确认 T753+T754 立即做、T755/T756 后置；本单为 T753 观察项收口（发版前），不涉及 T755/T756 后置功能项；UIUX 保持 qwen 观察** |

## 变更记录（字段改动只追加，不改原文）

- 无
