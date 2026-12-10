# PRD · 插件管理下沉到宿主层（T643）

- 任务：T643（Issue [#408](https://github.com/Nathan3303/nao-fleet/issues/408)）· 分支 `feat/643-host-plugins` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：把「舰队需要哪些能力」与「pi 用哪些插件补齐」分开。核心只声明能力；插件清单、安装、检查归 pi 适配器。
- **给谁**：维护者、未来接第二宿主的人、第一次装 pi 的用户。
- **成功标准**：核心代码与通用文档不再出现 pi 包名；pi 插件页仍能指导安装；`check` 行为对 pi 不变。
- **不做什么**：不接第二个宿主；不删除 pi 的便利安装命令；不改派活 / 回执 / 回收行为。

## 一、问题证据

- `bin/nao-skill.js` 的 `PI_PLUGINS` 把 5 个 pi 包写在核心 CLI。
- `check.sh` 硬编码 `pi-web-access` 告警，核心层知道 pi 包名。
- `core.sh` 的 `CODEGRAPH_PKG` 也是 pi 包名，却被通用 codegraph 检测消费。
- 文档：首页第 3 步、`quickstart/fleet.md`、`plugins.md`、术语表把「插件」当成舰队概念。

## 二、目标指标

- `hosts.yaml` 每宿主声明 `capabilities`（逗号分隔）；`host_caps` 输出它。
- 新增 `.agents/hosts/pi/plugins.tsv`：插件名 / 包名 / 能力 / 必需 / 说明，Node 与 shell 共读。
- `host-pi.sh` 提供 `_host_pi_plugin_pkg` 与 `_host_pi_check_plugins`；`check.sh` 只分派，不写真包名。
- 通用文档新增「宿主与能力」；`plugins.md` 改名「pi 插件（宿主准备）」；首页不出现插件命令。

## 三、范围 / 非范围

- **范围内**：`hosts.yaml` / `host.sh` / `host-pi.sh` + 插件清单；`bin/nao-skill.js` 读清单；`check.sh` 分派；通用/pi 文档拆分；T643 文档。
- **非范围**：删除 `plugins` 命令 —— 理由：pi 是唯一 supported，便利安装仍有价值；保留别名。
- **非范围**：接第二宿主 —— 理由：P2 观察项。
- **非范围**：把 codegraph 检测改成完全通用 —— 理由：包名由宿主清单提供即可，状态机不变。

## 四、用户场景

- **第一次装 pi**：按「pi 插件」页一条命令补齐能力；`check` 缺什么提示什么。
- **读产品概念**：首页/流程只看到「宿主能力」，看不到 `pi-intercom` 这类包名。
- **未来接新宿主**：只实现能力声明 + 自己的清单/检查，不动核心。
- **维护者**：改插件只改 `hosts/pi/plugins.tsv`，不再跨 Node/shell 两处同步。

## 五、业务规则

- **能力与实现分离**：核心说「需要结构化回执」，不说「装 pi-intercom」。
- **宿主拥有插件**：清单、安装、检查都在宿主适配器；核心只分派。
- **显式缺失**：能力缺失时 `check` / `ensure` 给可执行提示，不静默假设可用。
- **便利不越权**：`nao-fleet plugins ...` 是 pi 适配器助手，不是舰队核心承诺；用户可自行安装。
- **文档分轨**：通用页讲能力；pi 页讲包名与安装；两处互相链接。

## 六、NFRs

- **零网络**：`plugins list` 与 `check` 不联网；安装只调用用户本机 `pi install`。
- **零行为漂移**：pi 的 spawn / 注入 / 回执 / 回收不变。
- **可回滚**：回退清单与分派即可；无数据迁移。
- **单源**：插件包名只在 `hosts/pi/plugins.tsv` 出现一次。

## 七、AC

### 主路径

- **AC1**：Given `hosts.yaml`，When 解析，Then pi 有 `capabilities` 且 `host_caps` 输出该行。
- **AC2**：Given `plugins.tsv`，When `plugins list`，Then 列出 5 个插件及安装状态。
- **AC3**：Given `host_pi_plugin_pkg codegraph`，When 查询，Then 返回 TSV 里的包名。

### 负向闭环

- **AC4**：Given 非 pi 宿主，When `host_pi_plugin_pkg` 被错误调用，Then 不静默返回 pi 结果（分派层报适配缺失）。
- **AC5**：Given TSV 缺列，When `plugins list`，Then 非 0 并点名清单。
- **AC6**：Given 核心文件，When grep pi 包名，Then `bin/nao-skill.js` / `check.sh` / `core.sh` 均无硬编码。

### 异常

- **AC7**：Given `hosts.yaml` capabilities 非法（空 token / 大写），When `check`，Then rc≠0 并点名行。
- **AC8**：Given `check` 在 pi，When 插件缺失，Then 给 `nao-fleet plugins install` 指路。

### 边界

- **AC9**：Given 通用页（首页 / 宿主与能力），When grep `pi-intercom` 等包名，Then 0 命中。
- **AC10**：Given pi 插件页，When 读，Then 仍包含安装命令与 5 个插件说明。

### 设计一致性

- **AC11**：Given `check`，When 跑，Then rc=0 且 `.agents` 文件数 = 108（新增 plugins.tsv）。
- **AC12**：Given `cases/18`，When 跑，Then codegraph 包名单源断言改为读 TSV。

## 八、上线闭环

- **发布节奏**：MINOR（新增能力位与宿主清单；命令兼容）。
- **回滚**：回退本 PR；`plugins` 命令与 pi 安装路径不变。
- **台账 / 索引**：本目录 + `docs/README.md` + `docs/tasks-state.md`。

## 九、变更治理

- **谁定**：PM 定能力清单与文档分轨；RD 实现；QA 复核单源与退出码。
- **怎么改**：新增插件只改 `hosts/pi/plugins.tsv` + pi 页；新增能力先改 `hosts.yaml` 与本 PRD。
- **ADR**：不需要 —— 分层已由 T636 ADR 定界，本批只是把越界内容搬回宿主层。
