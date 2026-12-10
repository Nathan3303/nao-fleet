# PRD · 项目级运行配置（T644 v1）

- 任务：T644（Issue [#412](https://github.com/Nathan3303/nao-fleet/issues/412)）· 分支 `feat/644-fleet-config` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：新增 `.agents/fleet.config.yaml`，把角色子集、别名、按角色模型、`start` 档案、就绪超时、台账路径收进一份可提交的配置。
- **优先级**：CLI > 环境变量 > 项目配置 > 包默认；无文件 = 现状零变化。
- **成功标准**：团队 clone 后行为一致；`check -v` 显示生效值与来源；错误在拉起任何 pane 前 fail loud。
- **不做什么**：不替代 `.pi/settings.json`、`.agents/fleet.yaml`、`AGENTS.md`；不开放模板/门禁（后续任务）。

## 一、问题证据

- 约 20 个 `NAO_*` 环境变量散落，`check` 不显示来源；团队各 export 各的。
- 常驻角色集、别名、默认模型在包内 `roles.yaml`，项目只能临时用 CLI 覆盖。
- `start` 固定只起 pm，无法按项目定义「最小开工集」。
- 例：上次 `NODE_ENV=production` 让 dev 全站 404 —— 隐式环境变量出问题时很难定位。

## 二、目标指标

- 配置文件：version / host / roles.enabled / roles.aliases / roles.models / layout.start / runtime.ready_timeout_ms / docs.tasks_state。
- 解析：严格子集、禁 Tab、未知键报错、行号点名。
- 合并：`load_manifest` 后校验别名冲突、未知角色、未启用角色；模型进入 `ROLE_MODEL`。
- `check -v` 一行摘要；默认摘要仍 3 行。
- `start` 按 `layout.start`，未配置仍为 pm。

## 三、范围 / 非范围

- **范围内**：`fleet.config.yaml` 解析/合并/校验；`ensure` 启用集；`start` 档案；超时/台账回落；文档与用例 78。
- **非范围**：overlay（卡/清单/模板）—— 下一项。
- **非范围**：门禁档位 —— 第 5 项。
- **非范围**：项目级插件清单 —— 插件归宿主，当前只为 pi 提供便利安装。

## 四、用户场景

- **小项目**：`enabled: [pm, rd-be]`，`start: [pm, rd-be]`，只跑两人。
- **团队**：统一 `models`，clone 后 `check` 即可看到同款配置。
- **排障**：`NAO_HERDR_READY_TIMEOUT_MS=10000` 临时覆盖，不改文件。
- **新成员**：读 `.agents/fleet.config.yaml` 就知道本项目的舰队怎么跑。

## 五、业务规则

- **优先级固定**：CLI > 环境变量 > 项目配置 > 包默认。
- **只读仓根**：`<调用方仓根>/.agents/fleet.config.yaml`；不向上查找，不读联动仓配置。
- **严格校验**：未知键/非法值/别名冲突/未启用角色 ⇒ 在任何 pane 前 fail loud。
- **显式启用**：有 `roles.enabled` 时，`ensure` 拒绝未启用角色；不静默过滤。
- **start 档案**：未配置 = `[pm]`；配置值必须是已启用角色。
- **不碰内容**：配置文件不承载角色卡正文、模板、门禁规则。

## 六、NFRs

- **零行为漂移**：无配置文件时与改动前逐字一致。
- **零网络**：解析与合并只用 shell。
- **零额外依赖**：严格子集 awk 解析，不引 YAML 库。
- **可回滚**：删除文件即回默认。

## 七、AC

### 主路径

- **AC1**：Given 合法配置，When `check -v`，Then 显示 host / roles / start 摘要。
- **AC2**：Given `roles.aliases`，When `ensure be`，Then 解析到 `rd-be`。
- **AC3**：Given `roles.models`，When `ensure`，Then 该角色用配置模型（低于 CLI/`-m`）。
- **AC4**：Given `layout.start`，When `start`，Then 拉起配置中的角色集。

### 负向闭环

- **AC5**：Given `roles.enabled` 不含 arch，When `ensure arch`，Then rc≠0 并点名未启用。
- **AC6**：Given 别名与现有角色/别名冲突，When load，Then fail loud。
- **AC7**：Given `layout.start` 含未启用角色，When load，Then fail loud。

### 异常

- **AC8**：Given 未知键 / Tab / 超时越界，When 解析，Then 报 `文件:行: 原因`。
- **AC9**：Given `host` 非默认宿主，When check/ensure，Then fail loud（v1 只允许默认宿主）。

### 边界

- **AC10**：Given 环境变量与配置同时存在，When 读取，Then 环境变量生效。
- **AC11**：Given 无配置文件，When 全部命令，Then 行为与改动前一致。

### 设计一致性

- **AC12**：Given `check`，When 跑，Then rc=0 且 `.agents` 文件数 = 110、函数数 = 307。
- **AC13**：Given `cases/78`，When 跑，Then 覆盖解析/合并/非法/优先级。

## 八、上线闭环

- **发布节奏**：MINOR（新增配置能力，默认零变化）。
- **回滚**：删除 `.agents/fleet.config.yaml` 或回退 PR。
- **台账 / 索引**：本目录 + `docs/README.md` + `docs/tasks-state.md`。

## 九、变更治理

- **谁定**：PM 定字段与优先级；RD 实现；QA 复核默认零漂移与 fail loud。
- **怎么改**：新增字段先改本 PRD 与解析器 + 用例；未知键保持拒绝。
- **ADR**：不需要 —— 分层与配置优先级在本 PRD 定界。
