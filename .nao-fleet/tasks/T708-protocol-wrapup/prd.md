# PRD · 协议与工作流收尾：D 讨论补全 + 发布/模板统一 + Onboarding 串联

- 任务：**T708**（Issue [#531](https://github.com/Nathan3303/nao-fleet/issues/531)）· 分支 `feat/531-protocol-wrapup` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：用户 2026-12-26 选「1+2+3」（可继续项清单）

## TL;DR

- **做什么**：① 给 iteration/D 讨论补模板与可检查（`notes.md`/`research.md` 模板；`workbench acceptance D<编号>` 按 iteration 的 artifacts/gates 核对，三条 gate 用关键字判定）；② 发布/模板统一（release skill 补 `workbench release prep/verify` 流程句；QA 门禁数字机读口径写进 QA 清单；`workbench draft` 按 workflow 类型提示是否免 `prd.md`）；③ Onboarding 串联（`init → check → product-brief → 首任务` 写进入口 skill + 文档站 + README）。
- **给谁**：PM（D 讨论也有契约可核、发布有流程指引、draft 按类型提示）；新用户（知道第一次接手该按什么顺序做）。
- **成功标准**：D 模板存在并可被 acceptance D3 检查（artifacts/gates 状态正确）；发布/QA/draft 三项口径落地；Onboarding 三处文案一致；门禁与用例 rc=0。
- **不做什么**：不改 workflows.yaml 定义；不改角色卡；不改任务台账结构；不自动写文件/不执行门禁；不把 D1–D3 旧文档改写历史（只新增模板与检查，不改旧 discussion 内容）。

## 一、问题证据

- D1–D3 只有 `notes.md`（`research.md` 从未落过）；`iteration` workflow 定义了 artifacts `[notes.md, research.md]` 与三条 gates（options-and-tradeoffs / recommendation / open-questions），但 workbench 不认识 D 编号、三条 gate 恒为「未核（人工）」。
- `nao-fleet-release/SKILL.md` 未提 `workbench release prep/verify`（新命令已存在但流程没写）；QA 报告门禁数字靠关键字匹配，写法不统一时易变「未核」；`workbench draft` 只带类型行，没有「docs/chore 免 9 模块 PRD」的提示。
- 新用户第一次接手不知道顺序：`init` 之后有 `check`、`product-brief`（`.nao-fleet/product.md`）与首任务三步，但没有一条明示路径串起来。

## 二、目标指标

- D 讨论模板：新增 `.agents/templates/discussion/notes.md.example` 与 `research.md.example`（固定章节：notes 背景/候选选项/倾向/决策/未决；research 结论摘要/来源/适配三栏/未检索到）。
- `workbench acceptance D<编号>`：识别 `.nao-fleet/discussions/D<编号>-*/`；按 iteration 的 artifacts（`notes.md`/`research.md` 存在 ✅/❌）与 gates（见 §五）输出契约节；未找到目录 ⇒ 明确提示 rc=0。
- QA 门禁数字机读口径写入 `checklists/qa.md`（1 条格式约定）；release skill 补 1 段 workbench 流程；draft 按类型输出是否免 prd。
- Onboarding：入口 skill（`nao-fleet/SKILL.md`）、文档站（`quickstart/` 相关页）、`README.md` 各 1 处同口径路径。

## 三、范围 / 非范围

- **范围内**：模板 2 个（`.agents/templates/discussion/`）；`workbench.sh`（D 编号支持 + iteration gate 关键字映射 + draft prd 提示）；`nao-fleet-workflow/SKILL.md`、`deliverable-docs.md §十`（discussion 模板指针/骨架）、`checklists/qa.md`（门禁数字口径）、`nao-fleet-release/SKILL.md`（workbench 流程句）、`nao-fleet/SKILL.md` + 文档站 + README（Onboarding）；用例（94/96 或新 98）与计数同步。
- **非范围**：不改 D1–D3 历史内容（只新增模板与检查）；不改 workflows.yaml 定义；不改角色卡；不改 acceptance T 编号既有行为；不改 tasks 台账结构。

## 四、用户场景

- **PM 写 D 讨论**：用模板起 `notes.md`/`research.md`；`workbench acceptance D3` 能看 artifacts 与三条 gate 状态（D3 notes 有选项/倾向/未决关键字 ⇒ 可 ✅）。
- **发布者**：读 release skill 知道发布前跑 `workbench release prep`、发布后跑 `workbench release verify` 并回填。
- **QA**：报告门禁数字按统一格式写（`<命令> → exit=<n>`），workbench 稳定解析。
- **新用户**：从 README/文档站/入口 skill 都能看到「装完 → 体检 → 首次产品交接 → 第一个任务」的顺序。

## 五、业务规则

- **D 编号 acceptance**：`workbench acceptance D<n>` 在 `.nao-fleet/discussions/` 找 `D<n>-*` 目录（前缀匹配 `D<数字>-`）；按 iteration workflow 契约输出：`类型：iteration`（固定）、artifacts `notes.md`/`research.md` ✅/❌、gates 状态（按 B 规则关键字）；未找到目录 ⇒ 输出「未找到讨论目录 D<n>」rc=0；不改变既有 T 编号行为。
- **iteration gate 关键字规则**（读 `notes.md` 文本，大小写不敏感）：
  - `options-and-tradeoffs` ⇒ 含「选项」或「options」段落/字样 ⇒ ✅ / 无 ⇒ 未核（人工）
  - `recommendation` ⇒ 含「倾向」或「推荐」或「决策」/`recommendation` ⇒ ✅ / 无 ⇒ 未核（人工）
  - `open-questions` ⇒ 含「未决」或「待决」或 `open questions` ⇒ ✅ / 无 ⇒ 未核（人工）
  - 其它未知 gate 仍 未核（人工）。
- **QA 门禁数字口径**：`checklists/qa.md` 增一条：QA 报告门禁行统一写成 `<命令> → exit=<n>`（可带计数）；workbench 的 check/docs-build 解析按此关键字（已有）——不改解析器语义除非必要（按最小改动）。
- **release skill**：`nao-fleet-release/SKILL.md` 流程节补「发版前 `workbench release prep <任务号>`、发布后 `workbench release verify <版本号>` 核验并回填（未核不写已核验）；干净目录发布先 `npm ci` 或 `--ignore-scripts`」。
- **draft 提示**：`workbench draft issue|kickoff|dispatch <任务号>` 当任务声明了合法 workflow 类型且其 artifacts 不含 `prd.md`（docs/chore）时，契约提示加一行「本类型免 prd.md（9 模块 PRD 不适用）」；含 prd.md 的类型不加或标明需要 prd。
- **Onboarding 文案**（三处同口径，用户视角路径）：`npx nao-fleet init`（或已有仓跳过）→ `.pi/nao-fleet.sh check` rc=0 → `ensure pm` 后对 PM 说「开始做这个项目」触发 `nao-fleet-product-brief` 产 `.nao-fleet/product.md` → 提第一个需求（PM 按 `nao-fleet-workflow` 选类型，任务目录可有 `workflow.txt`）。路径用 `$NAO_SKILLS` 口径，不假设用户仓有 `.agents/` 机制副本。

## 六、NFRs

- **离线只读**：workbench 不变（不联网不写文件）；文档改动不改变构建产物语义。
- **兼容**：T 编号 acceptance 既有输出/rc 不变；D1–D3 文件不改；新增模板不改变既有 templates 索引（如有索引需登记）。
- **可测**：夹具 discussions 目录 + notes 关键字组合；draft 两类型夹具；断言 stdout 行与 rc。
- **可回滚**：单条 revert。

## 七、AC

验证接缝候选：扩展用例 94/96（或新增 98）+ `check` + `check:agents` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 模板目录有 `notes.md.example`/`research.md.example`（含固定章节骨架）；Given 夹具 `.nao-fleet/discussions/D3-x/notes.md`（含选项/倾向/未决关键字，无 research.md），When `workbench acceptance D3`，Then 输出 `类型：iteration`、artifacts `notes.md ✅ / research.md ❌`、gates `options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅`，rc=0；缺关键字的夹具对应 gate 为「未核（人工）」；不存在的 D99 ⇒ 明确提示 rc=0。

### 异常

- **AC2**：Given 未知 gate 名（自定义 workflow gate）或 iteration 文本缺关键字，When acceptance，Then 对应 gate 输出「未核（人工）」，不得写成 ✅；T 编号 acceptance 既有 7 节/artifacts/gates 行为不回归。

### 边界

- **AC3**：Given 发布/模板三项：release skill 含 workbench prep/verify 流程句；`checklists/qa.md` 含门禁数字机读口径条目；`workbench draft kickoff <docs 类型任务>` 输出含「本类型免 prd.md（9 模块 PRD 不适用）」、feat 类型不含该句或标明需 prd；各自可 grep/断言。

### 负向闭环

- **AC4**：Given Onboarding 三处（入口 skill `nao-fleet/SKILL.md`、文档站相关页、README），When 查看，Then 均含 `init → check → product-brief（product.md）→ 首任务` 的同口径路径句（不复制正文长文），且 user-view-check 不报红；D1–D3 历史文件未改（diff 可证）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `bash .agents/scripts/nao-fleet.sh check` · `npm run check:agents` · 新/受影响用例（94/96/98 等）· `--case 06/62` · 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；只读自证（acceptance/draft 前后 `git status` 空）；未改 workflows.yaml 与角色卡。

## 八、上线闭环

- **发布节奏**：MINOR（workbench D 支持 + 模板 + 文档）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM。
- **怎么改**：D 契约规则/gate 关键字改动须同步 `nao-fleet-workflow` skill + 模板 + 用例；QA 门禁格式变更须同步 qa 清单与 workbench 解析。
- **ADR**：不需要 —— 理由：模板/只读检查/文档串联，无架构取舍。
