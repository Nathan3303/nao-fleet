# Issue 草稿：宿主适配层（让舰队与 agent 解耦）

> 已提交：Issue [#386](https://github.com/Nathan3303/nao-fleet/issues/386)（2026-12-09）。
> 用途：Issue 正文留档。
> 标题：`[feat] 宿主适配层：让舰队与 agent 解耦（P0 能力契约 + 就绪判据）`
> 建议标签：`feat` · `机制` · 优先级高（阻塞后续多宿主）

## 场景

- 谁：nao-fleet 维护者，以及希望把舰队用到非 pi agent 上的用户。
- 什么情况下：herdr 0.9.5 已支持 18 个 agent 集成（pi / claude / codex / cursor / qwen …），且提供通用的 `agent prompt` / `agent read` / `agent wait` / `agent list`；但舰队把 pi 写死在 spawn 命令、就绪门、日志解析与忙闲判定里。
- 现在怎么办（临时绕法 / 成本）：只能整包 fork 后改源码；或者放弃舰队、只手工起会话。没有受支持的接入路径。

## 期望

- 期望结果：新增一个宿主 = 一个 adapter + 一份能力声明 + 一套冒烟；业务层不出现宿主名；缺能力时降级必须明示，不静默回落。
- 期望结果：pi 作为默认宿主，行为逐字节不变（P0 的零漂移判据）。
- 明确不做：P0 不真实接入第二个宿主、不做跨宿主回执协议、不修改「仅 pi」的产品定位。

## 价值

- 价值：把「换宿主」从改运行时降为写 adapter；为 P1（回执协议）与 P2（首个异宿主）提供稳定接口。
- 优先级线索：阻塞后续所有多 agent 工作；不先解耦，异宿主会以「能起会话、判据崩」的形态接进来。

## 路线概要（完整版见 `roadmap.md`）

- **P0（本 Issue 的实施范围）**：宿主能力契约 + spawn / 系统提示 / 日志抽取（P0a）；就绪与忙闲判据去 pi 化（P0b）。
- **P1**：文件邮箱回执基线 + pi-intercom 快路径。
- **P2**：首个异宿主最小闭环（`pm(pi) + rd(非 pi)`）。
- **P3**：角色派驻表（`agent` / `model` 按角色确认与修改）。
- **P4**：知识层 SKILL 化与对外接入指南。
- **P5**：adapter 契约测试矩阵 + 支持级别与版本策略。

## 验收标准

- P0 的 AC 见 `prd.md` §七（AC1–AC11，五覆盖齐）。
- 关键判据：`grep -rn 'exec pi' .agents/scripts/fleet/lib/` 只命中 `host-pi.sh`；`--case 29/30/31/41/69` 逐字通过；新增 kind / lenient 用例可区分。

## 待拍板（阻塞 P2，不阻塞 P0）

- 产品定位是否从「仅 pi」改为「多宿主」；支持级别如何定义（supported / experimental / unsupported）。
- 首批纳入哪些宿主（建议 ≤4：pi / claude / codex / commandcode）。
