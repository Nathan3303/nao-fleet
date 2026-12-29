# =============================================================================
# fleet/lib/host-pi.sh — pi 宿主适配器（T636 · Issue #386）
#
# 只做四件事：启动命令 / 系统提示文件 / 会话记录根 / 安装探测。
# 行为契约：spawn 命令与 T636 之前 `ensure.sh::spawn_one` 内联拼出的字符串**逐字节一致**；
#   是否仍一致由 tests/t4/cases/70-host-contract.sh 的 golden 断言守。
#
# 依赖：core（SKILLS_DIR）· 运行期 `build_system_prompt`（ensure.sh）· `FLEET_SESSIONS_ROOT`（sessions.sh）。
# =============================================================================

# <role> <card> <model> <repo> <name> <prompt_file> <session_dir> <trust> [resume_session_file] [tools]
_host_pi_spawn_cmd() {
  local role="${1-}" card="${2-}" model="${3-}" repo="${4-}" name="${5-}" \
        prompt_file="${6-}" session_dir="${7-}" trust="${8:-false}" resume_file="${9-}" tools="${10-}" inner
  : "$role" "$card"
  inner="cd $(printf %q "$repo") && export CODEGRAPH_TELEMETRY=0 && exec pi --name $(printf %q "$name")"
  [[ -n "$resume_file" ]] && inner+=" --session $(printf %q "$resume_file")"
  [[ -n "$tools" ]] && inner+=" --tools $tools"
  # T586-B/Issue #248：--trust-project / NAO_TRUST_NEW_REPO ⇒ 只给本次 pi 加 --approve（不写持久配置）
  [[ "$trust" == true ]] && inner+=" --approve"
  [[ -n "$model" ]] && inner+=" --model $(printf %q "$model")"
  inner+=" --append-system-prompt $(printf %q "$prompt_file")"
  inner+=" --session-dir $(printf %q "$session_dir")"
  printf '%s\n' "$inner"
}

# <card> [<task>] [<role>] → 系统提示临时文件路径（由 ensure.sh 的 build_system_prompt 生成并负责清理）
_host_pi_system_prompt_file() {
  build_system_prompt "${1-}" "${2-}" "${3-}"
}

# <repo> → 会话记录根（一仓一子目录由 sessions.sh 追加）
_host_pi_logs_root() {
  printf '%s\n' "${FLEET_SESSIONS_ROOT:-}"
}

# → ok<TAB><版本> / missing<TAB><原因>
_host_pi_probe() {
  if ! command -v pi >/dev/null 2>&1; then
    printf 'missing\tpi 不在 PATH\n'
    return 0
  fi
  local v
  v="$(pi --version 2>/dev/null | head -1 || true)"
  printf 'ok\t%s\n' "${v:-unknown}"
}

# <capability> → 插件包名（清单：hosts/pi/plugins.tsv；无此能力 ⇒ 空 + 1）
_host_pi_plugin_pkg() {
  local cap="${1-}" tsv="$SKILLS_DIR/.agents/hosts/pi/plugins.tsv" pkg
  [[ -n "$cap" && -f "$tsv" ]] || return 1
  pkg="$(awk -F'\t' -v cap="$cap" '$1 !~ /^#/ && NF >= 5 && $3 == cap { print $2; exit }' "$tsv")"
  [[ -n "$pkg" ]] || return 1
  printf '%s\n' "$pkg"
}

# 插件体检（T643）：只查 web 调研能力，提示行不计 rc。
_host_pi_check_plugins() {
  local piset="$PI_AGENT_DIR/settings.json" pkg
  pkg="$(_host_pi_plugin_pkg web 2>/dev/null || true)"
  [[ -n "$pkg" ]] || { printf '  · pi 插件清单无 web 能力（跳过）\n'; return 0; }
  if [[ -f "$piset" ]]; then
    if grep -qF -- "$pkg" "$piset" 2>/dev/null; then
      printf '  · %s ✓ 已装（PM/arch 业界调研可用）\n' "$pkg"
    else
      printf '  ! %s 未装（业界调研不可用；nao-fleet plugins install web-access）\n' "$pkg"
    fi
  else
    printf '  · 未找到 %s（跳过插件检测）\n' "$piset"
  fi
}
