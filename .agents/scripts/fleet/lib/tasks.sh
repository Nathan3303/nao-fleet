#!/usr/bin/env bash
# =============================================================================
# fleet/lib/tasks.sh — T629 · 台账只读读取器（`tasks status` / `tasks status <号>` / `tasks stale`）
#
# 契约正文：`docs/T629-ledger-redesign/prd.md` §五；台账结构正文：`checklists/deliverable-docs.md` §十一。
#
# 硬约束（逐条可判）：
#   · **只读**：不写任何文件；只 stdout + 退出码。
#   · **不联网**：只读本地 ref（`git for-each-ref refs/remotes/origin/feat/`），**不 fetch / 不 ls-remote**。
#   · **证据层只从 git 读**：rev-parse / rev-list --count / log -1 / status --porcelain / for-each-ref；
#     不读环境变量、不靠全局变量在函数间传证据（一律 `$(...)` 取 stdout）。
#   · **严格解析**：不可解析行 ⇒ 点名 `文件:行` + exit 非 0；stdout **不输出**该行的任何字段（不吐半截看板）。
#   · 台账不存可派生事实：sha / ahead / 最后提交时间一律**现算**，不读表格里的缓存值。
#
# 退出码：0 正常（`stale` = 账实相符）· 1 解析失败 / 账实不符 · 2 用法错
# =============================================================================

# 状态值域（与 check.sh 探针、deliverable-docs §十一 同源语义；值域文本在仓内只此一处 + 文档正文）
TASKS_STATUS_DOMAIN='待开工|进行中|待验收|已合并|已发布|已关闭'
# ---------------------------------------------------------------- 台账解析（严格）
# 输出 TSV 记录（stdout）：
#   B\t<行号>\t<任务号>\t<状态>\t<持有者>\t<卡点>\t<分支>
#   I\t<行号>\t<任务号>
# stderr：`file:line: <原因>`（逐条）；任一错误 ⇒ rc=1（调用方据此**不输出**看板）。
tasks_parse_ledger() { # <file>
  local file="$1" out errs ln msg
  out="$(awk -v fn="$file" -v HDRBRD="$TASKS_HDR_BOARD" '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    function e(n, m) { printf "E\t%d\t%s\n", n, m }
    { sub(/\r$/, "", $0) }
    function bad(s) { return (s == "" || s == "—") }
    BEGIN {
      HDRIDX = "| 任务号 | 归档锚点 | 状态 | 完成日期 |"
      split("待开工 进行中 待验收 已合并 已发布 已关闭", ST, " ")
    }
    { if ($0 ~ /^[ \t]*```/) { fence = !fence; next } }
    fence { next }
    /^##[ \t]/ { mode = ""; next }
    {
      if ($0 !~ /^\|/) { mode = ""; next }
      line = trim($0)
      if (line ~ /^[|: -]+$/) next          # 分隔行
      if (line == HDRIDX) { mode = "idx"; next }
      if (line == HDRBRD) { mode = "brd"; next }
      if (line ~ /^\| 任务号 \| 目标/) {
        e(NR, "旧 6 列卡摘要表头：需按 5 列看板迁移（表头 `" HDRBRD "`；规范 §十一）"); mode = ""; next
      }
      if (line ~ /^\| 任务号 \| 归档锚点/) {
        e(NR, "批次索引表头非逐字（应为 `" HDRIDX "`）"); mode = ""; next
      }
      if (line ~ /^\| 任务号 \|/) {
        e(NR, "未知表头（看板应为 `" HDRBRD "`；批次索引应为 `" HDRIDX "`）"); mode = ""; next
      }
      if (mode == "") next
      row = line; sub(/^\|/, "", row); sub(/\|$/, "", row)
      nc = split(row, C, "|")
      for (k = 1; k <= nc; k++) C[k] = trim(C[k])
      if (mode == "idx") {
        if (nc != 4) { e(NR, "批次索引行列数 " nc " ≠ 4"); next }
        if (C[1] == "") { e(NR, "批次索引行任务号为空"); next }
        ids[++nI] = C[1]; seen[C[1]]++; lastseen[C[1]] = NR
        printf "I\t%d\t%s\n", NR, C[1]
        next
      }
      # 看板行
      if (nc != 5) { e(NR, "看板行列数 " nc " ≠ 5（表头 `" HDRBRD "`）"); next }
      if (C[1] == "") { e(NR, "看板行任务号为空"); next }
      if (C[2] !~ /^(待开工|进行中|待验收|已合并|已发布|已关闭)$/)
        e(NR, "看板行 " C[1] " 状态值域外：" C[2] "（应为 6 值之一）")
      if (bad(C[3])) e(NR, "看板行 " C[1] " 缺持有者（列 3）")
      if (C[4] == "") e(NR, "看板行 " C[1] " 缺卡点（列 4；无卡点写 —）")
      if (C[5] == "") e(NR, "看板行 " C[1] " 缺分支（列 5；无分支写 —）")
      ids[++nI] = C[1]; seen[C[1]]++; lastseen[C[1]] = NR
      printf "B\t%d\t%s\t%s\t%s\t%s\t%s\n", NR, C[1], C[2], C[3], C[4], C[5]
    }
    END {
      for (id in seen) if (seen[id] > 1) e(lastseen[id], "任务号重复：" id "（出现 " seen[id] " 次）")
    }
  ' "$file")"
  errs="$(printf '%s\n' "$out" | awk -F'\t' -v OFS='\t' '$1 == "E" { print $2, $3 }')"
  if [[ -n "$errs" ]]; then
    while IFS=$'\t' read -r ln msg; do
      [[ -n "$ln" ]] || continue
      printf 'tasks: %s:%s: %s\n' "$file" "$ln" "$msg" >&2
    done <<< "$errs"
    return 1
  fi
  printf '%s\n' "$out" | awk -F'\t' -v OFS='\t' '$1 == "B" || $1 == "I"'
}

# 台账记录（T645）：新布局从 task-idx.md 取 T 行，映射成看板 B 记录（卡点固定 —）。
tasks_read_records() { # <file>
  if [[ "${TASKS_LAYOUT:-legacy}" == "nao-fleet" ]]; then
    local out
    out="$(tasks_index_parse "$1")" || return 1
    printf '%s
' "$out" | awk -F'\t' '$1 == "T" { print "B\t"$2"\t"$3"\t"$4"\t"$5"\t—\t"$6 }'
  else
    tasks_parse_ledger "$1"
  fi
}

# ---------------------------------------------------------------- git 证据层（只读本地 ref）
tasks_git_available() { git rev-parse --git-dir >/dev/null 2>&1; }
tasks_origin_configured() { git remote get-url origin >/dev/null 2>&1; }
tasks_origin_ref_count() {
  local n
  n="$(git for-each-ref --format='%(refname)' refs/remotes/origin/ 2>/dev/null | grep -c . || true)"
  printf '%s\n' "${n:-0}"
}
# 基线：origin/main 优先，其次本地 main（都没有 ⇒ 空，ahead 退化为「分支全部提交数」）
tasks_base_ref() {
  if git show-ref --verify --quiet refs/remotes/origin/main; then
    printf 'refs/remotes/origin/main\n'
  elif git show-ref --verify --quiet refs/heads/main; then
    printf 'refs/heads/main\n'
  fi
}
# 证据层总体态（wired 五态之 1–3）：nogit / noorigin / unfetched / ok
tasks_evidence_state() {
  tasks_git_available || { printf 'nogit\n'; return; }
  tasks_origin_configured || { printf 'noorigin\n'; return; }
  (( $(tasks_origin_ref_count) > 0 )) || { printf 'unfetched\n'; return; }
  printf 'ok\n'
}
# 单分支证据（US 分隔，**不用 TAB**）：kind · tip · ahead · unpushed · last
#   kind = remote | local | missing（remote 优先；missing ⇒ 后四列空）
#   ⚠️ 分隔符必须是**非 IFS 空白**字符（US = \x1f）：TAB 属 IFS 空白，空字段（如 remote-only 的
#   unpushed）会被 read 折叠 ⇒ 字段左移、last 被挤进 unpushed（断电新 PM 主场景丢「最后提交」）。
#   与 term 放置快照同口径（#160 教训：非空白分隔符 + 空字段保持位置）。
tasks_ref_evidence() { # <branch> <base-ref>
  local br="$1" base="$2" rr="refs/remotes/origin/$1" lr="refs/heads/$1"
  local has_r=0 has_l=0 tip="" ahead="" unpushed="" last="" kind=""
  git show-ref --verify --quiet "$rr" && has_r=1
  git show-ref --verify --quiet "$lr" && has_l=1
  if (( has_r )); then tip="$rr"; kind="remote"; elif (( has_l )); then tip="$lr"; kind="local"; fi
  if [[ -z "$tip" ]]; then
    printf 'missing\x1f\x1f\x1f\x1f\n'
    return 0
  fi
  if [[ -n "$base" ]]; then
    ahead="$(git rev-list --count "$base..$tip" 2>/dev/null || true)"
  else
    ahead="$(git rev-list --count "$tip" 2>/dev/null || true)"
  fi
  if (( has_r && has_l )); then
    unpushed="$(git rev-list --count "$rr..$lr" 2>/dev/null || true)"
  fi
  last="$(git log -1 --format='%h %ci %s' "$tip" 2>/dev/null || true)"
  printf '%s\x1f%s\x1f%s\x1f%s\x1f%s\n' "$kind" "$tip" "$ahead" "$unpushed" "$last"
}
tasks_current_branch() { git symbolic-ref --short -q HEAD 2>/dev/null || true; }
# 工作区态：只对**当前分支**成立（他分支不 checkout 就不可知 ⇒ na，不猜）
tasks_worktree_state() { # <branch>
  local cur
  cur="$(tasks_current_branch)"
  if [[ -z "$cur" || "$cur" != "$1" ]]; then printf 'na\n'; return; fi
  if [[ -z "$(git status --porcelain 2>/dev/null)" ]]; then printf 'clean\n'; else printf 'dirty\n'; fi
}

_tasks_is_live_status() { [[ "$1" == "进行中" || "$1" == "待验收" ]]; }

# ---------------------------------------------------------------- 输出面
tasks_print_evidence_banner() { # <state>
  case "$1" in
    nogit)     printf '证据层：不可用（非 git 仓）\n' ;;
    noorigin)  printf '证据层：git 可用 · 无 origin（无法计算 ahead / 反向发现）\n' ;;
    unfetched) printf '证据层：git 可用 · origin 已配置但未 fetch（本地无远端 ref；ahead 用本地 ref 计算，可能过期）\n' ;;
    ok)        printf '证据层：git 可用 · 已 fetch（只用本地 ref，不联网）\n' ;;
  esac
}

tasks_print_branch_evidence() { # <status> <branch>
  local status="$1" branch="$2" state base ev kind tip ahead unpushed last ws
  state="$(tasks_evidence_state)"
  if [[ "$branch" == "—" || -z "$branch" ]]; then
    printf '  git：无分支'
    if _tasks_is_live_status "$status"; then
      printf ' ← 账实不符（分支列为 —）⇒ 以 git 为准改台账，并在变更记录写一行原因（PRD §五 仲裁）'
    fi
    printf '\n'
    return 0
  fi
  if [[ "$state" == "nogit" ]]; then
    printf '  git：不可用（非 git 仓）· 分支 %s\n' "$branch"
    return 0
  fi
  base="$(tasks_base_ref)"
  ev="$(tasks_ref_evidence "$branch" "$base")"
  IFS=$'\x1f' read -r kind tip ahead unpushed last <<< "$ev"
  case "$kind" in
    missing)
      printf '  git：分支缺失（本地与 origin 均无 %s）\n' "$branch" ;;
    remote)
      printf '  git：origin/%s · ahead %s' "$branch" "${ahead:-—}"
      if [[ -n "$unpushed" && "$unpushed" != "0" ]]; then
        printf ' · 未 push %s 个提交' "$unpushed"
      else
        printf ' · 已全部 push'
      fi
      printf '\n' ;;
    local)
      printf '  git：%s（仅本地；远端无同名分支，可能未 push / 未 fetch）· ahead %s\n' "$branch" "${ahead:-—}" ;;
  esac
  [[ -n "$last" ]] && printf '  最后：%s\n' "$last"
  [[ "$state" == "unfetched" ]] && printf '  提示：未 fetch，证据取自本地 ref，可能过期（本命令不联网）\n'
  if [[ -n "$ahead" && "$ahead" == "0" ]]; then
    printf '  ! 分支存在但 0 提交（等于未开工；若尚未动手 ⇒ 退回 待开工）\n'
  fi
  if _tasks_is_live_status "$status" && [[ "$kind" == "missing" ]]; then
    printf '  ! 账实不符（分支缺失）：台账 %s 但分支 %s 不存在且无提交 ⇒ 以 git 为准改台账，并在变更记录写一行原因（PRD §五 仲裁）\n' \
      "$status" "$branch"
  fi
  ws="$(tasks_worktree_state "$branch")"
  case "$ws" in
    clean) printf '  工作区：干净\n' ;;
    dirty) printf '  工作区：有未提交改动\n' ;;
    na)    printf '  工作区：—（非当前分支）\n' ;;
  esac
}

tasks_status_rows() { # <recs> <filter:空=全部> → rc（0/1）
  local recs="$1" filter="$2" total=0 matched=0
  local _k _ln id status owner blocker branch
  _k=""; _ln=""; id=""; status=""; owner=""; blocker=""; branch=""
  while IFS=$'\t' read -r _k _ln id status owner blocker branch; do
    [[ "$_k" == "B" ]] || continue
    total=$((total + 1))
    [[ -z "$filter" || "$filter" == "$id" ]] || continue
    matched=1
    printf '\n%s · %s · %s · %s · %s\n' "$id" "$status" "$owner" "$blocker" "$branch"
    tasks_print_branch_evidence "$status" "$branch"
  done <<< "$(printf '%s\n' "$recs" | awk -F'\t' -v OFS='\t' '$1 == "B"')"
  if [[ -n "$filter" && "$matched" == "0" ]]; then
    printf 'tasks: 台账无 %s 行（看板共 %s 个任务）\n' "$filter" "$total" >&2
    return 1
  fi
  return 0
}

tasks_status() { # [<任务号>]
  local ledger="$TASKS_STATE" recs state
  if [[ ! -r "$ledger" ]]; then
    printf '台账：%s（不存在；下游仓可无台账）\n' "$ledger"
    if [[ -n "${1:-}" ]]; then
      printf 'tasks: 台账不存在，无法查询 %s\n' "$1" >&2
      return 1
    fi
    return 0
  fi
  recs="$(tasks_read_records "$ledger")" || return 1
  state="$(tasks_evidence_state)"
  printf '台账：%s\n' "$ledger"
  tasks_print_evidence_banner "$state"
  local _src=0
  tasks_status_rows "$recs" "${1:-}" || _src=$?
  local _lf; _lf="$(_tasks_land_file)"
  if [[ -s "$_lf" ]]; then
    printf '合并队列（local/merge-queue.tsv）：\n'
    awk -F'\t' '{ printf "  · %s · %s · %s%s\n", $1, $2, $3, ($5 != "" ? " · " $5 : "") }' "$_lf"
  fi
  return $_src
}

# ---------------------------------------------------------------- 反向发现（stale）
tasks_stale() {
  local ledger="$TASKS_STATE" recs state findings=0
  if [[ ! -r "$ledger" ]]; then
    printf '台账：%s（不存在；下游仓可无台账）\n' "$ledger"
    printf '结论：证据层不可用（无台账），不能判定账实相符（rc=1）\n'
    return 1
  fi
  recs="$(tasks_read_records "$ledger")" || return 1
  state="$(tasks_evidence_state)"
  printf '台账：%s\n' "$ledger"
  tasks_print_evidence_banner "$state"
  if [[ "$state" != "ok" ]]; then
    # 空集不得当通过：无 git / 无 origin / 未 fetch ⇒ 反向发现不可判定
    printf '结论：证据层不可用（%s），不能判定账实相符（rc=1）\n' \
      "$(case "$state" in nogit) printf '非 git 仓' ;; noorigin) printf '无 origin' ;; unfetched) printf '未 fetch' ;; esac)"
    return 1
  fi

  # known = 看板/索引里点名的任务号 + 分支列里写过的分支名（台账行本身可把 issue 号分支绑定到任务号）
  local known_ids known_branches
  known_ids="$(printf '%s\n' "$recs" | awk -F'\t' '$1 == "B" || $1 == "I" { print $3 }' | sort -u)"
  known_branches="$(printf '%s\n' "$recs" | awk -F'\t' -v OFS='\n' '$1 == "B" && $7 != "—" && $7 != "" { print $7 }' | sort -u)"

  # ① 反向发现：origin/feat/* 有分支、台账无对应行
  local ref br id hit
  printf '反向发现（origin/feat/* 有分支、台账无对应行）：\n'
  while IFS= read -r ref; do
    [[ -n "$ref" ]] || continue
    br="${ref#origin/}"
    hit=0
    grep -qxF -- "$br" <<< "$known_branches" && hit=1
    if (( ! hit )) && [[ "$br" =~ (^|/)[tT]([0-9]+)(-|$) ]]; then
      id="T${BASH_REMATCH[2]}"
      grep -qxF -- "$id" <<< "$known_ids" && hit=1
    fi
    (( hit )) && continue
    findings=$((findings + 1))
    local _kind _tip _ahead _unpushed _last
    IFS=$'\x1f' read -r _kind _tip _ahead _unpushed _last <<< "$(tasks_ref_evidence "$br" "$(tasks_base_ref)")"
    printf '  %s · ahead %s · 最后 %s\n' "$ref" "${_ahead:-—}" "${_last:-—}"
  done <<< "$(git for-each-ref --format='%(refname:short)' refs/remotes/origin/feat/ 2>/dev/null | sort)"
  (( findings == 0 )) && printf '  0 项\n'

  # ② 账实不符：台账「进行中 / 待验收」但分支缺失 / 无提交
  local before="$findings" _k _ln tstatus owner blocker branch kind tip ahead unpushed last
  printf '账实不符（台账进行中/待验收，但分支缺失 / 0 提交）：\n'
  while IFS=$'\t' read -r _k _ln id tstatus owner blocker branch; do
    [[ "$_k" == "B" ]] || continue
    _tasks_is_live_status "$tstatus" || continue
    if [[ "$branch" == "—" || -z "$branch" ]]; then
      findings=$((findings + 1))
      printf '  %s · %s · 分支列为 —（分支缺失）\n' "$id" "$tstatus"
      continue
    fi
    IFS=$'\x1f' read -r kind tip ahead unpushed last <<< "$(tasks_ref_evidence "$branch" "$(tasks_base_ref)")"
    if [[ "$kind" == "missing" ]]; then
      findings=$((findings + 1))
      printf '  %s · %s · %s · 分支缺失\n' "$id" "$tstatus" "$branch"
    elif [[ -n "$ahead" && "$ahead" == "0" ]]; then
      findings=$((findings + 1))
      printf '  %s · %s · %s · 0 提交（等于未开工）\n' "$id" "$tstatus" "$branch"
    fi
  done <<< "$(printf '%s\n' "$recs" | awk -F'\t' -v OFS='\t' '$1 == "B"')"
  (( findings == before )) && printf '  0 项\n'

  if (( findings > 0 )); then
    printf '结论：账实不符 %d 项（rc=1）⇒ 以 git 为准改台账，并在变更记录写一行原因\n' "$findings"
    return 1
  fi
  printf '结论：账实相符（0 项）\n'
  return 0
}

# ---------------------------------------------------------------- 入口




# T666/T667：overlay workflow 任务类型 + 有限 task hooks
tasks_workflow() { # <type|--list|--validate>
  local type="${1:-}" rows out
  if [[ "$type" == "--validate" ]]; then
    local errs n unk known_list t g
    if (( ${#ROLE_ORDER[@]} == 0 )); then load_manifest || return 1; fi
    if ! errs="$(overlay_validate_workflow 2>&1)"; then
      [[ -n "$errs" ]] && printf '%s\n' "$errs"
      return 1
    fi
    rows="$(workflow_effective_rows)"
    n="$(printf '%s\n' "$rows" | awk -F'\t' '$1=="TYPE"{seen[$2]=1} END{c=0; for(t in seen) c++; print c}')"
    known_list="$(workflow_known_gates | sed 's/ /, /g')"
    unk="$(workflow_unknown_gates)"
    printf 'workflow 校验：OK（%s 类型）\n' "$n"
    if [[ -n "$unk" ]]; then
      while IFS=$'\t' read -r t g; do
        [[ -n "$t" && -n "$g" ]] || continue
        printf '⚠ %s · gate=%s：未知 gate（acceptance 将标未核（人工）；已知：%s）\n' "$t" "$g" "$known_list"
      done <<< "$unk"
    fi
    return 0
  fi
  rows="$(workflow_effective_rows)"
  [[ -n "$rows" ]] || { printf '[fleet] tasks workflow：workflows.yaml 缺失或为空\n' >&2; return 1; }
  if printf '%s\n' "$rows" | grep -q '^ERR'; then
    printf '%s\n' "$rows" | awk -F'\t' '$1=="ERR"{printf "%s:%s: %s\n", $2, $3, $4}' >&2
    return 1
  fi
  if [[ -z "$type" || "$type" == "--list" ]]; then
    printf '任务类型：\n'
    printf '%s\n' "$rows" | awk -F'\t' '
      $1=="TYPE" && $3=="deliverable" { d[$2]=$4 }
      $1=="TYPE" { seen[$2]=1 }
      END { for(t in seen) printf "  · %s [%s]\n", t, (d[t]!="" ? d[t] : "T") }
    ' | sort
    return 0
  fi
  out="$(printf '%s\n' "$rows" | awk -F'\t' -v t="$type" '$1=="TYPE" && $2==t { print $3 "\t" $4 }')"
  if [[ -z "$out" ]]; then
    printf '[fleet] tasks workflow：类型不存在: %s（可用：%s）\n' "$type" "$(printf '%s\n' "$rows" | awk -F'\t' '$1=="TYPE"{print $2}' | sort -u | tr '\n' ' ')" >&2
    return 1
  fi
  printf '任务类型：%s\n' "$type"
  local desc="" d="" ac="" rolesv="" arts="" gates=""
  while IFS=$'\t' read -r k v; do
    case "$k" in description) desc="$v";; deliverable) d="$v";; allow_code) ac="$v";; roles) rolesv="$v";; artifacts) arts="$v";; gates) gates="$v";; esac
  done <<< "$out"
  [[ -n "$d" ]] || d="T"
  [[ -n "$ac" ]] || ac=$([[ "$d" == "D" ]] && echo false || echo true)
  [[ -n "$desc" ]] && printf -- '- 描述：%s\n' "$desc"
  printf -- '- 交付：%s 型%s\n' "$d" "$([[ "$d" == "D" ]] && echo 讨论 || echo 任务)"
  printf -- '- 允许改代码：%s\n' "$([[ "$ac" == true ]] && echo 是 || echo 否)"
  [[ -n "$rolesv" ]] && printf -- '- 角色：%s\n' "$rolesv"
  [[ -n "$arts" ]] && printf -- '- 产物：%s\n' "$arts"
  [[ -n "$gates" ]] && printf -- '- 门禁：%s\n' "$gates"
  if [[ "$type" == "iteration" || "$d" == "D" ]]; then
    printf -- '- 约束：只产出 D 型讨论（discussions/），不创建 T 任务/分支/worktree/PR；promoted 后再由 PM 创建 E/T\n'
  fi
  return 0
}
_tasks_run_hook() { # <event> <task>
  local event="${1-}" task="${2-}" root hook log out rc=0 line sec start_ms ms
  root="$(overlay_root)"; hook="$root/hooks/$event.sh"
  [[ -n "$root" && -r "$hook" ]] || return 0
  log="$root/../local/hooks.log"; mkdir -p "$(dirname "$log")"
  sec="${NAO_HOOK_TIMEOUT_SEC:-60}"; [[ "$sec" =~ ^[0-9]+$ ]] || sec=60
  start_ms="$(date +%s%3N 2>/dev/null || date +%s000)"
  if command -v timeout >/dev/null 2>&1; then
    out="$(NAO_TASK="$task" NAO_HOOK_EVENT="$event" timeout "${sec}s" bash "$hook" 2>&1)" || rc=$?
  else
    out="$(NAO_TASK="$task" NAO_HOOK_EVENT="$event" bash "$hook" 2>&1)" || rc=$?
  fi
  ms=$(( $(date +%s%3N 2>/dev/null || date +%s000) - start_ms ))
  line="$(printf '%s\n' "$out" | tr '\n\t' '  ' | cut -c1-300)"
  local status="rc=$rc"; (( rc == 124 )) && status="timeout"
  printf '%s\t%s\t%s\t%s\t%sms\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$event" "$task" "$status" "$ms" "$line" >> "$log"
  if (( rc != 0 )); then
    printf '[fleet] hook %s 失败（task=%s %s · %sms）：%s\n' "$event" "$task" "$status" "$ms" "${line:-无输出}" >&2
    return 1
  fi
  return 0
}

# ---------------------------------------------------------------------------
# T656 轻量合并队列（local/merge-queue.tsv）：一次只 active 一个；状态 queued/active/done/failed。
_tasks_land_file() { printf '%s/local/merge-queue.tsv\n' "$(tasks_index_root)"; }

tasks_land() { # <task|--list|--next|--done T|--fail T [reason]>
  local a="${1:-}" b="${2:-}" c="${3:-}" root f task now state row out
  root="$(tasks_index_root)"; f="$(_tasks_land_file)"
  mkdir -p "$root/local" || { printf '[fleet] tasks land：无法创建 %s/local\n' "$root" >&2; return 1; }
  [[ -f "$f" ]] || : > "$f"
  now="$(date +%s)"
  case "$a" in
    ""|--list)
      if [[ ! -s "$f" ]]; then printf '合并队列：（空）\n'; return 0; fi
      printf '合并队列（queued/active/done/failed）：\n'
      awk -F'\t' '{ printf "  · %s · %s · %s%s\n", $1, $2, $3, ($5 != "" ? " · " $5 : "") }' "$f"
      return 0 ;;
    --next)
      row="$(awk -F'\t' '$1 == "active" { print; exit }' "$f")"
      if [[ -n "$row" ]]; then
        printf '[fleet] tasks land：已有 active 合并 %s（一次只放行一个；先 --done/--fail）\n' "$(printf '%s' "$row" | cut -f2)" >&2
        return 1
      fi
      task="$(awk -F'\t' '$1 == "queued" { print $2; exit }' "$f")"
      if [[ -z "$task" ]]; then printf '合并队列：没有待放行任务\n'; return 0; fi
      _tasks_run_hook task.beforeLand "$task" || return 1
      awk -F'\t' -v t="$task" -v now="$now" 'BEGIN{OFS="\t"} $2 == t && $1 == "queued" {$1="active"; $4=now} {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
      printf '合并队列：放行 %s（active；一次一个）\n' "$task"
      return 0 ;;
    --done)
      task="$b"; [[ -n "$task" ]] || { printf '[fleet] tasks land --done 需要任务号\n' >&2; return 2; }
      row="$(awk -F'\t' -v t="$task" '$2 == t { print; exit }' "$f")"
      [[ -n "$row" ]] || { printf '[fleet] tasks land：任务不在队列 %s\n' "$task" >&2; return 1; }
      state="$(printf '%s' "$row" | cut -f1)"
      if [[ "$state" == "done" ]]; then printf '合并队列：%s 已完成（幂等）\n' "$task"; return 0; fi
      [[ "$state" == "active" ]] || { printf '[fleet] tasks land：%s 不是 active（当前 %s）\n' "$task" "$state" >&2; return 1; }
      awk -F'\t' -v t="$task" -v now="$now" 'BEGIN{OFS="\t"} $2 == t {$1="done"; $4=now} {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
      _tasks_run_hook task.afterLand "$task" || return 1
      printf '合并队列：%s 完成\n' "$task"; return 0 ;;
    --fail)
      task="$b"; [[ -n "$task" ]] || { printf '[fleet] tasks land --fail 需要任务号\n' >&2; return 2; }
      row="$(awk -F'\t' -v t="$task" '$2 == t { print; exit }' "$f")"
      [[ -n "$row" ]] || { printf '[fleet] tasks land：任务不在队列 %s\n' "$task" >&2; return 1; }
      state="$(printf '%s' "$row" | cut -f1)"
      [[ "$state" == "active" ]] || { printf '[fleet] tasks land：%s 不是 active（当前 %s）\n' "$task" "$state" >&2; return 1; }
      awk -F'\t' -v t="$task" -v now="$now" -v why="${c:-未给原因}" 'BEGIN{OFS="\t"} $2 == t {$1="failed"; $4=now; $5=why} {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
      printf '合并队列：%s 失败（%s）\n' "$task" "${c:-未给原因}"; return 0 ;;
    --*) printf '[fleet] tasks land：未知参数 %s（可用 --list/--next/--done/--fail）\n' "$a" >&2; return 2 ;;
  esac
  task="$a"
  state="$(awk -F'\t' -v t="$task" '$1 == "T" { next } $2 == t { print $1; exit }' "$f")"
  rows="$(awk -F'\t' -v t="$task" '$2 == t { print; exit }' "$f")"
  # 任务存在性 / 验收状态（门禁以 task-idx 状态 = 待验收 为准入）
  out="$(tasks_index_parse "$(tasks_index_file)" 2>/dev/null)" || { printf '[fleet] tasks land：任务索引不可解析\n' >&2; return 1; }
  local st=""
  st="$(printf '%s\n' "$out" | awk -F'\t' -v t="$task" '$1 == "T" && $3 == t { print $4; exit }')"
  [[ -n "$st" ]] || { printf '[fleet] tasks land：任务不存在或已归档: %s\n' "$task" >&2; return 1; }
  [[ "$st" == "待验收" ]] || { printf '[fleet] tasks land：任务 %s 状态为 %s，未验收不得进队（先完成验收）\n' "$task" "$st" >&2; return 1; }
  if [[ -n "$rows" ]]; then
    case "$state" in
      queued|active) printf '合并队列：%s 已在队列（%s，幂等）\n' "$task" "$state"; return 0 ;;
      done) printf '[fleet] tasks land：%s 已完成，不重复入队\n' "$task" >&2; return 1 ;;
      failed)
        awk -F'\t' -v t="$task" -v now="$now" 'BEGIN{OFS="\t"} $2 == t {$1="queued"; $4=now; $5=""} {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
        printf '合并队列：%s 重新入队（此前失败已重排）\n' "$task"; return 0 ;;
    esac
  fi
  printf '%s\t%s\t%s\t%s\t\n' "queued" "$task" "$now" "$now" >> "$f"
  local pos; pos="$(awk -F'\t' '$1 == "queued" { n++ } END { print n+0 }' "$f")"
  printf '合并队列：%s 入队（第 %s 位）\n' "$task" "$pos"
  return 0
}

# ---------------------------------------------------------------------------
# T651 任务依赖图：任务目录 deps.md（blocked-by / blocks）+ ready/blocked 视图。
_tasks_deps_parse_file() { # <deps.md> → D<TAB>line<TAB>kind<TAB>id / E<TAB>line<TAB>msg
  local file="$1"
  [[ -r "$file" ]] || return 0
  awk '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    function err(n, m) { printf "E\t%d\t%s\n", n, m; bad = 1 }
    { sub(/\r$/, "", $0) }
    /^[[:space:]]*```/ { fence = !fence; next }
    fence { next }
    /^[[:space:]]*$/ || /^#/ || /^[[:space:]]*>/ { next }
    {
      if ($0 !~ /^[[:space:]]*- (blocked-by|blocks):/) {
        err(FNR, "依赖行须为 `- blocked-by: <ID>` 或 `- blocks: <ID>`"); next
      }
      line = $0; sub(/^[[:space:]]*- /, "", line)
      p = index(line, ":")
      kind = trim(substr(line, 1, p - 1))
      vals = substr(line, p + 1)
      n = split(vals, A, /[[:space:],]+/)
      cnt = 0
      for (i = 1; i <= n; i++) {
        v = trim(A[i]); if (v == "") continue
        if (v !~ /^T[0-9]+$/) { err(FNR, "依赖任务号非法: " v); continue }
        printf "D\t%d\t%s\t%s\n", FNR, kind, v; cnt++
      }
      if (cnt == 0) err(FNR, "依赖行缺任务号")
    }
    END { if (bad) exit 1 }
  ' "$file"
}

tasks_deps_validate() { # → 错误逐条 stdout；rc=1 表示有错
  local root idx arch out line id st owner br path type dep_file parsed k ln kk target from to d
  local errs=0 changed=1 ok left=()
  local active_ids=()
  local -A KNOWN ACTIVE STATUS DEPS REMAIN
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  [[ -r "$idx" ]] || return 0
  if [[ -r "$arch" ]]; then
    out="$(tasks_index_parse_archive "$arch" 2>/dev/null || true)"
    while IFS=$'\t' read -r type line id st d path; do
      [[ -n "$id" ]] || continue
      KNOWN["$id"]=1
    done <<< "$out"
  fi
  out="$(tasks_index_parse "$idx" 2>/dev/null)" || return 0
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ -n "$id" ]] || continue
    KNOWN["$id"]=1; ACTIVE["$id"]=1; STATUS["$id"]="$st"; active_ids+=("$id")
  done <<< "$out"
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ -n "$id" ]] || continue
    dep_file="$root/${path%/}/deps.md"
    [[ -r "$dep_file" ]] || continue
    parsed="$(_tasks_deps_parse_file "$dep_file" 2>/dev/null || true)"
    while IFS=$'\t' read -r k ln kk target; do
      [[ -n "$k" ]] || continue
      if [[ "$k" == "E" ]]; then
        printf '%s:%s: %s\n' "$dep_file" "$ln" "$target"; errs=1; continue
      fi
      [[ "$k" == "D" ]] || continue
      from="$id"; to="$target"
      [[ "$kk" == "blocks" ]] && { from="$target"; to="$id"; }
      if [[ -z "${KNOWN[$to]:-}" ]]; then
        printf '%s:%s: 未知依赖任务: %s\n' "$dep_file" "$ln" "$to"; errs=1; continue
      fi
      if [[ -n "${ACTIVE[$from]:-}" ]]; then
        DEPS["$from"]="${DEPS[$from]:-} $to"
      fi
    done <<< "$parsed"
  done <<< "$out"
  for id in "${active_ids[@]}"; do REMAIN["$id"]=1; done
  while (( changed )); do
    changed=0
    for id in "${active_ids[@]}"; do
      [[ -n "${REMAIN[$id]:-}" ]] || continue
      ok=1
      for d in ${DEPS[$id]:-}; do
        if [[ -n "${ACTIVE[$d]:-}" && -n "${REMAIN[$d]:-}" ]]; then ok=0; break; fi
      done
      if (( ok )); then unset 'REMAIN[$id]'; changed=1; fi
    done
  done
  for id in "${active_ids[@]}"; do [[ -n "${REMAIN[$id]:-}" ]] && left+=("$id"); done
  if (( ${#left[@]} > 0 )); then
    printf '%s:1: 依赖循环: %s\n' "$idx" "$(IFS=,; echo "${left[*]}")"
    errs=1
  fi
  return $errs
}

tasks_deps_view() { # <ready|blocked> [--json]
  local mode="${1-}" json_out=0 root idx out line id st owner br path title dep_file parsed k ln kk target from to d dst printed=0 vout
  [[ "${2:-}" == "--json" ]] && json_out=1
  local active_ids=() json_rows=""
  local -A ACTIVE STATUS DEPS TITLE A_OWNER A_BRANCH A_PATH
  if ! vout="$(tasks_deps_validate)"; then
    printf '%s\n' "$vout" >&2
    return 1
  fi
  root="$(tasks_index_root)"; idx="$root/task-idx.md"
  out="$(tasks_index_parse "$idx")" || return 1
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ -n "$id" ]] || continue
    TITLE["$id"]="$(awk -v n="$line" 'NR == n { sub(/\r$/, "", $0); row=$0; sub(/^- /, "", row); n=split(row, C, /[[:space:]]*·[[:space:]]*/); gsub(/^[ \t\r]+|[ \t\r]+$/, "", C[2]); print C[2]; exit }' "$idx")"
    ACTIVE["$id"]=1; STATUS["$id"]="$st"; active_ids+=("$id")
    A_OWNER["$id"]="$owner"; A_BRANCH["$id"]="$br"; A_PATH["$id"]="$path"
  done <<< "$out"
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ -n "$id" ]] || continue
    dep_file="$root/${path%/}/deps.md"
    [[ -r "$dep_file" ]] || continue
    parsed="$(_tasks_deps_parse_file "$dep_file" 2>/dev/null || true)"
    while IFS=$'\t' read -r k ln kk target; do
      [[ "$k" == "D" ]] || continue
      from="$id"; to="$target"
      [[ "$kk" == "blocks" ]] && { from="$target"; to="$id"; }
      if [[ -n "${ACTIVE[$from]:-}" ]]; then
        DEPS["$from"]="${DEPS[$from]:-} $to"
      fi
    done <<< "$parsed"
  done <<< "$out"
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ -n "$id" ]] || continue
    if [[ "$mode" == "ready" ]]; then
      [[ "$st" == "待开工" ]] || continue
      local ok=1 reasons=()
      for d in ${DEPS[$id]:-}; do
        if [[ -n "${ACTIVE[$d]:-}" ]]; then
          dst="${STATUS[$d]:-}"
          case "$dst" in 已合并|已发布|已关闭) ;; *) ok=0; reasons+=("$d($dst)") ;; esac
        fi
      done
      (( ok )) || continue
      if (( json_out )); then
        local wf_file="$root/${path%/}/workflow.txt" wf_val="未声明"
        if [[ -r "$wf_file" ]]; then
          wf_val="$(awk '{ line=$0; sub(/\r$/, "", line); gsub(/^[ \t]+|[ \t]+$/, "", line); if (line != "") { print line; found=1; exit } } END { if (!found) print "未声明" }' "$wf_file" 2>/dev/null || true)"
          [[ -n "$wf_val" ]] || wf_val="未声明"
        fi
        json_rows+="I"$'\x1f'"${id}"$'\x1f'"${TITLE[$id]}"$'\x1f'"${st}"$'\x1f'"${A_OWNER[$id]}"$'\x1f'"${A_BRANCH[$id]}"$'\x1f'"${path}"$'\x1f'"${wf_val}"$'\n'
      else
        printf -- '- %s · %s · %s · %s · 无阻塞\n' "$id" "${TITLE[$id]}" "$st" "$owner"
      fi
      printed=1
    else
      [[ "$st" == "待开工" || "$st" == "进行中" || "$st" == "待验收" ]] || continue
      local reasons=()
      local -a block_pairs=()
      for d in ${DEPS[$id]:-}; do
        if [[ -n "${ACTIVE[$d]:-}" ]]; then
          dst="${STATUS[$d]:-}"
          case "$dst" in 已合并|已发布|已关闭) ;; *) reasons+=("$d($dst)"); block_pairs+=("${d}"$'\x1f'"${dst}") ;; esac
        fi
      done
      (( ${#reasons[@]} > 0 )) || continue
      if (( json_out )); then
        local wf_file="$root/${path%/}/workflow.txt" wf_val="未声明"
        if [[ -r "$wf_file" ]]; then
          wf_val="$(awk '{ line=$0; sub(/\r$/, "", line); gsub(/^[ \t]+|[ \t]+$/, "", line); if (line != "") { print line; found=1; exit } } END { if (!found) print "未声明" }' "$wf_file" 2>/dev/null || true)"
          [[ -n "$wf_val" ]] || wf_val="未声明"
        fi
        json_rows+="I"$'\x1f'"${id}"$'\x1f'"${TITLE[$id]}"$'\x1f'"${st}"$'\x1f'"${A_OWNER[$id]}"$'\x1f'"${A_BRANCH[$id]}"$'\x1f'"${path}"$'\x1f'"${wf_val}"$'\n'
        local bp
        for bp in "${block_pairs[@]}"; do
          json_rows+="B"$'\x1f'"${bp}"$'\n'
        done
      else
        local sep="" reason_str="" r
        for r in "${reasons[@]}"; do reason_str="${reason_str}${sep}${r}"; sep=", "; done
        printf -- '- %s · %s · %s · %s · 阻塞: %s\n' "$id" "${TITLE[$id]}" "$st" "$owner" "$reason_str"
      fi
      printed=1
    fi
  done <<< "$out"
  if (( json_out )); then
    printf '%s' "$json_rows" | node -e '
const mode = process.argv[1];
let buf = "";
process.stdin.setEncoding("utf8");
process.stdin.on("data", (d) => { buf += d; });
process.stdin.on("end", () => {
  const items = [];
  for (const line of buf.split("\n")) {
    if (!line) continue;
    const f = line.split("\x1f");
    if (f[0] === "I") {
      items.push({ id: f[1], title: f[2], status: f[3], owner: f[4], branch: f[5], path: f[6], workflow: f[7], blocking: [] });
    } else if (f[0] === "B" && items.length) {
      items[items.length - 1].blocking.push({ id: f[1], status: f[2] });
    }
  }
  process.stdout.write(JSON.stringify({ schema: 1, mode, items }) + "\n");
});
' "$mode"
    return 0
  fi
  (( printed )) || printf '（无）\n'
  return 0
}


# T657：结构化任务记忆（brief.md 的决策/未决/下一步）；压缩前先保结构。
tasks_memory() { # <task> [--check]
  local task="${1:-}" mode="${2:-}" root idx out row line id st owner br path dir d u n missing=""
  [[ -n "$task" ]] || { printf '[fleet] tasks memory 需要任务号：nao-fleet.sh tasks memory <任务号>\n' >&2; return 2; }
  root="$(tasks_index_root)"; idx="$root/task-idx.md"
  out="$(tasks_index_parse "$idx" 2>/dev/null)" || { printf '[fleet] tasks memory：任务索引不可解析\n' >&2; return 1; }
  row="$(printf '%s\n' "$out" | awk -F'\t' -v t="$task" '$1 == "T" && $3 == t { print; exit }')"
  [[ -n "$row" ]] || { printf '[fleet] tasks memory：任务不存在或已归档: %s\n' "$task" >&2; return 1; }
  IFS=$'\t' read -r _ line id st owner br path <<< "$row"
  dir="$root/${path%/}"; [[ -r "$dir/brief.md" ]] || { printf '[fleet] tasks memory：缺 brief.md（%s）\n' "$path" >&2; return 1; }
  d="$(_tasks_brief_section "$dir/brief.md" '## 已确认决策')"
  u="$(_tasks_brief_section "$dir/brief.md" '## 未决问题')"
  n="$(_tasks_brief_section "$dir/brief.md" '## 下一步')"
  if [[ "$mode" == "--check" ]]; then
    [[ -n "$d" ]] || missing+=" 已确认决策"
    [[ -n "$u" ]] || missing+=" 未决问题"
    [[ -n "$n" ]] || missing+=" 下一步"
    [[ -z "$missing" ]] || { printf '[fleet] tasks memory：%s 缺记忆段:%s\n' "$task" "$missing" >&2; return 1; }
    printf '任务记忆：%s OK（决策/未决/下一步齐）\n' "$task"
    return 0
  fi
  printf '# 任务记忆 · %s\n\n## 已确认决策\n%s\n\n## 未决问题\n%s\n\n## 下一步\n%s\n' \
    "$task" "${d:-（未记录）}" "${u:-（未记录）}" "${n:-（未记录）}"
}

# ---------------------------------------------------------------------------
# T650 任务上下文包（Task Brief）：只读渲染；可选 brief.md 存人工交接字段。
_tasks_brief_section() { # <file> <exact heading line>
  local file="$1" heading="$2"
  [[ -r "$file" ]] || return 0
  awk -v h="$heading" '
    { sub(/\r$/, "", $0) }
    $0 == h { on=1; next }
    on && /^## / { exit }
    on { print }
  ' "$file" | sed -e '/^[[:space:]]*$/d'
}

_tasks_brief_workflow() { # <任务目录> → status\x1f类型\x1fartifacts\x1fgates（undeclared/unknown 兼容旧口径）
  local dir="${1-}" f line val="" n=0 rows kind t k v found=0 artifacts="" gates=""
  f="$dir/workflow.txt"
  [[ -n "$dir" && -f "$f" ]] || { printf 'undeclared\x1f\x1f\x1f\x1f\n'; return 0; }
  [[ -r "$f" ]] || { printf 'unknown\x1f\x1f\x1f\x1f\n'; return 0; }
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    line="$(printf '%s' "$line" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    [[ -z "$line" ]] && continue
    if (( n == 0 )); then val="$line"; else val="$val/$line"; fi
    n=$((n + 1))
  done < "$f"
  (( n == 0 )) && { printf 'undeclared\x1f\x1f\x1f\x1f\n'; return 0; }
  rows="$(workflow_effective_rows 2>/dev/null || true)"
  while IFS=$'\t' read -r kind t k v; do
    [[ "$kind" == "TYPE" && "$t" == "$val" ]] || continue
    found=1
    [[ "$k" == "artifacts" ]] && artifacts="$v"
    [[ "$k" == "gates" ]] && gates="$v"
  done <<< "$rows"
  if (( found )); then
    printf 'ok\x1f%s\x1f%s\x1f%s\n' "$val" "$artifacts" "$gates"
  else
    printf 'unknown\x1f%s\x1f\x1f\n' "$val"
  fi
  return 0
}

# ---------------------------------------------------------------------------
# T734 Taste 决策习惯记忆：角色 id 校验 / 日期 / 条目解析 / 只读注入渲染。
# 条目格式：- [用户|PM] YYYY-MM-DD：<正文>（证据：<证据>）；半/全角冒号括号宽容。
_taste_role_ids() {
  local f="$SKILLS_DIR/.agents/roles.yaml"
  [[ -r "$f" ]] || return 0
  awk '
    /^roles:[[:space:]]*$/ { inr = 1; next }
    inr && /^[^[:space:]]/ { inr = 0 }
    inr && /^  [a-z0-9][a-z0-9-]*:[[:space:]]*$/ {
      id = $0; sub(/^  /, "", id); sub(/:.*/, "", id); print id
    }
  ' "$f"
}

_taste_role_valid() { # <role>
  local role="${1-}" id
  [[ -n "$role" ]] || return 1
  while IFS= read -r id; do
    [[ "$id" == "$role" ]] && return 0
  done < <(_taste_role_ids)
  return 1
}

_taste_date_valid() { # <YYYY-MM-DD>
  local d="${1-}" y m day dim
  [[ "$d" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]] || return 1
  y=$((10#${BASH_REMATCH[1]})); m=$((10#${BASH_REMATCH[2]})); day=$((10#${BASH_REMATCH[3]}))
  (( y >= 1 && m >= 1 && m <= 12 && day >= 1 )) || return 1
  case "$m" in
    1|3|5|7|8|10|12) dim=31 ;;
    4|6|9|11) dim=30 ;;
    2) if (( (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 )); then dim=29; else dim=28; fi ;;
    *) return 1 ;;
  esac
  (( day <= dim ))
}

# 解析单条条目：成功时 TASTE_PARSED = source<TAB>date<TAB>body<TAB>evidence；失败时 TASTE_PARSE_ERR = 原因。
TASTE_PARSED=""; TASTE_PARSE_ERR=""
_taste_parse_entry() { # <line>
  local line="${1-}" src date rest body ev
  local re1='^-\ \[([^]]+)\] ([0-9]{4}-[0-9]{2}-[0-9]{2})(：|:)(.*)$'
  local re2='^(.*)(（|\()证据(：|:)(.*)(）|\))$'
  TASTE_PARSED=""; TASTE_PARSE_ERR=""
  line="${line%$'\r'}"
  if [[ ! "$line" =~ $re1 ]]; then
    if [[ "$line" != -* ]]; then TASTE_PARSE_ERR="条目须以「- 」开头"
    elif [[ ! "$line" =~ ^-\ \[[^]]+\] ]]; then TASTE_PARSE_ERR="缺少来源标注（须 [用户] 或 [PM]）"
    elif [[ ! "$line" =~ ^-\ \[[^]]+\]\ [0-9]{4}-[0-9]{2}-[0-9]{2}(：|:) ]]; then TASTE_PARSE_ERR="日期格式非法（须 YYYY-MM-DD）"
    else TASTE_PARSE_ERR="格式非法（应为 - [用户|PM] YYYY-MM-DD：<正文>（证据：<证据>））"; fi
    return 1
  fi
  src="${BASH_REMATCH[1]}"; date="${BASH_REMATCH[2]}"; rest="${BASH_REMATCH[4]}"
  if [[ "$src" != "用户" && "$src" != "PM" ]]; then
    TASTE_PARSE_ERR="来源非法（须 用户 或 PM）"; return 1
  fi
  if ! _taste_date_valid "$date"; then
    TASTE_PARSE_ERR="日期非法（须 YYYY-MM-DD 且为真实日期）"; return 1
  fi
  if [[ ! "$rest" =~ $re2 ]]; then
    TASTE_PARSE_ERR="缺少证据（须末尾「（证据：…）」）"; return 1
  fi
  body="${BASH_REMATCH[1]}"; ev="${BASH_REMATCH[4]}"
  body="${body#"${body%%[![:space:]]*}"}"; body="${body%"${body##*[![:space:]]}"}"
  ev="${ev#"${ev%%[![:space:]]*}"}"; ev="${ev%"${ev##*[![:space:]]}"}"
  if [[ -z "$body" ]]; then TASTE_PARSE_ERR="正文为空"; return 1; fi
  if [[ -z "$ev" ]]; then TASTE_PARSE_ERR="证据为空"; return 1; fi
  TASTE_PARSED="${src}"$'\t'"${date}"$'\t'"${body}"$'\t'"${ev}"
  return 0
}

# 只读渲染生效条目：shared 先、role 后（文件顺序即优先级）；上限 shared 10 / role 5。
# 候选/畸形/超长/未知 section 不注入；无生效条目零输出。
tasks_taste_section() { # [<role>]
  local role="${1-}" root f line sec src date body ev
  local label limit count i bytes
  local -a files=() labels=() limits=()
  local out="" omitted=0
  root="$(tasks_index_root)/taste"
  files+=("$root/_shared.md"); labels+=("共享"); limits+=("10")
  if [[ -n "$role" ]] && _taste_role_valid "$role"; then
    files+=("$root/$role.md"); labels+=("$role"); limits+=("5")
  fi
  for i in "${!files[@]}"; do
    f="${files[$i]}"; label="${labels[$i]}"; limit="${limits[$i]}"
    [[ -f "$f" && -r "$f" ]] || continue
    sec=""; count=0
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%$'\r'}"
      if [[ "$line" =~ ^##[[:space:]]+生效[[:space:]]*$ ]]; then sec="active"; continue; fi
      if [[ "$line" =~ ^##[[:space:]]+候选[[:space:]]*$ ]]; then sec="candidate"; continue; fi
      if [[ "$line" =~ ^##[[:space:]] ]]; then sec=""; continue; fi
      [[ "$sec" == "active" ]] || continue
      [[ "$line" =~ ^[[:space:]]*$ ]] && continue
      [[ "$line" =~ ^[[:space:]]*# ]] && continue
      _taste_parse_entry "$line" || continue
      IFS=$'\t' read -r src date body ev <<< "$TASTE_PARSED"
      bytes="$(printf '%s' "$line" | LC_ALL=C wc -c | tr -d ' ')"
      [[ "$bytes" =~ ^[0-9]+$ ]] || bytes=0
      (( bytes <= 240 )) || continue
      if (( count < limit )); then
        out+="- （${label}·${src}）${date}：${body}（证据：${ev}）"$'\n'
        count=$((count + 1))
      else
        omitted=$((omitted + 1))
      fi
    done < "$f"
  done
  [[ -n "$out" ]] || return 0
  printf '%s' "$out"
  (( omitted > 0 )) && printf '（Taste 已省略 %d 条，详见 .nao-fleet/taste/）\n' "$omitted"
  return 0
}

tasks_brief_render() { # <T号>
  local task="${1:-}" title="" root idx out row type line id st owner br path dir f missing goal decisions undecided next ac git_info wt base ev kind tip ahead unpushed last
  local wf_status="" wf_type="" wf_artifacts="" wf_gates="" need_prd=1 docs_line="" a
  local tpl_src="" item rel tpl_lines="" seen_tpl="" tpl_found=0
  local -a wf_req tpl_items
  [[ -n "$task" ]] || {
    printf '[fleet] tasks brief 需要任务号：nao-fleet.sh tasks brief <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
    return 2
  }
  [[ "${TASKS_LAYOUT:-legacy}" == "nao-fleet" ]] || {
    printf '[fleet] tasks brief 需要 .nao-fleet 任务层（未找到 .nao-fleet/task-idx.md）\n' >&2
    return 1
  }
  root="$(tasks_index_root)"; idx="$root/task-idx.md"
  if ! out="$(tasks_index_parse "$idx" 2>&1)"; then
    printf '%s\n' "$out" >&2
    return 1
  fi
  row="$(printf '%s\n' "$out" | awk -F'\t' -v t="$task" '$1 == "T" && $3 == t { print; exit }')"
  [[ -n "$row" ]] || {
    printf '[fleet] tasks brief：任务不存在: %s（.nao-fleet/task-idx.md 无此 T 行）\n' "$task" >&2
    return 1
  }
  IFS=$'\t' read -r type line id st owner br path <<< "$row"
  title="$(awk -v n="$line" 'NR == n { sub(/\r$/, "", $0); row=$0; sub(/^- /, "", row); n=split(row, C, /[[:space:]]*·[[:space:]]*/); gsub(/^[ \t\r]+|[ \t\r]+$/, "", C[2]); print C[2]; exit }' "$idx")"
  dir="$root/${path%/}"
  [[ -d "$dir" ]] || {
    printf '[fleet] tasks brief：任务目录不存在: %s\n' "$path" >&2
    return 1
  }
  missing=""
  IFS=$'\x1f' read -r wf_status wf_type wf_artifacts wf_gates <<< "$(_tasks_brief_workflow "$dir")"
  if [[ "$wf_status" == "ok" ]]; then
    local -a wf_req=()
    IFS=',' read -ra wf_req <<< "$wf_artifacts"
    need_prd=0
    for a in "${wf_req[@]}"; do
      a="$(printf '%s' "$a" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
      [[ -n "$a" ]] || continue
      case "$a" in
        kickoff.md|prd.md|notes.md|research.md) ;;
        *) continue ;;
      esac
      [[ "$a" == "prd.md" ]] && need_prd=1
      docs_line="${docs_line:+$docs_line / }$a"
      [[ -r "$dir/$a" ]] || missing="$missing $a"
    done
  else
    for f in kickoff.md prd.md; do
      [[ -r "$dir/$f" ]] || missing="$missing $f"
    done
    docs_line="kickoff.md / prd.md"
  fi
  [[ -r "$dir/brief.md" ]] && docs_line="$docs_line / brief.md"
  [[ -z "$missing" ]] || {
    printf '[fleet] tasks brief：任务 %s 缺必需文件:%s\n' "$task" "$missing" >&2
    return 1
  }
  goal="$(awk -F'|' '{ sub(/\r$/, "", $0) } $0 ~ /^\| 目标（一句话） \|/ { gsub(/^[ \t\r]+|[ \t\r]+$/, "", $3); print $3; exit }' "$dir/kickoff.md" 2>/dev/null || true)"
  if [[ -z "$goal" && -r "$dir/prd.md" ]]; then
    goal="$(sed -n 's/^- \*\*做什么\*\*：//p' "$dir/prd.md" | head -1 | tr -d '\r')"
  fi
  [[ -n "$goal" ]] || {
    printf '[fleet] tasks brief：任务 %s 缺字段: 目标（kickoff 目标行或 prd TL;DR「做什么」）\n' "$task" >&2
    return 1
  }
  decisions=""; undecided=""; next=""
  if [[ -r "$dir/brief.md" ]]; then
    decisions="$(_tasks_brief_section "$dir/brief.md" '## 已确认决策')"
    undecided="$(_tasks_brief_section "$dir/brief.md" '## 未决问题')"
    next="$(_tasks_brief_section "$dir/brief.md" '## 下一步')"
  fi
  [[ -n "$decisions" ]] || decisions="（未记录）"
  [[ -n "$undecided" ]] || undecided="（未记录）"
  [[ -n "$next" ]] || next="（未记录）"
  if [[ "$need_prd" == "1" ]]; then
    ac="$(_tasks_brief_section "$dir/prd.md" '## 七、AC' | head -40)"
    [[ -n "$ac" ]] || {
      printf '[fleet] tasks brief：任务 %s 缺字段: AC（prd.md 的 ## 七、AC 段）\n' "$task" >&2
      return 1
    }
  else
    ac="—（workflow: $wf_type 无 prd.md）"
  fi
  git_info="（无）"
  if [[ "$br" != "—" && -n "$br" ]] && git rev-parse --git-dir >/dev/null 2>&1; then
    base="$(tasks_base_ref)"
    ev="$(tasks_ref_evidence "$br" "$base")"
    IFS=$'\x1f' read -r kind tip ahead unpushed last <<< "$ev"
    [[ "$kind" != "missing" && -n "$last" ]] && git_info="$last"
  fi
  wt="（无）"
  if declare -F worktree_task_path >/dev/null 2>&1; then
    wt="$(worktree_task_path "$task" 2>/dev/null || true)"
    if [[ -n "$wt" && -n "${HOME:-}" && "$wt" == "$HOME"* ]]; then
      wt="~${wt#"$HOME"}"
    fi
  fi
  [[ -n "$wt" ]] || wt="（无）"
  printf '%s\n' \
    "- 任务：$id · $title" \
    "- 状态：$st" \
    "- 负责人：$owner" \
    "- 分支：$br" \
    "- 任务目录：$path" \
    "- 目标：$goal" \
    "- worktree：$wt" \
    "- 最近提交：$git_info" \
    "- 文档：$docs_line" \
    "" \
    "## 已确认决策" \
    "$decisions" \
    "" \
    "## 未决问题" \
    "$undecided" \
    "" \
    "## 下一步" \
    "$next" \
    "" \
    "## 验收标准" \
    "$ac"
  # T722：末尾追加「模板与门禁」段（既有段逐字不变）；模板指针统一 $NAO_SKILLS/.agents/templates/...
  printf '\n## 模板与门禁\n\n'
  if [[ "$wf_status" == "ok" ]]; then
    local arts_disp="" gates_disp="" sep=""
    wf_req=()
    IFS=',' read -ra wf_req <<< "$wf_artifacts"
    for a in "${wf_req[@]}"; do
      a="$(printf '%s' "$a" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
      [[ -n "$a" ]] || continue
      arts_disp="${arts_disp}${sep}${a}"; sep=" / "
    done
    [[ -n "$arts_disp" ]] || arts_disp="—"
    sep=""; wf_req=()
    IFS=',' read -ra wf_req <<< "$wf_gates"
    for a in "${wf_req[@]}"; do
      a="$(printf '%s' "$a" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
      [[ -n "$a" ]] || continue
      gates_disp="${gates_disp}${sep}${a}"; sep=" · "
    done
    [[ -n "$gates_disp" ]] || gates_disp="—"
    printf -- '- 工作流：%s\n- 必交产物：%s\n- 门禁：%s\n' "$wf_type" "$arts_disp" "$gates_disp"
    tpl_src="$wf_artifacts,$wf_gates"
  else
    if [[ "$wf_status" == "unknown" ]]; then
      printf -- '- 工作流：%s（未知类型；旧口径：kickoff.md / prd.md；可在任务目录写 workflow.txt 声明 feat/fix/iteration/docs/chore/refactor）\n' "$wf_type"
    else
      printf -- '- 工作流：未声明（旧口径：kickoff.md / prd.md；可在任务目录写 workflow.txt 声明 feat/fix/iteration/docs/chore/refactor）\n'
    fi
    printf -- '- 必交产物：kickoff.md / prd.md\n- 门禁：—（未声明 workflow）\n'
    tpl_src="kickoff.md,prd.md"
  fi
  tpl_items=()
  IFS=',' read -ra tpl_items <<< "$tpl_src"
  for item in "${tpl_items[@]}"; do
    item="$(printf '%s' "$item" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    [[ -n "$item" ]] || continue
    case " $seen_tpl " in *" $item "*) continue ;; esac
    case "$item" in
      kickoff.md) rel="task/kickoff.md.example" ;;
      prd.md) rel="task/prd.md.example" ;;
      qa-verify.md) rel="task/qa-verify.md.example" ;;
      fix-note.md) rel="task/fix-note.md.example" ;;
      repro) rel="task/repro.md.example" ;;
      notes.md) rel="discussion/notes.md.example" ;;
      research.md) rel="discussion/research.md.example" ;;
      *) continue ;;
    esac
    seen_tpl="${seen_tpl}${seen_tpl:+ }$item"
    if [[ -f "$SKILLS_DIR/.agents/templates/$rel" ]]; then
      tpl_lines="${tpl_lines}  - $item → \$NAO_SKILLS/.agents/templates/$rel"$'\n'
    else
      tpl_lines="${tpl_lines}  - $item → 缺模板（\$NAO_SKILLS/.agents/templates/$rel）"$'\n'
    fi
    tpl_found=1
  done
  if (( tpl_found )); then
    printf -- '- 模板：\n%s' "$tpl_lines"
  fi
}

cmd_tasks() { # <子命令> [<参数>]...
  local sub="${1:-}" arg="${2:-}" extra="${3:-}" extra2="${4:-}"
  if [[ "${TASKS_ROLE_SEEN:-false}" == true && "$sub" != "brief" ]]; then
    printf '[fleet] --role 仅用于 tasks brief：nao-fleet.sh tasks brief <任务号> [--role <角色>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
    return 2
  fi
  case "$sub" in
    status)
      if [[ -n "$extra" ]]; then
        printf '[fleet] tasks status 最多接受一个任务号：nao-fleet.sh tasks status [<任务号>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      tasks_status "$arg" ;;
    stale)
      if [[ -n "$arg" ]]; then
        printf '[fleet] tasks stale 不接受参数：nao-fleet.sh tasks stale（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      tasks_stale ;;
    brief)
      if [[ -n "$extra" ]]; then
        printf '[fleet] tasks brief 最多接受一个任务号：nao-fleet.sh tasks brief <任务号> [--role <角色>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      if [[ -z "$arg" ]]; then
        printf '[fleet] tasks brief 需要任务号：nao-fleet.sh tasks brief <任务号> [--role <角色>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      local brief_role="" brief_rc=0 taste_out=""
      if [[ "${TASKS_ROLE_SEEN:-false}" == true ]]; then
        if [[ "${TASKS_ROLE_BAD:-false}" == true || -z "${TASKS_ROLE:-}" ]] || ! _taste_role_valid "${TASKS_ROLE:-}"; then
          printf '[fleet] tasks brief --role 需要有效角色 id（可用: %s）：nao-fleet.sh tasks brief <任务号> [--role <角色>]（%s）\n' \
            "$(_taste_role_ids | tr '\n' ' ' | sed 's/ $//')" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2
        fi
        brief_role="$TASKS_ROLE"
      fi
      tasks_brief_render "$arg"; brief_rc=$?
      (( brief_rc == 0 )) || return "$brief_rc"
      taste_out="$(tasks_taste_section "$brief_role")"
      if [[ -n "$taste_out" ]]; then
        printf '\n## Taste（长期偏好；候选不生效）\n%s\n' "$taste_out"
      fi ;;
    ready|blocked)
      if [[ -n "$arg" ]]; then
        if [[ "$arg" != "--json" || -n "$extra" || -n "$extra2" ]]; then
          printf '[fleet] tasks %s 仅接受 --json：nao-fleet.sh tasks %s [--json]（%s）\n' "$sub" "$sub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2
        fi
        tasks_deps_view "$sub" "--json"
      else
        tasks_deps_view "$sub"
      fi ;;
    land)
      tasks_land "$arg" "$extra" "$extra2" ;;
    memory)
      tasks_memory "$arg" "$extra" ;;
    workflow)
      if [[ "$arg" == "--validate" || "$extra" == "--validate" || "$extra2" == "--validate" ]]; then
        if [[ "$arg" != "--validate" || -n "$extra" || -n "$extra2" ]]; then
          printf '[fleet] tasks workflow --validate 不接受其它参数：nao-fleet.sh tasks workflow --validate（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2
        fi
      fi
      tasks_workflow "$arg" ;;
    "")
      printf '[fleet] tasks 需要子命令：status | status <任务号> | stale | brief <任务号> | ready | blocked | land <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
      return 2 ;;
    *)
      printf '[fleet] 未知 tasks 子命令：%s（可用：status / status <任务号> / stale / brief <任务号> / memory <任务号> / workflow <类型> / ready / blocked / land ...；%s）\n' "$sub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
      return 2 ;;
  esac
}
