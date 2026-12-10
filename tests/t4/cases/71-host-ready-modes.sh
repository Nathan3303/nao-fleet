#!/usr/bin/env bash
# 用例 71 —— T636-P0b（Issue #386）就绪判据去 pi 化 + 双档语义
#
# 覆盖（PRD AC2 / AC4 / AC5 / AC6 / AC8；计划里的 71–74 合并为一例，减少重复起场）：
#   ① kind mismatch：agent_session.agent=claude 但 host=pi ⇒ 红，点名期望/实际
#   ② lenient 双态：host hook_authority=false；未开 ⇒ 拒绝拉起；显式开 ⇒ 绿 + 恰一条降级 warn
#   ③ 防假在线：lenient + state_change_seq=0 ⇒ 仍然红
#   ④ 静态面：ensure 零内联 `exec pi`；term-* 的 `== "pi"` 只剩 pi 专属文案分支；kind 判据已接线
#
# 夹具：herdr-double（见其文件头）+ 私有 XDG 根；不碰真 herdr / 用户 default。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
source "$T4_ROOT/tests/t4/lib-backend.sh"

PATH="$T4_ROOT/tests/t4/fixtures/herdr-double:$PATH"; export PATH
LAB="$T4_CACHE_DIR/lab71-$$"; mkdir -p "$LAB"
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }
HOSTS="$LAB/.agents/hosts.yaml"
FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"

BE_CACHE_ROOT="$T4_CACHE_DIR"
be_init "$LAB" "lab" || { t4_bad "be_init 失败"; t4_exit; }
be_start_server || { t4_bad "be_start_server 失败"; t4_exit; }
CALLER="$(be_caller_pane)"
[ -n "$CALLER" ] || be_new_pane "$LAB" >/dev/null

STATE="$BE_CFGROOT/herdr/sessions/$BE_SESSION/double-state.json"
set_knob() { # <键> <JSON 值>
  node -e '
const fs=require("fs");const p=process.argv[1];const k=process.argv[2];const v=JSON.parse(process.argv[3]);
const st=JSON.parse(fs.readFileSync(p,"utf8"));st.knobs=st.knobs||{};st.knobs[k]=v;
fs.writeFileSync(p,JSON.stringify(st));' "$STATE" "$1" "$2" || t4_bad "夹具：旋钮写入失败（$1=$2）"
}
t4_assert_file "$STATE" "夹具：替身状态文件存在"

run_ensure() {
  export TERM_READY_TIMEOUT_MS=600 TERM_READY_POLL_MAX=5 TERM_READY_POLL_INT=0.1
  be_run_fleet "$LAB" ensure "$@"
}
reset_field() {
  be_teardown >/dev/null 2>&1 || true
  be_start_server || { t4_bad "重置场失败（be_start_server）"; t4_exit; }
  be_new_pane "$LAB" >/dev/null
  STATE="$BE_CFGROOT/herdr/sessions/$BE_SESSION/double-state.json"
}
launch_lines() { grep -cF -- '[herdr] 已拉起' <<< "$BE_OUT_ANSI" || true; }

# ============================================================ ① kind mismatch
set_knob agent_kind '"claude"'
run_ensure "rd-fe@$LAB"
t4_assert_eq "1" "$BE_RC" "① agent=claude + host=pi ⇒ 就绪失败（全败 ⇒ rc=1）"
t4_assert_eq "0" "$(launch_lines)" "① 零假成功行"
t4_assert_contains "$BE_ERR_ANSI" "前台/agent kind" "① 诊断点名 kind 条件"
t4_assert_contains "$BE_ERR_ANSI" "agent=claude" "① 诊断给出实际 agent kind"

# ============================================================ ② lenient 双态
reset_field
sed -i 's/^    hook_authority: true$/    hook_authority: false/' "$HOSTS"
t4_assert_contains "$(cat "$HOSTS")" "hook_authority: false" "② 夹具：hosts.yaml 已改为 hook_authority=false"
set_knob agent_kind '"pi"'
set_knob pi_skip false
run_ensure "rd-fe@$LAB"
t4_assert_eq "1" "$BE_RC" "② 未开 NAO_READY_LENIENT ⇒ 拒绝拉起"
t4_assert_eq "0" "$(launch_lines)" "② 拒绝时零会话"
t4_assert_contains "$BE_ERR_ANSI" "NAO_READY_LENIENT" "② 拒绝文案给出显式开关"

reset_field
export NAO_READY_LENIENT=1
export BE_ENV_KEEP="NAO_READY_LENIENT ${BE_ENV_KEEP:-}"
run_ensure "rd-fe@$LAB"
unset NAO_READY_LENIENT
unset BE_ENV_KEEP
t4_assert_eq "0" "$BE_RC" "② 显式开 lenient ⇒ 拉起成功"
t4_assert_eq "1" "$(launch_lines)" "② 恰 1 行成功"
t4_assert_eq "1" "$(printf '%s\n' "$BE_ERR_ANSI" | grep -cF '就绪门降级' || true)" "② 恰一条降级 warn"

# ============================================================ ③ 防假在线
reset_field
set_knob pi_skip false
set_knob pi_seq 0
export NAO_READY_LENIENT=1
export BE_ENV_KEEP="NAO_READY_LENIENT ${BE_ENV_KEEP:-}"
run_ensure "rd-fe@$LAB"
unset NAO_READY_LENIENT
unset BE_ENV_KEEP
t4_assert_eq "1" "$BE_RC" "③ lenient + seq=0 ⇒ 仍然红（防 T635 假在线回归）"
t4_assert_eq "0" "$(launch_lines)" "③ 零假成功行"
t4_assert_contains "$BE_ERR_ANSI" "state_change_seq ≥ 1" "③ 点名未观测到状态迁移"

# ============================================================ ④ 静态面
t4_assert_eq "0" "$(grep -cF 'exec pi' "$T4_ROOT/.agents/scripts/fleet/lib/ensure.sh")" "④ ensure.sh 零内联 exec pi"
t4_assert_eq "0" "$(grep -cF '_host_kind_matches' "$T4_ROOT/.agents/scripts/fleet/lib/term-app.sh" | awk '{print ($1>=2)?0:1}')" "④ term-app 已接 kind 判据（≥2 处）"
t4_assert_ge "5" "$(grep -cF '_host_kind_matches' "$T4_ROOT/.agents/scripts/fleet/lib/term-herdr.sh")" "④ term-herdr 已接 kind 判据（≥5 处）"
t4_assert_eq "0" "$(grep -c '== "pi"' "$T4_ROOT/.agents/scripts/fleet/lib/term-app.sh")" "④ term-app 无 == \"pi\" 判据"
t4_assert_eq "4" "$(grep -c '== "pi"' "$T4_ROOT/.agents/scripts/fleet/lib/term-herdr.sh")" "④ term-herdr 仅剩 4 处 pi 专属分支（诊断字面量 + 信任提示 + What's New）"

be_teardown >/dev/null 2>&1 || true
t4_exit
