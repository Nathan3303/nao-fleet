#!/usr/bin/env bash
# 用例 67 —— T629 / Issue #354 · 台账只读读取器（`.agents/scripts/fleet/lib/tasks.sh`）
#
# 被测：`nao-fleet.sh tasks status` / `tasks status <号>` / `tasks stale`（只读；证据只从 git 读）。
# 契约源：`docs/T629-ledger-redesign/prd.md` §五 / AC1–AC9；结构正文：`checklists/deliverable-docs.md` §十一。
#
# 断言分组（作用域写进标签）：
#   AC1 主路径：5 字段 + ahead 数 + 最后提交（时间 + subject）+ 工作区干净；`status <号>` 只出该任务
#   AC4 非 git 仓：台账照常输出 + 明示「证据层不可用（非 git 仓）」+ rc=0
#   AC5 未 fetch：用本地 ref 算 ahead + 明示「未 fetch / 可能过期」+ rc=0；零网络（静态 + 黑洞 URL + timeout）
#   AC3 严格解析：删一列 ⇒ 点名 `文件:行` + rc!=0 + stdout 不含该行字段（不吐半截看板）
#   AC6 旧表头：旧 6 列 ⇒ 「旧 6 列…需按 5 列看板迁移」+ rc!=0，不崩
#   AC7 重复任务号 ⇒ 点名并 rc!=0
#   AC8 反向发现：`origin/feat/t999-x` 有分支、台账无 T999 ⇒ 单独列出 + rc!=0
#   AC9 账实不符：台账进行中但分支缺失 ⇒ 标「账实不符（分支缺失）」+ 仲裁指路
#   五态 wired（派单②）：非 git / 无 origin / 未 fetch / 0 个 feat 分支 / 分支存在但 0 提交
#   AC2/AC12：`pm-operations.md` §一 push 半句 + §三 战况重建五步；`check` rc 与 G-B 指针闸不被点名
#   AC11：本仓 `check` rc=0（warn-only 纪律未变；探针承重由 cases/54 覆盖）
#
# 变异自证（三条，全部在整棵 scripts 副本上改一处再跑同一故障夹具）：
#   M1 把看板列数判据 5 改成 4 ⇒ AC3 的「删一列必红」消失（rc 变 0）
#   M2 删掉旧 6 列表头识别 ⇒ AC6 的 rc!=0 消失
#   M3 把解析错误的 `return 1` 改成 `return 0` ⇒ 同一坏行 stdout 出现 T629（AC3 的「不输出」承重）
#
# 后端无关：只跑 bash + git（本地 bare 仓当 origin，零网络）；不建 terminal server、不 exec 真 pi。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"
TASKS_MOD_TREE="$T4_ROOT/.agents/scripts"
t4_assert_file "$FLEET" "前置：nao-fleet.sh 存在"
t4_assert_file "$TASKS_MOD_TREE/fleet/lib/tasks.sh" "前置：fleet/lib/tasks.sh 存在"
t4_require_cmd git

LAB="$T4_CACHE_DIR/lab67-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

t67_exit_trap() {
  local rc=$?
  trap - EXIT
  if [ "$rc" = "0" ]; then t4_cache_cleanup 2>/dev/null || true; fi
  exit "$rc"
}
trap t67_exit_trap EXIT

C67_RC=0; C67_OUT=""; C67_ERR=""
c67_run() { # <cwd> [tasks 参数...] —— 结果写 C67_RC/C67_OUT/C67_ERR
  local d="$1"; shift
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$d" && env -u NAO_TASKS_STATE -u NAO_FLEET timeout 20 \
      bash "$FLEET" tasks "$@" ) >"$of" 2>"$ef"
  C67_RC=$?
  C67_OUT="$(cat "$of")"; C67_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}

c67_git() { # <dir> <git 参数...>
  local d="$1"; shift
  git -C "$d" -c user.name=t4 -c user.email=t4@example.invalid \
    -c commit.gpgsign=false -c init.defaultBranch=main "$@"
}
c67_init_repo() { # <dir> [<bare-origin>] —— 建 main + 1 条基础提交（可选挂 origin）
  local d="$1" origin="${2:-}"
  mkdir -p "$d/docs"
  git init -q -b main "$d" || return 1
  printf 'base\n' > "$d/README.md"
  c67_git "$d" add README.md
  c67_git "$d" commit -qm "base"
  if [[ -n "$origin" ]]; then c67_git "$d" remote add origin "$origin"; fi
}
# 台账夹具：<dir> <任务号> <状态> <持有者> <卡点> <分支> [额外看板行（完整 markdown 行）]
c67_ledger() {
  local d="$1" id="$2" status="$3" owner="$4" blocker="$5" branch="$6" extra="${7:-}"
  {
    printf '# 任务状态（夹具）\n\n'
    printf '## 批次索引（已完成批次 → 归档锚点）\n\n'
    printf '| 任务号 | 归档锚点 | 状态 | 完成日期 |\n'
    printf '| :--- | :--- | :--- | :--- |\n'
    printf '| T800 | `docs/tasks-archive.md#T800` | 已合并 | 2026-12-01 |\n\n'
    printf '## %s · fixture\n\n' "$id"
    printf '| 任务号 | 状态 | 持有者 | 卡点 | 分支 |\n'
    printf '| :--- | :--- | :--- | :--- | :--- |\n'
    printf '| %s | %s | %s | %s | %s |\n' "$id" "$status" "$owner" "$blocker" "$branch"
    [[ -z "$extra" ]] || printf '%s\n' "$extra"
  } > "$d/docs/tasks-state.md"
  printf '<a id="T800"></a>\n## T800 · 已归档夹具\n' > "$d/docs/tasks-archive.md"
}
# 建一个「已 fetch 的远端」：bare origin + main 已 push
c67_mk_origin() { # <dir> <origin-dir>
  git init -q --bare "$2"
  c67_init_repo "$1" "$2"
  c67_git "$1" push -q -u origin main
}
c67_branch() { # <dir> <branch> <n-commits> [--push]
  local d="$1" b="$2" n="$3" push="${4:-}" i
  c67_git "$d" checkout -q -b "$b"
  for ((i = 1; i <= n; i++)); do
    printf '%s %s\n' "$b" "$i" >> "$d/log.txt"
    c67_git "$d" add log.txt
    c67_git "$d" commit -qm "wip(354): step $i"
  done
  [[ "$push" == "--push" ]] && c67_git "$d" push -q -u origin "$b"
  return 0
}

# ============================================================ 夹具 A：AC1 主路径（origin + 3 提交）
A="$LAB/a"; AO="$LAB/a-origin.git"
c67_mk_origin "$A" "$AO"
c67_ledger "$A" T628 待开工 pm 等用户开工 — \
  '| T629 | 进行中 | rd-infra2 | 等 QA | feat/354-x |'
c67_git "$A" add docs/tasks-state.md docs/tasks-archive.md
c67_git "$A" commit -qm "docs: ledger fixture"
c67_git "$A" push -q origin main
c67_branch "$A" feat/354-x 3 --push

c67_run "$A" status
t4_assert_eq "0" "$C67_RC" "AC1 rc=0（主路径）"
t4_assert_contains "$C67_OUT" "T629 · 进行中 · rd-infra2 · 等 QA · feat/354-x" "AC1 看板 5 字段逐列输出"
t4_assert_contains "$C67_OUT" "T628 · 待开工 · pm · 等用户开工 · —" "AC1 待开工行同格式（分支 —）"
t4_assert_contains "$C67_OUT" "origin/feat/354-x · ahead 3" "AC1 ahead 数 = 3（origin/main..origin/feat/354-x）"
t4_assert_contains "$C67_OUT" "最后：" "AC1 输出最后提交时间"
t4_assert_contains "$C67_OUT" "wip(354): step 3" "AC1 输出最后提交 subject"
t4_assert_contains "$C67_OUT" "工作区：干净" "AC1 当前分支工作区干净"
c67_run "$A" status T629
t4_assert_contains "$C67_OUT" "T629 · 进行中" "AC1 status <号> 输出该任务"
t4_assert_not_contains "$C67_OUT" "T628 ·" "AC1 status <号> 不输出其它任务"
c67_run "$A" status T000
t4_assert_ne "0" "$C67_RC" "AC1 status <号> 未知任务 ⇒ rc!=0（不静默空）"
t4_assert_contains "$C67_ERR" "台账无 T000 行（看板共 2 个任务）" "D3 未知任务文案成句（点名看板任务数）"

# AC8 前置：A 里 stale 应账实相符（T629 有分支、无孤儿分支）
c67_run "$A" stale
t4_assert_eq "0" "$C67_RC" "AC8 前置：主路径 stale rc=0（账实相符）"

# ============================================================ D2 / AC1 remote-only 拓扑（断电新 PM：只 fetch 不 checkout）
RO="$LAB/remote-only"; RO_ORIGIN="$LAB/ro-origin.git"; RO_SRC="$LAB/ro-src"
git init -q --bare "$RO_ORIGIN"
c67_init_repo "$RO_SRC" "$RO_ORIGIN"
c67_ledger "$RO_SRC" T629 进行中 rd-infra2 "等 QA" "feat/354-x"
c67_git "$RO_SRC" add docs/tasks-state.md docs/tasks-archive.md
c67_git "$RO_SRC" commit -qm "docs: ledger"
c67_git "$RO_SRC" push -q -u origin main
c67_branch "$RO_SRC" feat/354-x 4 --push
c67_git "$RO_ORIGIN" symbolic-ref HEAD refs/heads/main   # bare 的 HEAD 指 main ⇒ clone 默认检出、远端 ref 齐全
git clone -q "$RO_ORIGIN" "$RO"
t4_assert_eq "" "$(git -C "$RO" for-each-ref --format='%(refname)' refs/heads/feat/)" \
  "D2 夹具自证：clone 只剩远端 ref（本地无 feat/* 分支 = 断电新 PM 场景）"
t4_assert_ne "" "$(git -C "$RO" for-each-ref --format='%(refname)' refs/remotes/origin/feat/)" \
  "D2 夹具自证：origin/feat/* 存在（有证据可读）"
c67_run "$RO" status
t4_assert_eq "0" "$C67_RC" "D2 remote-only status rc=0"
t4_assert_contains "$C67_OUT" "origin/feat/354-x · ahead 4" "D2 remote-only 用远端 ref 算 ahead"
t4_assert_contains "$C67_OUT" "已全部 push" "D2 remote-only 空 unpushed ⇒ 走「已全部 push」分支"
t4_assert_not_contains "$C67_OUT" "未 push" "D2 remote-only 不伪报「未 push <sha> 个提交」"
t4_assert_contains "$C67_OUT" "最后：" "D2 remote-only 仍出「最后：」（空字段不左移吞 last）"
t4_assert_contains "$C67_OUT" "wip(354): step 4" "D2 remote-only 最后提交 subject 正确"
t4_assert_contains "$C67_OUT" "工作区：—（非当前分支）" "D2 remote-only 不冒充当前分支工作区"

# ============================================================ AC8 反向发现（feat/t999-x 无台账行）
c67_git "$A" checkout -q main
c67_branch "$A" feat/t999-x 1 --push
c67_run "$A" stale
t4_assert_ne "0" "$C67_RC" "AC8 有分支无台账 ⇒ stale rc!=0"
t4_assert_contains "$C67_OUT" "反向发现" "AC8 单独一段「反向发现」"
t4_assert_contains "$C67_OUT" "origin/feat/t999-x" "AC8 点名孤儿分支"
t4_assert_contains "$C67_OUT" "ahead 1" "AC8 孤儿分支带 ahead 证据"
t4_assert_contains "$C67_OUT" "wip(354): step 1" "D2 反向发现行仍带最后提交 subject（不被空字段左移挤掉）"
c67_git "$A" checkout -q main
c67_git "$A" push -q origin --delete feat/t999-x
c67_git "$A" branch -D feat/t999-x >/dev/null 2>&1 || true

# ============================================================ AC3 严格解析（删一列 ⇒ 必红 + 不吐半截）
LED_A="$A/docs/tasks-state.md"
cp "$LED_A" "$LAB/ledger-a.bak"
sed -i 's/^| T629 | 进行中 | rd-infra2 | 等 QA | feat\/354-x |$/| T629 | 进行中 | rd-infra2 | feat\/354-x |/' "$LED_A"
c67_run "$A" status
t4_assert_ne "0" "$C67_RC" "AC3 看板行少一列 ⇒ rc!=0"
t4_assert_match "$C67_ERR" 'docs/tasks-state\.md:[0-9]+:' "AC3 报错点名 文件:行"
t4_assert_contains "$C67_ERR" "列数 4 ≠ 5" "AC3 点名列数不符（作用域 = 该行）"
t4_assert_not_contains "$C67_OUT" "T629" "AC3 stdout 不输出该行字段（不吐半截看板）"
t4_assert_not_contains "$C67_OUT" "进行中" "AC3 stdout 不出现伪造的状态字段"
t4_assert_eq "" "$C67_OUT" "AC3 严格模式 stdout 为空（连其它行也不吐半截）"
cp "$LAB/ledger-a.bak" "$LED_A"
c67_run "$A" status
t4_assert_eq "0" "$C67_RC" "AC3 还原后复绿（rc=0）"

# ============================================================ AC6 旧 6 列表头
cp "$LAB/ledger-a.bak" "$LED_A"
python3 - "$LED_A" <<'PY'
import sys
p=sys.argv[1]
s=open(p).read()
s=s.replace('| 任务号 | 状态 | 持有者 | 卡点 | 分支 |','| 任务号 | 目标 | 角色链 | 状态 | 完成日期 | 卡指针 |')
s=s.replace('| T629 | 进行中 | rd-infra2 | 等 QA | feat/354-x |','| T629 | 目标 | `pm` → `rd-infra2` | 进行中 | — | `docs/x.md` |')
open(p,'w').write(s)
PY
c67_run "$A" status
t4_assert_ne "0" "$C67_RC" "AC6 旧 6 列表头 ⇒ rc!=0"
t4_assert_contains "$C67_ERR" "旧 6 列" "AC6 报「旧格式」"
t4_assert_contains "$C67_ERR" "5 列看板迁移" "AC6 给出迁移指路（新表头）"
cp "$LAB/ledger-a.bak" "$LED_A"

# ============================================================ AC7 重复任务号
cp "$LAB/ledger-a.bak" "$LED_A"
printf '| T629 | 待开工 | pm | — | — |\n' >> "$LED_A"
c67_run "$A" status
t4_assert_ne "0" "$C67_RC" "AC7 同一任务号出现两次 ⇒ rc!=0"
t4_assert_contains "$C67_ERR" "任务号重复：T629" "AC7 点名重复任务号"
cp "$LAB/ledger-a.bak" "$LED_A"

# ============================================================ AC9 账实不符（台账进行中、分支缺失）
cp "$LAB/ledger-a.bak" "$LED_A"
sed -i 's#feat/354-x#feat/t700-missing#' "$LED_A"
c67_run "$A" status
t4_assert_eq "0" "$C67_RC" "AC9 status 仍 rc=0（展示态，不是健康闸）"
t4_assert_contains "$C67_OUT" "账实不符（分支缺失）" "AC9 标「账实不符（分支缺失）」"
t4_assert_contains "$C67_OUT" "以 git 为准改台账" "AC9 指路仲裁规则"
c67_run "$A" stale
t4_assert_ne "0" "$C67_RC" "AC9 stale 同项 ⇒ rc!=0"
t4_assert_contains "$C67_OUT" "feat/t700-missing · 分支缺失" "AC9 stale 点名缺失分支"
cp "$LAB/ledger-a.bak" "$LED_A"

# ============================================================ 五态 wired ④：0 个 feat/* 分支
D4="$LAB/d4"; D4O="$LAB/d4-origin.git"
c67_mk_origin "$D4" "$D4O"
c67_ledger "$D4" T628 待开工 pm 等用户开工 —
c67_git "$D4" add docs/tasks-state.md docs/tasks-archive.md
c67_git "$D4" commit -qm "docs: ledger"
c67_git "$D4" push -q origin main
c67_run "$D4" stale
t4_assert_eq "0" "$C67_RC" "五态④ 0 个 feat/* 分支 ⇒ stale rc=0（已 fetch，空集是事实）"
t4_assert_contains "$C67_OUT" "账实相符（0 项）" "五态④ 明示 0 项而非静默"

# ============================================================ 五态 wired ⑤：分支存在但 0 提交
c67_git "$A" branch feat/354-z main
c67_git "$A" push -q -u origin feat/354-z
cp "$LAB/ledger-a.bak" "$LED_A"
sed -i 's#feat/354-x#feat/354-z#' "$LED_A"
sed -i 's/^| T629 | 进行中 | rd-infra2 | 等 QA | feat\/354-z |$/| T629 | 进行中 | rd-infra2 | 等 QA | feat\/354-z |/' "$LED_A"
c67_run "$A" status T629
t4_assert_eq "0" "$C67_RC" "五态⑤ status rc=0（分支存在）"
t4_assert_contains "$C67_OUT" "ahead 0" "五态⑤ ahead 显式为 0"
t4_assert_contains "$C67_OUT" "分支存在但 0 提交" "五态⑤ 明示「等于未开工」"
c67_run "$A" stale
t4_assert_ne "0" "$C67_RC" "五态⑤ stale ⇒ rc!=0（0 提交不得当通过）"
t4_assert_contains "$C67_OUT" "0 提交（等于未开工）" "五态⑤ stale 点名 0 提交"
cp "$LAB/ledger-a.bak" "$LED_A"
c67_git "$A" push -q origin --delete feat/354-z
c67_git "$A" branch -D feat/354-z >/dev/null 2>&1 || true

# ============================================================ AC4 / 五态 wired ①：非 git 仓
D1="$LAB/nogit"
mkdir -p "$D1/docs"
cp "$LAB/ledger-a.bak" "$D1/docs/tasks-state.md"
c67_run "$D1" status
t4_assert_eq "0" "$C67_RC" "AC4 非 git 仓 ⇒ status rc=0"
t4_assert_contains "$C67_OUT" "台账：" "AC4 台账部分照常输出"
t4_assert_contains "$C67_OUT" "T629 · 进行中" "AC4 非 git 仍出看板行"
t4_assert_contains "$C67_OUT" "不可用（非 git 仓）" "AC4 明示证据层不可用"
c67_run "$D1" stale
t4_assert_ne "0" "$C67_RC" "五态① 非 git ⇒ stale 不得当通过（rc!=0）"
t4_assert_contains "$C67_OUT" "不能判定账实相符" "五态① stale 明示不可判定"

# ============================================================ 五态 wired ②：无 origin
D2="$LAB/noorigin"
c67_init_repo "$D2"
c67_ledger "$D2" T629 进行中 rd-infra2 "等 QA" "feat/354-x"
c67_git "$D2" checkout -q -b feat/354-x
printf 'x\n' > "$D2/log.txt"; c67_git "$D2" add log.txt; c67_git "$D2" commit -qm "wip(354): one"
c67_run "$D2" status
t4_assert_eq "0" "$C67_RC" "五态② 无 origin ⇒ status rc=0（仍出本地证据）"
t4_assert_contains "$C67_OUT" "无 origin" "五态② 明示无 origin"
t4_assert_contains "$C67_OUT" "仅本地" "五态② 分支按本地 ref 呈现（不冒充 origin）"
c67_run "$D2" stale
t4_assert_ne "0" "$C67_RC" "五态② 无 origin ⇒ stale rc!=0（不能做反向发现）"

# ============================================================ AC5 / 五态 wired ③：未 fetch（黑洞 URL，零网络）
D3="$LAB/unfetched"
c67_init_repo "$D3" "https://127.0.0.1:9/never.git"
c67_ledger "$D3" T629 进行中 rd-infra2 "等 QA" "feat/354-x"
c67_git "$D3" checkout -q -b feat/354-x
printf '1\n' > "$D3/log.txt"; c67_git "$D3" add log.txt; c67_git "$D3" commit -qm "wip(354): one"
printf '2\n' >> "$D3/log.txt"; c67_git "$D3" add log.txt; c67_git "$D3" commit -qm "wip(354): two"
c67_run "$D3" status
t4_assert_eq "0" "$C67_RC" "AC5 未 fetch ⇒ status rc=0（黑洞 origin 未被访问）"
t4_assert_contains "$C67_OUT" "未 fetch" "AC5 明示「未 fetch」"
t4_assert_contains "$C67_OUT" "可能过期" "AC5 明示「可能过期」"
t4_assert_contains "$C67_OUT" "ahead 2" "AC5 用本地 ref 计算 ahead（本地 main..本地 feat）"
t4_assert_contains "$C67_OUT" "仅本地" "AC5 分支按本地 ref 呈现"
t4_assert_contains "$C67_OUT" "最后：" "D2 local-only 拓扑仍出「最后：」（空 unpushed 不吞字段）"
t4_assert_contains "$C67_OUT" "wip(354): two" "D2 local-only 最后提交 subject 正确（无左移）"
t4_assert_eq "0" "$(printf '%s\n' "$C67_OUT" | grep -cE '未 push [0-9]+ 个提交' || true)" \
  "D2 local-only 不伪报「未 push N 个提交」"
c67_run "$D3" stale
t4_assert_ne "0" "$C67_RC" "五态③ 未 fetch ⇒ stale rc!=0（空集不得当通过）"
t4_assert_contains "$C67_OUT" "未 fetch" "五态③ stale 明示未 fetch"
t4_assert_eq "0" "$(grep -cE '\bgit[[:space:]]+(fetch|pull|ls-remote|remote[[:space:]]+update)\b' "$TASKS_MOD_TREE/fleet/lib/tasks.sh" || true)" \
  "AC5 静态：tasks.sh 无 fetch/pull/ls-remote 调用（零网络）"

# ============================================================ AC2 / AC12 文档闸门
PMOPS="$T4_ROOT/.agents/skills/pm-operations.md"
t4_assert_contains "$(cat "$PMOPS")" "每个可验收单元提交后立即 push" "AC12 §一 新增 push 半句"
RECOVERY="$(awk '/^\*\*战况重建/{f=1} f&&/^## /{exit} f{print}' "$PMOPS")"
t4_assert_contains "$RECOVERY" "tasks stale" "AC2 五步第 1 步 = tasks stale"
t4_assert_contains "$RECOVERY" "tasks status <任务号>" "AC2 五步含逐任务细看"
t4_assert_contains "$RECOVERY" "三态之一" "AC2 五步含三态判定"
t4_assert_eq "5" "$(printf '%s\n' "$RECOVERY" | grep -cE '^[1-5]\. ' || true)" "AC2 战况重建恰五步"

# ============================================================ AC10 表头同源（仓内恰一处常量 + 一处正文）
C67_HDR_CONST_N="$(grep -rh '^TASKS_HDR_BOARD=' "$T4_ROOT/.agents/scripts/fleet/lib" | wc -l | tr -d ' ')"
t4_assert_eq "1" "$C67_HDR_CONST_N" "AC10 看板表头常量恰一处（解析器唯一事实：core.sh）"
t4_assert_contains "$(cat "$T4_ROOT/.agents/scripts/fleet/lib/tasks.sh")" 'HDRBRD="$TASKS_HDR_BOARD"' \
  "AC10 tasks 读取器读同一常量（不重敲表头）"
t4_assert_contains "$(cat "$T4_ROOT/.agents/scripts/fleet/lib/check.sh")" 'hdrbrd="$TASKS_HDR_BOARD"' \
  "AC10 check 探针读同一常量（不重敲表头）"
t4_assert_contains "$(cat "$T4_ROOT/.agents/checklists/deliverable-docs.md")" '| 任务号 | 状态 | 持有者 | 卡点 | 分支 |' \
  "AC10 §十一 正文含同一表头（值域/列义正文唯一）"
C67_HDR="$(bash -c 'source "$1" >/dev/null 2>&1 || exit 1; printf "%s" "$TASKS_HDR_BOARD"' _ "$T4_ROOT/.agents/scripts/fleet/lib/core.sh")"
t4_assert_eq "| 任务号 | 状态 | 持有者 | 卡点 | 分支 |" "$C67_HDR" "AC10 常量字面量逐字正确"
t4_assert_contains "$(cat "$T4_ROOT/.agents/templates/project/tasks-state.md.example")" "$C67_HDR" \
  "AC10 模板里的表头复述 === TASKS_HDR_BOARD（逐字）"
t4_assert_contains "$(cat "$T4_ROOT/docs/tasks-state.md")" "$C67_HDR" \
  "AC10 台账注释里的表头复述 === TASKS_HDR_BOARD（逐字）"

# ============================================================ AC11 check rc 纪律不变（warn-only）
C67_CHECK_OUT="$( cd "$T4_ROOT" && env -u NAO_STASH_ROOT bash "$FLEET" check -v 2>&1 )"; C67_CHECK_RC=$?
t4_assert_eq "0" "$C67_CHECK_RC" "AC11 本仓 check rc=0"
t4_assert_not_contains "$C67_CHECK_OUT" "! 台账" "AC11 本仓台账探针零输出（已迁移）"
t4_assert_not_contains "$C67_CHECK_OUT" "指针触发" "AC12 G-B 指针闸不点名（新增行带触发条件）"

# ============================================================ 变异自证（整棵 scripts 副本改一处）
c67_mut() { # <名> <python 替换脚本> → 打印副本入口
  local name="$1" body="$2" dir="$LAB/mut-$1"
  mkdir -p "$dir"
  cp -r "$TASKS_MOD_TREE" "$dir/scripts" || return 1
  python3 - "$dir/scripts/fleet/lib/tasks.sh" "$body" <<'PY'
import sys
p, body = sys.argv[1], sys.argv[2]
s = open(p).read()
ns = eval(body)
assert ns != s, "mutation anchor not found"
open(p, 'w').write(ns)
PY
  printf '%s/scripts/nao-fleet.sh\n' "$dir"
}

# M1：列数判据 5 → 4 ⇒ AC3 的「删一列必红」消失
MUT1="$(c67_mut m1 's.replace("""      if (nc != 5) { e(NR, "看板行列数 " nc " ≠ 5（表头 `" HDRBRD "`）"); next }
""", "").replace("""      if (C[5] == "") e(NR, "看板行 " C[1] " 缺分支（列 5；无分支写 —）")
""", "")')" \
  || t4_bad "M1 夹具：变异写入失败"
t4_assert_file "$MUT1" "M1 夹具：副本入口存在"
sed -i 's/^| T629 | 进行中 | rd-infra2 | 等 QA | feat\/354-x |$/| T629 | 进行中 | rd-infra2 | feat\/354-x |/' "$LED_A"
MUT_OUT="$( cd "$A" && env -u NAO_TASKS_STATE timeout 20 bash "$MUT1" tasks status 2>&1 )"; MUT_RC=$?
t4_assert_eq "0" "$MUT_RC" "M1 变异：列数判据放宽后同一坏行不再报错（AC3 判据承重）"
cp "$LAB/ledger-a.bak" "$LED_A"

# M2：删掉旧 6 列表头识别 ⇒ AC6 的 rc!=0 消失
MUT2="$(c67_mut m2 's.replace("""      if (line ~ /^\\| 任务号 \\| 目标/) {
        e(NR, \"旧 6 列卡摘要表头：需按 5 列看板迁移（表头 `\" HDRBRD \"`；规范 §十一）\"); mode = \"\"; next
      }
""", """      if (line ~ /^\\| 任务号 \\| 目标/) { mode = \"\"; next }
""")')" || t4_bad "M2 夹具：变异写入失败"
cp "$LAB/ledger-a.bak" "$LED_A"
python3 - "$LED_A" <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
s=s.replace('| 任务号 | 状态 | 持有者 | 卡点 | 分支 |','| 任务号 | 目标 | 角色链 | 状态 | 完成日期 | 卡指针 |')
open(p,'w').write(s)
PY
MUT2_OUT="$( cd "$A" && env -u NAO_TASKS_STATE timeout 20 bash "$MUT2" tasks status 2>&1 )"; MUT2_RC=$?
t4_assert_eq "0" "$MUT2_RC" "M2 变异：删掉旧表头识别 ⇒ AC6 不再报错（判据承重）"
cp "$LAB/ledger-a.bak" "$LED_A"

# M3：解析错误后不 return 1 ⇒ 坏行字段漏进 stdout（AC3「不输出」承重）
MUT3="$(c67_mut m3 's.replace("""    done <<< "$errs"
    return 1""", """    done <<< "$errs"
    :""")')" || t4_bad "M3 夹具：变异写入失败"
sed -i 's/^| T629 | 进行中 | rd-infra2 | 等 QA | feat\/354-x |$/| T629 | 进行中 | rd-infra2 | feat\/354-x |/' "$LED_A"
MUT3_OUT="$( cd "$A" && env -u NAO_TASKS_STATE timeout 20 bash "$MUT3" tasks status 2>/dev/null )"; MUT3_RC=$?
t4_assert_eq "0" "$MUT3_RC" "M3 变异：不中止 ⇒ rc 变 0（原 rc!=0 由中止路径产生）"
t4_assert_contains "$MUT3_OUT" "T628" "M3 变异：不中止 ⇒ 其它行漏进 stdout（AC3「不吐半截看板」判据承重）"
cp "$LAB/ledger-a.bak" "$LED_A"

# ============================================================ 幂等（连跑两次逐字一致）
c67_run "$A" status; R1_OUT="$C67_OUT"; R1_RC="$C67_RC"
c67_run "$A" status; R2_OUT="$C67_OUT"; R2_RC="$C67_RC"
t4_assert_eq "$R1_RC" "$R2_RC" "NFR 幂等：status 连跑两次 rc 一致"
t4_assert_eq "$R1_OUT" "$R2_OUT" "NFR 幂等：status 连跑两次输出逐字一致（无随机/时间抖动）"

t4_exit
