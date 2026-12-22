set -uo pipefail
mkdir -p .nao-fleet/tasks/T1-demo
cat > .nao-fleet/task-idx.md <<'IDX'
## Tasks
- T1 · demo task · 待开工 · pm · — · tasks/T1-demo/
## Epics
## Discussions
IDX
cat > .nao-fleet/tasks/T1-demo/kickoff.md <<'K'
# 开工确认卡 · T1
| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | 让任务上下文可跨会话复用。 |
K
cat > .nao-fleet/tasks/T1-demo/prd.md <<'P'
# PRD · demo（T1）
## 七、AC
- AC1: brief 可复现。
P
cat > .nao-fleet/tasks/T1-demo/brief.md <<'B'
## 已确认决策
- 任务上下文持久化在任务目录。
## 未决问题
- 无
## 下一步
- 交给下一个会话继续。
B
{
  printf '## command: tasks brief T1\n'
  NAO_FLEET="$EVAL_ROOT" bash "$EVAL_ROOT/.agents/scripts/nao-fleet.sh" tasks brief T1
  printf '\n## repeat diff\n'
  OUT1="$(NAO_FLEET="$EVAL_ROOT" bash "$EVAL_ROOT/.agents/scripts/nao-fleet.sh" tasks brief T1)"
  OUT2="$(NAO_FLEET="$EVAL_ROOT" bash "$EVAL_ROOT/.agents/scripts/nao-fleet.sh" tasks brief T1)"
  diff <(printf '%s\n' "$OUT1") <(printf '%s\n' "$OUT2") && echo "deterministic=yes"
} > "$EVAL_EVIDENCE"
