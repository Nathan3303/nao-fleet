#!/usr/bin/env bash
# =============================================================================
# fleet/lib/workbench.sh — T698 · PM 工作台命令（只读验收汇总 + 生命周期巡检）
#
#   `nao-fleet.sh workbench acceptance <任务号>`：固定 7 节检查表 + 可粘贴验收评论草稿。
#   `nao-fleet.sh workbench stale`：本地台账/任务/分支 + 在线 gh 巡检（离线降级为「未核」）。
#
# 红线（PRD §五）：
#   · 纯 stdout 只读：不写文件、不调 gh 写操作、不发评论、不合并、不关单、不打 tag。
#   · 未核不阻断：无 gh / 未认证 / 超时 / 缺文件 ⇒ 对应项标「未核（原因）」或「无记录」，
#     其它项照出，rc=0；绝不把未核写成 ✅/通过。
#   · 用法错误（未知子模式 / acceptance 缺任务号）⇒ stderr 提示 + rc=2。
#   · 输出确定性：固定节顺序、条目按任务号/原因排序；不依赖网络/全局变量。
# =============================================================================

# gh 可用性（离线开关供夹具控制；真实无 gh 上自然降级）
workbench_gh_ok() {
  case "${NAO_WORKBENCH_OFFLINE:-}" in
    1|[Tt][Rr][Uu][Ee]|[Yy][Ee][Ss]|on) return 1 ;;
  esac
  command -v gh >/dev/null 2>&1 || return 1
  return 0
}

# gh 只读调用（有 timeout 则加 10s 上限；失败由调用方标未核）
workbench_gh() {
  if command -v timeout >/dev/null 2>&1; then
    timeout 10s gh "$@"
  else
    gh "$@"
  fi
}

# 任务目录：先查 task-idx / task-archive 登记目录，再回退唯一 glob
workbench_task_dir() { # <任务号> → 目录路径（stdout；找不到返回 1）
  local id="$1" root path="" f d
  root="$(tasks_index_root)"
  if [[ -r "$root/task-idx.md" ]]; then
    path="$(tasks_index_parse "$root/task-idx.md" 2>/dev/null | awk -F'\t' -v id="$id" '$3 == id { print $7; exit }')"
  fi
  if [[ -z "$path" && -r "$root/task-archive.md" ]]; then
    path="$(tasks_index_parse_archive "$root/task-archive.md" 2>/dev/null | awk -F'\t' -v id="$id" '$3 == id { print $6; exit }')"
  fi
  if [[ -n "$path" ]]; then
    printf '%s\n' "$root/${path%/}"
    return 0
  fi
  shopt -s nullglob
  local -a cands=("$root/tasks/${id}"-*/)
  shopt -u nullglob
  if (( ${#cands[@]} == 1 )); then
    printf '%s\n' "${cands[0]%/}"
    return 0
  fi
  return 1
}

# 任务分支：台账分支列 → 任务目录内 feat/... → 本地/远端含任务号的 ref；不猜当前分支
workbench_task_branch() { # <任务号> → 分支名（stdout；找不到返回 1）
  local id="$1" num root br dir
  num="${id#T}"
  root="$(tasks_index_root)"
  if [[ -r "$root/task-idx.md" ]]; then
    br="$(tasks_index_parse "$root/task-idx.md" 2>/dev/null | awk -F'\t' -v id="$id" '$3 == id { print $6; exit }')"
    if [[ -n "$br" && "$br" != "—" ]]; then
      printf '%s\n' "$br"
      return 0
    fi
  fi
  if dir="$(workbench_task_dir "$id" 2>/dev/null)" && [[ -d "$dir" ]]; then
    br="$(grep -rhoE 'feat/[A-Za-z0-9._/-]+' "$dir" 2>/dev/null | head -1 || true)"
    if [[ -n "$br" ]]; then
      printf '%s\n' "${br%/}"
      return 0
    fi
  fi
  br="$(git for-each-ref --format='%(refname:short)' refs/heads refs/remotes/origin 2>/dev/null \
    | sed 's#^origin/##' \
    | grep -E "(^|[-/])(${id}|${num})([-/]|$)" | head -1 || true)"
  if [[ -n "$br" ]]; then
    printf '%s\n' "$br"
    return 0
  fi
  return 1
}

# 任务关联 Issue：任务目录 markdown 的 `Issue #N` / `Issue [#N]` → 分支 `feat/<issue>-...`
workbench_task_issue() { # <任务号> → 纯数字 Issue 号（stdout；找不到返回 1）
  local id="$1" dir n br
  if dir="$(workbench_task_dir "$id" 2>/dev/null)" && [[ -d "$dir" ]]; then
    n="$(grep -rhoEi 'Issue[[:space:]]*\[?#[0-9]+' "$dir"/*.md 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
    if [[ -n "$n" ]]; then
      printf '%s\n' "$n"
      return 0
    fi
  fi
  if br="$(workbench_task_branch "$id" 2>/dev/null)"; then
    n="$(printf '%s\n' "$br" | sed -nE 's#^feat/([0-9]+)(-|$).*#\1#p')"
    if [[ -n "$n" ]]; then
      printf '%s\n' "$n"
      return 0
    fi
  fi
  return 1
}

# ---------------------------------------------------------------------------
# acceptance：固定 7 节检查表 + 验收评论草稿
workbench_acceptance() { # <任务号>
  local task="$1" root idx arch dir br cur
  local pr_summary pr_l1 pr_l2 pr_l3 pr_l4
  local branch_summary unpushed ws
  local idx_state arch_state archive_summary
  local qa_summary qa_line
  local ac_lines ac_draft
  local usage_summary

  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  if br="$(workbench_task_branch "$task" 2>/dev/null)"; then :; else br=""; fi
  cur="$(git symbolic-ref --short -q HEAD 2>/dev/null || true)"
  [[ -n "$br" ]] || br="$cur"

  # ---- 1. PR（gh 在线；不可用一律未核）----
  if workbench_gh_ok; then
    local pr_raw pr_fields="" pr_ok=0
    if [[ -n "$br" ]]; then
      pr_raw="$(workbench_gh pr view "$br" --json number,state,isDraft,mergeable,body,url 2>/dev/null)" && pr_ok=1
    fi
    if (( pr_ok )) && [[ -n "$pr_raw" ]]; then
      if command -v node >/dev/null 2>&1; then
        pr_fields="$(printf '%s\n' "$pr_raw" | node -e '
          let s = "";
          try { s = require("node:fs").readFileSync(0, "utf8"); } catch (e) {}
          let j;
          try { j = JSON.parse(s); } catch (e) { process.exit(2); }
          const body = typeof j.body === "string" ? j.body : "";
          const nums = [];
          const re = /Closes\s+#([0-9]+)/gi;
          let m;
          while ((m = re.exec(body))) nums.push(m[1]);
          const closes = nums.length ? ("是（" + nums.map((n) => "#" + n).join(" ") + "）") : "否";
          const draft = j.isDraft === true ? "是" : "否";
          process.stdout.write([j.number === undefined ? "" : j.number, String(j.state || "未核"), draft, String(j.mergeable || "未核"), closes].join("\x1f"));
        ' 2>/dev/null)" || pr_fields=""
      fi
    fi
    if [[ -n "$pr_fields" ]]; then
      local pr_num pr_state pr_draft pr_merge pr_closes
      IFS=$'\x1f' read -r pr_num pr_state pr_draft pr_merge pr_closes <<< "$pr_fields"
      pr_l1="- 状态：$pr_state"
      pr_l2="- Draft：$pr_draft"
      pr_l3="- 可合并：$pr_merge"
      pr_l4="- 正文含 Closes #n：$pr_closes"
      pr_summary="PR #${pr_num:-未核} · ${pr_state} · Draft=${pr_draft} · 可合并=${pr_merge} · 正文 Closes：${pr_closes}"
    else
      pr_l1="- 状态：未核（离线）"
      pr_l2="- Draft：未核（离线）"
      pr_l3="- 可合并：未核（离线）"
      pr_l4="- 正文含 Closes #n：未核（离线）"
      pr_summary="未核（离线）"
    fi
  else
    pr_l1="- 状态：未核（离线）"
    pr_l2="- Draft：未核（离线）"
    pr_l3="- 可合并：未核（离线）"
    pr_l4="- 正文含 Closes #n：未核（离线）"
    pr_summary="未核（离线）"
  fi

  # ---- 2. 分支（未推送提交 / 工作区）----
  if [[ -n "$br" ]] && git show-ref --verify --quiet "refs/heads/$br"; then
    if git show-ref --verify --quiet "refs/remotes/origin/$br"; then
      unpushed="$(git rev-list --count "refs/remotes/origin/$br..refs/heads/$br" 2>/dev/null || echo "未核")"
    elif git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
      local up
      up="$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)"
      unpushed="$(git rev-list --count "$up..$br" 2>/dev/null || echo "未核")"
    else
      unpushed="未核（无远端追踪分支 origin/$br）"
    fi
  elif [[ -n "$br" ]] && git show-ref --verify --quiet "refs/remotes/origin/$br"; then
    unpushed="0（仅远端 ref，本地无同名分支）"
  else
    unpushed="未核（本地无分支 ${br:-—}）"
  fi
  if git rev-parse --git-dir >/dev/null 2>&1; then
    if [[ -z "$(git status --porcelain 2>/dev/null)" ]]; then ws="干净"; else ws="有未提交改动"; fi
  else
    ws="未核（非 git 仓）"
  fi
  branch_summary="当前分支 ${cur:-—} · 任务分支 ${br:-—} · 未推送提交 ${unpushed} · 工作区 ${ws}"

  # ---- 3. 归档（task-idx 删除 / task-archive 有行）----
  if [[ -r "$idx" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$idx"; then
      idx_state="仍存在 ${task} 行（未删除）"
    else
      idx_state="已删除 ${task} 行"
    fi
  else
    idx_state="未核（缺 task-idx.md）"
  fi
  if [[ -r "$arch" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$arch"; then
      arch_state="有归档行"
    else
      arch_state="缺归档行"
    fi
  else
    arch_state="未核（缺 task-archive.md）"
  fi
  archive_summary="task-idx：${idx_state} · task-archive：${arch_state}"

  # ---- 4. QA 门禁（解析 qa-verify.md 当前格式）----
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    qa_line="- 未核（任务目录不存在：${task}）"
    qa_summary="未核（任务目录不存在）"
  elif [[ ! -r "$dir/qa-verify.md" ]]; then
    qa_line="- 未核（缺 qa-verify.md）"
    qa_summary="未核（缺 qa-verify.md）"
  else
    local qaf="$dir/qa-verify.md" key vals exit_val
    declare -A qv=()
    for key in exit rc PASS SKIP DEGRADE NOTE FAIL; do
      vals="$(grep -oE "(^|[^A-Za-z0-9_])${key}=[0-9]+" "$qaf" 2>/dev/null | grep -oE '[0-9]+$' | awk '!s[$0]++' | paste -sd/ -)"
      qv[$key]="$vals"
    done
    exit_val="${qv[exit]:-${qv[rc]:-}}"
    if [[ -z "$exit_val" && -z "${qv[PASS]:-}" && -z "${qv[SKIP]:-}" && -z "${qv[DEGRADE]:-}" && -z "${qv[NOTE]:-}" && -z "${qv[FAIL]:-}" ]]; then
      qa_line="- 未核（qa-verify.md 无门禁数字）"
      qa_summary="未核（qa-verify.md 无门禁数字）"
    else
      qa_line="- exit=${exit_val:-未核} · PASS=${qv[PASS]:-未核} · SKIP=${qv[SKIP]:-未核} · DEGRADE=${qv[DEGRADE]:-未核} · NOTE=${qv[NOTE]:-未核}"
      qa_summary="exit=${exit_val:-未核} · PASS=${qv[PASS]:-未核} · SKIP=${qv[SKIP]:-未核} · DEGRADE=${qv[DEGRADE]:-未核} · NOTE=${qv[NOTE]:-未核}"
      [[ -n "${qv[FAIL]:-}" ]] && { qa_line="$qa_line · FAIL=${qv[FAIL]}"; qa_summary="$qa_summary · FAIL=${qv[FAIL]}"; }
    fi
  fi

  # ---- 5. AC 列表（prd.md §七 的 `- **ACn**`，宽松解析）----
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    ac_lines="- 未解析（任务目录不存在：${task}）"
  elif [[ ! -r "$dir/prd.md" ]]; then
    ac_lines="- 未解析（缺 prd.md）"
  else
    ac_lines="$(awk '
      function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
      /^##[[:space:]]*七/ { sec = 1; next }
      sec && /^##[[:space:]]/ { sec = 0 }
      sec && /^[[:space:]]*-[[:space:]]+\*\*AC[0-9A-Za-z]+\*\*/ {
        line = $0
        sub(/^[[:space:]]*-[[:space:]]+/, "", line)
        id = line; sub(/^\*\*/, "", id); sub(/\*\*.*/, "", id)
        body = line; sub(/^\*\*[^*]+\*\*/, "", body); sub(/^[[:space:]：:]+/, "", body)
        printf "- %s：%s\n", id, trim(body)
      }
    ' "$dir/prd.md" 2>/dev/null || true)"
    if [[ -z "$ac_lines" ]]; then ac_lines="- 未解析"; fi
  fi
  ac_draft="$(printf '%s\n' "$ac_lines" | sed 's/^- /  - /')"

  # ---- 6. 用量（读任务目录 token-usage.json；不存在 ⇒ 无记录）----
  if [[ -z "$dir" || ! -d "$dir" || ! -f "$dir/token-usage.json" ]]; then
    usage_summary="无记录"
  elif ! command -v node >/dev/null 2>&1; then
    usage_summary="未核（缺 node，无法解析 token-usage.json）"
  else
    local uout
    if uout="$(node -e '
      const fs = require("node:fs");
      let j;
      try { j = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); } catch (e) { process.exit(2); }
      const t = j && j.total;
      if (!t || typeof t !== "object" || typeof t.cost !== "number" || !Number.isFinite(t.cost)) process.exit(3);
      const num = (k) => (typeof t[k] === "number" && Number.isFinite(t[k]) ? t[k] : 0);
      const calls = num("calls");
      const tokens = num("input") + num("output") + num("cacheRead") + num("cacheWrite");
      process.stdout.write(`calls=${calls} · token=${tokens} · cost=${t.cost.toFixed(6)} USD`);
    ' "$dir/token-usage.json" 2>/dev/null)"; then
      usage_summary="$uout"
    else
      usage_summary="未核（token-usage.json 无法解析）"
    fi
  fi

  # ---- 输出（固定 7 节）----
  printf '工作台 · 验收汇总 · %s\n' "$task"
  printf '\n== PR ==\n'
  printf '%s\n%s\n%s\n%s\n' "$pr_l1" "$pr_l2" "$pr_l3" "$pr_l4"
  printf '\n== 分支 ==\n'
  printf -- '- 当前分支：%s\n' "${cur:-—}"
  printf -- '- 任务分支：%s\n' "${br:-—}"
  printf -- '- 未推送提交：%s\n' "$unpushed"
  printf -- '- 工作区：%s\n' "$ws"
  printf '\n== 归档 ==\n'
  printf -- '- task-idx：%s\n' "$idx_state"
  printf -- '- task-archive：%s\n' "$arch_state"
  printf '\n== QA 门禁 ==\n'
  printf '%s\n' "$qa_line"
  printf '\n== AC 列表 ==\n'
  printf '%s\n' "$ac_lines"
  printf '\n== 用量 ==\n'
  printf -- '- %s\n' "$usage_summary"
  printf '\n== 验收评论草稿 ==\n'
  printf '验收汇总草稿 · %s\n' "$task"
  printf -- '- PR：%s\n' "$pr_summary"
  printf -- '- 分支：%s\n' "$branch_summary"
  printf -- '- 归档：%s\n' "$archive_summary"
  printf -- '- QA 门禁：%s\n' "$qa_summary"
  printf -- '- 用量：%s\n' "$usage_summary"
  printf -- '- AC（仅列事实，是否满足由 PM 人工判定）：\n'
  printf '%s\n' "$ac_draft"
  return 0
}

# ---------------------------------------------------------------------------
# stale：本地台账/任务/分支 + 在线 gh 巡检（只报告候选修补项，只读）
workbench_stale() {
  local root idx arch
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  local -a findings=() online_lines=()
  printf '工作台 · 生命周期巡检\n'
  if [[ ! -r "$idx" ]]; then
    printf '\n== 本地巡检 ==\n- 未核（缺 task-idx.md：%s）\n' "$idx"
    printf '\n== 在线复核 ==\n- 未核（离线）\n'
    return 0
  fi
  local active_out arch_out
  if ! active_out="$(tasks_index_parse "$idx" 2>/dev/null)"; then
    printf '\n== 本地巡检 ==\n- 未核（task-idx.md 解析失败：%s）\n' "$idx"
    printf '\n== 在线复核 ==\n- 未核（离线）\n'
    return 0
  fi
  arch_out="$(tasks_index_parse_archive "$arch" 2>/dev/null || true)"
  declare -A A_STATUS=() A_PATH=() A_BRANCH=() ARCH_STATUS=() ARCH_PATH=()
  local type line id st owner br path d
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ "$type" == "T" ]] || continue
    A_STATUS[$id]="$st"; A_PATH[$id]="$path"; A_BRANCH[$id]="$br"
  done <<< "$active_out"
  while IFS=$'\t' read -r type line id st d path; do
    [[ "$type" == "T" ]] || continue
    ARCH_STATUS[$id]="$st"; ARCH_PATH[$id]="$path"
  done <<< "$arch_out"

  local base git_ok=1
  git rev-parse --git-dir >/dev/null 2>&1 || git_ok=0
  base="$(tasks_base_ref 2>/dev/null || true)"

  # 1) active 任务：残留已归档 / 归档缺行 / 任务目录产物 / live 分支证据
  local -a active_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && active_ids+=("$id")
  done <<< "$(printf '%s\n' "${!A_STATUS[@]}" | LC_ALL=C sort)"
  for id in "${active_ids[@]}"; do
    st="${A_STATUS[$id]}"
    if [[ -n "${ARCH_STATUS[$id]:-}" ]]; then
      findings+=("${id}"$'\t'"task-idx 残留已归档行（${idx}）")
    fi
    case "$st" in
      已合并|已发布|已关闭)
        if [[ -z "${ARCH_STATUS[$id]:-}" ]]; then
          findings+=("${id}"$'\t'"归档缺行（${arch} 无 ${id}）")
        fi ;;
    esac
    d="$root/${A_PATH[$id]%/}"
    if [[ ! -d "$d" ]]; then
      findings+=("${id}"$'\t'"任务目录缺失（${d}）")
    else
      [[ -f "$d/kickoff.md" ]] || findings+=("${id}"$'\t'"任务目录缺 kickoff.md（${d}）")
      [[ -f "$d/prd.md" ]] || findings+=("${id}"$'\t'"任务目录缺 prd.md（${d}）")
      [[ -f "$d/qa-verify.md" ]] || findings+=("${id}"$'\t'"任务目录缺 qa-verify.md（${d}）")
    fi
    if [[ "$st" == "进行中" || "$st" == "待验收" ]]; then
      br="${A_BRANCH[$id]}"
      if [[ -z "$br" || "$br" == "—" ]]; then
        findings+=("${id}"$'\t'"分支列为 —（${st} 任务缺分支）")
      elif (( git_ok == 0 )); then
        findings+=("${id}"$'\t'"未核（非 git 仓，无法核对分支 ${br}）")
      else
        if ! git show-ref --verify --quiet "refs/heads/$br" && ! git show-ref --verify --quiet "refs/remotes/origin/$br"; then
          findings+=("${id}"$'\t'"分支缺失（${br}）")
        else
          local ev kind tip ahead unpushed last
          ev="$(tasks_ref_evidence "$br" "$base")"
          IFS=$'\x1f' read -r kind tip ahead unpushed last <<< "$ev"
          if [[ "$kind" == "local" ]]; then
            findings+=("${id}"$'\t'"远端无分支 origin/${br}（仅本地）")
          fi
          if [[ -n "$ahead" && "$ahead" == "0" ]]; then
            findings+=("${id}"$'\t'"分支 0 提交（${br}）")
          fi
        fi
      fi
    fi
  done

  # 2) 归档行：目录缺失 / active 重复（残留已由上段报）
  local -a arch_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && arch_ids+=("$id")
  done <<< "$(printf '%s\n' "${!ARCH_STATUS[@]}" | LC_ALL=C sort)"
  for id in "${arch_ids[@]}"; do
    d="$root/${ARCH_PATH[$id]%/}"
    if [[ ! -d "$d" && -z "${A_PATH[$id]:-}" ]]; then
      findings+=("${id}"$'\t'"归档目录缺失（${d}）")
    fi
  done

  # 3) 目录未登记（tasks/T*-*/ 但不在 active/archive）
  local active_paths arch_paths rel relid
  active_paths="$(for k in "${!A_PATH[@]}"; do printf '%s/\n' "${A_PATH[$k]%/}"; done | LC_ALL=C sort)"
  arch_paths="$(for k in "${!ARCH_PATH[@]}"; do printf '%s/\n' "${ARCH_PATH[$k]%/}"; done | LC_ALL=C sort)"
  shopt -s nullglob
  for d in "$root"/tasks/T*/; do
    [[ -d "$d" ]] || continue
    rel="${d#"$root"/}"; rel="${rel%/}/"
    if ! grep -qxF -- "$rel" <<< "$active_paths" && ! grep -qxF -- "$rel" <<< "$arch_paths"; then
      relid="${rel#tasks/}"; relid="${relid%%-*}"
      findings+=("${relid}"$'\t'"任务目录未在 task-idx/task-archive 登记（${rel}）")
    fi
  done
  shopt -u nullglob

  # 输出本地（确定性排序）
  printf '\n== 本地巡检 ==\n'
  if (( ${#findings[@]} == 0 )); then
    printf -- '- 无残留\n'
  else
    while IFS=$'\t' read -r id path; do
      [[ -n "$id" ]] || continue
      printf -- '- %s · %s\n' "$id" "$path"
    done < <(printf '%s\n' "${findings[@]}" | LC_ALL=C sort)
  fi

  # 4) 在线复核：已合并/已发布的 active 与 archive 任务
  local -A MERGED=()
  for id in "${active_ids[@]}"; do
    case "${A_STATUS[$id]}" in 已合并|已发布) MERGED[$id]=1 ;; esac
  done
  for id in "${arch_ids[@]}"; do
    case "${ARCH_STATUS[$id]:-}" in 已合并|已发布) MERGED[$id]=1 ;; esac
  done
  local -a merged_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && merged_ids+=("$id")
  done <<< "$(printf '%s\n' "${!MERGED[@]}" | LC_ALL=C sort)"

  local gh_ok=1
  workbench_gh_ok || gh_ok=0
  local gh_broken=0
  if (( ${#merged_ids[@]} == 0 )); then
    online_lines+=("无需在线复核（0 个已合并任务）")
  elif (( gh_ok == 0 )); then
    online_lines+=("未核（离线）")
  else
    for id in "${merged_ids[@]}"; do
      local issue='' br='' raw state pr_raw pr_fields pr_num pr_has
      issue="$(workbench_task_issue "$id" 2>/dev/null || true)"
      br="$(workbench_task_branch "$id" 2>/dev/null || true)"
      # gh 已判定不可用（失败/不可解析）时不再调用，但后续每个已合并任务都要点名未核，禁止静默跳过
      if (( gh_broken )); then
        if [[ -n "$issue" ]]; then
          online_lines+=("${id} · Issue #${issue}：未核（离线）")
        else
          online_lines+=("${id} · Issue：未核（离线）")
        fi
        if [[ -n "$br" ]]; then
          online_lines+=("${id} · PR（${br}）：未核（离线）")
        else
          online_lines+=("${id} · PR：未核（离线）")
        fi
        continue
      fi
      if [[ -n "$issue" ]]; then
        if ! raw="$(workbench_gh issue view "$issue" --json state,number 2>/dev/null)" || [[ -z "$raw" ]]; then
          online_lines+=("${id} · Issue #${issue}：未核（离线）")
          gh_broken=1
        else
          state="$(printf '%s\n' "$raw" | node -e '
            let s=""; try { s=require("node:fs").readFileSync(0,"utf8"); } catch (e) {}
            let j; try { j=JSON.parse(s); } catch (e) { process.exit(2); }
            process.stdout.write(String(j.state || "").toUpperCase());
          ' 2>/dev/null)" || state=""
          if [[ -z "$state" ]]; then
            online_lines+=("${id} · Issue #${issue}：未核（gh 返回不可解析）")
            gh_broken=1
          elif [[ "$state" == "OPEN" ]]; then
            online_lines+=("${id} · Issue #${issue} 仍 Open（已合并任务）")
          fi
        fi
      else
        online_lines+=("${id} · Issue：未核（未找到 Issue 编号）")
      fi
      if (( gh_broken )); then
        if [[ -n "$br" ]]; then
          online_lines+=("${id} · PR（${br}）：未核（离线）")
        else
          online_lines+=("${id} · PR：未核（离线）")
        fi
        continue
      fi
      if [[ -z "$br" ]]; then
        online_lines+=("${id} · PR：未核（未找到任务分支）")
      else
        if ! pr_raw="$(workbench_gh pr view "$br" --json number,body,state 2>/dev/null)" || [[ -z "$pr_raw" ]]; then
          online_lines+=("${id} · PR（${br}）：未核（离线）")
          gh_broken=1
        else
          pr_fields="$(printf '%s\n' "$pr_raw" | WB_ISSUE="$issue" node -e '
            let s=""; try { s=require("node:fs").readFileSync(0,"utf8"); } catch (e) {}
            let j; try { j=JSON.parse(s); } catch (e) { process.exit(2); }
            const body = typeof j.body === "string" ? j.body : "";
            const iss = process.env.WB_ISSUE || "";
            const re = iss ? new RegExp("Closes\\s+#" + iss + "(?![0-9])", "i") : /Closes\s+#[0-9]+/i;
            process.stdout.write([j.number === undefined ? "?" : j.number, re.test(body) ? "是" : "否"].join("\x1f"));
          ' 2>/dev/null)" || pr_fields=""
          if [[ -z "$pr_fields" ]]; then
            online_lines+=("${id} · PR（${br}）：未核（gh 返回不可解析）")
            gh_broken=1
          else
            IFS=$'\x1f' read -r pr_num pr_has <<< "$pr_fields"
            if [[ "$pr_has" != "是" ]]; then
              if [[ -n "$issue" ]]; then
                online_lines+=("${id} · PR #${pr_num} 正文缺 Closes #${issue}")
              else
                online_lines+=("${id} · PR #${pr_num} 正文缺 Closes")
              fi
            fi
          fi
        fi
      fi
    done
  fi

  printf '\n== 在线复核 ==\n'
  local ol
  while IFS= read -r ol; do
    [[ -n "$ol" ]] || continue
    printf -- '- %s\n' "$ol"
  done <<< "$(printf '%s\n' "${online_lines[@]}" | LC_ALL=C sort)"
  return 0
}

# ---------------------------------------------------------------------------
# 入口：workbench <acceptance|stale> [任务号]
cmd_workbench() { # [<子模式>] [<任务号>] [多余参数...]
  local sub="${1:-}" arg="${2:-}" extra="${3:-}" extra2="${4:-}"
  case "$sub" in
    acceptance)
      if [[ -n "$extra" || -n "$extra2" ]]; then
        printf '[fleet] workbench acceptance 只接受一个任务号：nao-fleet.sh workbench acceptance <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      if [[ -z "$arg" ]]; then
        printf '[fleet] workbench acceptance 需要任务号：nao-fleet.sh workbench acceptance <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      if [[ ! "$arg" =~ ^[A-Za-z0-9_-]+$ ]]; then
        printf '[fleet] workbench acceptance 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$arg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      workbench_acceptance "$arg"
      return $? ;;
    stale)
      if [[ -n "$arg" || -n "$extra" || -n "$extra2" ]]; then
        printf '[fleet] workbench stale 不接受参数：nao-fleet.sh workbench stale（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      workbench_stale
      return $? ;;
    "")
      printf '[fleet] workbench 需要子模式：acceptance <任务号> | stale（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
      return 2 ;;
    *)
      printf '[fleet] 未知 workbench 子模式：%s（可用：acceptance <任务号> / stale；%s）\n' "$sub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
      return 2 ;;
  esac
}
