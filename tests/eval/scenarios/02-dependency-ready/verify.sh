set -uo pipefail
grep -q 'T1 · a task.*无阻塞' "$EVAL_EVIDENCE" || exit 1
grep -q 'T2 · b task.*阻塞: T1(待开工)' "$EVAL_EVIDENCE" || exit 1
