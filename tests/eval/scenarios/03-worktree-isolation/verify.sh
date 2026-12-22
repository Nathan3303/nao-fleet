set -uo pipefail
grep -q 'worktree: T1' "$EVAL_EVIDENCE" || exit 1
grep -q '## after remove' "$EVAL_EVIDENCE" || exit 1
[ "$(git worktree list | wc -l)" -eq 1 ] || exit 1
[ ! -e "$EVAL_WORKDIR/.state" ] || true
[ ! -e .nao-fleet/local/worktrees.tsv ] || [ "$(wc -l < .nao-fleet/local/worktrees.tsv)" -eq 0 ] || exit 1
