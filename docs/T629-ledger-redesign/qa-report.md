# T629 · Issue #354 独立验收报告（QA）

- 任务：T629 / Issue #354 · 分支 `feat/354-ledger-redesign` · HEAD `d854661`（= `origin/feat/354-ledger-redesign`）· Draft PR #355
- 结论：**不放行** —— 全量门禁红（P0）+ `tasks` 证据层缺字段（P1，正好落在断电主场景）

## 一、范围 / 不测

- 范围：`tasks status` / `tasks status <号>` / `tasks stale` 的 stdout 与退出码 · 严格解析 · git 证据层五态 · AC1–AC12 · 只读性 · 变异自证 · `check` rc 纪律。
- 不测：AC2 的「断电后按五步实操并回填台账」（需真实断电演练，不可机判，只验文档面）；观察表 14 行迁移（PRD §三 非范围）；`check` 探针改硬错误（本批禁改）。

## 二、环境与命令（均为我实跑）

- 环境 + 全量：HEAD `d854661`（工作区另有 2 项**既有**未提交：`docs/tasks-state.md` 改动、`docs/T628-…/` 未跟踪，非本次产生、未被我触碰）。`npm test`（首跑 FAIL ⇒ `--case 06` 单跑复现 ⇒ 二次全量；两次断言集逐字相同）；目标用例 `--case 54/62/67`；回归 `--case 13/19/20/21`；`check -v`；真仓 `tasks status` / `status T629` / `status T000` / `stale`。夹具自建于临时目录：仓根用 `git rev-parse --show-toplevel` 取，台账走 `NAO_TASKS_STATE` 默认相对路径 `docs/tasks-state.md`；左移复现用 `git clone` 后仅剩远端 ref 的仓（无绝对家目录路径）。

## 三、结果数字

| 项 | 结果 |
| :--- | :--- |
| `npm test`（run1，32m25s） | rc=**1** · 用例 56（55 PASS / 1 FAIL）· 断言 3539 PASS / **5 FAIL** · SKIP=1 · DEGRADE=0 · NOTE=17（全白名单命中） |
| `npm test`（run2，29m05s） | rc=**1** · 同上逐字一致（非抖动） |
| `--case 06` 单跑 | rc=**1** · `RESULT: FAIL (5 项断言未过)` · 复现 2/2 |
| `--case 54 / 62 / 67` | rc=0 / rc=0 / rc=0 · 断言 31 / 163 / 78 全 PASS |
| `--case 13 / 19 / 20 / 21` | rc=0 ×4 · 断言 16 / 60 / 109 / 104 全 PASS |
| `check -v` | rc=0 · `✓ 台账：活批次 14 个 · 归档锚点 140 个 · 结构齐` · 无 `! 台账` warn · 无「指针触发」点名 |

- 失败面：全部集中在用例 06（契约守护），5 条断言；其余 55 例 PASS。`--case 67` 全绿**不等于** AC1 成立（见 D2：该例只在「本地 + 远端同名分支都存在」的拓扑断言「最后：」）。
- RD 已报 vs 我实跑：以下每条结论均来自我实跑；RD 回执未当证据（M2 变异自证见 §五）。

## 四、AC 逐条结论

| AC | 结论 | 依据（我实跑） |
| :--- | :--- | :--- |
| AC1 | **不过** | 双 ref 拓扑过（手动夹具：5 字段 + ahead 3 + 最后提交 + `工作区：—`）；**remote-only（断电新 PM 主场景）不过**，见 D2 |
| AC2 | 过（文档面） | `pm-operations.md` 战况重建恰 5 步，含 `stale` / `status <任务号>` / 「三态之一」；实操部分不可机判（不测项） |
| AC3 | 过 | 自建夹具删一列：`docs/tasks-state.md:13: 看板行列数 4 ≠ 5`、stdout 空、rc=1（不吐半截） |
| AC4 | 过 | 自建非 git 目录：台账 + 看板照常、`证据层：不可用（非 git 仓）`、rc=0 |
| AC5 | 过 | 未 fetch 夹具：`未 fetch` + `可能过期` + ahead 用本地 ref；`tasks.sh` 静态零 `fetch/pull/ls-remote`；黑洞 origin 未被访问 |
| AC6 | 过 | 自建旧 6 列表头：rc=1 + 「旧 6 列…需按 5 列看板迁移」+ 不崩；M2 变异后转绿（§五） |
| AC7 | 过 | 自建重复行：`docs/tasks-state.md:14: 任务号重复：T629（出现 2 次）`、rc=1 |
| AC8 | 过 | 真仓造 `refs/remotes/origin/feat/t9999-qa-probe`（本地 ref，不 push）⇒ 单独一段点名 + rc=1；删 ref 后 rc=0 |
| AC9 | 过 | 自建缺失分支：`! 账实不符（分支缺失）… 以 git 为准改台账`、status rc=0；stale 同项 rc=1 |
| AC10 | 过（判据有缺口 D4） | 表头常量仓内 1 处（`core.sh`）+ `tasks.sh`/`check.sh` 均读常量 + §十一 正文 + 模板同步 |
| AC11 | 过 | `cases/67` 覆盖 AC1–AC9 各组（78 断言）；`check` rc=0 且探针仍 warn-only（`check.sh` diff 只改判据内容，未改 rc 路径） |
| AC12 | 过 | `pm-operations.md` §一 push 半句带触发条件（断电 / 会话全灭）；`check -v` G-B 未点名 |

## 五、缺陷

| ID | 严重度 | 标题 | 复现 | 状态 |
| :--- | :--- | :--- | :--- | :--- |
| D1 | 阻塞(P0) | 全量门禁红：用例 06 五条断言 | `npm test`（2/2 一致）或 `--case 06` | Open |
| D2 | 严重(P1) | 证据层空字段左移 ⇒ AC1「最后提交时间与 subject」在主场景丢失 / 伪「未 push … 个提交」 | 临时仓 `git clone` 后仅远端 ref（本地无同名分支）⇒ `tasks status` | Open |
| D3 | 轻微(P3) | `tasks status <未知号>` 文案不成句：`台账无 T000 行（看板 有 行）` | 真仓 `tasks status T000` | Open |
| D4 | 观察(P2) | AC10 判据弱于声明：未断言「仓内仅 1 处正文」 | — | Open |

D1（4 类 5 条，Owner：rd-infra）：
1. `T567-A` 函数登记守恒：期望 264 / 实际 280，`tasks_parse_ledger @ fleet/lib/tasks.sh` 等新函数未进清单（另一条「并集 == 264」同因）。
2. `P2④` / `P2-1③` golden `check: OK · roles=7 · files=99`，实际 `files=100`（新增模块未同步结构计数）。
3. `P2③` 静态纪律：`tests/t4/cases/67-ledger-tasks.sh:50` 在探针块外 `env -u NAO_TERMINAL` ⇒ 违反「默认值探针块外 0 处 unset」。

D2（作用域 = `tasks_print_branch_evidence` / `tasks_stale` 读 `tasks_ref_evidence` 的 `IFS=$'\t' read`）：
- 根因：`unpushed` 为空时制表符属 IFS 空白 ⇒ 字段左移一格，`last` 被挤进 `unpushed`、`last` 留空。承重：`cases/67` 补一条 remote-only 断言，现状必红、修复后必绿（我在夹具上已验证现状红）。
- 实测 A（本地 + 远端同名分支）：`origin/feat/354-x · ahead 3` + `最后：…wip(354): step 3` ✔
- 实测 B（remote-only，断电新 PM）：`… ahead 4 · 未 push <sha> <date> <subject> 个提交`，**无 `最后：`** ✘
- 实测 C（local-only / 未 fetch）：有 `仅本地` + `ahead 2`，**无 `最后：`** ✘；真仓 AC8 探针行同样落到 `最后 —`。
- 影响：AC1 的目标场景（断电后新 PM 只 fetch 不 checkout）恰好命中；`cases/67` 未覆盖该拓扑（判据缺口，同记 D4 面）。

## 六、只读性与反向发现（硬证据）

- 只读：跑 `tasks status` / `status T629` / `status T000` / `stale` 前后 —— `git status --porcelain` 逐字相同；689 个 tracked 文件 md5 全同；台账与 `tasks.sh` md5 相同。测试全程亦未改任何 tracked 文件（HEAD 仍 `d854661`）。
- 反向发现：真仓造 `refs/remotes/origin/feat/t9999-qa-probe` ⇒ `stale` 单列该分支 + `结论：账实不符 1 项（rc=1）`；删 ref 后 `refs/remotes/origin/*` 与造前逐字一致，`stale` 回 rc=0。
- 五态 wired：非 git / 无 origin / 未 fetch / 0 个 `feat/*` / 分支 0 提交 —— `cases/67` 各一条断言（78 断言全 PASS）+ 我自建夹具复验 AC4 / AC5，均不崩。

## 七、未覆盖与风险

- 未覆盖：AC2 实操（不可机判）；remote-only / local-only 拓扑无断言（D2 判据缺口）；`test:t4:full` 严格轴（`T4_REQUIRE_FULL=1`）本轮未单独跑（PM 指定 `npm test` 口径）。视觉 / UI 不适用（纯 CLI + markdown）。
- 风险：D2 不修则发布后断电复盘会给出「未 push <sha> 个提交」的假证据（比无输出更危险）；D1 不修则后续任何 PR 验收都被同一 5 条断言挡住。

## 八、发布建议

**不放行**。修完 D1（门禁 4 类）与 D2（空字段左移 + 补 remote-only/local-only 断言）后由 QA 在最终 HEAD 重跑全量；D3 同批顺手修。只修 D1 不足以放行。
