# QA 报告 · T619 引用结构优化（#338）

- 更新：2026-12-03 · Owner：qa · 被测 HEAD a21bae9

## A · #338 T619 `a21bae9` —— **放行**

- 技能两形态：`.agents/skills/README.md:14` 有「## 两种形态（别混）」，判据可执行（目录式 = 登记 `pi.skills` 才自动发现；扁平 = 参考文档靠卡内指针；含选择口径）。
- 清单登记：`package.json` `pi.skills` 含 `./.agents/skills/user-guide-writing/SKILL.md`（9 条中 1 条）；`pi skills list` 的 Skills 段可见 `user-guide-writing`（10 个可加载）。
- 悬空引用注释：`ensure.sh:335` / `manifest.sh:296` 各一行「`.agents/fleet.yaml` 是**项目侧文件（目标仓提供），机制包内不存在 —— 不是悬空引用**」；该两文件 diff 仅 +1 注释行，逻辑零改动（`fleet.yaml` 未新增）。
- PM 卡导航：`product-manager.md:97「## 五·bis、阶段导航」`存在；3 个触发 bullet 覆盖 6 个阶段入口（接需求/立项 · 写 PRD/判优先级 · 派单 · 验收 · 发布 · 用户离线），末行明写「本节只做导航，不承载规则」；抽查 §六 同样只留闸门名 + 指针，无规则正文复制。
- 门禁：`check` rc=0 · roles=7 · **files=100**；`--case 02` PASS（断言 9：`pi.skills` 9 / 路径 9 / 包注册 9）· `06` PASS（golden 100）· `53` PASS · `54` PASS。

