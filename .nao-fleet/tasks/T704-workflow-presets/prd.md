# PRD · 补齐 workflow 预设（docs / chore / refactor）

- 任务：**T704**（Issue [#523](https://github.com/Nathan3303/nao-fleet/issues/523)）· 分支 `feat/523-workflow-presets` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：用户 2026-12-26「同意，按你建议规划任务并完成」（建议 A+B 第一批）

## TL;DR

- **做什么**：在 `.agents/workflows.yaml` 增加 3 个内置 workflow：`docs`（纯文档/站点内容）· `chore`（维护/发布准备/清账）· `refactor`（结构改造不改行为）；同步 `nao-fleet-workflow` skill、文档（README/文档站）、校验与用例。
- **给谁**：PM（选型时有贴合的类型，不再把文档/发布/清账硬套 feat 9 模块 PRD）；RD/QA（按类型核对产物/门禁）。
- **成功标准**：三预设存在且通过 `check`/用例校验；skill 选型规则覆盖三类；文档同步；`--case 91` 等更新；门禁 rc=0。
- **不做什么**：不改现有 feat/fix/iteration 定义；不实现 workflow 自动执行/编排（那是 T705 的「可检查」）；不改交付物归档结构。

## 一、问题证据

- `workflows.yaml` 目前只有 `feat` / `fix` / `iteration`。本轮大量纯文档任务（T684–T688/T694/T699 文档部分）、发布准备（T689/T697/T702）、清账/迁移（T701/T703）都被迫按 feat 走全量 9 模块 PRD 与 QA 门禁；类型与任务实质不匹配。
- 缺「不改行为的结构改造」类型（refactor 需强调既有用例回归、无行为变更自证）。

## 二、目标指标

- 内置 workflow 类型：3 → 6（+`docs` / `chore` / `refactor`）。
- `nao-fleet-workflow` 选型规则覆盖新三类的判据；overlay 可覆盖/新增仍有效。
- 文档站/README 中对内置 workflow 的列举同步为 6 类（用户视角）。

## 三、范围 / 非范围

- **范围内**：`.agents/workflows.yaml` 三预设；`.agents/skills/nao-fleet-workflow/SKILL.md` 选型规则/检查；文档（`README.md`、文档站相关页、`docs/INSTALL.md` 若有列举）；相关测试（`tests/t4/cases/91-workflow-presets.sh` 等，按契约同步断言/计数）；`check` 校验逻辑如有硬编码类型清单则同步。
- **非范围**：不改 feat/fix/iteration 字段；不实现 workflow 门禁自动检查（T705）；不改任务台账结构/状态值域；不改角色卡。
- **非范围**：不改交付物归档结构/模板体系（任务目录仍按现有约定）。

## 四、用户场景

- **PM 选型**：纯文档/文档站内容 ⇒ `docs`；维护/发布准备/配置迁移/清账 ⇒ `chore`；只改结构不改行为 ⇒ `refactor`；其余仍 `feat` / `fix` / `iteration`。
- **下游用户仓**：overlay `workflow.yaml` 可覆盖/新增类型的行为不变，新预设同样可被覆盖。

## 五、业务规则（三预设定义）

- **`docs`**：description「纯文档/文案/文档站内容（不含产品代码行为变更）」；deliverable `T`；allow_code `true`（文档站配置/校验脚本按需）；roles `[pm, rd-infra, qa]`；artifacts `[kickoff.md, qa-verify.md]`（免 9 模块 PRD）；gates `[qa-verify.md, check, docs-build]`。
- **`chore`**：description「维护/发布准备/配置迁移/台账清账（无产品行为变更）」；deliverable `T`；allow_code `true`；roles `[pm, rd-infra, qa]`；artifacts `[kickoff.md, qa-verify.md]`；gates `[qa-verify.md, check]`。
- **`refactor`**：description「结构改造（不改外部行为）」；deliverable `T`；allow_code `true`；roles `[pm, arch-designer, rd-fe, rd-be, qa]`；artifacts `[kickoff.md, prd.md, qa-verify.md]`；gates `[qa-verify.md, regression-test, check]`。
- 校验规则不变：未知角色/重复类型/非法 deliverable/allow_code 由 `check` 拒绝；新类型必须能通过 `tasks workflow <类型>` 读取。
- 选型规则写进 `nao-fleet-workflow/SKILL.md`（与现有 fix/feat/iteration 规则并列；冲突时仍停下来让用户二选一/改定义）。
- 文档：全仓 live 文档里列举内置 workflow 处改为 6 类（历史冻结文档不改，逐处列出该动/该留）。

## 六、NFRs

- **兼容**：现有 3 类定义逐字不变；overlay 校验路径不变；`tasks workflow --list/--type` 输出含 6 类。
- **可测**：用例 91 更新（类型数/新类型字段/未知值仍拒）；`check`/`check:agents`/文档站 build·links/user-view-check 不回归。
- **可回滚**：workflows.yaml + skill + 文档/用例，单条 revert 可退。

## 七、AC

验证接缝候选：`bash tests/t4/run.sh --case 91`（workflow 预设用例）+ `bash .agents/scripts/nao-fleet.sh check` + `tasks workflow --list` / `tasks workflow docs` 等 + 文档站门禁（待 QA 确认）。

### 主路径

- **AC1**：Given `.agents/workflows.yaml`，When `tasks workflow --list` 与 `tasks workflow docs|chore|refactor`，Then 列出 6 类且三个新类型的 description/deliverable/allow_code/roles/artifacts/gates 与 §五 定义完全一致；`check` rc=0。

### 异常

- **AC2**：Given 非法 workflow 定义（未知角色 / 重复类型 / 非法 deliverable / allow_code 非布尔），When `check`，Then 仍 fail loud 点名（校验未因新增类型放宽）。

### 边界

- **AC3**：Given `nao-fleet-workflow/SKILL.md` 与文档，When 查看，Then 选型规则含 docs/chore/refactor 判据（纯文档 / 维护发布清账 / 不改行为结构改造）；文档站/README 内置 workflow 列举为 6 类；历史冻结文档未改（grep 清单逐处说明）。

### 负向闭环

- **AC4**：Given 用例 91（workflow 预设）与受影响用例，When 跑 `--case 91`（及其他受影响用例）、`check`，Then 断言已按新预设更新且通过；既有 feat/fix/iteration 定义未被改动（diff 可核）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `check` · `check:agents` · 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；overlay 覆盖/新增 workflow 的既有校验示例仍通过。

## 八、上线闭环

- **发布节奏**：MINOR（新增内置 workflow）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM；workflows.yaml 字段/校验规则改动须同批改 skill + 文档 + 用例。
- **怎么改**：新增内置类型须同步 `workflows.yaml`、`nao-fleet-workflow` skill、文档列举、用例 91。
- **ADR**：不需要 —— 理由：新增预设类型，无架构取舍。
