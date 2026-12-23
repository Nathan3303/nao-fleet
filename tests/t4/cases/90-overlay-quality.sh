#!/usr/bin/env bash
# 用例 90 —— T671 overlay/workflow/hooks 质量改进：workflow 语义校验 / description/list / hook 超时审计 / status 队列 / 子目录 overlay
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"; FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/overlay/hooks" "$FX/.nao-fleet/overlay/prompts" "$FX/.nao-fleet/tasks/T1-a" "$FX/sub"
cat > "$FX/.nao-fleet/overlay/roles.yaml" <<'YAML'
version: 1
roles:
  security-reviewer:
    card: prompts/security-reviewer.md
    base: custom
YAML
printf -- '---\nrole: security-reviewer\nversion: 1\nupdated: 2026-12-22\n---\n# Security\n' > "$FX/.nao-fleet/overlay/prompts/security-reviewer.md"
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  feat:
    description: 新功能开发流程
    roles: [pm, arch-designer, rd-be, qa]
    artifacts: [kickoff.md, prd.md, qa-verify.md]
    gates: [qa-verify.md]
YAML
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T1 · a · 待验收 · pm · feat/1 · tasks/T1-a/
## Epics
## Discussions
IDX
printf 'sleep 3\n' > "$FX/.nao-fleet/overlay/hooks/task.beforeLand.sh"
printf 'true\n' > "$FX/.nao-fleet/overlay/hooks/task.afterLand.sh"
cd "$FX" && git init -q && git config user.email t4@example.com && git config user.name t4 && echo x > README.md && git add . && git commit -qm init

run_in() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
  "$@"
' _ "$@" ); }
OUT="$(run_in bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"; source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"; source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest; overlay_validate_workflow; echo "valid=$?"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
  tasks_workflow feat
 tasks_workflow --list
' 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① workflow 语义校验 + 查询 rc=0"
t4_assert_contains "$OUT" "valid=0" "① 有效 workflow 通过校验"
t4_assert_contains "$OUT" "描述：新功能开发流程" "① description 显示"
t4_assert_contains "$OUT" "· feat" "① --list 列出类型"
t4_assert_contains "$OUT" "角色：pm, arch-designer, rd-be, qa" "① roles 仍正常"

# ② 无效角色校验
sed -i 's/rd-be, qa]/rd-be, ghost]/' "$FX/.nao-fleet/overlay/workflow.yaml"
OUT="$(run_in bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"; source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"; source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest; overlay_validate_workflow
' 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② 未知角色 workflow 校验失败"
t4_assert_contains "$OUT" "未知角色: ghost" "② 未知角色点名"
sed -i 's/rd-be, ghost]/rd-be, qa]/' "$FX/.nao-fleet/overlay/workflow.yaml"

# ③ hook 超时与审计
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_HOOK_TIMEOUT_SEC=1 bash "$R/.agents/scripts/nao-fleet.sh" tasks land T1 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "③ T1 入队"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_HOOK_TIMEOUT_SEC=1 bash "$R/.agents/scripts/nao-fleet.sh" tasks land --next 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "③ hook 超时阻断放行"
t4_assert_contains "$OUT" "hook task.beforeLand 失败" "③ 超时点名"
t4_assert_contains "$(cat "$FX/.nao-fleet/local/hooks.log")" "timeout" "③ hooks.log 记录超时字段"
t4_assert_contains "$(cat "$FX/.nao-fleet/local/hooks.log")" "ms" "③ hooks.log 记录耗时"

# ④ 子目录读取根 overlay
OUT="$( cd "$FX/sub" && NAO_FLEET="$R" bash -c 'source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"; overlay_root' 2>&1)"
t4_assert_contains "$OUT" "/.nao-fleet/overlay" "④ 子目录解析到仓库 overlay"

# ⑤ tasks status 显示合并队列
printf 'queued\tT1\t%s\t%s\t\n' "$(date +%s)" "$(date +%s)" > "$FX/.nao-fleet/local/merge-queue.tsv"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks status T1 2>&1 )"; RC=$?
t4_assert_contains "$OUT" "合并队列" "⑤ status 展示合并队列"
t4_assert_contains "$OUT" "T1" "⑤ status 展示队列任务"

t4_exit
