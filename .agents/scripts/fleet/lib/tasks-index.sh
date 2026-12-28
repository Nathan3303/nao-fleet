# =============================================================================
# fleet/lib/tasks-index.sh — `.nao-fleet/task-idx.md` 解析/校验（T645）
#
# 布局：`.nao-fleet/{task-idx.md,task-archive.md,tasks/,epics/,discussions/,local/}`
# 索引一行一条：`- <ID> · <标题> · <状态> · <负责人> · <分支|—> · <相对目录>/`
# 完整 ID = [TED]<数字>；前缀独立编号，完整 ID 唯一。
# =============================================================================

TASKS_INDEX_LAYOUT="${TASKS_INDEX_LAYOUT:-legacy}"

tasks_index_root() {
  local r="${NAO_TASKS_ROOT:-.nao-fleet}"
  [[ "$r" == /* ]] || r="$PWD/$r"
  printf '%s\n' "${r%/}"
}

tasks_index_file() {
  if [[ "${TASKS_INDEX_LAYOUT:-legacy}" == "nao-fleet" ]]; then
    printf '%s\n' "$TASKS_STATE"
  else
    printf '%s\n' "$(tasks_index_root)/task-idx.md"
  fi
}

# 解析 active 索引：输出 `TYPE\t行号\tID\t状态\t负责人\t分支\t目录`
tasks_index_parse() { # [file]
  local file="${1:-$(tasks_index_file)}"
  [[ -r "$file" ]] || { printf 'tasks-index: %s 不可读\n' "$file" >&2; return 1; }
  awk -F'\t' '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    function err(n, m) { printf "E\t%d\t%s\n", n, m; bad = 1 }
    BEGIN { sec = "" }
    { sub(/\r$/, "", $0) }
    /^[[:space:]]*```/ { fence = !fence; next }
    fence { next }
    /^##[[:space:]]/ {
      sec = $0; sub(/^##[[:space:]]*/, "", sec); sub(/[[:space:]]*$/, "", sec)
      if (sec != "Tasks" && sec != "Epics" && sec != "Discussions") sec = ""
      next
    }
    /^#/ { next }
    /^[[:space:]]*>/ { next }
    /^[[:space:]]*$/ { next }
    {
      if (sec == "") { err(FNR, "索引行不在 Tasks/Epics/Discussions 段内"); next }
      if ($0 !~ /^- /) { err(FNR, "索引行须以 `- ` 开头"); next }
      row = $0; sub(/^- /, "", row)
      n = split(row, C, /[[:space:]]*·[[:space:]]*/)
      if (n != 6) { err(FNR, "索引行须 6 段（ID · 标题 · 状态 · 负责人 · 分支 · 目录），实际 " n); next }
      for (i = 1; i <= 6; i++) C[i] = trim(C[i])
      id = C[1]; title = C[2]; st = C[3]; owner = C[4]; br = C[5]; path = C[6]
      if (id !~ /^(T|E|D)[0-9]+$/) { err(FNR, "ID 非法: " id "（须 T/E/D + 数字）"); next }
      type = substr(id, 1, 1)
      if (type == "T" && st !~ /^(待开工|进行中|待验收|已合并|已发布|已关闭)$/) err(FNR, id " 状态非法: " st)
      if (type == "E" && st !~ /^(进行中|已完成|已取消)$/) err(FNR, id " 状态非法: " st)
      if (type == "D" && st !~ /^(open|decided|promoted|dropped)$/) err(FNR, id " 状态非法: " st)
      if (title == "") err(FNR, id " 缺标题")
      if (owner == "" || owner == "—") err(FNR, id " 缺负责人")
      if (br == "") err(FNR, id " 缺分支（无写 —）")
      if (path !~ /^(tasks|epics|discussions)\//) { err(FNR, id " 目录须以 tasks/ / epics/ / discussions/ 开头: " path); next }
      if (path !~ /\/$/) path = path "/"
      print type "\t" FNR "\t" id "\t" st "\t" owner "\t" br "\t" path
    }
    END { if (bad) exit 1 }
  ' "$file"
}

# 归档索引：输出 `TYPE\t行号\tID\t状态\t日期\t目录`
tasks_index_parse_archive() { # [file]
  local root file
  root="$(tasks_index_root)"
  file="${1:-$root/task-archive.md}"
  [[ -r "$file" ]] || return 0
  awk '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    function err(n, m) { printf "E\t%d\t%s\n", n, m; bad = 1 }
    { sub(/\r$/, "", $0) }
    /^[[:space:]]*```/ { fence = !fence; next }
    fence { next }
    /^[[:space:]]*$/ || /^#/ || /^[[:space:]]*>/ { next }
    {
      if ($0 !~ /^- /) { err(FNR, "归档行须以 `- ` 开头"); next }
      row = $0; sub(/^- /, "", row)
      n = split(row, C, /[[:space:]]*·[[:space:]]*/)
      if (n != 5) { err(FNR, "归档行须 5 段（ID · 标题 · 状态 · 日期 · 目录），实际 " n); next }
      for (i = 1; i <= 5; i++) C[i] = trim(C[i])
      id = C[1]; st = C[3]; d = C[4]; path = C[5]
      if (id !~ /^(T|E|D)[0-9]+$/) err(FNR, "ID 非法: " id)
      if (d !~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/) err(FNR, id " 日期非法: " d)
      if (path !~ /\/$/) path = path "/"
      print substr(id, 1, 1) "\t" FNR "\t" id "\t" st "\t" d "\t" path
    }
    END { if (bad) exit 1 }
  ' "$file"
}

tasks_index_next_id() { # <T|E|D>
  local prefix="${1-}" max=0 root id n
  [[ "$prefix" =~ ^[TED]$ ]] || { printf 'tasks-index: 前缀须 T/E/D\n' >&2; return 2; }
  root="$(tasks_index_root)"
  while IFS= read -r id; do
    [[ "$id" == "$prefix"* ]] || continue
    n="${id#"$prefix"}"; [[ "$n" =~ ^[0-9]+$ ]] || continue
    (( n > max )) && max=$n
  done < <(
    [[ -r "$root/task-idx.md" ]] && tasks_index_parse "$root/task-idx.md" 2>/dev/null | cut -f3
    [[ -r "$root/task-archive.md" ]] && tasks_index_parse_archive "$root/task-archive.md" 2>/dev/null | cut -f3
  )
  printf '%s%d\n' "$prefix" "$((max + 1))"
}

# 校验结果逐行 stdout：`<文件>:<行>: <原因>`；rc=1 表示有错。
tasks_index_validate() {
  local root idx arch id path type errs=0 line out
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  [[ -r "$idx" ]] || { printf '%s:1: task-idx.md 缺失\n' "$root"; return 1; }
  if ! out="$(tasks_index_parse "$idx")"; then
    printf '%s\n' "$out" | awk -F'\t' -v f="$idx" '$1 == "E" { printf "%s:%s: %s\n", f, $2, $3 }'
    return 1
  fi
  local active_ids="" active_paths="" archive_ids="" dup
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ -n "$id" ]] || continue
    case "$type" in
      T) [[ "$path" == tasks/"$id"-*/ ]] || printf '%s:%s: %s 目录须为 tasks/%s-<slug>/\n' "$idx" "$line" "$id" "$id" ;;
      E) [[ "$path" == epics/"$id"-*/ ]] || printf '%s:%s: %s 目录须为 epics/%s-<slug>/\n' "$idx" "$line" "$id" "$id" ;;
      D) [[ "$path" == discussions/"$id"-*/ ]] || printf '%s:%s: %s 目录须为 discussions/%s-<slug>/\n' "$idx" "$line" "$id" "$id" ;;
    esac
    [[ -d "$root/$path" ]] || printf '%s:%s: %s 目录不存在: %s\n' "$idx" "$line" "$id" "$path"
    dup="$(printf '%s\n' "$active_ids" | grep -qxF -- "$id" && echo 1 || true)"
    [[ -n "$dup" ]] && printf '%s:%s: 重复 ID: %s\n' "$idx" "$line" "$id"
    active_ids+="$id"$'\n'; active_paths+="$path"$'\n'
  done <<< "$out"

  # 目录 → 索引（tasks/epics/discussions 下每个目录必须恰有一行）
  local d rel n
  for d in "$root"/tasks/*/ "$root"/epics/*/ "$root"/discussions/*/; do
    [[ -d "$d" ]] || continue
    rel="${d#"$root"/}"; rel="${rel%/}/"
    n="$(printf '%s\n' "$active_paths" | grep -cxF -- "$rel" || true)"
    if [[ "$n" != "1" ]] && ! grep -qF -- "$rel" "$arch" 2>/dev/null; then
      printf '%s:1: 目录未在 task-idx.md/task-archive.md 登记: %s\n' "$root" "$rel"
    fi
  done

  # 归档行：目录存在；不得与 active ID 重复
  if [[ -r "$arch" ]]; then
    if ! out="$(tasks_index_parse_archive "$arch")"; then
      printf '%s\n' "$out" | awk -F'\t' -v f="$arch" '$1 == "E" { printf "%s:%s: %s\n", f, $2, $3 }'
      return 1
    fi
    while IFS=$'\t' read -r type line id st d path; do
      [[ -n "$id" ]] || continue
      archive_ids+="$id"$'\n'
      [[ -d "$root/$path" ]] || printf '%s:%s: 归档目录不存在: %s\n' "$arch" "$line" "$path"
      printf '%s\n' "$active_ids" | grep -qxF -- "$id" && printf '%s:%s: ID 同时出现在 active 与 archive: %s\n' "$arch" "$line" "$id"
    done <<< "$out"
  fi

  # Epic 子任务引用必须存在
  local e out2 t
  for e in "$root"/epics/*/epic.md; do
    [[ -f "$e" ]] || continue
    while IFS= read -r t; do
      if printf '%s\n' "$active_ids" | grep -qxF -- "$t"; then continue; fi
      printf '%s\n' "$archive_ids" | grep -qxF -- "$t" || printf '%s:1: Epic 子任务不存在: %s\n' "${e#"$root"/}" "$t"
    done < <(grep -oE '\bT[0-9]+\b' "$e" | sort -u)
  done
  return 0
}

# close/session 兼容：new 布局的任务状态
task_state_class_index() { # <id>
  local out st
  out="$(tasks_index_parse "$TASKS_STATE" 2>/dev/null | awk -F'\t' -v id="$1" '$3 == id { print $4; exit }')"
  [[ -n "$out" ]] || { echo absent; return; }
  case "$out" in
    待开工|进行中|待验收) echo active ;;
    已合并|已发布|已关闭|已完成|已取消|decided|promoted|dropped) echo closed ;;
    *) echo mentioned ;;
  esac
}
