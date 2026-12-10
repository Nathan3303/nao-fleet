#!/usr/bin/env bash
# =============================================================================
# nao-role-prompt.sh — 无 system prompt 注入时的「首条读卡」消息（P4 · pi-only）
#
# 用途：宿主不支持 system prompt 注入时，把角色卡作为**第一条用户消息**让 agent 读取；
#   这是降级路径，优先仍是宿主注入（pi 用 --append-system-prompt）。
# 输出：卡绝对路径 + 角色 + 卡版本 + 3 条不变量；不写盘、不调后端、零网络。
# 用法：nao-role-prompt.sh <角色别名或 id>
# =============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=fleet/lib/core.sh
source "$SCRIPT_DIR/fleet/lib/core.sh"
# shellcheck source=fleet/lib/manifest.sh
source "$SCRIPT_DIR/fleet/lib/manifest.sh"

[[ $# -ge 1 && -n "${1:-}" ]] || { printf '[nao-role-prompt] 用法: nao-role-prompt.sh <角色别名或 id>\n' >&2; exit 2; }

load_manifest
resolve_role "$1"
card="$PROMPTS_DIR/$PROMPT"
[[ -f "$card" ]] || die "角色卡不存在: $card"
ver="$(card_field "$card" version)"

cat <<EOF
Read this role card before starting:
  $card
Role: $NAME · card version: ${ver:-?}

Treat the card as your system prompt. Key invariants:
- 回执必须经协议通道送回派单方；写在自己会话里的文字不算交付。
- 实现 / 验收 / 合并按角色边界，不越权。
- 任务状态落 docs/，不依赖聊天记录。

If your host supports system prompt injection, inject the card file instead of this message.
EOF
