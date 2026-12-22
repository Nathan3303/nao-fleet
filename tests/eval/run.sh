#!/usr/bin/env bash
# Fleet outcome eval runner (T652)
# Usage: tests/eval/run.sh [--scenarios-dir <dir>] [--scenario <name>] [--report <file>] [--artifacts-dir <dir>]
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SCEN_DIR="$ROOT/tests/eval/scenarios"
ONLY=""
REPORT=""
ART_ROOT=""
while (( $# )); do
  case "$1" in
    --scenarios-dir) SCEN_DIR="$2"; shift 2 ;;
    --scenario) ONLY="$2"; shift 2 ;;
    --report) REPORT="$2"; shift 2 ;;
    --artifacts-dir) ART_ROOT="$2"; shift 2 ;;
    *) printf 'eval: 未知参数 %s\n' "$1" >&2; exit 2 ;;
  esac
done
[[ -d "$SCEN_DIR" ]] || { printf 'eval: 场景目录不存在: %s\n' "$SCEN_DIR" >&2; exit 1; }
[[ -n "$ART_ROOT" ]] || ART_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/nao-eval.XXXXXX")"
mkdir -p "$ART_ROOT"
BEFORE_HEAD="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || true)"
PASS=0; FAIL=0; REPORT_LINES=()
for d in "$SCEN_DIR"/*/; do
  [[ -d "$d" ]] || continue
  name="$(basename "$d")"
  [[ -z "$ONLY" || "$name" == "$ONLY" ]] || continue
  [[ -r "$d/run.sh" && -r "$d/verify.sh" ]] || {
    FAIL=$((FAIL+1)); line="FAIL $name · 缺少 run.sh 或 verify.sh"; REPORT_LINES+=("$line"); printf '%s\n' "$line"; continue
  }
  work="$ART_ROOT/$name/work"; evidence="$ART_ROOT/$name/evidence.md"
  mkdir -p "$work"
  export EVAL_WORKDIR="$work" EVAL_EVIDENCE="$evidence" EVAL_ROOT="$ROOT" NAO_FLEET="$ROOT" NAO_SKILLS="$ROOT"
  status="PASS"; reason=""
  if ! ( cd "$work" && bash "$d/run.sh" ) >"$ART_ROOT/$name/run.log" 2>&1; then
    status="FAIL"; reason="run.sh 失败"
  elif ! ( cd "$work" && bash "$d/verify.sh" ) >"$ART_ROOT/$name/verify.log" 2>&1; then
    status="FAIL"; reason="verify.sh 失败"
  elif [[ ! -s "$evidence" ]]; then
    status="FAIL"; reason="缺少证据文件"
  fi
  if [[ "$status" == "PASS" ]]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); fi
  line="$status $name · evidence=$evidence${reason:+ · $reason}"
  REPORT_LINES+=("$line"); printf '%s\n' "$line"
  if [[ "$status" == "FAIL" && -r "$ART_ROOT/$name/run.log" ]]; then
    sed 's/^/  /' "$ART_ROOT/$name/run.log" | tail -20
    [[ -r "$ART_ROOT/$name/verify.log" ]] && sed 's/^/  /' "$ART_ROOT/$name/verify.log" | tail -20
  fi
done
AFTER_HEAD="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || true)"
if [[ "$BEFORE_HEAD" != "$AFTER_HEAD" ]]; then
  printf 'FAIL history · 评测入口修改了业务仓 HEAD（%s → %s）\n' "$BEFORE_HEAD" "$AFTER_HEAD"
  FAIL=$((FAIL+1))
fi
printf 'eval: PASS=%d FAIL=%d · artifacts=%s\n' "$PASS" "$FAIL" "$ART_ROOT"
if [[ -n "$REPORT" ]]; then
  {
    printf '# Fleet outcome eval report\n\n'
    printf -- '- root: %s\n- artifacts: %s\n- PASS: %d · FAIL: %d\n\n' "$ROOT" "$ART_ROOT" "$PASS" "$FAIL"
    for l in "${REPORT_LINES[@]}"; do printf '## %s\n' "$l"; done
  } > "$REPORT"
fi
(( FAIL == 0 ))
