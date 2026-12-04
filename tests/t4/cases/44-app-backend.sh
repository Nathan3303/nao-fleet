#!/usr/bin/env bash
# 用例 44 —— herdr desktop app 第二后端（T562 / Issue #168 · ADR 2026-11-24-herdr-app-backend）
#
# 形态（arch R1 定论 ③ 部分隔离）：`hc` 用**确定性替身**（fixtures/hc-double）把契约面做成可断言事实；
#   真 `hc` 的**子集往返**用**私有 core**（私有 XDG_RUNTIME_DIR/XDG_STATE_HOME + 独立 HC_SESSION）跑，
#   有 `hc` 才跑、无则 SKIP 并给理由。**绝不碰用户真实桌面版**：三件套与 socket 全指向私有根。
#
# 断言组（编号 ↔ 依据）：
#   ① AC7 静态闸：app 臂禁裸调 `hc`（唯一入口 `_term_app_exec`）+ 正控（注入裸调 ⇒ 必红）。
#   ② M2 身份闸门：三件套缺任一 / socket 不在 app core 下 / socket 不是 socket ⇒ exit 3 + 一行指路。
#   ③ AC3b：窗口未在跑 ⇒ ensure exit 3 且**未创建任何终端**（先于创建，不玩「起了再回滚」）。
#   ④ M3 放置 + 硬护栏：`--no-parent`（parent 为空）+ `--keep` + 标签 `herdr.space/tab` + doc 读回命中 + 就绪门。
#   ⑤ M3 回滚：doc 读回不命中 ⇒ kill → rm 且 fail loud（不留孤儿）。
#   ⑥ M4 就绪门：`status.app=pi ∧ state=idle` 不到 ⇒ 超时 fail loud，终端**保留**（不自动 kill）。
#   ⑦ M5 回收：`kill` → `rm` 固定顺序（live 直接 rm 必失败）、effect 复核（从 `ls --all` 消失）、拒回收自身。
#   ⑧ BR4 keep 换壳：finished 残留**不占 tab**（重建前清理）+ status 不把它当在线（`终端残留` 节）。
#   ⑨ 拆场：只清带放置标签的舰队终端（core 属桌面版，不动）。
#   ⑩ AC1 零回归：`NAO_TERMINAL` 未设/herdr 的生效后端子串逐字不变；非法值 rc=2 不变。
#   ⑪ 真 `hc`（私有 core，有则跑）：`--no-parent` 之 parent=null、live `rm` 被拒、kill→rm 往返、标签落库。
#
# 夹具：`tests/t4/fixtures/hc-double`（hc + herdr-app 替身）+ 私有 XDG 根（node unix socket）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
source "$T4_ROOT/tests/t4/lib-backend.sh"

FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"
FLEET_SCRIPTS="$T4_ROOT/.agents/scripts"                     # T567-A：文件集（入口 + fleet/lib）
FLEET_APP_MOD="$(t4_fleet_file_for "$FLEET_SCRIPTS" _term_app_exec)"   # app 实现模块（变异/注入的源）
FIXT="$T4_ROOT/tests/t4/fixtures/hc-double"
REAL_HC="$(command -v hc 2>/dev/null || true)"   # 必须在 PATH 前置替身**之前**取（否则拿到替身）
[ -x "$FIXT/hc" ] || { t4_bad "夹具缺失可执行: $FIXT/hc"; t4_exit; }
PATH="$FIXT:$PATH"; export PATH
LAB="$T4_CACHE_DIR/lab44-$$"
mkdir -p "$LAB" || { t4_bad "无法建 lab"; t4_exit; }
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }

be_app_init "$LAB" "lab44-$$" || { t4_bad "be_app_init 失败"; t4_exit; }
be_app_arm_cleanup

APP_RC=0; APP_OUT=""; APP_ERR=""
APP_OVR=()   # 覆盖项（`KEY=` 空值 = 缺参；后写覆盖先写 ⇒ 必须排在基础 env 之后）
run_app() { # 走与生产一致的 env 面（显式 NAO_TERMINAL=app + 三件套 + 私有根）
  local -a envs=(NAO_TERMINAL=app "HC_SCOPE=$BE_SESSION" HC_TERMINAL_ID=t0
    "HC_TERMINAL_SOCKET=$BE_APP_SOCK" "XDG_RUNTIME_DIR=$BE_APP_RT"
    "HC_DOUBLE_STATE=$BE_APP_STATE" "PATH=$FIXT:$PATH"
    "HOME=$LAB/.t4-home" "PI_CODING_AGENT_DIR=$LAB/.t4-home/.pi/agent")
  local script="${BE_FLEET_SCRIPT:-$LAB/.agents/scripts/nao-fleet.sh}"
  # 310 T603/AC9：app 终端仿真必须**不继承**宿主的 HERDR_* —— 显式 app ∧ HERDR_ENV=1 是矛盾守卫要拦的态
  local -a argv=(env "${T4_HERDR_UNSET_ARGS[@]}")
  argv+=("${envs[@]}")
  if (( ${#APP_OVR[@]} )); then argv+=("${APP_OVR[@]}"); fi
  argv+=(timeout "${BE_FLEET_TIMEOUT:-120}" bash "$script")
  t4_run_in_dir "$LAB" "${argv[@]}" "$@"
  APP_RC=$T4_RC; APP_OUT="$T4_OUT"; APP_ERR="$T4_ERR"
}
require_app() { [ -n "${BE_APP_STATE:-}" ] || { t4_bad "app 夹具未初始化"; t4_exit; }; }

stub_hc() { HC_DOUBLE_STATE="$BE_APP_STATE" "$FIXT/hc" "$@"; }
app_addrs() { find "$BE_APP_STATE/t" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | grep -v '^t0$' | sort -V; }
app_field() { head -1 "$BE_APP_STATE/t/$1/$2" 2>/dev/null; }
app_log() { cat "$BE_APP_STATE/log" 2>/dev/null || true; }
app_reset() {
  find "$BE_APP_STATE/t" -mindepth 1 -maxdepth 1 -type d ! -name t0 -exec rm -rf {} + 2>/dev/null || true
  find "$BE_APP_STATE/spaces" -mindepth 1 -maxdepth 1 -type f -delete 2>/dev/null || true
  : > "$BE_APP_STATE/log"
  rm -f "$BE_APP_STATE"/docver "$BE_APP_STATE"/doc_hide "$BE_APP_STATE"/ready \
        "$BE_APP_STATE"/status_app "$BE_APP_STATE"/status_state "$BE_APP_STATE"/run_fail \
        "$BE_APP_STATE"/send_fail "$BE_APP_STATE"/app_status_rc "$BE_APP_STATE"/bare_get \
        "$BE_APP_STATE"/bare_labels
}
one_addr() { local a; a="$(app_addrs | head -1)"; printf '%s' "$a"; }

# ---------------------------------------------------------------- ① AC7 静态闸（两向）
out="$(t4_scan_app_bare_hc "$FLEET_SCRIPTS")"
t4_assert_eq "" "$out" "① AC7 静态闸：app 臂裸调 hc = 0（唯一入口 _term_app_exec）"
t4_assert_eq "1" "$(t4_fleet_count '^_term_app_exec\(\) \{' "$FLEET_SCRIPTS")" \
  "① AC7 结构断言：唯一入口 \`_term_app_exec\` 恰 1 处（删/改名必红，不靠「无命中」冒充绿）"
MUT="$T4_CACHE_DIR/c44-barehc-$$.sh"
python3 - "$FLEET_APP_MOD" "$MUT" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('# >>> term-impl-app BEGIN','# >>> term-impl-app BEGIN\nhc schema >/dev/null',1))
PY
out="$(t4_scan_app_bare_hc "$MUT")"
t4_assert_contains "$out" "hc schema" "① 正控A：语句位注入裸调 ⇒ 静态闸必红（原形态不回归）"
rm -f "$MUT"
# 变异B：`command hc` 前缀（QA P2 漏检形态① —— env/`command` 前缀同样是绕过唯一入口）
python3 - "$FLEET_APP_MOD" "$MUT" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('# >>> term-impl-app BEGIN','# >>> term-impl-app BEGIN\ncommand hc schema >/dev/null',1))
PY
out="$(t4_scan_app_bare_hc "$MUT")"
t4_assert_contains "$out" "command hc schema" "① 正控B：\`command\` 前缀裸调 hc ⇒ 必红（QA 漏检形态）"
rm -f "$MUT"
# 变异C：前置 env 赋值（`HC_SOCKET=x hc ls` —— 绕过入口的 socket 归一化）
python3 - "$FLEET_APP_MOD" "$MUT" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('# >>> term-impl-app BEGIN','# >>> term-impl-app BEGIN\nHC_SOCKET=/tmp/x.sock hc ls >/dev/null',1))
PY
out="$(t4_scan_app_bare_hc "$MUT")"
t4_assert_contains "$out" "HC_SOCKET=/tmp/x.sock hc ls" "① 正控C：env 前缀 ⇒ 必红（QA 漏检形态）"
rm -f "$MUT"
# 变异D：整删/改名唯一入口（「无命中即绿」的根因）
python3 - "$FLEET_APP_MOD" "$MUT" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('_term_app_exec() {','_term_app_exec_gone() {',1))
PY
out="$(t4_scan_app_bare_hc "$MUT")"
t4_assert_contains "$out" "MISSING_ENTRY" "① 正控D：删/改名入口 ⇒ 结构断言必红（不靠痕量命中）"
rm -f "$MUT"
# 正控E–I（T563/AC1）：**关键字位就是命令位**（旧前缀组只认行首/管道/命令替换 ⇒ 漏检）
# 正控J–M（T563/P3-2）：`sudo` 前缀（含带选项/参数）、case 分支位（`pat) hc`、`* ) hc`）同样漏检
for kw in 'if hc ls' 'then hc ls' '! hc ls' 'while hc ls' 'command -p hc ls' 'sudo hc ls' 'up) hc ls' '*) hc ls' \
          'sudo -u root hc ls' 'sudo -Eu www-data hc ls' '* ) hc ls'; do
  python3 - "$FLEET_APP_MOD" "$MUT" "$kw" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('# >>> term-impl-app BEGIN','# >>> term-impl-app BEGIN\n'+sys.argv[3]+' >/dev/null',1))
PY
  out="$(t4_scan_app_bare_hc "$MUT")"
  t4_assert_contains "$out" "$kw" "① 正控（命令位）：\`$kw\` ⇒ 必红"
  rm -f "$MUT"
done
# 负控（防空转）：非调用形态 / 存在性探测不得误报
python3 - "$FLEET_APP_MOD" "$MUT" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
add='\n'.join(['hc_ls x >/dev/null','_hc_wrapper ls','command -v hc >/dev/null',
                't4_require_cmd hc','case "$x" in *) :;; esac'])
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('# >>> term-impl-app BEGIN','# >>> term-impl-app BEGIN\n'+add,1))
PY
out="$(t4_scan_app_bare_hc "$MUT")"
t4_assert_eq "" "$out" "① 负控：\`hc_ls\` / \`_hc_wrapper\` / \`command -v hc\` / \`t4_require_cmd hc\` / 非 hc 的 case 分支 均不得误报（白名单不空转）"
rm -f "$MUT"
# 负控2（T563/P3-2 防假阳）：`sudo` 只吃「选项 + 选项自带的那个参数」，不吃任意单词；
#   模式字符类不含 `(` ⇒ `(herdr|tmux)` 这类正则字面量不得被当成 case 臂（T558 踩过的假阳）
python3 - "$FLEET_APP_MOD" "$MUT" <<'PY'
import sys
src=open(sys.argv[1],encoding='utf-8').read()
add='\n'.join(['sudo grep hc /tmp/f >/dev/null','sudo -u root grep hc /tmp/f >/dev/null',
                'printf "%s\\n" "(herdr|tmux)"','echo "hc ls"'])
open(sys.argv[2],'w',encoding='utf-8').write(src.replace('# >>> term-impl-app BEGIN','# >>> term-impl-app BEGIN\n'+add,1))
PY
out="$(t4_scan_app_bare_hc "$MUT")"
t4_assert_eq "" "$out" "① 负控2：\`sudo grep hc\` / \`sudo -u root grep hc\` / \`(herdr|tmux)\` 字面量 / 引号内\`hc ls\` 均不得误报（假阳比漏检更有害）"
rm -f "$MUT"

# ---------------------------------------------------------------- ② M2 身份闸门
APP_OVR=("HC_SCOPE=")
run_app status
t4_assert_eq "3" "$APP_RC" "② 缺 HC_SCOPE ⇒ exit 3"
t4_assert_contains "$APP_ERR" "HC_SCOPE" "② 指路点名 HC_SCOPE"
APP_OVR=("HC_TERMINAL_ID=")
run_app status
t4_assert_eq "3" "$APP_RC" "② 缺 HC_TERMINAL_ID ⇒ exit 3"
APP_OVR=("HC_TERMINAL_SOCKET=")
run_app status
t4_assert_eq "3" "$APP_RC" "② 缺 HC_TERMINAL_SOCKET ⇒ exit 3"
APP_OVR=("HC_TERMINAL_SOCKET=/tmp/nao44-notapp/c.sock")
run_app status
t4_assert_eq "3" "$APP_RC" "② socket 不在 app core 下 ⇒ exit 3"
t4_assert_contains "$APP_ERR" "herdr-core" "② 指路说明应在 herdr-core 下"
printf '' > "$BE_APP_RT/herdr-core/notasock"
APP_OVR=("HC_TERMINAL_SOCKET=$BE_APP_RT/herdr-core/notasock")
run_app status
t4_assert_eq "3" "$APP_RC" "② socket 存在但不是 socket ⇒ exit 3"
t4_assert_contains "$APP_ERR" "不是 socket" "② 区分「未运行/非 socket」"
APP_OVR=()

# ---------------------------------------------------------------- ③ AC3b 窗口未在跑
app_reset
printf '1' > "$BE_APP_STATE/app_status_rc"
run_app ensure rd-fe
t4_assert_eq "3" "$APP_RC" "③ 窗口未在跑 ⇒ ensure exit 3"
t4_assert_contains "$APP_ERR" "desktop app 未在运行" "③ 指路说明「先打开 app 窗口」"
t4_assert_eq "" "$(app_addrs)" "③ **未创建任何终端**（先于创建判前提）"
t4_assert_not_contains "$(app_log)" "run " "③ 桩调用日志里没有 hc run"
rm -f "$BE_APP_STATE/app_status_rc"

# ---------------------------------------------------------------- ④ M3 放置 + 硬护栏
app_reset
run_app ensure rd-fe
t4_assert_eq "0" "$APP_RC" "④ ensure rc=0（app 后端）"
A1="$(one_addr)"
t4_assert_eq "rd-fe" "$(app_field "$A1" name)" "④ 终端名 = 会话名（rd-fe）"
t4_assert_eq "" "$(app_field "$A1" parent)" "④ 硬护栏①：--no-parent ⇒ parent 为空（否则父终端退出会带走子终端）"
t4_assert_eq "1" "$(app_field "$A1" keep)" "④ 硬护栏①：--keep 已传（core 丢失后原地换 shell）"
t4_assert_ne "" "$(app_field "$A1" space)" "④ 放置：space 标签已写"
t4_assert_ne "" "$(app_field "$A1" tab)" "④ 放置：tab 标签（= 会话名）已写"
doc="$(stub_hc connect <<< '{"jsonrpc":"2.0","id":1,"method":"doc.get","params":{"name":"herdr-app"}}')"
t4_assert_contains "$doc" "\"terminal\":\"$A1\"" "④ 硬护栏④：doc.get 里终端落在目标 tab 树（不用 where）"
t4_assert_contains "$APP_OUT" "已拉起 1 个会话" "④ 摘要计数（成功 1）"

# ---------------------------------------------------------------- ⑤ M3 回滚（doc 读回不命中）
app_reset
printf 't1' > "$BE_APP_STATE/doc_hide"
run_app ensure rd-fe
t4_assert_contains "$APP_OUT$APP_ERR" "放置验证失败" "⑤ 读回不命中 ⇒ fail loud 点名放置验证"
t4_assert_contains "$(app_log)" "kill t1" "⑤ 回滚先 kill"
t4_assert_contains "$(app_log)" "rm t1" "⑤ 回滚再 rm（顺序不可反）"
t4_assert_eq "" "$(one_addr)" "⑤ 回滚后不留孤儿终端"
rm -f "$BE_APP_STATE/doc_hide"

# ---------------------------------------------------------------- ⑥ M4 就绪门超时
app_reset
printf 'never' > "$BE_APP_STATE/ready"
run_app ensure rd-fe
t4_assert_contains "$APP_OUT$APP_ERR" "就绪门超时" "⑥ 5s 内无 pi/idle ⇒ 超时 fail loud"
A6="$(one_addr)"
t4_assert_ne "" "$A6" "⑥ 超时终端**保留**（不自动 kill：留证据人工核对）"
t4_assert_eq "live" "$(app_field "$A6" state)" "⑥ 终端仍 live"
rm -f "$BE_APP_STATE/ready"

# ---------------------------------------------------------------- ⑦ M5 回收（kill → rm）
app_reset
run_app ensure rd-fe
A7="$(one_addr)"
: > "$BE_APP_STATE/log"
run_app close rd-fe --force
t4_assert_eq "0" "$APP_RC" "⑦ close rc=0"
log7="$(app_log)"
t4_assert_contains "$log7" "kill $A7" "⑦ 回收走 kill"
t4_assert_contains "$log7" "rm $A7" "⑦ 回收走 rm"
t4_assert_eq "kill" "$(printf '%s\n' "$log7" | grep -E "^(kill|rm) $A7$" | head -1 | cut -d' ' -f1)" "⑦ 顺序：kill 在 rm 之前"
t4_assert_not_contains "$(stub_hc ls --all --json)" "\"address\":\"$A7\"" "⑦ effect 判据：已从 ls --all 消失"

# ---------------------------------------------------------------- ⑧ BR4 keep 换壳（finished 残留）
app_reset
run_app ensure rd-fe
A8="$(one_addr)"
stub_hc kill "$A8" >/dev/null 2>&1
t4_assert_eq "finished" "$(app_field "$A8" state)" "⑧ 夹具：终端已 finished（pi 退出、壳保留）"
run_app status
t4_assert_not_contains "$APP_OUT" "✓ rd-fe" "⑧ 残留不得判「在线」"
t4_assert_contains "$APP_OUT" "终端残留" "⑧ status 单列「终端残留」（name 命中 ≠ 在线）"
run_app ensure rd-fe
t4_assert_contains "$APP_OUT$APP_ERR" "清理残留（finished）" "⑧ 重建前清理 finished 残留（否则 tab 被永久占用）"
t4_assert_ne "" "$(one_addr)" "⑧ 重建后新终端在"

# ---------------------------------------------------------------- ⑨ 拆场
app_reset
run_app ensure rd-fe
run_app ensure qa
t4_assert_eq "2" "$(app_addrs | grep -c . || true)" "⑨ 前置：两个舰队终端"
run_app cleanup --session "$BE_SESSION" --force
t4_assert_eq "" "$(app_addrs)" "⑨ 拆场清掉带放置标签的舰队终端"
t4_assert_ne "" "$(app_field t0 name)" "⑨ 自身/非舰队终端不动（t0 仍记录在案）"

# ---------------------------------------------------------------- ⑩ AC1 零回归（herdr 文案逐字）
# >>> default-value-probe BEGIN（唯一允许 unset/清空 NAO_TERMINAL 的位置：验「默认 = herdr」）
#   本块断言的是**默认值**（未设 ⇒ herdr）⇒ 必须登记在 cases/06 的默认值探针白名单；
#   若日后改成非默认值断言，必须移出白名单（维护约束见 docs/reports/168-impl-rd-infra.md §六）
t4_run_in_dir "$LAB" env -u NAO_TERMINAL -u HC_SCOPE -u HC_TERMINAL_ID -u HC_TERMINAL_SOCKET \
  -u HC_DOUBLE_STATE -u XDG_RUNTIME_DIR bash "${BE_FLEET_SCRIPT:-$LAB/.agents/scripts/nao-fleet.sh}" check
# >>> default-value-probe END
t4_assert_contains "$T4_OUT" "生效后端 NAO_TERMINAL=herdr（形态 TUI；desktop app 走 NAO_TERMINAL=app" "⑩ 未设 ⇒ herdr 生效后端文案 = AC4 新口径（AC1 允许面第 5 类：仅此一行）"
t4_run_in_dir "$LAB" env "${T4_HERDR_UNSET_ARGS[@]}" NAO_TERMINAL=app bash "${BE_FLEET_SCRIPT:-$LAB/.agents/scripts/nao-fleet.sh}" check
t4_assert_contains "$T4_OUT" "生效后端 NAO_TERMINAL=app（第二后端" "⑩ app ⇒ 打印第二后端（不谎报唯一）"
t4_run_in_dir "$LAB" env NAO_TERMINAL=bogus bash "${BE_FLEET_SCRIPT:-$LAB/.agents/scripts/nao-fleet.sh}" status
t4_assert_eq "2" "$T4_RC" "⑩ 非法后端值 rc=2（用法守卫不变）"

# ---------------------------------------------------------------- ⑫ AC8 契约缺失 fail loud
#   app 的 doc/labels/status 都是**非版本化**契约（arch R2）：缺失时必须点名「不支持」，
#   不得退化成「当作空闲/空布局继续跑」。
app_reset
printf '0' > "$BE_APP_STATE/docver"
run_app ensure rd-fe
t4_assert_eq "1" "$APP_RC" "⑫ doc.get value=null（窗口未开/版本过旧）⇒ ensure 非 0（die）"
t4_assert_contains "$APP_ERR" "布局文档不可用" "⑫ 点名「布局文档不可用」，不按空布局继续"
printf '9' > "$BE_APP_STATE/docver"
run_app ensure rd-fe
t4_assert_eq "1" "$APP_RC" "⑫ doc version=9 < 10 ⇒ ensure 非 0"
t4_assert_contains "$APP_ERR" "版本不支持" "⑫ 点名「当前 desktop app 版本不支持放置契约」"
rm -f "$BE_APP_STATE/docver"
# 契约缺字段（无 labels/status）：不得判「在线」，也不得当成空闲
printf '1' > "$BE_APP_STATE/bare_get"
run_app ensure rd-fe
# T563/AC5 后：缺 status ⇒ 就绪门永远验不出 idle ⇒ **全部失败 ⇒ rc=1**（这正是要的 fail loud，
#   不是 die：终端已建出且保留，属「建了但无法确认就绪」）。
t4_assert_eq "1" "$APP_RC" "⑫ 缺 status ⇒ 就绪门无法确认 ⇒ rc=1（fail loud，非 die）"
t4_assert_contains "$APP_ERR" "就绪门超时" "⑫ 点名就绪门超时（不退化空闲、不静默成功）"
t4_assert_not_contains "$APP_ERR" "版本不支持" "⑫ 不误报「版本不支持」（契约缺字段 ≠ 版本旧）"
run_app status
# T597（PM 裁定）：**label 不全 ⇒ 归属不可判定**（与本行有无 status 无关）⇒ 行内 `?`，不再落「集成缺失」。
t4_assert_contains "$APP_OUT" "? rd-fe" "⑫ 缺 labels（连带缺 status）⇒ 行内「? 不可判定」（不退化 idle）"
t4_assert_not_contains "$APP_OUT" "✓ rd-fe" "⑫ 缺 status 不得判在线"
# 不丢失信号：`integration-missing`（labels **齐**、但 hook/status 缺）仍是独立分支存在
t4_assert_contains "$(sed -n '/^_term_app_liveness()/,/^}/p' "$(t4_fleet_file_for "$LAB/.agents/scripts" _term_app_liveness)")" \
  'v="integration-missing"' "⑫ 静态：labels 齐而 hook 缺的 integration-missing 分支仍在（没被这次收敛吞掉）"
rm -f "$BE_APP_STATE/bare_get"
# 子形态（PM 裁定）：只缺 labels、status 仍 idle ⇒ **unknown + 一行 warn，不判在线/不可投递**。
#   理由：真 hc 恒给 `"labels":{}`，单缺键不构成「版本不支持」；但「同名未放置终端」会让 close
#   因同名多命中而拒 —— 残余风险必须显式喊出（warn），不得静默当作可投递。
app_reset
env HC_DOUBLE_STATE="$BE_APP_STATE" "$FIXT/hc" run --bg --no-parent --keep \
  --name rd-fe --cwd "$LAB" --label herdr.space=spx --label herdr.tab=tbx --label nao.name=rd-fe -- true >/dev/null
printf '1' > "$BE_APP_STATE/bare_labels"
run_app status
# T597（P3 信号收敛）：同一事实只在**行内**呈现一次（`? 不可判定` + 处置行）；
#   旧的两处（顶部 warn「集成缺 labels」与投递节「不可投递（unknown…）」）已按裁定删除。
t4_assert_contains "$APP_OUT" "? rd-fe" "⑫ 子形态：只缺 labels ⇒ 行内「?」（不可判定）"
t4_assert_eq "0" "$(grep -c '集成缺 labels' <<< "$APP_ERR" || true)" "⑫ 子形态：**不再**打顶部 warn（信号收敛到一处）"
t4_assert_eq "1" "$(grep -c '不可判定' <<< "$APP_OUT" || true)" "⑫ 子形态：不可判定信号**恰 1 处**（grep -c）"
t4_assert_not_contains "$APP_OUT" "✓ rd-fe" "⑫ 子形态：缺 labels 不判在线（unknown，不退化 idle）"
rm -f "$BE_APP_STATE/bare_labels"
run_app status
t4_assert_not_contains "$APP_ERR" "集成缺 labels" "⑫ 负控：labels 齐全 ⇒ 无该 warn（判据不空转）"
app_reset

# ---------------------------------------------------------------- ⑬ T563/AC2：unknown ⇒ ensure fail-closed
#   缺 labels 的**在场终端**不得被当成「不在运行」而拉起第二个（否则同名多命中，close 随即拒）。
app_reset
env HC_DOUBLE_STATE="$BE_APP_STATE" "$FIXT/hc" run --bg --no-parent --keep \
  --name rd-fe --cwd "$LAB" --label herdr.space=spx --label herdr.tab=tbx --label nao.name=rd-fe -- true >/dev/null
n_before="$(app_addrs | grep -c . || true)"
printf '1' > "$BE_APP_STATE/bare_labels"
run_app ensure rd-fe
t4_assert_eq "1" "$APP_RC" "⑬ AC2：unknown（缺 labels）⇒ ensure 拒绝（rc=1，不静默拉第二个）"
t4_assert_contains "$APP_ERR" "无法确认放置归属" "⑬ AC2：一行指路点名「无法确认放置归属」"
t4_assert_contains "$APP_ERR" "确需重开请加 --force" "⑬ AC2：指路给 --force 出口"
t4_assert_eq "$n_before" "$(app_addrs | grep -c . || true)" "⑬ AC2：未新起终端（fail-closed 生效）"
# 负控：labels 齐全 ⇒ 同一路径不得出现该拒绝（判据不空转）
rm -f "$BE_APP_STATE/bare_labels"
run_app ensure rd-fe
t4_assert_not_contains "$APP_ERR" "无法确认放置归属" "⑬ 负控：labels 齐全 ⇒ 无该拒绝行"
t4_assert_eq "0" "$APP_RC" "⑬ 负控：labels 齐全 ⇒ 走正常拉起（rc=0，不再判 unknown）"

# ---------------------------------------------------------------- ⑬ 纯跳过（QA P2-1）
#   旧断言「已在运行 ⇒ 纯跳过 ⇒ rc=0（幂等 effect=0）」是**空转绿**：常驻重复 ensure 会递增槽位
#   （S3 既有设计，见 cases/22「常驻重复 ensure 会递增槽位」）⇒ 那次 rc=0 实际来自「成功拉起第二个」，
#   纯跳过分支一条断言都没覆盖。修法 = 按既有口径构造真跳过：**同 role+task 派生**的二次 ensure
#   （与 cases/22 AC2 同形态），并用「第二次后终端数不变」钉住 effect=0 —— 跳过被改坏时必红。
app_reset
run_app ensure --task T1 rd-fe
t4_assert_eq "0" "$APP_RC" "⑬ 纯跳过夹具：首次 ensure（派生 T1）rc=0"
t4_assert_eq "1" "$(grep -cF '[app] 已拉起' <<< "$APP_OUT" || true)" "⑬ 纯跳过夹具：首次恰 1 行 [app] 已拉起"
n_skip="$(app_addrs | grep -c . || true)"
t4_assert_eq "1" "$n_skip" "⑬ 纯跳过夹具：场面上恰 1 个终端"
run_app ensure --task T1 rd-fe
t4_assert_eq "0" "$APP_RC" "⑬ 纯跳过：二次 ensure（同名派生已在运行）⇒ rc=0（幂等重跑不报失败）"
t4_assert_eq "0" "$(grep -cF '[app] 已拉起' <<< "$APP_OUT" || true)" "⑬ 纯跳过：零假行（不另起第二个终端）"
t4_assert_contains "$APP_ERR" "已在运行" "⑬ 纯跳过：warn 点名「已在运行」"
t4_assert_contains "$APP_ERR" "跳过" "⑬ 纯跳过：warn 点名「跳过」"
t4_assert_contains "$APP_OUT" "（成功 0 / 跳过 1 / 失败 0）" "⑬ 纯跳过：摘要三类 = 0/1/0"
t4_assert_eq "$n_skip" "$(app_addrs | grep -c . || true)" "⑬ 纯跳过：终端数不变（effect=0）"

# ---------------------------------------------------------------- ⑭ T563/AC5：全败 ⇒ rc=1
app_reset
printf '1' > "$BE_APP_STATE/run_fail"
run_app ensure rd-fe
t4_assert_eq "1" "$APP_RC" "⑭ AC5：全败（实际拉起成功 0）⇒ rc=1"
t4_assert_contains "$APP_ERR" "均未拉起" "⑭ AC5：一行汇总「全部 N 个角色均未拉起」"
rm -f "$BE_APP_STATE/run_fail"
# 负控：有成功 ⇒ rc=0（不得一律报失败）
app_reset
run_app ensure rd-fe
t4_assert_eq "0" "$APP_RC" "⑭ 负控：有成功 ⇒ rc=0"
app_reset

# ---------------------------------------------------------------- ⑪ 真 hc（私有 core；无则 SKIP）
if [ -z "$REAL_HC" ]; then
  t4_skip "真 hc 子集往返（本机无 hc；夹具已覆盖契约面，真机往返归人工验收）"
else
  RRT="$T4_CACHE_DIR/apprt-real-$$"
  mkdir -p "$RRT" || t4_bad "无法建真 hc 私有运行时根"
  SESS="nao-t4-real-$$"
  racc() { XDG_RUNTIME_DIR="$RRT" XDG_STATE_HOME="$RRT/state" HC_SESSION="$SESS" "$REAL_HC" "$@" 2>&1; }
  out="$(racc run --bg --no-parent --keep --name rd-t4-real --label herdr.space=spreal --label herdr.tab=tbreal -- sleep 3 || true)"
  raddr="$(sed -n 's/.*"address":"\([^"]*\)".*/\1/p' <<< "$out" | head -1)"
  if [ -z "$raddr" ]; then
    t4_skip "真 hc 起终端失败（私有 core 未就绪）：$(printf '%s' "$out" | head -c 120)"
  else
    g="$(racc get "$raddr" --json || true)"
    t4_assert_contains "$g" '"parent":null' "⑪ 真 hc：--no-parent ⇒ parent=null（否则父终端结束带走子终端）"
    t4_assert_contains "$g" '"herdr.space":"spreal"' "⑪ 真 hc：label herdr.space 落库"
    rm_live="$(racc rm "$raddr")"; rm_live_rc=$?
    t4_assert_ne "0" "$rm_live_rc" "⑪ 真 hc：live 直接 rm 必失败（顺序 kill → rm 的依据）"
    t4_assert_contains "$rm_live" "live" "⑪ 真 hc：失败原因点名 live（kind 判据，不看 rc 文案）"
    racc kill "$raddr" >/dev/null 2>&1 || true
    racc rm "$raddr" >/dev/null 2>&1; rm_after_rc=$?
    t4_assert_eq "0" "$rm_after_rc" "⑪ 真 hc：kill 后 rm 成功"
    t4_assert_not_contains "$(racc ls --all --json || true)" "\"address\":\"$raddr\"" "⑪ 真 hc：往返后从 ls --all 消失"
  fi
  # 该运行时根下的 herdr-core 进程数（/proc 扫描：comm + environ；零外部依赖，不借 ss/lsof）
  rrt_procs() {
    local d n=0
    for d in /proc/[0-9]*; do
      [ -r "$d/comm" ] || continue
      [ "$(cat "$d/comm" 2>/dev/null)" = "herdr-core" ] || continue
      if tr '\0' '\n' < "$d/environ" 2>/dev/null | grep -qxF "XDG_RUNTIME_DIR=$RRT"; then n=$((n+1)); fi
    done
    printf '%s' "$n"
  }
  # 收掉私有 core（本场 session）。判据 = **effect（进程消失），不信 rc**：
  #   `hc server` 只有 start/stop/status/restart；写成 `kill` ⇒ rc=2 usage 错误，被 `|| true` 吞掉
  #   ⇒ 旧写法每跑泄漏 2 个真 herdr-core（serve + holder），D1 见 docs/reports/572-defects.md。
  XDG_RUNTIME_DIR="$RRT" XDG_STATE_HOME="$RRT/state" HC_SESSION="$SESS" "$REAL_HC" server stop >/dev/null 2>&1 || true
  rrt_left="$(rrt_procs)"
  for _i in $(seq 1 50); do [ "$rrt_left" = "0" ] && break; sleep 0.1; rrt_left="$(rrt_procs)"; done
  t4_assert_eq "0" "$rrt_left" "⑪ 真 hc 收尾 effect：私有运行时根下 0 个 herdr-core 进程（D1 回归）"
  _t4_rm_cache_dir "$RRT"   # 删除走 lib.sh 单点（cases/14 ⑳ 断言删除语句全仓唯一）
fi

# ================================================================ ⑭ T595-A（Issue #273）：跨仓同名解阻塞
#   ① `_ensure_pick_num` 的占用统计：**app 看全局**（`hc` 名字 per-core 全局唯一）· herdr 仍按本 ws
#   ② 只对 `name_taken` 让号重试（其它错误照旧 fail loud）· 槽位段 **2..9**（扩容属命名契约变更，另立）
#   每组的**变异**都实跑过（删掉全局来源 ⇒ 本条必红；见各条注释）。
app_reset
mkdir -p "$LAB/repo-a" "$LAB/repo-b"
run_app ensure "pm@$LAB/repo-a"
t4_assert_eq "0" "$APP_RC" "⑭① 仓 A：ensure pm rc=0"
run_app ensure "pm@$LAB/repo-b"
t4_assert_eq "0" "$APP_RC" "⑭① 仓 B：ensure pm rc=0（app 名字全局唯一，不再撞 name_taken）"
_ｎ="$(for a in $(app_addrs); do app_field "$a" name; done | tr '\n' ' ')"
# 变异：删掉 `term_live_peer_names` 那个 while 循环 ⇒ 仓 B 仍取 `pm` ⇒ 替身按真机语义回 name_taken ⇒ 本条红
t4_assert_contains "$_ｎ" "pm2" "⑭① 仓 B 的终端名 = pm2（名字 per-core 全局唯一 ⇒ 槽位 1 已被占）"
# 变异：删掉 `_ensure_pick_num` 里的 `term_live_peer_names` 循环 ⇒ 仓 B 先取 `pm` 撞 name_taken
#   （靠 §②b 的重试也能成功，但会多一次失败尝试 + 一行「让号重试」）⇒ 本条必红。
t4_assert_not_contains "$APP_OUT$APP_ERR" "让号重试" \
  "⑭① 仓 B **不是**靠撞名后重试成功的（全局占用统计在 pick 阶段就避开；变异必红）"

# ② 手工占名：hc run 直接占住 `pm` 与 `pm2` ⇒ ensure pm 让号到 `pm3`（不是失败）
app_reset
# 占名终端要带**齐全 labels**（否则 `running_verdict` = unknown，按 T563/AC2 fail-closed 拒绝——
#   那条语义在 ⑬ 已单独钉住，这里要验的是「归属可判 ⇒ 让号」，两件事不能混）
stub_hc run --bg --no-parent --keep --name pm  --cwd "$LAB/repo-b" \
  --label herdr.space=spx --label herdr.tab=tbx --label nao.name=pm  -- true >/dev/null
stub_hc run --bg --no-parent --keep --name pm2 --cwd "$LAB/repo-b" \
  --label herdr.space=spx --label herdr.tab=tby --label nao.name=pm2 -- true >/dev/null
run_app ensure "pm@$LAB/repo-a"
t4_assert_eq "0" "$APP_RC" "⑭② 目标基名被手工占用 ⇒ ensure 仍成功（让号，不是失败）"
_ｎ2="$(for a in $(app_addrs); do app_field "$a" name; done | tr '\n' ' ')"
t4_assert_contains "$_ｎ2" "pm3" "⑭② 占名（全局可见）⇒ 槽位直接取 3（下一档；不撞、不硬重试）"
# ②b 竞态：pick 时看不见、run 时才撞（替身 `name_taken_once`）⇒ **只有这一种错误**会让号重试
app_reset
: > "$BE_APP_STATE/name_taken_once"
run_app ensure "rd-fe@$LAB/repo-a"
t4_assert_eq "0" "$APP_RC" "⑭②b 竞态 name_taken ⇒ 让号后仍成功（rc=0）"
t4_assert_contains "$APP_OUT$APP_ERR" "让号" "⑭②b 让号有一行可读日志（不是静默改名）"
_ｎ3="$(for a in $(app_addrs); do app_field "$a" name; done | tr '\n' ' ')"
t4_assert_contains "$_ｎ3" "rd-fe2" "⑭②b 让号结果 = rd-fe2（下一个槽位，而不是同名硬重试）"

# ③ 非 name_taken 不重试：run_fail ⇒ 只调 1 次 run，rc≠0，且不出现「让号」
app_reset
: > "$BE_APP_STATE/run_fail"
run_app ensure "qa@$LAB/repo-a"
rm -f "$BE_APP_STATE/run_fail"
t4_assert_ne "0" "$APP_RC" "⑭③ run_fail（非 name_taken）⇒ rc≠0（照旧 fail loud）"
t4_assert_not_contains "$APP_OUT$APP_ERR" "让号" "⑭③ 非 name_taken ⇒ **不**让号重试（语义不放大）"
t4_assert_eq "1" "$(grep -c '^run ' "$BE_APP_STATE/log" 2>/dev/null || true)" \
  "⑭③ 恰 1 次 hc run 调用（重试只留给 name_taken）"

# ④ 不回归：占用来源按后端分叉 + 槽位段到 99（静态面，改实现即红）
PICK_BODY="$(sed -n '/^_ensure_pick_num()/,/^}/p' "$(t4_fleet_file_for "$LAB/.agents/scripts" _ensure_pick_num)")"
t4_assert_contains "$PICK_BODY" 'for n in "" 2 3 4 5 6 7 8 9' "⑭④ 槽位段仍是 2..9（扩容属命名契约变更，本单不做；改成 99 ⇒ 本条必红）"
t4_assert_contains "$PICK_BODY" "term_live_peer_names" "⑭④ 占用统计含后端相关来源（app 全局 / herdr 本 ws）"
APP_LIB="$(t4_fleet_file_for "$LAB/.agents/scripts" term_live_peer_names)"
t4_assert_contains "$(sed -n '/^term_live_peer_names()/,/^}/p' "$APP_LIB")" '[[ "$(term_label)" == "app" ]] || return 0' \
  "⑭④ herdr 不并全局名（同名合法；改成全局即回归 ⇒ 本条必红）"

# ⑭⑤ 正反两向（QA 阻断 2）：同名终端**标签是否完整**决定「让号」还是「拒绝」
#   反（缺 label）：真 hc 语义下这类终端对 `running_verdict` 是 absent（ws 外看不见）⇒ 旧实现会静默起 role2
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd "$LAB/repo-b" -- true >/dev/null   # 一个 label 都不带
_n_before="$(app_addrs | grep -c . || true)"
run_app ensure "rd-be@$LAB/repo-a"
t4_assert_ne "0" "$APP_RC" "⑭⑤ 零 label 同名 ⇒ 拒绝（rc≠0，不静默起 rd-be2）"
t4_assert_contains "$APP_ERR" "缺身份标签" "⑭⑤ 点名「缺身份标签」（不是含糊失败）"
t4_assert_contains "$APP_ERR" "hc kill" "⑭⑤ 指路给可执行处置（hc ls / hc kill 或 close --force）"
t4_assert_eq "$_n_before" "$(app_addrs | grep -c . || true)" "⑭⑤ **不新增终端**（fail-closed 生效）"
# 不覆盖（明示）：`status` 对「零 label 的活终端」仍会误报「未运行」—— 那是 status 侧的红线
#   （「读不到不得当成不存在」，T574/T558 P0 同族），已单独登记 **T597 / Issue #281**，不在本单夹带。
#   原这里有一条 `status 输出含 rd-be` 的断言：对每个角色都会打一行 ⇒ **恒真（T589 R3 族）**，已删。
# 正（完整 label 的 ws 外同名）⇒ 让号成功
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd "$LAB/repo-b" \
  --label herdr.space=spx --label herdr.tab=tbx --label nao.name=rd-be -- true >/dev/null
run_app ensure "rd-be@$LAB/repo-a"
t4_assert_eq "0" "$APP_RC" "⑭⑤ 完整 label 的 ws 外同名 ⇒ 让号成功（本单要的正常路径）"
_n_after="$(for a in $(app_addrs); do app_field "$a" name; done | tr '\n' ' ')"
t4_assert_contains "$_n_after" "rd-be2" "⑭⑤ 让号结果 = rd-be2（而不是失败）"

# ================================================================ ⑮ T597（Issue #281）：status 对「同名但缺身份标签」的活终端必须报「不可判定」
#   红线族「读不到不得当成不存在」。三条夹具：零 label / 只有 nao.name / 正常（label 齐）。
#   变异：把 `_term_app_liveness` 的 unknown 分支删掉（unknown 折回 absent）⇒ ⑮①② 必红。
#   注：夹具终端 cwd 必须**在本仓外**（/tmp）才会走到「repo 过滤后为空」那条路径 —— QA 现场就是这种。
jstate() {  # <role> → json 里该角色的 state
  run_app status --json
  printf '%s' "$APP_OUT" | node -e 'let b="";process.stdin.on("data",d=>b+=d).on("end",()=>{const j=JSON.parse(b);const r=j.roles.find(x=>x.role===process.argv[1]);console.log(r?r.state:"<缺失>")})' "$1" 2>/dev/null || true
}

# ⑮① 零 label（同名、live、本仓外）
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd /tmp -- true >/dev/null
run_app status
t4_assert_contains "$APP_OUT" "? rd-be" "⑮① 零 label ⇒ 显示「?」（不是「未运行」）"
t4_assert_contains "$APP_OUT" "不可判定" "⑮① 点名「不可判定」"
t4_assert_contains "$APP_OUT" "hc kill" "⑮① 给一行处置指路（hc get / hc label / hc kill）"
t4_assert_not_contains "$APP_OUT" "· rd-be        未运行" "⑮① **不得**报「未运行」（实际在跑）"

# ⑮② 只有 nao.name（部分 label）
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd /tmp --label nao.name=rd-be -- true >/dev/null
run_app status
t4_assert_contains "$APP_OUT" "? rd-be" "⑮② 部分 label ⇒ 同样显示「?」"
t4_assert_contains "$APP_OUT" "不可判定" "⑮② 同样报「不可判定」"

# ⑮③ 正常终端（label 齐、本仓内）⇒ 显示不变（不回归）
app_reset
stub_hc run --bg --no-parent --keep --name rd-fe --cwd "$LAB" \
  --label herdr.space=spx --label herdr.tab=tbx --label nao.name=rd-fe -- true >/dev/null
run_app status
t4_assert_contains "$APP_OUT" "✓ rd-fe" "⑮③ 正常终端仍显示「✓ 在线」（不回归）"
t4_assert_not_contains "$APP_OUT" "? rd-fe" "⑮③ 正常终端不出「?」行"

# ⑮④ `--json` 三态可区分（online / unknown / absent）
app_reset
stub_hc run --bg --no-parent --keep --name rd-fe --cwd "$LAB" \
  --label herdr.space=spx --label herdr.tab=tbx --label nao.name=rd-fe -- true >/dev/null
t4_assert_eq "online" "$(jstate rd-fe)" "⑮④ --json：正常 ⇒ state=online"
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd /tmp -- true >/dev/null
t4_assert_eq "unknown" "$(jstate rd-be)" "⑮④ --json：缺身份标签 ⇒ state=unknown"
app_reset
t4_assert_eq "absent" "$(jstate rd-be)" "⑮④ --json：确实没有 ⇒ state=absent（三态互不相同）"

# ⑮⑤ 仓内 + 零 label / 部分 label（**真实场景**：舰队终端 cwd 就是仓根）
#   QA 指出：只在非 git 的 $LAB 下测 ⇒ 永远走「过滤后为空」分支，仓内路径不被测。这里用**真 git 仓**。
GITLAB="$T4_CACHE_DIR/lab44-git-$$"; rm -rf "$GITLAB"; mkdir -p "$GITLAB"
git -C "$GITLAB" init -q 2>/dev/null && git -C "$GITLAB" config user.email t4@example.invalid && git -C "$GITLAB" config user.name t4
status_in_gitlab() {
  t4_run_in_dir "$GITLAB" env "${T4_HERDR_UNSET_ARGS[@]}" NAO_TERMINAL=app "HC_SCOPE=$BE_SESSION" HC_TERMINAL_ID=t0 \
    "HC_TERMINAL_SOCKET=$BE_APP_SOCK" "XDG_RUNTIME_DIR=$BE_APP_RT" "HC_DOUBLE_STATE=$BE_APP_STATE" \
    "PATH=$FIXT:$PATH" "HOME=$LAB/.t4-home" "PI_CODING_AGENT_DIR=$LAB/.t4-home/.pi/agent" \
    timeout 120 bash "$LAB/.agents/scripts/nao-fleet.sh" "$@"
  APP_RC=$T4_RC; APP_OUT="$T4_OUT"; APP_ERR="$T4_ERR"
}
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd "$GITLAB" -- true >/dev/null
status_in_gitlab status
t4_assert_contains "$APP_OUT" "? rd-be" "⑮⑤ 仓内 + 零 label ⇒ 显示「?」"
t4_assert_not_contains "$APP_OUT" "· rd-be        未运行" "⑮⑤ 不得报「未运行」（核心：仓内路径）"
status_in_gitlab status --json
t4_assert_eq "unknown" "$(printf '%s' "$APP_OUT" | node -e 'let b="";process.stdin.on("data",d=>b+=d).on("end",()=>{const j=JSON.parse(b);const r=j.roles.find(x=>x.role==="rd-be");console.log(r?r.state:"<缺失>")})' 2>/dev/null || true)" \
  "⑮⑤ --json：仓内零 label ⇒ state=unknown"

# ⑮⑥ 仓内 + 部分 label（只有 nao.name）
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd "$GITLAB" --label nao.name=rd-be -- true >/dev/null
status_in_gitlab status
t4_assert_contains "$APP_OUT" "? rd-be" "⑮⑥ 仓内 + 部分 label ⇒ 显示「?」"
t4_assert_not_contains "$APP_OUT" "· rd-be        未运行" "⑮⑥ 不得报「未运行」"

# ⑮⑦ 信号收敛：该场景下「不可判定」相关信号只出现一处（行内），无顶部 warn / 无重复节
app_reset
stub_hc run --bg --no-parent --keep --name rd-be --cwd "$GITLAB" -- true >/dev/null
status_in_gitlab status
t4_assert_eq "1" "$(grep -c '不可判定' <<< "$APP_OUT$APP_ERR" || true)" "⑮⑦ 「不可判定」恰 1 处（grep -c；同一事实一处呈现）"
t4_assert_eq "0" "$(grep -c '集成缺 labels' <<< "$APP_OUT$APP_ERR" || true)" "⑮⑦ 不再有顶部 warn「集成缺 labels」"
t4_assert_eq "0" "$(grep -c '不可投递（unknown' <<< "$APP_OUT" || true)" "⑮⑦ 投递节不再重复同一条（unknown 已由行内承担）"
t4_assert_contains "$APP_OUT" "hc kill" "⑮⑦ 处置行在位（hc get / hc label / hc kill）"

# ================================================================ ⑯ T595-B（Issue #273 · 方案 F B 步）：归属由 `nao.repo` 承载
#   判据：① 两仓同名并存 ⇒ 各自 status 只认自己的（按 label，不靠 cwd 猜）
#         ② 冲突（nao.repo 指 A / pane cwd 在 B）⇒ unknown + 一行指路（不猜、不误杀）
#         ③ legacy（无 nao.repo）⇒ 仍按 cwd（不回归）
#         ④ `--json` 的 repoSource 三值可辨（label | cwd | conflict）
A_REPO="$T4_CACHE_DIR/lab44-rA-$$"; B_REPO="$T4_CACHE_DIR/lab44-rB-$$"
for d in "$A_REPO" "$B_REPO"; do
  rm -rf "$d"; mkdir -p "$d"
  git -C "$d" init -q 2>/dev/null && git -C "$d" config user.email t4@example.invalid && git -C "$d" config user.name t4
done
A_KEY="$("$LAB/.agents/scripts/nao-fleet.sh" --help >/dev/null 2>&1; true)"   # 占位（真键在下面用同一实现算）
A_KEY="$(bash -c 'source "$1/.agents/scripts/fleet/lib/core.sh" 2>/dev/null; source "$1/.agents/scripts/fleet/lib/manifest.sh" 2>/dev/null; place_key_label "$2"' _ "$LAB" "$A_REPO" 2>/dev/null || true)"
B_KEY="$(bash -c 'source "$1/.agents/scripts/fleet/lib/core.sh" 2>/dev/null; source "$1/.agents/scripts/fleet/lib/manifest.sh" 2>/dev/null; place_key_label "$2"' _ "$LAB" "$B_REPO" 2>/dev/null || true)"
t4_info "DBG7 A_KEY=[$A_KEY] B_KEY=[$B_KEY]"
status_in() { # <cwd> [args...]
  local wd="$1"; shift
  t4_run_in_dir "$wd" env "${T4_HERDR_UNSET_ARGS[@]}" NAO_DEBUG_REPO=1 NAO_TERMINAL=app "HC_SCOPE=$BE_SESSION" HC_TERMINAL_ID=t0 \
    "HC_TERMINAL_SOCKET=$BE_APP_SOCK" "XDG_RUNTIME_DIR=$BE_APP_RT" "HC_DOUBLE_STATE=$BE_APP_STATE" \
    "PATH=$FIXT:$PATH" "HOME=$LAB/.t4-home" "PI_CODING_AGENT_DIR=$LAB/.t4-home/.pi/agent" \
    timeout 120 bash "$LAB/.agents/scripts/nao-fleet.sh" "$@"
  APP_RC=$T4_RC; APP_OUT="$T4_OUT"; APP_ERR="$T4_ERR"
}
app_reset
stub_hc run --bg --no-parent --keep --name pm --cwd "$A_REPO" \
  --label herdr.space=spA --label herdr.tab=tbA --label nao.name=pm --label nao.repo="$A_KEY" -- true >/dev/null
stub_hc run --bg --no-parent --keep --name pm2 --cwd "$B_REPO" \
  --label herdr.space=spB --label herdr.tab=tbB --label nao.name=pm2 --label nao.repo="$B_KEY" -- true >/dev/null
status_in "$A_REPO" status
t4_info "DBG8 $(printf '%s' "$APP_ERR" | grep '\[DBG\]' | head -1)"
t4_assert_contains "$APP_OUT" "✓ pm " "⑯① 仓 A 看到自己的 pm（按 nao.repo 归属）"
t4_assert_not_contains "$APP_OUT" "✓ pm           在线（--name pm2" "⑯① 仓 A **不**把仓 B 的 pm2 当本仓"
status_in "$B_REPO" status
t4_assert_contains "$APP_OUT" "✓ pm " "⑯② 仓 B 看到自己的 pm2（作为 pm 的槽位 2）"

# ③ 冲突：nao.repo 指 A，但 pane cwd 在 B
app_reset
stub_hc run --bg --no-parent --keep --name rd-fe2 --cwd "$B_REPO" \
  --label herdr.space=spB --label herdr.tab=tbB --label nao.name=rd-fe2 --label nao.task=T1 --label nao.repo="$A_KEY" -- true >/dev/null
status_in "$A_REPO" status
t4_assert_contains "$APP_OUT" "归属不可判定" "⑯③ 冲突 ⇒ 归属不可判定（不猜、不误杀）"
t4_assert_contains "$APP_OUT" "nao.repo=" "⑯③ 冲突行点名两侧证据（nao.repo=… 与 cwd 冲突）"
t4_assert_contains "$APP_OUT" "ensure --force" "⑯③ 给一行指路"

# ④ legacy：无 nao.repo ⇒ 仍按 cwd
app_reset
stub_hc run --bg --no-parent --keep --name qa --cwd "$A_REPO" \
  --label herdr.space=spA --label herdr.tab=tbA --label nao.name=qa -- true >/dev/null
status_in "$A_REPO" status
t4_assert_contains "$APP_OUT" "✓ qa " "⑯④ legacy（无 nao.repo）仍按 cwd 判本仓（不回归）"

# ⑤ --json：repoSource 三值
json_rs() { # <cwd> <role> → repoSource
  status_in "$1" status --json
  printf '%s' "$APP_OUT" | node -e 'let b="";process.stdin.on("data",d=>b+=d).on("end",()=>{const j=JSON.parse(b);const s=j.sessions.find(x=>x.name===process.argv[1]);console.log(s?s.repoSource:"<缺失>")})' "$2" 2>/dev/null || true
}
app_reset
stub_hc run --bg --no-parent --keep --name rd-fe --cwd "$A_REPO" \
  --label herdr.space=spA --label herdr.tab=tbA --label nao.name=rd-fe --label nao.repo="$A_KEY" -- true >/dev/null
t4_assert_eq "label" "$(json_rs "$A_REPO" rd-fe)" "⑯⑤ --json：label 归属 ⇒ repoSource=label"
app_reset
stub_hc run --bg --no-parent --keep --name qa --cwd "$A_REPO" \
  --label herdr.space=spA --label herdr.tab=tbA --label nao.name=qa -- true >/dev/null
t4_assert_eq "cwd" "$(json_rs "$A_REPO" qa)" "⑯⑤ --json：legacy ⇒ repoSource=cwd"
app_reset
stub_hc run --bg --no-parent --keep --name rd-fe2 --cwd "$B_REPO" \
  --label herdr.space=spB --label herdr.tab=tbB --label nao.name=rd-fe2 --label nao.task=T1 --label nao.repo="$A_KEY" -- true >/dev/null
t4_assert_eq "conflict" "$(json_rs "$A_REPO" rd-fe2)" "⑯⑤ --json：冲突 ⇒ repoSource=conflict"

# ================================================================ ⑰ T595-F（Issue #290）：app tab 条 = `<nao 名> · <仓基键>`
#   搬自设计 §4 的**实测**结论：app 里唯一能改 tab 条文字的是 `herdr-app do tab.rename`（其余全不渲染）。
#   夹具：`tests/t4/fixtures/herdr-app`（记 argv；`HERDR_APP_FAIL` 注入失败）。
APPSTUB="$T4_ROOT/tests/t4/fixtures/herdr-app"
export T4_HERDR_APP_LOG="$LAB/app-log"
: > "$T4_HERDR_APP_LOG"
APP_OVR=("PATH=$APPSTUB:$FIXT:$PATH")
tab_log() { grep -F 'tab.rename' "$T4_HERDR_APP_LOG" 2>/dev/null || true; }
app_reset
R17A="$T4_CACHE_DIR/lab44-t17a-$$"; R17B="$T4_CACHE_DIR/lab44-t17b-$$"
mkdir -p "$R17A" "$R17B"
K17A="$(bash -c 'source "$1/.agents/scripts/fleet/lib/core.sh" 2>/dev/null; source "$1/.agents/scripts/fleet/lib/manifest.sh" 2>/dev/null; place_key_label "$2"' _ "$LAB" "$R17A")"
K17B="$(bash -c 'source "$1/.agents/scripts/fleet/lib/core.sh" 2>/dev/null; source "$1/.agents/scripts/fleet/lib/manifest.sh" 2>/dev/null; place_key_label "$2"' _ "$LAB" "$R17B")"
run_app ensure "pm@$R17A"
t4_assert_eq "0" "$APP_RC" "⑰① 仓 A：ensure pm rc=0（tab 改名失败也不影响成否）"
t4_assert_contains "$(tab_log)" -- "--name pm · $K17A" "⑰① tab 条 =「pm · 仓基键」（argv 级）"
run_app ensure "pm@$R17B"
t4_assert_contains "$(tab_log)" -- "--name pm2 · $K17B" "⑰② 同名不同仓可区分：pm · A vs pm2 · B"
# ④ 幂等（T601 · Issue #292 · PM 裁决方向② dedupe 前置）：同仓同角色重跑 ⇒ 复用（effect=0），不取新槽
#   注意：hc-double 的字段文件**无尾换行** ⇒ 名字列举必须逐行 printf（粘连串会让 grep -x 假红）
names_of() { for a in $(app_addrs); do printf '%s\n' "$(app_field "$a" name)"; done; }
app_reset
R17C="$T4_CACHE_DIR/lab44-t17c-$$"; mkdir -p "$R17C"
K17C="$(bash -c 'source "$1/.agents/scripts/fleet/lib/core.sh" 2>/dev/null; source "$1/.agents/scripts/fleet/lib/manifest.sh" 2>/dev/null; place_key_label "$2"' _ "$LAB" "$R17C")"
run_app ensure "pm@$R17C"
t4_assert_eq "0" "$APP_RC" "⑰④ 首次 ensure pm rc=0"
t4_assert_eq "pm" "$(names_of | tail -1)" "⑰④ 首次：终端名 = pm（现场已清 ⇒ 槽位 1）"
_n4="$(app_addrs | grep -c . || true)"
: > "$T4_HERDR_APP_LOG"
run_app ensure "pm@$R17C"
t4_assert_eq "0" "$APP_RC" "⑰④ 重跑 rc=0（纯跳过也是 0，不报失败）"
t4_assert_eq "$_n4" "$(app_addrs | grep -c . || true)" "⑰④ effect=0：不新建终端"
t4_assert_eq "" "$(names_of | grep -x 'pm2')" "⑰④ 名字不变：**不出现 pm2**（dedupe 命中 ⇒ 复用既有会话）"
t4_assert_contains "$APP_OUT$APP_ERR" "已在运行" "⑰④ 输出「已在运行 ⇒ 跳过」"
t4_assert_contains "$(tab_log)" "--name pm · $K17C" "⑰④ tab 条仍收敛到期望串（幂等；被外部改过也能自愈）"
# ④b 双目标各归各仓：同一条 ensure 两个不同仓 ⇒ 两终端的 nao.repo 各是各的仓基键
#   （修「_spawn_try 拿到的是末目标 base_label」错位：修前 pm 也会被写成 K17B）
app_reset
: > "$T4_HERDR_APP_LOG"
run_app ensure "pm@$R17A" "qa@$R17B"
t4_assert_eq "0" "$APP_RC" "⑰④b 双目标 ensure rc=0"
t4_assert_eq "$K17A" "$(for a in $(app_addrs); do n="$(app_field "$a" name)"; [[ "$n" == pm* ]] && printf '%s' "$(app_field "$a" nao_repo)" && break; done)" \
  "⑰④b pm 的 nao.repo = 仓 A 基键（不是末目标的）"
t4_assert_eq "$K17B" "$(for a in $(app_addrs); do n="$(app_field "$a" name)"; [[ "$n" == qa* ]] && printf '%s' "$(app_field "$a" nao_repo)" && break; done)" \
  "⑰④b qa 的 nao.repo = 仓 B 基键"
# ④n 负控（判据非空转）：删掉 dedupe 调用 ⇒ 同一重跑必变 pm2（还原 = 用回原副本）
MUTD="$T4_CACHE_DIR/lab44-mut-$$"
mkdir -p "$MUTD" && cp -r "$LAB/.agents" "$MUTD/.agents"
python3 - "$MUTD/.agents/scripts/fleet/lib/ensure.sh" <<'PYMUT'
import sys
p=sys.argv[1]; s=open(p).read()
old='_dd="$(_ensure_dedupe_name "$base_label" "$NAME" "$repo" || true)"'
assert old in s
open(p,'w').write(s.replace(old, '_dd=""', 1))
PYMUT
_n4n="$(app_addrs | grep -c . || true)"
BE_FLEET_SCRIPT="$MUTD/.agents/scripts/nao-fleet.sh" run_app ensure "pm@$R17A"
t4_assert_eq "$((_n4n + 1))" "$(app_addrs | grep -c . || true)" \
  "⑰④n 负控：删 dedupe 调用 ⇒ 重跑必新建（+1 个终端；判据承重）"
t4_assert_contains "$(names_of)" "pm2" "⑰④n 负控：新终端名 = pm2（用回原副本即复绿）"
# ④c 升级窗口保护（PM 第五处判据）：nao.repo=A 但 cwd=B（v0.37.3 批量错标形态）
#   ⇒ ensure @A **不得**说「已在运行」：不 dedupe、另起新会话、一行原因
app_reset
run_app ensure "pm@$R17B"          # 先造一个真在 B 仓的 pm
_mlc="$(app_addrs | head -1)"      # 它的 nao.repo 会被手工改成 A ⇒ 模拟 v0.37.3 错标
printf '%s' "$K17A" > "$BE_APP_STATE/t/$_mlc/nao_repo"
printf '%s' "$R17A" > "$BE_APP_STATE/t/$_mlc/fgcwd"   # 前台 cwd 在 A ⇒ term_liveness 的仓过滤**放行**
                                                       # ⇒ 只有显式 label↔cwd 校验能拦（判据真正承重）
_n4c="$(app_addrs | grep -c . || true)"
run_app ensure "pm@$R17A"
t4_assert_eq "0" "$APP_RC" "⑰④c 错标终端在场：ensure rc=0（另起而非跳过）"
t4_assert_eq "$((_n4c + 1))" "$(app_addrs | grep -c . || true)" \
  "⑰④c **另起新会话**（+1；dedupe 不吃错标终端 ⇒ 不固化错误归属）"
t4_assert_eq "" "$(printf '%s' "$APP_OUT$APP_ERR" | grep -o '已在运行（终端 name + status 事实命中）' | head -1 || true)" \
  "⑰④c 不输出「已在运行」（错标 ≠ 本仓既有）"
t4_assert_contains "$APP_OUT$APP_ERR" "冲突" "⑰④c 给出一行原因（点名 label↔cwd 冲突，用户知道为什么又起了一个）"
t4_assert_contains "$(names_of)" "pm2" "⑰④c 新会话名 = pm2（槽位正常分配）"
# ⑥⑦ 并行开发红线（QA 临时探针固化 · T602）：不改别人现场 / 指路可执行
#   ⑥ 本体是「读真值比对」（行为面：本轮 ensure 没改它）；它的**守卫面**由 ⑥b 机械断言钉住——
#   否则「未来有人把 dedupe 改成顺手改回错标」这类回归，读真值断言单轮看不出（PM 2026-11-29 口径）。
t4_assert_eq "$K17A" "$(app_field "$_mlc" nao_repo)" \
  "⑰④c⑥ 错标终端的 nao.repo **未被改写**（fleet 不动别人现场；错标留给用户按指路处置）"
t4_assert_eq "1" "$(grep -c -- '--label "$TERM_APP_LABEL_REPO=' "$FLEET_SCRIPTS/fleet/lib/term-app.sh")" \
  "⑰④c⑥b-1 归属 label 写入点唯一（app：仅 spawn 处一处 --label nao.repo= 形态；常量定义行不算写入）"
# ⑥b-2 按「**不许写**」口径（PM 2026-11-29 裁）：三个业务模块（ensure/status/close）里任何 label 写入形态
#   计数 = 0 —— 覆盖「门面调用 + 字面量」这类合规外衣下的改写（QA 变异 C 正是这种写法）；
#   读取点（_term_app_field … "$TERM_APP_LABEL_REPO"）天然不匹配；注释行剥除（防假阳性）。
_w6b2="$(sed -e 's/^[[:space:]]*#.*$//' "$FLEET_SCRIPTS/fleet/lib/ensure.sh" "$FLEET_SCRIPTS/fleet/lib/status.sh" "$FLEET_SCRIPTS/fleet/lib/close.sh" \
  | grep -icE '(set[[:space:]]+label|label[[:space:]]+set|--label|TERM_APP_LABEL_REPO=|fleet_meta_write)' || true)"
t4_assert_eq "0" "$_w6b2" \
  "⑰④c⑥b-2 业务模块零 label 写入（ensure/status/close：--label/set label/label set 任何形态都算，门面+字面量也躲不开）"
t4_assert_contains "$APP_OUT$APP_ERR" "close pm" "⑰④c⑦ 指路在位：warn 点名 close pm（清理路径可执行）"

# ⑤ 风险点：rename 之后 status / close 仍能找到（tab 匹配按 id，不靠 name）
run_app status
t4_assert_contains "$APP_OUT" "✓ pm" "⑰⑤ rename 后 status 仍判在线（tab 改名不影响身份链）"
run_app close pm
t4_assert_eq "0" "$APP_RC" "⑰⑤ rename 后 close 仍能回收（tab 改名不破坏匹配）"
# ③ 失败降级：stub 返回非 0 ⇒ warn + spawn 仍成功（rc=0）
app_reset
: > "$T4_HERDR_APP_LOG"
APP_OVR=("PATH=$APPSTUB:$FIXT:$PATH" "HERDR_APP_FAIL=1")
run_app ensure "qa@$R17A"
APP_OVR=("PATH=$APPSTUB:$FIXT:$PATH")
t4_assert_eq "0" "$APP_RC" "⑰③ tab 改名失败 ⇒ warn-only，spawn 仍成功（rc=0）"
t4_assert_contains "$APP_ERR" "tab 条改名失败" "⑰③ 点名失败原因（不静默）"
t4_assert_contains "$APP_ERR" "只影响显示" "⑰③ 说明影响面（显示 ≠ 可用性）"
# ③b 双目标：降级不能只对**第一个**终端生效（QA 提的偏差面）—— 同一次 ensure 两个角色都失败 ⇒ 各 1 条 warn
R17C="$T4_CACHE_DIR/lab44-t17c-$$"; mkdir -p "$R17C"
: > "$T4_HERDR_APP_LOG"
_n3b="$(app_addrs | grep -c . || true)"
APP_OVR=("PATH=$APPSTUB:$FIXT:$PATH" "HERDR_APP_FAIL=1")
run_app ensure "pm@$R17C" "qa@$R17B"
APP_OVR=("PATH=$APPSTUB:$FIXT:$PATH")
t4_assert_eq "0" "$APP_RC" "⑰③b 双目标：两个角色 rename 都失败 ⇒ spawn 仍全成功（rc=0）"
t4_assert_eq "2" "$(printf '%s\n' "$APP_ERR" | grep -c 'tab 条改名失败' || true)" \
  "⑰③b 双目标：两条 warn 各点名一次（降级对每个终端独立生效，不是只对第一个）"
t4_assert_eq "$((_n3b + 2))" "$(app_addrs | grep -c . || true)" \
  "⑰③b 双目标：两个终端都建出来了（显示失败 ≠ 建不出来）"

# ================================================================ ⑱ AC5 后端身份随进程（T603 · Issue #301）
#   判据面（QA §6.1）：payload 层能判「恰 1 次」，env 层只能判「值 = app」；嵌套 ensure 判第二跳真的发出。
#   数据通道：hc 替身把 `--` 之后的 payload 原样落 $BE_APP_STATE/last-payload（**参数面**，不经全局变量跨子 shell）。
P18="$BE_APP_STATE/last-payload"
PREFIX18="export NAO_TERMINAL=app"
payload_count() { printf '%s' "${1-}" | grep -o 'NAO_TERMINAL=app' | wc -l | tr -d ' '; }
spawn_payload() { # <fleet 脚本> → 起一次 app ensure 并回读 payload（空 = 没抓到）
  rm -f "$P18"; app_reset
  BE_FLEET_SCRIPT="$1" run_app ensure rd-fe
  cat "$P18" 2>/dev/null || true
}
app_reset
run_app ensure rd-fe
t4_assert_eq "0" "$APP_RC" "⑱① 前置：app 形态 ensure rc=0"
t4_assert_file "$P18" "⑱① 夹具取证：替身已落 payload 单行文件（判据载体在场）"
PAY18="$(cat "$P18" 2>/dev/null || true)"
# ① payload 层：前缀恰 1 次、位于首位、后接分隔符
t4_assert_eq "1" "$(payload_count "$PAY18")" "⑱① payload：NAO_TERMINAL=app 恰 1 次（grep -o 数出现次数；双写必红）"
t4_assert_eq "$PREFIX18" "$(printf '%s' "$PAY18" | cut -c1-${#PREFIX18})" "⑱① payload 首位 = 导出前缀（不是插在中间）"
t4_assert_eq "1" "$(printf '%s' "$PAY18" | grep -cE '^export NAO_TERMINAL=app (&&|;) ' || true)" \
  "⑱① 前缀后紧跟分隔符（&& 或 ;，判据不锁实现细节）"
REST18="${PAY18#"$PREFIX18" && }"
t4_assert_eq "cd " "$(printf '%s' "$REST18" | cut -c1-3)" "⑱① 剥前缀后从原 inner 的 cd 段起（没吞掉首段）"
t4_assert_contains "$REST18" "export CODEGRAPH_TELEMETRY=0 && exec pi" \
  "⑱① 剥前缀后原 inner 结构完整（telemetry 注入 + exec pi 段逐字在）"
# ② 剥前缀「逐字不变」：参考件 = **未注入副本**（同现场同参数跑同一 ensure）
MUT18="$T4_CACHE_DIR/lab44-noinject-$$"
mkdir -p "$MUT18" && cp -r "$LAB/.agents" "$MUT18/.agents"
python3 - "$MUT18/.agents/scripts/fleet/lib/term-app.sh" <<'PYMUT18'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
line='  inner="export NAO_TERMINAL=app && $inner"\n'
assert line in s, 'mutation anchor missing'
open(p,'w',encoding='utf-8').write(s.replace(line,'',1))
PYMUT18
t4_assert_eq "0" "$(grep -c 'inner="export NAO_TERMINAL=app' "$MUT18/.agents/scripts/fleet/lib/term-app.sh" || true)" \
  "⑱② 变异自证：参考副本已删注入行（判据非空转）"
PAY18_REF="$(spawn_payload "$MUT18/.agents/scripts/nao-fleet.sh")"
t4_assert_ne "" "$PAY18_REF" "⑱② 参考件：未注入副本仍抓到 payload（对照可测）"
t4_assert_eq "0" "$(payload_count "$PAY18_REF")" "⑱② 参考件：未注入 ⇒ 0 次（provenance：注入是唯一来源）"
# 唯一归一化 = prompt 临时件路径（`build_system_prompt` 每次 mktemp ⇒ 跨跑本来就不是同一路径；这是
#   inner 里**非注入部分**的易变 token，归一后仍逐字比对，**不得**用它替「整体逐字」以外的判据）
norm18() { printf '%s' "$1" | sed -E 's#[^ ]*nao-fleet-[^ ]*\.md#<PROMPT>#g'; }
t4_assert_eq "1" "$(printf '%s\n' "$PAY18" | grep -o '[^ ]*nao-fleet-[^ ]*\.md' | wc -l | tr -d ' ')" \
  "⑱② 归一化自证：payload 里恰 1 个 mktemp prompt 路径（归一不是空转）"
t4_assert_eq "$(norm18 "$PAY18_REF")" "$(norm18 "$REST18")" \
  "⑱② 剥前缀后与未注入前的 inner **逐字相等**（唯一归一化 = prompt 临时路径；注入没有改写共用串）"
# ③ 变异「双写」⇒ ① 的「恰 1 次」必红（grep -c 数行抓不到，必须 grep -o 数出现）
MUT18B="$T4_CACHE_DIR/lab44-double-$$"
mkdir -p "$MUT18B" && cp -r "$LAB/.agents" "$MUT18B/.agents"
python3 - "$MUT18B/.agents/scripts/fleet/lib/term-app.sh" <<'PYMUT18B'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
line='  inner="export NAO_TERMINAL=app && $inner"\n'
assert line in s, 'mutation anchor missing'
open(p,'w',encoding='utf-8').write(s.replace(line,'  inner="export NAO_TERMINAL=app && export NAO_TERMINAL=app && $inner"\n',1))
PYMUT18B
PAY18_D="$(spawn_payload "$MUT18B/.agents/scripts/nao-fleet.sh")"
t4_assert_eq "2" "$(payload_count "$PAY18_D")" "⑱③ 变异（双写）⇒ 计数 2 ⇒ ① 的「恰 1 次」判据必红（这才是判据承重的证据）"
# ④ 变异「丢分隔符」⇒ ① 的「后接分隔符」必红（计数仍是 1 ⇒ 证明分隔符断言不可省）
MUT18C="$T4_CACHE_DIR/lab44-nosep-$$"
mkdir -p "$MUT18C" && cp -r "$LAB/.agents" "$MUT18C/.agents"
python3 - "$MUT18C/.agents/scripts/fleet/lib/term-app.sh" <<'PYMUT18C'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
line='  inner="export NAO_TERMINAL=app && $inner"\n'
assert line in s, 'mutation anchor missing'
open(p,'w',encoding='utf-8').write(s.replace(line,'  inner="export NAO_TERMINAL=app$inner"\n',1))
PYMUT18C
PAY18_C="$(spawn_payload "$MUT18C/.agents/scripts/nao-fleet.sh")"
t4_assert_eq "1" "$(payload_count "$PAY18_C")" "⑱④ 变异（丢分隔符）：计数仍 = 1（⇒ 只判计数会假绿，分隔符/逐字断言不可省）"
t4_assert_eq "0" "$(printf '%s' "$PAY18_C" | grep -cE '^export NAO_TERMINAL=app (&&|;) ' || true)" \
  "⑱④ 变异（丢分隔符）⇒ ① 的「后接分隔符」判据必红"
# ⑤ AC5-A2 真 hc 私有 core：子进程 env 的**值** = app（计数面在 env 层恒真）
if [ -z "$REAL_HC" ]; then
  printf '  [SKIP] ⑱⑤ 真 hc 私有 core：子进程 env 的 NAO_TERMINAL 值 = app（本机无 hc；payload 面已覆盖，真机 env 归人工验收）\n'
else
  R18="$T4_CACHE_DIR/c44-r18-$$"; mkdir -p "$R18"
  SESS18="nao-t4-r18-$$"
  racc18() { XDG_RUNTIME_DIR="$R18" XDG_STATE_HOME="$R18/state" HC_SESSION="$SESS18" timeout 60 "$REAL_HC" "$@" 2>&1; }
  ENVF18="$R18/child-env.txt"
  # 用**实现产物**里的前缀（PAY18），只把 `exec pi` 之后的段换成取证命令 ⇒ 真 hc 运行时下验前缀落地
  inner18="${PAY18%%exec pi*}env > $(printf '%q' "$ENVF18"); sleep 20"
  out18="$(racc18 run --bg --no-parent --keep --name r18-env --label herdr.space=sp18 --label herdr.tab=tb18 \
            -- "${SHELL:-/bin/bash}" -lc "$inner18" || true)"
  addr18="$(sed -n 's/.*"address":"\([^"]*\)".*/\1/p' <<< "$out18" | head -1)"
  if [ -z "$addr18" ]; then
    printf '  [SKIP] ⑱⑤ 真 hc 私有 core 未就绪（无真 hc 能力）：%s\n' "$(printf '%s' "$out18" | head -c 120)"
  else
    for _i in $(seq 1 50); do [ -s "$ENVF18" ] && break; sleep 0.1; done
    t4_assert_eq "1" "$(grep -cE '^NAO_TERMINAL=' "$ENVF18" 2>/dev/null || true)" \
      "⑱⑤ 子进程 env：NAO_TERMINAL 行恰 1（映射面恒真 ⇒ 计数只是附带断言）"
    t4_assert_eq "app" "$(sed -nE 's/^NAO_TERMINAL=(.*)$/\1/p' "$ENVF18" 2>/dev/null | head -1)" \
      "⑱⑤ 子进程 env 的 **值 = app**（只判计数会假绿：run.sh 恒定导出 herdr）"
    racc18 kill "$addr18" >/dev/null 2>&1 || true
    racc18 rm "$addr18" >/dev/null 2>&1 || true
  fi
  XDG_RUNTIME_DIR="$R18" XDG_STATE_HOME="$R18/state" HC_SESSION="$SESS18" timeout 60 "$REAL_HC" server stop >/dev/null 2>&1 || true
  _t4_rm_cache_dir "$R18"
fi
# ⑥ AC5-A3 嵌套 ensure：第二跳真的发出去（rc≠3 ∧ 无端前提文案 ∧ hc run 计数 +1）
NEST_REPO18="$T4_CACHE_DIR/lab44-nest-$$/repo-b"; mkdir -p "$NEST_REPO18"
nested_prefix="${PAY18%%exec pi*}"          # 截断点 = `&& exec pi`（前缀段全部保留）
t4_assert_contains "$PAY18" "&& exec pi" "⑱⑥ 截断点存在（判据非空转）"
t4_assert_contains "$nested_prefix" "$PREFIX18" "⑱⑥ 导出前缀在被截掉的部分之前（截断合法性自检）"
t4_assert_contains "$PAY18" "$PREFIX18" "⑱⑥ raw payload 同样含前缀（不只凭截断文本下结论）"
NEST_CMD18="bash $(printf '%q' "$LAB/.agents/scripts/nao-fleet.sh") ensure $(printf '%q' "qa@$NEST_REPO18")"
app_reset
_n18_before="$(app_log | grep -c '^run ' || true)"
# 外层 env = app 终端仿真：HC_* 在场、**NAO_TERMINAL 未设**（真机形态，PRD 证据 B）、PATH 前置 hc 替身
# >>> default-value-probe BEGIN（本块验「app 终端内未设 NAO_TERMINAL」这条真实形态 ⇒ 44 已在 cases/06 白名单内）
t4_run_in_dir "$LAB" env "${T4_HERDR_UNSET_ARGS[@]}" -u NAO_TERMINAL "HC_SCOPE=$BE_SESSION" HC_TERMINAL_ID=t0 \
  "HC_TERMINAL_SOCKET=$BE_APP_SOCK" "XDG_RUNTIME_DIR=$BE_APP_RT" "HC_DOUBLE_STATE=$BE_APP_STATE" \
  "PATH=$FIXT:$PATH" "HOME=$LAB/.t4-home" "PI_CODING_AGENT_DIR=$LAB/.t4-home/.pi/agent" \
  timeout 120 bash -lc "$nested_prefix export PATH=$(printf '%q' "$FIXT:$PATH") && $NEST_CMD18"
# >>> default-value-probe END
t4_assert_ne "124" "$T4_RC" "⑱⑥ 嵌套 ensure 未超时（timeout 兜底 ⇒ 不让 rc 抖动）"
t4_assert_ne "3" "$T4_RC" "⑱⑥ 嵌套 ensure rc ≠ 3（不再撞端前提闸门）"
t4_assert_not_contains "$T4_ERR" "需要 herdr pane" "⑱⑥ stderr 无「需要 herdr pane」"
t4_assert_not_contains "$T4_ERR" "HERDR_ENV=1 缺失" "⑱⑥ stderr 无「HERDR_ENV=1 缺失」"
t4_assert_eq "$((_n18_before + 1))" "$(app_log | grep -c '^run ' || true)" \
  "⑱⑥ 第二跳真的发出：hc run 计数 +1（只判 stderr 不含某串是弱形态）"
# ⑦ 负控：同一环境**去掉注入前缀、且两族证据全清** ⇒ 回落到 herdr 分支被前提闸门挡住（证明注入承重）
#   T612：不清 HC_* 时未设会自判 app（不再回 herdr）⇒ 负控必须显式清 HC_*，否则判据随自判漂移。
app_reset
_n18_before2="$(app_log | grep -c '^run ' || true)"
# >>> default-value-probe BEGIN（同上：未设 NAO_TERMINAL 的真实形态；本负控需两族全清）
t4_run_in_dir "$LAB" env "${T4_HERDR_UNSET_ARGS[@]}" -u NAO_TERMINAL -u HC_SCOPE -u HC_TERMINAL_ID -u HC_TERMINAL_SOCKET \
  "XDG_RUNTIME_DIR=$BE_APP_RT" "HC_DOUBLE_STATE=$BE_APP_STATE" \
  "PATH=$FIXT:$PATH" "HOME=$LAB/.t4-home" "PI_CODING_AGENT_DIR=$LAB/.t4-home/.pi/agent" \
  timeout 120 bash -lc "export PATH=$(printf '%q' "$FIXT:$PATH") && $NEST_CMD18"
# >>> default-value-probe END
t4_assert_eq "3" "$T4_RC" "⑱⑦ 负控：无前缀且两族全清（未设 NAO_TERMINAL）⇒ rc=3（前提闸门；注入承载整个第二跳）"
t4_assert_contains "$T4_ERR" "需要 herdr pane" "⑱⑦ 负控：点名缺 HERDR_ENV（与 ⑱⑥ 的 stderr 判据同面）"
t4_assert_eq "$_n18_before2" "$(app_log | grep -c '^run ' || true)" "⑱⑦ 负控：没有发出第二跳（run 计数不变）"

t4_exit
