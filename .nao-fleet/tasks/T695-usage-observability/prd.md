# PRD · 用量可观测深化：预算告警、历史汇总与收尾写入接入

- 任务：**T695**（Issue [#502](https://github.com/Nathan3303/nao-fleet/issues/502)）· 分支 `feat/502-usage-observability` · 类型：feat
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「处理所有已记观察和未启动的方向列表中的 6/7/8 三项」；无人值守托管）

## TL;DR

- **做什么**：在已有 `usage` 命令上补：① `NAO_USAGE_WARN_COST` 预算告警；② `--write` 同时写机读 `token-usage.json`；③ `usage --history` 跨任务汇总；④ 把 `usage --write` 接进 PM 验收/收尾文档；⑤ README/文档站同步 + 新用例。
- **给谁**：PM（任务成本记账/告警/趋势）、维护者与用户（文档可见）。
- **成功标准**：三条命令行为各态可测（阈值三态 / 幂等 / 空集与坏文件）；文档接入条目齐全、G1 计数不破；门禁与新用例 rc=0。
- **不做什么**：不改会话 JSONL 结构；不改既有 `usage` 输出默认语义；不联网。

## 一、问题证据

- `usage` 命令（T687）已能按任务汇总 token/cost 并 `--write` 写 `token-usage.md`，但：没有预算阈值提醒；只写 markdown 不便于跨任务机读汇总；没有跨任务趋势视图；PM 验收/归档文档未写「何时跑 usage --write」。
- T685 用量分析原为手工统计，T687 后仍未进入流程；成本可观测只「能查」没「自动+告警+趋势」。
- 反证（不是问题）：`usage` 的计费口径（cost.total + 各 token 字段）与 fail loud 已正确，无需重做。

## 二、目标指标

- 预算告警：超阈 1 行 stderr 提示、未超静默、非法阈值 rc=2 三态可测。
- 历史汇总：`usage --history` 能对已写入任务目录的 `token-usage.json` 汇总（行级 + 合计），空集与坏文件分别可辨。
- 流程接入：PM 文档含 1 条「验收通过前/合并前跑 `usage <编号> --write`」条目；文档站/README 各同步 1 处。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 1 人天 = 2。

## 三、范围 / 非范围

- **范围内**：`.agents/scripts/fleet/lib/sessions.sh`（`cmd_usage` 扩展：告警 / JSON 落盘 / `--history`）· `help.sh`（usage 自篇新选项）· 新 t4 用例（建议 93）· `.agents/checklists/pm.md` 与 `.agents/skills/pm-operations.md` 接入条目 · `README.md` 与 `apps/document/content/advanced/05-task-runtime.md` 同步 · 计数断言（06/62/92 等若受影响同步）。
- **非范围**：不改 Pi 会话记录结构/不改 provider 逻辑 —— 理由：只读聚合。
- **非范围**：不做跨仓/跨机汇总 —— 理由：单仓文件落盘先做。
- **非范围**：不改角色卡 —— 理由：清单/手册足够。

## 四、用户场景

- **PM 收尾**：验收通过前跑 `nao-fleet.sh usage T695 --write` → 任务目录得到 `token-usage.md` + `token-usage.json`（重复跑内容不变不重写）。
- **PM 看趋势**：`nao-fleet.sh usage --history`（或 `--json`）看各任务成本与合计。
- **超预算**：设 `NAO_USAGE_WARN_COST=0.2` 跑 usage 超阈时 stderr 一行告警，仍正常输出、rc=0。
- **异常**：阈值非法 ⇒ rc=2 点名；历史目录里坏 JSON ⇒ 点名文件 rc=1；无历史 ⇒ 提示 + rc=0。

## 五、业务规则

- **预算告警**：环境变量 `NAO_USAGE_WARN_COST`（非负数字，USD）。合计 cost > 阈值 ⇒ stderr 恰 1 行告警（含阈值与合计），stdout 正常输出、rc 不变（0）；未超 ⇒ 无告警；非法值 ⇒ stderr 提示 + rc=2。
- **`--write`**：同时写任务目录 `token-usage.md`（沿用现行格式）与 `token-usage.json`（与 `--json` 同源 schema，含任务号/生成时间/口径/分角色/合计）；内容不变不重写（幂等）。
- **`--history`**：读 `.nao-fleet/tasks/*/token-usage.json` 汇总：每任务一行（任务号/calls/cost）+ 合计行；`--json` 输出机读结构；无文件 ⇒ 提示「暂无历史记录」rc=0；任一 JSON 坏/缺字段 ⇒ 点名文件 rc=1（不静默跳过）。
- **流程接入**：`checklists/pm.md` 收尾/验收核对处加 1 条：「验收通过前跑 `nao-fleet.sh usage <编号> --write`（有活动会话时）把用量落任务目录」；`pm-operations.md` §五 交付归档加一句指针；G1 清单计数（`完整 N 项` 段）不破。
- 文档同步：`README.md` 与 `docs 05-task-runtime.md` 的 usage 小节补 `--history` 与 `NAO_USAGE_WARN_COST` 说明（用户视角路径）。

## 六、NFRs

- **离线**：不联网。
- **可回滚**：脚本 + 用例 + 文档，单条 revert 可退。
- **确定性**：同输入同输出（`--write` 内容不变不重写）；JSON 合法可解析。
- **兼容**：`usage` 既有选项行为不变；`FLEET_COMMANDS` 计数不变（usage 已有）；相关断言契约同步。

## 七、AC

验证接缝候选：新增 `tests/t4/cases/93`（夹具 JSONL + 临时任务目录）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务与 `usage <任务号> --write`，When 运行，Then 任务目录生成 `token-usage.md` 与合法 `token-usage.json`（与 `--json` 同源字段/数值）；连跑 2 次内容不变不重写（mtime/md5 相同）。

### 异常

- **AC2**：Given `NAO_USAGE_WARN_COST` 三态，When 运行 usage，Then 超阈 ⇒ stderr 恰 1 行告警且 stdout/rc=0 正常；未超 ⇒ 无告警；非法值 ⇒ stderr 提示 + rc=2。

### 边界

- **AC3**：Given `usage --history`，When 仓内已有 token-usage.json（夹具）⇒ 每任务行 + 合计行（`--json` 合法）；无文件 ⇒ 提示 + rc=0；任一坏 JSON ⇒ 点名文件 + rc=1。

### 负向闭环

- **AC4**：Given PM 文档接入改动，When 查看 `checklists/pm.md` 与 `pm-operations.md` §五，Then 含 1 条「验收通过前跑 usage <编号> --write」条目（含数字与判定），且 G1 计数不破（check 零提示）；文档站/README 各 1 处同步且 user-view-check 不报红。

### 设计一致性

- **AC5**：Given 改动后仓库，When `check` / `check:agents` / `--case 93`（新）/ `--case 92`（usage 旧用例）/ `--case 06` / `--case 62` / 文档站 `build`、`check:links` / `user-view-check`，Then 均 rc=0；既有 `usage` 选项输出不变。

## 八、上线闭环

- **发布节奏**：MINOR（usage 新能力）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM。
- **怎么改**：改 `usage` 选项/字段须同步 help 自篇 + 用例 + 文档；改清单条目须保持 G1 计数。
- **ADR**：不需要 —— 理由：读侧聚合命令扩展，无架构取舍。
