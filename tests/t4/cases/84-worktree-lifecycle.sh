#!/usr/bin/env bash
# 用例 84 —— T653 worktree 生命周期：config worktree / setup(shared+include) / status 展示 / cleanup --worktrees
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"
FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
cd "$FX" || t4_blocked "无法进入夹具"
git init -q; git config user.email t4@example.com; git config user.name t4
echo base > README.md; git add .; git commit -qm init
mkdir -p .nao-fleet/tasks/T1-demo node_modules/pkg data
echo env > .env; echo x > node_modules/pkg/x; echo y > data/y
cat > .nao-fleet/task-idx.md <<'IDX'
## Tasks
- T1 · demo · 进行中 · pm · — · tasks/T1-demo/
## Epics
## Discussions
IDX
cat > .nao-fleet/config.yaml <<'CFG'
version: 1
worktree:
  setup: touch setup-ran
  shared_dirs: [node_modules, data]
  include: [.env]
CFG

# ① config 解析
OUT="$( cd "$FX" && NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  config_load
  printf "setup=%s\nshared=%s\ninclude=%s\n" "$CFG_WORKTREE_SETUP" "${CFG_WORKTREE_SHARED_DIRS[*]}" "${CFG_WORKTREE_INCLUDE[*]}"
' )"
t4_assert_contains "$OUT" "setup=touch setup-ran" "① worktree.setup 解析"
t4_assert_contains "$OUT" "shared=node_modules data" "① shared_dirs 解析"
t4_assert_contains "$OUT" "include=.env" "① include 解析"

run_wt() { ( cd "$FX" && NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/.state" bash "$R/.agents/scripts/nao-worktree.sh" "$@" 2>&1 ); }
OUT="$(run_wt create T1)"; RC=$?
t4_assert_eq "0" "$RC" "② create rc=0"
WT="$(run_wt path T1)"; RC=$?
t4_assert_eq "0" "$RC" "② path rc=0"
t4_assert_eq "1" "$([[ -d "$WT" ]] && echo 1 || echo 0)" "② worktree 存在"

# ② setup：shared 软链 / include 拷贝 / setup 命令；重跑新增 0
OUT="$(run_wt setup T1)"; RC=$?
t4_assert_eq "0" "$RC" "② setup rc=0"
t4_assert_eq "1" "$([[ -L "$WT/node_modules" ]] && echo 1 || echo 0)" "② shared_dirs 建软链"
t4_assert_eq "1" "$([[ -L "$WT/data" ]] && echo 1 || echo 0)" "② 多 shared 目录建软链"
t4_assert_eq "1" "$([[ -f "$WT/.env" && ! -L "$WT/.env" ]] && echo 1 || echo 0)" "② include 拷贝文件"
t4_assert_eq "1" "$([[ -f "$WT/setup-ran" ]] && echo 1 || echo 0)" "② setup 命令执行"
OUT="$(run_wt setup T1)"; RC=$?
t4_assert_eq "0" "$RC" "② setup 二次 rc=0"
t4_assert_contains "$OUT" "shared/include 新增 0 项" "② setup 幂等（二次新增 0）"

# ③ status 展示（静态接线；无 sidecar 零输出）
t4_assert_contains "$(cat "$R/.agents/scripts/fleet/lib/status.sh")" "== 任务工作区 ==" "③ status 有任务工作区节"
t4_assert_contains "$(cat "$R/.agents/scripts/fleet/lib/status.sh")" "worktree_sidecar" "③ status 读取 worktree sidecar"

# ④ cleanup --worktrees：默认拒绝脏（setup 产物），--force 清理；重复 effect=0
OUT="$( cd "$FX" && NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/.state" bash "$R/.agents/scripts/nao-fleet.sh" cleanup --worktrees 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "④ 脏 worktree 默认拒绝清理（rc≠0）"
t4_assert_contains "$OUT" "cleanup 跳过 T1" "④ 脏保护点名任务"
t4_assert_eq "1" "$([[ -d "$WT" ]] && echo 1 || echo 0)" "④ 拒绝后 worktree 仍在"
OUT="$( cd "$FX" && NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/.state" bash "$R/.agents/scripts/nao-fleet.sh" cleanup --worktrees --force 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "④ --force 清理 rc=0"
t4_assert_eq "0" "$([[ -d "$WT" ]] && echo 1 || echo 0)" "④ --force 后 worktree 移除"
OUT="$( cd "$FX" && NAO_FLEET="$R" NAO_FLEET_META_DIR="$FX/.state" bash "$R/.agents/scripts/nao-fleet.sh" cleanup --worktrees 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "④ 空记录 cleanup rc=0"
t4_assert_contains "$OUT" "effect=0" "④ 重复 cleanup effect=0"

# ⑤ --worktrees 仅 cleanup 用
OUT="$( cd "$FX" && NAO_FLEET="$R" bash "$R/.agents/scripts/nao-fleet.sh" status --worktrees 2>&1 )"; RC=$?
t4_assert_ne "0" "$RC" "⑤ 非 cleanup 带 --worktrees 拒绝"

t4_exit
