# PRD · 联动仓 manifest 迁到 .nao-fleet/collaborations.yaml + PM 自然语言写入

- 任务：**T701**（Issue [#516](https://github.com/Nathan3303/nao-fleet/issues/516)）· 分支 `feat/516-collaborations-manifest` · 类型：feat
- 状态：待确认 · 更新：2026-12-25 · Owner：PM
- 来源：对话结论（2026-12-25 用户「同意联动仓 manifest，但名字和位置改到 `.nao-fleet/collaborations.yaml`；用户可与 PM 交流让 PM 写配置」）

## TL;DR

- **做什么**：联动仓 manifest 从 `.agents/fleet.yaml` 改名/搬迁到 `.nao-fleet/collaborations.yaml`；旧路径兼容可读 + 弃用提示；同时让 PM 能按用户自然语言写入/更新该配置（先草案、确认后落盘、`check` 校验）。
- **给谁**：用联动仓的用户（路径更符合 `.nao-fleet/` 项目配置约定）与 PM（自然语言配置）。
- **成功标准**：新路径下 `ensure <角色>@<code>` / `status` / `close` 等行为等价、校验规则不变、报错点名新路径；旧路径仍可读并 warn；`nao-fleet-customize` 覆盖该场景；测试/文档同步，门禁 rc=0。
- **不做什么**：不改 manifest 的字段语义/校验规则（仍是 `repos` + `code`/`path`）；不改会话命名/放置键语义；不做跨仓任务台账/舰队解耦（保持一仓一舰队）。

## 一、问题证据

- 联动仓 manifest 现落 `.agents/fleet.yaml`（`docs/INSTALL.md`「联动仓 manifest」、`manifest.sh`、`ensure.sh`、文档站 `multi-project.md` 等）；但项目级配置现在统一在 `.nao-fleet/`（`config.yaml`、`overlay/`、`task-idx.md` 等），`.agents/fleet.yaml` 属于旧布局残留，用户认为名字和位置应统一。
- 用户希望「口述联动仓 → PM 写配置」：现有 `nao-fleet-customize` skill 已覆盖 config/overlay/workflow/角色等自然语言配置，但没有覆盖联动仓清单。

## 二、目标指标

- manifest 新路径覆盖：live 代码/文档/测试全部指 `.nao-fleet/collaborations.yaml`；旧路径兼容读取 + 1 行弃用 warn（注明迁移目标，下个 MINOR 移除）。
- PM 自然语言写入：`nao-fleet-customize` skill 增联动仓场景（草案 → 确认 → 写 `.nao-fleet/collaborations.yaml` → `check`）。
- 测试：用例 39/40 迁到新路径 + 新增旧路径兼容断言；`check`、目标用例、文档站门禁 rc=0。

## 三、范围 / 非范围

- **范围内**：`manifest.sh`（路径解析与校验/报错路径名）、`ensure.sh` 等处引用；旧路径兼容读取 + 弃用 warn；`docs/INSTALL.md`、文档站 `advanced/multi-project.md` 及相关页（`fleet-config.md` / `README` 若有）同步；`.agents/skills/nao-fleet-customize/SKILL.md`（+ 必要时 `pm-operations.md`）加联动仓配置场景；`tests/t4/cases/39`、`40` 等用例与夹具迁移；`check` 若有 manifest 路径断言同步。
- **非范围**：不改 manifest schema（仍顶层 `repos`，`code`/`path` 规则不变）—— 理由：本次只改名/搬迁与写入方式。
- **非范围**：不做舰队与仓解耦 / 跨仓台账 / 多机（已决定保持一仓一舰队）。
- **非范围**：不改历史冻结文档（`docs/adr/`、`docs/prds/`、`docs/reports/`、`docs/releases/`、`docs/tasks-archive.md` 等）—— 理由：历史只读。

## 四、用户场景

- **用户自然语言配置**：对 PM 说「把 ../api 和 ../web 加为联动仓，代号 api / web」→ PM 核对路径存在/代号合法 → 展示草案 → 用户确认 → 写 `.nao-fleet/collaborations.yaml` → 跑 `check`。
- **用户手动改/仓已有旧文件**：旧 `.agents/fleet.yaml` 仍工作并提示迁移；迁移后新路径优先。
- **日常使用**：`ensure rd-be@api` → pane cwd = api 仓、tab label 前缀 `api/`（与现状一致）。

## 五、业务规则

- **schema（2026-12-25 用户拍板）**：文件即项目仓根的 `.nao-fleet/collaborations.yaml`（复数命名）。
  - 顶层允许键：`version`（可选，默认 1，仅接受 1）、`repos`（必填，非空列表）；未知顶层键 fail loud。
  - `repos` 每项允许键：`code`（必填）、`path`（必填）、`description`（可选，人读说明，不做逻辑/不解析语义）、`default_branch`（可选，默认 `main`，解析+校验；供联动仓相关操作参照，若现有 base/worktree 逻辑有接入点则接入，否则本次仅解析保留并在文档说明，不擅改行为）；未知字段 fail loud。
  - 校验规则与现状一致：`code` 必填/不重复/不为 `main`/≤16/`^[a-z0-9][a-z0-9_-]*$`；`path` 存在且是目录、symlink 逃逸拒绝；未知键/锚点/别名/流式/多文档/Tab 缩进 ⇒ 拒绝；报错 `文件:行号 字段 原因`（文件名用实际命中路径）。
  - 旧 `.agents/fleet.yaml` 的 `repos:` 内容可直接搬用（字段兼容，新增的可选字段缺省即可）。
- **路径优先级**：`.nao-fleet/collaborations.yaml` 存在 ⇒ 以它为准；仅旧 `.agents/fleet.yaml` 存在 ⇒ 读取并输出 1 行弃用 warn（提示迁移到 `.nao-fleet/collaborations.yaml`，下个 MINOR 移除）；两者并存 ⇒ 新路径优先 + warn。
- **schema/校验不变**：顶层只认 `repos`（`slug` 弃用 warn 照旧）；`code` 必填/不重复/不为 `main`/≤16/`^[a-z0-9][a-z0-9_-]*$`；`path` 存在且是目录、symlink 逃逸拒绝；未知键/锚点/别名/多文档/Tab 拒绝；报错恒 `文件:行号 字段 原因`，文件名用实际命中的路径（新/旧）。
- **PM 自然语言写入**：走 `nao-fleet-customize` 既有流程：识别层 → 必要缺口才问 → 给草案 diff → 用户确认后写文件（只写 `.nao-fleet/collaborations.yaml`）→ 跑 `check`；不得静默添加默认仓；路径不存在/代号非法时先报错而不是写坏文件。
- **文档用户视角**：路径说明按用户仓根（`.nao-fleet/collaborations.yaml` 是用户仓内文件，不是机制包内）；机制包内引用按 `$NAO_SKILLS` 口径；`user-view-check` 不报红。
- **不改**会话命名/放置键/联动仓 `code` 语义。

## 六、NFRs

- **兼容**：旧路径仍可读；无 manifest 时行为与现在完全一致（单仓）。
- **可回滚**：单条 revert 可退。
- **可测**：用例 39/40 迁移 + 旧路径兼容/并存优先级断言（夹具临时仓）；报错文案点名路径可断言。
- **可发现**：`--help`/文档/错误信息都指新路径；弃用 warn 可被看到。

## 七、AC

验证接缝候选：`bash tests/t4/run.sh --case 39`·`--case 40` + `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents` + 文档站 `build`/`check:links` + `user-view-check`（待 QA 确认）。

### 主路径

- **AC1**：Given 主仓根有 `.nao-fleet/collaborations.yaml`（合法 `repos`，含 `version: 1` 与可选 `description`/`default_branch`），When `ensure <角色>@<code>` / `status` / `close <core>@<code>`，Then 行为与旧 `.agents/fleet.yaml` 完全等价（pane cwd=目标仓、tab label 前缀、归属/回落同现状），无弃用 warn，rc=0；`version` 缺省默认 1、`description`/`default_branch` 解析校验通过（未知字段 fail loud 点名 文件:行）。

### 异常

- **AC2**：Given 仅存在旧 `.agents/fleet.yaml`，When 读取 manifest，Then 仍工作 + stderr 1 行弃用 warn（提示迁移到 `.nao-fleet/collaborations.yaml`）；两者并存 ⇒ 新路径生效 + warn；非法 manifest（新路径）报错点名 `.nao-fleet/collaborations.yaml:<行> 字段 原因`。

### 边界

- **AC3**：Given `nao-fleet-customize/SKILL.md` 与文档，When 用户对 PM 说「加联动仓/关联仓」，Then skill 写明该场景流程（核对路径/代号 → 草案 → 用户确认 → 写 `.nao-fleet/collaborations.yaml` → `check`）；`docs/INSTALL.md`、文档站 `multi-project.md`（及相关页）改为新路径并含旧路径迁移说明；`user-view-check` rc=0。

### 负向闭环

- **AC4**：Given 改动后仓库，When 跑 `check` · `check:agents` · `--case 39` · `--case 40`（及受影响用例）· 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；夹具与用例迁移后旧路径兼容/并存两态各有断言。

### 设计一致性

- **AC5**：Given live 面（`.agents/scripts/`、`docs/INSTALL.md`、`apps/document/content/`、`README.md`、`.agents/skills/`、`tests/` 非历史夹具），When `grep -rn 'fleet\.yaml'`，Then 剩余引用逐处说明（历史冻结文档除外，全部列出）；新路径为 `.nao-fleet/collaborations.yaml`；未改 manifest schema/放置键语义。

## 八、上线闭环

- **发布节奏**：MINOR（配置路径变更 + 兼容期）。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM；路径/字段变更须同批改实现 + 测试 + 文档 + skill。
- **怎么改**：manifest 字段/结构改动须同批改 `manifest.sh` 校验 + 用例 + `docs/INSTALL.md` + 文档站；`check` 如有路径断言同步。
- **ADR**：不需要 —— 理由：改配置路径 + 兼容层，无架构取舍（旧路径移除时可按惯例记录）。
