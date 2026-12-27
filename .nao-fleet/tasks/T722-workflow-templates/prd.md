# PRD · Workflow 产物模板统一与 tasks brief 模板指针

- 任务：**T722**（Issue [#560](https://github.com/Nathan3303/nao-fleet/issues/560)）· 分支 `feat/560-t722` · 类型：feat
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户确认任务清单 T720–T723；主线：workflow 与产物契约）

## TL;DR

- **做什么**：
  1. **补齐/对齐 workflow 产物模板**（`.agents/templates/`，风格与既有 kickoff/prd 模板一致，纯 Markdown 骨架 + 填写提示，无真实数据/无敏感路径，用户视角可用 `$NAO_SKILLS` 引用）：
     - `.agents/templates/task/qa-verify.md.example`（新增）：按现行 QA 报告结构（标题/状态·Owner/被测分支+提交+PR/指针/派单范围/测试计划/分层对齐/数据通道/结论/① 跑了什么命令（逐字）/② 实测数字/③ 逐 AC 结论/④ 未覆盖项与理由·放行/不放行），**含 T721 canonical 门禁行** `- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0`（并注明按本任务 workflow gates 保留适用项，不适用写 `na`）与「被测：分支 `…` · 提交 `<sha>`」格式提示（对齐 `qa_evidence` 解析）。
     - `.agents/templates/task/fix-note.md.example`（新增）：fix 任务产物：现象/复现（指向 repro）/根因/改动点（文件列表）/为何不改别处/回归证据/回滚与影响面。
     - `.agents/templates/task/repro.md.example`（新增）：复现记录：预期 vs 实际/环境/步骤或命令与真实输出/前置数据；说明 fix 的 gate `repro` 要求任务目录有 `repro.*` 文件。
     - 既有 `.agents/templates/task/kickoff.md.example`、`prd.md.example`、discussion `notes.md.example`/`research.md.example`：核对与六类 workflow artifacts/gates 一致（不重写正文；只做必要脚注/指针，不大改）。
     - 可选：在模板或 `templates/README`?（不强制新增文件；如加须保持简洁）。
  2. **`tasks brief` 增「模板与门禁」段**（`tasks_brief_render`，追加在现有输出末尾，不改既有段逐字）：
     - 标题 `## 模板与门禁`；
     - `- 工作流：<type|未声明>`；若声明：`- 必交产物：<a1> / <a2> …`、`- 门禁：<g1> · <g2> …`；未声明/未知类型：`- 工作流：未声明（旧口径：kickoff.md / prd.md；可在任务目录写 workflow.txt 声明 feat/fix/iteration/docs/chore/refactor）` + 既有产物行；
     - `- 模板：` 每个产物/gate 对应模板指针（`$NAO_SKILLS/.agents/templates/task/…example`；固定映射：kickoff.md→task/kickoff.md.example、prd.md→task/prd.md.example、qa-verify.md→task/qa-verify.md.example、fix-note.md→task/fix-note.md.example、repro→task/repro.md.example、notes.md→discussion/notes.md.example、research.md→discussion/research.md.example；未知项不列/标「无模板」）；若映射文件不存在 ⇒ 标 `缺模板（…）` 而非静默（测试/守卫）；无模板时不输出空分隔；
     - brief 退出码/缺失文件校验逻辑不变（仍只强制启动期产物）；未知/未声明兼容旧口径。
  3. **checklists 与模板互相对齐**（只加指针/一句，不复制模板正文）：
     - `.agents/checklists/qa.md`：QA 报告按 `qa-verify.md.example` 结构，门禁行用 canonical 行（T721 口径已有则对齐）；
     - `.agents/checklists/rd-infra.md`：fix/交付产物模板指针（fix-note/repro/qa-verify 按 workflow）；
     - `.agents/checklists/deliverable-docs.md`：产物模板目录指针（task / discussion）；
     - `.agents/skills/task-completion.md` 如有产物清单可补同指针（单一出处）。
  4. **文档同步**：`apps/document/content/reference/workbench.md`（`tasks brief` 的「模板与门禁」段说明/示例，若 brief 在此页）；`05-task-runtime.md`（brief 输出示例/模板目录清单）；`README.md` 若提 brief 则补一句；文档站 `/skills` 页无需计数变化（模板不算技能）。
- **给谁**：交付角色（照模板交产物，不再抄旧任务）、QA（报告结构统一 + canonical 门禁行）、PM（brief 一眼看必交产物/门禁/模板）、下游用户仓。
- **成功标准**：新增 3 个模板 + `tasks brief` 对六类 workflow 均输出正确「模板与门禁」段与模板指针；未声明/未知类型兼容旧口径；既有 brief 输出段逐字不回归；模板含 canonical 门禁行与 `qa_evidence` 提交格式；用例 81/94/95/62/06 + 文档站 + user-view-check 绿。
- **不做什么**：不改 workflow 定义（`workflows.yaml`）；不改 check 判定/门禁解析逻辑（T721 已定）；不改角色卡（不 bump）；不改历史任务/讨论/发布说明/product.md；不写文件/不新增外部依赖；模板不放真实项目/绝对路径。

## 五、业务规则

- 模板文件命名固定 `<artifact>.md.example`（repro 特殊为 `repro.md.example`，gate 名 `repro` 映射之）；模板引用方式：文档与 brief 指针统一 `$NAO_SKILLS/.agents/templates/...`（不假设用户仓有 `.agents/` 副本）。
- brief 新增段追加在末尾（既有版本输出逐字不变，除末尾新增段）；只在 `TASKS_LAYOUT=nao-fleet` 正常路径生效；出错/缺文件/无权限行为不变。
- 模板自身需通过 `user-view-check`（不写裸机制路径；示例命令/commit 用占位 `<sha>` 等）与文档站 build/check:links（如页面引用）；不新增表格（按 deliverable-docs 默认；模板可含列表/代码块）。
- 若新增函数同步 `.agents/scripts/fleet/functions.txt`（case 06 守恒）。
- 变异/失败演练至少 2 组：brief 去掉模板段/模板指针 → 用例 81 必红；模板缺 canonical 门禁行或 qa-verify 模板去除 → 断言必红。

## 七、AC

验证接缝候选：`--case 81` + `--case 94` + `--case 95` + `--case 62` + `--case 06` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 模板目录，When 检查，Then 新增 `qa-verify.md.example`（含 canonical `- 门禁结果：…` 行与「被测…提交 `<sha>`」提示）、`fix-note.md.example`、`repro.md.example` 齐全；与既有 kickoff/prd/discussion 模板一起覆盖六类 workflow 的 artifacts 与 gates 映射；无真实数据/裸绝对路径；user-view-check rc=0。

### 异常

- **AC2**：Given `tasks brief <任务号>`：声明的各 workflow（feat/fix/iteration/docs/chore/refactor 夹具）→ 输出末尾含 `## 模板与门禁`、工作流类型、必交产物、门禁、各模板指针且指针文件真实存在；未声明/未知类型 → 旧口径提示 + 既有产物指针（不崩）；既有输出段逐字不回归；`--case 81` PASS（精确数字）；`--case 94/95/62/06` 不回归。

### 边界

- **AC3**：Given checklists/docs：qa/rd-infra/deliverable-docs 与模板互链（只加指针）；参考页/05-task-runtime/README 与 brief 实际输出逐字一致；用户视角 `$NAO_SKILLS`；文档站 build/check:links rc=0；user-view-check rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 81` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；变异 ≥2 组通过；functions.txt 守恒；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有 brief 输出段/契约不回归（仅末尾新增段）；不改 workflows.yaml/check/角色卡；PR 正文含「文档同步」节与 `Closes #560`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 随 T724 v0.63.0。
- **回滚**：revert 本 PR（模板/文档与 brief 渲染段）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；模板/字段细节由 RD 按实现对齐并写入参考页。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 workflow 产物契约约定。
