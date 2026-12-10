# PRD · 宿主无关回执基线：文件邮箱（P1）

- 任务：T637（Issue [#390](https://github.com/Nathan3303/nao-fleet/issues/390)）· 分支 `feat/390-mailbox` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：提供与宿主无关的文件邮箱：显式信封 + 原子写 + ack + 按年龄清理。
- **给谁**：没有结构化回执能力的宿主；pi 仍走 intercom 快路径。
- **成功标准**：send / list / read / ack / purge 可机判；repo / role 隔离；非法输入 fail loud。
- **不做什么**：不承诺唤醒、不做 ask 线程/取消/超时强语义、不替代 pi-intercom。

## 一、问题证据

- 现状：P0 已把宿主差异收进 `hosts.yaml` 与 `host.sh`，但「派活 → 回执」仍依赖 pi-intercom 的 `send/ask/reply`。
- 具体反例：`hosts.yaml` 可声明 `structured_reply: none`，但该宿主没有任何可用的回执传输。
- 一条反证：pi 下 intercom 工作良好；本批不是修缺陷，而是补跨宿主基线。

## 二、目标指标

- 信封字段：`id / from / to / type / reply_to / deadline / created_at / summary / body`。
- 传输：原子写（tmp + rename）；`ack` 幂等；`list --unread` 可判。
- 隔离：`<repo-key>/<role>/` 两级目录；非法 name 不得越界。
- 清理：`purge --days N` 只删过期文件，默认不动新文件。

## 三、范围 / 非范围

- **范围内**：`nao-mail.sh`（send / list / read / ack / purge / root）· 信封与协议文档 · 测试。
- **非范围**：唤醒（wake）—— 理由：文件系统没有推送语义，唤醒属宿主能力。
- **非范围**：ask 线程 / 取消 / 超时强语义 —— 理由：P1 只做基线传输，强语义留 intercom 或后续任务。
- **非范围**：跨机邮箱 —— 理由：无共享文件系统时的分发另立任务。
- **非范围**：改 `nao-fleet.sh` 一级命令表 —— 理由：独立脚本不动 CLI 单一事实与帮助门禁。

## 四、用户场景

- **PM**：派单后按任务边界 `mail list --role <worker>` 拉取回执；未收到即按未交付追讨。
- **worker**：完成后 `mail send pm --type receipt`，详情落 `docs/`，邮箱只带摘要与指针。
- **QA**：只读 `mail list` 复核回执时间线，不需要插件。
- **三个月后回看**：`docs/tasks-archive.md` 保留交付事实；邮箱只保留短期消息。

## 五、业务规则

- **单一信封**：字段固定，未知字段不写入；`type ∈ task|question|reply|receipt|notice`。
- **路径**：`${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/mailbox/<repo-key>/<role>/`。
- **原子写**：先写同目录 `.tmp.*`，再 `mv`；不得留半文件。
- **ack 幂等**：重复 ack 返回成功；`list --unread` 以 `<id>.ack` 是否存在判定。
- **清理**：`purge --days N` 按 mtime 删除过期 `.json` 与 `.ack`；`N=0` 删全部。
- **校验**：repo / role 形如 `^[a-z0-9][a-z0-9-]{0,31}$`；id 形如 `<epoch>-<pid>-<rand>`；非法即 rc=2。
- **降级明示**：使用邮箱必须在输出里标「无唤醒 / 需轮询」；不得假装与 intercom 等价。

## 六、NFRs

- **零网络**：只读写本地文件系统。
- **零仓库污染**：邮箱落状态根，不写业务仓。
- **可回滚**：删脚本与文档即回到 P0 状态；无数据迁移。
- **隔离**：不同 repo-key / role 互不可见；路径穿越必须拒绝。
- **性能**：list 一次 node 进程读完；send 一次 node 生成 JSON。

## 七、AC

### 主路径

- **AC1**：Given 空邮箱，When `send rd-be --from pm --type task --summary ...`，Then rc=0 且 `list --role rd-be` 可见该条。
- **AC2**：Given 已 ack 的消息，When `list --unread`，Then 不再列出；`read` 仍可读全文。

### 负向闭环

- **AC3**：Given 同一条消息，When `ack` 执行两次，Then 两次 rc=0（幂等）。
- **AC4**：Given 过期与新鲜文件各一，When `purge --days 1`，Then 只删过期，新鲜仍在。

### 异常

- **AC5**：Given `--type bogus` 或 role 含 `../`，When 任意命令，Then rc=2 且点名原因，不写盘。
- **AC6**：Given 不存在的 id，When `read` / `ack`，Then rc=1 且明确「未找到」。

### 边界

- **AC7**：Given 两个 repo-key 与两个 role，When 交叉 `list`，Then 互不可见。
- **AC8**：Given 空邮箱，When `list`，Then rc=0 + 0 行（不报错）。

### 设计一致性

- **AC9**：Given 信封字段，When `grep` 脚本与协议文档，Then 字段集合一致（单一事实）。
- **AC10**：Given 全仓，When `grep -rn 'pi-intercom' nao-mail.sh`，Then 0 命中（不依赖插件）。

## 八、上线闭环

- **发布节奏**：MINOR —— 新增独立入口与协议，不破坏既有命令。
- **回滚**：删除 `nao-mail.sh` 与协议文档；无数据迁移。
- **台账 / 索引**：本目录 + `docs/tasks-state.md` + `docs/README.md` 任务段与决策时间线。

## 九、变更治理

- **谁定**：PM 定协议与字段；RD 实现；QA 复核。
- **怎么改**：改字段须同批改脚本、协议文档与本文 §五；缺一视为未完成。
- **ADR**：需要 —— `adr-mailbox.md`（状态「提议」）。
