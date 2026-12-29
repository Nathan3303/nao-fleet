#!/usr/bin/env bash
# 用例 97 —— T731：CRLF 任务索引仓解析兼容（只读去行尾 CR，不写回/不转码）
#
# 断言分组（作用域写在标签里）：
#   AC1/AC2：同一临时仓先以 LF 运行各入口，再仅把 `.nao-fleet/` 任务层文本转 CRLF 并提交；
#            `tasks status/brief/ready/blocked/memory/land`、`ensure` 同源 build_system_prompt、
#            `tasks ready --json` 的 workflow 字段、`workbench acceptance/stale/draft issue/release prep`、
#            `check -v`（含 PM 接续快照探针）在 LF 与 CRLF 上 rc/stdout/stderr 逐字一致且输出无 CR。
#   AC3：CRLF 夹具上 `workbench acceptance` 不再报「任务目录不存在」；归档任务目录可解析；
#            `check -v` 快照探针正常（不因 CR 漏判 Tasks/当前阶段）。
#   AC4：变异/失败演练：克隆 scripts 后删掉 tasks-index.sh 的去 CR 逻辑 ⇒ CRLF brief 必红并复现
#            「任务目录不存在」；acceptance 仍降级点名任务目录不存在；只读自证：命令跑完
#            git 工作区干净、`.nao-fleet` 文件仍保留 CRLF（不写回/不自动转码）。
#
# 夹具：`mktemp -d "${TMPDIR:-/tmp}/t731-crlf.XXXXXX"` 临时 git 仓，不接触真仓工作区。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

R="$T4_ROOT"
t4_require_cmd git

LAB="$(mktemp -d "${TMPDIR:-/tmp}/t731-crlf.XXXXXX")" || { t4_bad "夹具：mktemp 失败"; t4_exit; }
trap 'rm -rf "$LAB"' EXIT
FX="$LAB/fx"
mkdir -p "$FX/.nao-fleet/tasks/T1-main" "$FX/.nao-fleet/tasks/T2-queue" \
  "$FX/.nao-fleet/tasks/T3-blocked" "$FX/.nao-fleet/tasks/T4-ready" \
  "$FX/.nao-fleet/tasks/T0-old" "$FX/.agents/prompts" || { t4_bad "夹具：建目录失败"; t4_exit; }

cat > "$FX/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## PM 接续快照

> - 当前阶段：开发中

## Tasks

- T1 · 主任务标题 · 待验收 · rd-infra · feat/1-main · tasks/T1-main/
- T2 · 待验收任务 · 待验收 · rd-infra · feat/2-queue · tasks/T2-queue/
- T3 · 阻塞任务 · 待开工 · pm · — · tasks/T3-blocked/
- T4 · 就绪任务 · 待开工 · pm · — · tasks/T4-ready/

## Epics
## Discussions
EOF
cat > "$FX/.nao-fleet/task-archive.md" <<'EOF'
# 任务归档

- T0 · 归档任务 · 已合并 · 2026-12-20 · tasks/T0-old/
EOF
printf 'fix\n' > "$FX/.nao-fleet/tasks/T1-main/workflow.txt"
cat > "$FX/.nao-fleet/tasks/T1-main/kickoff.md" <<'EOF'
# 开工确认卡 · T1

| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | CRLF 夹具主任务目标。 |
EOF
printf '# 修复说明\n- 现象：CRLF。\n' > "$FX/.nao-fleet/tasks/T1-main/fix-note.md"
cat > "$FX/.nao-fleet/tasks/T1-main/prd.md" <<'EOF'
# PRD · T1

## 七、AC

- **AC1**：CRLF 索引可读。
- **AC2**：字段无 CR。
EOF
cat > "$FX/.nao-fleet/tasks/T1-main/brief.md" <<'EOF'
# brief

## 已确认决策

- 只读解析去 CR。

## 未决问题

- 无

## 下一步

- 跑回归。
EOF
cat > "$FX/.nao-fleet/tasks/T1-main/qa-verify.md" <<'EOF'
# QA
- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0
- 门禁：exit=0 · PASS=5 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
printf -- '- blocked-by: T1\n' > "$FX/.nao-fleet/tasks/T3-blocked/deps.md"
printf 'docs\n' > "$FX/.nao-fleet/tasks/T4-ready/workflow.txt"
cat > "$FX/.nao-fleet/tasks/T4-ready/kickoff.md" <<'EOF'
# 开工确认卡 · T4

| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | 就绪任务目标。 |
EOF
printf 'docs\n' > "$FX/.nao-fleet/tasks/T2-queue/workflow.txt"
printf '# kickoff\n' > "$FX/.nao-fleet/tasks/T2-queue/kickoff.md"
printf '# prd\n' > "$FX/.nao-fleet/tasks/T2-queue/prd.md"
printf '# qa\n' > "$FX/.nao-fleet/tasks/T2-queue/qa-verify.md"
printf 'feat\n' > "$FX/.nao-fleet/tasks/T0-old/workflow.txt"
printf '# kickoff\n' > "$FX/.nao-fleet/tasks/T0-old/kickoff.md"
printf '# prd\n' > "$FX/.nao-fleet/tasks/T0-old/prd.md"
printf '# qa\n' > "$FX/.nao-fleet/tasks/T0-old/qa-verify.md"
printf '# card\n' > "$FX/.agents/prompts/card.md"
printf '.nao-fleet/local/\n' > "$FX/.gitignore"

git -C "$FX" init -q || { t4_bad "夹具：git init 失败"; t4_exit; }
git -C "$FX" config user.email "t4@example.invalid"
git -C "$FX" config user.name "t4"
git -C "$FX" config core.autocrlf false
git -C "$FX" add . && git -C "$FX" commit -qm "chore: crlf task-layer fixture" || { t4_bad "夹具：初始提交失败"; t4_exit; }
git -C "$FX" branch -M main

run_fx_to() { # <prefix> <slug> [args...]
  local p="$1" slug="$2"; shift 2
  ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
      NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 \
      bash "$R/.agents/scripts/nao-fleet.sh" "$@" ) >"$LAB/$p-$slug.out" 2>"$LAB/$p-$slug.err"
  printf '%s\n' "$?" >"$LAB/$p-$slug.rc"
}

run_prompt_to() { # <prefix> —— 与 ensure --task 同源的 build_system_prompt 路径
  local p="$1"
  ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
    source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks-index.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/worktree.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/ensure.sh"
    p="$(build_system_prompt "$PWD/.agents/prompts/card.md" T1)" || exit $?
    cat "$p"; rm -f "$p"
  ' ) >"$LAB/$p-prompt.out" 2>"$LAB/$p-prompt.err"
  printf '%s\n' "$?" >"$LAB/$p-prompt.rc"
}

run_all() { # <prefix>
  local p="$1"
  run_fx_to "$p" status tasks status
  run_fx_to "$p" brief_T1 tasks brief T1
  run_fx_to "$p" brief_T4 tasks brief T4
  run_fx_to "$p" ready tasks ready
  run_fx_to "$p" ready_json tasks ready --json
  run_fx_to "$p" blocked tasks blocked
  run_fx_to "$p" memory_T1 tasks memory T1
  run_fx_to "$p" acc_T1 workbench acceptance T1
  run_fx_to "$p" acc_T0 workbench acceptance T0
  run_fx_to "$p" stale workbench stale
  run_fx_to "$p" draft_issue workbench draft issue T1
  run_fx_to "$p" release_prep workbench release prep T1
  run_fx_to "$p" check_v check -v
  run_prompt_to "$p"
}

# ============================================================ LF 基线
run_all lf
run_fx_to lf land tasks land T2

# ============================================================ 仅任务层文本转 CRLF 并提交（不污染真仓）
find "$FX/.nao-fleet" -type f -exec sed -i 's/$/\r/' {} +
CR_LINES="$(LC_ALL=C grep -c $'\r' "$FX/.nao-fleet/task-idx.md" 2>/dev/null || true)"
t4_assert_ge 1 "${CR_LINES:-0}" "夹具：task-idx.md 已转为 CRLF（含 CR 行数 ≥1）"
git -C "$FX" add .nao-fleet && git -C "$FX" commit -qm "chore: crlf task layer" || { t4_bad "夹具：CRLF 提交失败"; t4_exit; }
t4_assert_eq "" "$(git -C "$FX" status --porcelain)" "夹具：CRLF 转换后工作区干净"
rm -f "$FX/.nao-fleet/local/merge-queue.tsv"

# ============================================================ CRLF 运行
run_all crlf
run_fx_to crlf land tasks land T2
run_fx_to crlf land2 tasks land T2

assert_pair() { # <slug> <label>
  local slug="$1" label="$2"
  t4_assert_eq "$(cat "$LAB/lf-$slug.rc")" "$(cat "$LAB/crlf-$slug.rc")" "$label：LF/CRLF rc 一致"
  t4_assert_eq "$(cat "$LAB/lf-$slug.out")" "$(cat "$LAB/crlf-$slug.out")" "$label：LF/CRLF stdout 逐字一致"
  t4_assert_eq "$(cat "$LAB/lf-$slug.err")" "$(cat "$LAB/crlf-$slug.err")" "$label：LF/CRLF stderr 一致"
  t4_assert_not_contains "$(cat "$LAB/crlf-$slug.out")" $'\r' "$label：stdout 字段无 CR"
  t4_assert_not_contains "$(cat "$LAB/crlf-$slug.err")" $'\r' "$label：stderr 字段无 CR"
}

assert_pair status "AC1 tasks status"
assert_pair brief_T1 "AC1/AC2 tasks brief（workflow.txt CRLF）"
assert_pair brief_T4 "AC2 tasks brief（docs workflow CRLF）"
assert_pair ready "AC1/AC2 tasks ready"
assert_pair ready_json "AC2 tasks ready --json（workflow 字段）"
assert_pair blocked "AC2 tasks blocked（deps.md CRLF）"
assert_pair memory_T1 "AC2 tasks memory（brief.md CRLF）"
assert_pair acc_T1 "AC3 workbench acceptance（active + 任务目录内文件 CRLF）"
assert_pair acc_T0 "AC3 workbench acceptance（task-archive.md CRLF）"
assert_pair stale "AC3 workbench stale（task-idx/archive/workflow.txt CRLF）"
assert_pair draft_issue "AC3 workbench draft issue"
assert_pair release_prep "AC3 workbench release prep"
assert_pair check_v "AC3 check -v（快照探针）"
assert_pair prompt "AC2 ensure --task 同源 build_system_prompt"
assert_pair land "AC1 tasks land（task-idx.md CRLF）"

# ============================================================ 内容判据（CRLF 输出）
t4_assert_eq "0" "$(cat "$LAB/crlf-status.rc")" "AC1 status rc=0"
t4_assert_contains "$(cat "$LAB/crlf-status.out")" "T1 · 待验收 · rd-infra · — · feat/1-main" "AC1 status 识别 CRLF 索引字段"

t4_assert_eq "0" "$(cat "$LAB/crlf-brief_T1.rc")" "AC1/AC2 brief T1 rc=0"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "- 任务：T1 · 主任务标题" "AC1 brief 标题去 CR"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "- 目标：CRLF 夹具主任务目标。" "AC2 brief kickoff 目标去 CR"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "- 工作流：fix" "AC2 workflow.txt CRLF 类型识别正确"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "- 必交产物：kickoff.md / fix-note.md / qa-verify.md" "AC2 brief 模板与门禁段正常"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "- 门禁：repro · regression-test · check" "AC2 brief 门禁段正常"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "只读解析去 CR。" "AC2 brief.md CRLF 段解析正常"
t4_assert_contains "$(cat "$LAB/crlf-brief_T1.out")" "—（workflow: fix 无 prd.md）" "AC2 brief 验收标准段正常"
t4_assert_eq "0" "$(cat "$LAB/crlf-brief_T4.rc")" "AC2 brief T4 rc=0"
t4_assert_contains "$(cat "$LAB/crlf-brief_T4.out")" "- 工作流：docs" "AC2 workflow.txt CRLF 识别 docs"
t4_assert_contains "$(cat "$LAB/crlf-brief_T4.out")" "- 目标：就绪任务目标。" "AC2 kickoff 目标去 CR（另一任务）"

t4_assert_eq "0" "$(cat "$LAB/crlf-ready.rc")" "AC1 ready rc=0"
t4_assert_contains "$(cat "$LAB/crlf-ready.out")" "T4 · 就绪任务" "AC1 ready 识别就绪任务"
t4_assert_not_contains "$(cat "$LAB/crlf-ready.out")" "T3 · 阻塞任务" "AC2 ready 排除被依赖阻塞任务"
t4_assert_contains "$(cat "$LAB/crlf-ready_json.out")" '"workflow":"docs"' "AC2 ready --json workflow 字段来自 CRLF workflow.txt"
t4_assert_eq "0" "$(cat "$LAB/crlf-blocked.rc")" "AC2 blocked rc=0"
t4_assert_contains "$(cat "$LAB/crlf-blocked.out")" "T3 · 阻塞任务 · 待开工 · pm · 阻塞: T1(待验收)" "AC2 deps.md CRLF 阻塞关系解析正确"
t4_assert_eq "0" "$(cat "$LAB/crlf-memory_T1.rc")" "AC2 memory rc=0"
t4_assert_contains "$(cat "$LAB/crlf-memory_T1.out")" "只读解析去 CR。" "AC2 memory 读 CRLF brief.md"

t4_assert_eq "0" "$(cat "$LAB/crlf-acc_T1.rc")" "AC3 acceptance T1 rc=0"
t4_assert_not_contains "$(cat "$LAB/crlf-acc_T1.out")" "任务目录不存在" "AC3 CRLF 索引下 acceptance 不再报任务目录不存在"
t4_assert_contains "$(cat "$LAB/crlf-acc_T1.out")" "- AC1：CRLF 索引可读。" "AC3 acceptance 解析 CRLF prd.md 的 AC 去 CR"
t4_assert_contains "$(cat "$LAB/crlf-acc_T1.out")" "- AC2：字段无 CR。" "AC3 acceptance 解析 CRLF prd.md 的 AC 去 CR（第 2 条）"
t4_assert_contains "$(cat "$LAB/crlf-acc_T1.out")" "类型：fix" "AC3 acceptance 识别 CRLF workflow.txt"
t4_assert_eq "0" "$(cat "$LAB/crlf-acc_T0.rc")" "AC3 acceptance T0（归档）rc=0"
t4_assert_not_contains "$(cat "$LAB/crlf-acc_T0.out")" "任务目录不存在" "AC3 CRLF task-archive.md 可解析归档任务目录"
t4_assert_contains "$(cat "$LAB/crlf-acc_T0.out")" "类型：feat" "AC3 归档任务 workflow.txt CRLF 识别正常"

t4_assert_eq "0" "$(cat "$LAB/crlf-stale.rc")" "AC3 stale rc=0"
t4_assert_not_contains "$(cat "$LAB/crlf-stale.out")" "任务目录缺失" "AC3 CRLF 索引/归档下 stale 不误报任务目录缺失"
t4_assert_eq "0" "$(cat "$LAB/crlf-draft_issue.rc")" "AC3 draft issue rc=0"
t4_assert_contains "$(cat "$LAB/crlf-draft_issue.out")" "workflow：fix" "AC3 draft issue 识别 CRLF workflow.txt"
t4_assert_contains "$(cat "$LAB/crlf-draft_issue.out")" "- AC1–AC2" "AC3 draft issue 解析 CRLF prd.md AC 范围"
t4_assert_eq "0" "$(cat "$LAB/crlf-release_prep.rc")" "AC3 release prep rc=0"
t4_assert_not_contains "$(cat "$LAB/crlf-release_prep.out")" "任务目录不存在" "AC3 release prep 在 CRLF 索引下正常"

t4_assert_eq "0" "$(cat "$LAB/crlf-check_v.rc")" "AC3 check -v rc=0"
t4_assert_contains "$(cat "$LAB/crlf-check_v.out")" "有 4 个任务行，当前阶段已填" "AC3 check 快照探针识别 CRLF task-idx 的 Tasks/当前阶段"
t4_assert_contains "$(cat "$LAB/crlf-check_v.out")" "任务索引：task-idx.md 与目录/archive 一致" "AC3 check 任务索引校验 CRLF 通过"
t4_assert_not_contains "$(cat "$LAB/crlf-check_v.out")" "快照（warn-only" "AC3 CRLF 快照不缺当前阶段"

t4_assert_eq "0" "$(cat "$LAB/crlf-prompt.rc")" "AC2 build_system_prompt（ensure --task 同源）rc=0"
t4_assert_contains "$(cat "$LAB/crlf-prompt.out")" "## 任务上下文包" "AC2 ensure 同源上下文包生成成功"
t4_assert_contains "$(cat "$LAB/crlf-prompt.out")" "- 工作流：fix" "AC2 上下文包含 CRLF workflow 识别结果"
t4_assert_contains "$(cat "$LAB/crlf-prompt.out")" "- 目标：CRLF 夹具主任务目标。" "AC2 上下文包含目标去 CR"
t4_assert_contains "$(cat "$LAB/crlf-prompt.out")" "只读解析去 CR。" "AC2 上下文包含 brief 段"
t4_assert_contains "$(cat "$R/.agents/scripts/fleet/lib/ensure.sh")" 'host_system_prompt_file "$(host_default)" "$card" "$task" "$role_id"' \
  "AC2 ensure 把 task 传给 prompt 构建器（与 brief 同源）"

t4_assert_eq "0" "$(cat "$LAB/crlf-land.rc")" "AC1 tasks land CRLF rc=0"
t4_assert_contains "$(cat "$LAB/crlf-land.out")" "合并队列：T2 入队（第 1 位）" "AC1 land 在 CRLF task-idx 上正常入队"
t4_assert_eq "0" "$(cat "$LAB/crlf-land2.rc")" "AC1 tasks land 重跑幂等 rc=0"
t4_assert_contains "$(cat "$LAB/crlf-land2.out")" "已在队列（queued，幂等）" "AC1 land 重跑幂等输出"
t4_assert_eq "1" "$(grep -c . "$FX/.nao-fleet/local/merge-queue.tsv" 2>/dev/null || true)" "AC1 land 重跑不产生重复队列行"
t4_assert_not_contains "$(cat "$FX/.nao-fleet/local/merge-queue.tsv")" $'\r' "AC1 land 写出的队列文件为 LF（无 CR）"

# 只读自证：不写回 / 不转码磁盘文件
t4_assert_eq "" "$(git -C "$FX" status --porcelain)" "只读红线：全部命令跑完工作区仍干净（未改写任务层文件）"
for f in task-idx.md task-archive.md tasks/T1-main/workflow.txt tasks/T3-blocked/deps.md \
         tasks/T1-main/kickoff.md tasks/T1-main/brief.md tasks/T1-main/prd.md tasks/T1-main/qa-verify.md; do
  t4_assert_eq "1" "$(LC_ALL=C grep -q $'\r' "$FX/.nao-fleet/$f" && echo 1 || echo 0)" "不写回/不转码：$f 仍保留 CRLF"
done

# ============================================================ 变异/失败演练（去 CR 逻辑 ⇒ 夹具必红）
MUT="$LAB/mut"
t4_fleet_clone "$R/.agents/scripts" "$MUT" >/dev/null || { t4_bad "变异夹具：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "2" "$(grep -cF 'sub(/\r$/, "", $0)' "$MUT/fleet/lib/tasks-index.sh" || true)" \
  "变异锚点：tasks-index.sh 去 CR 行恰 2 处"
sed -i '/sub(\/\\r\$\/, "", \$0)/d; s/\\r//g' "$MUT/fleet/lib/tasks-index.sh"
t4_assert_eq "0" "$(grep -cF 'sub(/\r$/, "", $0)' "$MUT/fleet/lib/tasks-index.sh" || true)" \
  "变异②：已删去 CR 行"

MUT_BRIEF="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
  "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  bash "$MUT/nao-fleet.sh" tasks brief T1 2>&1 )"; MUT_BRIEF_RC=$?
t4_assert_ne "0" "$MUT_BRIEF_RC" "变异①：去掉去 CR 逻辑 ⇒ CRLF brief 必红（rc≠0）"
t4_assert_contains "$MUT_BRIEF" "任务目录不存在" "变异①：复现原缺陷「任务目录不存在」"
MUT_ACC="$( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
  "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 \
  bash "$MUT/nao-fleet.sh" workbench acceptance T1 2>&1 )"; MUT_ACC_RC=$?
t4_assert_eq "0" "$MUT_ACC_RC" "变异②：去掉去 CR 逻辑 ⇒ acceptance 仍降级 rc=0"
t4_assert_contains "$MUT_ACC" "任务目录不存在" "变异②：acceptance 复现原缺陷「任务目录不存在」"

t4_exit
