#!/usr/bin/env bash
# 用例 66 —— herdr TUI 默认会话（Issue #324 · T615）
#
# 用户实测（herdr 0.9.5）：默认会话 pane 导出 HERDR_ENV=1 等，但**没有 HERDR_SESSION**；
#   default 的 socket 在 `<root>/herdr.sock`（不在 sessions/default/ 下）。命令行需归一化为 `default`
#   （PM 已实测 `herdr --session default …` 正常）。
#
# 覆盖（替身 herdr-double，不真起 server）：
#   A 默认会话（无 HERDR_SESSION + socket 在根）⇒ ensure/status 走通
#   B 显式 HERDR_SESSION=default ⇒ 同上（回归）
#   C 命名会话 nao + socket 在 sessions/nao/ ⇒ status 走通（回归）
#   D HERDR_ENV≠1 ⇒ 仍 exit 3（负控）
#   E HERDR_SESSION='bad name!' ⇒ 仍 exit 3（负控）
#   F socket 在目标根之外 ⇒ 仍 exit 3（防串台负控）
#   G check 体检三态：默认会话 / 命名会话 / 不在 pane 内
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

t4_require_cmd node
t4_require_cmd git

FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"
DOUBLE="$T4_ROOT/tests/t4/fixtures/herdr-double"
LAB="$(mktemp -d "$T4_CACHE_DIR/lab66.XXXXXX")"
CFG="$LAB/cfg"; mkdir -p "$CFG/herdr"
ROOT="$CFG/herdr"
mkdir -p "$LAB/repo" && ( cd "$LAB/repo" && git init -q )

# 统一环境：替身 herdr + 私有 XDG 根 + 显式后端（避免 T612 自判把测试绑到宿主）。
#   HERDR_* 一律用 tests/t4/lib.sh 的单源展开先清空（cases/06 D2③：禁手写清理参数），再按用例注入。
run_fleet() { # [KEY=VAL…] -- <子命令…>
  local -a envs=()
  while [[ $# -gt 0 && "$1" != "--" ]]; do envs+=("$1"); shift; done
  [[ "${1:-}" == "--" ]] && shift
  t4_run_in_dir "$LAB/repo" env "${T4_HERDR_UNSET_ARGS[@]}" "${envs[@]}" \
    PATH="$DOUBLE:$PATH" XDG_CONFIG_HOME="$CFG" NAO_TERMINAL=herdr NAO_STASH_ROOT="$LAB/nonroot" \
    PI_CODING_AGENT_DIR="$LAB/pi-agent" bash "$FLEET" "$@"
}

# 替身状态初始化（double 的 pane/snapshot 需要 session 状态；不真起 server）
for _s in default nao; do ( XDG_CONFIG_HOME="$CFG" PATH="$DOUBLE:$PATH" herdr --session "$_s" server ) >/dev/null 2>&1; done
mkdir -p "$ROOT/sessions/nao"

# ---------------------------------------------------------------- A 默认会话（先红后绿的主目标）
run_fleet HERDR_ENV=1 "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- status
t4_info "A status rc=$T4_RC err=$(printf '%s' "$T4_ERR" | head -1)"
t4_assert_eq "0" "$T4_RC" "A 默认会话（无 HERDR_SESSION + 根 socket）⇒ status rc=0"
t4_assert_not_contains "$T4_ERR" "HERDR_SESSION" "A 不得再报 HERDR_SESSION 缺失"
run_fleet HERDR_ENV=1 "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- ensure rd-fe
t4_info "A ensure rc=$T4_RC"
t4_assert_eq "0" "$T4_RC" "A 默认会话 ⇒ ensure rc=0（归一化为 default）"
t4_assert_not_contains "$T4_ERR" "需要 herdr 会话" "A ensure 不得落前提闸门"

# ---------------------------------------------------------------- B 显式 default（回归）
run_fleet HERDR_ENV=1 HERDR_SESSION=default "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- status
t4_assert_eq "0" "$T4_RC" "B 显式 HERDR_SESSION=default ⇒ status rc=0"
run_fleet HERDR_ENV=1 HERDR_SESSION=default "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- ensure rd-fe
t4_assert_eq "0" "$T4_RC" "B 显式 default ⇒ ensure rc=0（回归）"

# ---------------------------------------------------------------- C 命名会话（回归）
mkdir -p "$ROOT/sessions/nao"
run_fleet HERDR_ENV=1 HERDR_SESSION=nao "HERDR_SOCKET_PATH=$ROOT/sessions/nao/herdr.sock" -- status
t4_assert_eq "0" "$T4_RC" "C 命名会话 nao + sessions/nao/ socket ⇒ status rc=0（命名判据不变）"

# ---------------------------------------------------------------- D 非 herdr 环境（负控）
run_fleet HERDR_ENV=0 "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- status
t4_assert_eq "3" "$T4_RC" "D HERDR_ENV≠1 ⇒ 仍 exit 3（负控不放宽）"
t4_assert_contains "$T4_ERR" "HERDR_ENV=1 缺失" "D 点名 HERDR_ENV 缺失"

# ---------------------------------------------------------------- E 非法会话名（负控）
run_fleet HERDR_ENV=1 "HERDR_SESSION=bad name!" "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- status
t4_assert_eq "3" "$T4_RC" "E 非法会话名 ⇒ 仍 exit 3（负控不放宽）"
t4_assert_contains "$T4_ERR" "不可用" "E 点名会话名不可用"

# ---------------------------------------------------------------- F socket 越界（防串台负控）
run_fleet HERDR_ENV=1 "HERDR_SOCKET_PATH=/host/prod.sock" -- status
t4_assert_eq "3" "$T4_RC" "F socket 在目标根之外 ⇒ 仍 exit 3（防串台）"
t4_assert_contains "$T4_ERR" "不在目标根" "F 点名 socket 越界"

# ---------------------------------------------------------------- G check 三态文案
run_fleet HERDR_ENV=1 "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- check -v
t4_assert_contains "$T4_OUT$T4_ERR" "在 herdr 默认会话" "G 默认会话 ⇒ 体检文案可区分（不是「未在 pane 内」）"
t4_assert_not_contains "$T4_OUT$T4_ERR" "未在 herdr pane 内" "G 默认会话不得误报「未在 pane 内」"
run_fleet HERDR_ENV=1 HERDR_SESSION=nao "HERDR_SOCKET_PATH=$ROOT/sessions/nao/herdr.sock" -- check -v
t4_assert_contains "$T4_OUT$T4_ERR" "HERDR_SESSION=nao" "G 命名会话 ⇒ 体检显示会话名"
run_fleet HERDR_ENV=0 "HERDR_SOCKET_PATH=$ROOT/herdr.sock" -- check -v
t4_assert_contains "$T4_OUT$T4_ERR" "未在 herdr pane 内" "G 不在 pane 内（HERDR_ENV≠1）⇒ 既有文案"

t4_exit
