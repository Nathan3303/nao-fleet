# PRD · PM 专属产品交接 SKILL（nao-fleet-product-brief）

- 任务：**T691**（Issue [#493](https://github.com/Nathan3303/nao-fleet/issues/493)）· 分支 `feat/493-pm-product-skill` · 类型：feat
- 状态：待确认 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户提出「增加 PM 专属 SKILL：首次接手项目时收集项目/产品信息、定义产品方向与约束，生成总结性产品文档，为 iteration workflow 提供理论基础」+ ask-me 三项口径已拍）

## TL;DR

- **做什么**：新增 PM 专属随包 skill `nao-fleet-product-brief`：首次接手项目或用户要求更新时，按清单采集项目/产品信息、与用户确认方向与约束，生成 `.nao-fleet/product.md`，并与 AGENTS.md、iteration/feat 流程互链。
- **给谁**：PM（首次接手 / 方向定义 / 产品文档维护）与后续所有迭代任务。
- **成功标准**：skill 可被 pi 自动发现（登记 14→15）；首次执行能产出固定章节的 `.nao-fleet/product.md`；信息缺口先问不编造；文档站/README/测试计数/PM 卡同步，门禁全绿。
- **不做什么**：不自动填造产品信息；不做多文件产品体系；不改 workflow 判定规则。

## 一、问题证据

- 项目级上下文只有 `AGENTS.md`（项目属性 + 工程红线，PM 维护），没有产品层事实（定位 / 用户 / 目标 / 非目标 / 方向）的单一权威。
- iteration（D 型）与 feat PRD 缺上位依据：PM 每次从对话重建产品理解，方向类问题（「这个方向要不要做」）没有可引用的基准文档。
- `.nao-fleet/` 目前只有任务层（task-idx / tasks / discussions / epics），没有项目级产品文档；随包 7 个 NaoFleet 自有 skill 中也没有「产品交接」这一环。
- 反证（不是问题）：`nao-fleet-customize` 管配置/角色/workflow，`pm-to-spec` 管单需求 PRD，都不覆盖「项目级产品基线」。

## 二、目标指标

- 首次接手产出率：新项目 PM 按 skill 产出 `.nao-fleet/product.md` 1 份，固定章节 9/9 齐（空项写「待确认」）。
- 随包技能登记：14 → 15（`package.json pi.skills`、测试用例 02、文档站 `/skills`、README 计数一致）。
- 互链：AGENTS.md 模板指针 1 处、`nao-fleet-workflow` 入口指针 1 处、PM 卡触发指针 1 处。
- 优先级结论：战略筛子通过（直接服务迭代质量）；MoSCoW = Must（用户直接提出）；RICE = (Reach 1 × Impact 3 × Confidence 100%) / 1 人天 = 3。

## 三、范围 / 非范围

- **范围内**：
  - 新增 `.agents/skills/nao-fleet-product-brief/SKILL.md`（触发条件、采集清单、与用户确认规则、产出结构、更新规则、边界）。
  - 新增模板 `.agents/templates/project/product.md.example`。
  - 登记与计数同步：`package.json` 的 `pi.skills`（+1）、`tests/t4/cases/02`（14→15 及名称断言）、文档站 `skills.md`（计数与条目）、`README.md` 相关列表、`.agents/skills/README.md` 如涉及。
  - PM 角色卡 `.agents/prompts/product-manager.md` 加 1 行触发指针（bump `version` + `updated` + intercom 广播 `card product-manager v<N+1>`）。
  - `nao-fleet-workflow` skill 与 `.agents/templates/project/AGENTS.md.example` 各加 1 处互链指针。
- **非范围**：不在 `init` 时自动生成 product.md —— 理由：产品方向必须来自 PM 与用户确认，不能自动造。
- **非范围**：不改 workflow 判定规则 / 任务台账结构 / 既有 14 个 skill 正文 —— 理由：只新增一环与指针。
- **非范围**：不做多份产品文档体系（只 1 份 `.nao-fleet/product.md`）—— 理由：单一权威，避免双源。

## 四、用户场景

- **首次接手**：用户拉起舰队说「开始做这个项目」→ PM 发现无 `.nao-fleet/product.md` → 加载 skill：先读仓内事实（AGENTS.md / README / docs / task-idx / 近期 Issue）→ 缺口按 grill 规则向用户提问（一轮 ≤3 问）→ 给草案 → 用户确认后落盘。
- **关键路径**：采集（证据优先）→ 提问（缺口）→ 草案（展示给用户）→ 确认 → 落盘 + 变更记录 → 互链指针。
- **用户主动更新**：用户说「改一下产品方向」→ 给 diff 草案 → 确认后落盘 + 变更记录一行。
- **后续迭代**：PM 做 iteration / feat 时先读 `.nao-fleet/product.md` 作为理论基础（指针引用，不复制）。
- **状态清单**：product.md 存在 / 不存在两种态；不存在且信息缺口 → 提问态（不落盘）。

## 五、业务规则

- **触发**：PM 接手项目且 `.nao-fleet/product.md` 不存在，或用户要求更新/重定义产品方向时加载该 skill。
- **证据优先**：先读仓库事实；缺口才向用户提问（按 PM 卡 §一·bis B：一轮 ≤3 问，问完给结论；用户说「你定」按默认可被推翻）；不猜测、不编造。
- **产出固定章节**（列表承载，不用表格，≤120 行）：一句话定位 / 问题与目标用户 / 目标与成功指标 / 范围与非目标 / 产品约束与红线 / 现状能力 / 方向与优先级 / 待决问题 / 事实源与指针 / 变更记录；空项写「待确认」。
- **更新**：用户要求更新时先给草案 diff，确认后才落盘，并在「变更记录」追加一行（日期 · 改了什么 · 谁同意的）；未确认不改文件。
- **互链**：product.md 存在时，AGENTS.md 指针区有一行指向它（`.nao-fleet/product.md`）；`nao-fleet-workflow` 入口提示「若存在先读」；指针不复制正文。

## 六、NFRs

- **可回滚**：新增 skill/模板 + 指针，单条 revert 可退。
- **零编造**：未确认内容标「待确认」，事实需可追溯（引用路径）。
- **兼容**：技能登记 14→15 与测试/文档计数同步；`check`、`check:agents`、文档站 `build`/`check:links`、`user-view-check` 保持 rc=0。
- **可测**：tests/t4/cases/02 计数断言；文档站页数/条目可 grep。

## 七、AC

验证接缝候选：`bash tests/t4/run.sh --case 02`（技能登记 15）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents` + 文档站 `build`/`check:links` + `node apps/user-view-check/check.mjs`（待 QA 确认）。

### 主路径

- **AC1**：Given 新项目（无 `.nao-fleet/product.md`），When PM 加载 `nao-fleet-product-brief` 按清单执行，Then 产出 `.nao-fleet/product.md` 含全部固定章节（空项写「待确认」），正文为列表无表格、≤120 行，事实可追溯到仓内证据路径。

### 异常

- **AC2**：Given 仓库无产品信息且用户未给方向，When 执行 skill，Then skill 要求先向用户提问（一轮 ≤3 问）并暂停落盘，不得编造方向或用户。

### 边界

- **AC3**：Given 已有 `.nao-fleet/product.md` 且用户要求更新，When 执行，Then 先展示草案 diff，确认后才落盘，并在变更记录追加一行（日期 + 改动 + 确认人）；未确认不改文件。

### 负向闭环

- **AC4**：Given 技能登记与计数，When 检查 `package.json pi.skills`、`tests/t4/cases/02`、文档站 `skills.md`、`README.md`、`.agents/skills/README.md`，Then 总数 15 与条目一致、无遗留旧计数 14 漏改；PM 卡 `version` 已 bump 且 `updated` 更新、广播留痕 1 条。

### 设计一致性

- **AC5**：Given 改动后仓库，When 跑 `bash .agents/scripts/nao-fleet.sh check` · `npm run check:agents` · `bash tests/t4/run.sh --case 02`（及 06/62 若受影响）· 文档站 `build` / `check:links` · `node apps/user-view-check/check.mjs`，Then 均 rc=0；AGENTS 模板与 `nao-fleet-workflow` 各 1 处互链指针（不复制正文）。

## 八、上线闭环

- **发布节奏**：MINOR（新增随包 skill）→ 随下一版本发布。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；全量 `npm test` 归发版前。

## 九、变更治理

- **谁定**：PM；产品文档内容由 PM 与用户确认后落盘。
- **怎么改**：新增 skill 必须同步 `package.json pi.skills`、用例 02 计数、文档站 `/skills` 页与 README；改 PM 卡必须 bump version + updated + 广播。
- **ADR**：不需要 —— 理由：新增一个技能与指针，无架构取舍。
