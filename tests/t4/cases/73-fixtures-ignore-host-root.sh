#!/usr/bin/env bash
# 用例 73 —— #381：夹具必须同时清 NAO_FLEET / NAO_SKILLS
#
# 判据：
#   ① lib.sh 单点定义 T4_NAO_UNSET_ARGS=(-u NAO_FLEET -u NAO_SKILLS)，并默认 unset 宿主继承的 NAO_FLEET / NAO_SKILLS（T690）
#   ② case 文件里不再有裸 `-u NAO_SKILLS`（非注释行，且不经过 T4_NAO_UNSET_ARGS）
#   ③ 宿主导出 NAO_FLEET/NAO_SKILLS 时，经该数组后的子进程两个变量都不在场
#   ④ 同一夹具：清两者 ⇒ 读夹具；只清 NAO_SKILLS + NAO_FLEET=真仓 ⇒ 读真仓（负控镜像，证明①承重）
#
# 夹具：纯文件系统（lab = 真仓 .agents 副本 + 1 个 marker）；不建会话、不调后端、零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

LIB="$T4_ROOT/tests/t4/lib.sh"
t4_assert_file "$LIB" "前置：lib.sh 存在"
t4_assert_contains "$(cat "$LIB")" 'T4_NAO_UNSET_ARGS=(-u NAO_FLEET -u NAO_SKILLS)' \
  "① 单点定义同时清 NAO_FLEET / NAO_SKILLS"
t4_assert_contains "$(cat "$LIB")" 'unset NAO_FLEET' \
  "① 启动时中和宿主继承的 NAO_FLEET"
t4_assert_contains "$(cat "$LIB")" 'unset NAO_SKILLS' \
  "① 启动时中和宿主继承的 NAO_SKILLS（T690）"

BARE="$(grep -rn -- '-u NAO_SKILLS' "$T4_ROOT"/tests/t4/cases/*.sh 2>/dev/null \
  | grep -vE ':[0-9]+:[[:space:]]*#' | grep -v 'T4_NAO_UNSET_ARGS' \
  | grep -v '/73-fixtures-ignore-host-root.sh:' || true)"
t4_assert_eq "" "$BARE" "② 无裸 -u NAO_SKILLS（所有调用点经 T4_NAO_UNSET_ARGS）"

PROBE="$T4_CACHE_DIR/c73-probe-$$.sh"
cat > "$PROBE" <<'EOF'
source "$1"
env "${T4_NAO_UNSET_ARGS[@]}" bash -c 'printf "%s:%s" "${NAO_FLEET-unset}" "${NAO_SKILLS-unset}"'
EOF
OUT="$(env NAO_FLEET=/host/fleet NAO_SKILLS=/host/skills bash "$PROBE" "$LIB")"
t4_assert_eq "unset:unset" "$OUT" "③ 数组对宿主导出值生效：两个变量都不在场"

LAB="$T4_CACHE_DIR/lab73-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具：复制 .agents 失败"; t4_exit; }
printf 'x\n' > "$LAB/.agents/zz-381-marker.txt"
REAL_FILES="$(find "$T4_ROOT/.agents" -type f ! -path '*/.nao-obsolete/*' | wc -l | tr -d ' ')"
LAB_FILES="$(find "$LAB/.agents" -type f ! -path '*/.nao-obsolete/*' | wc -l | tr -d ' ')"
t4_assert_ne "$REAL_FILES" "$LAB_FILES" "夹具自证：lab 文件数 $LAB_FILES ≠ 真仓 $REAL_FILES（marker 生效）"

OUT_CLEAN="$(cd "$LAB" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_STASH_ROOT="$T4_CACHE_DIR/c73-none" \
  bash "$LAB/.agents/scripts/nao-fleet.sh" check 2>&1)"
t4_assert_contains "$OUT_CLEAN" "files=$LAB_FILES" \
  "④ 正控：清两者 ⇒ 读夹具（files=$LAB_FILES）"

# ③b 启动期中和（T690）：宿主导出真仓 NAO_SKILLS 时，仅 source lib.sh 的隐式子进程也必须读夹具。
START_PROBE="$T4_CACHE_DIR/c73-startup-$$.sh"
cat > "$START_PROBE" <<'EOF'
source "$1"
cd "$2" && env -u NAO_STASH_ROOT bash "$2/.agents/scripts/nao-fleet.sh" check 2>&1
EOF
OUT_START="$(env NAO_SKILLS="$T4_ROOT" NAO_FLEET="$T4_ROOT" bash "$START_PROBE" "$LIB" "$LAB")"
t4_assert_contains "$OUT_START" "files=$LAB_FILES" \
  "③b 宿主 NAO_SKILLS/NAO_FLEET=真仓 经 lib.sh 启动中和 ⇒ 隐式子进程仍读夹具（files=$LAB_FILES）"

# ③c 显式优先级不受启动中和影响：source lib.sh 后显式 env NAO_SKILLS=真仓 仍生效。
OUT_EXPLICIT="$(bash -c 'source "$1"; cd "$2" && env -u NAO_STASH_ROOT NAO_SKILLS="$3" bash "$2/.agents/scripts/nao-fleet.sh" check 2>&1' \
  _ "$LIB" "$LAB" "$T4_ROOT")"
t4_assert_contains "$OUT_EXPLICIT" "files=$REAL_FILES" \
  "③c 显式 env NAO_SKILLS=真仓 仍生效（启动中和不破坏优先级正控，files=$REAL_FILES）"

OUT_LEAK="$(cd "$LAB" && env -u NAO_SKILLS NAO_FLEET="$T4_ROOT" NAO_STASH_ROOT="$T4_CACHE_DIR/c73-none" \
  bash "$LAB/.agents/scripts/nao-fleet.sh" check 2>&1)"
t4_assert_contains "$OUT_LEAK" "files=$REAL_FILES" \
  "④ 负控镜像：只清 NAO_SKILLS + NAO_FLEET=真仓 ⇒ 读真仓（files=$REAL_FILES）"

t4_exit
