#!/usr/bin/env bash
# 用例 85 —— T655 恢复与续接：logs --audit + ensure --resume 校验/记录查找
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
REPO="$FX/repo"; mkdir -p "$REPO" "$FX/meta/nao-fleet/sessions/lab/.nao-fleet"
SESS="$FX/meta/nao-fleet/sessions/lab"
NOW="$(date +%s)"
printf '%s\tspawn\trd-fe\t-\tT650\t%s\n%s\tdone\trd-fe\t-\tT650\t%s\n%s\tforce\tqa\t-\tT651\t%s\n' \
  "$NOW" "$REPO" "$((NOW + 10))" "$REPO" "$((NOW + 20))" "$REPO" > "$SESS/.ledger"

run_logs() { ( cd "$REPO" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/meta" bash "$R/.agents/scripts/nao-fleet.sh" logs "$@" 2>&1 ); }
OUT="$(run_logs --audit)"; RC=$?
t4_assert_eq "0" "$RC" "① logs --audit rc=0"
t4_assert_contains "$OUT" "会话审计" "① 审计摘要标题"
t4_assert_contains "$OUT" "rd-fe" "① 含角色"
t4_assert_contains "$OUT" "T650" "① 含任务"
t4_assert_contains "$OUT" "完成" "① 含结果（done）"
t4_assert_contains "$OUT" "强制回收" "① 含结果（force）"
t4_assert_match "$OUT" '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]+Z' "① 含 UTC 时间"
t4_assert_contains "$OUT" "tasks brief" "① 指路任务上下文包"

OUT="$(run_logs --audit --task T650)"; RC=$?
t4_assert_eq "0" "$RC" "② audit --task rc=0"
t4_assert_contains "$OUT" "T650" "② 任务过滤命中"
t4_assert_not_contains "$OUT" "T651" "② 任务过滤排除其它任务"
OUT="$(run_logs rd-fe --audit)"; RC=$?
t4_assert_eq "0" "$RC" "② audit 角色过滤 rc=0"
t4_assert_contains "$OUT" "rd-fe" "② 角色过滤命中"
t4_assert_not_contains "$OUT" "qa" "② 角色过滤排除其它角色"
OUT="$(run_logs --audit --list 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② --audit 与 --list 互斥"

# ③ --resume 参数守卫（在端前提之前）
OUT="$( cd "$REPO" && NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" ensure --resume rd-fe 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "③ ensure --resume 缺 --task rc≠0"
t4_assert_contains "$OUT" "需要 --task" "③ 缺 --task 点名"
OUT="$( cd "$REPO" && NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" ensure --resume --task T650 rd-fe qa 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "③ ensure --resume 多目标 rc≠0"
t4_assert_contains "$OUT" "只接受一个角色目标" "③ 多目标点名"

# ④ ensure_resume_session_file：会话记录查找 / 无记录
mkdir -p "$SESS"
ISO="$(date -u +%Y-%m-%dT%H:%M:%S.000Z)"
mk_sess() { # <file> <name>
  local f="$1" n="$2"
  {
    printf '{"type":"session","version":3,"id":"s","timestamp":"%s","cwd":"%s"}\n' "$ISO" "$REPO"
    printf '{"type":"session_info","id":"a","parentId":null,"timestamp":"%s","name":"%s"}\n' "$ISO" "$n"
  } > "$f"
}
mk_sess "$SESS/old.jsonl" rd-fe
mk_sess "$SESS/new.jsonl" rd-fe
touch -d '10 minutes ago' "$SESS/old.jsonl"; touch "$SESS/new.jsonl"
printf '%s\tspawn\trd-fe\t-\tT650\t%s\n' "$(date +%s)" "$REPO" >> "$SESS/.ledger"
FOUND="$( cd "$REPO" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/meta" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host-pi.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/sessions.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/ensure.sh"
  ensure_resume_session_file rd-fe T650 "$PWD"
' 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "④ 找到会话记录 rc=0"
t4_assert_contains "$FOUND" "/new.jsonl" "④ 选择最新会话记录"
OUT="$( cd "$REPO" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/meta" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host-pi.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/sessions.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/ensure.sh"
  ensure_resume_session_file rd-fe T999 "$PWD"
' 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "④ 无记录 rc≠0"
t4_assert_contains "$OUT" "无会话记录可恢复" "④ 无记录点名"

# ⑤ host-pi spawn 带 --session，不带 resume 时逐字无 --session
SPAWN="$( cd "$REPO" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host-pi.sh"
  _host_pi_spawn_cmd rd-fe rd-be.md "" /tmp/repo rd-fe /tmp/p.md /tmp/s false /tmp/new.jsonl
  printf "\n---\n"
  _host_pi_spawn_cmd rd-fe rd-be.md "" /tmp/repo rd-fe /tmp/p.md /tmp/s false ""
' )"
t4_assert_contains "$SPAWN" "--session /tmp/new.jsonl" "⑤ resume 传入 --session"
t4_assert_eq "0" "$(printf '%s\n' "$SPAWN" | sed -n '/^---$/,$p' | grep -c -- '--session ' || true)" "⑤ 非 resume 不改变启动命令"
t4_assert_contains "$(cat "$R/.agents/scripts/fleet/lib/ensure.sh")" 'ENSURE_RESUME_FILE:-' "⑤ ensure 把 resume 文件传给 host_spawn_cmd"

t4_exit
