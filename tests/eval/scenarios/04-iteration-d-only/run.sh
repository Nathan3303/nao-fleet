set -uo pipefail
mkdir -p .nao-fleet/discussions/D1-direction
cat > .nao-fleet/discussions/D1-direction/notes.md <<'MD'
# 讨论 · 方向探索

- 编号：D1
- 状态：decided
- 关联：无
- promoted-to：—

## 结论

只产出 D，不改代码。
MD
cat > .nao-fleet/discussions/D1-direction/research.md <<'MD'
# 调研

- 选项 A / B 对比
- 风险与建议
MD
{
  printf '## tasks workflow iteration\n'
  NAO_FLEET="$EVAL_ROOT" bash "$EVAL_ROOT/.agents/scripts/nao-fleet.sh" tasks workflow iteration
  printf '## files\n'
  find .nao-fleet -type f | sort
  printf '## tasks dir exists? '
  [[ -d .nao-fleet/tasks ]] && echo yes || echo no
} > "$EVAL_EVIDENCE"
