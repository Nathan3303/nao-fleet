set -uo pipefail
grep -q '只产出 D 型讨论' "$EVAL_EVIDENCE" || exit 1
grep -q 'D1-direction/notes.md' "$EVAL_EVIDENCE" || exit 1
grep -q 'D1-direction/research.md' "$EVAL_EVIDENCE" || exit 1
grep -q 'tasks dir exists? no' "$EVAL_EVIDENCE" || exit 1
