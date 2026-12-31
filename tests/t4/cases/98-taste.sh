#!/usr/bin/env bash
# 用例 98 —— T734 Taste 决策习惯记忆：模板/规程 + brief/ensure 注入 + check warn-only lint + 变异
#
# 判据（PRD AC1–AC4/AC5）：
#   AC1：templates/taste/*.example 含 ## 生效 / ## 候选 与固定条目格式；taste-memory.md ≤120 行、无表格、
#        覆盖来源双轨 / 单写者 / 候选转正 / 配额 / 优先级红线 / 退役 / 非目标；无敏感值。
#   AC2：tasks brief + ensure 同源 build_system_prompt 只注入生效条目（shared 前、role 后，文件顺序）；
#        候选 / 畸形跳过；超配额截断并标省略；无 taste / 仅候选 / CRLF 行为稳定；--role 非法 rc=2。
#   AC3：check 对合法 / 无 taste 零新输出；违规给 warn-only 摘要 + -v 明细，rc=0 不计 warn；CRLF 一致；只读。
#   AC4：文档站 advanced/taste.md / 侧栏 / /skills 18 份（T745 起） / 05-task-runtime / comm-templates / pm-operations /
#        task-completion / D4 / task-idx / product.md 同步。
#   变异：去候选过滤 / 去配额截断 / 去畸形跳过（各在 scripts 副本上做，基线断言必红）。
#
# 夹具：mktemp 临时 git 仓 + $T4_CACHE_DIR 下 scripts 副本；不接触真仓工作区；零 pi / 零 herdr。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

R="$T4_ROOT"
t4_require_cmd git

LAB="$(mktemp -d "${TMPDIR:-/tmp}/t734-taste.XXXXXX")" || { t4_bad "夹具：mktemp 失败"; t4_exit; }
trap 'rm -rf "$LAB"' EXIT
FX="$LAB/fx"
mkdir -p "$FX/.nao-fleet/tasks/T1-demo" "$FX/.agents/prompts" || { t4_bad "夹具：建目录失败"; t4_exit; }

# ============================================================ AC1：模板 / 规程
TPL_S="$R/.agents/templates/taste/_shared.md.example"
TPL_R="$R/.agents/templates/taste/role.md.example"
SKILL="$R/.agents/skills/taste-memory.md"
t4_assert_file "$TPL_S" "AC1 shared 模板存在"
t4_assert_file "$TPL_R" "AC1 role 模板存在"
t4_assert_file "$SKILL" "AC1 taste-memory 规程存在"
for tpl in "$TPL_S" "$TPL_R"; do
  b="$(cat "$tpl")"
  t4_assert_contains "$b" "## 生效" "AC1 $(basename "$tpl") 含 ## 生效"
  t4_assert_contains "$b" "## 候选" "AC1 $(basename "$tpl") 含 ## 候选"
  t4_assert_contains "$b" "- [用户]" "AC1 $(basename "$tpl") 含格式示例"
  t4_assert_contains "$b" "（证据：" "AC1 $(basename "$tpl") 含证据格式"
  t4_assert_contains "$b" "候选" "AC1 $(basename "$tpl") 说明候选不生效"
  t4_assert_not_contains "$b" "/home/" "AC1 $(basename "$tpl") 无绝对家目录"
done
SB="$(cat "$SKILL")"
t4_assert_le "120" "$(wc -l < "$SKILL")" "AC1 规程 ≤120 行"
t4_assert_eq "0" "$(printf '%s\n' "$SB" | grep -c '^|' || true)" "AC1 规程无表格"
for tok in '_shared.md' 'role.md' '用户' 'PM' '单写者' '候选' '生效' '2 次' '配额' '优先级' '红线' '退役' '非目标' 'MCP' '向量' 'tasks taste' 'warn-only' '240'; do
  t4_assert_contains "$SB" "$tok" "AC1 规程含要点：$tok"
done
t4_assert_not_contains "$SB" "/home/" "AC1 规程无绝对家目录"

# ============================================================ 任务夹具（brief / ensure）
cat > "$FX/.nao-fleet/task-idx.md" <<'EOF'
# 任务索引
## Tasks
- T1 · Taste 夹具任务 · 进行中 · pm · feat/1-taste · tasks/T1-demo/
## Epics
## Discussions
EOF
cat > "$FX/.nao-fleet/tasks/T1-demo/kickoff.md" <<'EOF'
# 开工确认卡 · T1

| 字段 | 内容 |
| :--- | :--- |
| 目标（一句话） | Taste 夹具任务目标。 |
EOF
cat > "$FX/.nao-fleet/tasks/T1-demo/prd.md" <<'EOF'
# PRD · T1

## 七、AC

- **AC1**：夹具 AC。
EOF
printf '# card\n' > "$FX/.agents/prompts/card.md"
printf '.nao-fleet/local/\n' > "$FX/.gitignore"
git -C "$FX" init -q
git -C "$FX" config user.email "t4@example.invalid"
git -C "$FX" config user.name "t4"
git -C "$FX" config core.autocrlf false
git -C "$FX" add . && git -C "$FX" commit -qm "chore: T734 taste fixture" || { t4_bad "夹具：初始提交失败"; t4_exit; }

run_brief() { # [args…]
  ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
      bash "$R/.agents/scripts/nao-fleet.sh" tasks brief "$@" ) 2>&1
}

run_prompt() { # <task|""> <role|"">
  ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
    source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks-index.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/worktree.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/tasks.sh"
    source "$NAO_FLEET/.agents/scripts/fleet/lib/ensure.sh"
    p="$(build_system_prompt "$PWD/.agents/prompts/card.md" "$1" "$2")" || exit $?
    cat "$p"; rm -f "$p"
  ' _ "${1:-}" "${2:-}" ) 2>&1
}

# 无 taste 基线（与后续零新增输出逐字对照）
BASE_BRIEF="$(run_brief T1)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 无 taste brief rc=0"
t4_assert_not_contains "$BASE_BRIEF" "## Taste" "AC2 无 taste brief 无 Taste 节"
BASE_PROMPT_TASK="$(run_prompt T1 qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 无 taste prompt（带任务）rc=0"
t4_assert_not_contains "$BASE_PROMPT_TASK" "## Taste" "AC2 无 taste prompt 无 Taste 节"
BASE_PROMPT_RES="$(run_prompt "" qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 无 taste prompt（常驻）rc=0"
t4_assert_not_contains "$BASE_PROMPT_RES" "## Taste" "AC2 无 taste 常驻 prompt 无 Taste 节"

# ============================================================ Taste 夹具（LF）
mkdir -p "$FX/.nao-fleet/taste"
{
  printf '# 共享 taste\n\n## 生效\n'
  printf -- '- [用户] 2026-12-29：共享优先一（证据：T100）\n'
  printf -- '- [PM] 2026-12-29：共享优先二（证据：T101）\n'
  printf -- '- 畸形不应注入\n'
  printf -- '- [用户] 2026-13-40：坏日期不应注入（证据：T998）\n'
  printf -- '- [用户] 2026-12-29：缺证据不应注入\n'
  for n in 3 4 5 6 7 8 9 10 11 12; do
    printf -- '- [用户] 2026-12-29：共享优先%s（证据：T10%s）\n' "$n" "$n"
  done
  printf '\n## 候选\n'
  printf -- '- [用户] 2026-12-29：候选不应注入一（证据：T900）\n'
  printf -- '- [PM] 2026-12-29：候选不应注入二（证据：T901）\n'
  printf '\n## 未知段\n'
  printf -- '- [用户] 2026-12-29：未知段不应注入（证据：T999）\n'
} > "$FX/.nao-fleet/taste/_shared.md"
{
  printf '# qa taste\n\n## 生效\n'
  printf -- '- [用户] 2026-12-29：角色优先一（证据：T200）\n'
  printf -- '- [PM] 2026-12-29：角色优先二（证据：T201）\n'
  printf -- '- 角色畸形不应注入\n'
  for n in 3 4 5 6 7; do
    printf -- '- [PM] 2026-12-29：角色优先%s（证据：T20%s）\n' "$n" "$n"
  done
  printf '\n## 候选\n'
  printf -- '- [用户] 2026-12-29：角色候选不应注入（证据：T902）\n'
} > "$FX/.nao-fleet/taste/qa.md"
git -C "$FX" add .nao-fleet/taste && git -C "$FX" commit -qm "chore: T734 taste fixtures" || { t4_bad "夹具：taste 提交失败"; t4_exit; }

# ============================================================ AC2：brief --role qa
OUT_QA="$(run_brief T1 --role qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 brief T1 --role qa rc=0"
t4_assert_eq "1" "$(grep -cF '## Taste（长期偏好；候选不生效）' <<< "$OUT_QA" || true)" "AC2 brief 含唯一 Taste 标题"
t4_assert_eq "1" "$(grep -cF -- '- （共享·用户）2026-12-29：共享优先一（证据：T100）' <<< "$OUT_QA" || true)" "AC2 shared 首条逐字（来源/归属前缀）"
t4_assert_eq "1" "$(grep -cF -- '- （qa·PM）2026-12-29：角色优先二（证据：T201）' <<< "$OUT_QA" || true)" "AC2 role 条目逐字（角色归属前缀）"
t4_assert_eq "10" "$(grep -cF '共享优先' <<< "$OUT_QA" || true)" "AC2 shared 生效上限 10（截断）"
t4_assert_eq "5" "$(grep -cF '角色优先' <<< "$OUT_QA" || true)" "AC2 role 生效上限 5（截断）"
t4_assert_contains "$OUT_QA" "（Taste 已省略 4 条，详见 .nao-fleet/taste/）" "AC2 超配额省略说明（2 shared + 2 role = 4）"
t4_assert_not_contains "$OUT_QA" "共享优先11" "AC2 shared 超配额条目不注入"
t4_assert_not_contains "$OUT_QA" "角色优先6" "AC2 role 超配额条目不注入"
t4_assert_not_contains "$OUT_QA" "候选不应注入" "AC2 候选不注入（shared）"
t4_assert_not_contains "$OUT_QA" "角色候选不应注入" "AC2 候选不注入（role）"
t4_assert_not_contains "$OUT_QA" "畸形不应注入" "AC2 畸形条目不注入（shared）"
t4_assert_not_contains "$OUT_QA" "角色畸形不应注入" "AC2 畸形条目不注入（role）"
t4_assert_not_contains "$OUT_QA" "坏日期不应注入" "AC2 坏日期条目不注入"
t4_assert_not_contains "$OUT_QA" "缺证据不应注入" "AC2 缺证据条目不注入"
t4_assert_not_contains "$OUT_QA" "未知段不应注入" "AC2 未知 section 不注入"
SH_LN="$(grep -nF '共享优先一' <<< "$OUT_QA" | head -1 | cut -d: -f1)"
RO_LN="$(grep -nF '角色优先一' <<< "$OUT_QA" | head -1 | cut -d: -f1)"
t4_assert_ge 1 "${SH_LN:-0}" "AC2 shared 行定位存在"
t4_assert_ge 1 "${RO_LN:-0}" "AC2 role 行定位存在"
if [ "${SH_LN:-0}" -gt 0 ] && [ "${RO_LN:-0}" -gt 0 ] && [ "$SH_LN" -lt "$RO_LN" ]; then
  t4_ok "AC2 shared 在 role 之前（$SH_LN < $RO_LN）"
else
  t4_bad "AC2 shared 应在 role 之前（$SH_LN !< $RO_LN）"
fi
t4_assert_not_contains "$OUT_QA" $'\r' "AC2 brief 输出无 CR"

# 无 --role：仅 shared
OUT_SH="$(run_brief T1)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 brief T1（无 role）rc=0"
t4_assert_eq "1" "$(grep -cF '## Taste（长期偏好；候选不生效）' <<< "$OUT_SH" || true)" "AC2 仅 shared 也有 Taste 标题"
t4_assert_eq "10" "$(grep -cF '共享优先' <<< "$OUT_SH" || true)" "AC2 无 role：shared 上限 10"
t4_assert_not_contains "$OUT_SH" "角色优先" "AC2 无 role 不注入 role 条目"
t4_assert_contains "$OUT_SH" "（Taste 已省略 2 条，详见 .nao-fleet/taste/）" "AC2 无 role 只省略 shared 2 条"

# 仅候选 / 畸形 ⇒ 与无 taste 基线逐字一致
mv "$FX/.nao-fleet/taste" "$FX/.nao-fleet/taste.bak"
mkdir -p "$FX/.nao-fleet/taste"
cat > "$FX/.nao-fleet/taste/_shared.md" <<'EOF'
# only candidate
## 生效
- 畸形行
- [用户] 2026-13-40：坏日期（证据：T1）
## 候选
- [用户] 2026-12-29：候选一（证据：T2）
EOF
OUT_EMPTY="$(run_brief T1 --role qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 仅候选/畸形 brief rc=0"
t4_assert_eq "$BASE_BRIEF" "$OUT_EMPTY" "AC2 无生效条目 ⇒ brief 与无 taste 逐字一致"
OUT_EMPTY_P="$(run_prompt T1 qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 仅候选/畸形 prompt rc=0"
t4_assert_eq "$BASE_PROMPT_TASK" "$OUT_EMPTY_P" "AC2 无生效条目 ⇒ prompt 与无 taste 逐字一致"
rm -rf "$FX/.nao-fleet/taste"
mv "$FX/.nao-fleet/taste.bak" "$FX/.nao-fleet/taste"

# CRLF 兼容
sed -i 's/$/\r/' "$FX/.nao-fleet/taste/_shared.md" "$FX/.nao-fleet/taste/qa.md"
OUT_CRLF="$(run_brief T1 --role qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 CRLF brief rc=0"
t4_assert_eq "$OUT_QA" "$OUT_CRLF" "AC2 CRLF 与 LF 输出逐字一致"
t4_assert_not_contains "$OUT_CRLF" $'\r' "AC2 CRLF 输出无 CR"
git -C "$FX" checkout -q -- .nao-fleet/taste
OUT_LF="$(run_brief T1 --role qa)"; RC=$?
t4_assert_eq "$OUT_QA" "$OUT_LF" "AC2 恢复 LF 输出一致"

# --role 非法 / 缺值 / 多余参数 ⇒ rc=2
for spec in "nope" "arch"; do
  O="$(run_brief T1 --role "$spec")"; RC=$?
  t4_assert_eq "2" "$RC" "AC2 brief --role $spec 非法 rc=2（只认角色 id）"
  t4_assert_contains "$O" "--role 需要有效角色 id" "AC2 brief --role $spec 错误点名"
done
O="$(run_brief T1 --role)"; RC=$?
t4_assert_eq "2" "$RC" "AC2 brief --role 缺值 rc=2"
O="$(run_brief T1 --role qa extra)"; RC=$?
t4_assert_eq "2" "$RC" "AC2 brief 多余参数 rc=2"
O="$(run_brief T1 --role qa --role qa)"; RC=$?
t4_assert_eq "2" "$RC" "AC2 brief 重复 --role rc=2"

# ============================================================ AC2：ensure 同源系统提示
P_TASK="$(run_prompt T1 qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 ensure 同源 prompt（带任务）rc=0"
t4_assert_contains "$P_TASK" "## 任务上下文包" "AC2 prompt 含任务上下文包"
t4_assert_eq "1" "$(grep -cF '## Taste（长期偏好；候选不生效）' <<< "$P_TASK" || true)" "AC2 prompt Taste 节仅一次（不重复）"
t4_assert_contains "$P_TASK" "共享优先一" "AC2 prompt 注入 shared"
t4_assert_contains "$P_TASK" "角色优先一" "AC2 prompt 注入 role"
t4_assert_not_contains "$P_TASK" "共享优先11" "AC2 prompt 超配额截断"
t4_assert_contains "$P_TASK" "（Taste 已省略 4 条，详见 .nao-fleet/taste/）" "AC2 prompt 省略说明"
P_RES="$(run_prompt "" qa)"; RC=$?
t4_assert_eq "0" "$RC" "AC2 ensure 同源 prompt（常驻无任务）rc=0"
t4_assert_not_contains "$P_RES" "## 任务上下文包" "AC2 常驻 prompt 无任务上下文包"
t4_assert_eq "1" "$(grep -cF '## Taste（长期偏好；候选不生效）' <<< "$P_RES" || true)" "AC2 常驻 prompt Taste 节仅一次"
t4_assert_contains "$P_RES" "共享优先一" "AC2 常驻 prompt 注入 shared"
t4_assert_contains "$P_RES" "角色优先一" "AC2 常驻 prompt 注入 role"
BRIEF_TASTE="$(sed -n '/^## Taste/,$p' <<< "$OUT_QA")"
PROMPT_TASTE="$(sed -n '/^## Taste/,$p' <<< "$P_TASK")"
RES_TASTE="$(sed -n '/^## Taste/,$p' <<< "$P_RES")"
t4_assert_eq "$BRIEF_TASTE" "$PROMPT_TASTE" "AC2 brief 与 ensure --task Taste 节同源逐字"
t4_assert_eq "$BRIEF_TASTE" "$RES_TASTE" "AC2 brief 与 ensure 常驻 Taste 节同源逐字"
P_SH="$(run_prompt T1 "")"; RC=$?
t4_assert_eq "0" "$RC" "AC2 prompt 无 role rc=0"
t4_assert_contains "$P_SH" "共享优先一" "AC2 prompt 无 role 注入 shared"
t4_assert_not_contains "$P_SH" "角色优先" "AC2 prompt 无 role 不注入 role"
t4_assert_contains "$(cat "$R/.agents/scripts/fleet/lib/ensure.sh")" \
  'host_system_prompt_file "$(host_default)" "$card" "$task" "$role_id"' \
  "AC2 ensure 调用传入 role_id（同源注入）"

# ============================================================ AC3：check warn-only lint
CL="$LAB/checklab"
mkdir -p "$CL" || { t4_bad "check 夹具：建目录失败"; t4_exit; }
cp -r "$R/.agents" "$CL/.agents"
mkdir -p "$CL/.github"
run_check_to() { # <prefix> [check 参数…]
  local p="$1"; shift
  ( cd "$CL" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_STASH_ROOT="$LAB/nostash" \
      bash .agents/scripts/nao-fleet.sh check "$@" ) >"$LAB/$p.out" 2>&1
  printf '%s\n' "$?" > "$LAB/$p.rc"
}

run_check_to base
t4_assert_eq "0" "$(cat "$LAB/base.rc")" "AC3 无 taste check rc=0"
t4_assert_not_contains "$(cat "$LAB/base.out")" "taste（warn-only" "AC3 无 taste 零输出（摘要）"
run_check_to base_v -v
t4_assert_eq "0" "$(cat "$LAB/base_v.rc")" "AC3 无 taste check -v rc=0"
t4_assert_not_contains "$(cat "$LAB/base_v.out")" "taste（warn-only" "AC3 无 taste 零输出（-v）"

# 合法（CRLF）⇒ 与无 taste 基线逐字一致
mkdir -p "$CL/.nao-fleet/taste"
printf '# shared\r\n\r\n## 生效\r\n- [用户] 2026-12-29：合法条目一（证据：T1）\r\n\r\n## 候选\r\n- [PM] 2026-12-29：合法候选（证据：T2）\r\n' > "$CL/.nao-fleet/taste/_shared.md"
printf '# qa\r\n\r\n## 生效\r\n- [PM] 2026-12-29：合法角色条目（证据：T3）\r\n' > "$CL/.nao-fleet/taste/qa.md"
run_check_to ok
run_check_to ok_v -v
t4_assert_eq "0" "$(cat "$LAB/ok.rc")" "AC3 合法 taste check rc=0"
t4_assert_eq "$(cat "$LAB/base.out")" "$(cat "$LAB/ok.out")" "AC3 合法 taste 摘要零新输出（逐字）"
t4_assert_eq "$(cat "$LAB/base_v.out")" "$(cat "$LAB/ok_v.out")" "AC3 合法 CRLF taste -v 零新输出（逐字）"

# 违规夹具（含畸形 / 缺字段 / 坏日期 / 超长 / 超配额 / 重复正文 / 未知文件名 / 候选超配额）
rm -rf "$CL/.nao-fleet/taste"
mkdir -p "$CL/.nao-fleet/taste"
LONG_BODY="$(printf 'x%.0s' {1..240})"
{
  printf '# shared\n\n## 生效\n'
  printf -- '- [用户] 2026-12-29：合法一（证据：T1）\n'
  printf -- '- [用户] 2026-12-29：合法一（证据：T2）\n'
  printf -- '- 畸形条目\n'
  printf -- '- [用户] 2026-13-40：坏日期（证据：T3）\n'
  printf -- '- [用户] 2026-12-29：缺证据\n'
  printf -- '- [用户] 2026-12-29：缺正文（证据：）\n'
  printf -- '- [用户] 2026-12-29：%s（证据：T4）\n' "$LONG_BODY"
  for n in 1 2 3 4 5 6 7 8; do
    printf -- '- [用户] 2026-12-29：配额%s（证据：T5%s）\n' "$n" "$n"
  done
  printf '\n## 候选\n'
  printf -- '- [用户] 2026-12-29：候选一（证据：T6）\n'
  printf -- '- [用户] 2026-12-29：候选二（证据：T7）\n'
  printf -- '- [用户] 2026-12-29：候选三（证据：T8）\n'
  printf -- '- [用户] 2026-12-29：候选四（证据：T9）\n'
} > "$CL/.nao-fleet/taste/_shared.md"
{
  printf '# qa\n\n## 生效\n'
  printf -- '- [PM] 2026-12-29：合法一（证据：T10）\n'
  printf -- '- [PM] 2026-12-29：角色合法二（证据：T11）\n'
  printf -- '- [PM] 2026-12-29：角色合法三（证据：T12）\n'
  printf -- '- [PM] 2026-12-29：角色合法四（证据：T13）\n'
  printf -- '- [PM] 2026-12-29：角色合法五（证据：T14）\n'
  printf -- '- [PM] 2026-12-29：角色合法六（证据：T15）\n'
} > "$CL/.nao-fleet/taste/qa.md"
printf 'x\n' > "$CL/.nao-fleet/taste/notes.txt"

run_check_to bad
t4_assert_eq "0" "$(cat "$LAB/bad.rc")" "AC3 违规 taste check rc=0（warn-only）"
BAD_SUM="$(cat "$LAB/bad.out")"
t4_assert_contains "$BAD_SUM" "check: OK" "AC3 违规仍 check: OK"
t4_assert_not_contains "$BAD_SUM" "warn=" "AC3 taste lint 不计入 warn 计数"
t4_assert_eq "1" "$(grep -c '^  ! taste（warn-only，不计 warn / 不改 rc）：[0-9][0-9]* 项问题' <<< "$BAD_SUM" || true)" "AC3 摘要恰 1 条"
run_check_to bad_v -v
t4_assert_eq "0" "$(cat "$LAB/bad_v.rc")" "AC3 违规 check -v rc=0"
BADV="$(cat "$LAB/bad_v.out")"
for reason in '缺少来源标注' '日期非法' '缺少证据' '证据为空' '整行超长' '重复正文' '生效条数超配额' '候选条数超配额' '未知文件名'; do
  t4_assert_contains "$BADV" "$reason" "AC3 -v 明细含原因：$reason"
done
t4_assert_contains "$BADV" '.nao-fleet/taste/_shared.md:' "AC3 -v 明细路径：shared"
t4_assert_contains "$BADV" '.nao-fleet/taste/qa.md:' "AC3 -v 明细路径：qa"
t4_assert_not_contains "$BADV" "warn=" "AC3 -v 也不计入 warn 计数"
t4_assert_not_contains "$BADV" $'\r' "AC3 明细无 CR"

# CRLF 违规夹具 ⇒ -v 输出与 LF 一致（去 CR 生效）
sed -i 's/$/\r/' "$CL/.nao-fleet/taste/_shared.md" "$CL/.nao-fleet/taste/qa.md" "$CL/.nao-fleet/taste/notes.txt"
SUM_BEFORE="$(find "$CL/.nao-fleet/taste" -type f -exec md5sum {} + | sort)"
run_check_to bad_crlf_v -v
t4_assert_eq "0" "$(cat "$LAB/bad_crlf_v.rc")" "AC3 CRLF 违规 check -v rc=0"
t4_assert_eq "$BADV" "$(cat "$LAB/bad_crlf_v.out")" "AC3 CRLF 与 LF 明细逐字一致"
t4_assert_not_contains "$(cat "$LAB/bad_crlf_v.out")" $'\r' "AC3 CRLF 明细无 CR"

# 只读：不写文件
SUM_AFTER="$(find "$CL/.nao-fleet/taste" -type f -exec md5sum {} + | sort)"
t4_assert_eq "$SUM_BEFORE" "$SUM_AFTER" "AC3 check 只读（taste 文件 md5 不变）"

# brief/ensure 只读：git 工作区仍干净
t4_assert_eq "" "$(git -C "$FX" status --porcelain)" "AC2/只读：brief/ensure 跑完 git 工作区干净"

# ============================================================ AC4：文档 / D4 / product 同步
DOC="$R/apps/document/content/advanced/taste.md"
t4_assert_file "$DOC" "AC4 advanced/taste.md 存在"
DB="$(cat "$DOC")"
for tok in '## Taste（长期偏好；候选不生效）' '（共享·用户）' '（qa·PM）' '（Taste 已省略 N 条，详见 .nao-fleet/taste/）' 'warn-only' '240 字节' '单写者' '候选' '退役' '非目标'; do
  t4_assert_contains "$DB" "$tok" "AC4 taste 文档含：$tok"
done
t4_assert_contains "$(cat "$R/apps/document/.vitepress/config.mts")" "/advanced/taste" "AC4 侧栏加入 taste"
t4_assert_contains "$(cat "$R/apps/document/content/skills.md")" "18 份" "AC4 /skills 页 18 份（T745 起）"
t4_assert_contains "$(cat "$R/apps/document/content/skills.md")" "taste-memory.md" "AC4 /skills 页含 taste-memory"
t4_assert_contains "$(cat "$R/apps/document/content/advanced/05-task-runtime.md")" "Taste（长期偏好；候选不生效）" "AC4 05-task-runtime 同步 brief Taste"
t4_assert_contains "$(cat "$R/.agents/checklists/comm-templates.md")" "## taste 候选（可选，0–1 条；无则省略）" "AC4 comm-templates 可选候选段"
t4_assert_contains "$(cat "$R/.agents/skills/pm-operations.md")" "taste-memory.md" "AC4 pm-operations 指针"
t4_assert_contains "$(cat "$R/.agents/skills/task-completion.md")" "taste-memory.md" "AC4 task-completion 指针"
t4_assert_contains "$(cat "$R/README.md")" "advanced/taste.md" "AC4 README taste 指针"
N4="$(cat "$R/.nao-fleet/discussions/D4-taste-memory/notes.md")"
t4_assert_contains "$N4" "decided" "AC4 D4 notes decided"
t4_assert_contains "$N4" "promoted-to：T734" "AC4 D4 notes promoted-to T734"
t4_assert_contains "$(cat "$R/.nao-fleet/task-idx.md")" "D4 · Taste 决策习惯记忆（用户与 PM） · decided" "AC4 task-idx D4 decided"
PROD="$(cat "$R/.nao-fleet/product.md")"
t4_assert_contains "$PROD" "Taste 决策习惯记忆" "AC4 product 现状能力含 Taste"
t4_assert_contains "$PROD" "按需读规程 18 份" "AC4 product 规程 18 份（T745/T747 起）"
t4_assert_contains "$PROD" "87 例" "AC4 product 用例 87 例"
t4_assert_contains "$PROD" "已发布 npm 版本：0.67.0" "AC4 product npm 版本保持 0.67.0（T743 发布后基线）"
t4_assert_le "120" "$(wc -l < "$R/.nao-fleet/product.md")" "AC4 product ≤120 行"
t4_assert_eq "0" "$(grep -c '^|' "$R/.nao-fleet/product.md" || true)" "AC4 product 无表格"
t4_assert_eq "10" "$(grep -c '^## ' "$R/.nao-fleet/product.md" || true)" "AC4 product 10 章"

# ============================================================ 变异（≥3 组）
# 变异夹具：小 fixture（active 1 + candidate 1）用于候选过滤与畸形跳过
M1="$LAB/m1root"
mkdir -p "$M1/.nao-fleet/taste"
cp -r "$FX/.nao-fleet/tasks" "$M1/.nao-fleet/"
cp "$FX/.nao-fleet/task-idx.md" "$M1/.nao-fleet/task-idx.md"
cat > "$M1/.nao-fleet/taste/_shared.md" <<'EOF'
# shared
## 生效
- [用户] 2026-12-29：变异生效一（证据：T1）
- 变异畸形行
## 候选
- [用户] 2026-12-29：变异候选不应注入（证据：T2）
EOF
run_brief_in() { # <root> <script> [args…]
  local root="$1" script="$2"; shift 2
  ( cd "$root" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT \
      "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
      bash "$script" tasks brief "$@" ) 2>&1
}
M_BASE="$(run_brief_in "$M1" "$R/.agents/scripts/nao-fleet.sh" T1)"
t4_assert_contains "$M_BASE" "变异生效一" "变异基线：生效条目在"
t4_assert_not_contains "$M_BASE" "变异候选不应注入" "变异基线：候选不注入"
t4_assert_not_contains "$M_BASE" "变异畸形行" "变异基线：畸形不注入"

# 变异 1：去候选过滤（允许 candidate 段进入注入）
MUT1="$LAB/mut1"
t4_fleet_clone "$R/.agents/scripts" "$MUT1" >/dev/null || { t4_bad "变异1：克隆失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '[[ "$sec" == "active" ]] || continue' "$MUT1/fleet/lib/tasks.sh" || true)" "变异1 锚点：候选过滤恰 1 处"
sed -i 's/\[\[ "\$sec" == "active" \]\] || continue/[[ "$sec" == "active" || "$sec" == "candidate" ]] || continue/' "$MUT1/fleet/lib/tasks.sh"
MUT1_OUT="$(run_brief_in "$M1" "$MUT1/nao-fleet.sh" T1)"
t4_assert_contains "$MUT1_OUT" "变异候选不应注入" "变异1：去候选过滤 ⇒ 候选被注入（原断言必红）"

# 变异 2：去配额截断（count < limit 改恒真）
MUT2="$LAB/mut2"
t4_fleet_clone "$R/.agents/scripts" "$MUT2" >/dev/null || { t4_bad "变异2：克隆失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'if (( count < limit )); then' "$MUT2/fleet/lib/tasks.sh" || true)" "变异2 锚点：配额截断恰 1 处"
sed -i 's/if (( count < limit )); then/if true; then/' "$MUT2/fleet/lib/tasks.sh"
MUT2_OUT="$(run_brief_in "$FX" "$MUT2/nao-fleet.sh" T1)"
t4_assert_contains "$MUT2_OUT" "共享优先11" "变异2：去配额截断 ⇒ 超配额条目被注入（原断言必红）"
t4_assert_not_contains "$MUT2_OUT" "Taste 已省略" "变异2：去配额截断 ⇒ 无省略行"

# 变异 3：去畸形跳过（解析失败继续用空字段渲染）
MUT3="$LAB/mut3"
t4_fleet_clone "$R/.agents/scripts" "$MUT3" >/dev/null || { t4_bad "变异3：克隆失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '_taste_parse_entry "$line" || continue' "$MUT3/fleet/lib/tasks.sh" || true)" "变异3 锚点：畸形跳过恰 1 处"
sed -i 's/_taste_parse_entry "\$line" || continue/_taste_parse_entry "$line" || true/' "$MUT3/fleet/lib/tasks.sh"
MUT3_OUT="$(run_brief_in "$M1" "$MUT3/nao-fleet.sh" T1)"
t4_assert_contains "$MUT3_OUT" "- （共享·）：（证据：）" "变异3：去畸形跳过 ⇒ 畸形行以空字段泄漏（原断言必红）"

t4_exit
