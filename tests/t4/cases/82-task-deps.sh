#!/usr/bin/env bash
# 用例 82 —— T651 任务依赖图：deps.md / tasks ready / tasks blocked / 未知与循环 fail loud
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
t4_require_cmd node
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
printf '  feat  \n' > "$FX/.nao-fleet/tasks/T1-a/workflow.txt"
printf 'docs\n' > "$FX/.nao-fleet/tasks/T5-e/workflow.txt"
cat > "$FX/.nao-fleet/task-archive.md" <<'ARCH'
## done
- T0 · done task · 已合并 · 2026-12-22 · tasks/T0-done/
ARCH
run_t() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" tasks "$@" 2>&1 ); }
T_RC=0; T_OUT=""; T_ERR=""
run_t_split() {
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" \
      bash "$R/.agents/scripts/nao-fleet.sh" tasks "$@" ) >"$of" 2>"$ef"
  T_RC=$?; T_OUT="$(cat "$of")"; T_ERR="$(cat "$ef")"; rm -f "$of" "$ef"
}
json_eval() { # <json> <js 表达式（以 j 开头）>
  printf '%s' "$1" | node -e '
const fs=require("fs");
const j=JSON.parse(fs.readFileSync(0,"utf8"));
const v=eval(process.argv[1]);
process.stdout.write(v===undefined?"undefined":(typeof v==="string"?v:JSON.stringify(v)));
' "$2" 2>/dev/null
}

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

# ⑤ 无 --json 文本逐字不回归
run_t_split ready
t4_assert_eq "0" "$T_RC" "⑤ ready 文本 rc=0"
t4_assert_eq "" "$T_ERR" "⑤ ready 文本 stderr 空"
t4_assert_eq $'- T1 · a task · 待开工 · pm · 无阻塞\n- T4 · d task · 待开工 · pm · 无阻塞\n- T5 · e task · 待开工 · pm · 无阻塞\n- T7 · g task · 待开工 · pm · 无阻塞\n- T8 · h task · 待开工 · pm · 无阻塞\n- T9 · i task · 待开工 · pm · 无阻塞' "$T_OUT" "⑤ ready 文本逐字不变"
run_t_split blocked
t4_assert_eq "0" "$T_RC" "⑤ blocked 文本 rc=0"
t4_assert_eq "" "$T_ERR" "⑤ blocked 文本 stderr 空"
t4_assert_eq $'- T2 · b task · 待开工 · pm · 阻塞: T1(待开工)\n- T6 · f task · 待开工 · pm · 阻塞: T5(待开工)' "$T_OUT" "⑤ blocked 文本逐字不变"

# ⑥ tasks ready|blocked --json（schema:1；workflow/blocking 同源）
run_t_split ready --json
t4_assert_eq "0" "$T_RC" "⑥ ready --json rc=0"
t4_assert_eq "" "$T_ERR" "⑥ ready --json stderr 空"
t4_assert_eq "1" "$(json_eval "$T_OUT" 'j.schema')" "⑥ ready --json schema=1"
t4_assert_eq "ready" "$(json_eval "$T_OUT" 'j.mode')" "⑥ ready --json mode=ready"
t4_assert_eq '["T1","T4","T5","T7","T8","T9"]' "$(json_eval "$T_OUT" 'j.items.map(x=>x.id)')" "⑥ ready --json items 仅含就绪任务"
t4_assert_eq '["id","title","status","owner","branch","path","workflow","blocking"]' \
  "$(json_eval "$T_OUT" 'Object.keys(j.items[0])')" "⑥ ready --json item 字段完整且顺序稳定"
t4_assert_eq "a task" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").title')" "⑥ item.title"
t4_assert_eq "待开工" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").status')" "⑥ item.status"
t4_assert_eq "pm" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").owner')" "⑥ item.owner"
t4_assert_eq "—" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").branch')" "⑥ item.branch"
t4_assert_eq "tasks/T1-a/" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").path')" "⑥ item.path"
t4_assert_eq "feat" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").workflow')" "⑥ workflow 声明值（首行去空白）"
t4_assert_eq "未声明" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T4").workflow')" "⑥ workflow 未声明=未声明"
t4_assert_eq "docs" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T5").workflow')" "⑥ workflow 声明 docs"
t4_assert_eq "[]" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T1").blocking')" "⑥ ready blocking 恒为 []"

run_t_split blocked --json
t4_assert_eq "0" "$T_RC" "⑥ blocked --json rc=0"
t4_assert_eq "" "$T_ERR" "⑥ blocked --json stderr 空"
t4_assert_eq "1" "$(json_eval "$T_OUT" 'j.schema')" "⑥ blocked --json schema=1"
t4_assert_eq "blocked" "$(json_eval "$T_OUT" 'j.mode')" "⑥ blocked --json mode=blocked"
t4_assert_eq '["T2","T6"]' "$(json_eval "$T_OUT" 'j.items.map(x=>x.id)')" "⑥ blocked --json items 含阻塞任务"
t4_assert_eq '[{"id":"T1","status":"待开工"}]' "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T2").blocking')" "⑥ blocked blocking 含 id/status（blocked-by）"
t4_assert_eq '[{"id":"T5","status":"待开工"}]' "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T6").blocking')" "⑥ blocked blocking 含 id/status（blocks）"
t4_assert_eq "未声明" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T2").workflow')" "⑥ blocked workflow 未声明"
t4_assert_eq "tasks/T2-b/" "$(json_eval "$T_OUT" 'j.items.find(x=>x.id==="T2").path')" "⑥ blocked item.path"

# ⑥ 非法参数 rc=2 且 stdout 空
run_t_split ready --bogus
t4_assert_eq "2" "$T_RC" "⑥ tasks ready 非法参数 rc=2"
t4_assert_eq "" "$T_OUT" "⑥ 非法参数 stdout 空"
t4_assert_contains "$T_ERR" "仅接受 --json" "⑥ 非法参数 stderr 点名"
run_t_split ready --json extra
t4_assert_eq "2" "$T_RC" "⑥ ready --json extra rc=2"
t4_assert_eq "" "$T_OUT" "⑥ ready --json extra stdout 空"
run_t_split --json ready
t4_assert_eq "2" "$T_RC" "⑥ tasks --json ready rc=2（位置非法）"
t4_assert_eq "" "$T_OUT" "⑥ tasks --json ready stdout 空"
run_t_split ready --json --json
t4_assert_eq "2" "$T_RC" "⑥ 重复 --json rc=2"
t4_assert_eq "" "$T_OUT" "⑥ 重复 --json stdout 空"
run_t_split blocked extra
t4_assert_eq "2" "$T_RC" "⑥ blocked 多余参数 rc=2"

# 未知依赖
printf -- '- blocked-by: T99\n' > "$FX/.nao-fleet/tasks/T7-g/deps.md"
OUT="$(run_t ready)"; RC=$?
t4_assert_ne "0" "$RC" "③ 未知依赖 rc≠0"
t4_assert_contains "$OUT" "未知依赖任务: T99" "③ 未知依赖点名"
run_t_split ready --json
t4_assert_ne "0" "$T_RC" "⑥ 未知依赖 ready --json rc≠0"
t4_assert_eq "" "$T_OUT" "⑥ 未知依赖失败 stdout 不输出半截 JSON"
t4_assert_contains "$T_ERR" "未知依赖任务: T99" "⑥ 未知依赖错误在 stderr"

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
run_t_split blocked --json
t4_assert_ne "0" "$T_RC" "⑥ 循环依赖 blocked --json rc≠0"
t4_assert_eq "" "$T_OUT" "⑥ 循环依赖失败 stdout 不输出半截 JSON"
t4_assert_contains "$T_ERR" "依赖循环" "⑥ 循环依赖错误在 stderr"

# ⑥ 边界：空结果文本「（无）」与 JSON items=[]
rm -f "$FX/.nao-fleet/tasks/T8-h/deps.md"
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T8 · h task · 进行中 · pm · — · tasks/T8-h/
## Epics
## Discussions
IDX
run_t_split ready
t4_assert_eq "0" "$T_RC" "⑥ 空结果 ready rc=0"
t4_assert_eq "（无）" "$T_OUT" "⑥ 空结果文本仍为（无）"
run_t_split ready --json
t4_assert_eq "0" "$T_RC" "⑥ 空结果 ready --json rc=0"
t4_assert_eq "[]" "$(json_eval "$T_OUT" 'j.items')" "⑥ 空结果 ready --json items=[]"
run_t_split blocked --json
t4_assert_eq "0" "$T_RC" "⑥ 空结果 blocked --json rc=0"
t4_assert_eq "[]" "$(json_eval "$T_OUT" 'j.items')" "⑥ 空结果 blocked --json items=[]"

# ⑦ 变异自证：去 workflow/blocking 字段 ⇒ 原断言必红（复原含 ready/blocked 的最小索引）
cat > "$FX/.nao-fleet/task-idx.md" <<'IDX'
## Tasks
- T1 · a task · 待开工 · pm · — · tasks/T1-a/
- T2 · b task · 待开工 · pm · — · tasks/T2-b/
- T4 · d task · 待开工 · pm · — · tasks/T4-d/
- T5 · e task · 待开工 · pm · — · tasks/T5-e/
- T6 · f task · 待开工 · pm · — · tasks/T6-f/
## Epics
## Discussions
IDX
MUT82="$FX/mut82"
t4_fleet_clone "$R/.agents/scripts" "$MUT82" >/dev/null || { t4_bad "⑦ 变异夹具：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'workflow: f[7],' "$MUT82/fleet/lib/tasks.sh" || true)" "⑦ 变异锚点：workflow 字段恰 1 处"
t4_assert_eq "1" "$(grep -cF 'blocking: []' "$MUT82/fleet/lib/tasks.sh" || true)" "⑦ 变异锚点：blocking 字段恰 1 处"
sed -i 's/workflow: f\[7\], //; s/blocking: \[\]//' "$MUT82/fleet/lib/tasks.sh"
MUT82_READY="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  bash "$MUT82/nao-fleet.sh" tasks ready --json 2>/dev/null )"
t4_assert_contains "$MUT82_READY" '"schema":1' "⑦ 变异 ready --json 仍出 JSON"
t4_assert_contains "$MUT82_READY" '"id":"T1"' "⑦ 变异 ready --json 夹具非空（含 T1）"
t4_assert_not_contains "$MUT82_READY" '"workflow":"feat"' "⑦ 变异自证：去 workflow 字段 ⇒ 原 workflow 断言必红"
t4_assert_not_contains "$MUT82_READY" '"blocking":[]' "⑦ 变异自证：去 blocking 字段 ⇒ 原 blocking 断言必红"
MUT82_BLOCKED="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  bash "$MUT82/nao-fleet.sh" tasks blocked --json 2>/dev/null )"
t4_assert_eq "" "$MUT82_BLOCKED" "⑦ 变异自证：去 blocking 字段 ⇒ blocked 无输出（原 id/blocking 断言必红）"
t4_assert_not_contains "$MUT82_BLOCKED" '"blocking":[{"id"' "⑦ 变异自证：blocked blocking 断言必红"

t4_exit
