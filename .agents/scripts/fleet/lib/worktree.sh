# =============================================================================
# fleet/lib/worktree.sh — 任务工作区（T647）
#
# 本地 sidecar：`.nao-fleet/local/worktrees.tsv`（gitignored）
#   列：task<TAB>path<TAB>branch<TAB>base<TAB>created
# worktree 路径默认：$NAO_FLEET_META_DIR/nao-fleet/worktrees/<repo-key>/<task>
# =============================================================================

worktree_sidecar() { printf '%s\n' "$PWD/.nao-fleet/local/worktrees.tsv"; }
worktree_meta_root() {
  local root="${NAO_FLEET_META_DIR:-$HOME/.local/state}/nao-fleet/worktrees"
  printf '%s\n' "${root%/}/$(place_key_label "$PWD")"
}
worktree_task_record() { # <task>
  local f; f="$(worktree_sidecar)"
  [[ -r "$f" ]] || return 1
  awk -F'\t' -v t="$1" '$1 == t { print; exit }' "$f"
}
worktree_task_path() { # <task> → path（存在且是目录）
  local rec path
  rec="$(worktree_task_record "$1")" || return 1
  IFS=$'\t' read -r _ path _ _ _ <<< "$rec"
  [[ -n "$path" && -d "$path" ]] || return 1
  printf '%s\n' "$path"
}
worktree_task_branch() { # <task> → branch
  local rec
  rec="$(worktree_task_record "$1")" || return 1
  IFS=$'\t' read -r _ _ branch _ _ <<< "$rec"
  printf '%s\n' "$branch"
}
worktree_record_add() { # <task> <path> <branch> <base>
  local f; f="$(worktree_sidecar)"
  mkdir -p "$(dirname "$f")"
  [[ -f "$f" ]] || : > "$f"
  [[ -n "$(worktree_task_record "$1" 2>/dev/null || true)" ]] && { printf 'worktree: 任务已有记录: %s\n' "$1" >&2; return 1; }
  printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$(date -Iseconds)" >> "$f"
}
worktree_record_del() { # <task>
  local f tmp; f="$(worktree_sidecar)"
  [[ -r "$f" ]] || return 0
  tmp="$(mktemp)"
  awk -F'\t' -v t="$1" '$1 != t' "$f" > "$tmp" && mv "$tmp" "$f"
}
