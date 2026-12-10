#!/usr/bin/env bash
# 用例 74 —— P3（pi-only）按角色模型：roles.yaml 默认 / -m 全局 / --role-model 覆盖
#
# 判据：
#   ① roles.yaml 的 `model:` 生效（无 -m / 无 --role-model）
#   ② 全局 -m 覆盖 roles.yaml 默认
#   ③ --role-model 覆盖全局 -m（优先级：按角色 > 全局 > roles.yaml）
#   ④ --role-model 的角色不存在 ⇒ fail loud；白名单不命中 ⇒ fail loud
#   ⑤ help 与开工卡模板含「角色派驻」表格形态
#
# 夹具：`tests/t4/fixtures/herdr-double` + `T4_HERDR_CALL_LOG`（看后端收到的原始 `exec pi` 命令串）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
source "$T4_ROOT/tests/t4/lib-backend.sh"

t4_require_cmd node
BE_NAME="herdr"
PATH="$T4_ROOT/tests/t4/fixtures/herdr-double:$PATH"; export PATH

LAB="$T4_CACHE_DIR/lab74-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }
# 给 qa 一个 roles.yaml 默认模型
perl -0pi -e 's/(  qa:\n(?:    [a-z]+: .*\n)+)/$1    model: from-roles\n/' "$LAB/.agents/roles.yaml"
t4_assert_contains "$(cat "$LAB/.agents/roles.yaml")" "model: from-roles" "夹具：qa.model 已写入"

BE_CACHE_ROOT="$T4_CACHE_DIR"
be_init "$LAB" "lab74" || { t4_bad "be_init 失败"; t4_exit; }
be_start_server || { t4_bad "be_start_server 失败"; t4_exit; }
be_new_pane "$LAB" >/dev/null
export T4_HERDR_CALL_LOG="$LAB/calls.log"
: > "$T4_HERDR_CALL_LOG"

reset_field() {
  be_teardown >/dev/null 2>&1 || true
  be_start_server || { t4_bad "重置场失败（be_start_server）"; t4_exit; }
  be_new_pane "$LAB" >/dev/null
}
run74() { # <ensure 参数...>
  : > "$T4_HERDR_CALL_LOG"
  be_run_fleet "$LAB" ensure "$@"
}
model_count() { grep -c -- "--model $1" "$T4_HERDR_CALL_LOG" 2>/dev/null || true; }

# ============================================================ ① roles.yaml 默认
reset_field
run74 qa
t4_assert_eq "0" "$BE_RC" "① roles.yaml 默认模型：ensure rc=0"
t4_assert_eq "1" "$(model_count from-roles)" "① 后端收到 --model from-roles"

# ============================================================ ② 全局 -m 覆盖默认
reset_field
run74 -m global-model qa
t4_assert_eq "0" "$BE_RC" "② 全局 -m：ensure rc=0"
t4_assert_eq "1" "$(model_count global-model)" "② 后端收到 --model global-model"
t4_assert_eq "0" "$(model_count from-roles)" "② roles.yaml 默认被 -m 覆盖"

# ============================================================ ③ --role-model 覆盖 -m
reset_field
run74 -m global-model --role-model qa=role-model qa
t4_assert_eq "0" "$BE_RC" "③ --role-model：ensure rc=0"
t4_assert_eq "1" "$(model_count role-model)" "③ 后端收到 --model role-model"
t4_assert_eq "0" "$(model_count global-model)" "③ 全局 -m 被按角色覆盖"

# ============================================================ ④ 非法角色 / 白名单
reset_field
run74 --role-model nope=x qa
t4_assert_ne "0" "$BE_RC" "④ 未知角色 ⇒ rc≠0"
t4_assert_contains "$BE_ERR_ANSI" "未知角色" "④ 点名未知角色"

export NAO_MODEL_WHITELIST=allowed
export BE_ENV_KEEP="NAO_MODEL_WHITELIST ${BE_ENV_KEEP:-}"
run74 --role-model qa=bad qa
unset NAO_MODEL_WHITELIST
unset BE_ENV_KEEP
t4_assert_ne "0" "$BE_RC" "④ 白名单不命中 ⇒ rc≠0"
t4_assert_contains "$BE_ERR_ANSI" "不在白名单" "④ 点名白名单"

# ============================================================ ⑤ 表格形态
t4_assert_contains "$(cat "$T4_ROOT/.agents/templates/task/kickoff.md.example")" "| 角色 | agent | model | 说明 |" \
  "⑤ 开工卡模板含「角色派驻」表头"
t4_assert_contains "$(cat "$T4_ROOT/.agents/checklists/deliverable-docs.md")" "| 角色 | agent | model | 说明 |" \
  "⑤ 文档规范含同一表头"
t4_assert_contains "$(bash "$T4_ROOT/.agents/scripts/nao-fleet.sh" ensure -h 2>&1)" "--role-model" \
  "⑤ ensure 帮助列出 --role-model"

be_teardown >/dev/null 2>&1 || true
t4_exit
