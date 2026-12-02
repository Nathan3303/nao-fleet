# 开工确认卡 · T612（批次：后端形态自判 + 入口探针误报 + 开工卡角色链）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T612（主线；本批含 T611 / T610）· Issue [#316](https://github.com/Nathan3303/nao-fleet/issues/316) |
| 目标（一句话） | 让 `nao-fleet.sh` 在 `NAO_TERMINAL` 未设时**自己判断**后端介质（`HERDR_ENV` ⇒ TUI；`HC_*` 三件套 + socket 在 ⇒ app；无证据 ⇒ TUI），显式值永远优先、证据冲突仍 fail loud；顺带修掉入口探针两处误报、开工卡「角色链」升级为带职责的二级列表 |
| 角色链 | `pm` → `arch-designer`（ADR 级取舍评审）→ `rd-infra` → `qa`（`uiux-designer` 跳过：无界面/交互/视觉变更）<br>1. **`pm`**：需求转 PRD + AC + 门禁红线，写开工卡并做合并前验收，托管期自行裁定并把理由落台账<br>2. **`arch-designer`**：评审「形态自判」的取舍与证据可信度（猜错代价 = 往错 core 放终端），给出判据边界与是否需要 ADR 的结论<br>3. **`rd-infra`**：按 PRD 改 `term.sh` 自判 + `check` 来源行 + 探针收窄 + 模板两处文本，开 worktree 实现并给可复现自查命令<br>4. **`qa`**：四形态 env 组合 + 冲突态 + 探针双向 + 模板文本，出「命令 → 实测数字 → 未覆盖项 → 放行/不放行」报告 |
| AC 指针 | `docs/T612-auto-backend/prd.md` §七（AC1–AC10：T612 主路径 3 · 异常边界 3 · 设计一致性 4）+ §七「判据实现约束」 |
| 门禁 | `bash .agents/scripts/nao-fleet.sh check` rc=0（`roles=7`，`files=` 如实）· 四形态 env 组合实测 · `grep -cE '^NAO_TERMINAL='` == 1（静态 lint）· 冲突态：stderr 恰 1 行 + rc=2 + `hc ls` 前后一致 · 探针双向证据（误报消除 + 真残留仍报）· 发版前 QA 跑全量 `npm test` + `test:t4:full` |
| 红线 | 不改 `.bashrc`/shell 配置（用户明确拒绝）· 不新增第三形态、不复活 tmux · 不改命令行为与退出码语义 · 不动下游仓（用户：其他仓不动）· 不重写归档 · 不为过 lint 改判定口径 |
| 待澄清 / 待拍 | **已拍（用户 2026-12-01）**：① 要命令自行判断介质、**不要 `.bashrc` 介入**；② 不急；③ 今晚这批 = 本单 · **托管授权**：用户离线，PM 自主决策并落盘裁定，`npm publish` 留给用户 |
| 设计类 | 不适用（CLI 判定逻辑，无界面/交互/视觉规范变更） |
| 发布节奏 | `0.41.0`（MINOR；TUI 默认行为不变，向后兼容） |
| 用户确认结论 | **2026-12-01 用户原话「开工吧，晚间就做这处理这个后端自行判据这一批。我得休息了，你帮我看着，启动无人值守模式」** ⇒ 开工闸门已过（托管：PM 自行裁定并记录，不回问） |

## 变更记录（字段改动只追加，不改原文）

- 无

## 开工确认（PM 2026-12-01 填 · 用户已授权托管）

- **交付物 1 · 自判**（`fleet/lib/term.sh`）：`NAO_TERMINAL="${NAO_TERMINAL:-$(_term_detect_form)}"` + 新函数 `_term_detect_form`（herdr 族 `HERDR_ENV`/`HERDR_SESSION`；app 族 `HC_SCOPE`/`HC_TERMINAL_ID`/`HC_TERMINAL_SOCKET` 且 `[ -S ]`）；无证据返回空由常量区兜底；`herdr` 字面量仍只出现一次。
- **交付物 2 · 冲突守卫扩展**（`term_backend()`）：由「显式 app ∧ `HERDR_ENV=1`」扩为「两族证据并存」均 `exit 2` + 一行 stderr 列出证据名 + 可粘贴修正行。
- **交付物 3 · 可观测**：`check`「生效后端」行区分显式与自判，自判时给证据名。
- **交付物 4 · T611 探针**：`bin/shim/nao-fleet.sh` 的 `entry_probe` 排除 `archive`；命中判据收紧为命令形态（`bash .agents/scripts/nao-fleet.sh` / 行首路径）。
- **交付物 5 · T610 模板**：`checklists/deliverable-docs.md` §十二 + `templates/task-docs/kickoff.md.example` 两处文本。
- **交付物 6 · 文档与用例**：`docs/INSTALL.md`「desktop app 后端」改写 + `README` + `nao-fleet.sh` 顶部 env 表 + `term.sh` 契约注释兑现；用例四组合 + 显式优先负控 + 探针双向。
- **不做**：`.bashrc` 集成 · 第三形态 · 下游仓迁移 · Windows 真机 · 归档重写。
- **验收方式**：QA 逐条勾 AC1–AC10（四形态实测、冲突态 stderr 行数 + rc + `hc ls` 一致、静态 lint、探针双向）+ 门禁数字 + 未覆盖项（真实 app 窗口放置、Windows）。
