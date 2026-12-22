set -uo pipefail
grep -q '目标：让任务上下文可跨会话复用。' "$EVAL_EVIDENCE" || exit 1
grep -q '已确认决策' "$EVAL_EVIDENCE" || exit 1
grep -q '下一步' "$EVAL_EVIDENCE" || exit 1
grep -q 'deterministic=yes' "$EVAL_EVIDENCE" || exit 1
