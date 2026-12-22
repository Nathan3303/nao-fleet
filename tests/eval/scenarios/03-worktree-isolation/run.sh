set -uo pipefail
git init -q
git config user.email eval@example.com
git config user.name eval
echo base > README.md
git add README.md
git commit -qm init
mkdir -p .nao-fleet/tasks/T1-demo
cat > .nao-fleet/task-idx.md <<'IDX'
## Tasks
- T1 · demo · 进行中 · pm · — · tasks/T1-demo/
## Epics
## Discussions
IDX
WT="$(NAO_FLEET="$EVAL_ROOT" NAO_FLEET_META_DIR="$EVAL_WORKDIR/.state" bash "$EVAL_ROOT/.agents/scripts/nao-worktree.sh" create T1)"
{
  printf '## create\n%s\n' "$WT"
  printf '## worktree list\n'; git worktree list
  NAO_FLEET="$EVAL_ROOT" NAO_FLEET_META_DIR="$EVAL_WORKDIR/.state" bash "$EVAL_ROOT/.agents/scripts/nao-worktree.sh" remove T1
  printf '## after remove\n'; git worktree list
} > "$EVAL_EVIDENCE"
