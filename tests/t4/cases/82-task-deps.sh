#!/usr/bin/env bash
# 用例 82 —— T651 任务依赖图：deps.md / tasks ready / tasks blocked / 未知与循环 fail loud
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/tasks/T1-a" "$FX/.nao-fleet/tasks/T2-b" "$FX/.nao-fleet/tasks/T3-c" "$FX/.nao-fleet/tasks/T4-d" "$FX/.nao-fleet/tasks/T5-e" "$FX/.nao-fleet/tasks/T6-f" "$FX/.nao-fleet/tasks/T7-g" "$FX/.nao-fleet/tasks/T8-h" "$FX/.nao-fleet/tasks/T9-i"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T1 · a task · 待开工 · pm · — · tasks/T1-a/
- T2 · b task · 待开工 · pm · — · tasks/T2-b/
- T4 · d task · 待开工 · pm · — · tasks/T4-d/
- T5 · e task · 待开工 · pm · — · tasks/T5-e/
- T6 · f task · 待开工 · pm · — · tasks/T6-f/
- T7 · g task · 待开工 · pm · — · tasks/T7-g/
- T8 · h task · 待开工 · pm · — · tasks/T8-h/
- T9 · i task · 待开工 · pm · — · tasks/T9-i/
## Epics
## Discussions
IDX
printf -- '- blocked-by: T1\n' > "$FX/.nao-fleet/tasks/T2-b/deps.md"
printf -- '- blocked-by: T0\n' > "$FX/.nao-fleet/tasks/T4-d/deps.md"
printf -- '- blocks: T6\n' > "$FX/.nao-fleet/tasks/T5-e/deps.md"
cat > "$FX/.nao-fleet/task-archive.md" <<'ARCH'
## done
- T0 · done task · 已合并 · 2026-12-22 · tasks/T0-done/
ARCH
run_t() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks "$@" 2>&1 ); }

OUT="$(run_t ready)"; RC=$?
t4_assert_eq "0" "$RC" "① ready rc=0"
t4_assert_contains "$OUT" "T1 · a task" "① 无依赖任务 ready"
t4_assert_contains "$OUT" "T4 · d task" "① 依赖归档任务也 ready"
t4_assert_contains "$OUT" "T5 · e task" "① blocks 源任务 ready"
t4_assert_not_contains "$OUT" "T2 · b task" "① 被阻塞任务不进 ready"
t4_assert_not_contains "$OUT" "T6 · f task" "① blocks 目标任务不进 ready"

OUT="$(run_t blocked)"; RC=$?
t4_assert_eq "0" "$RC" "② blocked rc=0"
t4_assert_contains "$OUT" "T2 · b task" "② 列出 blocked-by 任务"
t4_assert_contains "$OUT" "阻塞: T1(待开工)" "② 输出阻塞原因"
t4_assert_contains "$OUT" "T6 · f task" "② blocks 目标任务也 blocked"
t4_assert_contains "$OUT" "T5(待开工)" "② blocks 原因"
t4_assert_not_contains "$OUT" "T1 · a task" "② ready 任务不进 blocked"

# 未知依赖
printf -- '- blocked-by: T99\n' > "$FX/.nao-fleet/tasks/T7-g/deps.md"
OUT="$(run_t ready)"; RC=$?
t4_assert_ne "0" "$RC" "③ 未知依赖 rc≠0"
t4_assert_contains "$OUT" "未知依赖任务: T99" "③ 未知依赖点名"

# 循环依赖：临时索引只留 T8/T9
printf -- '- blocked-by: T9\n' > "$FX/.nao-fleet/tasks/T8-h/deps.md"
printf -- '- blocked-by: T8\n' > "$FX/.nao-fleet/tasks/T9-i/deps.md"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T8 · h task · 待开工 · pm · — · tasks/T8-h/
- T9 · i task · 待开工 · pm · — · tasks/T9-i/
## Epics
## Discussions
IDX
OUT="$(run_t blocked)"; RC=$?
t4_assert_ne "0" "$RC" "④ 循环依赖 rc≠0"
t4_assert_contains "$OUT" "依赖循环" "④ 循环依赖点名"
t4_assert_contains "$OUT" "T8" "④ 循环点名 T8"
t4_assert_contains "$OUT" "T9" "④ 循环点名 T9"

t4_exit
