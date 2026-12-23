#!/usr/bin/env bash
# 用例 83 —— T652 Fleet outcome eval：3 个端到端场景 / 证据缺失不得 PASS / 不改业务仓 HEAD / 报告
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
ART="$FX/art"; mkdir -p "$ART"
BEFORE="$(git -C "$R" rev-parse HEAD 2>/dev/null || true)"

OUT="$( cd "$R" && bash tests/eval/run.sh --artifacts-dir "$ART" --report "$FX/report.md" 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "① 三个场景全部 PASS（rc=0）"
t4_assert_contains "$OUT" "PASS 01-task-brief-handoff" "① 场景 01 PASS"
t4_assert_contains "$OUT" "PASS 02-dependency-ready" "① 场景 02 PASS"
t4_assert_contains "$OUT" "PASS 03-worktree-isolation" "① 场景 03 PASS"
t4_assert_contains "$OUT" "PASS 04-iteration-d-only" "① 场景 04 PASS"
t4_assert_contains "$OUT" "PASS=4 FAIL=0" "① 汇总 4/0"
t4_assert_file "$ART/01-task-brief-handoff/evidence.md" "① 证据文件存在"
t4_assert_ne "0" "$(wc -c < "$ART/01-task-brief-handoff/evidence.md" 2>/dev/null || echo 0)" "① 证据文件非空"
t4_assert_file "$FX/report.md" "① --report 写出报告"
t4_assert_contains "$(cat "$FX/report.md" 2>/dev/null || true)" "PASS: 4 · FAIL: 0" "① 报告含汇总"
t4_assert_eq "$BEFORE" "$(git -C "$R" rev-parse HEAD 2>/dev/null || true)" "① 评测入口不改业务仓 HEAD"

# ② 缺证据负控：run/verify 都成功但没有证据文件 ⇒ 必 FAIL
BAD="$FX/bad-scenarios"; mkdir -p "$BAD/bad-scenario"
printf 'true\n' > "$BAD/bad-scenario/run.sh"
printf 'true\n' > "$BAD/bad-scenario/verify.sh"
chmod +x "$BAD/bad-scenario/run.sh" "$BAD/bad-scenario/verify.sh"
OUT="$( cd "$R" && bash tests/eval/run.sh --scenarios-dir "$BAD" --artifacts-dir "$FX/art-bad" 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "② 缺证据 rc≠0"
t4_assert_contains "$OUT" "缺少证据文件" "② 缺证据点名"
t4_assert_contains "$OUT" "FAIL bad-scenario" "② 缺证据判 FAIL"

# ③ 负控：verify 失败 ⇒ FAIL
BAD2="$FX/bad-scenarios2"; mkdir -p "$BAD2/bad-verify"
printf 'printf "e\\n" > "$EVAL_EVIDENCE"\n' > "$BAD2/bad-verify/run.sh"
printf 'exit 1\n' > "$BAD2/bad-verify/verify.sh"
chmod +x "$BAD2/bad-verify/run.sh" "$BAD2/bad-verify/verify.sh"
OUT="$( cd "$R" && bash tests/eval/run.sh --scenarios-dir "$BAD2" --artifacts-dir "$FX/art-bad2" 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "③ verify 失败 rc≠0"
t4_assert_contains "$OUT" "verify.sh 失败" "③ verify 失败点名"

t4_exit
