---
name: nao-fleet-protocol
description: nao 舰队的宿主无关协议入口。需要了解角色分工、派活/回执/验收流程，或把舰队接到非 pi 宿主时加载；只给路由与最小闭环，正文见角色卡与按需文档。
---

# nao 舰队协议（宿主无关入口）

> 当前支持级别：**pi 已验证**；其他 agent（claude / codex / opencode / commandcode …）一律**待验证**。
> 本文件只做路由与最小闭环，不复制角色卡 / 流程正文。

## 分层

- **身份层（常驻）**：`@.agents/prompts/<role>.md`。由宿主注入 system prompt，或退化为首条消息读卡。
- **协议层**：`pi` 用 `@.agents/common/intercom-protocol.md`；无结构化回执的宿主用 `@.agents/common/mailbox-protocol.md`。
- **知识层（按需）**：`@.agents/skills/` 与 `@.agents/checklists/`。

## 最小闭环

1. PM 澄清 → PRD / AC / 门禁 → 开工卡（含「角色派驻」表）。
2. PM 派活：编号 + 范围 + 引用路径 + AC + 回执级别 + 需求分支。
3. worker 交付：按清单自查，回执 `done(lite|full)` **经协议通道**送回 PM。
4. PM 按 AC 验收；RD 在 PR 上 squash 合并；PM 发版 / 归档。

## 角色

- 常驻 7 角色：见 `@.agents/roles.yaml` 与 `@.agents/prompts/`。
- 按需角色：`ensure --card <卡路径>`；不登记 `roles.yaml`。
- 派单与验收细则：`@.agents/skills/pm-operations.md` · `@.agents/skills/github-flow.md`。

## 宿主接入

- **pi（已验证）**：`ensure` 拉起；角色卡由 `--append-system-prompt` 常驻注入；回执走 intercom。
- **其他（待验证）**：无 system prompt 注入时，用 `bash .agents/scripts/nao-role-prompt.sh <role>` 生成首条读卡消息；回执走文件邮箱。
- 宿主矩阵与已知差异：`docs/T640-skill-packaging/host-integration.md`（标「待验证」的条目不作承诺）。

## 红线

- 回执未经协议通道送达 = **未交付**；PM 不默认成功。
- 实现 / 验收 / 合并按角色边界，不越权。
- 任务状态落 `docs/`，不依赖聊天记录。
