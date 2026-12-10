#!/usr/bin/env bash
# 用例 63 —— T609 入口迁移：`.pi/nao-fleet.sh` 形态 / 幂等 / 故障注入（AC1–AC12/AC14/BR4–BR10）
#
# 覆盖：
#   E1 软链形态 + readlink 目标 + check rc=0（AC1；双证据，入口存在本身不算通过）
#   E2 子目录执行与项目根一致（AC2）
#   E3 幂等：连续两次 init / ensureEntry 后 readlink + mtime 不变（AC7/BR4）
#   E4 悬空/错指软链 ⇒ init 重建为正确目标（AC7）
#   E5 包装回落（NAO_ENTRY_SYMLINK=off）⇒ wrapper + check rc=0（AC6 代码路径）
#   E6 包装 + 目标缺失 ⇒ 单行 DEGRADED + 恢复命令 + rc=2（AC10）
#   E7 非 git 仓 ⇒ 软链成功且不写 .git/info/exclude（AC5）
#   E8 `.pi` 只读 ⇒ 仅 warn、不 throw（AC4 故障注入）
#   E9 NAO_ENTRY=off ⇒ 零动作（AC8）
#   E10 pin 与物化版本不符 ⇒ DEGRADED rc=2（AC12）
#   E11 check 探针：入口形态一行 + 残留旧路径 warn-only 不改 rc（AC14）
#   变异自证：反断言（错误目标）必红 + 入口缺失检测必命中（防判据空转）
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

t4_require_cmd node
t4_require_cmd npm
t4_require_cmd git
t4_require_cli init

ENTRY_REL=".pi/nao-fleet.sh"

run_init() { # run_init <dir> [env...] -- [args...]  （env 用 KEY=VALUE 形式，前置）
  local d="$1"; shift
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$d" && env "$@" node "$(t4_pkg_bin "$d")" init ) >"$of" 2>"$ef"
  T4_RC=$?
  T4_OUT="$(cat "$of")"; T4_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}

# ---------------------------------------------------------------- E1 软链 + check
fx="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fx"
run_init "$fx"
t4_assert_eq "0" "$T4_RC" "E1: init exit=0"
entry="$fx/$ENTRY_REL"
t4_assert_eq "symlink" "$( [ -L "$entry" ] && echo symlink || echo other )" "E1: 入口为软链（AC1）"
tgt="$(readlink "$entry" 2>/dev/null || true)"
t4_info "E1 readlink → $tgt"
t4_assert_contains "$tgt" "npm/node_modules/${PKG_NAME}/bin/shim/nao-fleet.sh" "E1: readlink 目标 = 包内 shim（相对路径，AC1）"
t4_assert_not_contains "$tgt" "$PKG_VERSION" "E1/BR3: 目标路径不含版本号"
t4_assert_eq "" "$(cd "$fx" && git status --porcelain -- .pi/nao-fleet.sh 2>/dev/null)" "E1/BR6: 入口不被 git 跟踪（info/exclude 生效）"

t4_run_shim "$fx" "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED
t4_assert_eq "0" "$T4_RC" "E1: .pi/nao-fleet.sh check exit=0（AC1 第二证据）"
t4_assert_contains "$T4_OUT" "check: OK" "E1: check 输出 OK"

# ---------------------------------------------------------------- E2 子目录
( cd "$fx/docs" 2>/dev/null || mkdir -p "$fx/docs" )
out_sub="$(cd "$fx/docs" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash ../.pi/nao-fleet.sh check 2>&1)"; rc_sub=$?
t4_assert_eq "0" "$rc_sub" "E2: 子目录执行 rc=0（AC2）"
t4_assert_contains "$out_sub" "check: OK" "E2: 子目录执行输出与根一致（含 check: OK）"

# ---------------------------------------------------------------- E3 幂等
t0="$(stat -c %Y "$entry" 2>/dev/null)"; l0="$(readlink "$entry")"
sleep 1
run_init "$fx"
t4_assert_eq "0" "$T4_RC" "E3: 第二次 init exit=0"
t4_assert_eq "$l0" "$(readlink "$entry")" "E3: 二次 init 后软链目标不变（BR4）"
t4_assert_eq "$t0" "$(stat -c %Y "$entry" 2>/dev/null)" "E3: 二次 init 后 mtime 不变（零写）"
# 扩展 API 幂等（连跑两次 ensureEntry）
api='import {ensureEntry} from "./.agents/extensions/nao-entry.mjs";
const proj=process.argv[1];
const a=ensureEntry({proj}); const b=ensureEntry({proj});
console.log(JSON.stringify({a:a.action,b:b.action,ok:a.ok&&b.ok}));'
api_out="$(cd "$T4_ROOT" && node --input-type=module -e "$api" "$fx" 2>&1)"
t4_info "E3 API: $api_out"
t4_assert_contains "$api_out" '"b":"keep"' "E3: ensureEntry 二次 = keep（扩展幂等）"

# ---------------------------------------------------------------- E4 悬空/错指重建
ln -sfn "npm/node_modules/does-not-exist/bin/shim/nao-fleet.sh" "$entry"
t4_assert_eq "dangling" "$( [ -L "$entry" ] && { [ -e "$entry" ] && echo ok || echo dangling; } || echo other )" "E4: 夹具已造悬空软链（前置）"
run_init "$fx"
t4_assert_eq "0" "$T4_RC" "E4: init 重建 exit=0"
t4_assert_eq "$l0" "$(readlink "$entry")" "E4: 悬空软链被重建为正确目标（AC7）"
t4_assert_eq "0" "$(cd "$fx" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check >/dev/null 2>&1; echo $?)" "E4: 重建后 check rc=0"

# ---------------------------------------------------------------- E5 包装回落
fxw="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxw"
run_init "$fxw" NAO_ENTRY_SYMLINK=off
t4_assert_eq "0" "$T4_RC" "E5: wrapper init exit=0"
entryw="$fxw/$ENTRY_REL"
t4_assert_eq "file" "$( [ -L "$entryw" ] && echo symlink || { [ -f "$entryw" ] && echo file || echo other; } )" "E5: 入口为包装文件（AC6 回落路径）"
t4_assert_contains "$(cat "$entryw" 2>/dev/null)" "exec bash" "E5: 包装含 exec bash"
t4_assert_not_contains "$(cat "$entryw" 2>/dev/null)" "NAO_SHIM_ENTERED=1" "E5/BR2: 包装不含机制逻辑"
t4_run_shim "$fxw" "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED
t4_assert_eq "0" "$T4_RC" "E5: 包装入口 check rc=0（AC6）"

# ---------------------------------------------------------------- E6 包装 + 目标缺失（AC10）
before_md5="$(md5sum "$entryw" 2>/dev/null | awk '{print $1}')"
rm -rf "$fxw/.pi/npm/node_modules"
T4_OUT="$(cd "$fxw" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED -u PI_CODING_AGENT_DIR HOME="$(mktemp -d "$T4_CACHE_DIR/emptyhome.XXXXXX")" timeout 5 bash .pi/nao-fleet.sh check 2>/tmp/t609-e6-err.$$)"
T4_RC=$?
T4_ERR="$(cat /tmp/t609-e6-err.$$ 2>/dev/null; rm -f /tmp/t609-e6-err.$$)"
joined_e6="$(printf '%s\n%s' "$T4_OUT" "$T4_ERR")"
t4_info "E6 rc=$T4_RC"
t4_assert_ne "124" "$T4_RC" "E6: 未超时（五态·超时面；timeout 5 未触发）"
t4_assert_eq "2" "$T4_RC" "E6: 目标缺失 exit=2（AC10）"
t4_assert_eq "1" "$(printf '%s\n' "$joined_e6" | grep -cE '^DEGRADED:')" "E6: 恰一行 DEGRADED（AC10）"
t4_assert_contains "$joined_e6" "pi install -l --approve npm:nao-fleet@<pin>" "E6: 含可复制恢复命令（AC10）"
t4_assert_not_contains "$joined_e6" "No such file or directory" "E6: 不得退化成 bash ENOENT（AC10 判禁）"
t4_assert_eq "$before_md5" "$(md5sum "$entryw" 2>/dev/null | awk '{print $1}')" "E6: 入口本身未被改动"

# ---------------------------------------------------------------- E7 非 git 仓（AC5）
fxn="$(mktemp -d "$T4_CACHE_DIR/nogit.XXXXXX")"
t4_materialize "$fxn"
run_init "$fxn"
t4_assert_eq "0" "$T4_RC" "E7: 非 git 仓 init exit=0"
t4_assert_eq "symlink" "$( [ -L "$fxn/$ENTRY_REL" ] && echo symlink || echo other )" "E7: 非 git 仓软链创建成功（AC5）"
t4_assert_absent "$fxn/.git" "E7: 夹具确无 .git（前置）"

# ---------------------------------------------------------------- E8 .pi 只读（AC4 故障注入）
fxr="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxr"
chmod 0555 "$fxr/.pi"
ro="import naoEntry from 'file://${T4_ROOT}/.agents/extensions/nao-entry.mjs';
process.chdir(process.argv[1]);
try { naoEntry({ on(){} }); console.log('NO_THROW'); } catch(e){ console.log('THREW:'+e.message); process.exit(1);}"
ro_out="$(node --input-type=module -e "$ro" "$fxr" 2>&1 || true)"
chmod 0755 "$fxr/.pi"
t4_info "E8: $ro_out"
t4_assert_contains "$ro_out" "NO_THROW" "E8: 只读 .pi 下工厂不 throw（AC4）"
t4_assert_match "$ro_out" '\[nao-entry\]' "E8: 失败只给一行 warn（stderr 前缀）"
t4_assert_eq "1" "$(printf '%s\n' "$ro_out" | grep -c '^\[nao-entry\]' || true)" "E8: warn 恰一行（不刷屏）"

# ---------------------------------------------------------------- E9 NAO_ENTRY=off（AC8）
fxo="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxo"
mkdir -p "$fxo/.git/info"
run_init "$fxo" NAO_ENTRY=off
t4_assert_eq "0" "$T4_RC" "E9: NAO_ENTRY=off init exit=0"
t4_assert_absent "$fxo/$ENTRY_REL" "E9: 不创建入口（AC8）"
t4_assert_not_contains "$(cat "$fxo/.git/info/exclude" 2>/dev/null)" "nao-fleet.sh" "E9: 不写 exclude（AC8）"
# 五态·失败无输出：逃生阀下零动作、零 warn（不可与「静默吞错」混淆 —— 它连尝试都没有）
api_off='import {ensureEntry} from "file://'"$T4_ROOT"'/.agents/extensions/nao-entry.mjs"; const r=ensureEntry({proj:process.argv[1],env:{...process.env,NAO_ENTRY:"off"}}); console.log(JSON.stringify({action:r.action,warn:r.warnings.length}));'
off_out="$(node --input-type=module -e "$api_off" "$fxo" 2>&1)"
t4_assert_eq '{"action":"skip","warn":0}' "$off_out" "E9: 零动作且零 warn（五态·失败无输出）"

# ---------------------------------------------------------------- E10 pin 不符（AC12）
fxp="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxp"; run_init "$fxp" >/dev/null 2>&1
node -e 'const fs=require("fs");const p=process.argv[1];const j=JSON.parse(fs.readFileSync(p,"utf8"));j.packages=["npm:nao-fleet@0.0.1"];fs.writeFileSync(p,JSON.stringify(j,null,2));' "$fxp/.pi/settings.json"
T4_OUT="$(cd "$fxp" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check 2>/tmp/t609-e10-err.$$)"
T4_RC=$?
T4_ERR="$(cat /tmp/t609-e10-err.$$ 2>/dev/null; rm -f /tmp/t609-e10-err.$$)"
joined_e10="$(printf '%s\n%s' "$T4_OUT" "$T4_ERR")"
t4_assert_eq "2" "$T4_RC" "E10: pin 不符 exit=2（AC12）"
t4_assert_contains "$joined_e10" "机制包版本不符" "E10: 点名版本不符（校验未被绕过）"

# ---------------------------------------------------------------- E11 check 探针（AC14）
fxq="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxq"; run_init "$fxq" >/dev/null 2>&1
# 正常仓（无残留）⇒ 入口形态行 + rc=0、无残留 warn
out_q="$(cd "$fxq" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check 2>&1)"; rc_q=$?
t4_assert_eq "0" "$rc_q" "E11: 正常仓 check rc=0"
t4_assert_contains "$out_q" "入口形态 .pi/nao-fleet.sh：symlink→" "E11: 输出入口形态一行（AC14）"
t4_assert_not_contains "$out_q" "活文档残留旧路径" "E11: 无残留时零输出"
# P3 负控：tests/ 里的旧路径**不计入**（下游仓 tests 极可能有历史引用，不得永久 warn）
mkdir -p "$fxq/tests"
printf 'bash .agents/scripts/nao-fleet.sh check\n' > "$fxq/tests/history.md"
out_qt="$(cd "$fxq" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check 2>&1)"; rc_qt=$?
t4_assert_eq "0" "$rc_qt" "E11/P3: tests/ 残留时 rc=0"
t4_assert_not_contains "$out_qt" "活文档残留旧路径" "E11/P3: tests/ 残留不计数（无噪音）"
# 归档任务目录 docs/T* 同样排除
mkdir -p "$fxq/docs/T999-synthetic"
printf 'bash .agents/scripts/nao-fleet.sh check\n' > "$fxq/docs/T999-synthetic/README.md"
out_qa="$(cd "$fxq" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check 2>&1)"; rc_qa=$?
t4_assert_eq "0" "$rc_qa" "E11/P3: docs/T* 残留时 rc=0"
t4_assert_not_contains "$out_qa" "活文档残留旧路径" "E11/P3: docs/T* 归档残留不计数"
# T611：docs/archive/ 与「迁移说明句」均不计数（命令形态才计数）
mkdir -p "$fxq/docs/archive"
printf 'bash .agents/scripts/nao-fleet.sh check\n' > "$fxq/docs/archive/old.md"
printf '旧的 `.agents/scripts/nao-fleet.sh` 已移除，入口改 `.pi/nao-fleet.sh`。\n' > "$fxq/AGENTS.md"
out_q611="$(cd "$fxq" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check 2>&1)"; rc_q611=$?
t4_assert_eq "0" "$rc_q611" "E11/T611: archive + 叙述句时 rc=0"
t4_assert_not_contains "$out_q611" "活文档残留旧路径" "E11/T611: archive 与叙述句不计数（只认命令形态）"
# 造活文档残留 ⇒ warn 出现但 rc 仍 0（warn-only）
mkdir -p "$fxq/docs"
printf 'bash .agents/scripts/nao-fleet.sh check\n' > "$fxq/docs/README.md"
out_q2="$(cd "$fxq" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash .pi/nao-fleet.sh check 2>&1)"; rc_q2=$?
t4_assert_eq "0" "$rc_q2" "E11: 残留时 rc 仍 0（warn-only 不改 rc）"
t4_assert_contains "$out_q2" "活文档残留旧路径" "E11: 活文档残留命中（AC14）"
t4_assert_eq "1" "$(printf '%s\n' "$out_q2" | grep -oE '活文档残留旧路径：[0-9]+' | grep -oE '[0-9]+' | head -1)" "E11/P3: 仅活文档计入（1 处，tests 未计）"
# 逃生阀
out_q3="$(cd "$fxq" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED NAO_ENTRY_PROBE=off timeout 60 bash .pi/nao-fleet.sh check 2>&1)"; rc_q3=$?
t4_assert_eq "0" "$rc_q3" "E11: 探针关闭 rc=0"
t4_assert_not_contains "$out_q3" "入口形态" "E11: NAO_ENTRY_PROBE=off 关闭探针"

# ---------------------------------------------------------------- 变异负控（判据非空转）
# M1：把入口指错 ⇒ 断言式必须红（反断言：readlink 不含期望片段）
fxm="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxm"; run_init "$fxm" >/dev/null 2>&1
ln -sfn "npm/node_modules/wrong/bin/shim/nao-fleet.sh" "$fxm/$ENTRY_REL"
m1="$(readlink "$fxm/$ENTRY_REL")"
if printf '%s' "$m1" | grep -q "npm/node_modules/${PKG_NAME}/bin/shim/nao-fleet.sh"; then
  t4_bad "M1: 错指后仍命中期望目标（判据空转）"
else
  t4_ok "M1: 错指后反断言必红（判据非空转）"
fi
# M2：入口缺失 ⇒ 形态检测必命中 missing（探针不空转；入口已删，直接调包内 shim）
rm -f "$fxm/$ENTRY_REL"
out_m2="$(cd "$fxm" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED timeout 60 bash ".pi/npm/node_modules/${PKG_NAME}/bin/shim/nao-fleet.sh" check 2>&1)"
t4_assert_contains "$out_m2" "入口形态 .pi/nao-fleet.sh：missing" "M2: 缺失入口被探针点名（missing）"

t4_exit
