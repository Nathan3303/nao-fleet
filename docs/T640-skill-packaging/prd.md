# PRD · 知识层 SKILL 化（P4 · pi-only）

- 任务：T640（Issue [#400](https://github.com/Nathan3303/nao-fleet/issues/400)）· 分支 `feat/640-skill-packaging` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：给舰队一个宿主无关的协议入口 SKILL，并明确「身份层 / 协议层 / 知识层」分层；提供首条读卡降级脚本。
- **给谁**：想理解舰队协议的人；未来接入非 pi 宿主的实现者（当前一律待验证）。
- **成功标准**：协议 SKILL 注册且只做路由；`nao-role-prompt.sh` 输出可用；角色卡仍由宿主注入。
- **不做什么**：不接第二个 agent；不把角色卡迁成 skill；不改现有行为。

## 一、问题证据

- 现状：知识散在角色卡、`common/`、扁平 `skills/*.md` 与 `checklists/`；非 pi 宿主没有统一入口。
- 具体反例：`hosts.yaml` 已有 `system_prompt` 能力位，但没有「无注入时怎么读卡」的落地产物。
- 一条反证：pi 下现有入口 skill（`nao-fleet`）工作良好；本批不是修缺陷，而是补可移植入口与降级路径。

## 二、目标指标

- 协议 SKILL：1 个目录式 skill，注册进 `package.json pi.skills`；正文只给路由与最小闭环。
- 降级脚本：`nao-role-prompt.sh <role>` 输出卡路径 + 角色 + 卡版本 + 3 条不变量；未知角色 fail loud。
- 角色卡不迁移：`prompts/*.md` 仍是身份层，`ensure` 仍以 `--append-system-prompt` 注入。
- 宿主指南：pi 标已验证；claude / codex / opencode / commandcode 标待验证。

## 三、范围 / 非范围

- **范围内**：协议 SKILL + 注册；`nao-role-prompt.sh`；宿主接入指南；用例 75；README/INSTALL 指针。
- **非范围**：真实接入非 pi 宿主 —— 理由：P2 观察项，未验证。
- **非范围**：把扁平技能迁成目录式 skill —— 理由：会增加常驻发现面与 token，现有「卡内指针」更省。
- **非范围**：修改角色卡注入方式 —— 理由：pi 下常驻注入是纪律保证，不改。

## 四、用户场景

- **PM**：向用户解释舰队时，加载协议 SKILL 就能看到角色、闭环与指针。
- **未来的宿主适配者**：按指南选注入方式；没有注入时用 role-prompt 生成首条消息。
- **RD**：不需要改现有 `ensure`/卡；只是多一个独立脚本。
- **QA**：静态断言 skill 注册、路由引用、卡未迁移与降级输出。

## 五、业务规则

- **分层固定**：身份层 `prompts/`；协议层 `common/`；知识层 `skills/` + `checklists/`。
- **角色卡不得变 skill**：卡是系统提示；skill 是按需知识，不可混。
- **协议 SKILL 不复制正文**：只给路由、最小闭环与红线；正文仍以 `@.agents/...` 指针。
- **降级明示**：`nao-role-prompt.sh` 输出必须写明「优先注入；无注入时才用本条消息」。
- **待验证标注**：非 pi 宿主在指南与 README 中一律标「待验证」。

## 六、NFRs

- **零依赖**：脚本只用 bash + 现有 core/manifest；不联网。
- **零行为变化**：`ensure` / 角色卡 / 注入方式不变。
- **可回滚**：删除 SKILL 与脚本、回退注册即可。
- **token 友好**：协议 SKILL ≤80 行；不复制角色卡或流程正文。

## 七、AC

### 主路径

- **AC1**：Given 包内 skills，When 读取 `package.json`，Then 协议 SKILL 恰登记 1 次且路径存在。
- **AC2**：Given 协议 SKILL，When grep，Then 引用角色卡、流程、邮箱、清单与 `roles.yaml`。
- **AC3**：Given `nao-role-prompt.sh qa`，When 执行，Then 输出卡路径、`Role: qa`、`card version:` 与回执不变量。

### 负向闭环

- **AC4**：Given 未知角色，When role-prompt，Then rc≠0 并点名可用角色。
- **AC5**：Given 角色卡，When 搜索 skills 目录，Then 不存在同名 role skill（卡未迁移）。

### 异常

- **AC6**：Given 协议 SKILL 缺 frontmatter，When 用例 02，Then 计数/描述断言必红。
- **AC7**：Given 宿主指南缺「待验证」，When 用例 75，Then 必红。

### 边界

- **AC8**：Given 无 system prompt 注入的宿主，When 用 role-prompt，Then 有可执行的首条消息。
- **AC9**：Given pi，When `ensure`，Then 仍用 `--append-system-prompt`（host-pi 断言）。

### 设计一致性

- **AC10**：Given README / INSTALL，When grep，Then 能找到协议 SKILL 与降级脚本指针。
- **AC11**：Given `check`，When 跑，Then rc=0 且 `files=107`（新增 2 个机制文件）。

## 八、上线闭环

- **发布节奏**：MINOR（新增 skill 与脚本）。
- **回滚**：删除 SKILL/脚本并回退注册；无数据迁移。
- **台账 / 索引**：本目录 + `docs/tasks-state.md` + `docs/README.md`。

## 九、变更治理

- **谁定**：PM 定分层与指南；RD 实现；QA 复核。
- **怎么改**：新增宿主条目须同批改指南、README 与用例 75；不得把非 pi 标为已验证。
- **ADR**：不需要 —— 分层已在 `docs/ARCHITECTURE.md` 与 T636 ADR D7；本批只落地。
