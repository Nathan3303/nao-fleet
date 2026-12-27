#!/usr/bin/env bash
# 用例 96 —— T703：workbench draft（立项/开工卡/派单只读草稿）+ 发布 prep 防呆提示
#
# 断言分组（作用域写在标签里）：
#   AC1（主路径）：夹具任务（prd.md 含 TL;DR / AC1–AC3 / MoSCoW = Must / kickoff.md / 分支）
#                 ⇒ draft issue 输出摘要+AC 编号范围+优先级+PRD 指针；draft kickoff 10 字段逐字齐；
#                 draft dispatch 输出派单头、三段字段名逐字、三身份字段、省 token 行、固定末句；
#                 rc=0、stderr 空、连跑两次逐字一致。
#   AC2（异常）：缺任务目录 / 缺 prd.md ⇒ 三种草稿均输出骨架/占位（含「未找到 prd.md」）且 rc=0、
#                 不编造夹具内容；缺角色 / 缺任务号 / 未知 draft 子模式 / 多余参数 ⇒ stderr 提示 + rc=2。
#   AC3（边界）：仓根 package.json 含 prepack 且缺 node_modules/.bin/tsc ⇒ release prep 输出恰 1 行
#                 提示（npm ci / --ignore-scripts，不改 rc=0、不写成通过/失败项）、5 节仍齐；
#                 有 tsc 或非 prepack ⇒ 不出提示；nao-fleet-release/SKILL.md 含对应说明。
#   AC4（负向闭环）：三 draft 运行前后 git status --porcelain 为空且不变；假 gh/intercom 桩零命中；
#                 输出不写成已发送/已创建/已写入；变异自证（缺字段或写成已发送 ⇒ 契约校验必红）。
#   AC5（设计一致性）：workbench -h 可见 draft 用法（≤20 行由 62 另钉）；05-task-runtime / README 同步；
#                 既有 prep 5 节语义不变（94/95 覆盖 acceptance/stale/verify 输出）。
#
# 夹具：纯文件系统临时 git 仓；PATH 前缀假 gh/intercom 记录桩；NAO_WORKBENCH_OFFLINE=1；零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
t4_require_cmd git
t4_require_cmd node

R="$T4_ROOT"
FLEET="$R/.agents/scripts/nao-fleet.sh"
t4_assert_file "$FLEET" "前置：被测入口存在"

LAB="$T4_CACHE_DIR/lab96-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

SPY_BIN="$LAB/bin-spy"
SPY_LOG="$LAB/spy.log"
mkdir -p "$SPY_BIN"
for tool in gh intercom; do
  cat > "$SPY_BIN/$tool" <<EOF
#!/usr/bin/env bash
printf '%s %s\n' "$tool" "\$*" >> "$SPY_LOG"
exit 1
EOF
  chmod +x "$SPY_BIN/$tool"
done
spy_count() {
  if [ -f "$SPY_LOG" ]; then grep -c . "$SPY_LOG" || true; else printf '0\n'; fi
}

WB_RC=0; WB_OUT=""; WB_ERR=""
run_wb() { # <repo> [workbench 参数...]
  local repo="$1"; shift
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
      NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$SPY_BIN:$PATH" \
      bash "$FLEET" workbench "$@" ) >"$of" 2>"$ef"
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

FIXED_TAIL='回执必须经 intercom 发到本会话；写在自己会话里的文字我看不到。'
KICKOFF_FIELDS=('任务号' '目标（一句话）' '角色链' 'AC 指针' '门禁' '红线' '待澄清 / 待拍' '设计类' '发布节奏' '用户确认结论')
assert_kickoff_fields() { # <文本> <标签前缀>
  local txt="$1" tag="$2" f
  t4_assert_contains "$txt" '| 字段 | 内容 |' "$tag：表头逐字 | 字段 | 内容 |"
  for f in "${KICKOFF_FIELDS[@]}"; do
    t4_assert_contains "$txt" "| $f |" "$tag：10 字段逐字可见：$f"
  done
  t4_assert_contains "$txt" '<待填>' "$tag：含 <待填> 占位"
}

draft_dispatch_violations() { # <派单草稿文本> → 违背契约项（空 = 合格）
  local out="$1" bad="" tok
  for tok in '数据通道：' '各态断言：' '作用域+变异：' '可否：' '范围外（未做）：' '发现：' '省 token：' '[T900] 派单 · rd-infra · 回执 done(lite)'; do
    if ! printf '%s\n' "$out" | grep -qF -- "$tok"; then bad+="缺 $tok; "; fi
  done
  if ! printf '%s\n' "$out" | grep -qF "$FIXED_TAIL"; then bad+="缺固定末句; "; fi
  if printf '%s\n' "$out" | grep -qF '已发送'; then bad+="写成已发送; "; fi
  if printf '%s\n' "$out" | grep -qF '已创建'; then bad+="写成已创建; "; fi
  printf '%s' "$bad"
}

# ============================================================ AC1 主路径（三草稿）
REPO="$LAB/repo-draft"
init_repo "$REPO"
git -C "$REPO" checkout -q -b feat/900-draft
mkdir -p "$REPO/.nao-fleet/tasks/T900-demo" "$REPO/.nao-fleet/tasks/T902-noprd"
cat > "$REPO/.nao-fleet/tasks/T900-demo/prd.md" <<'MD'
# PRD · 草稿夹具

- 任务：T900 · 类型：feat

## TL;DR

- 做什么：给夹具加草稿命令
- 给谁：PM

## 七、AC

- **AC1**：草稿输出字段齐全
- **AC2**：缺数据占位且 rc=0
- **AC3**：只读不写盘

## 优先级

MoSCoW = Must
MD
cat > "$REPO/.nao-fleet/tasks/T900-demo/kickoff.md" <<'MD'
# 开工确认卡 · T900
MD
printf '# 无 prd 夹具\n' > "$REPO/.nao-fleet/tasks/T902-noprd/kickoff.md"
git -C "$REPO" add -A
git -C "$REPO" commit -qm "feat(900): draft 夹具"
SNAP_REPO="$(git -C "$REPO" status --porcelain)"
t4_assert_eq "" "$SNAP_REPO" "AC1 前置：夹具工作区干净"

# ---- issue ----
run_wb "$REPO" draft issue T900
t4_assert_eq "0" "$WB_RC" "AC1 draft issue T900 rc=0"
t4_assert_eq "" "$WB_ERR" "AC1 draft issue stderr 空"
t4_assert_contains "$WB_OUT" "Issue 草稿 · T900" "AC1 issue 草稿头含任务号"
t4_assert_contains "$WB_OUT" "做什么：给夹具加草稿命令" "AC1 issue 摘要来自 prd.md TL;DR"
t4_assert_contains "$WB_OUT" "- AC1–AC3" "AC1 issue 含 AC 编号范围"
t4_assert_contains "$WB_OUT" "- Must" "AC1 issue 含优先级"
t4_assert_contains "$WB_OUT" ".nao-fleet/tasks/T900-demo/prd.md" "AC1 issue 含 PRD 路径指针"
t4_assert_not_contains "$WB_OUT" "已创建" "AC4 issue 不写成已创建"
t4_assert_not_contains "$WB_OUT" "已发送" "AC4 issue 不写成已发送"
t4_assert_eq "$SNAP_REPO" "$(git -C "$REPO" status --porcelain)" "AC4 issue 只读：git status 不变"
t4_assert_eq "0" "$(spy_count)" "AC4 issue 不调用 gh/intercom"
ISSUE_RUN1="$WB_OUT"
run_wb "$REPO" draft issue T900
t4_assert_eq "$ISSUE_RUN1" "$WB_OUT" "AC1 issue 连跑两次逐字一致（确定性）"

# ---- kickoff ----
run_wb "$REPO" draft kickoff T900
t4_assert_eq "0" "$WB_RC" "AC1 draft kickoff T900 rc=0"
t4_assert_eq "" "$WB_ERR" "AC1 draft kickoff stderr 空"
assert_kickoff_fields "$WB_OUT" "AC1 kickoff"
t4_assert_contains "$WB_OUT" "| 任务号 | T900 |" "AC1 kickoff 任务号取入参"
t4_assert_contains "$WB_OUT" "| AC 指针 | .nao-fleet/tasks/T900-demo/prd.md §七（AC1–AC3） |" "AC1 kickoff AC 指针取 PRD 与 AC 范围"
t4_assert_not_contains "$WB_OUT" "已写入" "AC4 kickoff 不写成已写入文件"
t4_assert_not_contains "$WB_OUT" "已创建" "AC4 kickoff 不写成已创建"
t4_assert_eq "$SNAP_REPO" "$(git -C "$REPO" status --porcelain)" "AC4 kickoff 只读：git status 不变"
t4_assert_eq "0" "$(spy_count)" "AC4 kickoff 不调用 gh/intercom"
KICKOFF_RUN1="$WB_OUT"
run_wb "$REPO" draft kickoff T900
t4_assert_eq "$KICKOFF_RUN1" "$WB_OUT" "AC1 kickoff 连跑两次逐字一致（确定性）"

# ---- dispatch ----
run_wb "$REPO" draft dispatch T900 rd-infra
t4_assert_eq "0" "$WB_RC" "AC1 draft dispatch T900 rd-infra rc=0"
t4_assert_eq "" "$WB_ERR" "AC1 draft dispatch stderr 空"
t4_assert_contains "$WB_OUT" "[T900] 派单 · rd-infra · 回执 done(lite)" "AC1 dispatch 派单头逐字"
t4_assert_contains "$WB_OUT" "PRD：.nao-fleet/tasks/T900-demo/prd.md" "AC1 dispatch 含 PRD 指针"
t4_assert_contains "$WB_OUT" "开工卡：.nao-fleet/tasks/T900-demo/kickoff.md" "AC1 dispatch 含开工卡指针"
t4_assert_contains "$WB_OUT" "分支：feat/900-draft" "AC1 dispatch 含分支"
t4_assert_contains "$WB_OUT" "AC：AC1–AC3" "AC1 dispatch 含 AC 范围"
for seg in '数据通道：' '各态断言：' '作用域+变异：'; do
  t4_assert_contains "$WB_OUT" "$seg" "AC1 dispatch 三段字段名逐字：$seg"
done
for idf in '可否：' '范围外（未做）：' '发现：'; do
  t4_assert_contains "$WB_OUT" "$idf" "AC1 dispatch 三身份字段：$idf"
done
t4_assert_contains "$WB_OUT" "省 token：" "AC1 dispatch 含省 token 行"
t4_assert_eq "$FIXED_TAIL" "$(printf '%s\n' "$WB_OUT" | tail -1)" "AC1 dispatch 固定末句逐字且在末行"
t4_assert_eq "" "$(draft_dispatch_violations "$WB_OUT")" "AC1 dispatch 契约校验全过"
t4_assert_not_contains "$WB_OUT" "已发送" "AC4 dispatch 不写成已发送"
t4_assert_not_contains "$WB_OUT" "已创建" "AC4 dispatch 不写成已创建"
t4_assert_eq "$SNAP_REPO" "$(git -C "$REPO" status --porcelain)" "AC4 dispatch 只读：git status 不变"
t4_assert_eq "0" "$(spy_count)" "AC4 dispatch 不调用 gh/intercom"
DISPATCH_RUN1="$WB_OUT"
run_wb "$REPO" draft dispatch T900 rd-infra
t4_assert_eq "$DISPATCH_RUN1" "$WB_OUT" "AC1 dispatch 连跑两次逐字一致（确定性）"

# ============================================================ AC2 异常（缺数据占位 / 用法错 rc=2）
# 缺任务目录
run_wb "$REPO" draft issue T999-nope
t4_assert_eq "0" "$WB_RC" "AC2 缺任务目录 issue rc=0"
t4_assert_eq "" "$WB_ERR" "AC2 缺任务目录 issue stderr 空"
t4_assert_contains "$WB_OUT" "未找到 prd.md" "AC2 缺任务目录 issue 输出占位说明"
t4_assert_not_contains "$WB_OUT" "做什么：给夹具加草稿命令" "AC2 缺任务目录不编造夹具摘要"
run_wb "$REPO" draft kickoff T999-nope
t4_assert_eq "0" "$WB_RC" "AC2 缺任务目录 kickoff rc=0"
assert_kickoff_fields "$WB_OUT" "AC2 缺任务目录 kickoff"
t4_assert_contains "$WB_OUT" "未找到 prd.md" "AC2 缺任务目录 kickoff 输出占位说明"
run_wb "$REPO" draft dispatch T999-nope rd-infra
t4_assert_eq "0" "$WB_RC" "AC2 缺任务目录 dispatch rc=0"
t4_assert_contains "$WB_OUT" "未找到 prd.md" "AC2 缺任务目录 dispatch 输出占位说明"
t4_assert_eq "$FIXED_TAIL" "$(printf '%s\n' "$WB_OUT" | tail -1)" "AC2 缺任务目录 dispatch 仍带固定末句"
for seg in '数据通道：' '各态断言：' '作用域+变异：'; do
  t4_assert_contains "$WB_OUT" "$seg" "AC2 缺任务目录 dispatch 骨架字段：$seg"
done

# 任务目录存在但缺 prd.md
run_wb "$REPO" draft issue T902
t4_assert_eq "0" "$WB_RC" "AC2 缺 prd.md issue rc=0"
t4_assert_contains "$WB_OUT" "未找到 prd.md" "AC2 缺 prd.md issue 输出占位说明"
t4_assert_not_contains "$WB_OUT" "做什么：给夹具加草稿命令" "AC2 缺 prd.md 不编造摘要"
run_wb "$REPO" draft kickoff T902
t4_assert_eq "0" "$WB_RC" "AC2 缺 prd.md kickoff rc=0"
assert_kickoff_fields "$WB_OUT" "AC2 缺 prd.md kickoff"
t4_assert_contains "$WB_OUT" "未找到 prd.md" "AC2 缺 prd.md kickoff 输出占位说明"
run_wb "$REPO" draft dispatch T902 rd-infra
t4_assert_eq "0" "$WB_RC" "AC2 缺 prd.md dispatch rc=0"
t4_assert_contains "$WB_OUT" "未找到 prd.md" "AC2 缺 prd.md dispatch 输出占位说明"

# 用法错 rc=2 + stderr
run_wb "$REPO" draft dispatch T900
t4_assert_eq "2" "$WB_RC" "AC2 draft dispatch 缺角色 rc=2"
t4_assert_contains "$WB_ERR" "需要角色" "AC2 draft dispatch 缺角色 stderr 提示"
t4_assert_eq "" "$WB_OUT" "AC2 draft dispatch 缺角色 stdout 空"
run_wb "$REPO" draft bogus T900
t4_assert_eq "2" "$WB_RC" "AC2 draft 未知子模式 rc=2"
t4_assert_contains "$WB_ERR" "未知 workbench draft 子模式" "AC2 draft 未知子模式 stderr 点名"
run_wb "$REPO" draft issue
t4_assert_eq "2" "$WB_RC" "AC2 draft issue 缺任务号 rc=2"
t4_assert_contains "$WB_ERR" "需要任务号" "AC2 draft issue 缺任务号 stderr 提示"
run_wb "$REPO" draft
t4_assert_eq "2" "$WB_RC" "AC2 draft 缺子模式 rc=2"
t4_assert_contains "$WB_ERR" "需要子模式" "AC2 draft 缺子模式 stderr 提示"
run_wb "$REPO" draft issue T900 extra
t4_assert_eq "2" "$WB_RC" "AC2 draft issue 多余参数 rc=2"
t4_assert_contains "$WB_ERR" "只接受一个任务号" "AC2 draft issue 多余参数 stderr 提示"
t4_assert_eq "$SNAP_REPO" "$(git -C "$REPO" status --porcelain)" "AC4 异常态前后工作区仍不变"
t4_assert_eq "0" "$(spy_count)" "AC4 异常态也不调用 gh/intercom"

# ============================================================ T705 workflow 契约（draft）
REPO_WFD="$LAB/repo-draft-wf"
init_repo "$REPO_WFD"
git -C "$REPO_WFD" checkout -q -b feat/905-wf
mkdir -p "$REPO_WFD/.nao-fleet/tasks/T905-wf" "$REPO_WFD/.nao-fleet/tasks/T906-unk"
printf 'feat\n' > "$REPO_WFD/.nao-fleet/tasks/T905-wf/workflow.txt"
cat > "$REPO_WFD/.nao-fleet/tasks/T905-wf/prd.md" <<'MD'
# PRD · workflow 草稿夹具

## 七、AC

- **AC1**：draft 带 workflow 契约
MD
printf '# 开工确认卡 · T905\n' > "$REPO_WFD/.nao-fleet/tasks/T905-wf/kickoff.md"
printf 'nope\n' > "$REPO_WFD/.nao-fleet/tasks/T906-unk/workflow.txt"
printf '# PRD · 未知 workflow 夹具\n\n- **AC1**：未知类型标未核\n' > "$REPO_WFD/.nao-fleet/tasks/T906-unk/prd.md"
printf '# 开工确认卡 · T906\n' > "$REPO_WFD/.nao-fleet/tasks/T906-unk/kickoff.md"
git -C "$REPO_WFD" add -A
git -C "$REPO_WFD" commit -qm "feat(905): workflow 草稿夹具"
SNAP_WFD="$(git -C "$REPO_WFD" status --porcelain)"

run_wb "$REPO_WFD" draft kickoff T905
t4_assert_eq "0" "$WB_RC" "T705 draft kickoff 声明类型 rc=0"
t4_assert_eq "" "$WB_ERR" "T705 draft kickoff 声明类型 stderr 空"
assert_kickoff_fields "$WB_OUT" "T705 draft kickoff 声明类型"
t4_assert_contains "$WB_OUT" "workflow：feat（必需产物：kickoff.md, prd.md, qa-verify.md；gates：qa-verify.md, check）" \
  "T705 draft kickoff 输出 workflow 类型与 artifacts/gates 提示"
t4_assert_contains "$WB_OUT" "| 任务号 | T905 |" "T705 draft kickoff 既有字段不回归"
t4_assert_eq "$SNAP_WFD" "$(git -C "$REPO_WFD" status --porcelain)" "T705 draft kickoff 只读"
t4_assert_eq "0" "$(spy_count)" "T705 draft kickoff 不调用 gh/intercom"
KICK_WF_RUN1="$WB_OUT"
run_wb "$REPO_WFD" draft kickoff T905
t4_assert_eq "$KICK_WF_RUN1" "$WB_OUT" "T705 draft kickoff 连跑两次一致（确定性）"

run_wb "$REPO_WFD" draft issue T905
t4_assert_eq "0" "$WB_RC" "T705 draft issue 声明类型 rc=0"
t4_assert_contains "$WB_OUT" "workflow：feat（必需产物：kickoff.md, prd.md, qa-verify.md；gates：qa-verify.md, check）" \
  "T705 draft issue 输出 workflow 契约提示"
t4_assert_contains "$WB_OUT" "## 摘要（TL;DR）" "T705 draft issue 既有节不回归"

run_wb "$REPO_WFD" draft dispatch T905 rd-infra
t4_assert_eq "0" "$WB_RC" "T705 draft dispatch 声明类型 rc=0"
t4_assert_contains "$WB_OUT" "workflow：feat（必需产物：kickoff.md, prd.md, qa-verify.md；gates：qa-verify.md, check）" \
  "T705 draft dispatch 输出 workflow 契约提示"
t4_assert_eq "$FIXED_TAIL" "$(printf '%s\n' "$WB_OUT" | tail -1)" "T705 draft dispatch 固定末句仍在末行"
t4_assert_contains "$WB_OUT" "[T905] 派单 · rd-infra · 回执 done(lite)" "T705 draft dispatch 既有派单头不回归"
for seg in '数据通道：' '各态断言：' '作用域+变异：'; do
  t4_assert_contains "$WB_OUT" "$seg" "T705 draft dispatch 既有三段字段不回归：$seg"
done

# 未声明：维持原样，不误报 workflow 行
run_wb "$REPO_WFD" draft kickoff T904-none
t4_assert_eq "0" "$WB_RC" "T705 draft 未声明 kickoff rc=0"
t4_assert_not_contains "$WB_OUT" "workflow：" "T705 draft 未声明不输出 workflow 行"
assert_kickoff_fields "$WB_OUT" "T705 draft 未声明 kickoff"
run_wb "$REPO" draft kickoff T900
t4_assert_not_contains "$WB_OUT" "workflow：" "T705 draft 未声明（已有夹具）不误报"

# 未知类型：标未核并点名，不写成通过
run_wb "$REPO_WFD" draft kickoff T906
t4_assert_eq "0" "$WB_RC" "T705 draft 未知类型 kickoff rc=0"
t4_assert_contains "$WB_OUT" "workflow：未核（未知 workflow 类型：nope）" "T705 draft 未知类型标未核"
t4_assert_eq "" "$(unknown_claimed "$WB_OUT")" "T705 draft 未知类型未核不写成 ✅/通过"
run_wb "$REPO_WFD" draft issue T906
t4_assert_contains "$WB_OUT" "workflow：未核（未知 workflow 类型：nope）" "T705 draft issue 未知类型标未核"
run_wb "$REPO_WFD" draft dispatch T906 rd-infra
t4_assert_contains "$WB_OUT" "workflow：未核（未知 workflow 类型：nope）" "T705 draft dispatch 未知类型标未核"

t4_assert_eq "$SNAP_WFD" "$(git -C "$REPO_WFD" status --porcelain)" "T705 draft 全态只读：git status 不变"
t4_assert_eq "0" "$(spy_count)" "T705 draft 全态不调用 gh/intercom"

# 变异自证：draft 去掉 workflow 行 ⇒ 断言必红
MUT_DRAFT="$LAB/mut-draft-wf-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_DRAFT" >/dev/null || { t4_bad "T705 draft 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/workflow：/工作流：/g' "$MUT_DRAFT/fleet/lib/workbench.sh"
MUT_OUT="$( cd "$REPO_WFD" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$SPY_BIN:$PATH" \
  bash "$MUT_DRAFT/nao-fleet.sh" workbench draft kickoff T905 2>/dev/null )"
t4_assert_not_contains "$MUT_OUT" "workflow：feat（" "T705 变异自证：draft workflow 行丢失 ⇒ 断言必红"

# ============================================================ AC3 发布 prep 防呆提示（两态 + 非 prepack）
REPO_PREP="$LAB/repo-prep"
init_repo "$REPO_PREP"
git -C "$REPO_PREP" checkout -q -b feat/901-rel
mkdir -p "$REPO_PREP/.nao-fleet/tasks/T901-rel"
cat > "$REPO_PREP/package.json" <<'JSON'
{"name":"demo-pkg","version":"0.1.0","scripts":{"prepack":"npm run test:agents"}}
JSON
cat > "$REPO_PREP/.nao-fleet/tasks/T901-rel/prd.md" <<'MD'
# PRD · prep 夹具

## 七、AC

- **AC1**：prep 提示夹具
MD
printf '# kickoff\n' > "$REPO_PREP/.nao-fleet/tasks/T901-rel/kickoff.md"
git -C "$REPO_PREP" add -A
git -C "$REPO_PREP" commit -qm "feat(901): prep 夹具"
SNAP_PREP="$(git -C "$REPO_PREP" status --porcelain)"

run_wb "$REPO_PREP" release prep T901
t4_assert_eq "0" "$WB_RC" "AC3 缺 tsc 时 prep rc=0（提示不改 rc）"
t4_assert_eq "" "$WB_ERR" "AC3 缺 tsc 时 prep stderr 空"
for sec in "发版说明" "版本一致性" "PR 检查" "门禁数字" "归档·工作区"; do
  t4_assert_contains "$WB_OUT" "== $sec ==" "AC3 缺 tsc 时 prep 仍输出 5 节：$sec"
done
t4_assert_eq "1" "$(printf '%s\n' "$WB_OUT" | grep -c '^提示：' || true)" "AC3 缺 tsc 且 prepack ⇒ 恰 1 行提示"
HINT_LINE="$(printf '%s\n' "$WB_OUT" | grep '^提示：' || true)"
t4_assert_contains "$HINT_LINE" "npm ci" "AC3 提示含先 npm ci"
t4_assert_contains "$HINT_LINE" "--ignore-scripts" "AC3 提示含 --ignore-scripts"
t4_assert_not_contains "$HINT_LINE" "通过" "AC3 提示不写成通过项"
t4_assert_not_contains "$HINT_LINE" "失败" "AC3 提示不写成失败项"
t4_assert_eq "$SNAP_PREP" "$(git -C "$REPO_PREP" status --porcelain)" "AC3 prep 只读：git status 不变"
t4_assert_eq "0" "$(spy_count)" "AC3 prep 离线不调用 gh/intercom"
PREP_RUN1="$WB_OUT"
run_wb "$REPO_PREP" release prep T901
t4_assert_eq "$PREP_RUN1" "$WB_OUT" "AC3 prep 连跑两次逐字一致（确定性）"

# 有 tsc ⇒ 不出提示
mkdir -p "$REPO_PREP/node_modules/.bin"
: > "$REPO_PREP/node_modules/.bin/tsc"
run_wb "$REPO_PREP" release prep T901
t4_assert_eq "0" "$WB_RC" "AC3 有 tsc 时 prep rc=0"
t4_assert_not_contains "$WB_OUT" "提示：" "AC3 有 node_modules/.bin/tsc ⇒ 不出发布提示"
t4_assert_not_contains "$WB_OUT" "npm ci" "AC3 有 tsc 时无 npm ci 提示"

# 非 prepack（有 package.json 但无 prepack 脚本）⇒ 不出提示
REPO_NOPREP="$LAB/repo-noprep"
init_repo "$REPO_NOPREP"
mkdir -p "$REPO_NOPREP/.nao-fleet/tasks/T903-rel"
cat > "$REPO_NOPREP/package.json" <<'JSON'
{"name":"demo-pkg","version":"0.1.0","scripts":{"test":"echo ok"}}
JSON
printf '# PRD\n\n## 七、AC\n\n- **AC1**：无 prepack\n' > "$REPO_NOPREP/.nao-fleet/tasks/T903-rel/prd.md"
git -C "$REPO_NOPREP" add -A
git -C "$REPO_NOPREP" commit -qm "feat(903): 无 prepack 夹具"
run_wb "$REPO_NOPREP" release prep T903
t4_assert_eq "0" "$WB_RC" "AC3 非 prepack prep rc=0"
t4_assert_not_contains "$WB_OUT" "提示：" "AC3 非 prepack ⇒ 不出发布提示"

# release skill 文档同步
REL_SKILL="$R/.agents/skills/nao-fleet-release/SKILL.md"
t4_assert_contains "$(cat "$REL_SKILL")" "npm ci" "AC3 release SKILL 含先 npm ci 说明"
t4_assert_contains "$(cat "$REL_SKILL")" "--ignore-scripts" "AC3 release SKILL 含 --ignore-scripts 说明"
t4_assert_contains "$(cat "$REL_SKILL")" "node_modules/.bin/tsc" "AC3 release SKILL 点名缺 tsc 原因"

# ============================================================ AC4 变异自证（缺字段/写成已发送必红）
MUT_SCRIPTS="$LAB/mut-scripts"
t4_fleet_clone "$R/.agents/scripts" "$MUT_SCRIPTS" >/dev/null || { t4_bad "AC4 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/数据通道：<待填>/已发送/' "$MUT_SCRIPTS/fleet/lib/workbench.sh"
MUT_OUT="$( cd "$REPO" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_SCRIPTS/nao-fleet.sh" workbench draft dispatch T900 rd-infra 2>/dev/null )"
MUT_BAD="$(draft_dispatch_violations "$MUT_OUT")"
t4_assert_ne "" "$MUT_BAD" "AC4 变异自证：删「数据通道：」并写成已发送 ⇒ 契约校验必红"
t4_assert_contains "$MUT_BAD" "缺 数据通道：" "AC4 变异自证：点名缺三段字段"
t4_assert_contains "$MUT_BAD" "写成已发送" "AC4 变异自证：点名写成已发送"

# ============================================================ T707 AC1/AC2/AC4 brief 产物按 workflow artifacts
REPO_BF="$LAB/repo-brief-wf"
init_repo "$REPO_BF"
for t in T970-chore T971-docs T972-feat-noprd T973-feat-noac T974-none-noprd T975-unknown-noprd T976-none-ok T977-feat-ok T978-chore-noqa; do
  mkdir -p "$REPO_BF/.nao-fleet/tasks/$t"
done
cat > "$REPO_BF/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T970 · chore 无 prd 夹具 · 进行中 · pm · feat/970-brief · tasks/T970-chore/
- T971 · docs 无 prd 夹具 · 进行中 · pm · feat/970-brief · tasks/T971-docs/
- T972 · feat 缺 prd 夹具 · 进行中 · pm · feat/970-brief · tasks/T972-feat-noprd/
- T973 · feat 缺 AC 夹具 · 进行中 · pm · feat/970-brief · tasks/T973-feat-noac/
- T974 · 未声明缺 prd 夹具 · 进行中 · pm · feat/970-brief · tasks/T974-none-noprd/
- T975 · 未知类型缺 prd 夹具 · 进行中 · pm · feat/970-brief · tasks/T975-unknown-noprd/
- T976 · 未声明完整夹具 · 进行中 · pm · feat/970-brief · tasks/T976-none-ok/
- T977 · feat 完整夹具 · 进行中 · pm · feat/970-brief · tasks/T977-feat-ok/
- T978 · chore 缺 qa-verify 夹具 · 进行中 · pm · feat/970-brief · tasks/T978-chore-noqa/

## Epics

## Discussions
EOF
printf '# 已完成任务/Epic/讨论索引（layout 1）\n\n> 一行一条；正文留在原目录，不复制。\n' > "$REPO_BF/.nao-fleet/task-archive.md"
mk_brief_kickoff() { printf '# 开工确认卡 · %s\n\n| 字段 | 内容 |\n| :--- | :--- |\n| 目标（一句话） | %s |\n' "$1" "$2" > "$REPO_BF/.nao-fleet/tasks/$3/kickoff.md"; }
printf 'chore\n' > "$REPO_BF/.nao-fleet/tasks/T970-chore/workflow.txt"
mk_brief_kickoff T970 'chore 任务无 prd 仍可 brief' T970-chore
printf 'docs\n' > "$REPO_BF/.nao-fleet/tasks/T971-docs/workflow.txt"
mk_brief_kickoff T971 'docs 任务无 prd 仍可 brief' T971-docs
printf 'feat\n' > "$REPO_BF/.nao-fleet/tasks/T972-feat-noprd/workflow.txt"
mk_brief_kickoff T972 'feat 缺 prd 必报错' T972-feat-noprd
printf 'feat\n' > "$REPO_BF/.nao-fleet/tasks/T973-feat-noac/workflow.txt"
mk_brief_kickoff T973 'feat 缺 AC 必报错' T973-feat-noac
printf '# PRD · T973\n\n- **做什么**：missing AC\n' > "$REPO_BF/.nao-fleet/tasks/T973-feat-noac/prd.md"
mk_brief_kickoff T974 '未声明 workflow 缺 prd 保持旧口径' T974-none-noprd
printf '# QA\n' > "$REPO_BF/.nao-fleet/tasks/T974-none-noprd/qa-verify.md"
printf 'bogus\n' > "$REPO_BF/.nao-fleet/tasks/T975-unknown-noprd/workflow.txt"
mk_brief_kickoff T975 '未知 workflow 缺 prd 保持旧口径' T975-unknown-noprd
printf '# QA\n' > "$REPO_BF/.nao-fleet/tasks/T975-unknown-noprd/qa-verify.md"
mk_brief_kickoff T976 '未声明 workflow 完整任务' T976-none-ok
cat > "$REPO_BF/.nao-fleet/tasks/T976-none-ok/prd.md" <<'MD'
# PRD · T976

- **做什么**：旧口径仍可解析。

## 七、AC

- **AC1**：无 workflow 仍要求 prd + AC
MD
printf 'feat\n' > "$REPO_BF/.nao-fleet/tasks/T977-feat-ok/workflow.txt"
mk_brief_kickoff T977 'feat 完整任务可 brief' T977-feat-ok
cat > "$REPO_BF/.nao-fleet/tasks/T977-feat-ok/prd.md" <<'MD'
# PRD · T977

- **做什么**：feat 完整仍可解析。

## 七、AC

- **AC1**：feat 要求 prd + AC
MD
printf 'chore\n' > "$REPO_BF/.nao-fleet/tasks/T978-chore-noqa/workflow.txt"
mk_brief_kickoff T978 'chore 缺 qa-verify 不归 brief' T978-chore-noqa
git -C "$REPO_BF" add -A
git -C "$REPO_BF" commit -qm "feat(970): T707 brief workflow 夹具"
git -C "$REPO_BF" update-ref refs/remotes/origin/feat/970-brief HEAD
git -C "$REPO_BF" update-ref refs/remotes/origin/main refs/heads/main
SNAP_BF_BEFORE="$(git -C "$REPO_BF" status --porcelain)"

BR_RC=0; BR_OUT=""
run_brief() { # <任务号>
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$REPO_BF" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" \
      bash "$R/.agents/scripts/nao-fleet.sh" tasks brief "$1" ) >"$of" 2>"$ef"
  BR_RC=$?; BR_OUT="$(cat "$of" 2>/dev/null; cat "$ef" 2>/dev/null)"
  rm -f "$of" "$ef"
}

run_brief T970
t4_assert_eq "0" "$BR_RC" "T707 AC1 chore 无 prd brief rc=0"
t4_assert_contains "$BR_OUT" "## 验收标准" "T707 AC1 chore 生成上下文包"
t4_assert_contains "$BR_OUT" "—（workflow: chore 无 prd.md）" "T707 AC1 chore AC 显示无 prd 说明"
t4_assert_contains "$BR_OUT" "- 文档：kickoff.md" "T707 AC1 chore 文档清单只列启动期必需产物"
t4_assert_not_contains "$BR_OUT" "缺必需文件" "T707 AC1 chore 不报缺必需文件"
t4_assert_not_contains "$BR_OUT" "缺字段: AC" "T707 AC1 chore 不报缺 AC"
run_brief T971
t4_assert_eq "0" "$BR_RC" "T707 AC1 docs 无 prd 仍可 brief rc=0"
t4_assert_contains "$BR_OUT" "—（workflow: docs 无 prd.md）" "T707 AC1 docs AC 显示无 prd 说明"
run_brief T978
t4_assert_eq "0" "$BR_RC" "T707 AC1 chore 缺 qa-verify brief 仍 rc=0（完成期产物不归 brief）"
t4_assert_not_contains "$BR_OUT" "缺必需文件" "T707 AC1 chore 缺 qa-verify brief 不报错"

run_brief T972
t4_assert_ne "0" "$BR_RC" "T707 AC2 feat 缺 prd rc≠0"
t4_assert_contains "$BR_OUT" "缺必需文件: prd.md" "T707 AC2 feat 缺 prd 点名"
run_brief T973
t4_assert_ne "0" "$BR_RC" "T707 AC2 feat 缺 AC rc≠0"
t4_assert_contains "$BR_OUT" "缺字段: AC" "T707 AC2 feat 缺 AC 点名"
run_brief T974
t4_assert_ne "0" "$BR_RC" "T707 AC2 未声明缺 prd rc≠0"
t4_assert_contains "$BR_OUT" "缺必需文件: prd.md" "T707 AC2 未声明缺 prd 保持旧口径"
run_brief T975
t4_assert_ne "0" "$BR_RC" "T707 AC2 未知类型缺 prd rc≠0"
t4_assert_contains "$BR_OUT" "缺必需文件: prd.md" "T707 AC2 未知类型缺 prd 保持旧口径"
run_wb "$REPO_BF" acceptance T978
t4_assert_eq "0" "$WB_RC" "T707 AC2 chore 缺 qa-verify acceptance rc=0（artifacts 仍核对）"
t4_assert_contains "$WB_OUT" "- qa-verify.md：❌ 缺失" "T707 AC2 chore 缺 qa-verify 由 acceptance artifacts 核对点名"
t4_assert_contains "$WB_OUT" "缺产物：1 个" "T707 AC2 chore 缺 qa-verify acceptance 缺产物 1"

run_brief T976
t4_assert_eq "0" "$BR_RC" "T707 AC2 未声明完整任务 brief rc=0"
t4_assert_contains "$BR_OUT" "**AC1**：无 workflow 仍要求 prd + AC" "T707 AC2 未声明仍解析 prd AC"
run_brief T977
t4_assert_eq "0" "$BR_RC" "T707 AC2 feat 有 kickoff+prd、无 qa-verify brief rc=0"
t4_assert_contains "$BR_OUT" "**AC1**：feat 要求 prd + AC" "T707 AC2 feat 完整仍解析 prd AC"
t4_assert_not_contains "$BR_OUT" "缺必需文件" "T707 AC2 feat 无 qa-verify 不报缺必需文件"
t4_assert_eq "$SNAP_BF_BEFORE" "$(git -C "$REPO_BF" status --porcelain)" "T707 AC4 brief 只读（git status 不变）"

# 变异自证：feat 缺 prd 若被放过 ⇒「缺必需文件: prd.md」断言必红
MUT_BF="$LAB/mut-brief-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_BF" >/dev/null || { t4_bad "T707 brief 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/for f in kickoff.md prd.md; do/for f in kickoff.md; do/' "$MUT_BF/fleet/lib/tasks.sh"
MUT_BF_OUT="$( cd "$REPO_BF" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  bash "$MUT_BF/nao-fleet.sh" tasks brief T974 2>&1 )"
t4_assert_not_contains "$MUT_BF_OUT" "缺必需文件: prd.md" "T707 AC4 变异自证：feat/未声明缺 prd 被放过 ⇒ 断言必红"

# ============================================================ T708 draft 按类型提示 prd + 发布/QA/Onboarding 静态口径
REPO_PH="$LAB/repo-prd-hint"
init_repo "$REPO_PH"
git -C "$REPO_PH" checkout -q -b feat/908-prdhint
for t in T980-docs T981-chore T982-feat; do
  mkdir -p "$REPO_PH/.nao-fleet/tasks/$t"
done
printf 'docs\n' > "$REPO_PH/.nao-fleet/tasks/T980-docs/workflow.txt"
printf '# 开工确认卡 · T980\n' > "$REPO_PH/.nao-fleet/tasks/T980-docs/kickoff.md"
printf 'chore\n' > "$REPO_PH/.nao-fleet/tasks/T981-chore/workflow.txt"
printf '# 开工确认卡 · T981\n' > "$REPO_PH/.nao-fleet/tasks/T981-chore/kickoff.md"
printf 'feat\n' > "$REPO_PH/.nao-fleet/tasks/T982-feat/workflow.txt"
printf '# 开工确认卡 · T982\n' > "$REPO_PH/.nao-fleet/tasks/T982-feat/kickoff.md"
cat > "$REPO_PH/.nao-fleet/tasks/T982-feat/prd.md" <<'MD'
# PRD · T982

## TL;DR

- 做什么：feat 类型仍需 prd.md

## 七、AC

- **AC1**：feat 需 prd
MD
git -C "$REPO_PH" add -A
git -C "$REPO_PH" commit -qm "chore: T708 prd 提示夹具"
SNAP_PH="$(git -C "$REPO_PH" status --porcelain)"
for t in T980 T981; do
  d=$( [ "$t" = "T980" ] && printf docs || printf chore )
  run_wb "$REPO_PH" draft issue "$t"
  t4_assert_eq "0" "$WB_RC" "T708 AC3 $t draft issue rc=0"
  t4_assert_contains "$WB_OUT" "契约提示：本类型免 prd.md（9 模块 PRD 不适用）" "T708 AC3 $t draft issue 免 prd 提示"
  run_wb "$REPO_PH" draft kickoff "$t"
  t4_assert_eq "0" "$WB_RC" "T708 AC3 $t draft kickoff rc=0"
  t4_assert_contains "$WB_OUT" "契约提示：本类型免 prd.md（9 模块 PRD 不适用）" "T708 AC3 $t draft kickoff 免 prd 提示"
  run_wb "$REPO_PH" draft dispatch "$t" rd-infra
  t4_assert_eq "0" "$WB_RC" "T708 AC3 $t draft dispatch rc=0"
  t4_assert_contains "$WB_OUT" "契约提示：本类型免 prd.md（9 模块 PRD 不适用）" "T708 AC3 $t draft dispatch 免 prd 提示"
done
for sub in issue kickoff dispatch; do
  if [ "$sub" = "dispatch" ]; then run_wb "$REPO_PH" draft dispatch T982 rd-infra; else run_wb "$REPO_PH" draft "$sub" T982; fi
  t4_assert_eq "0" "$WB_RC" "T708 AC3 feat draft $sub rc=0"
  t4_assert_not_contains "$WB_OUT" "本类型免 prd.md" "T708 AC3 feat draft $sub 不含免 prd 提示"
  t4_assert_contains "$WB_OUT" "workflow：feat（必需产物：kickoff.md, prd.md, qa-verify.md" "T708 AC3 feat draft $sub 明列需 prd"
done
run_wb "$REPO_PH" draft kickoff T980
PH_RUN1="$WB_OUT"
run_wb "$REPO_PH" draft kickoff T980
t4_assert_eq "$PH_RUN1" "$WB_OUT" "T708 AC3 免 prd 提示连跑一致"
t4_assert_eq "$SNAP_PH" "$(git -C "$REPO_PH" status --porcelain)" "T708 AC5 draft prd 提示只读（git status 不变）"
t4_assert_eq "0" "$(spy_count)" "T708 AC5 draft prd 提示不调 gh/intercom"
MUT_PH="$LAB/mut-prdhint-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_PH" >/dev/null || { t4_bad "T708 变异夹具：克隆 scripts 失败"; t4_exit; }
sed -i 's/本类型免 prd.md（9 模块 PRD 不适用）/变异免 prd/' "$MUT_PH/fleet/lib/workbench.sh"
MUT_PH_OUT="$( cd "$REPO_PH" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 PATH="$SPY_BIN:$PATH" bash "$MUT_PH/nao-fleet.sh" workbench draft kickoff T980 2>/dev/null )"
t4_assert_not_contains "$MUT_PH_OUT" "本类型免 prd.md（9 模块 PRD 不适用）" "T708 AC3 变异自证：免 prd 提示被改掉 ⇒ 断言必红"
t4_assert_contains "$MUT_PH_OUT" "变异免 prd" "T708 AC3 变异夹具确实生效"

# 发布 / QA 口径静态断言
REL_SKILL="$R/.agents/skills/nao-fleet-release/SKILL.md"
QA_CL="$R/.agents/checklists/qa.md"
t4_assert_contains "$(cat "$REL_SKILL")" "workbench release prep <任务号>" "T708 AC3 release SKILL 含 workbench release prep 流程句"
t4_assert_contains "$(cat "$REL_SKILL")" "workbench release verify <版本号>" "T708 AC3 release SKILL 含 workbench release verify 流程句"
t4_assert_contains "$(cat "$REL_SKILL")" "未核不写已核验" "T708 AC3 release SKILL 含未核不写已核验"
t4_assert_contains "$(cat "$QA_CL")" "<命令> → exit=<n>" "T708 AC3 QA 清单含门禁数字机读口径"
t4_assert_contains "$(cat "$QA_CL")" "门禁数字机读口径" "T708 AC3 QA 清单条目名可见"
# Onboarding 三处同口径路径（入口 skill / 文档站 / README）
ONB_PH='init → check → product-brief（product.md）→ 首任务'
for f in "$R/.agents/skills/nao-fleet/SKILL.md" "$R/apps/document/content/quickstart/install.md" "$R/README.md"; do
  t4_assert_contains "$(cat "$f")" "$ONB_PH" "T708 AC4 Onboarding 同口径路径：$f"
  t4_assert_contains "$(cat "$f")" ".nao-fleet/product.md" "T708 AC4 Onboarding 含 product.md 落点：$f"
done
t4_assert_contains "$(cat "$R/apps/document/content/quickstart/install.md")" '$NAO_SKILLS/.agents/skills/nao-fleet-product-brief/SKILL.md' "T708 AC4 文档站用用户视角 NAO_SKILLS 路径"
t4_assert_eq "" "$(git -C "$R" diff --name-only HEAD -- .nao-fleet/discussions/D1-multibackend-tmux .nao-fleet/discussions/D2-per-role-host-fallback .nao-fleet/discussions/D3-pm-workbench 2>/dev/null || true)" "T708 AC4 D1–D3 历史文件未改（git diff 空）"
t4_assert_contains "$(cat "$R/.agents/skills/nao-fleet-workflow/SKILL.md")" "workbench acceptance D<编号>" "T708 AC5 workflow SKILL 同步 D 契约"
t4_assert_contains "$(cat "$R/.agents/checklists/deliverable-docs.md")" "templates/discussion/notes.md.example" "T708 AC5 deliverable-docs §十 指向 discussion 模板"

# ============================================================ AC5 帮助与文档同步
run_wb "$REPO" -h
t4_assert_eq "0" "$WB_RC" "AC5 workbench -h rc=0"
t4_assert_contains "$WB_OUT" "workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色]" "AC5 workbench -h 可见 draft 用法（含 acceptance-comment）"
t4_assert_contains "$WB_OUT" "workbench draft dispatch T703 rd-infra" "AC5 workbench -h 可见 draft 示例"
RT="$R/apps/document/content/advanced/05-task-runtime.md"
t4_assert_contains "$(cat "$RT")" "workbench draft" "AC5 05-task-runtime 含 workbench draft 用法"
t4_assert_contains "$(cat "$RT")" 'bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench draft' "AC5 文档站 draft 示例用用户视角 NAO_SKILLS 路径"
t4_assert_contains "$(cat "$R/README.md")" "workbench draft" "AC5 README 含 workbench draft 用法"
t4_assert_contains "$(cat "$R/.agents/checklists/deliverable-docs.md")" "workflow.txt" "T705 AC5 deliverable-docs §十 含 workflow.txt 可选声明"
t4_assert_contains "$(cat "$R/.agents/skills/nao-fleet-workflow/SKILL.md")" "workflow.txt" "T705 AC5 workflow SKILL 执行顺序含落 workflow.txt"
t4_assert_contains "$(cat "$RT")" "workflow.txt" "T705 AC5 05-task-runtime 含 workflow.txt 契约提示"
t4_assert_contains "$(cat "$RT")" "workflow 契约" "T705 AC5 05-task-runtime 含 workflow 契约说明"
t4_assert_contains "$(cat "$R/README.md")" "workflow" "T705 AC5 README 含 workflow 契约提示"

t4_exit
