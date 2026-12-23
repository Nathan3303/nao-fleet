#!/usr/bin/env bash
# 用例 91 —— T673–T675：内置 feat/fix/iteration workflow / deliverable / D-only / overlay 覆盖
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"; FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/overlay"
run_in() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
  load_manifest
  "$@"
' _ "$@" ); }
OUT="$(run_in tasks_workflow --list 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① --list rc=0"
t4_assert_contains "$OUT" "feat [T]" "① 内置 feat T"
t4_assert_contains "$OUT" "fix [T]" "① 内置 fix T"
t4_assert_contains "$OUT" "iteration [D]" "① 内置 iteration D"
OUT="$(run_in tasks_workflow iteration 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① iteration 查询 rc=0"
t4_assert_contains "$OUT" "交付：D 型讨论" "① D 型交付"
t4_assert_contains "$OUT" "允许改代码：否" "① D 禁止改代码"
t4_assert_contains "$OUT" "只产出 D 型讨论" "① D-only 约束"
t4_assert_contains "$OUT" "角色：pm, arch-designer" "① iteration 角色"
OUT="$(run_in tasks_workflow feat 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① feat 查询 rc=0"
t4_assert_contains "$OUT" "交付：T 型任务" "① feat T 型"
t4_assert_contains "$OUT" "允许改代码：是" "① feat 允许改代码"
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "② 内置 workflow 语义校验 rc=0"
# 覆盖 feat 为 D 且 allow_code true ⇒ 拒绝
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  feat:
    description: 错误示例
    deliverable: D
    allow_code: true
    roles: [pm, arch-designer]
    artifacts: [notes.md]
    gates: [recommendation]
YAML
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② D + allow_code:true 拒绝"
t4_assert_contains "$OUT" "allow_code 必须为 false" "② D/allow_code 约束点名"
# 正常 overlay 覆盖（缺省 allow_code 由 D 推导）
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  iteration:
    description: 自定义探索
    deliverable: D
    roles: [pm, arch-designer]
    artifacts: [notes.md, research.md]
    gates: [recommendation]
YAML
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "② overlay 覆盖 iteration rc=0"
OUT="$(run_in tasks_workflow iteration 2>&1)"
t4_assert_contains "$OUT" "描述：自定义探索" "② overlay 覆盖生效"
t4_assert_contains "$OUT" "允许改代码：否" "② D 缺省 allow_code=false"
# D template promotion 字段
t4_assert_contains "$(cat "$R/.agents/templates/nao-fleet/notes.md.example")" "promoted-to" "③ D 模板含 promoted-to"
t4_exit
