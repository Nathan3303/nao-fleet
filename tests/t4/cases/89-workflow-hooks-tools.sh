#!/usr/bin/env bash
# 用例 89 —— T666–T668：overlay workflow 类型 / hooks / 角色 tools
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"; FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/overlay/prompts" "$FX/.nao-fleet/overlay/hooks" "$FX/.nao-fleet/tasks/T1-a" "$FX/.nao-fleet/tasks/T2-b"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T1 · a · 待验收 · pm · feat/1 · tasks/T1-a/
- T2 · b · 待验收 · pm · feat/2 · tasks/T2-b/
## Epics
## Discussions
IDX
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  feat:
    roles: [pm, arch-designer, rd-be, qa]
    artifacts: [kickoff.md, prd.md, qa-verify.md]
    gates: [qa-verify.md]
YAML
cat > "$FX/.nao-fleet/overlay/roles.yaml" <<'YAML'
version: 1
roles:
  security-reviewer:
    card: prompts/security-reviewer.md
    tools: read,grep
    base: custom
YAML
printf -- '---\nrole: security-reviewer\nversion: 1\nupdated: 2026-12-22\n---\n# Security\n' > "$FX/.nao-fleet/overlay/prompts/security-reviewer.md"
printf 'exit 1\n' > "$FX/.nao-fleet/overlay/hooks/task.beforeLand.sh"
printf 'exit 0\n' > "$FX/.nao-fleet/overlay/hooks/task.afterLand.sh"

run_in() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
  "$@"
' _ "$@" ); }
OUT="$(run_in tasks_workflow feat 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① workflow feat rc=0"
t4_assert_contains "$OUT" "任务类型：feat" "① 类型标题"
t4_assert_contains "$OUT" "角色：pm, arch-designer, rd-be, qa" "① 角色链"
t4_assert_contains "$OUT" "产物：kickoff.md, prd.md, qa-verify.md" "① 产物"
t4_assert_contains "$OUT" "门禁：qa-verify.md" "① 门禁"
OUT="$(run_in tasks_workflow nope 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "① 未知类型 rc≠0"

# ② hooks：beforeLand 失败阻断 active；成功后 active + done
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks land T1 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "② T1 入队"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks land --next 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "② beforeLand 失败拒绝放行"
t4_assert_contains "$OUT" "hook task.beforeLand 失败" "② 失败点名"
t4_assert_eq "0" "$(awk -F'\t' '$1=="active"{n++} END{print n+0}' "$FX/.nao-fleet/local/merge-queue.tsv")" "② 失败时无 active"
printf 'echo ok\n' > "$FX/.nao-fleet/overlay/hooks/task.beforeLand.sh"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks land --next 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "② beforeLand 通过后放行"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks land --done T1 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "② done rc=0"
t4_assert_file "$FX/.nao-fleet/local/hooks.log" "② hooks 审计日志存在"
t4_assert_contains "$(cat "$FX/.nao-fleet/local/hooks.log")" "task.afterLand" "② afterLand 审计入选"

# ③ 角色 tools
OUT="$(run_in bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest
  printf "tools=%s\n" "${ROLE_TOOLS[security-reviewer]:-}"
' 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "③ tools 解析 rc=0"
t4_assert_contains "$OUT" "tools=read,grep" "③ tools 值读出"
SPAWN="$( cd "$FX" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host-pi.sh"
  _host_pi_spawn_cmd rd-fe rd-be.md "" /tmp/repo rd-fe /tmp/p.md /tmp/s false "" "read,grep"
' )"
t4_assert_contains "$SPAWN" "--tools read,grep" "③ host-pi 下发 --tools"
SPAWN2="$( cd "$FX" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/host-pi.sh"
  _host_pi_spawn_cmd rd-fe rd-be.md "" /tmp/repo rd-fe /tmp/p.md /tmp/s false "" ""
' )"
t4_assert_eq "0" "$(grep -c -- '--tools' <<< "$SPAWN2" || true)" "③ 无 tools 不改启动命令"

t4_exit
