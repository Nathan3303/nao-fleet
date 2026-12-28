#!/usr/bin/env bash
# 用例 78 —— T644 项目级运行配置（.agents/fleet.config.yaml v1）
#
# 判据：
#   ① 合法配置：host / timeout / tasks_state / enabled / aliases / models / start 全部读出
#   ② load_manifest 后合并：别名可解析、配置模型覆盖包默认、enabled 生效、start 规范化、幂等
#   ③ 环境变量 > 配置：NAO_TASKS_STATE / NAO_HERDR_READY_TIMEOUT_MS 优先
#   ④ 非法配置 fail loud：未知键 / Tab / 超时越界 / 别名冲突 / 未启用角色 / 非默认宿主
#   ⑤ 无配置文件 = 零变化（CFG_PRESENT=0，默认 pm）
#
# 夹具：临时仓根 + 包内 roles.yaml/hosts.yaml；纯文件系统，不拉起会话、零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet" "$FX/.agents"
CFG="$FX/.nao-fleet/config.yaml"

write_cfg() { cat > "$CFG"; }

write_cfg <<'EOF'
version: 1
host: pi
roles:
  enabled: [pm, rd-be, qa]
  aliases:
    be: rd-be
  models:
    pm: test-model
layout:
  start: [pm, be]
runtime:
  ready_timeout_ms: 20000
docs:
  tasks_state: docs/tasks-state.md
release:
  kind: tag
feedback:
  source_repo: acme/widgets
EOF

run_cfg() {
  ( cd "$FX" && NAO_FLEET="$T4_ROOT" "$@" bash -c '
    source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/term.sh"
    config_load
    source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
    load_manifest
    config_apply_manifest
    printf "host=%s\ntimeout=%s\ntasks=%s\nterm=%s\nalias_be=%s\nmodel_pm=%s\nfeedback=%s\n" \
      "$CFG_HOST" "$CFG_TIMEOUT" "$TASKS_STATE" "${TERM_READY_TIMEOUT_MS:-}" \
      "${ALIAS_ROLE[be]:-}" "${ROLE_MODEL[pm]:-}" "${CFG_FEEDBACK_SOURCE_REPO:-}"
    printf "start=%s\n" "$(config_start_roles | paste -sd, -)"
    config_role_enabled pm && echo pm=on
    config_role_enabled arch-designer && echo arch=on || echo arch=off
    config_summary
  ' )
}

OUT="$(run_cfg)"
t4_assert_contains "$OUT" "host=pi" "① host 读出"
t4_assert_contains "$OUT" "timeout=20000" "① ready_timeout_ms 读出"
t4_assert_contains "$OUT" "tasks=docs/tasks-state.md" "① tasks_state 读出"
t4_assert_contains "$OUT" "term=20000" "① 就绪超时应用到 term"
t4_assert_contains "$OUT" "alias_be=rd-be" "② 别名合并"
t4_assert_contains "$OUT" "model_pm=test-model" "② 配置模型覆盖"
t4_assert_contains "$OUT" "feedback=acme/widgets" "② feedback.source_repo 读出"
t4_assert_contains "$OUT" "start=pm,rd-be" "② start 规范化为角色 id"
t4_assert_contains "$OUT" "pm=on" "② 启用角色可用"
t4_assert_contains "$OUT" "arch=off" "② 未启用角色被识别"
t4_assert_contains "$OUT" "roles=3/7" "② check 摘要含启用比"
t4_assert_contains "$OUT" "start=pm,rd-be" "② check 摘要含 start"

# ---------------------------------------------------------------- ③ 环境变量优先
OUT="$( cd "$FX" && NAO_FLEET="$T4_ROOT" NAO_TASKS_STATE=env-ledger.md NAO_HERDR_READY_TIMEOUT_MS=9000 bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/term.sh"
  config_load
  printf "tasks=%s\nterm=%s\n" "$TASKS_STATE" "${TERM_READY_TIMEOUT_MS:-}"
' )"
t4_assert_contains "$OUT" "tasks=env-ledger.md" "③ 环境变量覆盖 tasks_state"
t4_assert_contains "$OUT" "term=9000" "③ 环境变量覆盖就绪超时"

# ---------------------------------------------------------------- ④ 非法 fail loud
bad_case() {  # <名称> <内容> <期望片段>
  printf '%s\n' "$2" > "$CFG"
  local out rc
  out="$( cd "$FX" && NAO_FLEET="$T4_ROOT" bash -c '
    source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/term.sh"
    config_load
  ' 2>&1 )"; rc=$?
  t4_assert_ne "0" "$rc" "④ $1：rc≠0"
  t4_assert_contains "$out" "$3" "④ $1：点名原因"
}

bad_case "未知键" $'version: 1\nunknown: 1' "顶层未知键"
bad_case "Tab 缩进" $'version: 1\nroles:\n\tenabled: [pm]' "禁止 Tab"
bad_case "超时越界" $'version: 1\nruntime:\n  ready_timeout_ms: 999' "越界"
bad_case "缺 version" $'host: pi' "缺少 version"
bad_case "feedback 空值" $'version: 1\nfeedback:\n  source_repo:' "期望 owner/repo"
bad_case "feedback 多斜杠" $'version: 1\nfeedback:\n  source_repo: a/b/c' "期望 owner/repo"
bad_case "feedback 空格" $'version: 1\nfeedback:\n  source_repo: owner/repo x' "期望 owner/repo"
bad_case "feedback 非法字符" $'version: 1\nfeedback:\n  source_repo: owner/re!po' "期望 owner/repo"
bad_case "feedback 未知键" $'version: 1\nfeedback:\n  nope: x' "feedback 下未知键"
# T728：非法 feedback.source_repo 点名文件:行
printf 'version: 1\nfeedback:\n  source_repo: a/b/c\n' > "$CFG"
OUT="$( cd "$FX" && NAO_FLEET="$T4_ROOT" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  config_load
' 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "④ T728 非法 feedback.source_repo rc≠0"
t4_assert_contains "$OUT" "$CFG:3:" "④ T728 非法 feedback.source_repo 点名文件:行"
t4_assert_contains "$OUT" "期望 owner/repo" "④ T728 非法 feedback.source_repo 点名期望格式"

# 别名冲突（与现有角色同名）
write_cfg <<'EOF'
version: 1
roles:
  aliases:
    pm: rd-be
EOF
OUT="$( cd "$FX" && NAO_FLEET="$T4_ROOT" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/term.sh"
  config_load
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest
' 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "④ 别名冲突 rc≠0"
t4_assert_contains "$OUT" "aliases.pm" "④ 别名冲突点名键"

# start 含未启用角色
write_cfg <<'EOF'
version: 1
roles:
  enabled: [pm, rd-be]
layout:
  start: [pm, arch-designer]
EOF
OUT="$( cd "$FX" && NAO_FLEET="$T4_ROOT" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/term.sh"
  config_load
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest
' 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "④ start 未启用角色 rc≠0"
t4_assert_contains "$OUT" "未启用角色" "④ start 未启用角色点名"

# 非默认宿主
write_cfg <<'EOF'
version: 1
host: codex
EOF
OUT="$( cd "$FX" && NAO_FLEET="$T4_ROOT" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host-pi.sh"
  config_load
  host_manifest_load
  config_assert_host
' 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "④ 非默认宿主 rc≠0"
t4_assert_contains "$OUT" "不是当前默认宿主" "④ 非默认宿主点名"

# ---------------------------------------------------------------- ③b 旧路径兼容 + 双路径
write_cfg <<'EOF'
version: 1
host: pi
roles:
  enabled: [pm, rd-be, qa]
  aliases:
    be: rd-be
  models:
    pm: test-model
layout:
  start: [pm, rd-be]
EOF
mv "$CFG" "$FX/.agents/fleet.config.yaml"
OUT="$(run_cfg 2>&1)"
t4_assert_contains "$OUT" "配置路径已迁移" "③b 旧路径仍可读并提示弃用"
t4_assert_contains "$OUT" "alias_be=rd-be" "③b 旧路径别名生效"

cat > "$CFG" <<'EOF'
version: 1
host: pi
roles:
  enabled: [pm]
EOF
OUT="$(run_cfg 2>&1)"
t4_assert_contains "$OUT" "以新路径为准" "③b 双路径新路径优先并 warn"
t4_assert_contains "$OUT" "roles=1/7" "③b 双路径读取新配置"
rm -f "$FX/.agents/fleet.config.yaml"

# ---------------------------------------------------------------- ⑤ 无文件零变化
rm -f "$CFG"
OUT="$( cd "$FX" && NAO_FLEET="$T4_ROOT" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/term.sh"
  config_load
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest
  printf "present=%s\ntasks=%s\nstart=%s\nfeedback=%s\n" "$CFG_PRESENT" "$TASKS_STATE" "$(config_start_roles | paste -sd, -)" "${CFG_FEEDBACK_SOURCE_REPO:-}"
  config_summary
' )"
t4_assert_contains "$OUT" "present=0" "⑤ 无文件不启用配置"
t4_assert_contains "$OUT" "feedback=" "⑤ 无文件 feedback 保持默认（空）"
t4_assert_contains "$OUT" "tasks=docs/tasks-state.md" "⑤ 台账保持默认"
t4_assert_contains "$OUT" "start=pm" "⑤ start 保持 pm"
t4_assert_contains "$OUT" "未发现 .nao-fleet/config.yaml" "⑤ 摘要说明使用包默认"

t4_exit
