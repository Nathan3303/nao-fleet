#!/usr/bin/env bash
# 用例 91 —— T673–T675 · T704：内置 feat/fix/iteration/docs/chore/refactor workflow / deliverable / D-only / overlay 覆盖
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
t4_assert_contains "$OUT" "docs [T]" "① 内置 docs T"
t4_assert_contains "$OUT" "chore [T]" "① 内置 chore T"
t4_assert_contains "$OUT" "refactor [T]" "① 内置 refactor T"
t4_assert_eq "6" "$(printf '%s\n' "$OUT" | grep -c '^  · ')" "① --list 恰列 6 类"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks workflow --list 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "① CLI tasks workflow --list rc=0"
t4_assert_contains "$OUT" "docs [T]" "① CLI --list 含 docs"
OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks workflow docs 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "① CLI tasks workflow docs rc=0"
t4_assert_contains "$OUT" "门禁：qa-verify.md, check, docs-build" "① CLI docs 字段可读"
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
t4_assert_contains "$OUT" "角色：pm, arch-designer, rd-fe, rd-be, qa" "① feat 角色未变"
t4_assert_contains "$OUT" "产物：kickoff.md, prd.md, qa-verify.md" "① feat 产物未变"
t4_assert_contains "$OUT" "门禁：qa-verify.md, check" "① feat 门禁未变"
OUT="$(run_in tasks_workflow fix 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① fix 查询 rc=0"
t4_assert_contains "$OUT" "描述：缺陷修复流程" "① fix 描述未变"
t4_assert_contains "$OUT" "角色：pm, rd-fe, rd-be, qa" "① fix 角色未变"
t4_assert_contains "$OUT" "产物：kickoff.md, fix-note.md, qa-verify.md" "① fix 产物未变"
t4_assert_contains "$OUT" "门禁：repro, regression-test, check" "① fix 门禁未变"
OUT="$(run_in tasks_workflow docs 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① docs 查询 rc=0"
t4_assert_contains "$OUT" "描述：纯文档/文案/文档站内容（不含产品代码行为变更）" "① docs 描述"
t4_assert_contains "$OUT" "交付：T 型任务" "① docs T 型"
t4_assert_contains "$OUT" "允许改代码：是" "① docs 允许改代码"
t4_assert_contains "$OUT" "角色：pm, rd-infra, qa" "① docs 角色"
t4_assert_contains "$OUT" "产物：kickoff.md, qa-verify.md" "① docs 产物"
t4_assert_contains "$OUT" "门禁：qa-verify.md, check, docs-build" "① docs 门禁"
OUT="$(run_in tasks_workflow chore 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① chore 查询 rc=0"
t4_assert_contains "$OUT" "描述：维护/发布准备/配置迁移/台账清账（无产品行为变更）" "① chore 描述"
t4_assert_contains "$OUT" "交付：T 型任务" "① chore T 型"
t4_assert_contains "$OUT" "允许改代码：是" "① chore 允许改代码"
t4_assert_contains "$OUT" "角色：pm, rd-infra, qa" "① chore 角色"
t4_assert_contains "$OUT" "产物：kickoff.md, qa-verify.md" "① chore 产物"
t4_assert_contains "$OUT" "门禁：qa-verify.md, check" "① chore 门禁"
OUT="$(run_in tasks_workflow refactor 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① refactor 查询 rc=0"
t4_assert_contains "$OUT" "描述：结构改造（不改外部行为）" "① refactor 描述"
t4_assert_contains "$OUT" "交付：T 型任务" "① refactor T 型"
t4_assert_contains "$OUT" "允许改代码：是" "① refactor 允许改代码"
t4_assert_contains "$OUT" "角色：pm, arch-designer, rd-fe, rd-be, qa" "① refactor 角色"
t4_assert_contains "$OUT" "产物：kickoff.md, prd.md, qa-verify.md" "① refactor 产物"
t4_assert_contains "$OUT" "门禁：qa-verify.md, regression-test, check" "① refactor 门禁"
OUT="$(run_in tasks_workflow ghost 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "① 未知 workflow 类型拒绝"
t4_assert_contains "$OUT" "类型不存在: ghost" "① 未知类型点名"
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
# 新预设类型同样走校验：未知角色 / 重复类型 / 非法 deliverable / allow_code 非布尔
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  docs:
    description: 错误角色示例
    deliverable: T
    allow_code: true
    roles: [pm, ghost]
    artifacts: [kickoff.md]
    gates: [check]
YAML
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② 未知角色拒绝"
t4_assert_contains "$OUT" "未知角色: ghost" "② 未知角色点名"
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  chore:
    description: 重复一
    deliverable: T
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check]
  chore:
    description: 重复二
    deliverable: T
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check]
YAML
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② 重复类型拒绝"
t4_assert_contains "$OUT" "重复类型: chore" "② 重复类型点名"
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  refactor:
    description: 非法交付类型
    deliverable: X
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check]
YAML
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② 非法 deliverable 拒绝"
t4_assert_contains "$OUT" "deliverable 非法（T|D）: X" "② deliverable 点名"
cat > "$FX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  chore:
    description: 非法 allow_code
    deliverable: T
    allow_code: yes
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check]
YAML
OUT="$(run_in overlay_validate_workflow 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "② allow_code 非布尔拒绝"
t4_assert_contains "$OUT" "allow_code 非法（true|false）: yes" "② allow_code 点名"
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
