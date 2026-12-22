set -uo pipefail
mkdir -p .nao-fleet/tasks/T1-a .nao-fleet/tasks/T2-b
cat > .nao-fleet/task-idx.md <<'IDX'
## Tasks
- T1 · a task · 待开工 · pm · — · tasks/T1-a/
- T2 · b task · 待开工 · pm · — · tasks/T2-b/
## Epics
## Discussions
IDX
printf -- '- blocked-by: T1\n' > .nao-fleet/tasks/T2-b/deps.md
{
  printf '## ready\n'; NAO_FLEET="$EVAL_ROOT" bash "$EVAL_ROOT/.agents/scripts/nao-fleet.sh" tasks ready
  printf '## blocked\n'; NAO_FLEET="$EVAL_ROOT" bash "$EVAL_ROOT/.agents/scripts/nao-fleet.sh" tasks blocked
} > "$EVAL_EVIDENCE"
