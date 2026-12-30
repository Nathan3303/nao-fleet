# 开工确认卡 · T740

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T740（Issue [#597](https://github.com/Nathan3303/nao-fleet/issues/597)） |
| 目标（一句话） | D5 落地 B：把 prove-it-works / tdd / sequence-verifiable-units / blast-radius / interrogate 与 refactor 契约&等价证明改写进现有公共内核/检查表/技能/模板/文档站。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：改写内核/检查表/技能/模板/文档站/断言 + 自查<br>3. **`qa`**：独立核对 AC1–AC4 与门禁 |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 prove-it-works/tdd/sequence 入 `.agents/common/role-kernel.md` + `checklists/qa.md`/`pm.md`/`skills/test-design.md`/`templates/task/fix-note.md.example`；AC2 refactor 契约固定/等价证明 + blast-radius + interrogate 入 `skills/nao-fleet-workflow/SKILL.md`、`checklists/architecture-designer.md`、`github-flow.md`/`deliverable-docs.md` 等；AC3 文档站同步 + user-view-check/docs build·check:links；AC4 静态断言/受影响用例/门禁（files=139 不变、functions 384 守恒）+ 归档行；全部改写段注明 `参考：pstack（cursor/plugins · <skills>）· 作者 poteto（Lauren Tan）· MIT`（改写非逐字复制；若逐字引文保留 MIT 声明） |
| 门禁 | `check` rc=0（roles=7 files=139）· `check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `61` / `62` / `75` / `94` / `98` 及触达 PASS；全量归发版前 |
| 红线 | 纯文档/公共内核/检查表/技能/模板/文档站/断言（不改功能代码/脚本/CLI/角色卡 prompts/workflow 定义/workflows.yaml/历史任务/讨论/发布说明/product.md；本轮不发布）· 单一出处（规则正文落一处，其它指针/一行摘要，不双写）· 不新增必填回执/模板字段（fix-note 示例可加条件项不强制）· 不新建独立 pstack skill · 署名/许可按 D5 规范；台账/归档行 PM 合前提交 |
| 待澄清 / 待拍 | **已拍**：用户确认 T739–T741（T739 已合并）；优先并入现有载体；引用署名 poteto/Lauren Tan MIT |
| 设计类 | 不适用：规程/检查表/技能改写 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2026-12-30 用户确认「可以」（D5 任务列表 T739–T741）** |

## 派单要点

1. **AC1 · 真实产物验证 + 小步可验证单元 + 先红后绿（改写自 pstack `principle-prove-it-works` / `tdd` / `principle-sequence-verifiable-units`）**：
   - `.agents/common/role-kernel.md`（公共内核，加 1–2 条/短段，保持精简 ≤~65 行）：
     - 输出/证据：「验证真实产物：跑起来/读实际值/看 diff；代理指标（文件时间、自报、缓存、编译过）不算；能脚本化就脚本化并保留可复看输出；未验证不得写通过/已测试/已核验」。
     - 工作单元：「多步工作拆成每步可验证的小单元，逐单元验证后再继续；失败测试→修复、先减法→改造、先基线→处理」。
     - 与现有未验证不得写通过/回执/门禁数字/`qa_evidence` 不冲突，不重复细则（细则在检查表/技能）。
   - `.agents/checklists/qa.md`：补验证证据核对（真实产物 vs 代理；脚本/实际值/diff；未核如实）；`fix` 先红后绿：有便宜可测路径时先写可失败用例/复现（失败→通过），不便宜/集成重不硬造（标未做与替代验证）；多步交付逐单元验证。
   - `.agents/checklists/pm.md`：验收依据处补「QA 证据须为真实产物验证；自报/编译过/缓存不算；PM 不重复跑但核对证据形态」指针（不复制细则）。
   - `.agents/skills/test-design.md`：补「先写会失败的用例/回归测试（测试行为非实现；可跳过条件）；小步验证顺序（失败测试→修复/先减法→改造/先基线→处理）」；与现有 DDD 分层表/条件适用不冲突。
   - `.agents/templates/task/fix-note.md.example`：加条件项「先红后绿证据（命令+失败输出→通过输出；无便宜测试路径写跳过理由与替代验证）」；不改变既有 fix-note 必填结构（条件项可写 N/A）。
   - 署名：相关新增小节/文件头注明 `参考：pstack（cursor/plugins · skills/principle-prove-it-works、tdd、principle-sequence-verifiable-units）· 作者 poteto（Lauren Tan）· MIT`（按原文改写，不整段照抄）。
2. **AC2 · refactor 行为契约/等价证明 + blast-radius + interrogate**：
   - **refactor**（改写自 pstack `poteto-mode/playbooks/refactoring.md` 思想）：写入 `.agents/skills/nao-fleet-workflow/SKILL.md` 的 refactor / 相关类型说明（或 `workflows.yaml`? **不改 workflows.yaml**）：先固定行为契约（既有测试/characterization/等价夹具），再小步改结构，每步保持契约绿；等价证明（对比旧 vs 新输出/记录基线回放/真实冒烟）；`reader-load` 未下降/无收益则回退；清理死代码/单调用 wrapper 先减后加（指针到 engineering-defaults/机制规程，不重复正文）。如文档站 `05-task-runtime` refactor 段需要同步一句。
   - **blast-radius**（改写自 pstack `blast-radius`）：写入 `.agents/checklists/architecture-designer.md`（及/或 `.agents/skills/arch-patterns.md` 合适处）：影响面分析不止 diff 内——调用方/契约/配置/测试/跨仓消费者；「为什么安全」的关键事实须用真实运行/测试/等价夹具证明，不只写说明；与 `codegraph` 阶梯配合。
   - **interrogate**（改写自 pstack `interrogate`）：写入 `.agents/checklists/qa.md` 或 `deliverable-docs.md` / `.agents/skills/github-flow.md` 的 PR Reviewer/评审段：对抗式复核（换角色/换模型/外视会话均可）；**只保留被真实运行/测试证明的发现**；未证明列观察不阻断；报告不改实现（由对应角色修）；与既有「外视评审」「独立验收」衔接，不强制多模型。
   - 署名同上，注明对应 pstack skills。
3. **AC3 · 文档站**：`apps/document/content/advanced/05-task-runtime.md`（fix/refactor 验证要求、真实产物验证、blast radius/interrogate 评审）与 `08-maintenance.md`（或合适节）补简短用户视角说明（不写裸机制路径；无表格；署名 poteto/Lauren Tan MIT）；`user-view-check` 不报红；docs build/check:links rc=0。
4. **AC4 · 静态断言/测试/门禁**：在 `tests/t4/cases/61-rule-carriers.sh`（或合适处）增断言：role-kernel 含「真实产物/代理指标/可验证单元」关键标记；qa.md/pm.md/test-design/fix-note/nao-fleet-workflow/architecture-designer/github-flow 或 deliverable-docs 相应关键标记与署名；文档站含关键段；如无新增文件则 files=139 不变、functions 384 守恒；同步因文案变化失配的既有断言（06/61/62/75/94/98 等 grep 排查；勿改无关测试）；新增断言需可失败演练（如摘关键标记/署名必红，回执列变异）。
   自查门禁：`check` rc=0（roles=7 files=139）· `check:agents` rc=0 · docs build/check:links rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `bash tests/t4/run.sh --case 06` / `61` / `62` / `75` / `94` / `98` 及触达 PASS（精确数字）。全量勿跑。
5. 开 Draft PR 到 main（正文含「文档同步」节与 `Closes #597`），回执给 PR 号 + 改动清单 + 门禁数字 + 变异结果。
