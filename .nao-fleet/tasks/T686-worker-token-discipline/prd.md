# PRD · worker 省 token 纪律写入派发模板与检查清单

- 任务：**T686**（Issue [#481](https://github.com/Nathan3303/nao-fleet/issues/481)）· 分支 `feat/481-worker-token-discipline` · 类型：feat / 机制约定
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户同意把 T685 用量分析的第 1、2、4 条写进 worker 派单模板/检查清单）

## TL;DR

- **做什么**：把三条 worker 读侧省 token 纪律写进 `.agents/checklists/comm-templates.md`（单源）并在 PM 派发协议给指针。
- **给谁**：所有 worker 角色（rd-fe / rd-be / rd-infra / qa / arch-designer / uiux-designer）与 PM。
- **成功标准**：派发模板带 `省 token：` 行，comm-templates 新增三条纪律；`check`、`check:agents`、契约用例 06 均 rc=0。
- **不做什么**：不改角色卡、不改测试与脚本、不降 reasoning 档位。

## 一、问题证据

- T685 用量分析：rd-infra 工具输出 139k 字符里约 18k 来自整段读大文件与重复/过宽 grep（一次 `grep -rn "\.agents/skills" …` 返回 11.9k 字符，另两次近乎相同的 grep 各 5.8k 字符）；qa 整份读 `check.mjs` / `nao-skill.js` / 全量 diff 约 3.5k token。
- 机制里已有「禁 cat 全文 / 三段阶梯」（codegraph.md），但只针对代码定位，没有覆盖文档阅读、搜索前先看命中面与写入增量这三条通用纪律。
- 反证（不是问题）：worker 并行工具调用、一次写对大文件的实践是对的，不需改。

## 二、目标指标

- comm-templates 覆盖三条 worker 纪律（读 / 搜 / 写）→ 3/3；PM 派发协议含 1 条指针。
- 派发消息模板含 `省 token：` 一行，后续派单可逐字带出。
- 优先级结论：战略筛子通过；MoSCoW = Should；RICE = (Reach 1 × Impact 1 × Confidence 100%) / 0.5 人天 = 2。

## 三、范围 / 非范围

- **范围内**：`.agents/checklists/comm-templates.md` 新增「worker 省 token 纪律（读 / 搜 / 写）」一节 + 派发消息模板加一行 `省 token：`；`.agents/skills/pm-operations.md` §一 派发协议加一行指针。
- **非范围**：不复制到各 worker 角色检查清单或角色卡 —— 理由：正文单源，避免双写漂移；角色卡改动还要 bump version 与广播。
- **非范围**：不改测试、脚本、`check` 探针 —— 理由：本次是纪律文案，契约由现有用例 06 守护。
- **非范围**：不调整 reasoning 档位 / 模型 —— 理由：用户明确不考虑降级。

## 四、用户场景

- **worker**：接单后看派发消息里的 `省 token：` 行，知道读文件先定位取行段、搜索先看命中面、写文件一次到位；回执前读 comm-templates 可查细则。
- **PM**：按派发模板逐字带 `省 token：` 行，不必每次手写解释。
- **页面状态**：纯文档改动，无运行态。

## 五、业务规则

- 三条纪律正文只在 `comm-templates.md` 一处（单源），其他文件只给指针。
- 措辞保持可复制：每条一句话，给出禁止项与替代动作（如「先 `grep -n` / codegraph 定位，再只读行段」）。
- 派发消息模板新增行放在 `作用域+变异：` 之后，不改动已有字段名（`数据通道：` 等三段机判字段逐字保留）。
- 既有回执模板与 `rcpt=—｜…` 形态不动（T585 契约）。

## 六、NFRs

- **可回滚**：两个文档文件改动，单条 revert 可退。
- **零漂移**：新增正文不复制到其他载体；`grep` 可证单源。
- **兼容**：`tests/t4/cases/06-contract-guards.sh` 的 comm-templates 契约断言不回归。
- **可执行**：QA 按 `check` 与用例 06 判。

## 七、AC

验证接缝候选：`bash tests/t4/run.sh 06`（comm-templates 契约用例）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents`（待 QA 确认）。

### 主路径

- **AC1**：Given 打开 `.agents/checklists/comm-templates.md`，When 查看派发模板与新增小节，Then 派发模板含 `省 token：` 一行，且新增「worker 省 token 纪律（读 / 搜 / 写）」三条——读文件先定位再取行段（不整段读/整文件 read/全量 diff）；搜索先 `-l`/`-c` 看命中面再窄化、同轮已查不重复；新文件一次写对、后续用 edit 增量不整体重写。

### 异常

- **AC2**：Given 改动后的 comm-templates，When `bash tests/t4/run.sh 06` 与 `bash .agents/scripts/nao-fleet.sh check`，Then 均 rc=0（三段机判字段、rcpt 形态、契约守卫不回归）。

### 边界

- **AC3**：Given `.agents/skills/pm-operations.md` §一「派发协议」，When 查看，Then 恰含 1 条指针要求派发默认附 `省 token：` 行并指向 comm-templates（不复制三条正文）。

### 负向闭环

- **AC4**：Given 三条纪律措辞（如「新文件一次写对」），When 全 `.agents/` 搜索正文出现次数，Then 只在 comm-templates.md 一处（其他文件仅指针）；若被复制到别处则违规需删。

### 设计一致性

- **AC5**：Given 两个机制文件改动，When `npm run check:agents` 与 `check`，Then rc=0；且未触碰角色卡版本、测试与脚本。

## 八、上线闭环

- **发布节奏**：PATCH —— 理由：机制文档小改，无行为/契约变更。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；全量 `npm test` 归发版前。

## 九、变更治理

- **谁定**：PM；三条纪律措辞改动须同批回看派发模板与指针。
- **怎么改**：新增/修改纪律只改 comm-templates.md 单源；若涉及角色卡行为要求须另立任务并按角色卡版本纪律 bump + 广播。
- **ADR**：不需要 —— 理由：文案约定，无架构取舍。
