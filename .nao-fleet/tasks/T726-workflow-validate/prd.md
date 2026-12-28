# PRD · 自定义/overlay workflow 契约校验与 tasks workflow --validate

- 任务：**T726**（Issue [#568](https://github.com/Nathan3303/nao-fleet/issues/568)）· 分支 `feat/568-t726` · 类型：feat
- 状态：已定稿 · 更新：2026-12-28 · Owner：PM
- 来源：对话结论（用户「再迭代两个版本」v0.64.0 第 2 单；主线：workflow 与产物契约 / 用户侧扩展）

## TL;DR

- **做什么**：
  1. **已知 gate 词表单源**：定义 workflow gates 可机读识别集合 = `qa-verify.md` / `check` / `docs-build` / `repro` / `regression-test` / `options-and-tradeoffs` / `recommendation` / `open-questions`（与 `workbench acceptance` / `workbench_gates_line` 同源；建议集中定义并由相关处引用/校验，避免两处漂移）。
  2. **扩展 `overlay_validate_workflow` 契约校验**（现有结构校验保持）：
     - 结构错误（check rc=1，validate rc=1）：保留现有解析/缺字段/未知键/未知角色/deliverable/allow_code/重复类型；新增 artifacts/gates 列表重复项报错（如 `重复 gate: <type> · <gate>` / `重复 artifact: …`）、type 名称合法性由 parser 保持；
     - **未知 gate**（不在已知 gate 集合，如拼错 `doc-build`）→ **warn-only 提示**（不改变 check rc；validate rc=0 但输出 ⚠ 警告并列出 type/gate；`tasks workflow <type>` 输出保持原样或末尾附加 ⚠ 行？——要求：不改既有 `tasks workflow <type>` 已通过断言；如加提示放 `--validate` 与 check 即可）；
     - artifacts 不白名单限制（允许项目自定义文件名，如 release-notes-v1.0.0.md），仅校验非空/去重/格式由 parser 保持；未知 artifact 不报错。
  3. **`tasks workflow --validate`**：新增参数（`tasks workflow <类型>` 保持既有行为与输出；`--validate` 接受唯一参数且不与类型混用，混用/多余参数 rc=2 用法错）：
     - 无 overlay/内置合法 → rc=0 输出 `workflow 校验：OK（<N> 类型）`（或等价固定口径，写入参考页/overlay.md 逐字）；有未知 gate → rc=0 且逐条 `⚠ <type> · gate=<gate>：未知 gate（acceptance 将标未核（人工）；已知：<列表>）`；
     - 结构错误 → rc=1 输出错误列表（复用现有错误口径，含 overlay 文件行号/类型）；解析/空文件错误 rc=1；
     - 只读。
  4. **`check`**：保持结构校验失败 rc=1（现有消息不变/更清晰）；新增未知 gate 的 warn-only 摘要行（如 `  ! workflow 未知 gate（warn-only，不计 warn / 不改 rc）：<type> · <gate>（共 N 处）⇒ tasks workflow --validate 看明细`；`-v` 列明细）；无未知 gate 时零输出（不改变既有 check 输出断言/`check: OK` 行）；不计入 warn 计数（与既有 PRD 结构 warn-only 同口径）。
  5. **docs/help/skill**：`apps/document/content/advanced/overlay.md` 增「校验与常见错误」节（`tasks workflow --validate`、check 行为、已知 gates 表/列表、未知 gate=warn-only、重复/缺字段=error、artifacts 自定义文件名说明）；`docs/INSTALL.md` / README（如有 overlay/workflow 提法）补一句；`nao-fleet-customize` SKILL 写入后建议跑 `tasks workflow --validate`；`help.sh` tasks 用法补 `workflow --validate`（保持行数/格式；不破坏现有 help 断言）；参考页如有需要互链。
  6. **用例**：`tests/t4/cases/88-overlay.sh`（或 workflow/overlay 相应用例，主）扩：合法 overlay（含自定义 artifact 与已知 gate）validate rc=0 无警告；未知 gate → validate rc=0 + ⚠ 点名、check rc=0 + warn-only 行（不计 warn/不改 rc）、验收 gates 该 gate 仍 `未核（人工）`；结构错（缺 roles/未知角色/重复 gate/重复 artifact/非法 deliverable）→ validate rc=1 与 check rc=1 + 错误点名；`--validate` 用法错 rc=2；无 overlay 时 `--validate` rc=0；既有 `tasks workflow <type>` 输出不回归；变异自证至少 2 组（去掉未知 gate 判定 ⇒ 夹具不报必红；把未知 gate 当结构错 ⇒ check rc 变 1 必红）。必要时同步 case 06（functions.txt 新函数守恒，当前 375）/ 62 计数。
- **给谁**：自定义/覆盖 workflow 的下游维护者与 PM（写错不再静默或被误当已核）；主线 workflow 契约用户侧可扩展性。
- **成功标准**：合法 workflow 无噪音；未知 gate 在 validate/check 有清晰 warn-only 提示且不阻断；结构错仍 fail loud；既有六类 workflow 与 `tasks workflow <type>` 输出不回归；文档/help/skill 与实现逐字一致；用例 88/06/62/94 + 文档站 + user-view-check 绿。
- **不做什么**：不改内置六类 workflow 定义；不白名单限制 artifacts 文件名；不改 `workbench_gates_line` 判定语义/状态集合；不改 overlay 角色/模板/技能校验；不改角色卡（不 bump）；不改历史任务/讨论/发布说明/product.md；不写文件/不新增外部依赖。

## 五、业务规则

- 已知 gate 集合单源：建议在 `fleet/lib/core.sh` 定义常量/函数（如 `WORKFLOW_KNOWN_GATES` 或 `workflow_known_gates`）供 validate/check（必要时 workbench 文档/测试核对）；实现自定但需保证与 `workbench_gates_line` 支持的 gate 类型一致，并加断言防漂移（测试可 grep 两处或共享函数）。
- 错误/警告输出文案以实现在文档中逐字对齐；check 的 warn-only 不计 warn、不改 rc、无未知 gate 时零输出；`-v` 明细。
- `tasks workflow` 参数处理：`--validate` 为唯一保留字参数，类型名与 `--validate` 混用/`--validate` 多余参数 → 既有用法错 rc=2 口径；`tasks workflow` 无参数保持现状（看现有行为，不回归）。
- 新增函数同步 `.agents/scripts/fleet/functions.txt`（case 06 三向守恒，当前 375）。

## 七、AC

验证接缝候选：`--case 88` + `--case 06` + `--case 62` + `--case 94` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 合法 overlay（自定义 artifact + 已知 gate）或无 overlay，When `tasks workflow --validate`，Then rc=0 无警告；`check` rc=0；现有结构错误（缺 roles/未知角色/非法 deliverable 等）仍 validate/check rc=1 且点名；新增重复 artifact/gate 结构错误 rc=1 点名。

### 异常

- **AC2**：Given workflow（内置/overlay）含未知 gate（如 `doc-build`），When `tasks workflow --validate`，Then rc=0 且 ⚠ 点名 type·gate 与已知列表；When `check`，Then rc=0 且有 warn-only 摘要/明细（不计 warn、不改 `check: OK` 行）；When `workbench acceptance` 该 gate 仍 `未核（人工）`；When `--validate` 与类型混用/多余参数，Then rc=2 用法错；`--case 88` PASS（精确数字），既有 `tasks workflow <type>` 输出不回归。

### 边界

- **AC3**：Given 文档，When 查看 overlay.md / docs/INSTALL / README / help / `nao-fleet-customize`，Then 与实现逐字一致（--validate 输出口径、已知 gate 列表、warn-only vs error、artifacts 自定义说明）；用户视角 `$NAO_SKILLS`；user-view-check rc=0；文档站 build/check:links rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 88` / `--case 06` / `--case 62` / `--case 94` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；变异 ≥2 组通过；functions.txt 守恒；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有 workflow/workbench/check 输出与 rc 口径不回归（只增校验与提示）；PR 正文含「文档同步」节与 `Closes #568`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 随 v0.64.0。
- **回滚**：revert 本 PR（无数据迁移；只读校验增强）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；文案/字段由 RD 按实现对齐并写入文档。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 overlay/workflow 约定。
