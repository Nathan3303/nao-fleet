#!/usr/bin/env bash
# =============================================================================
# nao-worktree.sh — 任务工作区命令（T647）
#
# 用法：
#   nao-worktree.sh create <T号> [--base <ref>] [--branch <名>]
#   nao-worktree.sh list
#   nao-worktree.sh path <T号>
#   nao-worktree.sh remove <T号> [--force]
#
# 边界：只做 git worktree + 本地 sidecar；不建会话、不联网。ensure --task 自动读 path。
# =============================================================================
set -uo pipefail
SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SELF_DIR/fleet/lib/core.sh"
source "$SELF_DIR/fleet/lib/tasks-index.sh"
source "$SELF_DIR/fleet/lib/manifest.sh"
source "$SELF_DIR/fleet/lib/worktree.sh"

cmd="${1:-}"; shift || true

task_index_path() { # <task> → tasks/T.../（索引路径）
  tasks_index_parse "$(tasks_index_file)" | awk -F'\t' -v t="$1" '$1 == "T" && $3 == t { print $7; exit }'
}

case "$cmd" in
  create)
    task="${1:-}"; shift || true
    base=""; branch=""
    while (( $# )); do
      case "$1" in
        --base) base="${2:-}"; shift 2 ;;
        --branch) branch="${2:-}"; shift 2 ;;
        *) die "worktree create: 未知参数 $1" ;;
      esac
    done
    [[ -n "$task" ]] || die "用法: nao-worktree.sh create <T号> [--base <ref>] [--branch <名>]"
    idx_path="$(task_index_path "$task")"
    [[ -n "$idx_path" ]] || die "worktree: 任务不在 task-idx.md: $task"
    slug="${idx_path#tasks/"$task"-}"; slug="${slug%/}"
    [[ -n "$branch" ]] || branch="feat/${task#T}-${slug}"
    [[ -n "$base" ]] || {
      if git show-ref --verify --quiet refs/remotes/origin/main; then base=origin/main
      elif git show-ref --verify --quiet refs/heads/main; then base=main
      else base=HEAD; fi
    }
    path="$(worktree_meta_root)/$task"
    [[ ! -e "$path" ]] || die "worktree: 目标路径已存在: $path"
    git rev-parse --git-dir >/dev/null 2>&1 || die "worktree: 当前目录不是 git 仓库"
    git worktree add -b "$branch" "$path" "$base" || die "worktree: git worktree add 失败（分支已存在 / base 无效？）"
    worktree_record_add "$task" "$path" "$branch" "$base" || die "worktree: sidecar 写入失败: $path"
    printf 'worktree: %s → %s（%s）\n' "$task" "$path" "$branch"
    ;;
  list)
    f="$(worktree_sidecar)"
    if [[ ! -r "$f" ]]; then
      printf 'worktree: 无记录（%s）\n' "$f"; exit 0
    fi
    while IFS=$'\t' read -r task path branch base created; do
      [[ -n "$task" ]] || continue
      ok="missing"; [[ -d "$path" ]] && ok="ok"
      printf '%s · %s · %s · %s · %s\n' "$task" "$ok" "$branch" "$created" "$path"
    done < "$f"
    ;;
  path)
    task="${1:-}"; [[ -n "$task" ]] || die "用法: nao-worktree.sh path <T号>"
    worktree_task_path "$task" || die "worktree: 任务无可用 worktree: $task"
    ;;
  remove)
    task="${1:-}"; shift || true
    force=false; [[ "${1:-}" == "--force" ]] && force=true
    path="$(worktree_task_path "$task")" || die "worktree: 任务无可用 worktree: $task"
    if $force; then git worktree remove --force "$path"; else git worktree remove "$path"; fi \
      || die "worktree: 删除失败（有未提交改动/未跟踪文件？用 --force 明确删除）"
    worktree_record_del "$task"
    printf 'worktree: 已移除 %s（%s）\n' "$task" "$path"
    ;;
  *)
    die "用法: nao-worktree.sh create|list|path|remove ..."
    ;;
esac
