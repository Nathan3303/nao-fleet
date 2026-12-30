# 开工确认卡 · T741

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T741（Issue [#599](https://github.com/Nathan3303/nao-fleet/issues/599)） |
| 目标（一句话） | D5 落地 C：把 pstack 的 guard-the-context-window / subtract-before-you-add / laziness-protocol / minimize-reader-load / no-prose 改写进公共口径、机制规程与文档站，并产出一次只读文本审计统计报告。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：改写公共口径/规程/文档站 + 只读统计报告 + 断言 + 自查<br>3. **`qa`**：独立核对 AC1–AC4 与门禁 |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 上下文预算入 `.agents/common/output-format.md` + `role-kernel.md` 短指针；AC2 `engineering-defaults.md` 增「先减后加/最小改动」+「降低读者负载」、`mechanism-evolution.md` 增「agent-facing 文本审计（no-prose 轻量法）」+ 任务目录只读统计报告 `no-prose-audit.md`；AC3 文档站同步 + 署名 + user-view-check/docs build·check:links；AC4 静态断言/受影响用例/门禁（files=139 不变、functions 384 守恒）+ 归档行；所有改编段注明 `参考：pstack（cursor/plugins · <对应 skills>）· 作者 poteto（Lauren Tan）· MIT` |
| 门禁 | `check` rc=0（roles=7 files=139）· `check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `61` / `62` / `75` / `94` / `98` 及触达 PASS；全量归发版前 |
| 红线 | 纯文档/公共口径/规程/文档站/断言/只读统计报告（不改功能代码/脚本/CLI/角色卡 prompts/workflow 定义/workflows.yaml/历史任务/讨论/发布说明/product.md）· 本轮不做全仓 no-prose 清理/删改（只写协议 + 一次只读统计）· 单一出处（细则在 output-format/engineering-defaults/mechanism-evolution，其它只指针）· 不新建独立 pstack skill · 署名/许可按 D5 规范；台账/归档行 PM 合前提交 |
| 待澄清 / 待拍 | **已拍**：用户确认 T739–T741；T741 的 no-prose 只做协议 + 一次小范围只读统计，不直接大改（用户确认「可以」） |
| 设计类 | 不适用：规程/公共口径改写 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2026-12-30 用户确认「可以」（D5 任务列表 T739–T741）** |

## 派单要点

1. **AC1 · 上下文预算（改写自 pstack `principle-guard-the-context-window`）**：
   - `.agents/common/output-format.md` 增一节「上下文预算 / 上下文窗口纪律」（保持精简、无表格）：
     - 大输出、长文件、重复读取、大 fan-out 交给子代理或摘要，主线程只保留结论、证据指针与必要片段；不把原始大 payload/全文件/长日志留在主线程；
     - 读文件先定位行段（与 codegraph/token 纪律一致）；输出保留关键引用（commit/任务号/文件:行）而非整段粘贴；
     - 多阶段任务分阶段控制范围/预算，压缩前先把状态落盘（台账/简报/回执/brief）；
     - 与现有 token 纪律/worker 省 token 纪律（comm-templates）不重复正文，必要时互链指针（若 output-format 已有相关条可整合，不双写）。
   - `.agents/common/role-kernel.md` 加 1 条短指针（保持 ≤~50 行）：上下文预算/大输出交子代理或摘要、主线程留摘要与指针（细则见 output-format.md 上下文预算）。署名 `参考：pstack（cursor/plugins · skills/principle-guard-the-context-window）· 作者 poteto（Lauren Tan）· MIT`。
2. **AC2 · 减法/读者负载 + no-prose 轻量法 + 只读报告**：
   - `.agents/common/engineering-defaults.md` 增两节（简洁、无表格，署名 pstack skills）：
     - **先减后加 / 最小改动（改写自 `principle-subtract-before-you-add` + `principle-laziness-protocol`）**：改前先删死代码/单调用包装/冗余校验/无引用 stub；最小改动解决问题，少行数胜「优雅」；不为假设的边角加 speculative validator/parser/guard/抽象/层；同一决定不重复多处（单源+简单 flag/表）；简化提示词/模板（移除冗余说明与过度模板）；无新内容的引用不保留 stub。
     - **降低读者负载（改写自 `principle-minimize-reader-load`）**：折叠单调用转发层/无第二实现的 adapter/pass-through 方法；缩小可变状态范围（返回值>变更、局部>字段、字段>模块状态、模块>全局；派生而非同步）；不变量在边界命名一次不在每个消费者重复；自测：新读者 30 秒内能答「X 从哪来 / 什么会改 X」；改完若读者负载没下降则回退回。
   - `.agents/skills/mechanism-evolution.md` 增一节「agent-facing 文本审计（no-prose 轻量法，改写自 pstack `no-prose`）」：盘点 `.agents/**` 面向 agent 的文本（common/skills/checklists/templates/prompts 等）；逐条分类：复述代码/类型/配置、可机械强制（lint/check/断言/脚本/测试）、真正需要判断；能结构化的移入机器检查；剩余文本用**删除测试/盲测**证明保留价值（删掉后行为不变即删）；**先出只读报告（字节总量/文件数/候选分类/示例候选），全仓清理必须另立任务并经用户批准**；不得就地删改大段文档；不自动开 PR/改缓存。
   - 产出 `.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md`（只读报告）：统计 `.agents/**` 文本文件数量/总字节/按目录（common/skills/checklists/templates/prompts）分布与总字节；列 5–10 个候选（可删/可结构化/需判断）及理由（基于实际抽样，不编造）；明确仅只读统计、本轮不做清理；脚本/命令口径写清（可复跑）。不改任何 `.agents/**` 文本以“示范清理”。
3. **AC3 · 文档站**：`apps/document/content/advanced/08-maintenance.md`（或 `05-task-runtime.md` 合适节）补简短用户视角说明（上下文预算/先减后加/读者负载/no-prose 轻量审计）；无裸机制路径/无表格/署名 poteto（Lauren Tan）MIT；user-view-check 不报红；docs build/check:links rc=0。
4. **AC4 · 静态断言/测试/门禁**：在 `tests/t4/cases/61-rule-carriers.sh`（或合适处）增断言：output-format 上下文预算关键标记；role-kernel 指针；engineering-defaults 先减后加/读者负载关键标记；mechanism-evolution no-prose 审计关键标记；文档站关键段；署名 poteto/Lauren Tan MIT；如无新增机制文件则 files=139 不变、functions 384 守恒；no-prose-audit.md 在任务目录（不进机制 file 计数）；同步失配断言（06/61/62/75/94/98 等 grep 排查，勿改无关测试）；新增断言可失败演练（摘关键标记/署名必红，回执列变异）。
   自查门禁：`check` rc=0（roles=7 files=139）· `check:agents` rc=0 · docs build/check:links rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `bash tests/t4/run.sh --case 06` / `61` / `62` / `75` / `94` / `98` 及触达 PASS（精确数字）。全量勿跑。
5. 开 Draft PR 到 main（正文含「文档同步」节与 `Closes #599`），回执给 PR 号 + 改动清单 + 门禁数字 + 变异结果 + no-prose 统计摘要。
