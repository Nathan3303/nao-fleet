# =============================================================================
# fleet/lib/config.sh — 项目级运行配置（T644 · Issue #412）
#
# 文件：<仓根>/.nao-fleet/config.yaml（项目侧，随仓库提交；不写 = 包默认）
# 兼容：旧 .agents/fleet.config.yaml 仍可读；新路径存在时优先。
# 优先级：CLI 参数 > 环境变量 > 本文件 > 包内默认
#
# 严格子集（禁 Tab）：
#   version: 1
#   host: pi
#   roles:
#     enabled: [pm, rd-be]
#     aliases:
#       be: rd-be
#     models:
#       pm: <模型 id>
#   layout:
#     start: [pm, rd-be]
#   runtime:
#     ready_timeout_ms: 20000
#   docs:
#     tasks_state: docs/tasks-state.md
#   worktree:
#     setup: <命令>
#     shared_dirs: [node_modules, data]
#     include: [.env]
#   release:
#     kind: auto|npm|tag|none|custom
#     verify: <命令>
#   feedback:
#     source_repo: owner/repo   # 机制反馈源仓（默认 Nathan3303/nao-fleet）
#
# 本模块只解析与合并；角色/模型/别名的合法性在 load_manifest 之后由 config_apply_manifest 校验。
# =============================================================================

CFG_LOADED=0
CFG_PRESENT=0
CFG_FILE=""
CFG_HOST=""
CFG_TIMEOUT=""
CFG_TASKS_STATE=""
CFG_HAS_ENABLED=0
CFG_ROLE_ENABLED=()
CFG_WORKTREE_SETUP=""
CFG_WORKTREE_SHARED_DIRS=()
CFG_WORKTREE_INCLUDE=()
CFG_START=()
CFG_RELEASE_KIND=""
CFG_RELEASE_VERIFY=""
CFG_FEEDBACK_SOURCE_REPO=""
declare -A CFG_ALIAS CFG_MODEL CFG_ENABLED_CANON
CFG_ALIAS=()
CFG_MODEL=()
CFG_ENABLED_CANON=()
CFG_START_CANON=()

config_load() {
  CFG_PRESENT=0; CFG_FILE=""; CFG_HOST=""; CFG_TIMEOUT=""; CFG_TASKS_STATE=""
  CFG_HAS_ENABLED=0
  CFG_ROLE_ENABLED=(); CFG_ALIAS=(); CFG_MODEL=(); CFG_START=()
  CFG_ENABLED_CANON=(); CFG_START_CANON=()
  CFG_WORKTREE_SETUP=""; CFG_WORKTREE_SHARED_DIRS=(); CFG_WORKTREE_INCLUDE=()
  CFG_RELEASE_KIND=""; CFG_RELEASE_VERIFY=""
  CFG_FEEDBACK_SOURCE_REPO=""
  CFG_LOADED=1
  local f="$PWD/.nao-fleet/config.yaml" legacy="$PWD/.agents/fleet.config.yaml" out
  if [[ -f "$f" ]]; then
    [[ -f "$legacy" ]] && warn "同时存在 .nao-fleet/config.yaml 与 .agents/fleet.config.yaml；以新路径为准（旧文件可删）"
  elif [[ -f "$legacy" ]]; then
    f="$legacy"
    warn "配置路径已迁移：请把 .agents/fleet.config.yaml 移到 .nao-fleet/config.yaml（旧路径下个 MINOR 移除）"
  else
    return 0
  fi
  CFG_PRESENT=1; CFG_FILE="$f"
  out="$(awk -F'\t' '
    function err(line, msg) { print "ERR\t" line "\t" msg; bad = 1 }
    function pathlist(line, val, tag,    a, n, i, t) {
      if (val !~ /^\[[^]]*\]$/) { err(line, tag " 须为 [a, b] 列表"); return }
      gsub(/^\[|\]$/, "", val); n = split(val, a, /,/)
      if (n == 0) { err(line, tag " 为空"); return }
      for (i = 1; i <= n; i++) {
        t = a[i]; gsub(/^[[:space:]]+|[[:space:]]+$/, "", t)
        if (t == "") { err(line, tag " 含空条目"); continue }
        if (t ~ /^\// || t ~ /(^|\/)\.\.($|\/)/) { err(line, tag " 禁止绝对路径/..: " t); continue }
        if (t !~ /^[A-Za-z0-9._\/-]+$/) { err(line, tag " 条目非法: " t); continue }
        print tag "\t" t
      }
    }
    function list(line, val, tag,    a, n, i, t) {
      if (val !~ /^\[[^]]*\]$/) { err(line, tag " 须为 [a, b] 列表"); return }
      gsub(/^\[|\]$/, "", val); n = split(val, a, /,/)
      if (n == 0) { err(line, tag " 为空"); return }
      for (i = 1; i <= n; i++) {
        t = a[i]; gsub(/^[[:space:]]+|[[:space:]]+$/, "", t)
        if (t == "") { err(line, tag " 含空条目"); continue }
        if (t !~ /^[a-z0-9][a-z0-9-]*$/) { err(line, tag " 条目非法: " t); continue }
        print tag "\t" t
      }
    }
    BEGIN { bad = 0; section = ""; subs = ""; have_version = 0 }
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*$/ { next }
    {
      if ($0 ~ /\t/) { err(FNR, "禁止 Tab 缩进"); next }
      if ($0 !~ /^ /) {
        subs = ""
        if ($0 ~ /^version:[[:space:]]*[0-9]+[[:space:]]*$/) {
          v = $0; sub(/^version:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          if (v != "1") err(FNR, "version 只支持 1，得到 " v)
          have_version = 1; next
        }
        if ($0 ~ /^host:[[:space:]]*[a-z0-9][a-z0-9-]*[[:space:]]*$/) {
          v = $0; sub(/^host:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          print "HOST\t" v; next
        }
        if ($0 ~ /^roles:[[:space:]]*$/) { section = "roles"; next }
        if ($0 ~ /^layout:[[:space:]]*$/) { section = "layout"; next }
        if ($0 ~ /^runtime:[[:space:]]*$/) { section = "runtime"; next }
        if ($0 ~ /^docs:[[:space:]]*$/) { section = "docs"; next }
        if ($0 ~ /^worktree:[[:space:]]*$/) { section = "worktree"; next }
        if ($0 ~ /^release:[[:space:]]*$/) { section = "release"; next }
        if ($0 ~ /^feedback:[[:space:]]*$/) { section = "feedback"; next }
        err(FNR, "顶层未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "roles") {
        subs = ""
        if ($0 ~ /^  enabled:[[:space:]]*\[/) {
          v = $0; sub(/^  enabled:[[:space:]]*/, "", v); list(FNR, v, "ENABLED"); next
        }
        if ($0 ~ /^  aliases:[[:space:]]*$/) { subs = "aliases"; next }
        if ($0 ~ /^  models:[[:space:]]*$/) { subs = "models"; next }
        err(FNR, "roles 下未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "layout") {
        if ($0 ~ /^  start:[[:space:]]*\[/) {
          v = $0; sub(/^  start:[[:space:]]*/, "", v); list(FNR, v, "START"); next
        }
        err(FNR, "layout 下未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "runtime") {
        if ($0 ~ /^  ready_timeout_ms:[[:space:]]*[0-9]+[[:space:]]*$/) {
          v = $0; sub(/^  ready_timeout_ms:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          if (v + 0 < 1000 || v + 0 > 600000) err(FNR, "ready_timeout_ms 越界（1000..600000）: " v)
          else print "TIMEOUT\t" v
          next
        }
        err(FNR, "runtime 下未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "docs") {
        if ($0 ~ /^  tasks_state:[[:space:]]*[^[:space:]]+[[:space:]]*$/) {
          v = $0; sub(/^  tasks_state:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          print "TASKS\t" v; next
        }
        err(FNR, "docs 下未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "worktree") {
        if ($0 ~ /^  setup:[[:space:]]*[^[:space:]]/) {
          v = $0; sub(/^  setup:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          if (v == "") err(FNR, "worktree.setup 为空")
          else print "WTSETUP\t" v
          next
        }
        if ($0 ~ /^  shared_dirs:[[:space:]]*\[/) {
          v = $0; sub(/^  shared_dirs:[[:space:]]*/, "", v); pathlist(FNR, v, "WTSHARED"); next
        }
        if ($0 ~ /^  include:[[:space:]]*\[/) {
          v = $0; sub(/^  include:[[:space:]]*/, "", v); pathlist(FNR, v, "WTINCLUDE"); next
        }
        err(FNR, "worktree 下未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "release") {
        if ($0 ~ /^  kind:/) {
          v = $0; sub(/^  kind:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          if (v == "") err(FNR, "release.kind 为空（可用：auto|npm|tag|none|custom）")
          else if (v != "auto" && v != "npm" && v != "tag" && v != "none" && v != "custom")
            err(FNR, "release.kind 非法值: " v "（可用：auto|npm|tag|none|custom）")
          else print "RKIND\t" v
          next
        }
        if ($0 ~ /^  verify:/) {
          v = $0; sub(/^  verify:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          if (v ~ /^".*"$/) v = substr(v, 2, length(v) - 2)
          else if (v ~ /^'.*'$/) v = substr(v, 2, length(v) - 2)
          if (v == "") err(FNR, "release.verify 为空")
          else print "RVERIFY\t" v
          next
        }
        err(FNR, "release 下未知键: " $0); next
      }
      if ($0 ~ /^  [^ ]/ && section == "feedback") {
        if ($0 ~ /^  source_repo:/) {
          v = $0; sub(/^  source_repo:[[:space:]]*/, "", v); sub(/[[:space:]]*$/, "", v)
          if (v == "") err(FNR, "feedback.source_repo 为空（期望 owner/repo，如 Nathan3303/nao-fleet）")
          else if (v !~ "^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$") err(FNR, "feedback.source_repo 非法值: " v "（期望 owner/repo，如 Nathan3303/nao-fleet）")
          else print "FREPO\t" v
          next
        }
        err(FNR, "feedback 下未知键: " $0); next
      }
      if ($0 ~ /^    [a-z0-9][a-z0-9-]*:[[:space:]]*[^[:space:]][^[:space:]]*[[:space:]]*$/ && section == "roles" && subs != "") {
        key = $0; sub(/^    /, "", key); sub(/:.*/, "", key)
        val = $0; sub(/^    [a-z0-9][a-z0-9-]*:[[:space:]]*/, "", val); sub(/[[:space:]]*$/, "", val)
        if (val !~ /^[A-Za-z0-9._@\/:-]+$/) { err(FNR, subs "." key " 值含非法字符: " val); next }
        print (subs == "aliases" ? "ALIAS" : "MODEL") "\t" key "\t" val
        next
      }
      err(FNR, "无法解析: " $0)
    }
    END {
      if (bad) exit 1
      if (!have_version) { print "ERR\t0\t缺少 version: 1"; exit 1 }
    }
  ' "$f")" || {
    while IFS=$'\t' read -r tag line msg; do
      [[ "$tag" == "ERR" ]] || continue
      printf '%s:%s: %s\n' "$f" "$line" "$msg" >&2
    done <<< "$out"
    die "fleet.config.yaml 解析失败: $f"
  }

  local k a b
  while IFS=$'\t' read -r k a b; do
    case "$k" in
      HOST)    CFG_HOST="$a" ;;
      TIMEOUT) CFG_TIMEOUT="$a" ;;
      TASKS)   CFG_TASKS_STATE="$a" ;;
      ENABLED) CFG_ROLE_ENABLED+=("$a") ;;
      ALIAS)   CFG_ALIAS["$a"]="$b" ;;
      MODEL)   CFG_MODEL["$a"]="$b" ;;
      START)   CFG_START+=("$a") ;;
      WTSETUP) CFG_WORKTREE_SETUP="$a" ;;
      WTSHARED) CFG_WORKTREE_SHARED_DIRS+=("$a") ;;
      WTINCLUDE) CFG_WORKTREE_INCLUDE+=("$a") ;;
      RKIND)   CFG_RELEASE_KIND="$a" ;;
      RVERIFY) CFG_RELEASE_VERIFY="$a" ;;
      FREPO)   CFG_FEEDBACK_SOURCE_REPO="$a" ;;
    esac
  done <<< "$out"

  # 环境变量 > 配置：只在环境变量未给时回落；显式空串也视为未给。
  if [[ -z "${NAO_TASKS_STATE:-}" && -n "$CFG_TASKS_STATE" ]]; then
    TASKS_STATE="$CFG_TASKS_STATE"
  fi
  if [[ -z "${NAO_HERDR_READY_TIMEOUT_MS:-}" && -n "$CFG_TIMEOUT" ]]; then
    TERM_READY_TIMEOUT_MS="$CFG_TIMEOUT"
    export NAO_HERDR_READY_TIMEOUT_MS="$CFG_TIMEOUT"
  fi
  return 0
}

# load_manifest 之后调用：校验并合并别名 / 模型 / 启用集 / start 档案。
config_apply_manifest() {
  (( CFG_LOADED )) || return 0
  local r id
  CFG_ENABLED_CANON=(); CFG_START_CANON=(); CFG_HAS_ENABLED=0
  for r in "${!CFG_ALIAS[@]}"; do
    id="${CFG_ALIAS[$r]}"
    [[ -n "${ROLE_CARDS[$id]+x}" ]] || die "fleet.config.yaml: aliases.$r 指向未知角色 $id"
    if [[ -n "${ALIAS_ROLE[$r]:-}" ]]; then
      [[ "${ALIAS_ROLE[$r]}" == "$id" ]] || die "fleet.config.yaml: aliases.$r 与现有别名冲突"
    elif [[ -n "${ROLE_CARDS[$r]+x}" ]]; then
      die "fleet.config.yaml: aliases.$r 与现有角色冲突"
    fi
    ALIAS_ROLE["$r"]="$id"
  done
  for r in "${!CFG_MODEL[@]}"; do
    id="${ALIAS_ROLE[$r]:-$r}"
    [[ -n "${ROLE_CARDS[$id]+x}" ]] || die "fleet.config.yaml: models.$r 指向未知角色 $r"
    ROLE_MODEL["$id"]="${CFG_MODEL[$r]}"
  done
  for r in "${CFG_ROLE_ENABLED[@]}"; do
    id="${ALIAS_ROLE[$r]:-$r}"
    [[ -n "${ROLE_CARDS[$id]+x}" ]] || die "fleet.config.yaml: roles.enabled 含未知角色 $r"
    CFG_ENABLED_CANON["$id"]=1
    CFG_HAS_ENABLED=1
  done
  for r in "${CFG_START[@]}"; do
    id="${ALIAS_ROLE[$r]:-$r}"
    [[ -n "${ROLE_CARDS[$id]+x}" ]] || die "fleet.config.yaml: layout.start 含未知角色 $r"
    if (( CFG_HAS_ENABLED )) && [[ -z "${CFG_ENABLED_CANON[$id]:-}" ]]; then
      die "fleet.config.yaml: layout.start 含未启用角色 $id"
    fi
    CFG_START_CANON+=("$id")
  done
}

# 角色是否在本项目启用（无 enabled 列表 = 全部启用）。
config_role_enabled() {
  (( CFG_HAS_ENABLED )) || return 0
  [[ -n "${CFG_ENABLED_CANON[${1-}]:-}" ]]
}

# start 档案：未配置 = pm（保持旧行为）。
config_start_roles() {
  if (( ${#CFG_START_CANON[@]} > 0 )); then
    printf '%s\n' "${CFG_START_CANON[@]}"
  else
    printf 'pm\n'
  fi
}

# check -v 用：一行摘要（默认摘要面不打印）。
config_summary() {
  if (( CFG_PRESENT )); then
    local enabled="all" start="" r
    (( CFG_HAS_ENABLED )) && enabled="${#CFG_ENABLED_CANON[@]}/${#ROLE_ORDER[@]}"
    for r in "${CFG_START_CANON[@]}"; do start+="${start:+,}$r"; done
    [[ -n "$start" ]] || start="pm"
    printf '  ✓ config.yaml（%s）：host=%s · roles=%s · start=%s\n' \
      "${CFG_FILE#$PWD/}" "${CFG_HOST:-<默认>}" "$enabled" "$start"
  else
    printf '  · 未发现 .nao-fleet/config.yaml（使用包默认）\n'
  fi
}

# 宿主选择：v1 只允许当前默认宿主（pi）；其他值 fail loud，不静默回落。
config_assert_host() {
  (( CFG_PRESENT )) || return 0
  [[ -z "$CFG_HOST" || "$CFG_HOST" == "$(host_default)" ]] \
    || die "fleet.config.yaml: host=$CFG_HOST 不是当前默认宿主 $(host_default)（v1 只允许默认宿主）"
}
