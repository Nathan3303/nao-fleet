# PRD · 宿主适配层 P0（能力契约 + 就绪判据去 pi 化）

- 任务：T636（Issue [#386](https://github.com/Nathan3303/nao-fleet/issues/386)）· 分支 `feat/386-host-adapter-a` → `-b` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：插入宿主适配层，把 pi 专属逻辑收进 adapter；就绪/忙闲按宿主能力判定。
- **给谁**：舰队维护者；为后续接入非 pi 宿主提供稳定接口。
- **成功标准**：P0a/P0b 合并后 pi 行为逐字节不变，且新增 kind / lenient 用例可区分。
- **不做什么**：P0 不接第二个宿主、不做回执传输、不改「仅 pi」的产品定位。

## 一、问题证据

- 现状：`ensure.sh` 内联拼 `exec pi --name … --append-system-prompt …`；`term-herdr.sh` / `term-app.sh` 约 8 处判 `fg == "pi"`；`sessions.sh` 解析 pi JSONL；`check` 写死 `herdr integration install pi`。
- 具体反例：herdr 已有 18 个 agent 集成与通用 `agent prompt/read/wait`，但舰队无法在不 fork 的前提下接入其中任何一个。
- 一条反证：单宿主场景下这些硬编码不构成缺陷，只是扩展成本；因此本批定位为内部解耦，不宣称多宿主已支持。

## 二、目标指标

- `term-*.sh` 中作为**判据**的 `"pi"` 字面量：8 处 → 0（仅保留能力查表与 pi 专属文案分支）。
- 新增宿主接入面：1 个 adapter + 1 份能力声明（P2 前无参照，本批只定接口）。
- 零漂移判据：P0a spawn 字符串逐字节一致；P0b 既有 5 个用例逐字通过。

## 三、范围 / 非范围

- **范围内**：`hosts.yaml`、`host.sh`、`host-pi.sh`；spawn / 系统提示模式 / 日志根 / probe 抽取；就绪双档；kind 匹配；夹具与用例；文档 / 索引 / 台账。
- **非范围**：第二个宿主的真实接入 —— 理由：P0 只留缝，避免同时改协议与判据。
- **非范围**：文件邮箱与回执协议 —— 理由：跨宿主回执语义未定，属 P1。
- **非范围**：`roles.yaml` 的 `agent` / `model` 与开工卡派驻表 —— 理由：属 P3，依赖 P0 契约。
- **非范围**：修改 `AGENTS.md` 的「仅 pi」红线 —— 理由：定位变更须 ADR 接受后单独立项。

## 四、用户场景

- **PM**：开工方式不变，仍只认默认 pi；P0 不改命令与输出契约。
- **RD**：`ensure` 的 argv 与成功行不变；诊断多一行 host，便于定位。
- **QA**：既有用例逐字不变；新增 4 个 kind / lenient / 一致性用例。
- **三个月后回看**：新增宿主的改动面被限制在 adapter + `hosts.yaml`，不必再读 `term-*`。

## 五、业务规则

- **单一事实**：宿主能力只在 `hosts.yaml` 声明一次，业务层不得出现宿主名。
- **不静默降级**：缺能力必须报错或打一条 warn；lenient 需显式 `NAO_READY_LENIENT=1`。
- **就绪不放松**：lenient 只放松 hook 权威，**不放松** `state_change_seq ≥ 1`。
- **默认宿主**：pi；P0 不改变默认，也不改变 pi 的既有判据顺序。
- **兼容**：`hosts.yaml` 缺失或非法 ⇒ fail loud；pi 缺省行为逐字不变。

## 六、NFRs

- **可回滚**：P0a / P0b 各自单条 revert，互不牵连。
- **零静默**：所有降级一条 warn，且 `status -v` 可见 `ready_mode`。
- **结构守恒**：`functions.txt` 并集/总数与 `cases/06` 的 files golden 同批更新。
- **零新依赖**：不引入 YAML 库或新运行时；`hosts.yaml` 用 `roles.yaml` 同款严格子集解析。
- **性能不退化**：就绪门轮询次数、超时预算与 CLI 调用次数不变。

## 七、AC

### 主路径

- **AC1**：Given pi 默认配置，When `ensure rd-fe`，Then spawn 命令逐字节等于改动前（新用例 70）。
- **AC2**：Given `agent_kind=codex` 夹具与 host=codex，When ensure，Then 就绪门通过（用例 72 绿态）。
- **AC3**：Given pi 配置，When `check`，Then rc=0，roles/files 计数只因新增文件变化（100 → 103）。

### 负向闭环

- **AC4**：Given lenient 且 `state_change_seq=0`，When ensure，Then 仍超时失败（用例 73，防 T635 回归）。
- **AC5**：Given 检测到 `claude` 但 host=pi，When ensure，Then fail loud 并点名期望/实际（用例 71）。

### 异常

- **AC6**：Given `hook_authority=false` 且未设 `NAO_READY_LENIENT`，When ensure，Then 拒绝拉起并给指路（用例 72 红态）。
- **AC7**：Given `hosts.yaml` 缺 `default` 或枚举越界，When 任意命令，Then rc=1 点名文件:行。

### 边界

- **AC8**：Given 非默认宿主，When `status -v`，Then 显示 host 与 `ready_mode`，5 列投影不变（用例 74）。
- **AC9**：Given 既有夹具 29 / 30 / 31 / 41 / 69，When 跑套件，Then 逐字通过。

### 设计一致性

- **AC10**：Given 仓内搜索，When `grep -rn 'exec pi' .agents/scripts/fleet/lib/`，Then 仅命中 `host-pi.sh`。
- **AC11**：Given `functions.txt`，When `cases/06` 三向断言，Then 并集与总数均与实现一致。

## 八、上线闭环

- **发布节奏**：MINOR —— 新增能力位与环境变量，pi 行为兼容。
- **回滚**：P0a / P0b 各自 `git revert` 单条；回退后 pi 行为回到改动前。
- **台账 / 索引**：本目录 + `docs/tasks-state.md` 本批行 + `docs/README.md` 任务段与决策时间线。

## 九、变更治理

- **谁定**：PM 定卡与台账；RD 实现；QA 独立复核。
- **怎么改**：新增宿主能力位须同批改 `hosts.yaml`、`host.sh`、`check` 探针与本文 §五；缺一视为未完成。
- **ADR**：需要 —— `adr-host-adapter.md`，当前状态「提议」，待定位与支持级别拍板后转「已接受（待落地）」。
