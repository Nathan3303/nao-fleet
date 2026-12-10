#!/usr/bin/env bash
# 用例 64 —— T612 后端形态自判（Issue #316 · ADR 2026-12-01-auto-backend-detection）
#
# 权威：ADR > arch-review §七护栏 > PRD。判据 = 只认身份键（HERDR_ENV ⇒ TUI；HC_* 在场 ⇒ app；
#   无证据 ⇒ herdr），不 stat socket、不用 HERDR_SESSION、零 fork；两族并存（未设）TUI 优先、不 exit 2。
#
# 覆盖（四组合 + 冲突/空串/静态面）：
#   A1 显式 herdr（基线）· A2 未设+HERDR_ENV（与 A1 逐字一致 = AC2/AC12）
#   A3 未设+HC_TERMINAL_SOCKET（app 自判 + 证据名）· A3b HC_TERMINAL_ID 变体（证据名映射）
#   A4 未设+两族并存（TUI + 「另有 app 证据」+ 逃生行；rc=0，不 exit 2 = AC4）
#   A5 未设+无证据（herdr 默认）· A6 空串+HC_*（按未设自判 = AC7）
#   A7 显式 app ∧ HERDR_ENV=1（冲突：stderr 恰 1 行 + rc=2 = T603 不变）
#   A8 静态：唯一赋值点 / 默认字面量单点 / 来源变量不 export / 检测函数零 fork
#   A9 socket 路径不存在仍判 app（AC5：不 stat）
#
# >>> default-value-probe BEGIN（T612 自判四组合 —— 全用例即「未设/空串」探针段）
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

t4_require_cmd node
t4_require_cmd git

SCRIPT="$T4_ROOT/.agents/scripts/nao-fleet.sh"
[ -f "$SCRIPT" ] || t4_blocked "nao-fleet.sh 缺失: $SCRIPT"
C64_NONE="$T4_CACHE_DIR/c64-stash-none"; mkdir -p "$C64_NONE"

# 环境清洗单点：两族证据 + NAO_TERMINAL 全清（宿主可能是 app/TUI 任一形态）
#   HERDR_* 一律走 tests/t4/lib.sh 的单源派生（cases/06 D2③：禁手写清理参数）；
#   HC_* 是本单新增的 app 族身份键，单独清。
C64_U=(-u NAO_TERMINAL "${T4_HERDR_UNSET_ARGS[@]}" -u HC_SCOPE -u HC_TERMINAL_ID -u HC_TERMINAL_SOCKET "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED)

c64_run() { # <label> [KEY=VAL...] → T4_RC/T4_OUT/T4_ERR
  local _label="$1"; shift
  t4_run_in_dir "$T4_ROOT" env "${C64_U[@]}" "NAO_STASH_ROOT=$C64_NONE" "$@" \
    timeout 60 bash "$SCRIPT" check
}
both() { printf '%s\n%s' "$T4_OUT" "$T4_ERR"; }

# ---------------------------------------------------------------- A1 显式 herdr（基线）
c64_run explicit NAO_TERMINAL=herdr
t4_assert_eq "0" "$T4_RC" "A1 显式 herdr ⇒ check rc=0"
A1_MD5="$(printf '%s' "$T4_OUT" | md5sum | awk '{print $1}')"
t4_assert_contains "$T4_OUT" "生效后端 NAO_TERMINAL=herdr（形态 TUI" "A1 显式 herdr ⇒ 后端行（无自判后缀）"
t4_assert_not_contains "$T4_OUT" "自判：" "A1 显式分支不标自判"
t4_assert_not_contains "$T4_OUT" "另有 app 证据" "A1 无共存诊断"

# ---------------------------------------------------------------- A2 未设 + 仅 HERDR_ENV（AC2/AC12）
c64_run auto_tui HERDR_ENV=1
t4_assert_eq "0" "$T4_RC" "A2 未设+HERDR_ENV ⇒ rc=0"
t4_assert_eq "$A1_MD5" "$(printf '%s' "$T4_OUT" | md5sum | awk '{print $1}')" \
  "A2/AC12 纯 TUI（未设+HERDR_ENV）与显式 herdr **逐字一致**"
t4_assert_not_contains "$T4_OUT" "另有 app 证据" "A2 纯 TUI 不新增诊断行"

# ---------------------------------------------------------------- A3 未设 + 仅 HC_*（AC1/AC5）
c64_run auto_app_socket HC_TERMINAL_SOCKET=/nonexistent/nao-t612.sock
t4_assert_eq "0" "$T4_RC" "A3 未设+HC_TERMINAL_SOCKET ⇒ rc=0（check 静态不 stat socket）"
t4_assert_contains "$T4_OUT" "生效后端 NAO_TERMINAL=app（自判：HC_TERMINAL_SOCKET；" \
  "A3/AC1 判 app 且证据名 = HC_TERMINAL_SOCKET"
t4_assert_contains "$T4_OUT" "第二后端" "A3 app 行保留原后缀（不谎报唯一）"
# AC5：socket 路径**不存在**仍判 app（判据只认在场）
c64_run auto_app_dead HC_TERMINAL_SOCKET=/run/user/0/definitely-missing.sock
t4_assert_contains "$T4_OUT" "自判：HC_TERMINAL_SOCKET" "A3/AC5 socket 不存在仍判 app（不 stat、不回落）"
# 证据名映射：HC_TERMINAL_ID 在场 ⇒ 证据名同名
c64_run auto_app_id HC_TERMINAL_ID=t0
t4_assert_contains "$T4_OUT" "自判：HC_TERMINAL_ID" "A3b 证据名映射 = HC_TERMINAL_ID"
t4_assert_not_contains "$T4_OUT" "自判：HC_TERMINAL_SOCKET" "A3b 未在场证据不得被误报"

# ---------------------------------------------------------------- A4 两族并存（AC4/AC13）
c64_run coexist HERDR_ENV=1 HC_TERMINAL_SOCKET=/run/user/0/missing.sock HC_TERMINAL_ID=t0
t4_assert_eq "0" "$T4_RC" "A4/AC4 并存（未设）⇒ rc=0，不 exit 2"
t4_assert_contains "$T4_OUT" "生效后端 NAO_TERMINAL=herdr（形态 TUI" "A4 并存 ⇒ 判 TUI（优先级）"
t4_assert_contains "$T4_OUT" "另有 app 证据（HC_TERMINAL_SOCKET，已忽略：TUI 优先）" \
  "A4/AC4 被忽略的一族可见（证据名）"
esc="env"; for _v in HERDR_ENV HERDR_SESSION HERDR_SOCKET_PATH; do esc+=" -u $_v"; done
t4_assert_contains "$T4_OUT" "$esc NAO_TERMINAL=app" "A4/AC13 给继承泄漏逃生行"
t4_assert_not_contains "$T4_ERR" "后端身份冲突" "A4 并存不得走冲突守卫"

# ---------------------------------------------------------------- A5 无证据（AC6）
c64_run none
t4_assert_eq "0" "$T4_RC" "A5 无证据 ⇒ rc=0"
t4_assert_contains "$T4_OUT" "生效后端 NAO_TERMINAL=herdr（形态 TUI" "A5 无证据 ⇒ 默认 herdr"
t4_assert_not_contains "$T4_OUT" "自判：" "A5 默认不标自判"

# ---------------------------------------------------------------- A6 空串（AC7）
c64_run empty NAO_TERMINAL= HC_TERMINAL_SOCKET=/run/user/0/missing.sock
t4_assert_eq "0" "$T4_RC" "A6/AC7 空串 ⇒ 视同未设（不报非法值）"
t4_assert_contains "$T4_OUT" "自判：HC_TERMINAL_SOCKET" "A6/AC7 空串走自判（app）"

# ---------------------------------------------------------------- A7 冲突态（T603 不变）
c64_run conflict NAO_TERMINAL=app HERDR_ENV=1
t4_assert_eq "2" "$T4_RC" "A7 显式 app ∧ HERDR_ENV=1 ⇒ rc=2（T603 不变）"
t4_assert_eq "1" "$(printf '%s\n' "$T4_ERR" | grep -cE '^\[fleet\] 后端身份冲突')" \
  "A7 冲突：stderr 恰 1 行"
t4_assert_contains "$T4_ERR" "NAO_TERMINAL=herdr ./.pi/nao-fleet.sh" "A7 冲突：给可粘贴逃生行"
t4_assert_not_contains "$T4_OUT" "check: OK" "A7 冲突：命令未执行（零副作用）"

# ---------------------------------------------------------------- A8 静态面（AC11/AC8）
TERM_SH="$T4_ROOT/.agents/scripts/fleet/lib/term.sh"
t4_assert_eq "1" "$(grep -cE '^NAO_TERMINAL=' "$TERM_SH" || true)" "A8 唯一赋值点（grep -cE '^NAO_TERMINAL=' == 1）"
t4_assert_eq "1" "$(grep -cE '^_TERM_DEFAULT_FORM="[A-Za-z]+"$' "$TERM_SH" || true)" "A8 默认字面量只在具名常量一处"
t4_assert_eq "0" "$(grep -cE '^export .*_NAO_TERMINAL_GIVEN|^export .*_TERM_BACKEND' "$TERM_SH" || true)" "A8 来源变量未被 export"
# 检测函数零 fork：函数体内不得出现 command / hc / herdr 外部调用（排除 HERDR_ENV 大写字面量）
form_body="$(awk '/^_term_detect_form\(\)/{f=1} f{print} f&&/^}$/{exit}' "$TERM_SH")"
origin_body="$(awk '/^_term_detect_origin\(\)/{f=1} f{print} f&&/^}$/{exit}' "$TERM_SH")"
t4_assert_ne "" "$form_body" "A8 检测函数存在（判据非空转）"
t4_assert_eq "0" "$(printf '%s\n%s\n' "$form_body" "$origin_body" | grep -cE '(^|[;&|(])[[:space:]]*(command|hc|herdr)([[:space:]]|$)' || true)" \
  "A8 检测区间零 fork（函数体无 command/hc/herdr 调用）"
t4_assert_contains "$form_body" 'HERDR_ENV' "A8 判据只认身份键（HERDR_ENV）"
t4_assert_not_contains "$form_body" 'HERDR_SESSION' "A8 判据不得用 HERDR_SESSION"
t4_assert_not_contains "$form_body" '-S ' "A8 判据不得 stat socket（无 -S）"

# ---------------------------------------------------------------- A9 check 解析点（AC14 前置）
t4_assert_eq "1" "$(grep -cE '^_TERM_DEFAULT_FORM=' "$TERM_SH" || true)" "A9 check 解析源 = 具名常量（存在且唯一）"
t4_assert_contains "$(bash "$SCRIPT" check -v 2>&1)" "✓ 默认后端单点（_TERM_DEFAULT_FORM 常量 + 赋值行引用 _term_detect_form）" \
  "A9 check 自证「赋值行引用常量」（#124 守卫不静默关）"

# >>> default-value-probe END
t4_exit
