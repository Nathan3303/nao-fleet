#!/usr/bin/env bash
# 用例 81 —— T650 任务上下文包（Task Brief）：tasks brief 渲染 / ensure 提示注入 / 缺字段 fail loud
#
# 判据：
#   ① tasks brief 输出固定字段：任务/状态/负责人/分支/目标/决策/未决/下一步/AC；两次输出一致
#   ② 可选 brief.md 提供决策/未决/下一步；缺失时为「未记录」，不阻断
#   ③ 缺任务 / 缺必需文件 / 缺目标 / 缺 AC ⇒ rc≠0 并点名；无 .nao-fleet ⇒ 明确报错
#   ④ build_system_prompt(card, task) 追加任务上下文包；无 task 时不追加（旧路径零变化）
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/tasks/T1-demo" "$FX/.nao-fleet/tasks/T2-nobrief" "$FX/.nao-fleet/tasks/T3-missing" "$FX/.agents/prompts"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
# idx
## Tasks
- T1 · demo task · 进行中 · pm · feat/1-demo · tasks/T1-demo/
- T2 · no brief · 待开工 · pm · — · tasks/T2-nobrief/
- T3 · missing goal · 待开工 · pm · — · tasks/T3-missing/
## Epics
## Discussions
IDX
cat > "$FX/.nao-fleet/tasks/T1-demo/kickoff.md" <<'K'
# 开工确认卡 · T1

| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | 把任务上下文做成可恢复的包。 |
K
cat > "$FX/.nao-fleet/tasks/T1-demo/prd.md" <<'P'
# PRD · demo（T1）

- **做什么**：fallback goal。

## 七、AC

- AC1: brief 可复现
- AC2: 缺字段 fail loud
P
cat > "$FX/.nao-fleet/tasks/T1-demo/brief.md" <<'B'
# brief

## 已确认决策

- 只读渲染，不复制聊天记录。

## 未决问题

- 无

## 下一步

- 实现并验证。
B
cat > "$FX/.nao-fleet/tasks/T2-nobrief/kickoff.md" <<'K'
# 开工确认卡 · T2

| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | 没有 brief.md 的任务。 |
K
cat > "$FX/.nao-fleet/tasks/T2-nobrief/prd.md" <<'P'
# PRD · T2

- **做什么**：fallback。

## 七、AC

- AC1: 无 brief.md 仍可生成。
P
cat > "$FX/.nao-fleet/tasks/T3-missing/kickoff.md" <<'K'
# 开工确认卡 · T3

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T3 |
K
cat > "$FX/.nao-fleet/tasks/T3-missing/prd.md" <<'P'
# PRD · T3

## 七、AC

- AC1: 缺目标应报错。
P
printf '# card\n' > "$FX/.agents/prompts/card.md"

run_brief() {
  ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" \
      NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks brief "$@" 2>&1 )
}

OUT="$(run_brief T1)"; RC=$?
t4_assert_eq "0" "$RC" "① tasks brief T1 rc=0"
t4_assert_contains "$OUT" "- 任务：T1 · demo task" "① 输出任务号/标题"
t4_assert_contains "$OUT" "- 状态：进行中" "① 输出状态"
t4_assert_contains "$OUT" "- 负责人：pm" "① 输出负责人"
t4_assert_contains "$OUT" "- 分支：feat/1-demo" "① 输出分支"
t4_assert_contains "$OUT" "- 目标：把任务上下文做成可恢复的包。" "① 输出 kickoff 目标"
t4_assert_contains "$OUT" "只读渲染，不复制聊天记录。" "② 输出 brief.md 已确认决策"
t4_assert_contains "$OUT" "实现并验证。" "② 输出 brief.md 下一步"
t4_assert_contains "$OUT" "AC1: brief 可复现" "① 输出 AC"
t4_assert_not_contains "$OUT" "$HOME" "④ brief 不含绝对家目录路径"
OUT2="$(run_brief T1)"; RC=$?
t4_assert_eq "0" "$RC" "① 二次 brief rc=0"
t4_assert_eq "$OUT" "$OUT2" "① 两次输出逐字一致"

OUT="$(run_brief T2)"; RC=$?
t4_assert_eq "0" "$RC" "② 无 brief.md 仍 rc=0"
t4_assert_contains "$OUT" "（未记录）" "② 缺失人工字段显示未记录"
t4_assert_contains "$OUT" "- 目标：没有 brief.md 的任务。" "② 无 brief.md 目标仍可读"

OUT="$(run_brief T999)"; RC=$?
t4_assert_ne "0" "$RC" "③ 缺任务 rc≠0"
t4_assert_contains "$OUT" "任务不存在: T999" "③ 缺任务点名"
OUT="$(run_brief T3)"; RC=$?
t4_assert_ne "0" "$RC" "③ 缺目标 rc≠0"
t4_assert_contains "$OUT" "缺字段: 目标" "③ 缺目标点名"

# 缺必需文件
rm -f "$FX/.nao-fleet/tasks/T1-demo/prd.md"
OUT="$(run_brief T1)"; RC=$?
t4_assert_ne "0" "$RC" "③ 缺 prd.md rc≠0"
t4_assert_contains "$OUT" "缺必需文件" "③ 缺必需文件点名"

# 无 .nao-fleet（legacy 布局）
mkdir -p "$FX/legacy"; ( cd "$FX/legacy" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT NAO_FLEET="$R" \
  bash "$R/.agents/scripts/nao-fleet.sh" tasks brief T1 >/tmp/c81-legacy.out 2>&1 ); RC=$?
t4_assert_ne "0" "$RC" "③ 无 .nao-fleet rc≠0"
t4_assert_contains "$(cat /tmp/c81-legacy.out)" ".nao-fleet" "③ 无 .nao-fleet 点名"
rm -f /tmp/c81-legacy.out

# ④ build_system_prompt 注入
cat > "$FX/.nao-fleet/tasks/T1-demo/prd.md" <<'P'
# PRD · demo（T1）

## 七、AC

- AC1: brief 可复现
P
PROMPT_OUT="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks-index.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/worktree.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/ensure.sh"
  p="$(build_system_prompt "$PWD/.agents/prompts/card.md" T1)"
  grep -c "## 任务上下文包" "$p"
  grep -c -- "- 目标：把任务上下文做成可恢复的包。" "$p"
  grep -c -- "只读渲染，不复制聊天记录。" "$p"
  rm -f "$p"
' 2>&1 )"
t4_assert_contains "$PROMPT_OUT" $'1\n1\n1' "④ prompt 注入 brief（标题/目标/决策）"
STATIC="$(cat "$R/.agents/scripts/fleet/lib/ensure.sh")"
t4_assert_contains "$STATIC" 'host_system_prompt_file "$(host_default)" "$card" "$task"' "④ ensure 把 task 传给 prompt 构建器"

t4_exit
