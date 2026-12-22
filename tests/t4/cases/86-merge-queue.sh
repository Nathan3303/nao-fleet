#!/usr/bin/env bash
# 用例 86 —— T656 轻量合并队列：验收准入 / 串行 active / done/fail / 幂等
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/tasks/T1-a" "$FX/.nao-fleet/tasks/T2-b" "$FX/.nao-fleet/tasks/T3-c" "$FX/.nao-fleet/tasks/T4-d"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T1 · a · 待验收 · pm · feat/1 · tasks/T1-a/
- T2 · b · 待验收 · pm · feat/2 · tasks/T2-b/
- T3 · c · 已合并 · pm · feat/3 · tasks/T3-c/
- T4 · d · 进行中 · pm · feat/4 · tasks/T4-d/
## Epics
## Discussions
IDX
run_land() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks land "$@" 2>&1 ); }

OUT="$(run_land T4)"; RC=$?
t4_assert_ne "0" "$RC" "① 进行中任务不得进队"
t4_assert_contains "$OUT" "未验收不得进队" "① 未验收点名"
OUT="$(run_land T3)"; RC=$?
t4_assert_ne "0" "$RC" "① 已合并任务不得进队"
OUT="$(run_land T99)"; RC=$?
t4_assert_ne "0" "$RC" "① 未知任务拒绝"
t4_assert_contains "$OUT" "任务不存在或已归档" "① 未知任务点名"

OUT="$(run_land T1)"; RC=$?
t4_assert_eq "0" "$RC" "② T1 入队 rc=0"
t4_assert_contains "$OUT" "T1 入队" "② T1 入队提示"
OUT="$(run_land T1)"; RC=$?
t4_assert_eq "0" "$RC" "② T1 重复入队 rc=0（幂等）"
t4_assert_contains "$OUT" "已在队列" "② 重复入队不新增"
OUT="$(run_land T2)"; RC=$?
t4_assert_eq "0" "$RC" "② T2 入队 rc=0"
OUT="$(run_land)"; RC=$?
t4_assert_eq "0" "$RC" "② 队列列表 rc=0"
t4_assert_contains "$OUT" "T1" "② 列表含 T1"
t4_assert_contains "$OUT" "T2" "② 列表含 T2"
t4_assert_eq "2" "$(grep -c '^queued' "$FX/.nao-fleet/local/merge-queue.tsv" 2>/dev/null || true)" "② 队列仍恰 2 条"

OUT="$(run_land --next)"; RC=$?
t4_assert_eq "0" "$RC" "③ 第一次放行 rc=0"
t4_assert_contains "$OUT" "放行 T1" "③ 放行队首 T1"
OUT="$(run_land --next)"; RC=$?
t4_assert_ne "0" "$RC" "③ 已有 active 时第二次放行 rc≠0"
t4_assert_contains "$OUT" "已有 active 合并 T1" "③ 一次只放行一个并点名 T1"

OUT="$(run_land --done T1)"; RC=$?
t4_assert_eq "0" "$RC" "④ done rc=0"
t4_assert_contains "$OUT" "T1 完成" "④ done 提示"
OUT="$(run_land --done T1)"; RC=$?
t4_assert_eq "0" "$RC" "④ done 重跑 rc=0（幂等）"
t4_assert_contains "$OUT" "已完成" "④ done 重跑不重复"
OUT="$(run_land --next)"; RC=$?
t4_assert_eq "0" "$RC" "④ 下一个放行 rc=0"
t4_assert_contains "$OUT" "放行 T2" "④ 放行 T2"
OUT="$(run_land --fail T2 conflict)"; RC=$?
t4_assert_eq "0" "$RC" "⑤ fail rc=0"
t4_assert_contains "$OUT" "T2 失败" "⑤ fail 提示"
t4_assert_contains "$OUT" "conflict" "⑤ 失败原因保留"
OUT="$(run_land)"; RC=$?
t4_assert_contains "$OUT" "failed · T2" "⑤ 队列保留 failed 记录"
t4_assert_contains "$OUT" "conflict" "⑤ 列表含失败原因"
OUT="$(run_land T2)"; RC=$?
t4_assert_eq "0" "$RC" "⑤ failed 任务可重新入队"
t4_assert_contains "$OUT" "重新入队" "⑤ 重排提示"
OUT="$(run_land --next)"; RC=$?
t4_assert_contains "$OUT" "放行 T2" "⑤ 重排后可放行"

t4_exit
