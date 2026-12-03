# QA 报告 · T620 角色卡预算 300（#339）

- 更新：2026-12-03 · Owner：qa · 被测 HEAD 84f5895（复验）

## B · #339 T620 `b9d30bd` —— **不放行**（1 处文档数字错，1 行可修）

- `check -v` 基线行：`· 卡预算基线：最大 product-manager.md 188 行 / 阈值 300 行（62.6%）`；`== 常驻角色卡（阈值 300 行…）` ✓（百分比按 300 算：188×1000/300=626→62.6）。
- 常量：`core.sh:29 CARD_MAX_LINES=300`，全 `.agents/scripts` **仅此 1 处赋值**（check.sh 只引用）✓。
- **文档不一致（未过）**：`docs/ARCHITECTURE.md:41` 写「7 张角色卡（**63–198** 行）」；实测 7 张 = 63（infra）… **188**（product-manager），`check -v` 也报最大 188。区间上界 198 与实测不符（应 63–188）。`docs/INSTALL.md:208` 默认 300 ✓。
- 承重变异 ✓：副本 `CARD_MAX_LINES=300`→`200` ⇒ `--case 06` **E1 FAIL**（`期望=300 实际=200`）；同段「阈值取自常量 200 / 占比 94.0%」随实测自适应，说明断言非抄死值。
- 历史 fixtures：`git diff --name-only <base>..HEAD -- tests/t4/fixtures/` = **空** ✓。

