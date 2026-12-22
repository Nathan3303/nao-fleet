#!/usr/bin/env bash
# 用例 69 —— `start` 把已退出的残留终端当「已在线」+ 就绪门不识别 finished + close 同名歧义不按仓过滤
#   （T635 · Issue #379 · `fix` 通道；三处修复各先补可失败断言，修复前 FAIL、修复后 PASS）
#
# 断言映射（AC1–AC4；作用域写在各条文本里）：
#   AC1 `start` 的「已在线」判据 = `term_liveness` verdict：构造 name=pm / cwd=本仓 / state=finished 的残留
#       ⇒ 不得打印「PM 已在线」，必须继续拉起（替身 `run` 日志里出现新的 `--name pm`）。
#   AC2 就绪门遇 `state=finished` / `exit_code` 非空 ⇒ **≤2s** 立即失败，stderr 含该终端屏幕里的错误原文；
#       不得等满 5s 报「就绪门超时」。数据通道 = `hc read` 的 stdout 被捕获到局部变量。
#   AC2b 同一分支在「读不到屏幕」（失败无输出）时也必须 ≤2s 判失败并点名「读不到该终端屏幕」（不得中止）。
#   AC2c（P3-4）析取的两半各自可守：造「state=live + exit_code 非空」（替身 `run_exit_keep_live`）⇒ 仍 ≤2s 判失败。
#   AC3 `close pm` 的候选先按本仓锚过滤：本仓 1 个 pm + 他仓 1 个同名 pm ⇒ 本仓正常定向，不报「同名命中多个」。
#   AC4（负控）真在线仍幂等：正常在线会话 ⇒ `start` 仍打印「PM 已在线」并跳过（不新增 `run`）。
#
# 各态 wired（§三②，每条都断言 PASS/SKIP，不得 FAIL/中止）：
#   成功 = AC1/AC3/AC4 · 失败有输出 = AC2 · 失败无输出 = AC2b · 无凭据 = 缺 HC_TERMINAL_ID ⇒ exit 3 指路 ·
#   超时 = `ready=never`（live 但永不 idle）仍走 5s 超时分支（新分支不得误吞）。
#
# 变异自证（§三③；只在 `$T4_CACHE_DIR` 的脚本副本上做，仓库脚本 md5 前后一致）：
#   M1 ensure.sh 判据改错（在线判据退回「verdict 非空」）⇒ AC1 必红（打印「PM 已在线」）。
#   M2 term-app.sh 退出分支改空（`if false`）⇒ AC2 必红（等满 5s 报「就绪门超时」）。
#   M3 term-app.sh 仓过滤改空（`if false`）⇒ AC3 必红（「同名命中多个」）。
#   M4 **只删 `exit_code` 那半条**（保留 finished 半条）⇒ AC2c 必红（P3-4：析取另一半不是摆设）。
#
# 夹具纪律：`hc` 走 `tests/t4/fixtures/hc-double`（私有 XDG 根 + HC_DOUBLE_STATE，绝不碰真实桌面版）；
#   被测脚本 = 复制到夹具里的 `.agents/scripts/nao-fleet.sh`（加固后整集克隆做变异）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
source "$T4_ROOT/tests/t4/lib-backend.sh"

FIXT="$T4_ROOT/tests/t4/fixtures/hc-double"
BASH_BIN="$(command -v bash)"
[ -x "$FIXT/hc" ] || { t4_bad "夹具缺失可执行: $FIXT/hc"; t4_exit; }
LAB="$T4_CACHE_DIR/lab69-$$"
mkdir -p "$LAB" "$LAB/bin" "$LAB/pi-empty" || { t4_bad "无法建 lab"; t4_exit; }
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }
FLEET_SCRIPTS="$LAB/.agents/scripts"
FLEET="$FLEET_SCRIPTS/nao-fleet.sh"

# pi 桩：只服务 check 的 `pi --version` 探针；替身不执行 pane run 的命令。
cat > "$LAB/bin/pi" <<'SH'
#!/usr/bin/env bash
[ "${1:-}" = "--version" ] && { echo "1.4.0"; exit 0; }
exec sleep 900
SH
chmod +x "$LAB/bin/pi"
PATH="$LAB/bin:$FIXT:$PATH"; export PATH

FIXTURE_TOP="$(git -C "$T4_CACHE_DIR" rev-parse --show-toplevel 2>/dev/null || true)"
if [ -n "$FIXTURE_TOP" ]; then
  t4_bad "夹具根落在 git 仓内（$FIXTURE_TOP）⇒ 锚根/归属判定会被污染；请把 TMPDIR 指到仓外"
  t4_exit
fi

be_app_init "$LAB" "lab69-$$" || { t4_bad "be_app_init 失败"; t4_exit; }
be_app_arm_cleanup

APP_RC=0; APP_OUT=""; APP_ERR=""
APP_OVR=()
C69_SCRIPT=""
run_app() { # 与生产一致的 env 面（显式 NAO_TERMINAL=app + 三件套 + 私有根 + 桩 pi）
  local -a envs=(NAO_TERMINAL=app "HC_SCOPE=$BE_SESSION" HC_TERMINAL_ID=t0
    "HC_TERMINAL_SOCKET=$BE_APP_SOCK" "XDG_RUNTIME_DIR=$BE_APP_RT"
    "HC_DOUBLE_STATE=$BE_APP_STATE" "PATH=$LAB/bin:$FIXT:$PATH"
    "HOME=$LAB/.t4-home" "PI_CODING_AGENT_DIR=$LAB/pi-empty" "NAO_SKILLS=$LAB")
  local script="${C69_SCRIPT:-$FLEET}"
  local -a argv=(env "${T4_HERDR_UNSET_ARGS[@]}")
  argv+=("${envs[@]}")
  if (( ${#APP_OVR[@]} )); then argv+=("${APP_OVR[@]}"); fi
  argv+=(timeout "${BE_FLEET_TIMEOUT:-120}" bash "$script")
  t4_run_in_dir "$LAB" "${argv[@]}" "$@"
  APP_RC=$T4_RC; APP_OUT="$T4_OUT"; APP_ERR="$T4_ERR"
}
stub_hc() { HC_DOUBLE_STATE="$BE_APP_STATE" "$FIXT/hc" "$@"; }
app_addrs() { find "$BE_APP_STATE/t" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | grep -v '^t0$' | sort -V; }
app_field() { head -1 "$BE_APP_STATE/t/$1/$2" 2>/dev/null; }
app_log() { cat "$BE_APP_STATE/log" 2>/dev/null || true; }
addr_by_cwd() { # <cwd> → 地址（首个）
  local a
  for a in $(app_addrs); do [ "$(app_field "$a" cwd)" = "$1" ] && { printf '%s' "$a"; return 0; }; done
  return 0
}
run_n() { grep -c '^run ' <<< "$(app_log)" 2>/dev/null || true; }
app_reset() {
  find "$BE_APP_STATE/t" -mindepth 1 -maxdepth 1 -type d ! -name t0 -exec rm -rf {} + 2>/dev/null || true
  find "$BE_APP_STATE/spaces" -mindepth 1 -maxdepth 1 -type f -delete 2>/dev/null || true
  : > "$BE_APP_STATE/log"
  rm -f "$BE_APP_STATE"/docver "$BE_APP_STATE"/doc_hide "$BE_APP_STATE"/ready \
        "$BE_APP_STATE"/status_app "$BE_APP_STATE"/status_state "$BE_APP_STATE"/run_fail \
        "$BE_APP_STATE"/send_fail "$BE_APP_STATE"/allow_dup \
        "$BE_APP_STATE"/run_exit_after_ms "$BE_APP_STATE"/run_exit_code "$BE_APP_STATE"/run_screen \
        "$BE_APP_STATE"/run_exit_keep_live
}
# 量「就绪门检测延迟」：以替身落下的 `flip_ns`（终端翻 finished 的时刻）为起算点。
#   输出 `<检测延迟 ms>`（无 flip_ns ⇒ 999999，让断言红且可读）。
flip_latency_ms() { # <addr> <t1_ns>
  local a="${1-}" t1="${2-}" fn=""
  fn="$(app_field "$a" flip_ns)"
  if [[ -n "$fn" ]]; then printf '%s' "$(( (t1 - fn) / 1000000 ))"; else printf '999999'; fi
}
make_ghost_pm() { # 构造「name=pm、cwd=$LAB、state=finished」的残留（pi 已退出、--keep 只留壳）
  local a
  stub_hc run --bg --no-parent --keep --name pm --cwd "$LAB" -- sleep 900 >/dev/null
  a="$(addr_by_cwd "$LAB")"
  stub_hc kill "$a" >/dev/null
  printf '%s' "$a"
}

# ---------------------------------------------------------------- AC1：残留窗口不再被当在线
app_reset
GHOST="$(make_ghost_pm)"
t4_assert_ne "" "$GHOST" "AC1 夹具：残留 pm 终端已建出（地址）"
t4_assert_eq "finished" "$(app_field "$GHOST" state)" "AC1 夹具：残留终端 state=finished（pi 已退出、只剩壳）"
run_before="$(run_n)"
run_app start
t4_assert_eq "0" "$APP_RC" "AC1 start rc=0（残留不是失败，继续拉起）"
t4_assert_not_contains "$APP_OUT$APP_ERR" "start 档案已在线" "AC1 整段输出：残留窗口不得打印「PM 已在线」"
t4_assert_contains "$APP_OUT" "已拉起 1 个会话" "AC1 摘要：确实拉起了 1 个会话（不是纯跳过）"
t4_assert_eq "$((run_before + 1))" "$(run_n)" "AC1 替身日志：新增恰 1 条 \`run\`（ensure pm 真被调用）"
# 取刚起的 live 终端：name=pm 且 state=live
LIVE=""
for a in $(app_addrs); do [ "$(app_field "$a" name)" = "pm" ] && [ "$(app_field "$a" state)" = "live" ] && LIVE="$a"; done
t4_assert_ne "" "$LIVE" "AC1 夹具：新 pm 终端 state=live"

# ---------------------------------------------------------------- AC4：真在线仍幂等（负控）
run_before="$(run_n)"; addr_before="$(app_addrs | grep -c . || true)"
run_app start
t4_assert_eq "0" "$APP_RC" "AC4 二次 start rc=0（纯跳出不报失败）"
t4_assert_contains "$APP_OUT" "start 档案已在线" "AC4 整段输出：真在线仍点名「PM 已在线」并跳过"
t4_assert_eq "$run_before" "$(run_n)" "AC4 替身日志：\`run\` 条数不变（不重复起）"
t4_assert_eq "$addr_before" "$(app_addrs | grep -c . || true)" "AC4 终端数不变（幂等）"

# ---------------------------------------------------------------- AC2：启动即退出 ⇒ ≤2s + 屏幕原文
app_reset
printf '1200' > "$BE_APP_STATE/run_exit_after_ms"
printf '1' > "$BE_APP_STATE/run_exit_code"
printf 'pi starting...\nTool "web_search" conflicts with another tool\n' > "$BE_APP_STATE/run_screen"
t0="$(date +%s%N)"
run_app ensure rd-fe
t1="$(date +%s%N)"
AC2_ADDR="$(addr_by_cwd "$LAB")"
AC2_LAT="$(flip_latency_ms "$AC2_ADDR" "$t1")"
# P3-1′：断言作用域必须与标签一致 —— 「该行」就把命中的那一行取出来再判，
#   否则整段 stderr 里超时文案（也含 `⇒ <addr>：`）会把这个断言凭空撑绿。
AC2_LINE="$(grep -m1 -F -- '进程已退出（rd-fe' <<< "$APP_ERR" || true)"
t4_assert_eq "1" "$APP_RC" "AC2 ensure rc=1（启动即退出 ⇒ 拉起失败）"
t4_assert_contains "$APP_ERR" "进程已退出（rd-fe" "AC2 stderr 行：点名「进程已退出（<名>」"
t4_assert_contains "$AC2_LINE" "⇒ $AC2_ADDR：" "AC2 stderr 该行：真的带终端地址（$AC2_ADDR）"
t4_assert_contains "$APP_ERR" 'Tool "web_search" conflicts with another tool' \
  "AC2 stderr 屏幕段：含该终端屏幕里的错误原文（数据来自 \`hc read\`）"
t4_assert_not_contains "$APP_ERR" "就绪门超时（" "AC2 stderr 整段：不得出现假因行「就绪门超时（…」"
if (( AC2_LAT <= 2000 )); then
  t4_ok "AC2 检测延迟：终端翻 finished 后 ${AC2_LAT}ms 内就判失败（要求 ≤2000ms；未等满 5s 门）"
else
  t4_bad "AC2 检测延迟：期望 ≤2000ms，实测 ${AC2_LAT}ms（等到 5s 门 = 旧行为）"
fi
t4_assert_eq "finished" "$(app_field "$AC2_ADDR" state)" "AC2 终端**保留**（不自动 kill：留证据人工核对）"

# ---------------------------------------------------------------- AC2b：失败无输出（读不到屏幕）也要快失败
app_reset
printf '1200' > "$BE_APP_STATE/run_exit_after_ms"
printf '1' > "$BE_APP_STATE/run_exit_code"
t0="$(date +%s%N)"
run_app ensure rd-fe
t1="$(date +%s%N)"
AC2B_ADDR="$(addr_by_cwd "$LAB")"
AC2B_LAT="$(flip_latency_ms "$AC2B_ADDR" "$t1")"
t4_assert_eq "1" "$APP_RC" "AC2b ensure rc=1（无屏幕输出也是失败，不中止）"
t4_assert_contains "$APP_ERR" "进程已退出" "AC2b stderr：仍点名「进程已退出」（失败无输出态不得 FAIL/中止）"
t4_assert_contains "$APP_ERR" "读不到该终端屏幕" "AC2b stderr：点名「读不到该终端屏幕」（载判断）"
t4_assert_contains "$APP_ERR" "在 desktop app 内该 tab 查看退出原因" "AC2b stderr：真的给了处置句（不是只点名症状）"
t4_assert_not_contains "$APP_ERR" "就绪门超时（" "AC2b stderr 整段：不得回落到假因行「就绪门超时（…」"
if (( AC2B_LAT <= 2000 )); then
  t4_ok "AC2b 检测延迟：读不到屏幕也 ${AC2B_LAT}ms 内判失败（要求 ≤2000ms）"
else
  t4_bad "AC2b 检测延迟：期望 ≤2000ms，实测 ${AC2B_LAT}ms"
fi

# ---------------------------------------------------------------- AC2c（P3-4）：state=live + exit_code 非空 单独覆盖
#   实现是 `state=finished || exit_code 非空` 的析取；M2 把整条改空只能证明「两半都在」，
#   证明不了单靠 exit_code 也能拦住 ⇒ 造替身态：活终端但带 exit_code（status 仍 pi/working）。
app_reset
printf '1200' > "$BE_APP_STATE/run_exit_after_ms"
printf '1' > "$BE_APP_STATE/run_exit_code"
printf '1' > "$BE_APP_STATE/run_exit_keep_live"
printf 'pi starting...\nTool "web_search" conflicts with another tool\n' > "$BE_APP_STATE/run_screen"
t0="$(date +%s%N)"
run_app ensure rd-fe
t1="$(date +%s%N)"
AC2C_ADDR="$(addr_by_cwd "$LAB")"
AC2C_LAT="$(flip_latency_ms "$AC2C_ADDR" "$t1")"
t4_assert_eq "live" "$(app_field "$AC2C_ADDR" state)" "AC2c 夹具：终端 state 仍 live（只给了 exit_code）"
t4_assert_eq "1" "$(app_field "$AC2C_ADDR" exit_code)" "AC2c 夹具：exit_code=1 已落"
t4_assert_eq "1" "$APP_RC" "AC2c ensure rc=1（只靠 exit_code 也要判失败）"
t4_assert_contains "$APP_ERR" "进程已退出（rd-fe" "AC2c stderr：走「进程已退出」分支（不是等满 5s）"
t4_assert_contains "$APP_ERR" "state=live exit=1" "AC2c stderr：报出 state=live + exit=1（未把 live 当就绪）"
t4_assert_not_contains "$APP_ERR" "就绪门超时（" "AC2c stderr 整段：不得回落到超时分支"
if (( AC2C_LAT <= 2000 )); then
  t4_ok "AC2c 检测延迟：只置 exit_code 也 ${AC2C_LAT}ms 内判失败（要求 ≤2000ms）"
else
  t4_bad "AC2c 检测延迟：期望 ≤2000ms，实测 ${AC2C_LAT}ms"
fi
rm -f "$BE_APP_STATE/run_exit_keep_live"

# ---------------------------------------------------------------- 超时态：live 但永不 idle ⇒ 仍走 5s 超时分支
app_reset
printf 'never' > "$BE_APP_STATE/ready"
run_app ensure rd-fe
t4_assert_eq "1" "$APP_RC" "超时态 ensure rc=1（无 pi/idle ⇒ 失败）"
t4_assert_contains "$APP_ERR" "就绪门超时（rd-fe" "超时态 stderr：live 未退出 ⇒ 仍报「就绪门超时」行（新分支不得误吞）"
t4_assert_not_contains "$APP_ERR" "进程已退出" "超时态 stderr 整段：live 终端不得误报「进程已退出」"
rm -f "$BE_APP_STATE/ready"

# ---------------------------------------------------------------- 无凭据态：缺 HC_TERMINAL_ID ⇒ exit 3 指路
app_reset
APP_OVR=(HC_TERMINAL_ID=)
run_app start
APP_OVR=()
t4_assert_eq "3" "$APP_RC" "无凭据态 start rc=3（缺身份三件套 ⇒ 拒绝，不猜）"
t4_assert_contains "$APP_ERR" "需要 desktop app 终端身份" "无凭据态 stderr：点名缺参并指路"
t4_assert_eq "0" "$(app_addrs | grep -c . || true)" "无凭据态：零终端被创建"

# ---------------------------------------------------------------- AC3：同名歧义按仓过滤
app_reset
OTHER="$T4_CACHE_DIR/lab69-other-$$"
mkdir -p "$OTHER" || { t4_bad "无法建他仓夹具"; t4_exit; }
printf '1' > "$BE_APP_STATE/allow_dup"     # 替身逃生阀：真 hc 的 live 名 per-core 唯一，这里要造跨仓同名
stub_hc run --bg --no-parent --keep --name pm --cwd "$LAB" -- sleep 900 >/dev/null
stub_hc run --bg --no-parent --keep --name pm --cwd "$OTHER" -- sleep 900 >/dev/null
IN_ADDR="$(addr_by_cwd "$LAB")"; OUT_ADDR="$(addr_by_cwd "$OTHER")"
t4_assert_ne "" "$IN_ADDR" "AC3 夹具：本仓 pm 终端已建出"
t4_assert_ne "" "$OUT_ADDR" "AC3 夹具：他仓同名 pm 终端已建出（$OTHER）"
printf 'done' > "$BE_APP_STATE/t/$IN_ADDR/stt"   # 会话已结束、终端保活 ⇒ 无需 --force 即可回收
run_app close pm
t4_assert_eq "0" "$APP_RC" "AC3 close pm rc=0（本仓正常定向）"
t4_assert_not_contains "$APP_ERR" "同名命中多个" "AC3 stderr 整段：他仓同名不得进歧义候选（不报「同名命中多个」）"
t4_assert_not_contains "$(stub_hc ls --all --json)" "\"address\":\"$IN_ADDR\"" "AC3 本仓 pm 已回收（地址从 ls --all 消失）"
t4_assert_contains "$(stub_hc ls --all --json)" "\"address\":\"$OUT_ADDR\"" "AC3 他仓同名 pm **未动**（仓过滤精确）"

# ================================================================ 变异自证（副本，仓库零改写）
MD5_BEFORE="$(t4_fleet_md5 "$FLEET_SCRIPTS")"
mut_new() { # <n> → 克隆后的入口路径
  local n="$1"
  local d="$T4_CACHE_DIR/c69-mut-$n-$$"
  mkdir -p "$d" || return 1
  t4_fleet_clone "$FLEET_SCRIPTS" "$d/scripts"
}
mut_apply() { # <entry> <from> <to> → 0 已应用 / 1 原文未命中
  local entry="$1" from="$2" to="$3" f
  f="$(t4_fleet_file_with "$(dirname "$entry")" "$from")" || return 1
  python3 - "$f" "$from" "$to" <<'PY'
import sys
p, a, b = sys.argv[1:4]
s = open(p, encoding='utf-8').read()
if a not in s:
    sys.exit(1)
open(p, 'w', encoding='utf-8').write(s.replace(a, b, 1))
PY
}

# ---- M1：ensure.sh 在线判据改错（verdict 非空即跳过）⇒ AC1 必红
MUT="$(mut_new 1)" && mut_apply "$MUT" '[[ "$pm_verdict" == "online" ]] || all_live=0' '[[ -n "$pm_live" ]] || all_live=0' \
  || t4_bad "M1 变异未应用（实现写法已变：ensure start 的在线判据行）"
t4_assert_eq "0" "$("$BASH_BIN" -n "$MUT" 2>&1 | grep -c . || true)" "M1 变异副本语法有效（bash -n 无输出）"
app_reset
GHOST="$(make_ghost_pm)"; : > "$BE_APP_STATE/log"
C69_SCRIPT="$MUT" run_app start
C69_SCRIPT=""
t4_assert_contains "$APP_OUT$APP_ERR" "start 档案已在线" "M1 变异点（ensure.sh start 档案判据行）改错 ⇒ 残留窗口被当在线（AC1 断言必红）"
t4_assert_eq "0" "$(run_n)" "M1 变异后零 \`run\`（复现「静默跳过」缺陷）"

# ---- M2：term-app.sh 退出分支改空 ⇒ AC2 必红（等满 5s 报超时）
MUT="$(mut_new 2)" && mut_apply "$MUT" 'if [[ "$ts" == "finished" || ( -n "$es" && "$es" != "null" ) ]]; then' 'if false; then' \
  || t4_bad "M2 变异未应用（实现写法已变：就绪门 finished 分支）"
t4_assert_eq "0" "$("$BASH_BIN" -n "$MUT" 2>&1 | grep -c . || true)" "M2 变异副本语法有效（bash -n 无输出）"
app_reset
printf '1200' > "$BE_APP_STATE/run_exit_after_ms"
printf '1' > "$BE_APP_STATE/run_exit_code"
printf 'Tool "web_search" conflicts with another tool\n' > "$BE_APP_STATE/run_screen"
C69_SCRIPT="$MUT" run_app ensure rd-fe
C69_SCRIPT=""
t4_assert_contains "$APP_ERR" "就绪门超时（rd-fe" "M2 变异点（term-app.sh finished 分支改空）⇒ 等满 5s 报超时（AC2 断言必红）"
t4_assert_not_contains "$APP_ERR" "进程已退出" "M2 变异后无「进程已退出」真因（复现用户只拿到假因）"
rm -f "$BE_APP_STATE/run_exit_after_ms" "$BE_APP_STATE/run_exit_code" "$BE_APP_STATE/run_screen"

# ---- M4（P3-4）：**只删 `exit_code` 那半条**（保留 finished 半条）⇒ AC2c 必红
#   为什么要这一条：M2 把整条改空只证明「分支在用」，证明不了「单靠 exit_code 也能拦住」。
MUT="$(mut_new 4)" && mut_apply "$MUT" 'if [[ "$ts" == "finished" || ( -n "$es" && "$es" != "null" ) ]]; then' 'if [[ "$ts" == "finished" ]]; then' \
  || t4_bad "M4 变异未应用（实现写法已变：就绪门析取行）"
t4_assert_eq "0" "$("$BASH_BIN" -n "$MUT" 2>&1 | grep -c . || true)" "M4 变异副本语法有效（bash -n 无输出）"
t4_assert_eq "0" "$(grep -cF -- '"$es" != "null"' "$(dirname "$MUT")/fleet/lib/term-app.sh" || true)" \
  'M4 变异已生效：副本里 exit_code 半条已删（0 命中）'
app_reset
printf '1200' > "$BE_APP_STATE/run_exit_after_ms"
printf '1' > "$BE_APP_STATE/run_exit_code"
printf '1' > "$BE_APP_STATE/run_exit_keep_live"
printf 'Tool "web_search" conflicts with another tool\n' > "$BE_APP_STATE/run_screen"
C69_SCRIPT="$MUT" run_app ensure rd-fe
C69_SCRIPT=""
t4_assert_contains "$APP_ERR" "就绪门超时（rd-fe" "M4 变异点（只删 exit_code 半条）⇒ 活终端+exit_code 退化成 5s 超时（AC2c 断言必红）"
t4_assert_not_contains "$APP_ERR" "进程已退出" "M4 变异后无「进程已退出」（exit_code 半条确实无人守）"
rm -f "$BE_APP_STATE/run_exit_after_ms" "$BE_APP_STATE/run_exit_code" "$BE_APP_STATE/run_exit_keep_live" "$BE_APP_STATE/run_screen"

# ---- M3：term-app.sh 仓过滤改空 ⇒ AC3 必红（同名命中多个）
MUT="$(mut_new 3)" && mut_apply "$MUT" 'if [[ -n "$repo" && ${#addrs[@]} -gt 0 ]]; then' 'if false; then' \
  || t4_bad "M3 变异未应用（实现写法已变：reclaim 的仓过滤行）"
t4_assert_eq "0" "$("$BASH_BIN" -n "$MUT" 2>&1 | grep -c . || true)" "M3 变异副本语法有效（bash -n 无输出）"
app_reset
printf '1' > "$BE_APP_STATE/allow_dup"
stub_hc run --bg --no-parent --keep --name pm --cwd "$LAB" -- sleep 900 >/dev/null
stub_hc run --bg --no-parent --keep --name pm --cwd "$OTHER" -- sleep 900 >/dev/null
C69_SCRIPT="$MUT" run_app close pm
C69_SCRIPT=""
t4_assert_contains "$APP_ERR" "同名命中多个" "M3 变异点（term-app.sh 仓过滤改空）⇒ 他仓同名挤进歧义（AC3 断言必红）"

t4_assert_eq "$MD5_BEFORE" "$(t4_fleet_md5 "$FLEET_SCRIPTS")" \
  "变异自证：仓库脚本 md5 前后一致（变异只在 \$T4_CACHE_DIR 副本）"

t4_exit
