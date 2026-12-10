# ADR：文件邮箱作为宿主无关回执基线

- 状态：已接受（待落地）
- 更新：2026-12-10
- Owner：PM
- 指针：`docs/T637-mailbox/prd.md` · `docs/T636-host-adapter/roadmap.md`

## 背景

P0 已把宿主差异收进适配层，但「派活 → 回执」仍依赖 pi-intercom 的 `send/ask/reply`。`hosts.yaml` 可以声明 `structured_reply: none`，却没有等价的传输。跨宿主至少需要一个不依赖插件的基线。

## 决策

- 用**文件邮箱**做基线：`${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/mailbox/<repo-key>/<role>/`。
- 信封字段固定：`id / from / to / type / reply_to / deadline / created_at / summary / body`。
- `send` 原子写（tmp + rename）；`ack` 幂等；`list --unread` 以 `.ack` 判定；`purge --days` 按 mtime。
- 独立入口 `nao-mail.sh`，不改 `nao-fleet.sh` 的一级命令表与帮助门禁。
- pi 仍走 intercom 快路径；邮箱用于 `structured_reply: none` 的宿主，并明确标注「无唤醒」。

## 理由

- 文件系统是唯一在 pi 之外仍普遍可用的传输面，且天然可审计、断点可恢复。
- 独立脚本避免动 CLI 单一事实（`FLEET_COMMANDS` / 帮助分级 / `cases/62`），回滚面最小。
- 不承诺唤醒是诚实的边界：文件没有推送语义；把「轮询」写进协议，比假装有唤醒安全。
- 信封字段先冻结，后续换传输（socket / DB）时语义不变。

## 对照过的备选模式

- **继续只用 pi-intercom**：非 pi 宿主无法接回执；不采纳。
- **herdr `agent prompt` + 读屏**：推送可用但回复非结构化、无关联；只作 P2 的辅助，不作基线。
- **SQLite / 消息队列**：引入新依赖与并发复杂度；对 7 个角色过度设计。
- **邮箱落业务仓 `docs/`**：会污染工作区、产生协调提交；不采纳。

## 后果与风险

- 正向：跨宿主有可机判的回执基线；不依赖插件；P2 可开始。
- 负向：无唤醒，PM 必须轮询；无 ask 线程/取消；跨机不可用（共享文件系统前提）。
- 风险：邮箱是状态根数据，`logs --purge` 不覆盖它；需独立的 `purge` 纪律与到期检查。
- 回滚：删除脚本与协议文档即可；无数据迁移。

## 参考来源

- 仓内：`docs/T636-host-adapter/prd.md` · `docs/T636-host-adapter/roadmap.md` · `.agents/skills/nao-fleet/SKILL.md`
- 外部：pi-intercom README（本机 `~/.pi/agent/npm/node_modules/pi-intercom`，访问 2026-12-10）
