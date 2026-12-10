# 宿主接入指南（P4 · pi-only 验证）

- 状态：结构已就位 · 更新：2026-12-10 · Owner：PM
- 支持级别：**pi 已验证**；其他 agent 一律**待验证**（未接入、不承诺兼容）。

## pi（已验证）

- **拉起**：`ensure <角色>`；角色卡由 `--append-system-prompt` 常驻注入。
- **回执**：pi-intercom 的 `send/ask/reply`（强语义；未送达 = 未交付）。
- **就绪/状态**：herdr `agent list` + `agent_session`（见 `docs/T636-host-adapter/`）。
- **技能**：`package.json` 的 `pi.skills` 自动发现；协议入口 = `nao-fleet-protocol`。

## 其他 agent（待验证）

以下条目是**接入草案**，不是承诺；每条都必须在真实宿主上走通一次「派活 → 回执 → 验收」才算验证。

- **claude**：待验证。注入可用 `--append-system-prompt`；就绪/忙闲需 herdr integration；回执无 intercom，走文件邮箱。
- **codex**：待验证。无 `--append-system-prompt`；用 `-c` / `AGENTS.md` 或首条消息读卡；回执走文件邮箱。
- **opencode**：待验证。CLI 需先安装并把 herdr 集成升到 current；回执走文件邮箱。
- **commandcode**：待验证。可用 mod 的 `appendSystemPrompt` 注入，或首条消息读卡；回执走文件邮箱。

## 降级路径（无 system prompt 注入时）

1. 用 `bash .agents/scripts/nao-role-prompt.sh <role>` 生成首条消息（卡路径 + 版本 + 3 条不变量）。
2. 把该消息作为会话的第一条输入；每个新任务边界重读卡。
3. 回执走 `@.agents/common/mailbox-protocol.md`：`send / list / read / ack / purge`；**无唤醒，PM 轮询**。
4. 在 `hosts.yaml` 声明 `structured_reply: none` 与 `hook_authority`；缺 hook 时默认拒绝拉起，除非显式 `NAO_READY_LENIENT=1`。

## 验证判据（每宿主）

- 能按 `ensure` 拉起并注入/读取角色卡。
- `status` 能判定在线/忙闲；读不到时 fail loud。
- 一次完整闭环：PM 派单 → worker 回执 → PM 按 AC 验收。
- 失败可诊断：超时 / 忙 / 崩溃各有明确文案。
