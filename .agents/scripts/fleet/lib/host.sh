# =============================================================================
# fleet/lib/host.sh — 宿主适配层（T636 · Issue #386）
#
# 职责：解析 .agents/hosts.yaml，把宿主差异收成**能力位 + 6 个操作**。
#   编排层只调本文件的 host_* 函数；宿主名不得出现在业务层（ensure / sessions / status …）。
#
# 契约（P0a · ADR docs/T636-host-adapter/adr-host-adapter.md）：
#   - 能力唯一事实 = hosts.yaml（本模块是唯一解析点）
#   - 严格子集：2 空格宿主导 / 4 空格字段 / 禁 Tab / 未知键报错 / 枚举越界报错
#   - 失败 fail loud：输出 `<文件>:<行>: <原因>` 并返回 1（不静默回落）
#   - 适配器命名：_host_<宿主导连字符转下划线>_<操作>；缺适配器 ⇒ 明确报缺失
#
# 依赖：core（SKILLS_DIR）。适配器实现见 host-<kind>.sh。
# =============================================================================

HOST_ORDER=()
HOST_DEFAULT=""
declare -A HOST_CAP=()

# 解析 hosts.yaml（严格子集）。成功：填充 HOST_ORDER / HOST_DEFAULT / HOST_CAP；失败：stderr 点名并返回 1。
host_manifest_load() {
  local f="$SKILLS_DIR/.agents/hosts.yaml" out="" tag a b c d e g h i
  [[ -f "$f" ]] || { printf '%s:1 hosts.yaml 缺失（应为 %s）\n' "$f" "$f" >&2; return 1; }

  out="$(awk '
    function err(line, msg) { printf "ERR\t%s\t%s\n", line, msg; bad = 1 }
    BEGIN { bad = 0; in_hosts = 0; cur = ""; n = 0; have_default = 0; have_version = 0 }
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*$/ { next }
    {
      if ($0 ~ /\t/) { err(FNR, "禁止 Tab 缩进"); next }
      if (!in_hosts) {
        if ($0 ~ /^version:[[:space:]]*[0-9]+[[:space:]]*$/) { have_version = 1; next }
        if ($0 ~ /^default:[[:space:]]*[a-z0-9][a-z0-9-]*[[:space:]]*$/) {
          def = $0; sub(/^default:[[:space:]]*/, "", def); sub(/[[:space:]]*$/, "", def)
          have_default = 1; next
        }
        if ($0 ~ /^hosts:[[:space:]]*$/) { in_hosts = 1; next }
        err(FNR, "顶层仅允许 version / default / hosts，得到: " $0); next
      }
      if ($0 ~ /^  [a-z0-9][a-z0-9-]*:[[:space:]]*$/) {
        cur = $0; sub(/^  /, "", cur); sub(/:[[:space:]]*$/, "", cur)
        if (cur in seen) { err(FNR, "重复宿主: " cur); next }
        seen[cur] = 1; order[++n] = cur; next
      }
      if (cur != "" && $0 ~ /^    [a-z_]+:[[:space:]]*[^[:space:]][^[:space:]]*[[:space:]]*$/) {
        key = $0; sub(/^    /, "", key); sub(/:.*/, "", key)
        val = $0; sub(/^    [a-z_]+:[[:space:]]*/, "", val); sub(/[[:space:]]*$/, "", val)
        if (key !~ /^(kind|binary|integration|system_prompt|structured_reply|resume|skills|hook_authority)$/) {
          err(FNR, cur " 未知字段: " key); next
        }
        if ((cur, key) in cap) { err(FNR, cur "." key " 重复"); next }
        cap[cur, key] = val; next
      }
      err(FNR, "无法解析: " $0)
    }
    END {
      if (bad) exit 1
      if (!have_version) { print "ERR\t0\t缺少 version"; exit 1 }
      if (!in_hosts) { print "ERR\t0\t缺少 hosts:"; exit 1 }
      if (n == 0) { print "ERR\t0\thosts 下没有宿主"; exit 1 }
      if (!have_default) { print "ERR\t0\t缺少 default:"; exit 1 }
      if (!(def in seen)) { print "ERR\t0\tdefault 指向不存在的宿主: " def; exit 1 }
      for (i = 1; i <= n; i++) {
        h = order[i]
        if (cap[h, "kind"] == "") { print "ERR\t0\t" h " 缺少 kind"; bad = 1 }
        if (cap[h, "binary"] == "") { print "ERR\t0\t" h " 缺少 binary"; bad = 1 }
        if (cap[h, "system_prompt"] == "") { print "ERR\t0\t" h " 缺少 system_prompt"; bad = 1 }
        if (cap[h, "system_prompt"] !~ /^(native|config|mod|message)$/) { print "ERR\t0\t" h ".system_prompt 非法: " cap[h, "system_prompt"]; bad = 1 }
        if (cap[h, "structured_reply"] != "" && cap[h, "structured_reply"] !~ /^(native|none)$/) { print "ERR\t0\t" h ".structured_reply 非法: " cap[h, "structured_reply"]; bad = 1 }
        if (cap[h, "resume"] != "" && cap[h, "resume"] !~ /^(native|none)$/) { print "ERR\t0\t" h ".resume 非法: " cap[h, "resume"]; bad = 1 }
        if (cap[h, "skills"] != "" && cap[h, "skills"] !~ /^(native|none)$/) { print "ERR\t0\t" h ".skills 非法: " cap[h, "skills"]; bad = 1 }
        if (cap[h, "hook_authority"] != "" && cap[h, "hook_authority"] !~ /^(true|false)$/) { print "ERR\t0\t" h ".hook_authority 非法: " cap[h, "hook_authority"]; bad = 1 }
      }
      if (bad) exit 1
      print "DEFAULT\t" def
      for (i = 1; i <= n; i++) {
        h = order[i]
        print "HOST\t" h "\t" cap[h, "kind"] "\t" cap[h, "binary"] \
          "\t" (cap[h, "integration"] == "" ? "-" : cap[h, "integration"]) \
          "\t" cap[h, "system_prompt"] \
          "\t" (cap[h, "structured_reply"] == "" ? "none" : cap[h, "structured_reply"]) \
          "\t" (cap[h, "resume"] == "" ? "none" : cap[h, "resume"]) \
          "\t" (cap[h, "skills"] == "" ? "none" : cap[h, "skills"]) \
          "\t" (cap[h, "hook_authority"] == "" ? "false" : cap[h, "hook_authority"])
      }
    }
  ' "$f")" || {
    while IFS=$'\t' read -r tag a b; do
      [[ "$tag" == "ERR" ]] || continue
      printf '%s:%s: %s\n' "$f" "$a" "$b" >&2
    done <<< "$out"
    return 1
  }

  HOST_ORDER=(); HOST_DEFAULT=""; HOST_CAP=()
  local hname
  while IFS=$'\t' read -r tag hname a b c d e g h i; do
    case "$tag" in
      DEFAULT) HOST_DEFAULT="$hname" ;;
      HOST)
        HOST_ORDER+=("$hname")
        HOST_CAP["$hname.kind"]="$a"
        HOST_CAP["$hname.binary"]="$b"
        HOST_CAP["$hname.integration"]="$c"
        HOST_CAP["$hname.system_prompt"]="$d"
        HOST_CAP["$hname.structured_reply"]="$e"
        HOST_CAP["$hname.resume"]="$g"
        HOST_CAP["$hname.skills"]="$h"
        HOST_CAP["$hname.hook_authority"]="$i"
        ;;
    esac
  done <<< "$out"

  [[ -n "$HOST_DEFAULT" ]] || { printf '%s:0: 缺少 default（解析结果为空）\n' "$f" >&2; return 1; }
  return 0
}

# 能力记录流：cap<TAB><键><TAB><值>（未知宿主 ⇒ stderr + 1）
host_caps() {
  local h="${1-}" k
  [[ -n "${HOST_CAP["$h.kind"]+x}" ]] || { printf '未知宿主: %s（.agents/hosts.yaml）\n' "$h" >&2; return 1; }
  for k in kind binary integration system_prompt structured_reply resume skills hook_authority; do
    printf 'cap\t%s\t%s\n' "$k" "${HOST_CAP["$h.$k"]}"
  done
}

# 默认宿主（未加载时回落 pi：只用于不依赖清单的只读路径）
host_default() {
  printf '%s\n' "${HOST_DEFAULT:-pi}"
}

# 生成启动命令（适配器分派）。参数：<role> <card> <model> <repo> <name> <prompt_file> <session_dir> <trust>
host_spawn_cmd() {
  local h="${1-}"; shift
  local fn="_host_${h//-/_}_spawn_cmd"
  declare -F "$fn" >/dev/null 2>&1 \
    || { printf '宿主适配缺失：%s（需要 %s）\n' "$h" "$fn" >&2; return 1; }
  "$fn" "$@"
}

# 系统提示模式：native | config | mod | message
host_system_prompt_mode() {
  local h="${1-}"
  [[ -n "${HOST_CAP["$h.system_prompt"]+x}" ]] || { printf '未知宿主: %s（.agents/hosts.yaml）\n' "$h" >&2; return 1; }
  printf '%s\n' "${HOST_CAP["$h.system_prompt"]}"
}

# 生成系统提示文件（适配器分派）。参数：<card>
host_system_prompt_file() {
  local h="${1-}"; shift
  local fn="_host_${h//-/_}_system_prompt_file"
  declare -F "$fn" >/dev/null 2>&1 \
    || { printf '宿主适配缺失：%s（需要 %s）\n' "$h" "$fn" >&2; return 1; }
  "$fn" "$@"
}

# 会话记录根（适配器分派）。参数：<repo>
host_logs_root() {
  local h="${1-}"; shift
  local fn="_host_${h//-/_}_logs_root"
  declare -F "$fn" >/dev/null 2>&1 \
    || { printf '宿主适配缺失：%s（需要 %s）\n' "$h" "$fn" >&2; return 1; }
  "$fn" "$@"
}

# 安装/版本探测（适配器分派）：输出 ok<TAB><版本> 或 missing<TAB><原因>
host_probe() {
  local h="${1-}"; shift
  local fn="_host_${h//-/_}_probe"
  declare -F "$fn" >/dev/null 2>&1 \
    || { printf '宿主适配缺失：%s（需要 %s）\n' "$h" "$fn" >&2; return 1; }
  "$fn" "$@"
}
