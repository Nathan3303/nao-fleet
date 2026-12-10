#!/usr/bin/env bash
# 用例 76 —— P5（pi-only）支持级别与测试矩阵
#
# 判据：
#   ① docs/SUPPORT.md 定义 supported / experimental / unsupported 三档
#   ② README / INSTALL 双轨写明三档并指向 SUPPORT.md
#   ③ 矩阵每行：级别合法；证据用例存在且已登记 run.sh；非 pi 不得标 supported；pi 核心能力必须 supported
#   ④ pi 契约冒烟：host_caps 9 项 + host_system_prompt_mode + host_probe 格式
#   ⑤ 未支持宿主显式拒绝：host_caps / host_spawn_cmd 未知宿主 fail loud
#
# 夹具：纯文件系统 + 只 source host.sh / host-pi.sh；不建会话、不调后端、零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

SUPPORT="$T4_ROOT/docs/T641-test-matrix/support-matrix.md"
HOST_SH="$T4_ROOT/.agents/scripts/fleet/lib/host.sh"
HOST_PI="$T4_ROOT/.agents/scripts/fleet/lib/host-pi.sh"
RUNNER="$T4_ROOT/tests/t4/run.sh"

t4_assert_file "$SUPPORT" "① SUPPORT.md 存在"
t4_assert_file "$HOST_SH" "前置：host.sh 存在"
t4_assert_file "$HOST_PI" "前置：host-pi.sh 存在"

# ------------------------------------------------------------------ ① 三档定义
SUP_TXT="$(cat "$SUPPORT")"
for lvl in supported experimental unsupported; do
  t4_assert_contains "$SUP_TXT" "$lvl" "① 定义含 $lvl"
done
t4_assert_contains "$SUP_TXT" "未支持宿主的拒绝方式" "① 显式拒绝段存在"
t4_assert_contains "$SUP_TXT" "版本与弃用节奏" "① 版本/弃用段存在"

# ------------------------------------------------------------------ ② 双轨文档
for f in "$T4_ROOT/README.md" "$T4_ROOT/docs/INSTALL.md"; do
  txt="$(cat "$f")"
  t4_assert_contains "$txt" "supported" "② $(basename "$f") 含 supported"
  t4_assert_contains "$txt" "experimental" "② $(basename "$f") 含 experimental"
  t4_assert_contains "$txt" "unsupported" "② $(basename "$f") 含 unsupported"
  t4_assert_contains "$txt" "docs/T641-test-matrix/support-matrix.md" "② $(basename "$f") 指向支持矩阵"
done

# ------------------------------------------------------------------ ③ 矩阵完整性
trim() { printf '%s' "${1-}" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
ROWS="$(grep -E '^\|' "$SUPPORT" | grep -v '能力' | grep -v ':---' || true)"
t4_assert_ne "" "$ROWS" "③ 矩阵至少 1 行"

CAPS_SEEN=""
while IFS='|' read -r _ cap pi_lvl ev other _rest; do
  cap="$(trim "$cap")"; pi_lvl="$(trim "$pi_lvl")"; ev="$(trim "$ev")"; other="$(trim "$other")"
  [[ -n "$cap" ]] || continue
  CAPS_SEEN+=" $cap "
  case "$pi_lvl" in
    supported|experimental|unsupported) ;;
    *) t4_bad "③ 行「$cap」级别非法: $pi_lvl" ;;
  esac
  t4_assert_ne "supported" "$other" "③ 行「$cap」非 pi 宿主不得标 supported"
  if [[ "$ev" != "—" && "$ev" != "-" ]]; then
    IFS=',' read -ra ids <<< "$ev"
    for id in "${ids[@]}"; do
      id="$(trim "$id")"
      [[ -n "$id" ]] || continue
      compgen -G "$T4_ROOT/tests/t4/cases/${id}-*.sh" >/dev/null \
        || t4_bad "③ 证据用例 $id 不存在（$cap）"
      grep -q "\"$id\"" "$RUNNER" || t4_bad "③ 证据用例 $id 未登记 run.sh（$cap）"
    done
  fi
done <<< "$ROWS"

for cap in spawn readiness system_prompt structured_reply skills; do
  t4_assert_contains "$CAPS_SEEN" " $cap " "③ 矩阵含核心能力 $cap"
done

# pi 核心能力必须 supported（resume 允许 experimental）
BAD_ROWS="$(grep -E '^\| *(spawn|readiness|system_prompt|structured_reply|skills) *\|' "$SUPPORT" | grep -v 'supported' || true)"
t4_assert_eq "" "$BAD_ROWS" "③ pi 核心能力均为 supported"

# ------------------------------------------------------------------ ④ pi 契约冒烟
run_host() {
  SKILLS_DIR="$T4_ROOT" bash -c '
    set -u
    source "$1" || exit 9
    source "$2" || exit 9
    host_manifest_load || exit 9
    shift 2
    "$@"
  ' _ "$HOST_SH" "$HOST_PI" "$@"
}

CAPS="$(run_host host_caps pi 2>&1)"
t4_assert_eq "10" "$(printf '%s\n' "$CAPS" | grep -c '^cap')" "④ host_caps pi 恰 10 项"
t4_assert_contains "$CAPS" $'cap\tkind\tpi' "④ kind=pi"
t4_assert_contains "$CAPS" $'cap\tsystem_prompt\tnative' "④ system_prompt=native"
t4_assert_contains "$CAPS" $'cap\tstructured_reply\tnative' "④ structured_reply=native"
t4_assert_contains "$CAPS" $'cap\tskills\tnative' "④ skills=native"
t4_assert_contains "$CAPS" $'cap\tcapabilities\tsystem_prompt,structured_reply' "④ capabilities 能力位"
t4_assert_eq "native" "$(run_host host_system_prompt_mode pi 2>&1)" "④ system_prompt_mode pi"

PROBE="$(run_host host_probe pi 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "④ host_probe pi rc=0"
case "${PROBE%%$'\t'*}" in
  ok|missing) t4_ok "④ host_probe 输出 ok|missing" ;;
  *) t4_bad "④ host_probe 输出格式异常: $PROBE" ;;
esac

# ------------------------------------------------------------------ ⑤ 未支持宿主显式拒绝
OUT="$(run_host host_caps codex 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "⑤ host_caps codex 必须失败"
t4_assert_contains "$OUT" "未知宿主" "⑤ host_caps 报未知宿主"

OUT="$(run_host host_spawn_cmd codex 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "⑤ host_spawn_cmd codex 必须失败"
t4_assert_contains "$OUT" "宿主适配缺失" "⑤ spawn 报适配缺失"

t4_exit
