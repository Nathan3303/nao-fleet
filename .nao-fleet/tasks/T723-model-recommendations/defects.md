# 缺陷记录 · T723

- 状态：DEF-1 Closed（已复验）· 更新：2026-12-28 · Owner：qa
- 被测：分支 `feat/562-t723` · 提交 `e22458e`

## DEF-1 · 页面称 `roles.models` 键「不是别名」，实现接受别名并归一

- 状态：Closed（New → Fixed `e22458e` → Verify PASS → Closed）· 严重度：轻微 · 优先级：P3
- 环境版本：`feat/562-t723` @ `16248e4`（发现）→ `e22458e`（修复复验）
- 位置：`apps/document/content/reference/model-recommendations.md:32`
- 复现步骤：
  1. 读页面第 32 行：「键写角色 id（…），不是别名。」
  2. 对照 `.agents/scripts/fleet/lib/config.sh:250-253`：`models` 键经 `id="${ALIAS_ROLE[$r]:-$r}"` 解析，`.agents/roles.yaml` 的默认别名（如 `arch`、`uiux`、`infra`）以及 `roles.aliases` 自定义别名都会被归一到角色 id 并接受。
  3. 推演：在 `.nao-fleet/config.yaml` 写 `roles.models.arch: <模型 id>` 会落到 `arch-designer`，不报错。
- 预期：参考手册表述与实现一致（可写「键写角色 id；写别名会被归一到角色 id，但推荐写角色 id」）。
- 实际：绝对化写「不是别名」，与实现行为相反。
- 影响范围：轻微。按文档写角色 id 可用，不会导致配置失败；但作为参考手册构成事实不一致，使用别名的读者会被误导以为会被拒。
- 修复提交：`e22458e`（仅 `model-recommendations.md` 1 行：`键写角色 id（…，推荐）；写别名会被归一到角色 id`）。
- 复验（QA，HEAD=`e22458e`）：`git show --stat e22458e` 仅 1 文件 1 行；页面第 32 行措辞与 `config.sh:250-253` 的 `ALIAS_ROLE` 归一行为一致且不夸大（标注「推荐」写角色 id）；同页扫描「别名/alias」仅此 1 处、无同类遗留；`user-view-check` rc=0（39 文件）· `check` rc=0（roles=7 · files=134）· 文档站 build/check:links rc=0（124 文件）· `--case 06/62/74` PASS。结论：Closed。
