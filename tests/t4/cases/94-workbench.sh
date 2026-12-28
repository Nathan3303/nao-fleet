#!/usr/bin/env bash
# 用例 94 —— T698：PM 工作台命令 workbench（只读验收汇总 + 生命周期巡检）
#
# 断言分组（作用域写在标签里）：
#   AC1（主路径）：夹具任务（prd §七 AC 列表 / qa-verify 门禁数字 / token-usage.json /
#                 归档行已提交 / 分支干净）+ 假 gh ⇒ `workbench acceptance T900` 输出固定 7 节，
#                 事实与夹具一致（PR/Draft/合并态/Closes、分支 0 未推送+干净、归档、门禁数字、
#                 AC 逐条、用量 cost 来自 json），rc=0；只读前后 git status 一致；连跑确定性。
#   AC2（异常）：缺 qa-verify / 无 token-usage / 无 gh（离线开关）⇒ 对应项标「未核」「无记录」，
#                 其它项照出，rc=0；任何含「未核」的行不得出现 ✅/通过。
#   AC3（边界）：本地夹具（分支缺失、0 提交、归档缺行、task-idx 残留已归档行、任务目录缺
#                 kickoff/qa-verify）⇒ 逐条点名任务号+原因/路径，顺序确定；干净夹具 ⇒「无残留」rc=0。
#   AC4（负向闭环）：假 gh 在线（已合并任务 Issue 仍 Open / PR 正文缺 Closes）⇒ 逐条列出；
#                 离线同夹具 ⇒ 标「未核（离线）」+ rc=0，且未核不写成通过（离线/在线两态覆盖）。
#   AC5（帮助/只读）：`workbench` 在顶层 `-h` 与 `workbench -h` 可见；用法错误 rc=2 + stderr。
#
# 夹具：纯文件系统临时 git 仓 + 假 gh（PATH 桩）/ `NAO_WORKBENCH_OFFLINE=1` 离线开关；
#   零真 pi / 零真 herdr / 不联网 / 不触碰真仓工作区。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
t4_require_cmd git
t4_require_cmd node

R="$T4_ROOT"
FLEET="$R/.agents/scripts/nao-fleet.sh"
t4_assert_file "$FLEET" "前置：被测入口存在"

LAB="$T4_CACHE_DIR/lab94-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

WB_RC=0; WB_OUT=""; WB_ERR=""
run_wb() { # <repo> <fake-bin-dir|__offline__> [workbench 参数...]
  local repo="$1" mode="$2"; shift 2
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  if [ "$mode" = "__offline__" ]; then
    ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
        NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 \
        bash "$FLEET" workbench "$@" ) >"$of" 2>"$ef"
  else
    ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
        -u NAO_WORKBENCH_OFFLINE NAO_FLEET="$R" PATH="$mode:$PATH" \
        bash "$FLEET" workbench "$@" ) >"$of" 2>"$ef"
  fi
  WB_RC=$?; WB_OUT="$(cat "$of")"; WB_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}

init_repo() { # <dir>
  mkdir -p "$1"
  git -C "$1" init -q
  git -C "$1" config user.email "t4@example.invalid"
  git -C "$1" config user.name "t4"
  printf 'seed\n' > "$1/.seed"
  git -C "$1" add .seed
  git -C "$1" commit -qm "init"
  git -C "$1" branch -M main
}
mk_gh() { # <dir> <content-file>
  mkdir -p "$1"
  cp "$2" "$1/gh"
  chmod +x "$1/gh"
}
unknown_claimed() { # <text> → 含「未核」又含 ✅/通过 的行
  printf '%s\n' "$1" | grep '未核' | grep -E '✅|通过' || true
}

# ============================================================ AC1 主路径（online fake gh）
REPO_ACC="$LAB/repo-acc"
init_repo "$REPO_ACC"
git -C "$REPO_ACC" checkout -q -b feat/900-demo
mkdir -p "$REPO_ACC/.nao-fleet/tasks/T900-demo"
cat > "$REPO_ACC/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
printf -- '- T900 · 验收夹具 · 已合并 · 2026-12-25 · tasks/T900-demo/\n' > "$REPO_ACC/.nao-fleet/task-archive.md"
cat > "$REPO_ACC/.nao-fleet/tasks/T900-demo/prd.md" <<'EOF'
# PRD · 验收夹具

## 七、AC

- **AC1**：验收汇总输出固定 7 节
- **AC2**：缺文件时标未核且不阻断
EOF
cat > "$REPO_ACC/.nao-fleet/tasks/T900-demo/qa-verify.md" <<'EOF'
# QA 验收

- 结论：放行
- 门禁：exit=0 · PASS=42 · SKIP=1 · DEGRADE=0 · NOTE=2
EOF
cat > "$REPO_ACC/.nao-fleet/tasks/T900-demo/token-usage.json" <<'EOF'
{
  "schema": 1,
  "task": "T900",
  "total": { "calls": 3, "input": 100, "output": 20, "cacheRead": 30, "cacheWrite": 0, "reasoning": 5, "cost": 0.02 }
}
EOF
printf '# 开工卡\n' > "$REPO_ACC/.nao-fleet/tasks/T900-demo/kickoff.md"
printf 'docs\n' > "$REPO_ACC/.nao-fleet/tasks/T900-demo/workflow.txt"
git -C "$REPO_ACC" add -A
git -C "$REPO_ACC" commit -qm "feat(900): 验收夹具"
git -C "$REPO_ACC" update-ref refs/remotes/origin/feat/900-demo HEAD
git -C "$REPO_ACC" update-ref refs/remotes/origin/main refs/heads/main

FAKE_OK="$LAB/bin-ok"
cat > "$LAB/gh-ok.sh" <<'EOF'
#!/usr/bin/env bash
case "$1 $2" in
  "pr view")
    printf '%s\n' '{"number":901,"state":"OPEN","isDraft":false,"mergeable":"MERGEABLE","body":"正文 ... Closes #510","url":"https://example.invalid/pr/901"}'
    ;;
  *) exit 1 ;;
esac
EOF
mk_gh "$FAKE_OK" "$LAB/gh-ok.sh"

SNAP_ACC_BEFORE="$(git -C "$REPO_ACC" status --porcelain)"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900
t4_assert_eq "0" "$WB_RC" "AC1 acceptance T900 rc=0"
t4_assert_eq "" "$WB_ERR" "AC1 acceptance 正常路径 stderr 空"
for sec in PR 分支 归档 "QA 门禁" "AC 列表" 用量 验收评论草稿; do
  t4_assert_contains "$WB_OUT" "== $sec ==" "AC1 固定 7 节标题可见：$sec"
done
t4_assert_contains "$WB_OUT" "- 状态：OPEN" "AC1 PR 状态来自假 gh（OPEN）"
t4_assert_contains "$WB_OUT" "- Draft：否" "AC1 PR Draft 事实（否）"
t4_assert_contains "$WB_OUT" "- 可合并：MERGEABLE" "AC1 PR 可合并态来自假 gh"
t4_assert_contains "$WB_OUT" "- 正文含 Closes #n：是（#510）" "AC1 PR 正文 Closes #510 识别"
t4_assert_contains "$WB_OUT" "- 未推送提交：0" "AC1 分支无未推送提交"
t4_assert_contains "$WB_OUT" "- 工作区：干净" "AC1 工作区干净"
t4_assert_contains "$WB_OUT" "task-idx：已删除 T900 行" "AC1 归档：task-idx 已删行"
t4_assert_contains "$WB_OUT" "task-archive：有归档行" "AC1 归档：task-archive 有行"
t4_assert_contains "$WB_OUT" "exit=0 · PASS=42 · SKIP=1 · DEGRADE=0 · NOTE=2" "AC1 QA 门禁数字与 qa-verify 一致"
t4_assert_contains "$WB_OUT" "- AC1：验收汇总输出固定 7 节" "AC1 AC 列表逐条列出 AC1"
t4_assert_contains "$WB_OUT" "- AC2：缺文件时标未核且不阻断" "AC1 AC 列表逐条列出 AC2"
t4_assert_contains "$WB_OUT" "calls=3 · token=150 · cost=0.020000 USD" "AC1 用量 cost/token 来自 token-usage.json"
t4_assert_contains "$WB_OUT" "验收汇总草稿 · T900" "AC1 验收评论草稿节存在"
t4_assert_contains "$WB_OUT" "- PR：PR #901 · OPEN" "AC1 草稿汇总 PR 事实"
t4_assert_eq "$SNAP_ACC_BEFORE" "$(git -C "$REPO_ACC" status --porcelain)" "AC1 只读自证：运行后 git status 与运行前一致（干净）"
t4_assert_eq "" "$(git -C "$REPO_ACC" status --porcelain)" "AC1 夹具运行后工作区为空"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900
ACC_RUN1="$WB_OUT"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900
t4_assert_eq "$ACC_RUN1" "$WB_OUT" "AC1 连跑两次输出逐字一致（确定性）"

# ============================================================ AC2 异常（缺 qa-verify / 无 token-usage / 无 gh）
REPO_ACC2="$LAB/repo-acc2"
init_repo "$REPO_ACC2"
git -C "$REPO_ACC2" checkout -q -b feat/901-missing
mkdir -p "$REPO_ACC2/.nao-fleet/tasks/T901-demo"
cat > "$REPO_ACC2/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T901 · 缺文件夹具 · 进行中 · rd-infra · feat/901-missing · tasks/T901-demo/

## Epics

## Discussions
EOF
cat > "$REPO_ACC2/.nao-fleet/tasks/T901-demo/prd.md" <<'EOF'
# PRD · 缺文件夹具

## 七、AC

- **AC1**：缺 QA 报告仍输出检查表
EOF
git -C "$REPO_ACC2" add -A
git -C "$REPO_ACC2" commit -qm "feat(901): 缺文件夹具"
git -C "$REPO_ACC2" update-ref refs/remotes/origin/feat/901-missing HEAD
git -C "$REPO_ACC2" update-ref refs/remotes/origin/main refs/heads/main
run_wb "$REPO_ACC2" __offline__ acceptance T901
t4_assert_eq "0" "$WB_RC" "AC2 缺文件/离线 acceptance rc=0（不阻断）"
for sec in PR 分支 归档 "QA 门禁" "AC 列表" 用量 验收评论草稿; do
  t4_assert_contains "$WB_OUT" "== $sec ==" "AC2 其它项照出：$sec"
done
t4_assert_contains "$WB_OUT" "- 状态：未核（离线）" "AC2 无 gh ⇒ PR 标未核（离线）"
t4_assert_contains "$WB_OUT" "未核（缺 qa-verify.md）" "AC2 缺 qa-verify ⇒ QA 门禁标未核"
t4_assert_contains "$WB_OUT" "- 无记录" "AC2 无 token-usage.json ⇒ 用量「无记录」"
t4_assert_contains "$WB_OUT" "- AC1：缺 QA 报告仍输出检查表" "AC2 缺 QA 报告时 AC 列表仍照出"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "AC2 没有任何「未核」被写成 ✅/通过"

# ============================================================ AC3 本地巡检：干净 + 脏夹具
REPO_CLEAN="$LAB/repo-clean"
init_repo "$REPO_CLEAN"
git -C "$REPO_CLEAN" checkout -q -b feat/910-clean
mkdir -p "$REPO_CLEAN/.nao-fleet/tasks/T910-clean"
cat > "$REPO_CLEAN/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T910 · 干净夹具 · 进行中 · rd-infra · feat/910-clean · tasks/T910-clean/

## Epics

## Discussions
EOF
printf '# 任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_CLEAN/.nao-fleet/task-archive.md"
printf '# kickoff\n' > "$REPO_CLEAN/.nao-fleet/tasks/T910-clean/kickoff.md"
printf '# PRD\n\n## 七、AC\n\n- **AC1**：干净夹具\n' > "$REPO_CLEAN/.nao-fleet/tasks/T910-clean/prd.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_CLEAN/.nao-fleet/tasks/T910-clean/qa-verify.md"
printf 'work\n' > "$REPO_CLEAN/work.txt"
git -C "$REPO_CLEAN" add -A
git -C "$REPO_CLEAN" commit -qm "feat(910): 干净夹具"
git -C "$REPO_CLEAN" update-ref refs/remotes/origin/feat/910-clean HEAD
git -C "$REPO_CLEAN" update-ref refs/remotes/origin/main refs/heads/main
SNAP_CLEAN_BEFORE="$(git -C "$REPO_CLEAN" status --porcelain)"
run_wb "$REPO_CLEAN" __offline__ stale
t4_assert_eq "0" "$WB_RC" "AC3 干净夹具 workbench stale rc=0"
t4_assert_eq "" "$WB_ERR" "AC3 干净夹具 stale stderr 空"
t4_assert_contains "$WB_OUT" "- 无残留" "AC3 干净夹具打印「无残留」"
t4_assert_eq "$SNAP_CLEAN_BEFORE" "$(git -C "$REPO_CLEAN" status --porcelain)" "AC3 干净夹具 stale 只读（git status 不变）"

REPO_STALE="$LAB/repo-stale"
init_repo "$REPO_STALE"
mkdir -p "$REPO_STALE/.nao-fleet/tasks/T920-gap" \
  "$REPO_STALE/.nao-fleet/tasks/T921-zero" \
  "$REPO_STALE/.nao-fleet/tasks/T922-res" \
  "$REPO_STALE/.nao-fleet/tasks/T923-merged"
cat > "$REPO_STALE/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T920 · 分支缺失 · 进行中 · rd-infra · feat/920-gone · tasks/T920-gap/
- T921 · 零提交 · 进行中 · rd-infra · feat/921-zero · tasks/T921-zero/
- T922 · 已归档残留 · 进行中 · rd-infra · feat/922-res · tasks/T922-res/
- T923 · 已合并未归档 · 已合并 · rd-infra · feat/923-merged · tasks/T923-merged/

## Epics

## Discussions
EOF
cat > "$REPO_STALE/.nao-fleet/task-archive.md" <<'EOF'
# 已完成任务/Epic/讨论索引（layout 1）

> 一行一条；正文留在原目录，不复制。

- T922 · 已归档残留 · 已合并 · 2026-12-25 · tasks/T922-res/
EOF
printf '# PRD\n\n## 七、AC\n\n- **AC1**：脏夹具\n' > "$REPO_STALE/.nao-fleet/tasks/T920-gap/prd.md"
for t in T921-zero T922-res T923-merged; do
  printf '# kickoff\n' > "$REPO_STALE/.nao-fleet/tasks/$t/kickoff.md"
  printf '# PRD\n\n## 七、AC\n\n- **AC1**：脏夹具\n' > "$REPO_STALE/.nao-fleet/tasks/$t/prd.md"
  printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_STALE/.nao-fleet/tasks/$t/qa-verify.md"
done
git -C "$REPO_STALE" add -A
git -C "$REPO_STALE" commit -qm "chore: stale 夹具"
git -C "$REPO_STALE" branch feat/921-zero main
git -C "$REPO_STALE" update-ref refs/remotes/origin/main refs/heads/main
git -C "$REPO_STALE" update-ref refs/remotes/origin/feat/921-zero refs/heads/main
SNAP_STALE_BEFORE="$(git -C "$REPO_STALE" status --porcelain)"
run_wb "$REPO_STALE" __offline__ stale
t4_assert_eq "0" "$WB_RC" "AC3 脏夹具 workbench stale rc=0"
STALE_RUN1="$WB_OUT"
t4_assert_contains "$WB_OUT" "T920 · 分支缺失（feat/920-gone）" "AC3 进行中任务分支缺失被点名"
t4_assert_contains "$WB_OUT" "T920 · 任务目录缺 kickoff.md" "AC3 任务目录缺 kickoff.md 被点名"
t4_assert_contains "$WB_OUT" "T920 · 任务目录缺 qa-verify.md" "AC3 任务目录缺 qa-verify.md 被点名"
t4_assert_contains "$WB_OUT" "T921 · 分支 0 提交（feat/921-zero）" "AC3 进行中任务 0 提交被点名"
t4_assert_contains "$WB_OUT" "T922 · task-idx 残留已归档行" "AC3 task-idx 残留已归档行被点名"
t4_assert_contains "$WB_OUT" "T923 · 归档缺行" "AC3 归档缺行被点名"
t4_assert_contains "$WB_OUT" "- 未核（离线）" "AC4 离线夹具在线复核标未核（离线）"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "AC4 离线未核不写成 ✅/通过"
t4_assert_eq "$SNAP_STALE_BEFORE" "$(git -C "$REPO_STALE" status --porcelain)" "AC3 脏夹具 stale 只读（git status 不变）"
run_wb "$REPO_STALE" __offline__ stale
t4_assert_eq "$STALE_RUN1" "$WB_OUT" "AC3 条目顺序确定（连跑两次输出一致）"

# ============================================================ AC4 在线假 gh（Issue Open / PR 缺 Closes）
REPO_ONLINE="$LAB/repo-online"
init_repo "$REPO_ONLINE"
git -C "$REPO_ONLINE" checkout -q -b feat/520-online
mkdir -p "$REPO_ONLINE/.nao-fleet/tasks/T930-online"
cat > "$REPO_ONLINE/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
cat > "$REPO_ONLINE/.nao-fleet/task-archive.md" <<'EOF'
# 已完成任务/Epic/讨论索引（layout 1）

- T930 · 在线巡检 · 已合并 · 2026-12-25 · tasks/T930-online/
EOF
cat > "$REPO_ONLINE/.nao-fleet/tasks/T930-online/kickoff.md" <<'EOF'
# 开工卡 · 在线巡检

- Issue [#520]
- 分支：feat/520-online
EOF
printf '# PRD\n\n## 七、AC\n\n- **AC1**：在线巡检\n' > "$REPO_ONLINE/.nao-fleet/tasks/T930-online/prd.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_ONLINE/.nao-fleet/tasks/T930-online/qa-verify.md"
git -C "$REPO_ONLINE" add -A
git -C "$REPO_ONLINE" commit -qm "feat(520): 在线夹具"
git -C "$REPO_ONLINE" update-ref refs/remotes/origin/feat/520-online HEAD
git -C "$REPO_ONLINE" update-ref refs/remotes/origin/main refs/heads/main

FAKE_ONLINE="$LAB/bin-online"
cat > "$LAB/gh-online.sh" <<'EOF'
#!/usr/bin/env bash
case "$1 $2" in
  "issue view")
    case "$3" in
      520) printf '%s\n' '{"state":"OPEN","number":520}' ;;
      *) exit 1 ;;
    esac ;;
  "pr view")
    printf '%s\n' '{"number":521,"body":"普通正文，没有闭合关键字","state":"MERGED"}' ;;
  *) exit 1 ;;
esac
EOF
mk_gh "$FAKE_ONLINE" "$LAB/gh-online.sh"

SNAP_ONLINE_BEFORE="$(git -C "$REPO_ONLINE" status --porcelain)"
run_wb "$REPO_ONLINE" "$FAKE_ONLINE" stale
t4_assert_eq "0" "$WB_RC" "AC4 在线 stale rc=0"
t4_assert_contains "$WB_OUT" "T930 · Issue #520 仍 Open" "AC4 已合并任务对应 Issue 仍 Open 被列出"
t4_assert_contains "$WB_OUT" "T930 · PR #521 正文缺 Closes #520" "AC4 PR 正文缺 Closes 被列出"
t4_assert_not_contains "$WB_OUT" "未核（离线）" "AC4 在线 gh 可用时不标离线未核"

run_wb "$REPO_ONLINE" __offline__ stale
t4_assert_eq "0" "$WB_RC" "AC4 离线 gh 不可用 stale rc=0"
t4_assert_contains "$WB_OUT" "未核（离线）" "AC4 gh 不可用标未核（离线）"
t4_assert_not_contains "$WB_OUT" "仍 Open" "AC4 离线不伪造在线结论（无仍 Open）"
t4_assert_not_contains "$WB_OUT" "正文缺 Closes" "AC4 离线不伪造在线结论（无缺 Closes）"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "AC4 gh 不可用未核不写成 ✅/通过"
t4_assert_eq "$SNAP_ONLINE_BEFORE" "$(git -C "$REPO_ONLINE" status --porcelain)" "AC4 夹具运行前后只读（工作区保持一致）"

# ---- DEF-698-01 回归：gh 存在但调用失败且 ≥2 个已合并任务 ⇒ 每个任务都点名未核，不得静默跳过 ----
REPO_GHFAIL="$LAB/repo-ghfail"
init_repo "$REPO_GHFAIL"
mkdir -p "$REPO_GHFAIL/.nao-fleet/tasks/T940-fail" "$REPO_GHFAIL/.nao-fleet/tasks/T941-fail"
cat > "$REPO_GHFAIL/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
cat > "$REPO_GHFAIL/.nao-fleet/task-archive.md" <<'EOF'
# 已完成任务/Epic/讨论索引（layout 1）

- T940 · 失败夹具一 · 已合并 · 2026-12-25 · tasks/T940-fail/
- T941 · 失败夹具二 · 已合并 · 2026-12-25 · tasks/T941-fail/
EOF
cat > "$REPO_GHFAIL/.nao-fleet/tasks/T940-fail/kickoff.md" <<'EOF'
# 开工卡 · 失败夹具一

- Issue [#530]
- 分支：feat/530-fail
EOF
cat > "$REPO_GHFAIL/.nao-fleet/tasks/T941-fail/kickoff.md" <<'EOF'
# 开工卡 · 失败夹具二

- Issue [#531]
- 分支：feat/531-fail
EOF
for t in T940-fail T941-fail; do
  printf '# PRD\n\n## 七、AC\n\n- **AC1**：gh 失败夹具\n' > "$REPO_GHFAIL/.nao-fleet/tasks/$t/prd.md"
  printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_GHFAIL/.nao-fleet/tasks/$t/qa-verify.md"
done
git -C "$REPO_GHFAIL" add -A
git -C "$REPO_GHFAIL" commit -qm "chore: gh 失败夹具"
FAKE_FAIL="$LAB/bin-fail"
cat > "$LAB/gh-fail.sh" <<'EOF'
#!/usr/bin/env bash
exit 1
EOF
mk_gh "$FAKE_FAIL" "$LAB/gh-fail.sh"
run_wb "$REPO_GHFAIL" "$FAKE_FAIL" stale
t4_assert_eq "0" "$WB_RC" "DEF-698-01 gh 调用失败 + 2 个已合并任务 ⇒ stale rc=0"
t4_assert_contains "$WB_OUT" "T940 · Issue #530：未核（离线）" "DEF-698-01 第 1 个任务 Issue 标未核（离线）"
t4_assert_contains "$WB_OUT" "T940 · PR（feat/530-fail）：未核（离线）" "DEF-698-01 第 1 个任务 PR 标未核（离线）"
t4_assert_contains "$WB_OUT" "T941 · Issue #531：未核（离线）" "DEF-698-01 第 2 个任务 Issue 标未核（离线，不得被 break 跳过）"
t4_assert_contains "$WB_OUT" "T941 · PR（feat/531-fail）：未核（离线）" "DEF-698-01 第 2 个任务 PR 标未核（离线，不得被 break 跳过）"
t4_assert_eq "4" "$(printf '%s\n' "$WB_OUT" | grep -cE '^- T94[01] .*未核（离线）$' || true)" \
  "DEF-698-01 两个已合并任务共 4 条在线项均点名未核（无漏任务）"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "DEF-698-01 gh 失败未核不写成 ✅/通过"

# ============================================================ T705 workflow 契约（acceptance/stale）
REPO_WF="$LAB/repo-wf"
init_repo "$REPO_WF"
git -C "$REPO_WF" checkout -q -b feat/950-wf
for t in T950-full T951-gap T952-none T953-unknown T954-space; do
  mkdir -p "$REPO_WF/.nao-fleet/tasks/$t"
done
cat > "$REPO_WF/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T950 · workflow 完整夹具 · 进行中 · rd-infra · feat/950-wf · tasks/T950-full/
- T951 · workflow 缺产物夹具 · 进行中 · rd-infra · feat/950-wf · tasks/T951-gap/
- T952 · 未声明 workflow 夹具 · 进行中 · rd-infra · feat/950-wf · tasks/T952-none/
- T953 · 未知 workflow 夹具 · 进行中 · rd-infra · feat/950-wf · tasks/T953-unknown/
- T954 · workflow 空白夹具 · 进行中 · rd-infra · feat/950-wf · tasks/T954-space/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_WF/.nao-fleet/task-archive.md"
printf 'docs\n' > "$REPO_WF/.nao-fleet/tasks/T950-full/workflow.txt"
printf '# kickoff\n' > "$REPO_WF/.nao-fleet/tasks/T950-full/kickoff.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_WF/.nao-fleet/tasks/T950-full/qa-verify.md"
printf 'feat\n' > "$REPO_WF/.nao-fleet/tasks/T951-gap/workflow.txt"
printf '# kickoff\n' > "$REPO_WF/.nao-fleet/tasks/T951-gap/kickoff.md"
printf '# PRD\n\n## 七、AC\n\n- **AC1**：缺 qa-verify 夹具\n' > "$REPO_WF/.nao-fleet/tasks/T951-gap/prd.md"
printf '# kickoff\n' > "$REPO_WF/.nao-fleet/tasks/T952-none/kickoff.md"
printf '# PRD\n\n## 七、AC\n\n- **AC1**：未声明夹具\n' > "$REPO_WF/.nao-fleet/tasks/T952-none/prd.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_WF/.nao-fleet/tasks/T952-none/qa-verify.md"
printf 'bogus\n' > "$REPO_WF/.nao-fleet/tasks/T953-unknown/workflow.txt"
printf '# kickoff\n' > "$REPO_WF/.nao-fleet/tasks/T953-unknown/kickoff.md"
printf '# PRD\n' > "$REPO_WF/.nao-fleet/tasks/T953-unknown/prd.md"
printf '# QA\n' > "$REPO_WF/.nao-fleet/tasks/T953-unknown/qa-verify.md"
printf '\n  docs  \n\n' > "$REPO_WF/.nao-fleet/tasks/T954-space/workflow.txt"
printf '# kickoff\n' > "$REPO_WF/.nao-fleet/tasks/T954-space/kickoff.md"
printf '# QA\n' > "$REPO_WF/.nao-fleet/tasks/T954-space/qa-verify.md"
git -C "$REPO_WF" add -A
git -C "$REPO_WF" commit -qm "chore: T705 workflow 契约夹具"
git -C "$REPO_WF" update-ref refs/remotes/origin/feat/950-wf HEAD
git -C "$REPO_WF" update-ref refs/remotes/origin/main refs/heads/main
SNAP_WF_BEFORE="$(git -C "$REPO_WF" status --porcelain)"

run_wb "$REPO_WF" __offline__ acceptance T950
t4_assert_eq "0" "$WB_RC" "T705 AC1 合法类型 acceptance rc=0"
t4_assert_eq "" "$WB_ERR" "T705 AC1 合法类型 stderr 空"
for sec in PR 分支 归档 "QA 门禁" "AC 列表" 用量 验收评论草稿; do
  t4_assert_contains "$WB_OUT" "== $sec ==" "T705 AC1 既有 7 节不回归：$sec"
done
t4_assert_contains "$WB_OUT" "== workflow 契约 ==" "T705 AC1 新增 workflow 契约节"
t4_assert_eq "1" "$(printf '%s\n' "$WB_OUT" | awk '/^== 验收评论草稿 ==/{d=NR} /^== workflow 契约 ==/{w=NR} END{print (d>0 && w>d)?1:0}')" \
  "T705 AC1 workflow 契约节在既有 7 节之后"
t4_assert_contains "$WB_OUT" "类型：docs" "T705 AC1 类型来自 workflow.txt"
t4_assert_contains "$WB_OUT" "- kickoff.md：✅ 存在" "T705 AC1 artifact kickoff.md 存在"
t4_assert_contains "$WB_OUT" "- qa-verify.md：✅ 存在" "T705 AC1 artifact qa-verify.md 存在"
t4_assert_contains "$WB_OUT" "gates：qa-verify.md ✅ · check 未核（人工） · docs-build 未核（人工）" "T705/T707 AC1 gates 来自 workflows.yaml 且未核不伪造通过"
t4_assert_contains "$WB_OUT" "缺产物：0 个" "T705 AC1 全产物齐 ⇒ 缺产物 0"
t4_assert_not_contains "$WB_OUT" "❌ 缺失" "T705 AC1 全产物齐无 ❌"
t4_assert_eq "$SNAP_WF_BEFORE" "$(git -C "$REPO_WF" status --porcelain)" "T705 AC4 acceptance 只读"
WF_RUN1="$WB_OUT"
run_wb "$REPO_WF" __offline__ acceptance T950
t4_assert_eq "$WF_RUN1" "$WB_OUT" "T705 acceptance 连跑两次一致（确定性）"

run_wb "$REPO_WF" __offline__ acceptance T951
t4_assert_eq "0" "$WB_RC" "T705 AC1 缺产物 acceptance 仍 rc=0"
t4_assert_contains "$WB_OUT" "类型：feat" "T705 AC1 缺产物夹具类型 feat"
t4_assert_contains "$WB_OUT" "- kickoff.md：✅ 存在" "T705 AC1 缺产物夹具 kickoff 存在"
t4_assert_contains "$WB_OUT" "- prd.md：✅ 存在" "T705 AC1 缺产物夹具 prd 存在"
t4_assert_contains "$WB_OUT" "- qa-verify.md：❌ 缺失" "T705 AC1 缺 qa-verify 标 ❌ 缺失"
t4_assert_contains "$WB_OUT" "gates：qa-verify.md ❌ · check 未核（人工）" "T705/T707 AC1 feat gates 逐项状态"
t4_assert_contains "$WB_OUT" "缺产物：1 个" "T705 AC1 缺产物数 1"
t4_assert_not_contains "$WB_OUT" "- qa-verify.md：✅ 存在" "T705 AC1 缺失不得写成存在"

run_wb "$REPO_WF" __offline__ acceptance T952
t4_assert_eq "0" "$WB_RC" "T705 AC2 未声明 acceptance rc=0"
t4_assert_contains "$WB_OUT" "== workflow 契约 ==" "T705 AC2 未声明仍有 workflow 契约节"
t4_assert_contains "$WB_OUT" "workflow：未声明（跳过契约核对）" "T705 AC2 未声明口径"
t4_assert_eq "0" "$(printf '%s\n' "$WB_OUT" | grep -c '^类型：' || true)" "T705 AC2 未声明不猜类型"

run_wb "$REPO_WF" __offline__ acceptance T953
t4_assert_eq "0" "$WB_RC" "T705 AC2 未知类型 acceptance rc=0"
t4_assert_contains "$WB_OUT" "workflow：未核（未知 workflow 类型：bogus）" "T705 AC2 未知类型标未核并点名"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "T705 AC2 未核不写成 ✅/通过"
t4_assert_eq "0" "$(printf '%s\n' "$WB_OUT" | grep -c '^类型：' || true)" "T705 AC2 未知类型不当作合法类型输出"

run_wb "$REPO_WF" __offline__ acceptance T954
t4_assert_eq "0" "$WB_RC" "T705 AC1 空白包裹 workflow.txt rc=0"
t4_assert_contains "$WB_OUT" "类型：docs" "T705 AC1 workflow.txt 忽略首尾空白/空行"

run_wb "$REPO_WF" __offline__ stale
t4_assert_eq "0" "$WB_RC" "T705 AC3 workflow stale rc=0"
t4_assert_eq "" "$WB_ERR" "T705 AC3 workflow stale stderr 空"
t4_assert_contains "$WB_OUT" "T951 · 任务目录缺 qa-verify.md" "T705 AC3 stale 点名缺产物任务号与文件"
t4_assert_not_contains "$WB_OUT" "T951 · 任务目录缺 kickoff.md" "T705 AC3 声明 feat 不缺 kickoff 不误报"
t4_assert_not_contains "$WB_OUT" "T951 · 任务目录缺 prd.md" "T705 AC3 声明 feat 不缺 prd 不误报"
t4_assert_contains "$WB_OUT" "T953 · 未知 workflow 类型：bogus" "T705 AC3 stale 未知类型报一条"
t4_assert_eq "1" "$(printf '%s\n' "$WB_OUT" | grep -c '^- T953 .*未知 workflow 类型' || true)" "T705 AC3 未知类型仅一条"
t4_assert_not_contains "$WB_OUT" "T950 · 任务目录缺" "T705 AC3 齐产物任务不报缺"
t4_assert_not_contains "$WB_OUT" "T952 · 任务目录缺" "T705 AC3 未声明类型不报 workflow 缺失"
t4_assert_not_contains "$WB_OUT" "T954 · 任务目录缺" "T705 AC3 空白包裹声明齐产物不报缺"
t4_assert_eq "$SNAP_WF_BEFORE" "$(git -C "$REPO_WF" status --porcelain)" "T705 AC4 stale 只读"
STALE_WF_RUN1="$WB_OUT"
run_wb "$REPO_WF" __offline__ stale
t4_assert_eq "$STALE_WF_RUN1" "$WB_OUT" "T705 AC3 stale 连跑两次一致（确定性）"

# 变异自证：缺产物写成存在 / 未知类型去掉「未核」/ stale 不报未知 ⇒ 原断言必红
MUT_WF="$LAB/mut-wf-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_WF" >/dev/null || { t4_bad "T705 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/❌ 缺失/✅ 存在/g; s/未知 workflow 类型：/类型提示：/g' "$MUT_WF/fleet/lib/workbench.sh"
MUT_ACC="$( cd "$REPO_WF" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_WF/nao-fleet.sh" workbench acceptance T951 2>/dev/null )"
t4_assert_not_contains "$MUT_ACC" "- qa-verify.md：❌ 缺失" "T705 变异自证：缺产物写成存在 ⇒ ❌ 断言必红"
MUT_UNK="$( cd "$REPO_WF" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_WF/nao-fleet.sh" workbench acceptance T953 2>/dev/null )"
t4_assert_not_contains "$MUT_UNK" "workflow：未核（未知 workflow 类型：bogus）" "T705 变异自证：未知类型去未核 ⇒ 口径断言必红"
MUT_STALE="$( cd "$REPO_WF" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_WF/nao-fleet.sh" workbench stale 2>/dev/null )"
t4_assert_not_contains "$MUT_STALE" "T953 · 未知 workflow 类型：bogus" "T705 变异自证：stale 未知类型文案丢失 ⇒ 断言必红"

# ============================================================ T707 AC3/AC4 gates 可核状态（只读解析）
REPO_G="$LAB/repo-gates"
init_repo "$REPO_G"
git -C "$REPO_G" checkout -q -b feat/960-gates
for t in T960-docs-ok T961-docs-bad T962-docs-nosig T963-docs-noqa T964-fix-ok T965-fix-miss T966-iter T967-custom; do
  mkdir -p "$REPO_G/.nao-fleet/tasks/$t"
done
cat > "$REPO_G/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T960 · docs 全绿夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T960-docs-ok/
- T961 · docs 门禁非零夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T961-docs-bad/
- T962 · docs 无门禁信号夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T962-docs-nosig/
- T963 · docs 缺 qa-verify 夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T963-docs-noqa/
- T964 · fix 全绿夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T964-fix-ok/
- T965 · fix 缺 repro/回归夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T965-fix-miss/
- T966 · iteration 缺关键字夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T966-iter/
- T967 · 自定义 gate 夹具 · 进行中 · rd-infra · feat/960-gates · tasks/T967-custom/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_G/.nao-fleet/task-archive.md"
printf 'docs\n' > "$REPO_G/.nao-fleet/tasks/T960-docs-ok/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T960-docs-ok/kickoff.md"
printf '# QA\n\n- check：exit=0 · PASS=1\n- docs-build：rc=0 · PASS=1\n' > "$REPO_G/.nao-fleet/tasks/T960-docs-ok/qa-verify.md"
printf 'docs\n' > "$REPO_G/.nao-fleet/tasks/T961-docs-bad/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T961-docs-bad/kickoff.md"
printf '# QA\n\n- check：exit=1 · FAIL=1\n- docs-build：exit=2 · FAIL=1\n' > "$REPO_G/.nao-fleet/tasks/T961-docs-bad/qa-verify.md"
printf 'docs\n' > "$REPO_G/.nao-fleet/tasks/T962-docs-nosig/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T962-docs-nosig/kickoff.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1\n' > "$REPO_G/.nao-fleet/tasks/T962-docs-nosig/qa-verify.md"
printf 'docs\n' > "$REPO_G/.nao-fleet/tasks/T963-docs-noqa/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T963-docs-noqa/kickoff.md"
printf 'fix\n' > "$REPO_G/.nao-fleet/tasks/T964-fix-ok/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T964-fix-ok/kickoff.md"
printf '# fix note\n' > "$REPO_G/.nao-fleet/tasks/T964-fix-ok/fix-note.md"
printf '#!/usr/bin/env bash\n' > "$REPO_G/.nao-fleet/tasks/T964-fix-ok/repro.sh"
printf '# QA\n\n- check：exit=0\n- 回归：已跑全绿\n' > "$REPO_G/.nao-fleet/tasks/T964-fix-ok/qa-verify.md"
printf 'fix\n' > "$REPO_G/.nao-fleet/tasks/T965-fix-miss/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T965-fix-miss/kickoff.md"
printf '# fix note\n' > "$REPO_G/.nao-fleet/tasks/T965-fix-miss/fix-note.md"
printf '# QA\n\n- check：exit=0\n' > "$REPO_G/.nao-fleet/tasks/T965-fix-miss/qa-verify.md"
printf 'iteration\n' > "$REPO_G/.nao-fleet/tasks/T966-iter/workflow.txt"
printf '# notes\n' > "$REPO_G/.nao-fleet/tasks/T966-iter/notes.md"
printf '# research\n' > "$REPO_G/.nao-fleet/tasks/T966-iter/research.md"
mkdir -p "$REPO_G/.nao-fleet/overlay"
cat > "$REPO_G/.nao-fleet/overlay/workflow.yaml" <<'EOF'
version: 1
types:
  custom-gate-wf:
    description: 自定义 gate 夹具
    deliverable: T
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [custom-gate]
EOF
printf 'custom-gate-wf\n' > "$REPO_G/.nao-fleet/tasks/T967-custom/workflow.txt"
printf '# kickoff\n' > "$REPO_G/.nao-fleet/tasks/T967-custom/kickoff.md"
git -C "$REPO_G" add -A
git -C "$REPO_G" commit -qm "chore: T707 gates 夹具"
git -C "$REPO_G" update-ref refs/remotes/origin/feat/960-gates HEAD
git -C "$REPO_G" update-ref refs/remotes/origin/main refs/heads/main
SNAP_G_BEFORE="$(git -C "$REPO_G" status --porcelain)"

gates_line() { printf '%s\n' "$1" | grep '^gates：' || true; }
run_wb "$REPO_G" __offline__ acceptance T960
t4_assert_eq "0" "$WB_RC" "T707 AC3 docs 全绿 acceptance rc=0"
t4_assert_eq "gates：qa-verify.md ✅ · check ✅ · docs-build ✅" "$(gates_line "$WB_OUT")" "T707 AC3 docs check/docs-build exit=0 均 ✅"
G_RUN1="$WB_OUT"
run_wb "$REPO_G" __offline__ acceptance T960
t4_assert_eq "$G_RUN1" "$WB_OUT" "T707 acceptance 连跑两次一致（确定性）"

run_wb "$REPO_G" __offline__ acceptance T961
t4_assert_eq "0" "$WB_RC" "T707 AC3 docs 门禁非零 acceptance 仍 rc=0"
t4_assert_eq "gates：qa-verify.md ✅ · check ❌ · docs-build ❌" "$(gates_line "$WB_OUT")" "T707 AC3/AC4 check/docs-build exit 非 0 ⇒ ❌（不写成 ✅）"

run_wb "$REPO_G" __offline__ acceptance T962
t4_assert_eq "0" "$WB_RC" "T707 AC3 docs 无门禁信号 acceptance rc=0"
t4_assert_eq "gates：qa-verify.md ✅ · check 未核（人工） · docs-build 未核（人工）" "$(gates_line "$WB_OUT")" "T707 AC3 解析不到 ⇒ 未核（人工）"

run_wb "$REPO_G" __offline__ acceptance T963
t4_assert_eq "0" "$WB_RC" "T707 AC3 docs 缺 qa-verify acceptance rc=0"
t4_assert_eq "gates：qa-verify.md ❌ · check 未核（人工） · docs-build 未核（人工）" "$(gates_line "$WB_OUT")" "T707 AC3 缺 qa-verify ⇒ qa-verify.md ❌ / 其余未核（人工）"

run_wb "$REPO_G" __offline__ acceptance T964
t4_assert_eq "0" "$WB_RC" "T707 AC3 fix 全绿 acceptance rc=0"
t4_assert_eq "gates：repro ✅ · regression-test ✅ · check ✅" "$(gates_line "$WB_OUT")" "T707 AC3 repro 有文件/回归/check 均 ✅"

run_wb "$REPO_G" __offline__ acceptance T965
t4_assert_eq "0" "$WB_RC" "T707 AC3 fix 缺 repro/回归 acceptance rc=0"
t4_assert_eq "gates：repro ❌ · regression-test 未核（人工） · check ✅" "$(gates_line "$WB_OUT")" "T707 AC3 无 repro.* ⇒ ❌ / 无回归字样 ⇒ 未核（人工）"

run_wb "$REPO_G" __offline__ acceptance T966
t4_assert_eq "0" "$WB_RC" "T707 AC3 iteration acceptance rc=0"
t4_assert_eq "gates：options-and-tradeoffs 未核（人工） · recommendation 未核（人工） · open-questions 未核（人工）" "$(gates_line "$WB_OUT")" "T707 AC3 iteration 缺关键字 ⇒ 未核（人工）"
t4_assert_contains "$WB_OUT" "缺产物：0 个" "T707 AC3 iteration artifacts 齐时缺产物 0"
run_wb "$REPO_G" __offline__ acceptance T967
t4_assert_eq "0" "$WB_RC" "T707 AC3 未知 gate acceptance rc=0"
t4_assert_eq "gates：custom-gate 未核（人工）" "$(gates_line "$WB_OUT")" "T707 AC3 未知/自定义 gate 恒未核（人工）"
t4_assert_eq "$SNAP_G_BEFORE" "$(git -C "$REPO_G" status --porcelain)" "T707 AC4 gates 检查只读（git status 不变）"

# 变异自证：把 exit 非 0 写成 ✅ / 未知 gate 写成 ✅ ⇒ 原断言必红
MUT_G="$LAB/mut-gates-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_G" >/dev/null || { t4_bad "T707 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/if (( anybad )); then st="❌"; status="fail"; elif (( any0 )); then st="✅"; status="ok"; fi/if (( any0 || anybad )); then st="✅"; status="ok"; fi/' "$MUT_G/fleet/lib/workbench.sh"
MUT_G_BAD="$( cd "$REPO_G" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_G/nao-fleet.sh" workbench acceptance T961 2>/dev/null )"
t4_assert_not_contains "$(gates_line "$MUT_G_BAD")" "check ❌" "T707 AC4 变异自证：exit 非 0 被写成 ✅ ⇒ ❌ 断言必红"
t4_assert_contains "$(gates_line "$MUT_G_BAD")" "check ✅" "T707 AC4 变异夹具确实把非 0 写成了 ✅"
MUT_G2="$LAB/mut-gates2-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_G2" >/dev/null || { t4_bad "T707 变异夹具 2：克隆 scripts 失败"; t4_exit; }
sed -i 's/^      \*) ;;$/      *) st="✅"; status="ok"; source="heuristic"; file="qa-verify.md" ;;/' "$MUT_G2/fleet/lib/workbench.sh"
MUT_G_UNK="$( cd "$REPO_G" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_G2/nao-fleet.sh" workbench acceptance T967 2>/dev/null )"
t4_assert_not_contains "$(gates_line "$MUT_G_UNK")" "custom-gate 未核（人工）" "T707 AC4 变异自证：未知 gate 写成 ✅ ⇒ 未核断言必红"
t4_assert_contains "$(gates_line "$MUT_G_UNK")" "custom-gate ✅" "T707 AC4 变异夹具确实把未知 gate 写成了 ✅"

# ============================================================ T708 D 讨论模板 + acceptance D<编号>
TPL_N="$R/.agents/templates/discussion/notes.md.example"
TPL_R="$R/.agents/templates/discussion/research.md.example"
t4_assert_file "$TPL_N" "T708 AC1 notes.md.example 模板存在"
t4_assert_file "$TPL_R" "T708 AC1 research.md.example 模板存在"
for h in 背景 候选选项 倾向 决策 未决; do
  t4_assert_contains "$(cat "$TPL_N")" "## $h" "T708 AC1 notes 模板固定章节：$h"
done
for h in 结论摘要 来源 适配三栏 未检索到; do
  t4_assert_contains "$(cat "$TPL_R")" "## $h" "T708 AC1 research 模板固定章节：$h"
done
REPO_D="$LAB/repo-discussion"
init_repo "$REPO_D"
mkdir -p "$REPO_D/.nao-fleet/discussions/D3-good" "$REPO_D/.nao-fleet/discussions/D4-nokw" "$REPO_D/.nao-fleet/discussions/D30-other"
cat > "$REPO_D/.nao-fleet/discussions/D3-good/notes.md" <<'EOF'
# 讨论 · D3 夹具

## 背景
夹具说明。

## 候选选项
- A：做法一
- B：做法二

## 倾向
- 推荐 A。

## 决策
- 待拍。

## 未决
- 入口命名。
EOF
printf '# 讨论 · 缺关键字夹具\n\n## 背景\n没有任何 gate 关键字。\n' > "$REPO_D/.nao-fleet/discussions/D4-nokw/notes.md"
printf '# 讨论 · 前缀干扰夹具\n\n## 背景\n不能误匹配 D3。\n' > "$REPO_D/.nao-fleet/discussions/D30-other/notes.md"
git -C "$REPO_D" add -A
git -C "$REPO_D" commit -qm "chore: T708 D 夹具"
SNAP_D_BEFORE="$(git -C "$REPO_D" status --porcelain)"
run_wb "$REPO_D" __offline__ acceptance D3
t4_assert_eq "0" "$WB_RC" "T708 AC1 acceptance D3 rc=0"
t4_assert_eq "" "$WB_ERR" "T708 AC1 acceptance D3 stderr 空"
t4_assert_contains "$WB_OUT" "类型：iteration" "T708 AC1 输出类型：iteration"
t4_assert_contains "$WB_OUT" "- notes.md：✅ 存在" "T708 AC1 artifacts notes.md ✅"
t4_assert_contains "$WB_OUT" "- research.md：❌ 缺失" "T708 AC1 artifacts research.md ❌"
t4_assert_contains "$WB_OUT" "gates：options-and-tradeoffs ✅ · recommendation ✅ · open-questions ✅" "T708 AC1 iteration 三 gate 关键字命中 ✅"
t4_assert_contains "$WB_OUT" "缺产物：1 个" "T708 AC1 缺产物计数 1"
D_RUN1="$WB_OUT"
run_wb "$REPO_D" __offline__ acceptance D3
t4_assert_eq "$D_RUN1" "$WB_OUT" "T708 AC1 acceptance D3 连跑两次一致"
t4_assert_eq "$SNAP_D_BEFORE" "$(git -C "$REPO_D" status --porcelain)" "T708 AC1 D3 只读（git status 不变）"
t4_assert_eq "" "$(git -C "$REPO_D" status --porcelain)" "T708 AC5 自证：夹具工作区为空"
run_wb "$REPO_D" __offline__ acceptance D4
t4_assert_eq "0" "$WB_RC" "T708 AC2 D4 缺关键字 acceptance rc=0"
t4_assert_contains "$WB_OUT" "gates：options-and-tradeoffs 未核（人工） · recommendation 未核（人工） · open-questions 未核（人工）" "T708 AC2 缺关键字 ⇒ 三 gate 未核（人工）不写成 ✅"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "T708 AC2 未核不写成 ✅/通过"
run_wb "$REPO_D" __offline__ acceptance D99
t4_assert_eq "0" "$WB_RC" "T708 AC1 D99 不存在 rc=0"
t4_assert_contains "$WB_OUT" "未找到讨论目录 D99" "T708 AC1 D99 明确提示"
run_wb "$REPO_D" __offline__ acceptance D3
t4_assert_eq "0" "$WB_RC" "T708 AC5 D 夹具 HEAD 后复绿"
t4_assert_contains "$WB_OUT" "类型：iteration" "T708 AC5 复绿输出含类型"
MUT_D="$LAB/mut-discussion-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_D" >/dev/null || { t4_bad "T708 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/if (( hit )); then st="✅"; status="ok"; source="heuristic"; file="notes.md"; fi ;;/if true; then st="✅"; status="ok"; source="heuristic"; file="notes.md"; fi ;;/' "$MUT_D/fleet/lib/workbench.sh"
MUT_D_OUT="$( cd "$REPO_D" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_D/nao-fleet.sh" workbench acceptance D4 2>/dev/null )"
t4_assert_not_contains "$MUT_D_OUT" "options-and-tradeoffs 未核（人工）" "T708 AC2 变异自证：缺关键字被写成 ✅ ⇒ 未核断言必红"
t4_assert_contains "$MUT_D_OUT" "options-and-tradeoffs ✅" "T708 AC2 变异夹具确实写成了 ✅"
t4_assert_eq "" "$(git -C "$REPO_D" status --porcelain)" "T708 AC5 变异后仍只读"

# ============================================================ T709 AC1/AC2 acceptance --json（主路径 + 异常/缺项）
json_valid() { # <文本> → 0=合法单个 JSON 对象 / 2=非法
  printf '%s' "$1" | node -e '
    let s=""; process.stdin.on("data",d=>s+=d).on("end",()=>{
      try { const j=JSON.parse(s); process.exit(j && typeof j==="object" && !Array.isArray(j) ? 0 : 2); }
      catch (e) { process.exit(2); }
    });
  '
}
json_expr() { # <文本> <js 表达式（j 为解析结果）> → stdout
  printf '%s' "$1" | EXPR="$2" node -e '
    const fs=require("fs");
    const j=JSON.parse(fs.readFileSync(0,"utf8"));
    const v=eval(process.env.EXPR);
    process.stdout.write(typeof v==="string" ? v : JSON.stringify(v));
  '
}
SNAP_JSON_BEFORE="$(git -C "$REPO_ACC" status --porcelain)"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900 --json
t4_assert_eq "0" "$WB_RC" "T709 AC1 acceptance T900 --json rc=0"
t4_assert_eq "" "$WB_ERR" "T709 AC1 --json stderr 空"
t4_assert_eq "0" "$(json_valid "$WB_OUT"; echo $?)" "T709 AC1 stdout 恰为单个合法 JSON（无杂行）"
t4_assert_eq "1" "$(json_expr "$WB_OUT" 'j.schema')" "T709 AC1 JSON 含 schema:1"
t4_assert_eq "T900" "$(json_expr "$WB_OUT" 'j.task')" "T709 AC1 task 字段 = T900"
t4_assert_eq "docs" "$(json_expr "$WB_OUT" 'j.workflow.type')" "T709 AC1 workflow.type 来自 workflow.txt"
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.workflow.status')" "T709 AC1 workflow.status=ok"
t4_assert_eq "kickoff.md:true,qa-verify.md:true" \
  "$(json_expr "$WB_OUT" 'j.artifacts.map(a=>a.name+":"+a.present).join(",")')" \
  "T709 AC1 artifacts 逐项存在性与文本版一致"
t4_assert_eq "qa-verify.md:✅,check:未核（人工）,docs-build:未核（人工）" \
  "$(json_expr "$WB_OUT" 'j.gates.map(g=>g.name+":"+g.status).join(",")')" \
  "T709 AC1 workflow gates 逐项状态与文本版一致（含未核）"
t4_assert_eq "901" "$(json_expr "$WB_OUT" 'j.pr.number')" "T709 AC1 PR 号来自假 gh"
t4_assert_eq "OPEN" "$(json_expr "$WB_OUT" 'j.pr.state')" "T709 AC1 PR 状态事实一致"
t4_assert_eq "否" "$(json_expr "$WB_OUT" 'j.pr.draft')" "T709 AC1 PR Draft 事实一致"
t4_assert_eq "MERGEABLE" "$(json_expr "$WB_OUT" 'j.pr.mergeable')" "T709 AC1 PR 可合并事实一致"
t4_assert_eq "是（#510）" "$(json_expr "$WB_OUT" 'j.pr.closes')" "T709 AC1 Closes #510 事实一致"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.branch.unpushed')" "T709 AC1 未推送提交事实一致"
t4_assert_eq "干净" "$(json_expr "$WB_OUT" 'j.branch.workspace')" "T709 AC1 工作区事实一致"
t4_assert_eq "已删除 T900 行" "$(json_expr "$WB_OUT" 'j.archive.task_idx')" "T709 AC1 归档 task-idx 事实一致"
t4_assert_eq "有归档行" "$(json_expr "$WB_OUT" 'j.archive.task_archive')" "T709 AC1 归档 task-archive 事实一致"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.qa.exit')" "T709 AC1 QA exit 门禁数字一致"
t4_assert_eq "42" "$(json_expr "$WB_OUT" 'j.qa.pass')" "T709 AC1 QA PASS 门禁数字一致"
t4_assert_eq "1" "$(json_expr "$WB_OUT" 'j.qa.skip')" "T709 AC1 QA SKIP 门禁数字一致"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.qa.degrade')" "T709 AC1 QA DEGRADE 门禁数字一致"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.qa.note')" "T709 AC1 QA NOTE 门禁数字一致"
t4_assert_eq "exit=0 · PASS=42 · SKIP=1 · DEGRADE=0 · NOTE=2" "$(json_expr "$WB_OUT" 'j.qa.summary')" \
  "T709 AC1 QA 门禁汇总与文本一致"
t4_assert_eq "AC1,AC2" "$(json_expr "$WB_OUT" 'j.acs.map(a=>a.id).join(",")')" "T709 AC1 AC 列表逐条一致"
t4_assert_eq "验收汇总输出固定 7 节" "$(json_expr "$WB_OUT" 'j.acs[0].text')" "T709 AC1 AC 正文一致"
t4_assert_eq "calls=3 · token=150 · cost=0.020000 USD" "$(json_expr "$WB_OUT" 'j.usage.summary')" \
  "T709 AC1 用量汇总与文本一致"
t4_assert_eq "3" "$(json_expr "$WB_OUT" 'j.usage.calls')" "T709 AC1 usage.calls 来自 token-usage.json"
t4_assert_eq "150" "$(json_expr "$WB_OUT" 'j.usage.tokens')" "T709 AC1 usage.tokens 汇总一致"
t4_assert_eq "0.02" "$(json_expr "$WB_OUT" 'j.usage.cost')" "T709 AC1 usage.cost 一致"
t4_assert_contains "$(json_expr "$WB_OUT" 'j.draft')" "验收汇总草稿 · T900" "T709 AC1 draft 含验收评论草稿头"
t4_assert_contains "$(json_expr "$WB_OUT" 'j.draft')" "- PR：PR #901 · OPEN" "T709 AC1 draft PR 摘要一致"
t4_assert_contains "$(json_expr "$WB_OUT" 'j.draft')" "- QA 门禁：exit=0 · PASS=42 · SKIP=1 · DEGRADE=0 · NOTE=2" \
  "T709 AC1 draft QA 门禁摘要一致"
t4_assert_contains "$(json_expr "$WB_OUT" 'j.draft')" "  - AC1：验收汇总输出固定 7 节" "T709 AC1 draft 含 AC 列表"
t4_assert_eq "$SNAP_JSON_BEFORE" "$(git -C "$REPO_ACC" status --porcelain)" "T709 AC4 --json 只读（git status 不变）"
JSON_RUN1="$WB_OUT"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900 --json
t4_assert_eq "$JSON_RUN1" "$WB_OUT" "T709 AC1 --json 连跑两次逐字一致（确定性）"

# 缺内容/离线：JSON 如实标未核/无记录/未声明，不伪造通过
run_wb "$REPO_ACC2" __offline__ acceptance T901 --json
t4_assert_eq "0" "$WB_RC" "T709 AC2 缺文件/离线 acceptance --json rc=0"
t4_assert_eq "" "$WB_ERR" "T709 AC2 缺文件/离线 --json stderr 空"
t4_assert_eq "0" "$(json_valid "$WB_OUT"; echo $?)" "T709 AC2 缺文件/离线仍输出单个合法 JSON"
t4_assert_eq "未核（离线）" "$(json_expr "$WB_OUT" 'j.pr.state')" "T709 AC2 离线 PR 标未核"
t4_assert_eq "未核（缺 qa-verify.md）" "$(json_expr "$WB_OUT" 'j.qa.summary')" "T709 AC2 缺 qa-verify 标未核"
t4_assert_eq "未核" "$(json_expr "$WB_OUT" 'j.qa.pass')" "T709 AC2 缺门禁数字不伪造 PASS"
t4_assert_eq "无记录" "$(json_expr "$WB_OUT" 'j.usage.summary')" "T709 AC2 缺 token-usage 标无记录"
t4_assert_eq "undeclared" "$(json_expr "$WB_OUT" 'j.workflow.status')" "T709 AC2 未声明 workflow 如实标 undeclared"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.artifacts.length')" "T709 AC2 未声明 workflow 不编造 artifacts"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.gates.length')" "T709 AC2 未声明 workflow 不编造 gates"

# AC2 用法错误：--json 仅 acceptance；未知旗标/多余参数 ⇒ stderr + rc=2 且 stdout 空
run_wb "$REPO_ACC" "$FAKE_OK" stale --json
t4_assert_eq "2" "$WB_RC" "T709 AC2 stale --json rc=2"
t4_assert_contains "$WB_ERR" "--json 仅用于 workbench acceptance" "T709 AC2 stale --json stderr 点名"
t4_assert_eq "" "$WB_OUT" "T709 AC2 stale --json stdout 空"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance --json
t4_assert_eq "2" "$WB_RC" "T709 AC2 acceptance --json 缺任务号 rc=2"
t4_assert_contains "$WB_ERR" "需要任务号" "T709 AC2 acceptance --json 缺任务号 stderr 提示"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900 --json extra
t4_assert_eq "2" "$WB_RC" "T709 AC2 acceptance --json 多余参数 rc=2"
t4_assert_contains "$WB_ERR" "只接受一个任务号" "T709 AC2 acceptance --json 多余参数 stderr 提示"
t4_assert_eq "" "$WB_OUT" "T709 AC2 acceptance --json 多余参数 stdout 空"
run_wb "$REPO_ACC" "$FAKE_OK" acceptance T900 --bogus
t4_assert_eq "2" "$WB_RC" "T709 AC2 acceptance 未知旗标 rc=2"
t4_assert_eq "" "$WB_OUT" "T709 AC2 acceptance 未知旗标 stdout 空"
run_wb "$REPO_ACC" "$FAKE_OK" stale --bogus
t4_assert_eq "2" "$WB_RC" "T709 AC2 stale 未知旗标 rc=2"
t4_assert_contains "$WB_ERR" "只接受 --all" "T709 AC2 stale 未知旗标 stderr 指向 --all"
run_wb "$REPO_ACC" "$FAKE_OK" stale --all extra
t4_assert_eq "2" "$WB_RC" "T709 AC2 stale --all 多余参数 rc=2"
t4_assert_contains "$WB_ERR" "不接受额外参数" "T709 AC2 stale --all 多余参数 stderr 提示"
run_wb "$REPO_ACC" "$FAKE_OK" bogus --json
t4_assert_eq "2" "$WB_RC" "T709 AC2 未知子模式 + --json rc=2"
t4_assert_eq "" "$WB_OUT" "T709 AC2 未知子模式 + --json stdout 空"

# ============================================================ T709 AC3/AC4 stale --all（逐仓分组/缺路径/无联动/只读/不调 gh）
t709_group() { # <文本> <code> → 该仓分组正文（到下一个「仓 」或结尾）
  printf '%s\n' "$1" | awk -v p="仓 $2（" 'index($0,p)==1{f=1;next} /^仓 /{f=0} f{print}'
}
REPO_ALL_MAIN="$LAB/t709-main"
REPO_ALL_API="$LAB/t709-api"
REPO_ALL_CLEAN="$LAB/t709-clean"
REPO_ALL_GONE="$LAB/t709-gone"
init_repo "$REPO_ALL_API"
mkdir -p "$REPO_ALL_API/.nao-fleet/tasks/T920-gap"
cat > "$REPO_ALL_API/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T920 · 联动脏仓 · 进行中 · rd-infra · feat/920-gone · tasks/T920-gap/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_ALL_API/.nao-fleet/task-archive.md"
printf '# kickoff\n' > "$REPO_ALL_API/.nao-fleet/tasks/T920-gap/kickoff.md"
printf '# PRD\n\n## 七、AC\n\n- **AC1**：联动脏仓\n' > "$REPO_ALL_API/.nao-fleet/tasks/T920-gap/prd.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_ALL_API/.nao-fleet/tasks/T920-gap/qa-verify.md"
git -C "$REPO_ALL_API" add -A
git -C "$REPO_ALL_API" commit -qm "chore: T709 联动脏仓夹具"
git -C "$REPO_ALL_API" update-ref refs/remotes/origin/main refs/heads/main

init_repo "$REPO_ALL_CLEAN"
git -C "$REPO_ALL_CLEAN" checkout -q -b feat/911-clean
mkdir -p "$REPO_ALL_CLEAN/.nao-fleet/tasks/T911-clean"
cat > "$REPO_ALL_CLEAN/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T911 · 联动干净仓 · 进行中 · rd-infra · feat/911-clean · tasks/T911-clean/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_ALL_CLEAN/.nao-fleet/task-archive.md"
printf '# kickoff\n' > "$REPO_ALL_CLEAN/.nao-fleet/tasks/T911-clean/kickoff.md"
printf '# PRD\n\n## 七、AC\n\n- **AC1**：联动干净仓\n' > "$REPO_ALL_CLEAN/.nao-fleet/tasks/T911-clean/prd.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_ALL_CLEAN/.nao-fleet/tasks/T911-clean/qa-verify.md"
git -C "$REPO_ALL_CLEAN" add -A
git -C "$REPO_ALL_CLEAN" commit -qm "chore: T709 联动干净仓夹具"
git -C "$REPO_ALL_CLEAN" update-ref refs/remotes/origin/main refs/heads/main
git -C "$REPO_ALL_CLEAN" update-ref refs/remotes/origin/feat/911-clean HEAD

init_repo "$REPO_ALL_MAIN"
mkdir -p "$REPO_ALL_MAIN/.nao-fleet"
cat > "$REPO_ALL_MAIN/.nao-fleet/collaborations.yaml" <<'EOF'
repos:
  - code: api
    path: ../t709-api
  - code: clean
    path: ../t709-clean
  - code: gone
    path: ../t709-gone
EOF
git -C "$REPO_ALL_MAIN" add -A
git -C "$REPO_ALL_MAIN" commit -qm "chore: T709 联动仓清单夹具"

SPY709_BIN="$LAB/t709-bin"
SPY709_LOG="$LAB/t709-spy.log"
mkdir -p "$SPY709_BIN"
cat > "$SPY709_BIN/gh" <<EOF
#!/usr/bin/env bash
printf 'gh %s\\n' "\$*" >> "$SPY709_LOG"
exit 1
EOF
chmod +x "$SPY709_BIN/gh"
spy709_count() { if [ -f "$SPY709_LOG" ]; then grep -c . "$SPY709_LOG" || true; else printf '0\n'; fi; }
SNAP709_MAIN="$(git -C "$REPO_ALL_MAIN" status --porcelain)"
SNAP709_API="$(git -C "$REPO_ALL_API" status --porcelain)"
SNAP709_CLEAN="$(git -C "$REPO_ALL_CLEAN" status --porcelain)"
run_wb "$REPO_ALL_MAIN" "$SPY709_BIN" stale --all
t4_assert_eq "0" "$WB_RC" "T709 AC3 stale --all rc=0"
t4_assert_eq "" "$WB_ERR" "T709 AC3 stale --all stderr 空（无无谓告警）"
t4_assert_contains "$WB_OUT" "仓 api（" "T709 AC3 逐仓分组：仓 api"
t4_assert_contains "$WB_OUT" "仓 clean（" "T709 AC3 逐仓分组：仓 clean"
t4_assert_contains "$WB_OUT" "仓 gone（" "T709 AC3 逐仓分组：仓 gone"
t4_assert_contains "$(t709_group "$WB_OUT" api)" "- T920 · 分支缺失（feat/920-gone）" "T709 AC3 有 stale 仓逐条点名"
t4_assert_contains "$(t709_group "$WB_OUT" clean)" "- 无残留" "T709 AC3 干净仓打印「无残留」"
t4_assert_not_contains "$(t709_group "$WB_OUT" clean)" "T920" "T709 AC3 干净仓不串入脏仓发现项"
t4_assert_contains "$(t709_group "$WB_OUT" gone)" "- 未核（路径不存在）" "T709 AC3 缺路径仓标「未核（路径不存在）」"
t4_assert_not_contains "$(t709_group "$WB_OUT" gone)" "无残留" "T709 AC3 缺路径仓不伪造无残留"
t4_assert_not_contains "$(t709_group "$WB_OUT" gone)" "✅" "T709 AC3 缺路径仓未核不写成通过"
t4_assert_eq "0" "$(spy709_count)" "T709 AC3/A4 --all 不调用 gh（不跨仓调 gh）"
t4_assert_eq "$SNAP709_MAIN" "$(git -C "$REPO_ALL_MAIN" status --porcelain)" "T709 AC4 --all 只读：调用方仓 git status 不变"
t4_assert_eq "$SNAP709_API" "$(git -C "$REPO_ALL_API" status --porcelain)" "T709 AC4 --all 只读：脏仓 git status 不变"
t4_assert_eq "$SNAP709_CLEAN" "$(git -C "$REPO_ALL_CLEAN" status --porcelain)" "T709 AC4 --all 只读：干净仓 git status 不变"
ALL_RUN1="$WB_OUT"
run_wb "$REPO_ALL_MAIN" "$SPY709_BIN" stale --all
t4_assert_eq "$ALL_RUN1" "$WB_OUT" "T709 AC3 --all 连跑两次逐字一致（确定性）"

# 无 collaborations ⇒ 无联动仓 rc=0
REPO_ALL_NONE="$LAB/t709-none"
init_repo "$REPO_ALL_NONE"
run_wb "$REPO_ALL_NONE" "$SPY709_BIN" stale --all
t4_assert_eq "0" "$WB_RC" "T709 AC3 无 collaborations stale --all rc=0"
t4_assert_eq "" "$WB_ERR" "T709 AC3 无 collaborations stderr 空"
t4_assert_contains "$WB_OUT" "无联动仓" "T709 AC3 无 collaborations 提示无联动仓"
t4_assert_not_contains "$WB_OUT" "仓 " "T709 AC3 无 collaborations 无仓分组"

# 空列表 manifest ⇒ 无联动仓 rc=0（lenient 仅 --all 用）
REPO_ALL_EMPTY="$LAB/t709-empty"
init_repo "$REPO_ALL_EMPTY"
mkdir -p "$REPO_ALL_EMPTY/.nao-fleet"
printf 'version: 1\nrepos:\n' > "$REPO_ALL_EMPTY/.nao-fleet/collaborations.yaml"
run_wb "$REPO_ALL_EMPTY" "$SPY709_BIN" stale --all
t4_assert_eq "0" "$WB_RC" "T709 AC3 空 repos 列表 stale --all rc=0"
t4_assert_contains "$WB_OUT" "无联动仓" "T709 AC3 空 repos 列表提示无联动仓"

# 旧路径 .agents/fleet.yaml 兼容 + 弃用 warn（同 manifest 口径）
REPO_ALL_LEG="$LAB/t709-legacy"
init_repo "$REPO_ALL_LEG"
mkdir -p "$REPO_ALL_LEG/.agents"
printf 'repos:\n  - code: clean\n    path: ../t709-clean\n' > "$REPO_ALL_LEG/.agents/fleet.yaml"
run_wb "$REPO_ALL_LEG" "$SPY709_BIN" stale --all
t4_assert_eq "0" "$WB_RC" "T709 AC3 旧路径 manifest stale --all rc=0"
t4_assert_contains "$WB_ERR" "弃用：联动仓 manifest 旧路径" "T709 AC3 旧路径 manifest 弃用 warn"
t4_assert_contains "$WB_OUT" "仓 clean（" "T709 AC3 旧路径 manifest 仍可扫联动仓"
t4_assert_contains "$(t709_group "$WB_OUT" clean)" "- 无残留" "T709 AC3 旧路径 manifest 干净仓无残留"
run_wb "$REPO_ALL_LEG" "$SPY709_BIN" stale
t4_assert_eq "0" "$WB_RC" "T709 AC4 既有 stale（无 --all）rc=0 不回归"
t4_assert_contains "$WB_OUT" "== 本地巡检 ==" "T709 AC4 既有 stale 仍输出本地巡检节"
t4_assert_contains "$WB_OUT" "== 在线复核 ==" "T709 AC4 既有 stale 仍输出在线复核节"
t4_assert_not_contains "$WB_OUT" "仓 clean（" "T709 AC4 既有 stale 不输出 --all 仓分组"

# 变异自证：JSON 伪造 PASS / 缺路径写成通过 / 漏仓 ⇒ 断言必红（在 scripts 克隆副本上变异）
MUT709_JSON="$LAB/t709-mut-json-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT709_JSON" >/dev/null || { t4_bad "T709 变异夹具 1：克隆 scripts 失败"; t4_exit; }
sed -i 's/local qa_exit="未核" qa_pass="未核"/local qa_exit="未核" qa_pass="42"/' "$MUT709_JSON/fleet/lib/workbench.sh"
MUT709_JSON_OUT="$( cd "$REPO_ACC2" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT709_JSON/nao-fleet.sh" workbench acceptance T901 --json 2>/dev/null )"
t4_assert_eq "42" "$(json_expr "$MUT709_JSON_OUT" 'j.qa.pass')" "T709 AC4 变异自证：缺门禁被伪造成 PASS=42 ⇒ 原「未核」断言必红"

MUT709_STALE="$LAB/t709-mut-stale-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT709_STALE" >/dev/null || { t4_bad "T709 变异夹具 2：克隆 scripts 失败"; t4_exit; }
sed -i 's/未核（路径不存在）/✅ 通过/g' "$MUT709_STALE/fleet/lib/workbench.sh"
MUT709_STALE_OUT="$( cd "$REPO_ALL_MAIN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" PATH="$SPY709_BIN:$PATH" bash "$MUT709_STALE/nao-fleet.sh" workbench stale --all 2>/dev/null )"
t4_assert_contains "$(t709_group "$MUT709_STALE_OUT" gone)" "- ✅ 通过" "T709 AC4 变异自证：缺路径未核被伪造成通过（原「未核（路径不存在）」断言必红）"
t4_assert_not_contains "$(t709_group "$MUT709_STALE_OUT" gone)" "未核（路径不存在）" "T709 AC4 变异自证：伪造通过后原未核文案不再存在"

MUT709_SKIP="$LAB/t709-mut-skip-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT709_SKIP" >/dev/null || { t4_bad "T709 变异夹具 3：克隆 scripts 失败"; t4_exit; }
sed -i '0,/for i in "\${!r_codes\[@\]}"; do/s//for i in 0 1; do/' "$MUT709_SKIP/fleet/lib/workbench.sh"
MUT709_SKIP_OUT="$( cd "$REPO_ALL_MAIN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" PATH="$SPY709_BIN:$PATH" bash "$MUT709_SKIP/nao-fleet.sh" workbench stale --all 2>/dev/null )"
t4_assert_not_contains "$MUT709_SKIP_OUT" "仓 gone（" "T709 AC4 变异自证：漏最后一仓 ⇒ 原分组断言必红"
t4_assert_contains "$MUT709_SKIP_OUT" "仓 api（" "T709 AC4 变异夹具仍输出前两仓（非整体崩坏）"

# ============================================================ T712 AC2 stale 扫 open D 讨论
REPO_SD="$LAB/repo-stale-d"
init_repo "$REPO_SD"
git -C "$REPO_SD" checkout -q -b feat/954-stale-d
mkdir -p "$REPO_SD/.nao-fleet/discussions/D10-open-research" \
  "$REPO_SD/.nao-fleet/discussions/D11-open-gates" \
  "$REPO_SD/.nao-fleet/discussions/D12-decided" \
  "$REPO_SD/.nao-fleet/discussions/D13-dropped" \
  "$REPO_SD/.nao-fleet/discussions/D14-open-nonotes"
cat > "$REPO_SD/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions

- D10 · open 缺 research · open · pm · — · discussions/D10-open-research/
- D11 · open gate 未核 · open · pm · — · discussions/D11-open-gates/
- D12 · decided · decided · pm · — · discussions/D12-decided/
- D13 · dropped · dropped · pm · — · discussions/D13-dropped/
- D14 · open 缺 notes · open · pm · — · discussions/D14-open-nonotes/
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_SD/.nao-fleet/task-archive.md"
cat > "$REPO_SD/.nao-fleet/discussions/D10-open-research/notes.md" <<'EOF'
# 讨论 · D10

- 编号：D10
- 状态：open

## 背景
夹具

## 候选选项
- A
- B

## 倾向
- A

## 未决
- 待定
EOF
cat > "$REPO_SD/.nao-fleet/discussions/D11-open-gates/notes.md" <<'EOF'
# 讨论 · D11

- 编号：D11
- 状态：open

## 背景
没有任何 gate 关键字。
EOF
printf '# research\n' > "$REPO_SD/.nao-fleet/discussions/D11-open-gates/research.md"
cat > "$REPO_SD/.nao-fleet/discussions/D12-decided/notes.md" <<'EOF'
# 讨论 · D12

- 编号：D12
- 状态：decided（2026-12-25 拍板）

## 背景
已结束讨论。
EOF
cat > "$REPO_SD/.nao-fleet/discussions/D13-dropped/notes.md" <<'EOF'
# 讨论 · D13

- 编号：D13
- 状态：dropped

## 背景
已丢弃。
EOF
printf '# research\n' > "$REPO_SD/.nao-fleet/discussions/D14-open-nonotes/research.md"
git -C "$REPO_SD" add -A
git -C "$REPO_SD" commit -qm "chore: T712 stale D 夹具"
SNAP_SD_BEFORE="$(git -C "$REPO_SD" status --porcelain)"
run_wb "$REPO_SD" __offline__ stale
t4_assert_eq "0" "$WB_RC" "T712 AC2 stale D 夹具 rc=0"
t4_assert_eq "" "$WB_ERR" "T712 AC2 stale D 夹具 stderr 空"
t4_assert_contains "$WB_OUT" "- D10 · 讨论目录缺 research.md" "T712 AC2 open D 缺 research.md 被点名"
t4_assert_not_contains "$WB_OUT" "- D10 · 讨论目录缺 notes.md" "T712 AC2 D10 notes.md 存在不误报"
t4_assert_contains "$WB_OUT" "- D11 · 讨论 iteration gate 证据未核：options-and-tradeoffs, recommendation, open-questions" "T712 AC2 open D iteration 三 gate 未核被点名"
t4_assert_not_contains "$WB_OUT" "D12 ·" "T712 AC2 decided 讨论不报"
t4_assert_not_contains "$WB_OUT" "D13 ·" "T712 AC2 dropped 讨论不报"
t4_assert_contains "$WB_OUT" "- D14 · 讨论目录缺 notes.md" "T712 AC2 open D 缺 notes.md 被点名"
t4_assert_contains "$WB_OUT" "== 本地巡检 ==" "T712 AC2 既有本地巡检节不变"
t4_assert_contains "$WB_OUT" "== 在线复核 ==" "T712 AC2 既有在线复核节不变"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "T712 AC2 stale D 未核/缺失不写成 ✅/通过"
t4_assert_eq "$SNAP_SD_BEFORE" "$(git -C "$REPO_SD" status --porcelain)" "T712 AC2 stale D 只读（git status 不变）"
STALE_SD_RUN1="$WB_OUT"
run_wb "$REPO_SD" __offline__ stale
t4_assert_eq "$STALE_SD_RUN1" "$WB_OUT" "T712 AC2 stale D 连跑两次输出一致"

# 无 discussions 目录的干净夹具：零 D 发现项
run_wb "$REPO_CLEAN" __offline__ stale
t4_assert_not_contains "$WB_OUT" "讨论目录缺" "T712 AC2 无 discussions 目录零 D 缺产物输出"
t4_assert_not_contains "$WB_OUT" "讨论 iteration gate" "T712 AC2 无 discussions 目录零 D gate 输出"

# --all 复用同一本地函数：联动仓内 open D 同样被点名
REPO_SD_MAIN="$LAB/repo-stale-d-main"
init_repo "$REPO_SD_MAIN"
mkdir -p "$REPO_SD_MAIN/.nao-fleet"
cat > "$REPO_SD_MAIN/.nao-fleet/collaborations.yaml" <<'EOF'
repos:
  - code: api
    path: ../repo-stale-d
EOF
git -C "$REPO_SD_MAIN" add -A
git -C "$REPO_SD_MAIN" commit -qm "chore: T712 --all D 夹具"
run_wb "$REPO_SD_MAIN" __offline__ stale --all
t4_assert_eq "0" "$WB_RC" "T712 AC2 stale --all D 夹具 rc=0"
t4_assert_contains "$(t709_group "$WB_OUT" api)" "- D10 · 讨论目录缺 research.md" "T712 AC2 --all 联动仓 open D 缺产物被点名"
t4_assert_contains "$(t709_group "$WB_OUT" api)" "- D11 · 讨论 iteration gate 证据未核" "T712 AC2 --all 联动仓 open D gate 未核被点名"
t4_assert_not_contains "$(t709_group "$WB_OUT" api)" "D12 ·" "T712 AC2 --all 联动仓 decided 不报"

# 变异自证：漏扫 D（原断言必红）+ 误报 decided（原断言必红）
MUT_SD="$LAB/mut-stale-d-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_SD" >/dev/null || { t4_bad "T712 变异夹具 1：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -c 'for ddir in "\$root"/discussions/D\*/; do' "$MUT_SD/fleet/lib/workbench.sh" || true)" "T712 变异锚点 1：D 扫描循环恰 1 处"
sed -i 's#for ddir in "\$root"/discussions/D\*/; do#for ddir in "$root"/discussions/NEVER*/; do#' "$MUT_SD/fleet/lib/workbench.sh"
MUT_SD_OUT="$( cd "$REPO_SD" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_SD/nao-fleet.sh" workbench stale 2>/dev/null )"
t4_assert_not_contains "$MUT_SD_OUT" "D10 · 讨论目录缺 research.md" "T712 变异自证：stale 漏扫 D ⇒ 原 D10 断言必红"
MUT_SD2="$LAB/mut-stale-decided-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_SD2" >/dev/null || { t4_bad "T712 变异夹具 2：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '状态[：:][[:space:]]*open' "$MUT_SD2/fleet/lib/workbench.sh" || true)" "T712 变异锚点 2：状态过滤恰 1 处"
sed -i '/状态\[：:\]\[\[:space:\]\]\*open.*then/,+1 s/^      continue$/      :/' "$MUT_SD2/fleet/lib/workbench.sh"
MUT_SD2_OUT="$( cd "$REPO_SD" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_SD2/nao-fleet.sh" workbench stale 2>/dev/null )"
t4_assert_contains "$MUT_SD2_OUT" "D12 · 讨论目录缺 research.md" "T712 变异自证：去掉 open 过滤 ⇒ decided 被误报（原 not-contains 断言必红）"

# ============================================================ T712 AC3 check 快照提醒（warn-only）
RUN_CHECK_RC=0; RUN_CHECK_OUT=""
run_check_script() { # <脚本> <仓根> [check 参数...]
  local script="$1" repo="$2"; shift 2
  local of; of="$(mktemp)"
  ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
      -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      NAO_FLEET="$R" NAO_STASH_ROOT="$LAB/no-stash" \
      bash "$script" check "$@" ) >"$of" 2>&1
  RUN_CHECK_RC=$?; RUN_CHECK_OUT="$(cat "$of")"; rm -f "$of"
}
run_check() { local repo="$1"; shift; run_check_script "$FLEET" "$repo" "$@"; }
snap_hints() { printf '%s\n' "$1" | grep -cE '^  ! 快照' || true; }
mk_snap_repo() { # <dir> <快照段文本|__none__>
  local dir="$1" snap="$2"
  mkdir -p "$dir/.nao-fleet/tasks/T990-x"
  printf '# kickoff\n' > "$dir/.nao-fleet/tasks/T990-x/kickoff.md"
  {
    printf '# 任务/Epic/讨论索引（layout 1）\n\n'
    if [ "$snap" != "__none__" ]; then printf '%s\n\n' "$snap"; fi
    printf '## Tasks\n\n- T990 · 快照夹具 · 进行中 · rd-infra · feat/990-snap · tasks/T990-x/\n\n## Epics\n\n## Discussions\n'
  } > "$dir/.nao-fleet/task-idx.md"
}
SNAP_MISS="$LAB/check-snap-miss"; mk_snap_repo "$SNAP_MISS" "__none__"
run_check "$SNAP_MISS"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 快照缺失：check rc=0（warn-only）"
t4_assert_eq "1" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 快照缺失：恰 1 条快照提示"
t4_assert_contains "$RUN_CHECK_OUT" "PM 接续快照区" "T712 AC3 快照缺失：点名 PM 接续快照区缺失"
t4_assert_contains "$RUN_CHECK_OUT" "warn-only，不计 warn / 不改 rc" "T712 AC3 快照提示标明 warn-only 口径"
t4_assert_contains "$RUN_CHECK_OUT" "check: OK · roles=" "T712 AC3 摘要行仍为 OK"
t4_assert_not_contains "$RUN_CHECK_OUT" "warn=" "T712 AC3 快照提示不计入 warn 计数"
run_check "$SNAP_MISS" -v
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 -v check rc=0"
t4_assert_contains "$RUN_CHECK_OUT" "  · 快照：" "T712 AC3 -v 可见快照明细"
t4_assert_contains "$RUN_CHECK_OUT" "Tasks 在办行 1" "T712 AC3 -v 明细含在办行数"

SNAP_NOPHASE="$LAB/check-snap-nophase"
mk_snap_repo "$SNAP_NOPHASE" $'## PM 接续快照\n\n> - 未决决策：无'
run_check "$SNAP_NOPHASE"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 缺当前阶段行：check rc=0"
t4_assert_eq "1" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 缺当前阶段行：恰 1 条提示"
t4_assert_contains "$RUN_CHECK_OUT" "「当前阶段」行缺失" "T712 AC3 缺当前阶段行：点名缺失字段"

SNAP_EMPTY="$LAB/check-snap-empty"
mk_snap_repo "$SNAP_EMPTY" $'## PM 接续快照\n\n> - 当前阶段：'
run_check "$SNAP_EMPTY"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 当前阶段为空：check rc=0"
t4_assert_eq "1" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 当前阶段为空：恰 1 条提示"
t4_assert_contains "$RUN_CHECK_OUT" "值为空或占位" "T712 AC3 当前阶段为空：点名空值"

SNAP_PLACEHOLDER="$LAB/check-snap-placeholder"
mk_snap_repo "$SNAP_PLACEHOLDER" $'## PM 接续快照\n\n> - 当前阶段：—'
run_check "$SNAP_PLACEHOLDER"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 当前阶段占位：check rc=0"
t4_assert_eq "1" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 当前阶段占位：恰 1 条提示"

SNAP_OK="$LAB/check-snap-ok"
mk_snap_repo "$SNAP_OK" $'## PM 接续快照\n\n> - 当前阶段：派发中（T990）\n> - 未决决策：无'
run_check "$SNAP_OK"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 快照齐全：check rc=0"
t4_assert_eq "0" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 快照齐全：零快照提示"

SNAP_IDLE="$LAB/check-snap-idle"
mkdir -p "$SNAP_IDLE/.nao-fleet"
cat > "$SNAP_IDLE/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
run_check "$SNAP_IDLE"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 Tasks 为空（空闲）：check rc=0"
t4_assert_eq "0" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 空闲且无快照：零快照提示"

run_check "$R"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 AC3 本仓 check rc=0"
t4_assert_eq "0" "$(snap_hints "$RUN_CHECK_OUT")" "T712 AC3 本仓快照齐全：零快照提示"

# 变异自证：删掉探针调用 ⇒ 同一夹具不再提示（原正控断言必红），还原后复绿
MUT_CHK="$LAB/mut-snap-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_CHK" >/dev/null || { t4_bad "T712 变异夹具 3：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -c '^  check_snapshot_phase || true$' "$MUT_CHK/fleet/lib/check.sh" || true)" "T712 变异锚点 3：探针调用恰 1 处"
sed -i '/^  check_snapshot_phase || true$/d' "$MUT_CHK/fleet/lib/check.sh"
t4_assert_eq "0" "$(grep -c 'check_snapshot_phase || true' "$MUT_CHK/fleet/lib/check.sh" || true)" "T712 变异锚点 3b：副本已删除探针调用"
run_check_script "$MUT_CHK/nao-fleet.sh" "$SNAP_MISS"
t4_assert_eq "0" "$RUN_CHECK_RC" "T712 变异自证：删探针 check 仍 rc=0"
t4_assert_eq "0" "$(snap_hints "$RUN_CHECK_OUT")" "T712 变异自证：删探针调用 ⇒ 缺失夹具不再提示（原正控必红）"
run_check "$SNAP_MISS"
t4_assert_eq "1" "$(snap_hints "$RUN_CHECK_OUT")" "T712 变异复位：恢复原脚本后缺失夹具复绿（提示回 1）"

# ============================================================ T713 AC2 stale 扫发布说明待核验
REPO_RN="$LAB/repo-stale-notes"
init_repo "$REPO_RN"
git -C "$REPO_RN" checkout -q -b feat/713-stale-notes
for t in T900-pending-tag T901-pending-notag T902-verified-tag T903-pending-tag-vfmt; do
  mkdir -p "$REPO_RN/.nao-fleet/tasks/$t"
done
cat > "$REPO_RN/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
cat > "$REPO_RN/.nao-fleet/task-archive.md" <<'EOF'
# 已完成任务/Epic/讨论索引（layout 1）

> 一行一条；正文留在原目录，不复制。

- T900 · 待核验有 tag · 已合并 · 2026-12-25 · tasks/T900-pending-tag/
- T901 · 待核验无 tag · 已合并 · 2026-12-25 · tasks/T901-pending-notag/
- T902 · 已核验有 tag · 已合并 · 2026-12-25 · tasks/T902-verified-tag/
- T903 · 待核验版本行格式 · 已合并 · 2026-12-25 · tasks/T903-pending-tag-vfmt/
EOF
printf '# v9.9.9\n\n- 状态：待核验\n' > "$REPO_RN/.nao-fleet/tasks/T900-pending-tag/release-notes-v9.9.9.md"
printf '# v9.8.8\n\n- 状态：待核验\n' > "$REPO_RN/.nao-fleet/tasks/T901-pending-notag/release-notes-v9.8.8.md"
printf '# v9.7.7\n\n- 状态：已核验\n' > "$REPO_RN/.nao-fleet/tasks/T902-verified-tag/release-notes-v9.7.7.md"
printf '# v9.6.6\n\n- 版本：v9.6.6 · 发布日：— · 状态：待核验\n' > "$REPO_RN/.nao-fleet/tasks/T903-pending-tag-vfmt/release-notes-v9.6.6.md"
git -C "$REPO_RN" add -A
git -C "$REPO_RN" commit -qm "chore: T713 stale 发布说明待核验夹具"
git -C "$REPO_RN" tag v9.9.9
git -C "$REPO_RN" tag v9.7.7
git -C "$REPO_RN" tag v9.6.6
SNAP_RN_BEFORE="$(git -C "$REPO_RN" status --porcelain)"
run_wb "$REPO_RN" __offline__ stale
t4_assert_eq "0" "$WB_RC" "T713 AC2 发布说明待核验 stale rc=0"
t4_assert_eq "" "$WB_ERR" "T713 AC2 发布说明待核验 stale stderr 空"
t4_assert_contains "$WB_OUT" "- T900 · 发布说明待核验（.nao-fleet/tasks/T900-pending-tag/release-notes-v9.9.9.md；tag v9.9.9 已存在）" "T713 AC2 待核验+tag 存在被点名（相对路径+版本）"
t4_assert_contains "$WB_OUT" "- T903 · 发布说明待核验（.nao-fleet/tasks/T903-pending-tag-vfmt/release-notes-v9.6.6.md；tag v9.6.6 已存在）" "T713 AC2 版本行内状态待核验也被点名"
t4_assert_not_contains "$WB_OUT" "T901 · 发布说明待核验" "T713 AC2 待核验+无 tag 不报（尚未发布）"
t4_assert_not_contains "$WB_OUT" "T902 · 发布说明待核验" "T713 AC2 已核验+tag 存在不报"
t4_assert_not_contains "$WB_OUT" "T901 ·" "T713 AC2 待核验无 tag 任务零发现项"
t4_assert_not_contains "$WB_OUT" "T902 ·" "T713 AC2 已核验任务零发现项"
t4_assert_contains "$WB_OUT" "== 本地巡检 ==" "T713 AC2 既有本地巡检节不变"
t4_assert_contains "$WB_OUT" "== 在线复核 ==" "T713 AC2 既有在线复核节不变"
t4_assert_not_contains "$WB_OUT" "== 发布说明" "T713 AC2 不新增输出节"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "T713 AC2 发布说明待核验不伪造 ✅/通过"
t4_assert_eq "$SNAP_RN_BEFORE" "$(git -C "$REPO_RN" status --porcelain)" "T713 AC2 stale 只读（git status 不变）"
STALE_RN_RUN1="$WB_OUT"
run_wb "$REPO_RN" __offline__ stale
t4_assert_eq "$STALE_RN_RUN1" "$WB_OUT" "T713 AC2 stale 连跑两次输出一致（确定性）"

# --all 复用同一本地函数：联动仓点名；他仓无 git 不崩
REPO_RN_NG="$LAB/repo-nogit-notes"
mkdir -p "$REPO_RN_NG/.nao-fleet/tasks/T910-nogit"
cat > "$REPO_RN_NG/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
cat > "$REPO_RN_NG/.nao-fleet/task-archive.md" <<'EOF'
# 已完成任务/Epic/讨论索引（layout 1）

> 一行一条；正文留在原目录，不复制。

- T910 · 无 git 仓待核验 · 已合并 · 2026-12-25 · tasks/T910-nogit/
EOF
printf '# v9.5.5\n\n- 状态：待核验\n' > "$REPO_RN_NG/.nao-fleet/tasks/T910-nogit/release-notes-v9.5.5.md"
REPO_RN_MAIN="$LAB/t713-main"
init_repo "$REPO_RN_MAIN"
mkdir -p "$REPO_RN_MAIN/.nao-fleet"
cat > "$REPO_RN_MAIN/.nao-fleet/collaborations.yaml" <<'EOF'
repos:
  - code: notes
    path: ../repo-stale-notes
  - code: nogit
    path: ../repo-nogit-notes
EOF
git -C "$REPO_RN_MAIN" add -A
git -C "$REPO_RN_MAIN" commit -qm "chore: T713 --all 发布说明夹具"
run_wb "$REPO_RN_MAIN" __offline__ stale --all
t4_assert_eq "0" "$WB_RC" "T713 AC2 stale --all 发布说明夹具 rc=0"
t4_assert_eq "" "$WB_ERR" "T713 AC2 stale --all 发布说明夹具 stderr 空"
t4_assert_contains "$(t709_group "$WB_OUT" notes)" "- T900 · 发布说明待核验（.nao-fleet/tasks/T900-pending-tag/release-notes-v9.9.9.md；tag v9.9.9 已存在）" "T713 AC2 --all 联动仓待核验+tag 被点名"
t4_assert_not_contains "$(t709_group "$WB_OUT" notes)" "T901 ·" "T713 AC2 --all 联动仓待核验无 tag 不报"
t4_assert_not_contains "$(t709_group "$WB_OUT" notes)" "T902 ·" "T713 AC2 --all 联动仓已核验不报"
t4_assert_contains "$(t709_group "$WB_OUT" nogit)" "- 无残留" "T713 AC2 --all 无 git 仓零输出不崩"
t4_assert_not_contains "$(t709_group "$WB_OUT" nogit)" "发布说明待核验" "T713 AC2 --all 无 git 仓跳过发布说明判定"
t4_assert_not_contains "$(t709_group "$WB_OUT" nogit)" "无法进入仓路径" "T713 AC2 --all 无 git 仓仍可进入"

# 本仓现状：v0.60.0 已核验 + tag 存在 / 未发布 tag 无待核验 notes ⇒ 零新噪音
run_wb "$R" __offline__ stale
t4_assert_eq "0" "$WB_RC" "T713 AC2 本仓 stale rc=0"
t4_assert_not_contains "$WB_OUT" "发布说明待核验" "T713 AC2 本仓现状零发布说明待核验噪音"

# 变异自证：去掉 tag 判定 ⇒ 未发布必误报；去掉状态判定 ⇒ 已核验必误报
MUT_RN_TAG="$LAB/mut-rn-tag-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_RN_TAG" >/dev/null || { t4_bad "T713 变异夹具 1：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'git -C "$repo_root" rev-parse -q --verify "refs/tags/$rn_ver"' "$MUT_RN_TAG/fleet/lib/workbench.sh" || true)" "T713 变异锚点 1：tag 判定恰 1 处"
sed -i 's#git -C "\$repo_root" rev-parse -q --verify "refs/tags/\$rn_ver" >/dev/null 2>&1 || continue#:#' "$MUT_RN_TAG/fleet/lib/workbench.sh"
MUT_RN_TAG_OUT="$( cd "$REPO_RN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_RN_TAG/nao-fleet.sh" workbench stale 2>/dev/null )"
t4_assert_contains "$MUT_RN_TAG_OUT" "T901 · 发布说明待核验" "T713 变异自证：去掉 tag 判定 ⇒ 未发布 T901 被误报（原 not-contains 断言必红）"
MUT_RN_ST="$LAB/mut-rn-status-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_RN_ST" >/dev/null || { t4_bad "T713 变异夹具 2：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'rn_hdr="$(head -n 20 "$rn_file" 2>/dev/null || true)"' "$MUT_RN_ST/fleet/lib/workbench.sh" || true)" "T713 变异锚点 2：状态读取恰 1 处"
sed -i 's#^\([[:space:]]*\)rn_hdr=.*#\1rn_hdr="状态：待核验"#' "$MUT_RN_ST/fleet/lib/workbench.sh"
MUT_RN_ST_OUT="$( cd "$REPO_RN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_RN_ST/nao-fleet.sh" workbench stale 2>/dev/null )"
t4_assert_contains "$MUT_RN_ST_OUT" "T902 · 发布说明待核验" "T713 变异自证：去掉状态判定 ⇒ 已核验 T902 被误报（原 not-contains 断言必红）"
run_wb "$REPO_RN" __offline__ stale
t4_assert_not_contains "$WB_OUT" "T902 · 发布说明待核验" "T713 变异复位：原脚本复绿"

# ============================================================ T715 AC1 验收证据绑定 commit
REPO_EV="$LAB/repo-evidence"
init_repo "$REPO_EV"
git -C "$REPO_EV" checkout -q -b feat/930-evidence
mkdir -p "$REPO_EV/.nao-fleet/tasks/T930-demo" "$REPO_EV/.nao-fleet/tasks/T931-unrecorded" \
  "$REPO_EV/.nao-fleet/tasks/T932-noverify" "$REPO_EV/.nao-fleet/tasks/T935-badsha" \
  "$REPO_EV/.nao-fleet/tasks/T936-sibling"
cat > "$REPO_EV/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
: > "$REPO_EV/.nao-fleet/task-archive.md"
for _t in T930-demo T931-unrecorded T932-noverify T935-badsha T936-sibling; do
  printf '# PRD · %s\n\n## 七、AC\n\n- **AC1**：夹具\n' "$_t" > "$REPO_EV/.nao-fleet/tasks/$_t/prd.md"
done
cat > "$REPO_EV/.nao-fleet/tasks/T930-demo/qa-verify.md" <<'EOF'
# QA 验收

- 结论：放行
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
cat > "$REPO_EV/.nao-fleet/tasks/T931-unrecorded/qa-verify.md" <<'EOF'
# QA 验收

- 结论：放行
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
cat > "$REPO_EV/.nao-fleet/tasks/T935-badsha/qa-verify.md" <<'EOF'
# QA 验收

- 结论：放行
- 提交：`deadbeefdeadbeef`
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
cat > "$REPO_EV/.nao-fleet/tasks/T936-sibling/qa-verify.md" <<'EOF'
# QA 验收

- 结论：放行
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
printf 'doc base\n' > "$REPO_EV/docs-base.md"
git -C "$REPO_EV" add -A
git -C "$REPO_EV" commit -qm "feat(930): 证据提交夹具"
SHA_EV1="$(git -C "$REPO_EV" rev-parse HEAD)"
# 兄弟分支提交（不是当前分支 HEAD 的祖先）
git -C "$REPO_EV" checkout -q -b side
printf 'side\n' > "$REPO_EV/side.txt"
git -C "$REPO_EV" add side.txt
git -C "$REPO_EV" commit -qm "chore: 兄弟分支提交"
SHA_SIDE="$(git -C "$REPO_EV" rev-parse HEAD)"
git -C "$REPO_EV" checkout -q feat/930-evidence
cat > "$REPO_EV/.nao-fleet/tasks/T930-demo/qa-verify.md" <<EOF
# QA 验收

- 结论：放行
- 被测：分支 \`feat/930-evidence\` · 提交 \`$SHA_EV1\` · PR #1
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
cat > "$REPO_EV/.nao-fleet/tasks/T936-sibling/qa-verify.md" <<EOF
# QA 验收

- 结论：放行
- 被测：提交 \`$SHA_SIDE\`
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
printf 'doc notes\n' > "$REPO_EV/docs-notes.md"
git -C "$REPO_EV" add -A
git -C "$REPO_EV" commit -qm "docs: 记录证据提交 + 文档变更"
SNAP_EV_BEFORE="$(git -C "$REPO_EV" status --porcelain)"
run_wb "$REPO_EV" __offline__ acceptance T930
t4_assert_eq "0" "$WB_RC" "T715 AC1 过期仅文档 acceptance rc=0"
t4_assert_eq "" "$WB_ERR" "T715 AC1 过期仅文档 stderr 空"
t4_assert_contains "$WB_OUT" "证据提交：⚠️ 证据过期（仅文档/台账变更 ×3 文件：" "T715 AC1 仅文档/台账变更标过期（含文件数）"
t4_assert_contains "$WB_OUT" "== QA 门禁 ==" "T715 AC1 QA 门禁节保留"
run_wb "$REPO_EV" __offline__ acceptance T930 --json
t4_assert_eq "0" "$WB_RC" "T715 AC1 过期仅文档 --json rc=0"
t4_assert_eq "1" "$(json_expr "$WB_OUT" 'j.schema')" "T715 AC1 --json schema:1 不变"
t4_assert_eq "stale_docs" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json stale_docs 状态"
t4_assert_eq "$SHA_EV1" "$(json_expr "$WB_OUT" 'j.qa_evidence.sha')" "T715 AC1 --json sha 为证据提交"
t4_assert_eq "$(git -C "$REPO_EV" rev-parse HEAD)" "$(json_expr "$WB_OUT" 'j.qa_evidence.head')" "T715 AC1 --json head 为当前 HEAD"
t4_assert_eq "3" "$(json_expr "$WB_OUT" 'j.qa_evidence.changed_files_total')" "T715 AC1 --json changed_files_total"
t4_assert_eq "3" "$(json_expr "$WB_OUT" 'j.qa_evidence.changed_files.length')" "T715 AC1 --json changed_files 数组"
t4_assert_contains "$(json_expr "$WB_OUT" 'j.qa_evidence.line')" "证据提交：⚠️ 证据过期（仅文档/台账变更" "T715 AC1 --json line 同文本"
# 追加代码变更（scripts/）⇒ 过期代码需复验
mkdir -p "$REPO_EV/scripts"
printf 'echo demo\n' > "$REPO_EV/scripts/demo.sh"
git -C "$REPO_EV" add -A
git -C "$REPO_EV" commit -qm "feat: 脚本变更"
SHA_EV3="$(git -C "$REPO_EV" rev-parse HEAD)"
SNAP_EV_CODE="$(git -C "$REPO_EV" status --porcelain)"
run_wb "$REPO_EV" __offline__ acceptance T930
t4_assert_eq "0" "$WB_RC" "T715 AC1 过期代码 acceptance rc=0"
t4_assert_contains "$WB_OUT" "证据提交：⚠️ 证据过期（代码等变更 ×4 文件，需 QA 复验：" "T715 AC1 代码等变更标需 QA 复验"
run_wb "$REPO_EV" __offline__ acceptance T930 --json
t4_assert_eq "stale_code" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json stale_code 状态"
t4_assert_eq "4" "$(json_expr "$WB_OUT" 'j.qa_evidence.changed_files_total')" "T715 AC1 --json stale_code 文件数"
t4_assert_contains "$(json_expr "$WB_OUT" 'j.qa_evidence.changed_files')" "scripts/demo.sh" "T715 AC1 --json changed_files 含代码路径"
t4_assert_eq "$SNAP_EV_CODE" "$(git -C "$REPO_EV" status --porcelain)" "T715 AC1 过期代码 acceptance 只读"
# 未记录 hash / 无 qa-verify / 无法解析 / 不可比
run_wb "$REPO_EV" __offline__ acceptance T931
t4_assert_eq "0" "$WB_RC" "T715 AC1 未记录 hash rc=0"
t4_assert_contains "$WB_OUT" "证据提交：未记录（人工核）" "T715 AC1 未记录 hash 标未记录（人工核）"
run_wb "$REPO_EV" __offline__ acceptance T931 --json
t4_assert_eq "unrecorded" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json unrecorded 状态"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'j.qa_evidence.sha')" "T715 AC1 --json unrecorded sha=null"
run_wb "$REPO_EV" __offline__ acceptance T932
t4_assert_eq "0" "$WB_RC" "T715 AC1 无 qa-verify rc=0"
t4_assert_contains "$WB_OUT" "证据提交：无记录（缺 qa-verify.md）" "T715 AC1 无 qa-verify 保持无记录口径"
t4_assert_contains "$WB_OUT" "未核（缺 qa-verify.md）" "T715 AC1 既有 QA 门禁未核口径不回归"
run_wb "$REPO_EV" __offline__ acceptance T932 --json
t4_assert_eq "no_record" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json no_record 状态"
run_wb "$REPO_EV" __offline__ acceptance T935
t4_assert_eq "0" "$WB_RC" "T715 AC1 hash 无法解析 rc=0"
t4_assert_contains "$WB_OUT" "证据提交：未核（非 git/无法解析）" "T715 AC1 hash 无法解析标未核"
run_wb "$REPO_EV" __offline__ acceptance T935 --json
t4_assert_eq "unknown" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json unknown 状态"
run_wb "$REPO_EV" __offline__ acceptance T936
t4_assert_eq "0" "$WB_RC" "T715 AC1 非祖先提交 rc=0"
t4_assert_contains "$WB_OUT" "证据提交：⚠️ 证据不可比（需人工）" "T715 AC1 非祖先提交标不可比"
run_wb "$REPO_EV" __offline__ acceptance T936 --json
t4_assert_eq "not_comparable" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json not_comparable 状态"
# 一致：记录提交 = 当前 HEAD（HEAD=<hex> 兼容写法）
mkdir -p "$REPO_EV/.nao-fleet/tasks/T934-ok"
printf '# PRD · T934\n\n## 七、AC\n\n- **AC1**：一致夹具\n' > "$REPO_EV/.nao-fleet/tasks/T934-ok/prd.md"
cat > "$REPO_EV/.nao-fleet/tasks/T934-ok/qa-verify.md" <<EOF
# QA 验收

- 结论：放行
- 门禁：exit=0 · PASS=7 · SKIP=0 · DEGRADE=0 · NOTE=0
- HEAD=$SHA_EV3
EOF
SNAP_EV_OK="$(git -C "$REPO_EV" status --porcelain)"
run_wb "$REPO_EV" __offline__ acceptance T934
t4_assert_eq "0" "$WB_RC" "T715 AC1 一致 acceptance rc=0"
t4_assert_eq "" "$WB_ERR" "T715 AC1 一致 stderr 空"
t4_assert_contains "$WB_OUT" "证据提交：✅ 一致" "T715 AC1 记录提交=HEAD 标一致（HEAD= 兼容）"
run_wb "$REPO_EV" __offline__ acceptance T934 --json
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json ok 状态"
t4_assert_eq "$SHA_EV3" "$(json_expr "$WB_OUT" 'j.qa_evidence.sha')" "T715 AC1 --json ok sha"
t4_assert_eq "$SHA_EV3" "$(json_expr "$WB_OUT" 'j.qa_evidence.head')" "T715 AC1 --json ok head"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.qa_evidence.changed_files_total')" "T715 AC1 --json ok changed_files_total=0"
t4_assert_eq "$SNAP_EV_OK" "$(git -C "$REPO_EV" status --porcelain)" "T715 AC1 一致 acceptance 只读"
# 非 git 仓：记录 hash 但无法解析 ⇒ 未核（非 git/无法解析）
REPO_EV_NG="$LAB/repo-evidence-nogit"
mkdir -p "$REPO_EV_NG/.nao-fleet/tasks/T938-nogit"
cat > "$REPO_EV_NG/.nao-fleet/tasks/T938-nogit/prd.md" <<'EOF'
# PRD · 非 git 夹具

## 七、AC

- **AC1**：非 git 仓标未核
EOF
cat > "$REPO_EV_NG/.nao-fleet/tasks/T938-nogit/qa-verify.md" <<'EOF'
# QA 验收

- 被测：提交 `abc1234`
- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
run_wb "$REPO_EV_NG" __offline__ acceptance T938
t4_assert_eq "0" "$WB_RC" "T715 AC1 非 git 仓 rc=0"
t4_assert_contains "$WB_OUT" "证据提交：未核（非 git/无法解析）" "T715 AC1 非 git 仓标未核不崩"
run_wb "$REPO_EV_NG" __offline__ acceptance T938 --json
t4_assert_eq "unknown" "$(json_expr "$WB_OUT" 'j.qa_evidence.status')" "T715 AC1 --json 非 git unknown 状态"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'j.qa_evidence.head')" "T715 AC1 --json 非 git head=null"
# 变异 1：去过期判定 ⇒ 旧提交误标一致（原过期断言必红）
MUT_EV_OK="$LAB/mut-ev-ok-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_EV_OK" >/dev/null || { t4_bad "T715 变异夹具 1：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'elif [[ "$sha" == "$head" ]]; then' "$MUT_EV_OK/fleet/lib/workbench.sh" || true)" "T715 变异锚点 1：HEAD 相等判定恰 1 处"
sed -i 's/^  elif \[\[ "\$sha" == "\$head" \]\]; then$/  elif [[ -n "$sha" ]]; then/' "$MUT_EV_OK/fleet/lib/workbench.sh"
MUT_EV_OK_OUT="$( cd "$REPO_EV" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_EV_OK/nao-fleet.sh" workbench acceptance T930 2>/dev/null )"
t4_assert_contains "$MUT_EV_OK_OUT" "证据提交：✅ 一致" "T715 变异自证：去掉过期判定 ⇒ 旧提交误标一致（原过期断言必红）"
# 变异 2：代码变更归为仅文档 ⇒ 必红
MUT_EV_DOC="$LAB/mut-ev-doc-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_EV_DOC" >/dev/null || { t4_bad "T715 变异夹具 2：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '        *) any_code=1 ;;' "$MUT_EV_DOC/fleet/lib/workbench.sh" || true)" "T715 变异锚点 2：代码分类恰 1 处"
sed -i 's/^        \*) any_code=1 ;;$/        *) any_doc=1 ;;/' "$MUT_EV_DOC/fleet/lib/workbench.sh"
MUT_EV_DOC_OUT="$( cd "$REPO_EV" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_EV_DOC/nao-fleet.sh" workbench acceptance T930 2>/dev/null )"
t4_assert_contains "$MUT_EV_DOC_OUT" "仅文档/台账变更" "T715 变异自证：代码变更归为仅文档 ⇒ 误标仅文档（原需复验断言必红）"
t4_assert_not_contains "$MUT_EV_DOC_OUT" "需 QA 复验" "T715 变异自证：误标后不再出现需 QA 复验"
run_wb "$REPO_EV" __offline__ acceptance T930
t4_assert_contains "$WB_OUT" "需 QA 复验" "T715 变异复位：原脚本复绿"

# ============================================================ T715 AC2 draft release-notes
REPO_RN2="$LAB/repo-draft-notes"
init_repo "$REPO_RN2"
git -C "$REPO_RN2" checkout -q -b feat/940-notes
mkdir -p "$REPO_RN2/.nao-fleet/tasks/T940-release"
cat > "$REPO_RN2/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
printf '# PRD · T940\n\n## 七、AC\n\n- **AC1**：草稿\n' > "$REPO_RN2/.nao-fleet/tasks/T940-release/prd.md"
git -C "$REPO_RN2" add -A
git -C "$REPO_RN2" commit -qm "chore: 夹具任务"
printf 'old\n' > "$REPO_RN2/old.txt"
git -C "$REPO_RN2" add old.txt
git -C "$REPO_RN2" commit -qm "chore: 旧提交不应出现在本次更新"
git -C "$REPO_RN2" tag v9.0.0
printf 'a\n' > "$REPO_RN2/a.txt"
git -C "$REPO_RN2" add a.txt
git -C "$REPO_RN2" commit -qm "feat(720): 添加用户可见功能 T720"
printf 'b\n' > "$REPO_RN2/b.txt"
git -C "$REPO_RN2" add b.txt
git -C "$REPO_RN2" commit -qm "docs(721): 更新使用说明 T721"
git -C "$REPO_RN2" commit -q --allow-empty -m "feat(720): 添加用户可见功能 T720"
printf 'c\n' > "$REPO_RN2/c.txt"
git -C "$REPO_RN2" add c.txt
git -C "$REPO_RN2" commit -qm "chore: 杂项整理"
git -C "$REPO_RN2" tag v9.1.0
SNAP_RN2="$(git -C "$REPO_RN2" status --porcelain)"
TODAY="$(date +%Y-%m-%d)"
run_wb "$REPO_RN2" __offline__ draft release-notes T940 9.1.0
t4_assert_eq "0" "$WB_RC" "T715 AC2 draft release-notes rc=0"
t4_assert_eq "" "$WB_ERR" "T715 AC2 draft release-notes stderr 空"
t4_assert_contains "$WB_OUT" "# v9.1.0" "T715 AC2 草稿标题 # v9.1.0"
t4_assert_contains "$WB_OUT" "版本：v9.1.0 · 发布日：$TODAY · 状态：待核验" "T715 AC2 头部版本/发布日/待核验"
t4_assert_contains "$WB_OUT" "v9.0.0..HEAD" "T715 AC2 范围排除当前版本 tag（上一 tag..HEAD）"
t4_assert_contains "$WB_OUT" "## 本次更新" "T715 AC2 本次更新节"
t4_assert_contains "$WB_OUT" "草稿：源自 git log v9.0.0..HEAD，请 PM 改写为用户语言并核对。" "T715 AC2 本次更新草稿提示"
t4_assert_contains "$WB_OUT" "## ⚠️ 请留意" "T715 AC2 请留意占位节"
t4_assert_contains "$WB_OUT" "## 升级说明" "T715 AC2 升级说明节"
t4_assert_contains "$WB_OUT" 'pi install --local npm:nao-fleet@9.1.0' "T715 AC2 升级说明含 install 命令"
t4_assert_contains "$WB_OUT" 'pi update --extensions' "T715 AC2 升级说明含 update 命令"
t4_assert_contains "$WB_OUT" "## 技术细节（可略过）" "T715 AC2 技术细节节"
t4_assert_contains "$WB_OUT" "T720" "T715 AC2 含任务号 T720"
t4_assert_contains "$WB_OUT" "T721" "T715 AC2 含任务号 T721"
t4_assert_contains "$WB_OUT" "添加用户可见功能" "T715 AC2 本次更新含提交主题"
t4_assert_not_contains "$WB_OUT" "已核验" "T715 AC2 生成内容不出现已核验"
t4_assert_not_contains "$WB_OUT" "旧提交不应出现在本次更新" "T715 AC2 范围过滤排除上一 tag 之前提交"
RN2_UPD="$(printf '%s\n' "$WB_OUT" | sed -n '/^## 本次更新$/,/^## /p')"
t4_assert_eq "1" "$(printf '%s\n' "$RN2_UPD" | grep -cF "添加用户可见功能" || true)" "T715 AC2 本次更新提交主题去重"
t4_assert_eq "$SNAP_RN2" "$(git -C "$REPO_RN2" status --porcelain)" "T715 AC2 draft release-notes 只读（git status 不变）"
RN2_RUN1="$WB_OUT"
run_wb "$REPO_RN2" __offline__ draft release-notes T940 9.1.0
t4_assert_eq "$RN2_RUN1" "$WB_OUT" "T715 AC2 draft release-notes 连跑两次一致"
# 用法错误：缺参/版本非法/多余参数/任务号非法 ⇒ rc=2 且 stdout 空
run_wb "$REPO_RN2" __offline__ draft release-notes
t4_assert_eq "2" "$WB_RC" "T715 AC2 release-notes 缺任务号 rc=2"
t4_assert_contains "$WB_ERR" "需要任务号" "T715 AC2 缺任务号 stderr 点名"
run_wb "$REPO_RN2" __offline__ draft release-notes T940
t4_assert_eq "2" "$WB_RC" "T715 AC2 release-notes 缺版本号 rc=2"
t4_assert_contains "$WB_ERR" "需要版本号" "T715 AC2 缺版本号 stderr 点名"
for _badver in 9.1 v9.1.0 abc; do
  run_wb "$REPO_RN2" __offline__ draft release-notes T940 "$_badver"
  t4_assert_eq "2" "$WB_RC" "T715 AC2 release-notes 版本非法($_badver) rc=2"
  t4_assert_contains "$WB_ERR" "版本号非法" "T715 AC2 版本非法($_badver) stderr 点名"
  t4_assert_eq "" "$WB_OUT" "T715 AC2 版本非法($_badver) stdout 空"
done
run_wb "$REPO_RN2" __offline__ draft release-notes 'bad!' 9.1.0
t4_assert_eq "2" "$WB_RC" "T715 AC2 release-notes 任务号非法 rc=2"
t4_assert_contains "$WB_ERR" "任务号非法" "T715 AC2 任务号非法 stderr 点名"
run_wb "$REPO_RN2" __offline__ draft release-notes T940 9.1.0 extra
t4_assert_eq "2" "$WB_RC" "T715 AC2 release-notes 多余参数 rc=2"
t4_assert_contains "$WB_ERR" "参数过多" "T715 AC2 多余参数 stderr 点名"
# 无上一 tag 降级不崩
REPO_NOTAG="$LAB/repo-draft-notag"
init_repo "$REPO_NOTAG"
mkdir -p "$REPO_NOTAG/.nao-fleet/tasks/T950-demo"
printf '# PRD · T950\n' > "$REPO_NOTAG/.nao-fleet/tasks/T950-demo/prd.md"
git -C "$REPO_NOTAG" add -A
git -C "$REPO_NOTAG" commit -qm "feat(950): 无 tag 夹具"
SNAP_NOTAG="$(git -C "$REPO_NOTAG" status --porcelain)"
run_wb "$REPO_NOTAG" __offline__ draft release-notes T950 0.1.0
t4_assert_eq "0" "$WB_RC" "T715 AC2 无上一 tag rc=0（降级不崩）"
t4_assert_contains "$WB_OUT" "# v0.1.0" "T715 AC2 无 tag 仍输出标题"
t4_assert_contains "$WB_OUT" "未找到上一 tag" "T715 AC2 无 tag 输出降级说明"
t4_assert_contains "$WB_OUT" "状态：待核验" "T715 AC2 无 tag 状态待核验"
t4_assert_not_contains "$WB_OUT" "已核验" "T715 AC2 无 tag 不出现已核验"
t4_assert_eq "$SNAP_NOTAG" "$(git -C "$REPO_NOTAG" status --porcelain)" "T715 AC2 无 tag 只读"
# 非 git 仓降级不崩
REPO_RN2_NG="$LAB/repo-draft-notgit"
mkdir -p "$REPO_RN2_NG/.nao-fleet/tasks/T951-demo"
printf '# PRD · T951\n' > "$REPO_RN2_NG/.nao-fleet/tasks/T951-demo/prd.md"
run_wb "$REPO_RN2_NG" __offline__ draft release-notes T951 0.2.0
t4_assert_eq "0" "$WB_RC" "T715 AC2 非 git 仓 release-notes rc=0（降级不崩）"
t4_assert_contains "$WB_OUT" "未找到 git 仓" "T715 AC2 非 git 仓输出降级说明"
t4_assert_not_contains "$WB_OUT" "已核验" "T715 AC2 非 git 仓不出现已核验"
# 变异 3：draft 写文件 ⇒ 只读断言必红
MUT_RN_WRITE="$LAB/mut-rn-write-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_RN_WRITE" >/dev/null || { t4_bad "T715 变异夹具 3：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '  local task="$1" ver="$2"' "$MUT_RN_WRITE/fleet/lib/workbench.sh" || true)" "T715 变异锚点 3：release-notes 函数入口恰 1 处"
sed -i 's/^  local task="\$1" ver="\$2"/  : > .nao-fleet-draft-leak\n  local task="$1" ver="$2"/' "$MUT_RN_WRITE/fleet/lib/workbench.sh"
( cd "$REPO_RN2" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
    NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_RN_WRITE/nao-fleet.sh" workbench draft release-notes T940 9.1.0 >/dev/null 2>&1 ) || true
t4_assert_file "$REPO_RN2/.nao-fleet-draft-leak" "T715 变异自证：draft 写文件 ⇒ 只读断言必红（泄漏文件产生）"
t4_assert_ne "$SNAP_RN2" "$(git -C "$REPO_RN2" status --porcelain)" "T715 变异自证：写文件后 git status 变化被只读断言捕获"
rm -f "$REPO_RN2/.nao-fleet-draft-leak"
run_wb "$REPO_RN2" __offline__ draft release-notes T940 9.1.0
t4_assert_eq "$SNAP_RN2" "$(git -C "$REPO_RN2" status --porcelain)" "T715 变异复位：原脚本只读（git status 复绿）"
# 变异 4：去掉范围过滤 ⇒ 上一 tag 之前提交混入
MUT_RN_RANGE="$LAB/mut-rn-range-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_RN_RANGE" >/dev/null || { t4_bad "T715 变异夹具 4：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'git log --pretty=format:'"'"'%h%x1f%s'"'"' "$range"' "$MUT_RN_RANGE/fleet/lib/workbench.sh" || true)" "T715 变异锚点 4：提交范围过滤恰 1 处"
sed -i 's#"\$range" 2>/dev/null || true)#HEAD 2>/dev/null || true)#' "$MUT_RN_RANGE/fleet/lib/workbench.sh"
MUT_RN_RANGE_OUT="$( cd "$REPO_RN2" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_RN_RANGE/nao-fleet.sh" workbench draft release-notes T940 9.1.0 2>/dev/null )"
t4_assert_contains "$MUT_RN_RANGE_OUT" "旧提交不应出现在本次更新" "T715 变异自证：去掉范围过滤 ⇒ 旧提交混入（原范围断言必红）"
run_wb "$REPO_RN2" __offline__ draft release-notes T940 9.1.0
t4_assert_not_contains "$WB_OUT" "旧提交不应出现在本次更新" "T715 变异复位：原脚本范围过滤复绿"
# 帮助/文档同步（AC3）
T715_WB_HELP="$( cd "$R" && env "${T4_NAO_UNSET_ARGS[@]}" bash "$FLEET" workbench -h 2>&1 )"
t4_assert_contains "$T715_WB_HELP" "workbench draft release-notes <任务号> <X.Y.Z>" "T715 AC3 workbench -h 含 release-notes 用法"
t4_assert_contains "$T715_WB_HELP" "draft release-notes T715 0.62.0" "T715 AC3 workbench -h 含 release-notes 示例"
t4_assert_contains "$T715_WB_HELP" "证据提交" "T715 AC3 workbench -h 含证据提交说明"
t4_assert_contains "$T715_WB_HELP" "qa_evidence" "T715 AC3 workbench -h 含 --json qa_evidence 说明"
REF_WB="$R/apps/document/content/reference/workbench.md"
REF_TXT="$(cat "$REF_WB")"
for _tok in "✅ 一致" "仅文档/台账变更" "需 QA 复验" "⚠️ 证据不可比（需人工）" "未记录（人工核）" "未核（非 git/无法解析）" "无记录（缺 qa-verify.md）" "qa_evidence" "changed_files_total" "draft release-notes <任务号> <X.Y.Z>" "pi install --local npm:nao-fleet@" "未找到上一 tag"; do
  t4_assert_contains "$REF_TXT" "$_tok" "T715 AC3 参考页含：$_tok"
done
t4_assert_contains "$(cat "$R/README.md")" "workbench draft release-notes" "T715 AC3 README 含 release-notes 用法"
t4_assert_contains "$(cat "$R/README.md")" "qa_evidence" "T715 AC3 README 含 qa_evidence 字段说明"

# ============================================================ T716 F stale 扫待验收缺 qa-verify.md
REPO_QA="$LAB/repo-t716-stale"
init_repo "$REPO_QA"
git -C "$REPO_QA" checkout -q -b feat/716-stale
mkdir -p "$REPO_QA/.nao-fleet/tasks/T970-noqa" \
  "$REPO_QA/.nao-fleet/tasks/T971-withqa" \
  "$REPO_QA/.nao-fleet/tasks/T972-ongoing"
cat > "$REPO_QA/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T970 · 待验收缺 QA 报告 · 待验收 · rd-infra · feat/716-stale · tasks/T970-noqa/
- T971 · 待验收有 QA 报告 · 待验收 · rd-infra · feat/716-stale · tasks/T971-withqa/
- T972 · 进行中缺 QA 报告 · 进行中 · rd-infra · feat/716-stale · tasks/T972-ongoing/
- T973 · 待验收目录缺失 · 待验收 · rd-infra · feat/716-stale · tasks/T973-gone/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_QA/.nao-fleet/task-archive.md"
for t in T970-noqa T972-ongoing; do
  printf '# kickoff\n' > "$REPO_QA/.nao-fleet/tasks/$t/kickoff.md"
  printf '# PRD\n\n## 七、AC\n\n- **AC1**：T716 夹具\n' > "$REPO_QA/.nao-fleet/tasks/$t/prd.md"
done
printf '# kickoff\n' > "$REPO_QA/.nao-fleet/tasks/T971-withqa/kickoff.md"
printf '# PRD\n\n## 七、AC\n\n- **AC1**：T716 夹具\n' > "$REPO_QA/.nao-fleet/tasks/T971-withqa/prd.md"
printf '# QA\n\n- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0\n' > "$REPO_QA/.nao-fleet/tasks/T971-withqa/qa-verify.md"
git -C "$REPO_QA" add -A
git -C "$REPO_QA" commit -qm "chore: T716 stale 待验收夹具"
git -C "$REPO_QA" update-ref refs/remotes/origin/feat/716-stale HEAD
git -C "$REPO_QA" update-ref refs/remotes/origin/main refs/heads/main
SNAP_QA_BEFORE="$(git -C "$REPO_QA" status --porcelain)"
run_wb "$REPO_QA" __offline__ stale
t4_assert_eq "0" "$WB_RC" "T716 F stale 待验收夹具 rc=0"
t4_assert_eq "" "$WB_ERR" "T716 F stale 待验收夹具 stderr 空"
t4_assert_contains "$WB_OUT" "- T970 · 待验收缺 qa-verify.md（.nao-fleet/tasks/T970-noqa/qa-verify.md）" "T716 F 待验收缺 qa-verify 被点名（任务号+相对路径）"
t4_assert_not_contains "$WB_OUT" "T971 · 待验收缺 qa-verify.md" "T716 F 有 qa-verify.md 不报本条"
t4_assert_not_contains "$WB_OUT" "T972 · 待验收缺 qa-verify.md" "T716 F 状态非待验收不报本条"
t4_assert_not_contains "$WB_OUT" "T973 · 待验收缺 qa-verify.md" "T716 F 任务目录缺失不报本条"
t4_assert_contains "$WB_OUT" "- T973 · 任务目录缺失" "T716 F 目录缺失仍由既有规则点名"
t4_assert_contains "$WB_OUT" "== 本地巡检 ==" "T716 F 既有本地巡检节不变"
t4_assert_contains "$WB_OUT" "== 在线复核 ==" "T716 F 既有在线复核节不变"
t4_assert_eq "2" "$(printf '%s\n' "$WB_OUT" | grep -c '^== ' || true)" "T716 F 不新增输出节（仍 2 节）"
t4_assert_eq "$SNAP_QA_BEFORE" "$(git -C "$REPO_QA" status --porcelain)" "T716 F stale 只读（git status 不变）"
STALE_QA_RUN1="$WB_OUT"
run_wb "$REPO_QA" __offline__ stale
t4_assert_eq "$STALE_QA_RUN1" "$WB_OUT" "T716 F stale 连跑两次输出一致（确定性）"

# --all 复用同一本地函数：联动仓同样点名待验收缺 qa-verify
REPO_QA_MAIN="$LAB/t716-main"
init_repo "$REPO_QA_MAIN"
mkdir -p "$REPO_QA_MAIN/.nao-fleet"
cat > "$REPO_QA_MAIN/.nao-fleet/collaborations.yaml" <<'EOF'
repos:
  - code: qa
    path: ../repo-t716-stale
EOF
git -C "$REPO_QA_MAIN" add -A
git -C "$REPO_QA_MAIN" commit -qm "chore: T716 联动仓清单夹具"
run_wb "$REPO_QA_MAIN" __offline__ stale --all
t4_assert_eq "0" "$WB_RC" "T716 F stale --all rc=0"
t4_assert_contains "$WB_OUT" "仓 qa（" "T716 F --all 输出联动仓分组"
t4_assert_contains "$WB_OUT" "- T970 · 待验收缺 qa-verify.md（.nao-fleet/tasks/T970-noqa/qa-verify.md）" "T716 F --all 复用本地函数点名待验收缺 qa-verify"

# 变异自证：去掉状态过滤 ⇒ 非待验收任务误报，原 not_contains 断言必红
MUT_QA="$LAB/mut-t716-qa-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_QA" >/dev/null || { t4_bad "T716 F 变异夹具：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '[[ "$st" == "待验收" && ! -f "$d/qa-verify.md" ]]' "$MUT_QA/fleet/lib/workbench.sh" || true)" "T716 F 变异锚点：待验收状态过滤恰 1 处"
sed -i 's/\[\[ "\$st" == "待验收" && ! -f "\$d\/qa-verify.md" \]\]/[[ ! -f "$d\/qa-verify.md" ]]/' "$MUT_QA/fleet/lib/workbench.sh"
MUT_QA_OUT="$( cd "$REPO_QA" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_QA/nao-fleet.sh" workbench stale 2>/dev/null )"
t4_assert_contains "$MUT_QA_OUT" "T970 · 待验收缺 qa-verify.md" "T716 F 变异后仍报待验收缺报告任务（非空转）"
t4_assert_contains "$MUT_QA_OUT" "T972 · 待验收缺 qa-verify.md" "T716 F 变异自证：去状态过滤 ⇒ 非待验收误报（原 not_contains 断言必红）"
run_wb "$REPO_QA" __offline__ stale
t4_assert_not_contains "$WB_OUT" "T972 · 待验收缺 qa-verify.md" "T716 F 变异复位：原脚本不误报非待验收任务"

# ============================================================ 帮助 / 用法错误
run_wb "$REPO_CLEAN" __offline__
t4_assert_eq "2" "$WB_RC" "用法：workbench 缺子模式 ⇒ rc=2"
t4_assert_ne "" "$WB_ERR" "用法：workbench 缺子模式有 stderr 提示"
run_wb "$REPO_CLEAN" __offline__ acceptance
t4_assert_eq "2" "$WB_RC" "用法：acceptance 缺任务号 ⇒ rc=2"
t4_assert_contains "$WB_ERR" "需要任务号" "用法：acceptance 缺任务号提示原因"
run_wb "$REPO_CLEAN" __offline__ bogus
t4_assert_eq "2" "$WB_RC" "用法：未知子模式 ⇒ rc=2"
t4_assert_contains "$WB_ERR" "未知 workbench 子模式" "用法：未知子模式 stderr 点名"

TOP_HELP="$( cd "$R" && env "${T4_NAO_UNSET_ARGS[@]}" bash "$FLEET" -h 2>&1 )"
t4_assert_contains "$TOP_HELP" "workbench" "帮助：顶层 --help 可见 workbench"
WB_HELP="$( cd "$R" && env "${T4_NAO_UNSET_ARGS[@]}" bash "$FLEET" workbench -h 2>&1 )"
t4_assert_contains "$WB_HELP" "nao-fleet.sh workbench acceptance <任务号>" "帮助：workbench -h 可见 acceptance 用法"
t4_assert_contains "$WB_HELP" "nao-fleet.sh workbench stale" "帮助：workbench -h 可见 stale 用法"
t4_assert_contains "$WB_HELP" "--json" "T709 AC5 帮助：workbench -h 含 --json"
t4_assert_contains "$WB_HELP" "--all" "T709 AC5 帮助：workbench -h 含 --all"
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" "workbench acceptance T650 --json" "T709 AC5 05-task-runtime 同步 --json"
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" "workbench stale --all" "T709 AC5 05-task-runtime 同步 --all"
t4_assert_contains "$(cat "$R/README.md")" "workbench stale --all" "T709 AC5 README 同步 --all"

# ============================================================ T718 G draft acceptance-comment（完整/降级/只读/变异）
REPO_AC="$LAB/repo-draft-ac"
init_repo "$REPO_AC"
git -C "$REPO_AC" checkout -q -b feat/560-t960
mkdir -p "$REPO_AC/.nao-fleet/tasks/T960-demo" "$REPO_AC/.nao-fleet/tasks/T961-noqa" "$REPO_AC/.nao-fleet/tasks/T962-noprd"
cat > "$REPO_AC/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
printf -- '- T960 · 验收夹具 · 已合并 · 2026-12-25 · tasks/T960-demo/\n' > "$REPO_AC/.nao-fleet/task-archive.md"
cat > "$REPO_AC/.nao-fleet/tasks/T960-demo/prd.md" <<'EOF'
# PRD · T960

## 七、AC

- **AC1**：有 prd、qa-verify、kickoff 时输出完整验收评论草稿（结论二选一、逐 AC、门禁、证据、归档、Closes、固定末句）。
- **AC2**：无 qa-verify 时如实降级（未核（无 QA 报告）），不崩。
- **AC3**：运行前后 git status 不变。
EOF
cat > "$REPO_AC/.nao-fleet/tasks/T960-demo/kickoff.md" <<'EOF'
# 开工卡 · T960

| 任务号 | T960（Issue [#560](https://github.com/example/repo/issues/560)） |
EOF
cat > "$REPO_AC/.nao-fleet/tasks/T961-noqa/prd.md" <<'EOF'
# PRD · T961

## 七、AC

- **AC1**：无 QA 报告仍出 AC 行。
EOF
cat > "$REPO_AC/.nao-fleet/tasks/T961-noqa/kickoff.md" <<'EOF'
# 开工卡 · T961

- Issue [#561]
EOF
cat > "$REPO_AC/.nao-fleet/tasks/T962-noprd/kickoff.md" <<'EOF'
# 开工卡 · T962

- Issue [#562]
EOF
git -C "$REPO_AC" add -A
git -C "$REPO_AC" commit -qm "feat(560): 验收评论草稿夹具"
SHA_AC="$(git -C "$REPO_AC" rev-parse HEAD)"
cat > "$REPO_AC/.nao-fleet/tasks/T960-demo/qa-verify.md" <<EOF
# QA 验收

- 结论：放行
- 门禁：exit=0 · PASS=12 · SKIP=0 · DEGRADE=0 · NOTE=1
- HEAD=$SHA_AC
EOF
SNAP_AC="$(git -C "$REPO_AC" status --porcelain)"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T960
t4_assert_eq "0" "$WB_RC" "T718 AC2 draft acceptance-comment rc=0"
t4_assert_eq "" "$WB_ERR" "T718 AC2 draft acceptance-comment stderr 空"
t4_assert_contains "$WB_OUT" "**T960 PM 验收：通过 / 不放行（请二选一，删另一项）**" "T718 AC2 结论行二选一"
t4_assert_contains "$WB_OUT" "仅列事实，是否满足由 PM 人工判定" "T718 AC2 说明仅列事实"
t4_assert_contains "$WB_OUT" "- 门禁：exit=0 · PASS=12 · SKIP=0 · DEGRADE=0 · NOTE=1" "T718 AC2 门禁数字与 qa-verify 同源"
t4_assert_contains "$WB_OUT" "- 证据提交：✅ 一致（提交 ${SHA_AC:0:7} / HEAD ${SHA_AC:0:7}）" "T718 AC2 证据行复用 qa_evidence 状态与 sha/head"
t4_assert_contains "$WB_OUT" "- 归档：task-idx：已删除 T960 行 · task-archive：有归档行" "T718 AC2 归档摘要"
t4_assert_contains "$WB_OUT" "- 归档行：随本分支提交（${SHA_AC:0:7}）" "T718 AC2 归档行提示含 sha"
t4_assert_contains "$WB_OUT" "- Closes #560" "T718 AC2 Closes 取自 kickoff Issue"
t4_assert_contains "$WB_OUT" "- **AC1**：待填（事实：有 prd、qa-verify、kickoff 时输出完整验收评论草稿" "T718 AC2 逐 AC 行 AC1"
t4_assert_contains "$WB_OUT" "- **AC2**：待填（事实：无 qa-verify 时如实降级" "T718 AC2 逐 AC 行 AC2"
t4_assert_contains "$WB_OUT" "- **AC3**：待填（事实：运行前后 git status 不变）" "T718 AC2 逐 AC 行截首句"
t4_assert_eq "验收通过 = 授权合并；由 RD 执行 squash 合并（正文含 \`Closes #560\`）。" "$(printf '%s\n' "$WB_OUT" | tail -1)" "T718 AC2 固定末句为最后一行"
t4_assert_eq "$SNAP_AC" "$(git -C "$REPO_AC" status --porcelain)" "T718 AC2 draft acceptance-comment 只读（git status 不变）"
AC_RUN1="$WB_OUT"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T960
t4_assert_eq "$AC_RUN1" "$WB_OUT" "T718 AC2 draft acceptance-comment 连跑两次一致（确定性）"
# 无 qa-verify / 无 prd / 未知任务 ⇒ 如实降级不崩
run_wb "$REPO_AC" __offline__ draft acceptance-comment T961
t4_assert_eq "0" "$WB_RC" "T718 AC2 无 qa-verify rc=0"
t4_assert_contains "$WB_OUT" "- 门禁：未核（无 QA 报告）" "T718 AC2 无 qa-verify 门禁标未核（无 QA 报告）"
t4_assert_contains "$WB_OUT" "- 证据提交：无记录（缺 qa-verify.md）" "T718 AC2 无 qa-verify 证据行沿用 qa_evidence 口径"
t4_assert_contains "$WB_OUT" "- **AC1**：待填（事实：无 QA 报告仍出 AC 行）" "T718 AC2 无 qa-verify 仍出 AC 行"
t4_assert_contains "$WB_OUT" "- Closes #561" "T718 AC2 无 qa-verify Issue 仍解析"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T962
t4_assert_eq "0" "$WB_RC" "T718 AC2 无 prd rc=0"
t4_assert_contains "$WB_OUT" "- 未核（无 prd.md / 无 §七 AC）" "T718 AC2 无 prd 逐 AC 提示"
t4_assert_contains "$WB_OUT" "- 门禁：未核（无 QA 报告）" "T718 AC2 无 prd 无 QA 报告不崩"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T9999
t4_assert_eq "0" "$WB_RC" "T718 AC2 未知任务 rc=0（与既有 draft 一致）"
t4_assert_contains "$WB_OUT" "- 未核（无 prd.md / 无 §七 AC）" "T718 AC2 未知任务无 prd 提示"
t4_assert_contains "$WB_OUT" "- Closes #<编号>" "T718 AC2 无 Issue 时占位"
t4_assert_contains "$WB_OUT" '验收通过 = 授权合并；由 RD 执行 squash 合并（正文含 `Closes #<编号>`）。' "T718 AC2 无编号末句占位"
t4_assert_eq "$SNAP_AC" "$(git -C "$REPO_AC" status --porcelain)" "T718 AC2 降级路径仍只读"
# 用法错 / 未知子命令提示同步
run_wb "$REPO_AC" __offline__ draft acceptance-comment
t4_assert_eq "2" "$WB_RC" "T718 AC2 acceptance-comment 缺任务号 rc=2"
t4_assert_eq "" "$WB_OUT" "T718 AC2 缺任务号 stdout 空"
t4_assert_contains "$WB_ERR" "需要任务号" "T718 AC2 缺任务号 stderr 点名"
run_wb "$REPO_AC" __offline__ draft acceptance-comment 'bad!'
t4_assert_eq "2" "$WB_RC" "T718 AC2 acceptance-comment 任务号非法 rc=2"
t4_assert_contains "$WB_ERR" "任务号非法" "T718 AC2 任务号非法 stderr 点名"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T960 extra
t4_assert_eq "2" "$WB_RC" "T718 AC2 acceptance-comment 多余参数 rc=2"
t4_assert_contains "$WB_ERR" "只接受一个任务号" "T718 AC2 多余参数与既有 draft 口径一致"
run_wb "$REPO_AC" __offline__ draft bogus T1
t4_assert_eq "2" "$WB_RC" "T718 AC2 未知 draft 子命令 rc=2"
t4_assert_contains "$WB_ERR" "未知 workbench draft 子模式" "T718 AC2 未知子命令 stderr 点名"
t4_assert_contains "$WB_ERR" "acceptance-comment" "T718 AC2 未知子命令可用列表含 acceptance-comment"
run_wb "$REPO_AC" __offline__ draft
t4_assert_eq "2" "$WB_RC" "T718 AC2 draft 缺子模式 rc=2"
t4_assert_contains "$WB_ERR" "acceptance-comment" "T718 AC2 draft 缺子模式提示含 acceptance-comment"
# 变异 1：draft 写文件 ⇒ 只读断言必红
MUT_AC_WRITE="$LAB/mut-ac-write-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_AC_WRITE" >/dev/null || { t4_bad "T718 变异夹具 G1：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'workbench_draft_acceptance_comment() { # <任务号> → 验收评论草稿（只读 stdout）' "$MUT_AC_WRITE/fleet/lib/workbench.sh" || true)" "T718 变异锚点 G1：函数入口恰 1 处"
sed -i 's|^workbench_draft_acceptance_comment() { # <任务号> → 验收评论草稿（只读 stdout）$|workbench_draft_acceptance_comment() { # <任务号> → 验收评论草稿（只读 stdout）\n  : > .nao-fleet-acceptance-leak|' "$MUT_AC_WRITE/fleet/lib/workbench.sh"
( cd "$REPO_AC" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_AC_WRITE/nao-fleet.sh" workbench draft acceptance-comment T960 >/dev/null 2>&1 ) || true
t4_assert_file "$REPO_AC/.nao-fleet-acceptance-leak" "T718 变异自证：draft 写文件 ⇒ 只读断言必红（泄漏文件产生）"
t4_assert_ne "$SNAP_AC" "$(git -C "$REPO_AC" status --porcelain)" "T718 变异自证：写文件后 git status 变化被只读断言捕获"
rm -f "$REPO_AC/.nao-fleet-acceptance-leak"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T960
t4_assert_eq "$SNAP_AC" "$(git -C "$REPO_AC" status --porcelain)" "T718 变异复位：原脚本只读（git status 复绿）"
# 变异 2：去掉固定末句 ⇒ 末句断言必红
MUT_AC_LAST="$LAB/mut-ac-last-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_AC_LAST" >/dev/null || { t4_bad "T718 变异夹具 G2：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '验收通过 = 授权合并；由 RD 执行 squash 合并' "$MUT_AC_LAST/fleet/lib/workbench.sh" || true)" "T718 变异锚点 G2：固定末句恰 1 处"
sed -i 's|验收通过 = 授权合并；由 RD 执行 squash 合并|验收通过 = 已处理|' "$MUT_AC_LAST/fleet/lib/workbench.sh"
MUT_AC_LAST_OUT="$( cd "$REPO_AC" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_AC_LAST/nao-fleet.sh" workbench draft acceptance-comment T960 2>/dev/null )"
t4_assert_not_contains "$MUT_AC_LAST_OUT" "验收通过 = 授权合并" "T718 变异自证：去固定末句 ⇒ 末句断言必红"
run_wb "$REPO_AC" __offline__ draft acceptance-comment T960
t4_assert_contains "$WB_OUT" "验收通过 = 授权合并；由 RD 执行 squash 合并" "T718 变异复位：原脚本固定末句复绿"

# 帮助同步验证
t4_assert_contains "$WB_HELP" "acceptance-comment" "T718 AC3 workbench -h 含 draft acceptance-comment"
t4_assert_contains "$WB_HELP" "notes 用户正文核对" "T718 AC3 workbench -h 含 release prep notes 用户正文核对"

# 文档同步验证
REF_AC_TXT="$(cat "$R/apps/document/content/reference/workbench.md")"
for _tok in "notes 用户正文核对" ".nao-fleet/" "T718" "draft acceptance-comment <任务号>" "未核（无 QA 报告）" "归档行：随本分支提交" "未核（无 prd.md / 无 §七 AC）" "验收通过 = 授权合并；由 RD 执行 squash 合并"; do
  t4_assert_contains "$REF_AC_TXT" "$_tok" "T718 AC3 参考页含：$_tok"
done
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" "workbench draft acceptance-comment" "T718 AC3 05-task-runtime 含 acceptance-comment 用法"
t4_assert_contains "$(cat "$R/README.md")" "workbench draft acceptance-comment" "T718 AC3 README 含 acceptance-comment 用法"

# ============================================================ T721 canonical 门禁结果行 + gates_evidence
REPO_CN="$LAB/repo-canonical"
init_repo "$REPO_CN"
git -C "$REPO_CN" checkout -q -b feat/980-canonical
mkdir -p "$REPO_CN/.nao-fleet/overlay"
cat > "$REPO_CN/.nao-fleet/overlay/workflow.yaml" <<'EOF'
version: 1
types:
  all-gates:
    description: T721 canonical 夹具（四类 gate 齐全）
    deliverable: T
    allow_code: true
    roles: [pm, rd-infra, qa]
    artifacts: [kickoff.md, qa-verify.md]
    gates: [check, docs-build, repro, regression-test]
EOF
for t in T980-canon-ok T981-canon-fail T982-canon-narun T983-canon-invalid T984-canon-fallback T985-no-canon T986-narrative T987-canon-misc T988-variant T989-cn-notrun T990-cn-invalid; do
  mkdir -p "$REPO_CN/.nao-fleet/tasks/$t"
  printf 'all-gates\n' > "$REPO_CN/.nao-fleet/tasks/$t/workflow.txt"
  printf '# kickoff\n' > "$REPO_CN/.nao-fleet/tasks/$t/kickoff.md"
done
cat > "$REPO_CN/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T980 · canonical 全 0 · 进行中 · rd-infra · feat/980-canonical · tasks/T980-canon-ok/
- T981 · canonical check=2 · 进行中 · rd-infra · feat/980-canonical · tasks/T981-canon-fail/
- T982 · canonical repro=na · 进行中 · rd-infra · feat/980-canonical · tasks/T982-canon-narun/
- T983 · canonical check=abc · 进行中 · rd-infra · feat/980-canonical · tasks/T983-canon-invalid/
- T984 · canonical 缺 repro 回退 · 进行中 · rd-infra · feat/980-canonical · tasks/T984-canon-fallback/
- T985 · 无 canonical 旧口径 · 进行中 · rd-infra · feat/980-canonical · tasks/T985-no-canon/
- T986 · 普通叙述防误命中 · 进行中 · rd-infra · feat/980-canonical · tasks/T986-narrative/
- T987 · canonical 重复/未知/多分隔/多行 · 进行中 · rd-infra · feat/980-canonical · tasks/T987-canon-misc/
- T988 · canonical 缩进/半角冒号变体 · 进行中 · rd-infra · feat/980-canonical · tasks/T988-variant/
- T989 · canonical 中文未跑/未适用 · 进行中 · rd-infra · feat/980-canonical · tasks/T989-cn-notrun/
- T990 · canonical 非法中文值 · 进行中 · rd-infra · feat/980-canonical · tasks/T990-cn-invalid/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_CN/.nao-fleet/task-archive.md"
cat > "$REPO_CN/.nao-fleet/tasks/T980-canon-ok/qa-verify.md" <<'EOF'
# QA 验收
- 结论：放行
- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T981-canon-fail/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：check=2
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T982-canon-narun/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：repro=na
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T983-canon-invalid/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：check=abc · docs-build=0
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T984-canon-fallback/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：check=0
EOF
printf '# repro\n' > "$REPO_CN/.nao-fleet/tasks/T984-canon-fallback/repro.md"
cat > "$REPO_CN/.nao-fleet/tasks/T985-no-canon/qa-verify.md" <<'EOF'
# QA 验收
- check：exit=0
- docs-build：rc=1
- 回归：已跑
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T986-narrative/qa-verify.md" <<'EOF'
# QA 验收
- 普通叙述提到门禁结果，这里没有键值对。
- 说明门禁结果：check=999 只是叙述中的示例，不是标准行。
- check：exit=0
- docs-build：rc=0
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T987-canon-misc/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：check=0, docs-build=0；repro=NA; regression-test=0, unknown=1, check=2
- 门禁结果：check=5 · docs-build=1
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T988-variant/qa-verify.md" <<'EOF'
# QA 验收
  * 门禁结果: check=0
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T989-cn-notrun/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：repro=未跑 · docs-build=未适用
EOF
cat > "$REPO_CN/.nao-fleet/tasks/T990-cn-invalid/qa-verify.md" <<'EOF'
# QA 验收
- 门禁结果：repro=失败 · check=0
EOF
git -C "$REPO_CN" add -A
git -C "$REPO_CN" commit -qm "chore: T721 canonical 门禁结果夹具"
git -C "$REPO_CN" update-ref refs/remotes/origin/feat/980-canonical HEAD
git -C "$REPO_CN" update-ref refs/remotes/origin/main refs/heads/main
SNAP_CN_BEFORE="$(git -C "$REPO_CN" status --porcelain)"

# --- AC1 主路径：canonical 全 0 / 各种值态 / 回退 / 无 canonical 不回归 / 误命中防呆
run_wb "$REPO_CN" __offline__ acceptance T980
t4_assert_eq "0" "$WB_RC" "T721 AC1 canonical 全 0 acceptance rc=0"
t4_assert_eq "" "$WB_ERR" "T721 AC1 canonical 全 0 stderr 空"
t4_assert_eq "gates：check ✅ · docs-build ✅ · repro ✅ · regression-test ✅" "$(gates_line "$WB_OUT")" \
  "T721 AC1 canonical 四 gate 全 0 ⇒ 全 ✅"

run_wb "$REPO_CN" __offline__ acceptance T981
t4_assert_eq "0" "$WB_RC" "T721 AC1 check=2 无旧 exit 文本 rc=0"
t4_assert_eq "gates：check ❌ · docs-build 未核（人工） · repro ❌ · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 check=2（无旧 exit 文本）⇒ check ❌（canonical 生效）"

run_wb "$REPO_CN" __offline__ acceptance T982
t4_assert_eq "0" "$WB_RC" "T721 AC1 repro=na rc=0"
t4_assert_eq "gates：check 未核（人工） · docs-build 未核（人工） · repro 未核（未跑） · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 repro=na ⇒ repro 未核（未跑）"

run_wb "$REPO_CN" __offline__ acceptance T983
t4_assert_eq "0" "$WB_RC" "T721 AC1 check=abc 不崩 rc=0"
t4_assert_eq "gates：check 未核（格式无效） · docs-build ✅ · repro ❌ · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 check=abc ⇒ check 未核（格式无效）且其它 gate 正常（docs-build ✅）"

run_wb "$REPO_CN" __offline__ acceptance T984
t4_assert_eq "0" "$WB_RC" "T721 AC1 canonical 缺 repro 回退 rc=0"
t4_assert_eq "gates：check ✅ · docs-build 未核（人工） · repro ✅ · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 canonical 缺 repro 而目录有 repro.md ⇒ 回退启发式 repro ✅"

run_wb "$REPO_CN" __offline__ acceptance T985
t4_assert_eq "0" "$WB_RC" "T721 AC1 无 canonical 行 rc=0"
t4_assert_eq "gates：check ✅ · docs-build ❌ · repro ❌ · regression-test ✅" "$(gates_line "$WB_OUT")" \
  "T721 AC1 无 canonical 行 ⇒ 既有启发式输出逐字一致（旧 exit/rc/回归/缺 repro 口径）"

run_wb "$REPO_CN" __offline__ acceptance T986
t4_assert_eq "0" "$WB_RC" "T721 AC1 普通叙述含门禁结果 rc=0"
t4_assert_eq "gates：check ✅ · docs-build ✅ · repro ❌ · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 普通叙述提到「门禁结果」不误命中 canonical（check 取旧 exit=0 而非叙述 999）"

run_wb "$REPO_CN" __offline__ acceptance T987
t4_assert_eq "gates：check ✅ · docs-build ✅ · repro 未核（未跑） · regression-test ✅" "$(gates_line "$WB_OUT")" \
  "T721 AC1 canonical 重复取首/未知键忽略/多分隔/多行取首行/NA 大小写不敏感"

run_wb "$REPO_CN" __offline__ acceptance T988
t4_assert_eq "gates：check ✅ · docs-build 未核（人工） · repro ❌ · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 canonical 支持缩进/星号列表/半角冒号"

run_wb "$REPO_CN" __offline__ acceptance T989
t4_assert_eq "0" "$WB_RC" "T721 AC1 canonical 中文未跑/未适用 rc=0"
t4_assert_eq "gates：check 未核（人工） · docs-build 未核（未跑） · repro 未核（未跑） · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 canonical 中文 repro=未跑 / docs-build=未适用 ⇒ 未核（未跑）"

run_wb "$REPO_CN" __offline__ acceptance T990
t4_assert_eq "0" "$WB_RC" "T721 AC1 canonical 非法中文值不崩 rc=0"
t4_assert_eq "gates：check ✅ · docs-build 未核（人工） · repro 未核（格式无效） · regression-test 未核（人工）" "$(gates_line "$WB_OUT")" \
  "T721 AC1 canonical 非法中文 repro=失败 ⇒ 未核（格式无效）（不回退）"

# --- AC2 --json gates_evidence（字段/行号/value/raw/source；旧 schema:1 键不变）
run_wb "$REPO_CN" __offline__ acceptance T980 --json
t4_assert_eq "0" "$WB_RC" "T721 AC2 canonical JSON rc=0"
t4_assert_eq "0" "$(json_valid "$WB_OUT"; echo $?)" "T721 AC2 canonical JSON 为单个合法对象"
t4_assert_eq "1" "$(json_expr "$WB_OUT" 'j.schema')" "T721 AC2 旧 schema:1 不变"
t4_assert_eq "all-gates" "$(json_expr "$WB_OUT" 'j.workflow.type')" "T721 AC2 旧 workflow.type 键不变"
t4_assert_eq "check:ok,docs-build:ok,repro:ok,regression-test:ok" \
  "$(json_expr "$WB_OUT" 'Object.keys(j.gates_evidence).map(k=>k+":"+j.gates_evidence[k].status).join(",")')" \
  "T721 AC2 gates_evidence 四 gate canonical ok 与文本一致"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.value')" "T721 AC2 canonical 条目 value 为整数 0"
t4_assert_eq "3" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.line')" "T721 AC2 canonical 条目 line 为真实行号 3"
t4_assert_eq "qa-verify.md" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.file')" "T721 AC2 canonical 条目 file=qa-verify.md"
t4_assert_eq "canonical" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.source')" "T721 AC2 canonical 条目 source=canonical"
t4_assert_eq "check=0" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.raw')" "T721 AC2 canonical 条目 raw=check=0"
t4_assert_eq "docs-build=0" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].raw')" "T721 AC2 canonical 条目 raw 原段保留"
t4_assert_eq "repro=0" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.raw')" "T721 AC2 canonical 条目 repro raw 保留"

run_wb "$REPO_CN" __offline__ acceptance T981 --json
t4_assert_eq "fail" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.status')" "T721 AC2 check=2 status=fail"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.value')" "T721 AC2 check=2 value=整数 2"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.line')" "T721 AC2 check=2 line=2"
t4_assert_eq "check=2" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.raw')" "T721 AC2 check=2 raw 原段"
t4_assert_eq "unverified" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].status')" \
  "T721 AC2 无证据 gate status=unverified"
t4_assert_eq "none" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].source')" \
  "T721 AC2 无证据 gate source=none"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence["docs-build"].value)')" \
  "T721 AC2 无证据 gate value=null"
t4_assert_eq "heuristic" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.source')" \
  "T721 AC2 缺失 canonical 项回退启发式 source=heuristic"
t4_assert_eq "missing" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.status')" \
  "T721 AC2 缺 repro 产物 status=missing"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.value)')" \
  "T721 AC2 启发式条目 value=null"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.line)')" \
  "T721 AC2 启发式条目 line=null"

run_wb "$REPO_CN" __offline__ acceptance T982 --json
t4_assert_eq "not_run" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.status')" "T721 AC2 repro=na status=not_run"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.value)')" "T721 AC2 not_run value=null"
t4_assert_eq "repro=na" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.raw')" "T721 AC2 repro=na raw 原段"

run_wb "$REPO_CN" __offline__ acceptance T983 --json
t4_assert_eq "invalid" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.status')" "T721 AC2 check=abc status=invalid"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.check.value)')" "T721 AC2 invalid value=null"
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].status')" "T721 AC2 非法值不影响其它 gate（docs-build ok）"
t4_assert_eq "0" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].value')" "T721 AC2 docs-build value=0"

run_wb "$REPO_CN" __offline__ acceptance T984 --json
t4_assert_eq "heuristic" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.source')" \
  "T721 AC2 canonical 缺 repro 回退启发式 source=heuristic"
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.status')" \
  "T721 AC2 回退到 repro.md ⇒ status=ok"
t4_assert_eq "repro.md" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.file')" \
  "T721 AC2 回退条目 file=repro.md"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.value)')" \
  "T721 AC2 回退条目 value=null"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.raw)')" \
  "T721 AC2 回退条目 raw=null"

run_wb "$REPO_CN" __offline__ acceptance T985 --json
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.status')" "T721 AC2 无 canonical 旧 check=exit=0 仍 ok"
t4_assert_eq "heuristic" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.source')" "T721 AC2 旧口径 source=heuristic"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.check.value)')" "T721 AC2 旧口径 value=null"
t4_assert_eq "fail" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].status')" "T721 AC2 旧 docs-build rc=1 fail"

run_wb "$REPO_CN" __offline__ acceptance T986 --json
t4_assert_eq "heuristic" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.source')" \
  "T721 AC2 普通叙述不误命中 canonical（source=heuristic）"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.check.raw)')" \
  "T721 AC2 普通叙述不产生 canonical raw"
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.status')" \
  "T721 AC2 普通叙述下 check 取旧 exit=0 ⇒ ok"

run_wb "$REPO_CN" __offline__ acceptance T987 --json
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.line')" "T721 AC2 重复/多行 canonical 取首行 line=2"
t4_assert_eq "check=0" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.raw')" "T721 AC2 重复 gate 取首个原始段"
t4_assert_eq "repro=NA" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.raw')" "T721 AC2 原段大小写保留"
t4_assert_eq "not_run" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.status')" "T721 AC2 NA 大小写不敏感 ⇒ not_run"

run_wb "$REPO_CN" __offline__ acceptance T988 --json
t4_assert_eq "canonical" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.source')" "T721 AC2 缩进/星号/半角冒号变体 canonical 命中"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.line')" "T721 AC2 变体行号=2"

run_wb "$REPO_CN" __offline__ acceptance T989 --json
t4_assert_eq "0" "$(json_valid "$WB_OUT"; echo $?)" "T721 AC2 中文未跑 JSON 合法"
t4_assert_eq "not_run" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.status')" "T721 AC2 repro=未跑 status=not_run"
t4_assert_eq "canonical" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.source')" "T721 AC2 repro=未跑 source=canonical"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.value)')" "T721 AC2 repro=未跑 value=null"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.line')" "T721 AC2 repro=未跑 line=真实行号 2"
t4_assert_eq "repro=未跑" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.raw')" "T721 AC2 repro=未跑 raw 原段保留中文"
t4_assert_eq "not_run" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].status')" "T721 AC2 docs-build=未适用 status=not_run"
t4_assert_eq "canonical" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].source')" "T721 AC2 docs-build=未适用 source=canonical"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence["docs-build"].value)')" "T721 AC2 docs-build=未适用 value=null"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].line')" "T721 AC2 docs-build=未适用 line=真实行号 2"
t4_assert_eq "docs-build=未适用" "$(json_expr "$WB_OUT" 'j.gates_evidence["docs-build"].raw')" "T721 AC2 docs-build=未适用 raw 原段保留中文"

run_wb "$REPO_CN" __offline__ acceptance T990 --json
t4_assert_eq "invalid" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.status')" "T721 AC2 非法中文 repro=失败 status=invalid"
t4_assert_eq "canonical" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.source')" "T721 AC2 非法中文 repro=失败 不回退（source=canonical）"
t4_assert_eq "null" "$(json_expr "$WB_OUT" 'String(j.gates_evidence.repro.value)')" "T721 AC2 非法中文 repro=失败 value=null"
t4_assert_eq "2" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.line')" "T721 AC2 非法中文 repro=失败 line=2"
t4_assert_eq "repro=失败" "$(json_expr "$WB_OUT" 'j.gates_evidence.repro.raw')" "T721 AC2 非法中文 repro=失败 raw 原段保留"
t4_assert_eq "ok" "$(json_expr "$WB_OUT" 'j.gates_evidence.check.status')" "T721 AC2 非法中文值不影响其它 gate"
t4_assert_eq "$SNAP_CN_BEFORE" "$(git -C "$REPO_CN" status --porcelain)" "T721 AC4 acceptance 只读（git status 不变）"

# --- AC4 变异自证：去掉 canonical 判定 / 去掉启发式回退 ⇒ 原断言必红
MUT_T721_CANON="$LAB/mut-t721-canon-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_T721_CANON" >/dev/null || { t4_bad "T721 变异夹具 1：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'workbench_gates_canonical_parse() { # <qa-verify.md>' "$MUT_T721_CANON/fleet/lib/workbench.sh" || true)" \
  "T721 变异锚点 1：canonical 解析入口恰 1 处"
sed -i '/^workbench_gates_canonical_parse() { # <qa-verify.md>/a\  return 0' "$MUT_T721_CANON/fleet/lib/workbench.sh"
MUT_T721_CANON_OUT="$( cd "$REPO_CN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_T721_CANON/nao-fleet.sh" workbench acceptance T981 2>/dev/null )"
t4_assert_not_contains "$(gates_line "$MUT_T721_CANON_OUT")" "check ❌" \
  "T721 AC4 变异自证：去掉 canonical 判定 ⇒ T981 check=2 不再 ❌（原断言必红）"
t4_assert_contains "$(gates_line "$MUT_T721_CANON_OUT")" "check 未核（人工）" \
  "T721 AC4 变异夹具确实回落到启发式未核（非崩坏）"

MUT_T721_CN_OUT="$( cd "$REPO_CN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_T721_CANON/nao-fleet.sh" workbench acceptance T989 2>/dev/null )"
t4_assert_not_contains "$(gates_line "$MUT_T721_CN_OUT")" "repro 未核（未跑）" \
  "T721 AC4 变异自证：去掉 canonical 判定 ⇒ T989 中文 未跑 canonical 消失（原断言必红）"
t4_assert_contains "$(gates_line "$MUT_T721_CN_OUT")" "repro ❌" \
  "T721 AC4 变异夹具 T989 确实回落到启发式缺 repro"

MUT_T721_FB="$LAB/mut-t721-fallback-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_T721_FB" >/dev/null || { t4_bad "T721 变异夹具 2：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'for f in "$dir"/repro.*; do' "$MUT_T721_FB/fleet/lib/workbench.sh" || true)" \
  "T721 变异锚点 2：repro 启发式回退入口恰 1 处"
sed -i 's#for f in "$dir"/repro\.\*; do#for f in "$dir"/repro.__none__; do#' "$MUT_T721_FB/fleet/lib/workbench.sh"
MUT_T721_FB_OUT="$( cd "$REPO_CN" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_T721_FB/nao-fleet.sh" workbench acceptance T984 2>/dev/null )"
t4_assert_not_contains "$(gates_line "$MUT_T721_FB_OUT")" "repro ✅" \
  "T721 AC4 变异自证：去掉 canonical 缺失时的回退 ⇒ T984 repro 不再 ✅（原断言必红）"
t4_assert_contains "$(gates_line "$MUT_T721_FB_OUT")" "repro ❌" \
  "T721 AC4 变异夹具确实失去 repro 文件回退"
run_wb "$REPO_CN" __offline__ acceptance T984
t4_assert_contains "$(gates_line "$WB_OUT")" "repro ✅" "T721 变异复位：原脚本 T984 回退复绿"

# --- AC3 文档同步
QA_CL_TXT="$(cat "$R/.agents/checklists/qa.md")"
for _tok in "门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0" "未核（未跑）" "未核（格式无效）" "回退既有启发式"; do
  t4_assert_contains "$QA_CL_TXT" "$_tok" "T721 AC3 QA 检查表含：$_tok"
done
REF_T721="$(cat "$R/apps/document/content/reference/workbench.md")"
for _tok in "gates_evidence" "门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0" "未核（未跑）" "未核（格式无效）" "not_run" "invalid" "unverified" "missing" "heuristic" "回退规则"; do
  t4_assert_contains "$REF_T721" "$_tok" "T721 AC3 参考页含：$_tok"
done
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" "gates_evidence" "T721 AC3 05-task-runtime 含 gates_evidence 字段说明"
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" "canonical「门禁结果」行" "T721 AC3 05-task-runtime 含 canonical 行说明"
t4_assert_contains "$(cat "$R/README.md")" "gates_evidence" "T721 AC3 README 含 gates_evidence"

# ============================================================ T728 机制反馈闭环（draft feedback + feedback.source_repo）
FB_BIN="$LAB/fb-bin-$$"; FB_SPY="$LAB/fb-spy-$$.log"
mkdir -p "$FB_BIN"
cat > "$FB_BIN/gh" <<EOF
#!/usr/bin/env bash
printf 'gh %s\n' "\$*" >> "$FB_SPY"
exit 1
EOF
cat > "$FB_BIN/pi" <<'EOF'
#!/usr/bin/env bash
printf 'pi 9.9.9-t4\n'
EOF
chmod +x "$FB_BIN/gh" "$FB_BIN/pi"
fb_spy_count() {
  if [ -f "$FB_SPY" ]; then grep -c . "$FB_SPY" || true; else printf '0\n'; fi
}
FB_RC=0; FB_OUT=""; FB_ERR=""
BASH_BIN="$(command -v bash)"
run_fb() { # <repo> <path> [args...]
  local repo="$1" pth="$2"; shift 2
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
      NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$pth" \
      "$BASH_BIN" "$FLEET" workbench draft feedback "$@" ) >"$of" 2>"$ef"
  FB_RC=$?; FB_OUT="$(cat "$of")"; FB_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}

REPO_FB="$LAB/repo-feedback-$$"
init_repo "$REPO_FB"
git -C "$REPO_FB" checkout -q -b feat/900-feedback
mkdir -p "$REPO_FB/.nao-fleet/tasks/T900-feedback"
cat > "$REPO_FB/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T900 · 反馈夹具任务 · 进行中 · pm · feat/900-feedback · tasks/T900-feedback/

## Epics

## Discussions
EOF
printf '# PRD · 反馈夹具\n' > "$REPO_FB/.nao-fleet/tasks/T900-feedback/prd.md"
git -C "$REPO_FB" add -A
git -C "$REPO_FB" commit -qm "feat(900): 反馈夹具"
FB_SHA="$(git -C "$REPO_FB" rev-parse --short HEAD)"
SNAP_FB="$(git -C "$REPO_FB" status --porcelain)"
MECH_VER="$(node -e 'process.stdout.write(require(process.argv[1]).version)' "$R/package.json")"

# 无任务号（默认源仓 + 模板结构 + 自动字段 + 只读）
run_fb "$REPO_FB" "$FB_BIN:$PATH"
t4_assert_eq "0" "$FB_RC" "T728 AC1 draft feedback 无任务号 rc=0"
t4_assert_eq "" "$FB_ERR" "T728 AC1 draft feedback 无任务号 stderr 空"
t4_assert_contains "$FB_OUT" '<!--' "T728 AC1 顶部 HTML 注释开"
t4_assert_contains "$FB_OUT" '-->' "T728 AC1 顶部 HTML 注释闭"
t4_assert_contains "$FB_OUT" 'gh issue list -R Nathan3303/nao-fleet --search "<关键词>" --state open' "T728 AC1 去重命令默认源仓"
t4_assert_contains "$FB_OUT" '本仓 issue 一律经该仓 PM 提交，且须用户确认。worker 只能在本仓内自行开单。' "T728 AC1 用户确认提醒"
t4_assert_contains "$FB_OUT" '未经用户确认不得提交跨仓 / 源仓 Issue' "T728 AC1 未确认不得提交红线"
t4_assert_contains "$FB_OUT" 'gh issue create -R Nathan3303/nao-fleet --label mechanism --title "[机制] <一句话标题>" --body-file <file>' "T728 AC1 提交示例默认源仓"
for sec in '## 现象（期望 vs 实际）' '## 复现（命令 + 输出）' '## 影响面' '## 环境' '**提交前自检**'; do
  t4_assert_contains "$FB_OUT" "$sec" "T728 AC1 模板节齐：$sec"
done
t4_assert_eq "2" "$(printf '%s\n' "$FB_OUT" | grep -c '^```text$' || true)" "T728 AC1 复现含命令+输出两段代码块"
t4_assert_contains "$FB_OUT" "- **机制版本**：${MECH_VER}" "T728 AC1 机制版本取机制包 package.json version"
t4_assert_contains "$FB_OUT" "- 宿主：herdr（TUI / app 联动仓）" "T728 AC1 环境含宿主行"
t4_assert_contains "$FB_OUT" '- pi 版本：pi 9.9.9-t4' "T728 AC1 pi 版本取 pi --version"
t4_assert_contains "$FB_OUT" "- OS：$(uname -srm)" "T728 AC1 OS 取 uname -srm"
t4_assert_not_contains "$FB_OUT" '发现于任务' "T728 AC1 无任务号不输出任务上下文"
t4_assert_not_contains "$FB_OUT" '以下为草稿' "T728 AC1 stdout 为纯 Issue 正文"
if [ -n "${HOME:-}" ]; then t4_assert_not_contains "$FB_OUT" "$HOME" "T728 AC1 输出无绝对家目录"; fi
t4_assert_eq "$SNAP_FB" "$(git -C "$REPO_FB" status --porcelain)" "T728 AC4 draft feedback 只读：git status 不变"
t4_assert_eq "0" "$(fb_spy_count)" "T728 AC4 draft feedback 不调 gh"
FB_RUN1="$FB_OUT"
run_fb "$REPO_FB" "$FB_BIN:$PATH"
t4_assert_eq "$FB_RUN1" "$FB_OUT" "T728 AC1 draft feedback 连跑两次逐字一致（确定性）"

# 有任务号：影响面首行任务上下文（分支/提交/标题）
run_fb "$REPO_FB" "$FB_BIN:$PATH" T900
t4_assert_eq "0" "$FB_RC" "T728 AC1 draft feedback 有任务号 rc=0"
t4_assert_eq "" "$FB_ERR" "T728 AC1 draft feedback 有任务号 stderr 空"
t4_assert_contains "$FB_OUT" "- 发现于任务 T900（分支 \`feat/900-feedback\`，提交 \`${FB_SHA}\`；反馈夹具任务）" "T728 AC1 任务上下文行含分支/提交/标题"
t4_assert_eq "$SNAP_FB" "$(git -C "$REPO_FB" status --porcelain)" "T728 AC1 有任务号只读"
t4_assert_eq "0" "$(fb_spy_count)" "T728 AC1 有任务号不调 gh"

# 未知任务：rc=0 降级（与既有 draft 一致）
run_fb "$REPO_FB" "$FB_BIN:$PATH" T999-nope
t4_assert_eq "0" "$FB_RC" "T728 AC2 未知任务 rc=0（既有 draft 口径）"
t4_assert_eq "" "$FB_ERR" "T728 AC2 未知任务 stderr 空"
t4_assert_contains "$FB_OUT" '- 发现于任务 T999-nope（未找到任务目录，已省略分支/提交/标题）' "T728 AC2 未知任务如实降级"
run_fb "$REPO_FB" "$FB_BIN:$PATH" T900 extra
t4_assert_eq "2" "$FB_RC" "T728 AC2 draft feedback 多余参数 rc=2"
t4_assert_contains "$FB_ERR" '只接受一个任务号' "T728 AC2 draft feedback 多余参数 stderr 提示"
t4_assert_eq "" "$FB_OUT" "T728 AC2 draft feedback 多余参数 stdout 空"
run_fb "$REPO_FB" "$FB_BIN:$PATH" 'bad!'
t4_assert_eq "2" "$FB_RC" "T728 AC2 draft feedback 任务号非法 rc=2"
t4_assert_contains "$FB_ERR" '任务号非法' "T728 AC2 draft feedback 任务号非法 stderr 提示"
run_wb "$REPO_FB" __offline__ draft bogus T1
t4_assert_eq "2" "$WB_RC" "T728 AC2 未知 draft 子模式 rc=2"
t4_assert_contains "$WB_ERR" 'feedback' "T728 AC2 未知 draft 子模式可用列表含 feedback"
run_wb "$REPO_FB" __offline__ draft
t4_assert_eq "2" "$WB_RC" "T728 AC2 draft 缺子模式 rc=2"
t4_assert_contains "$WB_ERR" 'feedback' "T728 AC2 draft 缺子模式提示含 feedback"

# 配置覆盖源仓
REPO_FB_CFG="$LAB/repo-feedback-cfg-$$"
init_repo "$REPO_FB_CFG"
git -C "$REPO_FB_CFG" checkout -q -b feat/901-fbcfg
mkdir -p "$REPO_FB_CFG/.nao-fleet"
cat > "$REPO_FB_CFG/.nao-fleet/config.yaml" <<'EOF'
version: 1
feedback:
  source_repo: acme/widgets
EOF
git -C "$REPO_FB_CFG" add -A
git -C "$REPO_FB_CFG" commit -qm "feat(901): feedback 配置夹具"
SNAP_FB_CFG="$(git -C "$REPO_FB_CFG" status --porcelain)"
run_fb "$REPO_FB_CFG" "$FB_BIN:$PATH"
t4_assert_eq "0" "$FB_RC" "T728 AC2 feedback.source_repo 覆盖 rc=0"
t4_assert_contains "$FB_OUT" 'gh issue list -R acme/widgets --search' "T728 AC2 去重命令用配置源仓"
t4_assert_contains "$FB_OUT" 'gh issue create -R acme/widgets --label mechanism' "T728 AC2 提交示例用配置源仓"
t4_assert_not_contains "$FB_OUT" 'Nathan3303/nao-fleet' "T728 AC2 配置覆盖后不再出现默认源仓"
t4_assert_eq "$SNAP_FB_CFG" "$(git -C "$REPO_FB_CFG" status --porcelain)" "T728 AC2 覆盖态只读"
t4_assert_eq "0" "$(fb_spy_count)" "T728 AC2 覆盖态不调 gh"

# 非法配置：加载失败点名文件:行与期望格式
REPO_FB_BAD="$LAB/repo-feedback-badcfg-$$"
init_repo "$REPO_FB_BAD"
mkdir -p "$REPO_FB_BAD/.nao-fleet"
printf 'version: 1\nfeedback:\n  source_repo: a/b/c\n' > "$REPO_FB_BAD/.nao-fleet/config.yaml"
git -C "$REPO_FB_BAD" add -A
git -C "$REPO_FB_BAD" commit -qm "feat(902): 非法 feedback 配置夹具"
run_fb "$REPO_FB_BAD" "$FB_BIN:$PATH"
t4_assert_eq "1" "$FB_RC" "T728 AC2 非法 feedback.source_repo rc=1"
t4_assert_eq "" "$FB_OUT" "T728 AC2 非法配置 stdout 空"
t4_assert_contains "$FB_ERR" '.nao-fleet/config.yaml:3:' "T728 AC2 非法配置点名文件:行"
t4_assert_contains "$FB_ERR" '期望 owner/repo' "T728 AC2 非法配置点名期望格式"

# 降级：无 pi / 无 git（受限 PATH）不崩
MIN_FB_BIN="$LAB/fb-min-bin-$$"; mkdir -p "$MIN_FB_BIN"
for _c in dirname basename awk grep sed head uname cat; do
  _p="$(command -v "$_c" 2>/dev/null || true)"
  [ -n "$_p" ] && ln -sf "$_p" "$MIN_FB_BIN/$_c"
done
run_fb "$REPO_FB" "$MIN_FB_BIN"
t4_assert_eq "0" "$FB_RC" "T728 AC2 无 pi/git 降级 rc=0"
t4_assert_eq "" "$FB_ERR" "T728 AC2 无 pi/git 降级 stderr 空"
t4_assert_contains "$FB_OUT" '- pi 版本：<待填>' "T728 AC2 无 pi 时版本占位"
t4_assert_contains "$FB_OUT" '- OS：' "T728 AC2 无 pi/git 时仍输出 OS"
t4_assert_contains "$FB_OUT" "- **机制版本**：${MECH_VER}" "T728 AC2 无 node 时版本走 awk 降级"
run_fb "$REPO_FB" "$MIN_FB_BIN" T900
t4_assert_eq "0" "$FB_RC" "T728 AC2 无 git 有任务号降级 rc=0"
t4_assert_contains "$FB_OUT" '分支 `feat/900-feedback`' "T728 AC2 无 git 时分支取台账"
t4_assert_not_contains "$FB_OUT" '提交 `' "T728 AC2 无 git 时省略提交"
t4_assert_contains "$FB_OUT" '；反馈夹具任务）' "T728 AC2 缺提交仍保留标题"

# 帮助同步
run_wb "$REPO_FB" __offline__ -h
t4_assert_contains "$WB_OUT" 'workbench draft feedback [<任务号>]' "T728 AC3 workbench -h 含 draft feedback 用法"
t4_assert_contains "$WB_OUT" 'feedback' "T728 AC3 workbench -h 示例/注意含 feedback"

# 变异自证（≥2 组）
MUT_FB_SEC="$LAB/mut-fb-sec-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_FB_SEC" >/dev/null || { t4_bad "T728 变异夹具 A：克隆 scripts 失败"; t4_exit; }
sed -i 's|## 复现（命令 + 输出）|## 复现|' "$MUT_FB_SEC/fleet/lib/workbench.sh"
MUT_FB_SEC_OUT="$( cd "$REPO_FB" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$FB_BIN:$PATH" bash "$MUT_FB_SEC/nao-fleet.sh" workbench draft feedback 2>/dev/null )"
t4_assert_not_contains "$MUT_FB_SEC_OUT" '## 复现（命令 + 输出）' "T728 AC4 变异自证：漏模板节 ⇒ 模板断言必红"
MUT_FB_WRITE="$LAB/mut-fb-write-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_FB_WRITE" >/dev/null || { t4_bad "T728 变异夹具 B：克隆 scripts 失败"; t4_exit; }
sed -i '/^workbench_draft_feedback() {/a\  : > .nao-fleet-feedback-leak' "$MUT_FB_WRITE/fleet/lib/workbench.sh"
( cd "$REPO_FB" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$FB_BIN:$PATH" bash "$MUT_FB_WRITE/nao-fleet.sh" workbench draft feedback >/dev/null 2>&1 ) || true
t4_assert_file "$REPO_FB/.nao-fleet-feedback-leak" "T728 AC4 变异自证：draft 写文件 ⇒ 只读断言必红（泄漏文件产生）"
t4_assert_ne "$SNAP_FB" "$(git -C "$REPO_FB" status --porcelain)" "T728 AC4 变异自证：写文件后 git status 变化被捕获"
rm -f "$REPO_FB/.nao-fleet-feedback-leak"
run_fb "$REPO_FB" "$FB_BIN:$PATH"
t4_assert_eq "$SNAP_FB" "$(git -C "$REPO_FB" status --porcelain)" "T728 变异复位：原脚本只读复绿"
MUT_FB_REPO="$LAB/mut-fb-repo-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_FB_REPO" >/dev/null || { t4_bad "T728 变异夹具 C：克隆 scripts 失败"; t4_exit; }
sed -i 's|repo="${CFG_FEEDBACK_SOURCE_REPO:-Nathan3303/nao-fleet}"|repo="Nathan3303/nao-fleet"|' "$MUT_FB_REPO/fleet/lib/workbench.sh"
MUT_FB_REPO_OUT="$( cd "$REPO_FB_CFG" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$FB_BIN:$PATH" bash "$MUT_FB_REPO/nao-fleet.sh" workbench draft feedback 2>/dev/null )"
t4_assert_not_contains "$MUT_FB_REPO_OUT" 'acme/widgets' "T728 AC4 变异自证：去掉源仓覆盖 ⇒ 覆盖断言必红"

# 文档/协议/模板同步
PMO_TXT="$(cat "$R/.agents/skills/pm-operations.md")"
for _tok in '机制反馈外循环' 'workbench draft feedback' 'feedback.source_repo' '未经用户确认' '$NAO_SKILLS/.agents/scripts/nao-fleet.sh'; do
  t4_assert_contains "$PMO_TXT" "$_tok" "T728 AC3 pm-operations 含：$_tok"
done
ME_TXT="$(cat "$R/.agents/skills/mechanism-evolution.md")"
for _tok in 'workbench draft feedback' 'triage' 'mechanism' '立项三问' '证据门槛' '自动修改自身'; do
  t4_assert_contains "$ME_TXT" "$_tok" "T728 AC3 mechanism-evolution 含：$_tok"
done
MT_TXT="$(cat "$R/.github/ISSUE_TEMPLATE/mechanism.md")"
for _tok in 'workbench draft feedback [<任务号>]' '本模板' '## 现象（期望 vs 实际）' '## 复现（命令 + 输出）' '## 影响面' '## 环境' '**提交前自检**'; do
  t4_assert_contains "$MT_TXT" "$_tok" "T728 AC3 mechanism 模板含：$_tok"
done
REF_FB_TXT="$(cat "$R/apps/document/content/reference/workbench.md")"
for _tok in 'workbench draft feedback [<任务号>]' 'feedback.source_repo' 'Nathan3303/nao-fleet' 'gh issue list -R <source_repo> --search' 'gh issue create -R <source_repo> --label mechanism' '未找到任务目录' 'rc=1'; do
  t4_assert_contains "$REF_FB_TXT" "$_tok" "T728 AC3 参考页含：$_tok"
done
FC_TXT="$(cat "$R/apps/document/content/advanced/fleet-config.md")"
for _tok in 'feedback.source_repo' 'Nathan3303/nao-fleet' 'owner/repo' '文件:行'; do
  t4_assert_contains "$FC_TXT" "$_tok" "T728 AC3 fleet-config 含：$_tok"
done
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" 'workbench draft feedback' "T728 AC3 05-task-runtime 含 draft feedback"
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" '$NAO_SKILLS/.agents/scripts/nao-fleet.sh' "T728 AC3 05-task-runtime 用用户视角 NAO_SKILLS 路径"
t4_assert_contains "$(cat "$R/README.md")" 'workbench draft feedback' "T728 AC3 README 含 draft feedback"
t4_assert_contains "$(cat "$R/docs/INSTALL.md")" 'feedback.source_repo' "T728 AC3 INSTALL 含 feedback.source_repo"
t4_assert_contains "$(cat "$R/.agents/templates/nao-fleet/config.yaml.example")" 'source_repo: owner/repo' "T728 AC3 config 模板含 feedback.source_repo"

t4_exit
