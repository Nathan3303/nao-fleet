#!/usr/bin/env bash
# 用例 87 —— T657 任务结构化记忆：brief.md 三节 / --check / 缺失 fail loud
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"; FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/tasks/T1-a" "$FX/.nao-fleet/tasks/T2-b" "$FX/.nao-fleet/tasks/T3-c"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T1 · a · 进行中 · pm · — · tasks/T1-a/
- T2 · b · 进行中 · pm · — · tasks/T2-b/
- T3 · c · 进行中 · pm · — · tasks/T3-c/
## Epics
## Discussions
IDX
cat > "$FX/.nao-fleet/tasks/T1-a/brief.md" <<'B'
## 已确认决策
- 先保结构再压缩。
## 未决问题
- 无
## 下一步
- 交给下一会话。
B
cat > "$FX/.nao-fleet/tasks/T2-b/brief.md" <<'B'
## 已确认决策
- 只有决策。
B
run_mem() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks memory "$@" 2>&1 ); }
OUT="$(run_mem T1)"; RC=$?
t4_assert_eq "0" "$RC" "① memory rc=0"
t4_assert_contains "$OUT" "# 任务记忆 · T1" "① 标题"
t4_assert_contains "$OUT" "先保结构再压缩。" "① 决策"
t4_assert_contains "$OUT" "交给下一会话。" "① 下一步"
OUT="$(run_mem T1 --check)"; RC=$?
t4_assert_eq "0" "$RC" "② --check 全齐 rc=0"
t4_assert_contains "$OUT" "OK" "② --check 通过提示"
OUT="$(run_mem T2 --check)"; RC=$?
t4_assert_ne "0" "$RC" "② 缺段 rc≠0"
t4_assert_contains "$OUT" "缺记忆段" "② 缺段点名"
t4_assert_contains "$OUT" "未决问题" "② 点名未决问题"
t4_assert_contains "$OUT" "下一步" "② 点名下一步"
OUT="$(run_mem T3 --check)"; RC=$?
t4_assert_ne "0" "$RC" "② 缺 brief.md rc≠0"
t4_assert_contains "$OUT" "缺 brief.md" "② 缺 brief 点名"
OUT="$(run_mem T99)"; RC=$?
t4_assert_ne "0" "$RC" "② 未知任务 rc≠0"
t4_exit
