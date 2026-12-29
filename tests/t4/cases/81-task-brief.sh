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
t4_assert_contains "$STATIC" 'host_system_prompt_file "$(host_default)" "$card" "$task" "$role_id"' "④ ensure 把 task 传给 prompt 构建器"


# ============================================================ T722：模板与门禁段 + 模板补齐
# AC1：模板文件与内容（canonical 门禁行 / 被测提交提示 / fix-note / repro）
TPL_QA="$R/.agents/templates/task/qa-verify.md.example"
TPL_FIX="$R/.agents/templates/task/fix-note.md.example"
TPL_REPRO="$R/.agents/templates/task/repro.md.example"
t4_assert_file "$TPL_QA" "T722 AC1 qa-verify.md.example 存在"
t4_assert_file "$TPL_FIX" "T722 AC1 fix-note.md.example 存在"
t4_assert_file "$TPL_REPRO" "T722 AC1 repro.md.example 存在"
QA_TPL_BODY="$(cat "$TPL_QA" 2>/dev/null)"
t4_assert_contains "$QA_TPL_BODY" '- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0' "T722 AC1 qa 模板含 canonical 门禁行"
t4_assert_contains "$QA_TPL_BODY" '被测：分支' "T722 AC1 qa 模板含被测分支提示"
t4_assert_contains "$QA_TPL_BODY" '提交' "T722 AC1 qa 模板含提交提示"
t4_assert_contains "$QA_TPL_BODY" '不放行' "T722 AC1 qa 模板含放行/不放行结论"
FIX_TPL_BODY="$(cat "$TPL_FIX" 2>/dev/null)"
for sec in 现象 复现 根因 改动点 为何不改别处 回归证据 回滚与影响面; do
  t4_assert_contains "$FIX_TPL_BODY" "## $sec" "T722 AC1 fix-note 模板含节：$sec"
done
REPRO_TPL_BODY="$(cat "$TPL_REPRO" 2>/dev/null)"
t4_assert_contains "$REPRO_TPL_BODY" '预期 vs 实际' "T722 AC1 repro 模板含预期 vs 实际"
t4_assert_contains "$REPRO_TPL_BODY" '## 环境' "T722 AC1 repro 模板含环境"
t4_assert_contains "$REPRO_TPL_BODY" '## 前置数据' "T722 AC1 repro 模板含前置数据"
t4_assert_contains "$REPRO_TPL_BODY" 'repro.*' "T722 AC1 repro 模板说明 gate repro 需 repro.* 文件"
for tf in "$TPL_QA" "$TPL_FIX" "$TPL_REPRO"; do
  t4_assert_not_contains "$(cat "$tf")" "/home/" "T722 AC1 模板无绝对家目录路径：$(basename "$tf")"
done
t4_assert_contains "$(cat "$R/.agents/workflows.yaml")" "fix-note.md" "T722 AC1 模板与 workflows 映射一致（fix-note）"
t4_assert_contains "$(cat "$R/.agents/workflows.yaml")" "repro, regression-test, check" "T722 AC1 模板与 workflows 映射一致（repro gate）"

# AC2：六类 workflow 夹具 brief 输出「模板与门禁」段
WF="$FX/wfroot"
mkdir -p "$WF/.nao-fleet/tasks"
cat > "$WF/.nao-fleet/task-idx.md" <<'IDX'
# idx
## Tasks
- T711 · feat demo · 待开工 · pm · — · tasks/T711-feat/
- T712 · fix demo · 待开工 · pm · — · tasks/T712-fix/
- T713 · iteration demo · 待开工 · pm · — · tasks/T713-iteration/
- T714 · docs demo · 待开工 · pm · — · tasks/T714-docs/
- T715 · chore demo · 待开工 · pm · — · tasks/T715-chore/
- T716 · refactor demo · 待开工 · pm · — · tasks/T716-refactor/
- T717 · 未声明 workflow · 待开工 · pm · — · tasks/T717-undeclared/
- T718 · 未知 workflow · 待开工 · pm · — · tasks/T718-unknown/
## Epics
## Discussions
IDX
mk_wf_task() { # <id> <slug> <type|-> <goal> <need_prd:1|0>
  local id="$1" slug="$2" ty="$3" goal="$4" need_prd="$5"
  local d="$WF/.nao-fleet/tasks/${id}-${slug}"
  mkdir -p "$d"
  [ "$ty" = "-" ] || printf '%s\n' "$ty" > "$d/workflow.txt"
  cat > "$d/kickoff.md" <<K
# 开工确认卡 · ${id}

| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | ${goal} |
K
  if [ "$need_prd" = "1" ]; then
    cat > "$d/prd.md" <<P
# PRD · ${id}

## 七、AC

- AC1: ${id} 夹具 AC。
P
  fi
  return 0
}
mk_wf_task T711 feat feat "feat 夹具目标。" 1
mk_wf_task T712 fix fix "fix 夹具目标。" 0
mk_wf_task T713 iteration iteration "iteration 夹具目标。" 0
printf '# 讨论\n' > "$WF/.nao-fleet/tasks/T713-iteration/notes.md"
printf '# 调研\n' > "$WF/.nao-fleet/tasks/T713-iteration/research.md"
mk_wf_task T714 docs docs "docs 夹具目标。" 0
mk_wf_task T715 chore chore "chore 夹具目标。" 0
mk_wf_task T716 refactor refactor "refactor 夹具目标。" 1
mk_wf_task T717 undeclared - "未声明夹具目标。" 1
mk_wf_task T718 unknown bogus "未知夹具目标。" 1

run_wf_brief() {
  ( cd "$WF" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" \
      NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks brief "$@" 2>&1 )
}

check_wf_brief() { # <id> <type> <artifact_lines> <gates_line>
  local tid="$1" ty="$2" arts="$3" gates="$4"
  local out rc
  out="$(run_wf_brief "$tid")"; rc=$?
  t4_assert_eq "0" "$rc" "T722 AC2 $tid ($ty) brief rc=0"
  t4_assert_contains "$out" "## 模板与门禁" "T722 AC2 $tid 含模板与门禁段"
  t4_assert_contains "$out" "- 工作流：$ty" "T722 AC2 $tid 工作流类型=$ty"
  t4_assert_contains "$out" "- 必交产物：$arts" "T722 AC2 $tid 必交产物=$arts"
  t4_assert_contains "$out" "- 门禁：$gates" "T722 AC2 $tid 门禁=$gates"
  LAST_WF_OUT="$out"
}
assert_tpl_ptr() { # <out> <item> <rel> <tid>
  local out="$1" item="$2" rel="$3" tid="$4"
  t4_assert_contains "$out" "  - $item → \$NAO_SKILLS/.agents/templates/$rel" "T722 AC2 $tid 模板指针 $item → $rel"
  t4_assert_file "$R/.agents/templates/$rel" "T722 AC2 $tid 指针文件真实存在：$rel"
}

check_wf_brief T711 feat "kickoff.md / prd.md / qa-verify.md" "qa-verify.md · check"
assert_tpl_ptr "$LAST_WF_OUT" kickoff.md task/kickoff.md.example T711
assert_tpl_ptr "$LAST_WF_OUT" prd.md task/prd.md.example T711
assert_tpl_ptr "$LAST_WF_OUT" qa-verify.md task/qa-verify.md.example T711
t4_assert_not_contains "$LAST_WF_OUT" "  - check →" "T722 AC2 T711 无模板 gate 不列"

check_wf_brief T712 fix "kickoff.md / fix-note.md / qa-verify.md" "repro · regression-test · check"
assert_tpl_ptr "$LAST_WF_OUT" kickoff.md task/kickoff.md.example T712
assert_tpl_ptr "$LAST_WF_OUT" fix-note.md task/fix-note.md.example T712
assert_tpl_ptr "$LAST_WF_OUT" qa-verify.md task/qa-verify.md.example T712
assert_tpl_ptr "$LAST_WF_OUT" repro task/repro.md.example T712

check_wf_brief T713 iteration "notes.md / research.md" "options-and-tradeoffs · recommendation · open-questions"
assert_tpl_ptr "$LAST_WF_OUT" notes.md discussion/notes.md.example T713
assert_tpl_ptr "$LAST_WF_OUT" research.md discussion/research.md.example T713

check_wf_brief T714 docs "kickoff.md / qa-verify.md" "qa-verify.md · check · docs-build"
assert_tpl_ptr "$LAST_WF_OUT" kickoff.md task/kickoff.md.example T714
assert_tpl_ptr "$LAST_WF_OUT" qa-verify.md task/qa-verify.md.example T714

check_wf_brief T715 chore "kickoff.md / qa-verify.md" "qa-verify.md · check"
assert_tpl_ptr "$LAST_WF_OUT" kickoff.md task/kickoff.md.example T715
assert_tpl_ptr "$LAST_WF_OUT" qa-verify.md task/qa-verify.md.example T715

check_wf_brief T716 refactor "kickoff.md / prd.md / qa-verify.md" "qa-verify.md · regression-test · check"
assert_tpl_ptr "$LAST_WF_OUT" kickoff.md task/kickoff.md.example T716
assert_tpl_ptr "$LAST_WF_OUT" prd.md task/prd.md.example T716
assert_tpl_ptr "$LAST_WF_OUT" qa-verify.md task/qa-verify.md.example T716

# 未声明 / 未知类型：旧口径提示 + 既有产物指针，不崩；既有输出段逐字不回归
OUT="$(run_wf_brief T717)"; RC=$?
t4_assert_eq "0" "$RC" "T722 AC2 未声明 workflow brief rc=0"
t4_assert_contains "$OUT" "## 模板与门禁" "T722 AC2 未声明含模板与门禁段"
t4_assert_contains "$OUT" '- 工作流：未声明（旧口径：kickoff.md / prd.md；可在任务目录写 workflow.txt 声明 feat/fix/iteration/docs/chore/refactor）' "T722 AC2 未声明旧口径提示"
t4_assert_contains "$OUT" '- 必交产物：kickoff.md / prd.md' "T722 AC2 未声明既有产物行"
t4_assert_contains "$OUT" '- 门禁：—（未声明 workflow）' "T722 AC2 未声明门禁占位"
t4_assert_contains "$OUT" '  - kickoff.md → $NAO_SKILLS/.agents/templates/task/kickoff.md.example' "T722 AC2 未声明 kickoff 模板指针"
t4_assert_contains "$OUT" '  - prd.md → $NAO_SKILLS/.agents/templates/task/prd.md.example' "T722 AC2 未声明 prd 模板指针"
LEGACY_ACT="$(printf '%s\n' "$OUT" | awk '/^## 模板与门禁$/{exit} {print}' | sed -e '${/^$/d;}')"
EXPECT_LEGACY="$(cat <<'EXP'
- 任务：T717 · 未声明 workflow
- 状态：待开工
- 负责人：pm
- 分支：—
- 任务目录：tasks/T717-undeclared/
- 目标：未声明夹具目标。
- worktree：（无）
- 最近提交：（无）
- 文档：kickoff.md / prd.md

## 已确认决策
（未记录）

## 未决问题
（未记录）

## 下一步
（未记录）

## 验收标准
- AC1: T717 夹具 AC。
EXP
)"
t4_assert_eq "$EXPECT_LEGACY" "$LEGACY_ACT" "T722 AC2 既有 brief 输出段逐字不回归（仅末尾新增段）"
t4_assert_eq "## 模板与门禁" "$(printf '%s\n' "$OUT" | grep '^## ' | tail -1)" "T722 AC2 新增段位于既有输出末尾"

OUT="$(run_wf_brief T718)"; RC=$?
t4_assert_eq "0" "$RC" "T722 AC2 未知 workflow brief rc=0（不崩）"
t4_assert_contains "$OUT" '- 工作流：bogus（未知类型；旧口径：kickoff.md / prd.md；可在任务目录写 workflow.txt 声明 feat/fix/iteration/docs/chore/refactor）' "T722 AC2 未知类型点名并给旧口径"
t4_assert_contains "$OUT" '- 必交产物：kickoff.md / prd.md' "T722 AC2 未知类型既有产物行"
t4_assert_contains "$OUT" '  - kickoff.md → $NAO_SKILLS/.agents/templates/task/kickoff.md.example' "T722 AC2 未知类型 kickoff 模板指针"

# 缺模板不静默：删模板副本后 brief 标缺模板
MISS_ROOT="$FX/miss-root"
mkdir -p "$MISS_ROOT/.agents"
cp -r "$R/.agents/scripts" "$MISS_ROOT/.agents/scripts"
cp -r "$R/.agents/templates" "$MISS_ROOT/.agents/templates"
cp "$R/.agents/workflows.yaml" "$MISS_ROOT/.agents/workflows.yaml"
rm -f "$MISS_ROOT/.agents/templates/task/qa-verify.md.example"
OUT="$( cd "$WF" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" \
  NAO_FLEET="$MISS_ROOT" bash "$MISS_ROOT/.agents/scripts/nao-fleet.sh" tasks brief T711 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "T722 AC2 缺模板时 brief 仍 rc=0"
t4_assert_contains "$OUT" '  - qa-verify.md → 缺模板（$NAO_SKILLS/.agents/templates/task/qa-verify.md.example）' "T722 AC2 映射模板缺失标缺模板（不静默）"

# 变异自证（≥2 组）：去模板段 / 去模板指针 / 去 canonical 门禁行 ⇒ 对应断言必红
MUT_BRIEF="$FX/mut-brief"
t4_fleet_clone "$R/.agents/scripts" "$MUT_BRIEF" >/dev/null || { t4_bad "T722 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/## 模板与门禁/## 模板占位/' "$MUT_BRIEF/fleet/lib/tasks.sh"
MUT_OUT="$( cd "$WF" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" bash "$MUT_BRIEF/nao-fleet.sh" tasks brief T711 2>&1 )"
t4_assert_not_contains "$MUT_OUT" "## 模板与门禁" "T722 变异① 去模板段 ⇒ 段标题断言必红"
MUT_BRIEF2="$FX/mut-brief2"
t4_fleet_clone "$R/.agents/scripts" "$MUT_BRIEF2" >/dev/null || { t4_bad "T722 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's#      prd.md) rel="task/prd.md.example" ;;##' "$MUT_BRIEF2/fleet/lib/tasks.sh"
MUT_OUT2="$( cd "$WF" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" bash "$MUT_BRIEF2/nao-fleet.sh" tasks brief T711 2>&1 )"
t4_assert_not_contains "$MUT_OUT2" '  - prd.md → $NAO_SKILLS/.agents/templates/task/prd.md.example' "T722 变异② 去模板指针 ⇒ 指针断言必红"
MUT_TPL="$FX/qa-verify-mut.md.example"
cp "$TPL_QA" "$MUT_TPL"
sed -i '/^- 门禁结果：/d' "$MUT_TPL"
t4_assert_eq "0" "$(grep -cF -- '- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0' "$MUT_TPL" || true)" "T722 变异③ 去 canonical 门禁行 ⇒ 模板内容断言必红"

t4_exit
