# 文件邮箱协议（P1 基线）

> 适用：`hosts.yaml` 声明 `structured_reply: none` 的宿主。pi 仍走 pi-intercom 快路径。
> 工具：`.agents/scripts/nao-mail.sh`。**无唤醒、需轮询**；跨机不可用。

## 位置

- 根：`${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/mailbox/<repo-key>/<role>/`
- 文件：消息 `<id>.json`；已读标记 `<id>.ack`。不写业务仓。

## 信封字段（固定）

`id` · `from` · `to` · `type` · `reply_to` · `deadline` · `created_at` · `summary` · `body`

- `type`：`task` | `question` | `reply` | `receipt` | `notice`
- `summary` ≤200 字、禁换行；详情放 `body` 或 `body_path` 指针（`body` 内可直接写路径）。
- `reply_to` 指向被回复消息的 `id`；无则 `null`。

## 命令

- `send <to> --from <role> --type <t> --summary <s> [--body …|--body-file …] [--reply-to <id>] [--deadline …] [--repo <key>]`
- `list [--role <role>] [--repo <key>] [--unread] [--json]`
- `read <id> --role <role> [--repo <key>]`
- `ack <id> --role <role> [--repo <key>]`（幂等）
- `purge [--days N] [--role <role>] [--repo <key>]`
- `root`（打印邮箱根，便于诊断）

## 保证

- **原子写**：同目录临时文件 + rename，不留半文件。
- **幂等 ack**：重复 ack 返回成功；unread 以 `.ack` 判定。
- **隔离**：`<repo-key>/<role>` 两级目录；非法 name / id 一律 rc=2。
- **零网络**：只读写本地文件系统。

## 不保证（必须明示）

- **不唤醒**：接收方不会自动起 turn；PM 必须在任务边界 `list`。
- **无 ask 线程**：没有阻塞等待、取消、超时强语义。
- **无跨机**：依赖共享文件系统。
- **不替代 intercom**：pi 下仍优先 intercom。

## PM 纪律

- 派单后按任务边界 `list --role <worker> --unread` 拉取；未收到即按未交付追讨。
- 回执内容仍要核对（`done(lite|full)` / 证据），收到文件不等于验收通过。
- `purge` 由 PM 在批次收尾执行，避免状态根无限增长。
