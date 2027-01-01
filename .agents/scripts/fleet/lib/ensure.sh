# =============================================================================
# fleet/lib/ensure.sh — ensure 子命令（放置/就绪面）
#
# T567-A（ADR 2026-11-24 §D3）：从 nao-fleet.sh 纯搬迁而来 —— 不重命名函数、不改行为。
# 顶层函数清单见 fleet/functions.txt（174 守恒 · tests/t4/cases/06 三向断言）。
# 依赖：core/term/manifest/session
# 三态计数（成功/跳过/失败）与 SPAWN_RC_* 结果契约的消费方；卡/槽位/放置键解析在 manifest。
# =============================================================================

# 白名单命中返回 0，否则返回 1；未设白名单=放行
check_model() {
  local m="$1" entry
  local entries=()
  [[ -z "$MODEL_WHITELIST" ]] && return 0
  IFS=',' read -ra entries <<< "$MODEL_WHITELIST"
  for entry in "${entries[@]}"; do
    entry="${entry#"${entry%%[![:space:]]*}"}"
    entry="${entry%"${entry##*[![:space:]]}"}"
    [[ -z "$entry" ]] && continue
    # shellcheck disable=SC2053
    [[ "$m" == $entry ]] && return 0
  done
  return 1
}

# ---------------------------------------------------------------------------

# 组装系统提示文件：角色卡 + 环境锚点（本机绝对路径）+ 可选任务上下文包（T650）+ 可选 Taste（T734）
# Taste 节单次出现在系统提示末尾（== tasks brief 同源节；无 taste / 无生效条目 ⇒ 零新增输出）。
build_system_prompt() { # <card> [<task>] [<role>]
  local card="$1" task="${2:-}" role="${3:-}" f brief="" taste=""
  f="$(mktemp "/tmp/nao-fleet-$(basename "$card" .md)-XXXXXX.md")"
  if [[ -n "$task" && "${TASKS_LAYOUT:-legacy}" == "nao-fleet" ]]; then
    brief="$(tasks_brief_render "$task")" || die "任务上下文包生成失败: $task（先修任务索引/任务文档，见上）"
  fi
  taste="$(tasks_taste_section "$role")"
  {
    cat "$card"
    printf '\n## 环境锚点\n- NAO_FLEET=%s（nao 机制**包根**；`NAO_SKILLS` 为兼容别名，二者都给时 NAO_FLEET 优先。@.agents/... 引用一律以 `$NAO_FLEET/.agents/` 为根解析。注意：项目内 `.agents/` 只有 shim，不存机制副本）\n' "$SKILLS_DIR"
    if [[ -n "$brief" ]]; then
      printf '\n## 任务上下文包\n%s\n' "$brief"
    fi
    if [[ -n "$taste" ]]; then
      printf '\n## Taste（长期偏好；候选不生效）\n%s\n' "$taste"
    fi
  } > "$f"
  echo "$f"
}

# T595-A/Issue #273：一次 spawn + **只对 name_taken 让号重试**。
#   为什么放在这里：`hc` 名字 per-core 全局唯一 ⇒ 并发 ensure / 他仓占名时首次必撞；
#   撞了要换**下一个槽位**再试（不是同一名字硬重试）。其它错误不重试（fail loud，语义不变）。
#   上限 = 槽位段耗尽（99）；每次都重算名字（`pm` → `pm2` → `pm3` …）。
_spawn_try() { # <disp> <repo> <model> <card_override> <role_id> <card_name> <force> <label> <task> <trust> <repo_key>
  local disp="$1" repo="$2" model="$3" card_o="$4" role_id="$5" card_n="$6" force="$7" label="$8" task="$9" trust="${10:-false}" repo_key="${11:-}"
  local rc=0 guard=0 pn pk pr pt ps next
  while :; do
    _TERM_SPAWN_NAME_TAKEN=0
    spawn_one "$disp" "$repo" "$model" "$card_o" "$role_id" "$card_n" "$force" "$label" "" "$task" "$trust" "$repo_key"; rc=$?
    # 判据用**信号**而不是 rc：`spawn_one` 按三态计数后自身返回 0（rc 是它的内部账），
    #   所以「是否 name_taken」只能看 `_term_app_spawn` 置的标志。
    [[ "${_TERM_SPAWN_NAME_TAKEN:-0}" == 1 && "$(term_label)" == "app" ]] || return "$rc"
    guard=$((guard + 1)); (( guard > 98 )) && return "$rc"
    pn="$(fleet_name_parse "$disp")"
    [[ "$pn" == "OK "* ]] || return "$rc"
    IFS=',' read -r pk pr pt ps <<< "${pn#OK }"
    next=$(( ${ps:-1} + 1 )); (( next > 99 )) && return "$rc"
    disp="$(fleet_name_build "$pk" "$pr" "$next")"
    log "让号重试：名字被占 ⇒ 改用 $disp（name_taken，第 $guard 次）"
  done
}

spawn_one() {
  local name="$1" repo="$2" model="$3" card_override="${4:-}" role_id="${5:-}" card_name="${6:-}" force="${7:-false}" label="${8:-}" group="${9:-}" task="${10:-}" trust="${11:-false}" repo_key="${12:-}" card prompt_file inner session_dir
  # T537：卡路径可由调用方显式给出（下游仓卡）；未给出时仍走清单（PROMPTS_DIR/<card>）逐字不变
  # #75：**两条取卡通道分两个参数，禁混用** ——
  #   ④ card_override = `--card` 的**完整路径**（下游卡，已由 resolve_card 限定在 <repo>/.agents/prompts/ 内）
  #   ⑥ card_name     = 清单**相对名**（roles.yaml 的 card 文件名，由 cmd_ensure **按目标**下发）
  #   旧写法在无 override 时回落全局 `$PROMPT`（resolve 阶段每个目标覆写一次 ⇒ 最后一个胜出），
  #   于是多目标 `ensure arch rd-fe` 的**每个** pane 都拿到最后一个目标的卡（身份级错误）。
  if [[ -n "$card_override" ]]; then card="$card_override"; else card="$(overlay_resolve prompts "${card_name:-}")"; fi
  [[ -f "$card" ]] || die "角色卡不存在: $card"
  [[ -d "$repo" ]] || die "工作区不存在: $repo"

  # T573/Issue #206：派生会话的 Pi session 记录落**舰队自有目录**（一仓一子目录），不进 ~/.pi/agent/sessions，
  #   否则每条 ensure 都往用户的 /resume 主列表里添一条。Pi 显式 `--session-dir` 直接用它（不再按 cwd 分子目录），
  #   故子目录由本侧按 Pi 默认布局同款编码建好并传入。不可建 ⇒ **fail loud**（绝不静默去掉这个参数落回主目录）。
  session_dir="$(fleet_sessions_dir "$repo")"
  fleet_sessions_prepare "$session_dir" \
    || die "会话记录目录不可建: $session_dir（拒绝静默落回 ~/.pi/agent/sessions）—— 该怎么办：核对 ${FLEET_STATE_ROOT} 的权限/磁盘，或设 NAO_FLEET_META_DIR 指向可写目录后重试"

  # 前提已由入口 term_require 硬校验（HERDR_ENV / HERDR_SESSION / protocol 22）；
  #   此处只走唯一路径（BR1/BR3）。
  prompt_file="$(host_system_prompt_file "$(host_default)" "$card" "$task" "$role_id")" \
    || die "宿主 $(host_default) 无法生成系统提示（模式=$(host_system_prompt_mode "$(host_default)" 2>/dev/null || echo '?')）"
  [[ -n "$prompt_file" ]] \
    || die "宿主 $(host_default) 的 system_prompt 模式不支持注入（见 .agents/hosts.yaml）"
  inner="$(host_spawn_cmd "$(host_default)" "$role_id" "$card" "$model" "$repo" "$name" "$prompt_file" "$session_dir" "$trust" "${ENSURE_RESUME_FILE:-}" "${ROLE_TOOLS[$role_id]:-}")" \
    || die "宿主 $(host_default) 无法生成启动命令（见 .agents/hosts.yaml 与 host-<kind>.sh）"
  # T548/Issue #140：自检**不再**拼进 argv（那会把「要 pi 干活」放在「等 pi 空闲」的就绪门之前 ⇒
  #   就绪门恒超时，rc=1 假失败）。改为 spawn 成功后由 term_deliver 投递（见下方 SPAWN_RC_OK 分支）；
  #   开关关/非 pm ⇒ 整段不执行 ⇒ 命令行与本缺陷前逐字等价（AC3）。
  # T536/BR2：后台清理必须**完全脱离调用方 fd**。原写法 `( sleep 60; … ) &` 让子 shell 继承调用方
  #   stdout/stderr ⇒ 输出被 `| cat` / CI 捕获时调用方要等 EOF 到 60s 才返回（实测 60.3s vs 0.3s）。
  #   `disown` 只脱离作业表，不关继承而来的 fd。⇒ ① 三路重定向到 /dev/null；② 改用独立 argv 的
  #   `bash -c`（清理进程不再顶着本脚本 argv，`pgrep -f nao-fleet.sh` 无残留命中）。
  #   不用 setsid：macOS 无该 bin，`… || true` 会静默跳过清理（BR1 缩水）。清理窗口 60s 不缩短。
  bash -c 'sleep 60; rm -f -- "$1"' _ "$prompt_file" >/dev/null 2>&1 </dev/null & disown 2>/dev/null || true

  # 拉起：门面 term_spawn 以**显式三态**回报（T539/BR2 · B2 herdr 实现）；
  #   每目标恰一行结果行：成功 → 唯一一条 `[herdr] 已拉起 …` · 跳过/失败 → 不打印成功行。
  #   `|| rc=$?` 是 set -e 下的必需写法（|| 列表豁免 errexit）；函数返回值即结果契约。
  local rc=0
  _TERM_SPAWN_PANE=""
  term_spawn "$name" "$inner" "$repo" "$force" "$label" "$group" "$task" "${repo_key:-}" || rc=$?
  case "$rc" in
    "$SPAWN_RC_OK")   SPAWN_OK=$((SPAWN_OK + 1))
                      # T573：记录↔角色/任务绑定（供保留分级用；失败只 warn，不阻断启动）
                      fleet_sessions_note_spawn "$name" "${role_id:-}" "${task:-}" "$repo" || true
                      log "[$(term_label)] 已拉起 $name @ $repo${model:+（model=$model）}${_TERM_SPAWN_PANE:+（pane=$_TERM_SPAWN_PANE）}"
                      # T548/AC2/AC4：投递点**唯一**（新 pane / 幽灵复用 / --force 重开均经此处恰 1 次）；
                      #   投递失败 ⇒ **rc 仍 0、不计 SPAWN_FAIL**（会话确实可用；计 FAIL 正是本缺陷的假红灯源）
                      #   ！失败必须**默认可见**（一条 warn + error code），`-v` 再补诊断指路。
                      if [[ "$role_id" == "pm" ]] && update_check_enabled; then
                        local derr=""
                        if ! derr="$(term_deliver "$_TERM_SPAWN_PANE" "$NAO_UPDATE_MSG")"; then
                          warn "版本自检投递失败（$name ⇒ pane=${_TERM_SPAWN_PANE:-?}；${derr:-未知错误}）—— 会话仍可用，本次**不计失败**（自检只读非阻塞）"
                          if [[ "$VERBOSE" == "true" ]]; then
                            warn "  · 诊断：herdr --session ${HERDR_SESSION:-<session>} agent explain ${_TERM_SPAWN_PANE:-<pane>}"
                            warn "  · 常见原因：启动浮层（What's New / 信任提示）吃按键 / agent 处于 blocked（agent_blocked）"
                          fi
                        fi
                      fi ;;
    "$SPAWN_RC_SKIP") SPAWN_SKIP=$((SPAWN_SKIP + 1)) ;;
    *)                SPAWN_FAIL=$((SPAWN_FAIL + 1)) ;;   # 3 = fail；未知值按失败处理（宁可少报成功）
  esac
}

# 仓身份（T554 worktree 同键）：git 仓 = git-common-dir 的物理路径（worktree/主仓同值）；
#   非 git 仓 = 物理路径。用于「同仓 worktree 复用同一 workspace」，同时不把**同名不同仓**误并。
_repo_identity() {  # <path> → 物理身份串
  local p="${1-}" common="" phys
  [[ -n "$p" ]] || return 0
  phys="$(_fleet_phys "$p")"
  if command -v git >/dev/null 2>&1; then
    common="$(git -C "$p" rev-parse --git-common-dir 2>/dev/null || true)"
  fi
  if [[ -n "$common" ]]; then
    case "$common" in /*) ;; *) common="$phys/${common#./}" ;; esac
    _fleet_phys "$common"
  else
    printf '%s\n' "$phys"
  fi
}

# 本命令的放置行（业务侧缓存；5 列 = space_ref/label/name/handle/cwd）
declare -a ENSURE_PLACE_ROWS=()
_ensure_place_load() { mapfile -t ENSURE_PLACE_ROWS < <(term_place_rows 2>/dev/null || true); }

# 快照内某 space 的 pane cwd 是否**全在**目标仓内（含空 space ⇒ true）
_ensure_ws_panes_in_repo() {  # <space_ref> <repo_phys> → 0 全部在仓内 / 1 有 pane 在仓外
  local wsid="${1-}" repo="${2-}" line _sr _lbl _nm _h c ident
  ident="$(_repo_identity "$repo")"
  for line in "${ENSURE_PLACE_ROWS[@]:-}"; do
    [[ -n "$line" ]] || continue
    IFS=$'\t' read -r _sr _lbl _nm _h c <<< "$line"
    [[ "$_sr" == "$wsid" ]] || continue
    [[ "$c" == "-" || -z "$c" ]] && continue
    # 同仓 worktree（git common-dir 相同）⇒ 复用；否则必须物理落在目标仓内
    if [[ -n "$ident" && "$(_repo_identity "$c")" == "$ident" ]]; then continue; fi
    repo_contains_path "$repo" "$(_fleet_phys "$c")" || return 1
  done
  return 0
}

# 解析放置 label（仓基键 + 冲突号）：同名 ws 的 pane cwd 全在目标仓内 ⇒ 复用；
#   否则 `<key>2`…`<key>9`；全占 ⇒ 返回 1（调用方 die）。第二个同基键仓在**本批**也走号段。
_ensure_place_label() {  # <base> <repo_phys> → stdout label
  local base="${1-}" repo="${2-}" cand="" n=2 wsid i
  cand="$base"
  [[ -n "$base" ]] || return 1
  while :; do
    # 本批已预留：同 label 不同仓 ⇒ 必须让号（同仓重复目标复用同 label）
    local taken=0 same=0
    for i in "${!_T_RSV_WS[@]}"; do
      [[ "${_T_RSV_WS[$i]}" == *"|$cand" ]] || continue
      # 同 repo 复用同 label（同批多角色落同一仓）；不同 repo 同基键 ⇒ 让号
      if [[ "${_T_RSV_WS[$i]}" == "${repo}|${cand}" ]]; then same=1; break; fi
      taken=1
    done
    (( same )) && { printf '%s\n' "$cand"; return 0; }
    if (( ! taken )); then
      wsid="$(term_place_ws_for_label "$cand")" || return 1
      if [[ -n "$wsid" ]]; then
        if _ensure_ws_panes_in_repo "$wsid" "$repo"; then printf '%s\n' "$cand"; return 0; fi
      else
        printf '%s\n' "$cand"; return 0
      fi
    fi
    (( n > 9 )) && return 1
    cand="${base:0:15}$n"; n=$((n + 1))
  done
}

# 名字是否已占目标槽位（v2 parse 同 role/num；含本批预留）
_ensure_slot_taken() {  # <wsid> <role> <num>
  local wsid="${1-}" role="${2-}" num="${3-}" name out k r t s line
  local want="$role/$num"; want="${want%/}"
  # 本批预留
  local i
  for i in "${!_T_RSV_NAME[@]}"; do
    [[ -z "${_T_RSV_WS[$i]:-}" || "${_T_RSV_WS[$i]}" == "$wsid" ]] || continue
    [[ "${_T_RSV_ROLE[$i]}" == "$role" && "${_T_RSV_NUM[$i]}" == "$num" ]] && return 0
  done
  for line in "${ENSURE_PLACE_ROWS[@]:-}"; do
    [[ -n "$line" ]] || continue
    IFS=$'\t' read -r _sr _lbl name _h _c <<< "$line"
    [[ -n "$name" ]] || continue
    [[ "$_sr" == "$wsid" ]] || continue
    out="$(fleet_name_parse "$name")"
    [[ "$out" == "OK "* ]] || continue
    IFS=',' read -r k r t s <<< "${out#OK }"
    [[ "$r" == "$role" && "$s" == "$num" ]] && return 0
  done
  return 1
}

# 任务复用（v3）：目标 ws 内已有同 (role, task) 的会话 ⇒ 打印该名字（task 只认元数据；
#   槽位号不承载语义）。v2/legacy 名字仍按解析出的 task 兼容复用（只读面）。
_ensure_task_name_in_ws() {  # <wsid> <role> <task>
  local wsid="${1-}" role="${2-}" task="${3-}" name out k r t s line
  for line in "${ENSURE_PLACE_ROWS[@]:-}"; do
    [[ -n "$line" ]] || continue
    IFS=$'\t' read -r _sr _lbl name _h _c <<< "$line"
    [[ -n "$name" ]] || continue
    [[ "$_sr" == "$wsid" ]] || continue
    out="$(fleet_name_parse "$name")"
    [[ "$out" == "OK "* ]] || continue
    IFS=',' read -r k r t s <<< "${out#OK }"
    [[ "$r" == "$role" ]] || continue
    [[ "$(fleet_effective_task "$name")" == "$task" ]] || continue
    printf '%s\n' "$name"; return 0
  done
  return 0
}

# 选槽位：派生优先复用已有次槽位（≥2），否则取最小空闲槽位；常驻取最小空闲。全占 ⇒ fail（rc=1）。
# T601（Issue #292 · PM 裁决方向②）：dedupe 先于槽位分配 —— **身份判定**先于**资源分配**。
#   `ensure` 的契约是「确保该角色会话存在」：本仓同角色那个 live 终端**就是我**，不是占用者；
#   不同仓仍走全局占用（T595-A 目的不变 ⇒ pm2）。只认 live/online（verdict 非 online 一律不命中）：
#   finished/陈旧残留不在此列，仍由 spawn 前的清理路径处理（cases/44 ⑧ 不受影响）。
#   仓归属：nao.repo label 优先，缺则按 facts cwd 推导（与 status 的 label→cwd 顺序一致）。
_ensure_dedupe_name() {  # <base_label> <role> <repo> → 既有会话名（rc=1 = 未命中）
  local key="${1-}" role="${2-}" repo="${3-}" peer prepo pcwd out k r t s _cderived
  [[ -n "$key" && -n "$role" ]] || return 1
  while IFS=$'\t' read -r peer prepo pcwd; do
    [[ -n "$peer" ]] || continue
    _cderived=0
    if [[ -z "$prepo" || "$prepo" == "-" ]]; then
      # legacy（无 nao.repo）：按 facts cwd 推导仓基键（缺 cwd ⇒ 不命中，宁可重算槽位也不猜）
      [[ -n "$pcwd" && "$pcwd" != "-" ]] || continue
      prepo="$(place_key_label "$pcwd")"; _cderived=1
    fi
    [[ "$prepo" == "$key" ]] || continue
    out="$(fleet_name_parse "$peer")"
    [[ "$out" == "OK "* ]] || continue
    IFS=',' read -r k r t s <<< "${out#OK }"
    [[ "$r" == "$role" ]] || continue
    # T601 补（PM 第五处判据 · 升级窗口保护）：**label↔cwd 一致性**，与 status 同一套裁决、不另写 ——
    #   label 指本仓时：cwd 可读且在目标仓内 ⇒ 一致；可读但**不在** ⇒ 冲突 ⇒ **不 dedupe**（v0.37.3 批量
    #   错标形态：nao.repo=A 但 cwd=B —— 对着它说「已在运行」等于把错标永久固化）；
    #   cwd 不可读 ⇒ 采信 label（B 步已定的唯一例外）；缺 label ⇒ 上面已走 cwd 推导。
    if (( ! _cderived )) && [[ -n "$pcwd" && "$pcwd" != "-" ]]; then
      if ! repo_contains_path "$(nao_phys_path "$repo")" "$(nao_phys_path "$pcwd")"; then
        warn "$peer 的 nao.repo=$prepo 与 cwd=$pcwd 冲突（疑似错标）⇒ 不当作本仓既有会话，另起新会话；清理可 close $peer 后重试"
        continue
      fi
    fi
    [[ "$(term_liveness "$peer" "$repo" 2>/dev/null | cut -f1)" == "online" ]] || continue
    printf '%s\n' "$peer"
    return 0
  done < <(_term_facts 2>/dev/null | awk -F'\t' 'NF>=14 && $1 != "" { printf "%s\t%s\t%s\n", $1, ($14 == "" ? "-" : $14), $4 }')
  return 1
}

_ensure_pick_num() {  # <wsid> <role> <task> <kind> → stdout num（空 = 槽位 1）
  local wsid="${1-}" role="${2-}" task="${3-}" kind="${4-}" n found="" name line out k r t s
  # 收集已占槽位
  local -a occ=()
  for line in "${ENSURE_PLACE_ROWS[@]:-}"; do
    [[ -n "$line" ]] || continue
    IFS=$'\t' read -r _sr _lbl name _h _c <<< "$line"
    [[ -n "$name" ]] || continue
    [[ "$_sr" == "$wsid" ]] || continue
    out="$(fleet_name_parse "$name")"
    [[ "$out" == "OK "* ]] || continue
    IFS=',' read -r k r t s <<< "${out#OK }"
    [[ "$r" == "$role" ]] && occ+=("${s:-1}")
  done
  local i
  for i in "${!_T_RSV_NAME[@]}"; do
    [[ -z "${_T_RSV_WS[$i]:-}" || "${_T_RSV_WS[$i]}" == "$wsid" ]] || continue
    [[ "${_T_RSV_ROLE[$i]}" == "$role" ]] && occ+=("${_T_RSV_NUM[$i]:-1}")
  done
  # T595-A/Issue #273：**名字唯一性按后端定** —— app 的 hc 名字是 per-core 全局唯一（跨 space / 跨仓），
  #   只看本 ws 必然撞 `name_taken`；herdr 的 pane label 只在 workspace 内唯一（同名合法）⇒ 不并全局。
  while IFS= read -r name; do
    [[ -n "$name" ]] || continue
    out="$(fleet_name_parse "$name")"
    [[ "$out" == "OK "* ]] || continue
    IFS=',' read -r k r t s <<< "${out#OK }"
    [[ "$r" == "$role" ]] && occ+=("${s:-1}")
  done < <(term_live_peer_names)
  # v3：task 不进名字 ⇒ 槽位号只用于区分同 role 多会话，**不得**复用已占槽位
  #   （v2 的「派生复用已有次槽位」会让两个不同 task 撞同一个 `role2` 名）。
  for n in "" {2..99}; do    # T654：槽位段 2..99
    local hit=0
    for i in "${occ[@]:-}"; do [[ "$i" == "${n:-1}" ]] && { hit=1; break; }; done
    (( hit )) && continue
    printf '%s\n' "$n"; return 0
  done
  return 1
}

ensure_resume_session_file() { # <role> <task> [repo] → 最新会话 jsonl；无记录 rc=1
  local role="${1-}" task="${2-}" repo="${3:-$PWD}" id files=() f
  [[ -n "$role" && -n "$task" ]] || { printf 'ensure --resume 需要 role 与 task\n' >&2; return 2; }
  id="$(_fleet_role_id "$role")"
  mapfile -t files < <(_fleet_session_files "$id" "$task" "$repo" 2>/dev/null || true)
  if (( ${#files[@]} == 0 )); then
    printf 'ensure --resume：无会话记录可恢复（role=%s task=%s repo=%s；先确认曾用 ensure --task 启动且记录未被清理）\n' "$id" "$task" "$repo" >&2
    return 1
  fi
  f="$(ls -1t -- "${files[@]}" 2>/dev/null | head -1)"
  [[ -n "$f" ]] || { printf 'ensure --resume：会话记录不可读（role=%s task=%s）\n' "$id" "$task" >&2; return 1; }
  printf '%s\n' "$f"
}

ENSURE_RESUME_FILE=""
cmd_ensure() {
  local force="$1" model="$2" task="$3" trust_arg="${4:-false}"
  ENSURE_RESUME_FILE=""
  # T586-B：等价环境变量 NAO_TRUST_NEW_REPO=1（给无人值守/一次性夹具用）；与 --trust-project 同时给 ⇒
  #   仍然**只传一次** `--approve`（两者是同一个开关的两种写法，不是两个参数）。默认关闭。
  local trust="$trust_arg"
  case "${NAO_TRUST_NEW_REPO:-}" in 1|true|yes|TRUE|YES) trust=true ;; esac
  local i spec role repo key seen k card_arg card_as disp role_id scope_name=""
  local chk_name chk_p vrd _rmr="" _wt=""
  local _res_ok="" pout_tmp="" _p_kind="" _p_role="" _p_task=""
  local MN="" MANIFEST_ROOT="" MANIFEST_OK=0 rres="" rkind="" base_label="" place="" slot="" wsid="" _t_model=""
  local -a cg_done=() t_names=() t_repos=() t_keys=() t_cards=() t_roles=() t_prompts=() t_nums=() t_kinds=() t_labels=() t_disps=()
  # BR8：parse 的角色事实表（常驻 id）。ensure 不读卡集（不为判重引入额外 glob 与 CARD_SET_MAX 告警）
  fleet_roles_init
  host_manifest_load \
    || die "ensure 中止：$SKILLS_DIR/.agents/hosts.yaml 非法（见上；按报错的文件:行号修字段）"
  config_assert_host
  local _fleet_host
  _fleet_host="$(host_default)"
  for _rmr in "${!ROLE_MODEL_CLI[@]}"; do
    [[ " ${ROLE_ORDER[*]} " == *" $_rmr "* ]] \
      || die "--role-model 未知角色: $_rmr（可用: ${ROLE_ORDER[*]}）"
  done
  if [[ "${HOST_CAP["$_fleet_host.hook_authority"]:-true}" != "true" ]] && ! _host_ready_lenient_enabled; then
    die "宿主 $_fleet_host 声明 hook_authority=false（无生命周期钩子权威）：必须显式 NAO_READY_LENIENT=1 才能拉起（就绪降级，可能假在线）"
  fi
  if [[ "${RESUME:-false}" == true ]]; then
    [[ "${HOST_CAP["$_fleet_host.resume"]:-none}" == "native" ]] \
      || die "ensure --resume：宿主 $_fleet_host 不支持 resume（hosts.yaml resume 须为 native）"
  fi
  [[ ${#TARGETS[@]} -gt 0 ]] || die "ensure 需要至少一个角色，如: nao-fleet.sh ensure arch rd-fe rd-infra"
  _T_RSV_WS=(); _T_RSV_NAME=(); _T_RSV_ROLE=(); _T_RSV_NUM=(); _DEP_SCOPE_WARNED=()

  # ==== 相位 0：manifest 单次加载（NONE = 合法事实；无 slug 校验 —— D7 已弃用）====
  MANIFEST_ROOT="$(fleet_manifest_root "$PWD")"
  # .nao-fleet/collaborations.yaml（旧 .agents/fleet.yaml 兼容）是**项目侧文件（目标仓提供），机制包内不存在 —— 不是悬空引用**
  MN="$(fleet_manifest_load "$MANIFEST_ROOT")" \
    || die "ensure 中止：联动仓 manifest 非法（见上；该怎么改：按报错的文件:行号修字段，或删掉该文件回到无 manifest 语义）"
  fleet_manifest_warn_deprecated "$MN"
  if [[ "$MN" == "NONE" ]]; then
    MN=""
  else
    [[ -n "$MN" ]] || die "ensure 中止：manifest 解析返回空输出（实现缺陷，不得当 NONE）"
    MANIFEST_OK=1
  fi

  # ==== 相位 1a：后端前提 + 放置快照（T554 查询上限：≤1 布局/终端列表）====
  #   app：AC3b 窗口不在跑 ⇒ exit 3（**先于**任何终端创建，不玩「起了再回滚」）
  term_spawn_preflight
  if ! term_place_begin; then
    if [[ "$(term_label)" == "app" ]]; then
      die "ensure 中止：app 放置快照不可用（hc ls / doc.get 失败；核对 desktop app 窗口后重试）"
    fi
    die "ensure 中止：herdr 放置快照不可用（workspace list / pane list 失败；核对 server 后重试）"
  fi

  _ensure_place_load
  fleet_task_map_init
  # ==== 相位 1b：全量解析 + 校验（BR11 两相执行；失败必在建 pane 之前）====
  for i in "${!TARGETS[@]}"; do
    spec="${TARGETS[$i]}"; card_arg="${TARGET_CARD[$i]:-}"; card_as="${TARGET_AS[$i]:-}"
    role=""; repo=""; rkind=""; explicit_repo=0
    if [[ "$spec" == *"@"* ]]; then
      role="${spec%%@*}"; repo="${spec#*@}"; explicit_repo=1
    else
      role="$spec"
    fi
    if [[ -n "$card_arg" ]]; then
      # 下游卡目标：目标 positional 即卡路径（BR11 目标级绑定）
      resolve_card "$role" "$repo"
      # T554：ensure 不读卡集（避免额外 glob）⇒ 本目标的卡 role 当场登记（只影响本命令的 parse 自证）
      [[ -n "${FLEET_ROLE_KIND[$CARD_ROLE]:-}" ]] || FLEET_ROLE_KIND["$CARD_ROLE"]="card"
      if [[ -n "$card_as" ]]; then
        # P10 v2：`--as` 只给常驻形（<role>[<N>]）或旧形自定义后缀；带 `()` 即拒（指路 --task）。
        case "$card_as" in
          *'('*|*')'*) die "--as 不可用：$card_as 含括号（派生 task 用 --task <编号>；--as 只给常驻名或旧形自定义后缀）" ;;
        esac
        local why
        if ! why="$(card_name_problem "$card_as")"; then
          die "--as 不可用：$card_as —— $why（该怎么办：用卡 role、<卡 role><N>（N=2..99）或 <卡 role>-<后缀>）"
        fi
        # D9（v2）：--as 必须 = 卡 role、以 `<卡 role>-` 为前缀（旧形），或 = `<卡 role><N>`
        if [[ "$card_as" != "$CARD_ROLE" && "$card_as" != "$CARD_ROLE"-* && ! "$card_as" =~ ^"$CARD_ROLE"([2-9]|[1-9][0-9])$ ]]; then
          die "--as 不可用：$card_as 不以卡 role（$CARD_ROLE）为前缀 —— 改名不得脱离卡 role 前缀（fleet 按前缀识别身份），用 <role>-<suffix> 或 <role><N>"
        fi
        disp="$card_as"
      else
        disp="$CARD_ROLE"
      fi
      repo="$CARD_REPO"
      _dep_warn_scope_file "$repo"
      base_label="$(place_key_label "$repo")"
      [[ -n "$base_label" ]] || die "ensure 中止：放置键计算失败（repo=$repo；实现缺陷，不得回落空值）"
      place="$(_ensure_place_label "$base_label" "$repo")" \
        || die "ensure 中止：workspace label 号段已满（base=$base_label，2..9 全占；该怎么办：先清理空 workspace 或 close 无用会话）"
      # 槽位：--as 已显式给名字 ⇒ 不参与自动槽位；否则按卡 role 取空闲槽位
      slot=""
      if [[ -z "$card_as" ]]; then
        wsid="$(term_place_ws_for_label "$place")"
        # 卡会话同 role+task 已在 ⇒ same（复用名字；相位 2 判重跳过）；否则取空闲槽位
        if [[ -n "$task" ]]; then
          disp="$(_ensure_task_name_in_ws "$wsid" "$CARD_ROLE" "$task")"
        else
          disp=""
        fi
        if [[ -n "$disp" ]]; then
          slot=""; pout_tmp="$(fleet_name_parse "$disp")"
          case "$pout_tmp" in "OK "*) IFS=',' read -r _p_kind _p_role _p_task slot <<< "${pout_tmp#OK }" ;; esac
        else
          # T601：dedupe 先于槽位（与普通角色分支同一判据/同一 helper；--force 旁路）
          _dd=""
          if [[ "$force" != "true" ]]; then
            _dd="$(_ensure_dedupe_name "$base_label" "$CARD_ROLE" "$repo" || true)"
          fi
          if [[ -n "$_dd" ]]; then
            slot=""; pout_tmp="$(fleet_name_parse "$_dd")"
            case "$pout_tmp" in "OK "*) IFS=',' read -r _p_kind _p_role _p_task slot <<< "${pout_tmp#OK }" ;; esac
            disp="$_dd"
          else
            slot="$(_ensure_pick_num "$wsid" "$CARD_ROLE" "$task" "card")" \
              || die "ensure 中止：角色槽位已满（$CARD_ROLE 的 2..99 全占；该怎么办：先 close 无用会话再重试）"
            disp="$(fleet_name_build card "$CARD_ROLE" "$slot")"
          fi
        fi
      fi
      t_names+=("$CARD_ROLE"); t_repos+=("$CARD_REPO"); t_keys+=("$base_label"); t_cards+=("$CARD_PATH"); t_roles+=("${CARD_ROLE:-}")
      t_nums+=("$slot"); t_kinds+=("card"); t_labels+=("$place"); t_disps+=("$disp")
      t_prompts+=("")
      if $VERBOSE; then log "name=$disp · placement=$place @ $CARD_REPO（来源：仓基键）"; fi
    else
      [[ -z "$card_as" ]] || die "--as 只能用于同一目标的 --card 之后（如 ensure --card <卡> --as <会话名>）"
      # T554：目标名可显式带槽位（`ensure rd-be2`）—— 相位 1 尊重该槽位（否则测试/用户无法定点）
      local forced_num="" _sp="" _spk="" _spr="" _spt=""
      _sp="$(fleet_name_parse "$role")"
      case "$_sp" in
        "OK resident,"*) IFS=',' read -r _spk _spr _spt forced_num <<< "${_sp#OK }"; role="$_spr" ;;
      esac
      resolve_role "$role"
      config_role_enabled "$NAME" \
        || die "角色 $NAME 未在 .nao-fleet/config.yaml 的 roles.enabled 中启用"
      scope_name=""
      if (( MANIFEST_OK )); then
        if [[ -n "$repo" ]]; then
          if ! rres="$(fleet_repo_resolve "$repo" <<< "$MN")"; then
            die "ensure 中止：目标段 @$repo 不可判定（见上一条列出的可用 code；也可用 @main 指主仓 / @<仓路径>）"
          fi
          IFS=$'\t' read -r _res_ok rkind repo <<< "$rres"
        else
          repo="$MANIFEST_ROOT"; rkind="main"
        fi
      else
        if [[ -n "$repo" ]]; then
          if [[ "$repo" == "main" ]]; then
            die "ensure 中止：@main 需要 manifest（本仓无 .nao-fleet/collaborations.yaml）；改用 @<仓路径> 或直接 cd 到目标仓"
          fi
          [[ -d "$repo" ]] || die "ensure 中止：@$repo 未命中（无 manifest 时 @ 只接受既有仓路径）"
          repo="$(_fleet_phys "$repo")"
          rkind="path"
        else
          repo="${ROLE_WS[$NAME]:-$PWD}"
          repo="$(_fleet_phys "$repo")"
        fi
      fi
      if (( ! explicit_repo )) && [[ -n "$task" ]]; then
        _wt="$(worktree_task_path "$task" 2>/dev/null || true)"
        [[ -n "$_wt" ]] && repo="$_wt"
      fi
      [[ -d "$repo" ]] || die "ensure 中止：目标仓不存在（$repo）"
      _dep_warn_scope_file "$repo"
      base_label="$(place_key_label "$repo")"
      [[ -n "$base_label" ]] || die "ensure 中止：放置键计算失败（repo=$repo；实现缺陷，不得回落空值）"
      place="$(_ensure_place_label "$base_label" "$repo")" \
        || die "ensure 中止：workspace label 号段已满（base=$base_label，2..9 全占；该怎么办：先清理空 workspace 或 close 无用会话）"
      wsid="$(term_place_ws_for_label "$place")"
      if [[ -n "$forced_num" ]]; then
        slot="$forced_num"
        if [[ -n "$task" ]]; then disp="$(fleet_name_build derived "$NAME" "$slot")"
        else disp="$(fleet_name_build resident "$NAME" "$slot")"; fi
      elif [[ -n "$task" ]]; then
        # 同 (role, task) 元数据已在 ⇒ same（复用该名字；相位 2 判重会跳过）
        disp="$(_ensure_task_name_in_ws "$wsid" "$NAME" "$task")"
        if [[ -n "$disp" ]]; then
          slot=""; pout_tmp="$(fleet_name_parse "$disp")"
          IFS=',' read -r _p_kind _p_role _p_task slot <<< "${pout_tmp#OK }"
        else
          slot="$(_ensure_pick_num "$wsid" "$NAME" "$task" "derived")" \
            || die "ensure 中止：角色槽位已满（$NAME 的 2..99 全占；该怎么办：先 close 无用会话再重试）"
          disp="$(fleet_name_build derived "$NAME" "$slot")"
        fi
      else
        # T601：dedupe 先于槽位（同仓 + 同角色 + live/online ⇒ 复用既有会话名；相位 2 判重会命中 same）
        _dd=""
        if [[ "$force" != "true" ]]; then
          _dd="$(_ensure_dedupe_name "$base_label" "$NAME" "$repo" || true)"
        fi
        if [[ -n "$_dd" ]]; then
          slot=""; pout_tmp="$(fleet_name_parse "$_dd")"
          case "$pout_tmp" in "OK "*) IFS=',' read -r _p_kind _p_role _p_task slot <<< "${pout_tmp#OK }" ;; esac
          disp="$_dd"
          if $VERBOSE; then log "name=$disp · dedupe 命中（同仓 + 同角色 + live ⇒ 复用，不重算槽位）"; fi
        else
          slot="$(_ensure_pick_num "$wsid" "$NAME" "" "resident")" \
            || die "ensure 中止：角色槽位已满（$NAME 的 2..99 全占；该怎么办：先 close 无用会话，如 close ${NAME}2）"
          disp="$(fleet_name_build resident "$NAME" "$slot")"
        fi
      fi
      t_names+=("$NAME"); t_repos+=("$repo"); t_keys+=("$base_label"); t_cards+=(""); t_roles+=("$NAME")
      t_nums+=("$slot"); t_kinds+=("resident"); t_labels+=("$place"); t_disps+=("$disp")
      t_prompts+=("$PROMPT")
      if $VERBOSE; then
        log "name=$disp · placement=$place @ $repo（来源：仓基键；kind=$([ -n "$task" ] && printf derived || printf resident)）"
      fi
    fi
    # 本批预留（同批两个 pm ⇒ pm / pm2；同批多角色落同一仓复用一个 label）
    _T_RSV_WS+=("${repo}|${place}"); _T_RSV_NAME+=("$disp")
    _T_RSV_ROLE+=("$role"); _T_RSV_NUM+=("${slot:-1}")
    # 名字复核：builder 造得出 ≠ parse 认得回（建 pane 之前 fail loud ⇒ BR6 零副作用）
    chk_p="$(fleet_name_parse "$disp")"
    # `--as` 的旧形自定义后缀是**只读合法名**（起得来、按 legacy 解析）⇒ 允许 LEGACY OK
    if [[ "$chk_p" != "OK "* && "$chk_p" != "LEGACY OK "* ]]; then
      die "ensure 中止：目标名不可解析 —— 「$disp」（name ≤48 · role 段含槽位 ≤32（卡）· 于 $( [ -n "$task" ] && printf 'task %s' "$task" || printf '常驻形' )）。该怎么办：缩短 task 编号或改用更短的卡 role"
    fi
  done

  if [[ "${RESUME:-false}" == true ]]; then
    ENSURE_RESUME_FILE="$(ensure_resume_session_file "${t_roles[0]:-}" "$task" "${t_repos[0]:-}")" \
      || die "ensure --resume 失败：无可用会话记录（task=${task:-?}；见上）"
  fi

  # ==== 相位 2：拉起（判重 + codegraph + spawn 逐目标）====
  for i in "${!t_names[@]}"; do
    repo="${t_repos[$i]}"
    disp="${t_disps[$i]}"
    # CodeGraph 索引健康（同 repo 只查一次，不阻塞拉起）
    key="$repo"; seen=0
    for k in "${cg_done[@]:-}"; do [[ "$k" == "$key" ]] && seen=1; done
    if (( ! seen )); then codegraph_state "$repo" 1 "$(basename "$repo")"; cg_done+=("$key"); fi
    if [[ "$force" != "true" ]]; then
      vrd="$(running_verdict "$disp" "$repo")"
      if [[ "$vrd" == "same" ]]; then
        # T601 判据2（收敛式幂等）：已在运行 ⇒ tab 条收敛回期望串（app；同名重复 rename 无副作用，
        #   被外部改过也能自愈）。TUI 的 tab 串只在 spawn 时经 tab create --label 写入、无事后改名 API
        #   （design §4 实测），故收敛仅 app。
        if [[ "$(term_label)" == "app" ]]; then
          term_tab_converge "$disp" "$(term_tab_label "$disp" "${t_keys[$i]:-}" 2>/dev/null || true)" || true
          warn "$disp 已在运行（终端 name + status 事实命中），跳过；确需重开请加 --force"
        elif [[ "$NAO_TERMINAL" == "herdr" ]]; then
          warn "$disp 已在运行（pane label + 结构化事实命中），跳过；确需重开请加 --force"
        else
          warn "$disp 已在运行（终端标题/名册命中），跳过；确需重开请加 --force"
        fi
        SPAWN_SKIP=$((SPAWN_SKIP + 1))
        continue
      fi
      # T563/AC2（fail-closed）：`unknown` = 名字命中但**放置归属无法确认**（集成缺 labels）。
      #   此时既不能判「已在运行」也不能判「可拉起」：自动拉起会造出同名第二个终端，后续 close 因同名拒。
      #   ⇒ 拒绝 + **恰一行指路**（不静默：本分支不重定向 stderr；`--force` 是明确的人工确认）。
      if [[ "$vrd" == "unknown" ]]; then
        warn "$disp 无法确认放置归属（集成缺 labels）⇒ 不自动拉起；人工核对该终端后在 herdr desktop app 确认，确需重开请加 --force 重试"
        SPAWN_FAIL=$((SPAWN_FAIL + 1))
        continue
      fi
    fi
    # T595-A（QA 阻断 2）：app 下让号前先判「同名那个终端标签是否完整」——
    #   为什么不能只用 `running_verdict`：它对「workspace 外 + 零 label」的终端返回 `absent`（看不见），
    #   于是让号会静默起 `role2`，用户以为旧终端没在跑（实测：`hc run --name rd-be` 不带任何 label ⇒ 起了 rd-be2）。
    #   规则：完整（space/tab/身份齐）但不属本 ws ⇒ 让号；缺标签 ⇒ **拒**（T563/AC2 fail-closed），不新增终端。
    if [[ "$(term_label)" == "app" && "$disp" != "$NAME" ]]; then
      _ls_state="$(_term_app_label_state "$NAME")"
      if [[ "$_ls_state" == "incomplete" ]]; then
        warn "拒绝让号：无法确认放置归属（$NAME 在场但缺身份标签：space/tab/name 不全）⇒ 不自动起 $disp"
        warn "  该怎么办：先把那个同名终端处理掉（\`hc ls\` 看地址 → \`hc kill <地址>\`）；确需重开请加 --force 重试"
        SPAWN_FAIL=$((SPAWN_FAIL + 1))
        continue
      fi
      vrd="$(running_verdict "$NAME" "$repo")"
      if [[ "$vrd" == "unknown" ]]; then
        warn "无法确认放置归属（$NAME 在场但集成缺 labels）⇒ 不为 $disp 让号拉起；人工核对该终端后在 herdr desktop app 确认，确需重开请加 --force 重试"
        SPAWN_FAIL=$((SPAWN_FAIL + 1))
        continue
      fi
    fi
    _t_model="${ROLE_MODEL_CLI[${t_roles[$i]}]:-${MODEL:-${ROLE_MODEL[${t_roles[$i]}]:-}}}"
    _spawn_try "$disp" "$repo" "$_t_model" "${t_cards[$i]:-}" "${t_roles[$i]:-}" "${t_prompts[$i]:-}" "$force" "${t_labels[$i]}" "$task" "$trust" "${t_keys[$i]:-}"
  done
  term_place_end
  # T573：顺手清理过期会话记录（幂等；失败只 warn、不改 rc；真删了才打一行）
  fleet_sessions_purge --quiet || warn "会话记录清理失败（不影响本次 ensure 结果）"
  # 恰一行摘要，三类计数（成功/跳过/失败）
  if (( SPAWN_OK + SPAWN_SKIP + SPAWN_FAIL > 0 )); then
    log "已拉起 ${SPAWN_OK} 个会话（成功 ${SPAWN_OK} / 跳过 ${SPAWN_SKIP} / 失败 ${SPAWN_FAIL}）；就绪后在线状态用 nao-fleet.sh status 查看"
  fi
  # T563/AC5（行为契约变更，PM 裁定 rc=1）：判据 = **实际拉起成功数 == 0 且确有失败**。
  #   ① 纯跳过（全都在运行）⇒ rc=0：幂等重跑 effect=0 不得报失败；
  #   ② 全败 / 失败且零成功 ⇒ rc=1（调用方/CI 能据此判红），并给一行汇总；
  #   ③ 不复用 rc=2（用法/后端拒绝）与 rc=3（前置不可用）—— 三者语义互斥。
  if (( SPAWN_OK == 0 && SPAWN_FAIL > 0 )); then
    warn "全部 ${#t_names[@]} 个角色均未拉起（成功 0 / 跳过 ${SPAWN_SKIP} / 失败 ${SPAWN_FAIL}）；逐条原因见上"
    return 1
  fi
}

# T634（Issue #375）：`start` = 先 check（失败即停）→ ensure pm → 一行下一步提示。固定只起 pm，不接受角色参数。
#   数据通道（派单①）：check 的 rc 用显式赋值接收（`set +e` 包住子进程，不靠 `set -e` 隐式），
#   失败时**零会话**并原样透传 rc；摘要 + 完整报告直接落 stdout（与 check 同一份输出）。
#   其他角色仍走 `ensure <角色>`；ensure 专属参数（--task/--force/-m/--trust-project）在此显式拒绝，
#   --card/--as 已由解析期的 `_need_ensure` 拒绝。
cmd_start() {
  [[ ${#TARGETS[@]} -eq 0 ]] || die "start 不接受角色参数（固定只起 pm）：去掉 '${TARGETS[*]}'；其他角色用 ensure <角色>（$FLEET_HELP_HINT）"
  [[ -z "${TASK:-}" ]]  || die "start 不接受 --task（固定只起 pm；任务派生请用 ensure --task <编号> pm）"
  [[ -z "${MODEL:-}" ]] || die "start 不接受 -m/--model（固定只起 pm；模型请用 ensure -m <模型> pm）"
  ${FORCE:-false} && die "start 不接受 --force（固定只起 pm；强制重起请用 ensure --force pm）"
  ${TRUST_PROJECT:-false} && die "start 不接受 --trust-project（固定只起 pm；信任开关请用 ensure --trust-project pm）"
  local rep rc tasks_display="$TASKS_STATE"
  if [[ "${TASKS_LAYOUT:-legacy}" == "nao-fleet" ]]; then
    tasks_display="${tasks_display#"$PWD"/}"
    [[ -z "$tasks_display" || "$tasks_display" == /* ]] && tasks_display=".nao-fleet/task-idx.md"
  fi
  rep="$(mktemp)" || die "start 中止：无法创建报告临时文件（TMPDIR 不可写）"
  local -a cargs=(check)
  ${STRICT:-false} && cargs+=(--strict)
  ${VERBOSE:-false} && cargs+=(-v)
  set +e
  bash "$0" "${cargs[@]}" >"$rep" 2>&1
  rc=$?
  set -e
  if (( rc != 0 )); then
    printf 'start: 前置自检未通过（check rc=%d）—— 未启动任何会话；完整报告见下（等同 check -v）\n' "$rc"
    cat "$rep"
    rm -f "$rep"
    exit "$rc"
  fi
  cat "$rep"            # 绿：保留 check 摘要（2–4 行）可见，再起会话
  rm -f "$rep"
  term_require
  load_manifest
  local -a start_roles=()
  mapfile -t start_roles < <(config_start_roles)
  # AC3/T635（Issue #379）：全部 start 角色**真在线** ⇒ 才不重复起。判据 = `term_liveness` 的 verdict
  #   （absent/ghost/dead/mismatch/unknown 都不是在线）。部分在线时交给 ensure 跳过在线项、补齐缺失项。
  local all_live=1 r pm_live pm_verdict
  for r in "${start_roles[@]}"; do
    pm_live="$(term_liveness "$r" "$PWD" 2>/dev/null || true)"
    pm_verdict="${pm_live%%$'\t'*}"
    [[ "$pm_verdict" == "online" ]] || all_live=0
  done
  if (( all_live )); then
    printf '[fleet] start 档案已在线（%s @ %s）⇒ 跳过拉起（幂等）\n' "${start_roles[*]}" "$PWD"
    printf '[fleet] 下一步：读 %s「PM 接续快照」，向用户回读当前阶段 / 未决决策 / 口头约束后开始调度。\n' "$tasks_display"
    return 0
  fi
  TARGETS=("${start_roles[@]}"); TARGET_CARD=(); TARGET_AS=()
  for r in "${start_roles[@]}"; do TARGET_CARD+=(""); TARGET_AS+=(""); done
  cmd_ensure false "" "" false
  printf '[fleet] 下一步：读 %s「PM 接续快照」，向用户回读当前阶段 / 未决决策 / 口头约束后开始调度。\n' "$tasks_display"
}
