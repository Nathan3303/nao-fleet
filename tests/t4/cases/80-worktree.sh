#!/usr/bin/env bash
# 用例 80 —— T647 worktree 任务工作区：create/list/path/remove + ensure 解析
#
# 判据：
#   ① create：真实 git worktree + 分支 + sidecar；未知任务 fail loud
#   ② list/path：输出任务、分支、路径
#   ③ 脏 worktree 默认拒绝删除；--force 才删；记录消失
#   ④ ensure 静态：有 worktree_task_path 解析；无 --task 不改变旧路径
#   ⑤ `.nao-fleet/local/` 被 gitignore
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
cd "$FX" || t4_blocked "无法进入夹具"
git init -q; git config user.email t4@example.com; git config user.name t4
echo demo > README.md; git add .; git commit -qm init
mkdir -p .nao-fleet/tasks/T1-demo
printf '## Tasks\n- T1 · demo · 进行中 · pm · — · tasks/T1-demo/\n## Epics\n## Discussions\n' > .nao-fleet/task-idx.md

run_wt() {
  ( cd "$FX" && NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/state" \
      bash "$R/.agents/scripts/nao-worktree.sh" "$@" )
}

OUT="$(run_wt create T1 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "① create rc=0"
WT_PATH="$(run_wt path T1 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "② path rc=0"
t4_assert_eq "1" "$([[ -d "$WT_PATH" ]] && echo 1 || echo 0)" "① worktree 目录存在"
t4_assert_eq "1" "$([[ -n "$(git -C "$FX" worktree list | grep -F "$WT_PATH" || true)" ]] && echo 1 || echo 0)" "① git worktree 已注册"
t4_assert_eq "1" "$([[ -f "$FX/.nao-fleet/local/worktrees.tsv" ]] && echo 1 || echo 0)" "① sidecar 已写"

LIST="$(run_wt list 2>&1)"
t4_assert_contains "$LIST" "T1 · ok" "② list 显示任务"
t4_assert_contains "$LIST" "feat/1-demo" "② list 显示分支"
t4_assert_contains "$LIST" "$WT_PATH" "② list 显示路径"

run_wt create T1 >/dev/null 2>&1; RC=$?
t4_assert_ne "0" "$RC" "① 重复 create rc≠0"
run_wt create T99 >/dev/null 2>&1; RC=$?
t4_assert_ne "0" "$RC" "① 未知任务 create rc≠0"

# ---------------------------------------------------------------- ③ 脏保护
echo dirty > "$WT_PATH/dirty.txt"
run_wt remove T1 >/dev/null 2>&1; RC=$?
t4_assert_ne "0" "$RC" "③ 脏 worktree 默认拒绝删除"
t4_assert_eq "1" "$([[ -d "$WT_PATH" ]] && echo 1 || echo 0)" "③ 拒绝后目录仍在"
run_wt remove T1 --force >/dev/null 2>&1; RC=$?
t4_assert_eq "0" "$RC" "③ --force 删除 rc=0"
t4_assert_eq "0" "$([[ -d "$WT_PATH" ]] && echo 1 || echo 0)" "③ 目录已移除"
t4_assert_eq "" "$(grep -F $'T1\t' "$FX/.nao-fleet/local/worktrees.tsv" 2>/dev/null || true)" "③ sidecar 记录已删"

# ---------------------------------------------------------------- ④ ensure 静态
ENSURE="$R/.agents/scripts/fleet/lib/ensure.sh"
t4_assert_contains "$(cat "$ENSURE")" "worktree_task_path" "④ ensure 解析 worktree"
t4_assert_contains "$(cat "$ENSURE")" "explicit_repo" "④ 显式 @repo 不被 worktree 覆盖"

# ---------------------------------------------------------------- ⑤ gitignore
t4_assert_contains "$(cat "$R/.gitignore")" ".nao-fleet/local/" "⑤ 仓库 gitignore 含 local"

t4_exit
