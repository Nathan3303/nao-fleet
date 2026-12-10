# =============================================================================
# fleet/lib/host-pi.sh — pi 宿主适配器（T636 · Issue #386）
#
# 只做四件事：启动命令 / 系统提示文件 / 会话记录根 / 安装探测。
# 行为契约：spawn 命令与 T636 之前 `ensure.sh::spawn_one` 内联拼出的字符串**逐字节一致**；
#   是否仍一致由 tests/t4/cases/70-host-contract.sh 的 golden 断言守。
#
# 依赖：core（SKILLS_DIR）· 运行期 `build_system_prompt`（ensure.sh）· `FLEET_SESSIONS_ROOT`（sessions.sh）。
# =============================================================================

# <role> <card> <model> <repo> <name> <prompt_file> <session_dir> <trust>
_host_pi_spawn_cmd() {
  local role="${1-}" card="${2-}" model="${3-}" repo="${4-}" name="${5-}" \
        prompt_file="${6-}" session_dir="${7-}" trust="${8:-false}" inner
  : "$role" "$card"
  inner="cd $(printf %q "$repo") && export CODEGRAPH_TELEMETRY=0 && exec pi --name $(printf %q "$name")"
  # T586-B/Issue #248：--trust-project / NAO_TRUST_NEW_REPO ⇒ 只给本次 pi 加 --approve（不写持久配置）
  [[ "$trust" == true ]] && inner+=" --approve"
  [[ -n "$model" ]] && inner+=" --model $(printf %q "$model")"
  inner+=" --append-system-prompt $(printf %q "$prompt_file")"
  inner+=" --session-dir $(printf %q "$session_dir")"
  printf '%s\n' "$inner"
}

# <card> → 系统提示临时文件路径（由 ensure.sh 的 build_system_prompt 生成并负责清理）
_host_pi_system_prompt_file() {
  build_system_prompt "${1-}"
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
