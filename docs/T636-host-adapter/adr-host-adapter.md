# ADR：宿主适配层与能力契约

- 状态：已接受（待落地）
- 更新：2026-12-10
- Owner：PM
- 指针：`docs/T636-host-adapter/prd.md` · `docs/T636-host-adapter/roadmap.md`

## 背景

舰队把 pi 写进 spawn 命令、就绪门、日志解析与忙闲判定。herdr 0.9.5 已提供 18 个 agent 集成与通用 `agent prompt/read/wait/list`，终端层已具备宿主无关基座。不先解耦，任何第二个宿主都会以「能起会话、判据崩」的形态接进来。

## 决策

- **D1**：编排层只依赖 6 个宿主能力（spawn / inject / deliver / await_reply / status / logs）；宿主差异收进 `hosts.yaml` + `host-<kind>.sh`，业务层不得出现宿主名。
- **D2**：能力必须显式声明；缺能力时降级要明示，不做静默回落。
- **D3**：就绪判据双档。strict 默认；`NAO_READY_LENIENT=1` 只放松 hook 权威（`agent_session` / `screen_detection_skipped`），**不放松** `state_change_seq ≥ 1`。
- **D4**：身份证据。pi 用 argv `--name`；无 `--name` 的宿主用 pane label + `nao.host` 标签；仅当 argv 存在时做 mismatch 交叉校验，并在 `-v` 标注该宿主无交叉校验。
- **D5**：默认宿主保持 pi；P0 不接第二个宿主，只留缝。
- **D6**：传输层（回执语义）不在本 ADR 范围，另立 P1。
- **D7**：支持级别。**pi = 已验证**（当前唯一支持宿主）；其他 agent = **待验证**（未接入、不承诺兼容）。**P2 转观察项**；P3–P5 基于 pi 继续，`agent` 固定 pi，跨宿主部分留待 P2，不得把 pi 假设写死。

## 理由

- 用 herdr 的 `agent_session.agent` 做 kind 匹配，不新增外部依赖，也不引入新运行时。
- 双档而非单档：既守住「不静默回落」，又给拿不到 hook 的宿主一个明说的出口。
- 先解耦 spawn / inject，再动就绪判定：后者是唯一有行为漂移风险的部分，必须独立回滚。
- lenient 保留 `state_change_seq ≥ 1`，避免重现 T635 修掉的「已 idle 但从未动过」假在线。

## 对照过的备选模式

- **全量重写为 Node**：回滚面过大，且会同时改变运行时依赖；不采纳。
- **只做文档层「多宿主」**：解决不了判据与状态可信问题；不采纳。
- **强制所有宿主实现结构化回执**：矩阵爆炸，且多数宿主没有对应协议；推迟到 P1/P2。
- **直接以 `herdr agent start --name` 统一身份**：最干净，但要改 spawn 路径与就绪语义；推迟到 P2 评估。

## 后果与风险

- **正向**：新增宿主 = adapter + 能力声明 + 冒烟；pi 行为零漂移；判据单源。
- **负向**：非 pi 宿主失去 argv 交叉校验；`done` 语义随宿主漂移，不能当终态；跨宿主回执保证弱于 pi-intercom。
- **回滚**：P0a / P0b 各自单条 revert，无数据迁移、无契约字段语义变更。
- **已拍（2026-12-10）**：仅 pi 已验证；其他 agent 待验证；P2 转观察项；P3–P5 基于 pi 推进。本 ADR 据此转「已接受（待落地）」。

## 参考来源

- 仓内：`docs/ARCHITECTURE.md` · `.agents/skills/nao-fleet/SKILL.md` · `.agents/scripts/fleet/lib/term-herdr.sh` · `tests/t4/fixtures/herdr-double/herdr-double.cjs`
- 外部：herdr 文档 `herdr agent` / `herdr integration`（本机 herdr 0.9.5，访问 2026-12-09）
