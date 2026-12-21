#!/usr/bin/env bash
# 用例 79 —— T645 `.nao-fleet` 任务层：索引解析 / 校验 / 编号 / init / Roadmap 模板
#
# 判据：
#   ① 合法索引：T/E/D 三段可解析；next_id 按前缀递增
#   ② 校验：幽灵目录 / 重复 ID / Epic 子任务缺失 ⇒ 点名（check warn-only 用）
#   ③ 坏行：段外 / 列数 / 状态非法 ⇒ parse rc≠0，点名行号
#   ④ init：生成 .nao-fleet 骨架，.gitignore 只忽略 local/
#   ⑤ 无 .nao-fleet ⇒ legacy 布局；Roadmap 模板/规则存在
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/tasks/T1-demo" "$FX/.nao-fleet/epics/E1-demo" "$FX/.nao-fleet/discussions/D1-demo"
cat > "$FX/.nao-fleet/task-idx.md" <<'EOF'
# idx

## Tasks
- T1 · demo task · 进行中 · pm · feat/1-demo · tasks/T1-demo/

## Epics
- E1 · demo epic · 进行中 · pm · — · epics/E1-demo/

## Discussions
- D1 · demo discussion · open · pm · — · discussions/D1-demo/
EOF
cat > "$FX/.nao-fleet/epics/E1-demo/epic.md" <<'EOF'
# Epic
- T1 · demo
EOF

run_idx() { ( cd "$FX" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks-index.sh"
  "$@"
' _ "$@" ); }

OUT="$(run_idx tasks_index_parse "$FX/.nao-fleet/task-idx.md" 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① 合法索引 parse rc=0"
t4_assert_eq "1" "$(printf '%s\n' "$OUT" | awk -F'\t' '$1=="T" && $3=="T1" && $4=="进行中" {n++} END {print n+0}')" "① 解析出 T 行"
t4_assert_eq "1" "$(printf '%s\n' "$OUT" | awk -F'\t' '$1=="E" && $3=="E1" && $4=="进行中" {n++} END {print n+0}')" "① 解析出 E 行"
t4_assert_eq "1" "$(printf '%s\n' "$OUT" | awk -F'\t' '$1=="D" && $3=="D1" && $4=="open" {n++} END {print n+0}')" "① 解析出 D 行"

t4_assert_eq "T2" "$(run_idx tasks_index_next_id T)" "① T 下一号 = T2"
t4_assert_eq "E2" "$(run_idx tasks_index_next_id E)" "① E 下一号 = E2"

OUT="$(run_idx tasks_index_validate 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "② 合法布局 validate rc=0"
t4_assert_eq "" "$OUT" "② 合法布局零输出"

# ---------------------------------------------------------------- ② 校验负控
rm -rf "$FX/.nao-fleet/tasks/T1-demo"
OUT="$(run_idx tasks_index_validate 2>&1)"
t4_assert_contains "$OUT" "目录不存在: tasks/T1-demo/" "② 幽灵目录点名"
mkdir -p "$FX/.nao-fleet/tasks/T1-demo"

cat > "$FX/.nao-fleet/task-idx.md" <<'EOF'
## Tasks
- T1 · a · 进行中 · pm · feat/1 · tasks/T1-demo/
- T1 · b · 进行中 · pm · feat/1 · tasks/T1-demo/
## Epics
## Discussions
EOF
OUT="$(run_idx tasks_index_validate 2>&1)"
t4_assert_contains "$OUT" "重复 ID: T1" "② 重复 ID 点名"

cat > "$FX/.nao-fleet/task-idx.md" <<'EOF'
## Tasks
- T1 · a · 进行中 · pm · feat/1 · tasks/T1-demo/
## Epics
- E1 · e · 进行中 · pm · — · epics/E1-demo/
## Discussions
EOF
OUT="$(run_idx tasks_index_validate 2>&1)"
t4_assert_contains "$OUT" "目录未在 task-idx.md/task-archive.md 登记: discussions/D1-demo/" "② 目录无索引行点名"

cat > "$FX/.nao-fleet/epics/E1-demo/epic.md" <<'EOF'
# Epic
- T99 · missing
EOF
OUT="$(run_idx tasks_index_validate 2>&1)"
t4_assert_contains "$OUT" "Epic 子任务不存在: T99" "② Epic 子任务缺失点名"
printf '# Epic\n- T1 · demo\n' > "$FX/.nao-fleet/epics/E1-demo/epic.md"

# ---------------------------------------------------------------- ③ 坏行
cat > "$FX/.nao-fleet/task-idx.md" <<'EOF'
- T1 · 段外 · 进行中 · pm · feat/1 · tasks/T1-demo/
## Tasks
- T2 · 列数不足 · 进行中
EOF
OUT="$(run_idx tasks_index_parse "$FX/.nao-fleet/task-idx.md" 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "③ 坏行 parse rc≠0"
t4_assert_contains "$OUT" "不在 Tasks/Epics/Discussions 段内" "③ 段外行点名"
t4_assert_contains "$OUT" "须 6 段" "③ 列数不足点名"

# ---------------------------------------------------------------- ④ init 骨架
LAB="$FX/init"; mkdir -p "$LAB"
node "$T4_ROOT/bin/nao-skill.js" init "$LAB" --no-entry >/dev/null 2>&1; RC=$?
t4_assert_eq "0" "$RC" "④ init rc=0"
t4_assert_file "$LAB/.nao-fleet/task-idx.md" "④ 生成 task-idx.md"
t4_assert_file "$LAB/.nao-fleet/task-archive.md" "④ 生成 task-archive.md"
t4_assert_file "$LAB/.nao-fleet/config.yaml" "④ 生成 config.yaml"
for d in tasks epics discussions local; do
  t4_assert_eq "1" "$([[ -d "$LAB/.nao-fleet/$d" ]] && echo 1 || echo 0)" "④ 生成 $d/"
done
t4_assert_contains "$(cat "$LAB/.gitignore" 2>/dev/null || true)" ".nao-fleet/local/" "④ gitignore 只挡 local/"
t4_assert_eq "0" "$(grep -cE '^\.nao-fleet/?$' "$LAB/.gitignore" 2>/dev/null || true)" "④ 不忽略整个 .nao-fleet"

# ---------------------------------------------------------------- ⑤ legacy + Roadmap
OUT="$( cd "$FX" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  printf "%s\n" "$TASKS_LAYOUT"
' )"
t4_assert_contains "$OUT" "nao-fleet" "⑤ 有索引 ⇒ 新布局"
LEG="$FX/legacy"; mkdir -p "$LEG"
OUT="$( cd "$LEG" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  printf "%s\n" "$TASKS_LAYOUT"
' )"
t4_assert_contains "$OUT" "legacy" "⑤ 无索引 ⇒ legacy"

t4_assert_contains "$(cat "$T4_ROOT/.agents/templates/task/kickoff.md.example")" "## 执行路线（可选 · 多角色）" "⑤ 开工卡模板含 Roadmap"
t4_assert_contains "$(cat "$T4_ROOT/.agents/checklists/deliverable-docs.md")" "不写状态、不打勾" "⑤ Roadmap 规则含不打卡"

t4_exit
