# 开工确认卡 · T757

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T757（Issue [#631](https://github.com/Nathan3303/nao-fleet/issues/631)） |
| 目标（一句话） | 收口内容审计发现：补 `templates/README.md` 的 `nao-fleet/` 索引（含无引用的 epic.md.example，不删模板）；修 `ensure.sh` start 下一步旧路径（按 layout 输出 `.nao-fleet/task-idx.md` / legacy `docs/tasks-state.md`）；更新 `pm-routing.md` 旧 `docs/prds` 口径；同步 case68/61 断言与变异。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/验收/归档行随 PR<br>2. **`rd-infra`**：代码/模板 README/技能/测试改动 + fix-note + Draft PR（`Closes #631`）+ 合并<br>3. **`qa`**：独立验收 AC1–AC4 + 目标门禁/变异 |
| AC 指针 | ——（fix 无 prd；AC 见下）<br>**AC1 模板索引**：`.agents/templates/README.md` 补 `nao-fleet/` 分类节（落点 `.nao-fleet/`，列出 `brief.md.example`、`config.yaml.example`、`deps.md.example`、`epic.md.example`、`notes.md.example`、`README.md.example`、`task-archive.md.example`、`task-idx.md.example`，说明用途/何时用；`epic.md.example` 不再无引用；不删除模板、文件数不变 145）。<br>**AC2 start 下一步路径**：`.agents/scripts/fleet/lib/ensure.sh` 684/690 行不再写死 `docs/tasks-state.md`；按当前任务层 layout 输出当前台账（新布局 `.nao-fleet/task-idx.md`，legacy `docs/tasks-state.md`；可用 `TASKS_LAYOUT`/`TASKS_STATE` 相对化）；`tests/t4/cases/68-start-command.sh` 适配（新布局期望 `.nao-fleet/task-idx.md`；如易加 legacy 夹具可加一断言）；补/保持其他相关引用不破；不改变 start 其它行为/提示语义。<br>**AC3 pm-routing 旧路径**：`.agents/skills/pm-routing.md:24` 「读 `docs/prds` / `docs/adr` / `.nao-fleet/task-idx.md`」改为当前决策留痕口径（如 `.nao-fleet/tasks/`（PRD/ADR/设计/报告）· `.nao-fleet/task-idx.md` 讨论/任务索引 · 项目既有决策文档如 `docs/adr/` 按需；不写成必须旧路径）；其它历史/legacy 说明不误改。<br>**AC4 测试/门禁/范围**：`tests/t4/cases/61-rule-carriers.sh`（或触及静态 case）补 T757 断言（templates README 含 nao-fleet 节+epic 行；pm-routing 不再含 `docs/prds`；ensure.sh 含按 layout 输出逻辑/无旧写死串）+ 变异（删 README epic 行 / 恢复旧 path / 恢复旧写死串 必红+还原）；case68 PASS；case06 files=145/functions=384/例数 87 不变（ensure.sh 无新函数则 functions.txt 不变；如有新函数须同步 functions.txt 与计数，尽量用内联变量不新增函数）；`check` rc=0（roles=7 files=145）· `check:agents` rc=0 · `--case 68` / `61` / `06` / `42` / `98`（触及）PASS；不跑全量；不发布。<br>**范围**：仅 `.agents/scripts/fleet/lib/ensure.sh`、`.agents/skills/pm-routing.md`、`.agents/templates/README.md` + tests（68/61 及必要触及）+ `.nao-fleet/tasks/T757-*`/task-idx；不改角色卡/其它技能/其它模板/文档站/product/版本/历史任务/legacy 兼容说明；不发布 |
| 门禁 | `check` rc=0（roles=7 · files=145）· `npm run check:agents` rc=0 · `--case 68` / `61` / `06` / `42` / `98`（触及）PASS · 不跑全量/不发布 |
| 红线 | 只改允许文件；不删 epic 模板；不改 legacy/历史说明；不改角色卡/其它脚本逻辑/文档站/product/版本；不发布；不跑全量；不新增代码依赖/函数（如需函数同步 functions.txt） |
| 用户确认结论 | **2027-01-01 用户「检查一下有没有无引用的段落或内容，修剪分支」**（分支已修剪完成；本单收口发现的内容问题） |

## 变更记录（字段改动只追加，不改原文）

- 无
