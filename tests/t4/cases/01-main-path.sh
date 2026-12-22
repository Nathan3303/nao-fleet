#!/usr/bin/env bash
# 用例 01 —— 主路径：足迹 + check exit=0（PRD AC1 / S1）
#
# Given 本地物化的包 + 空项目
# When  node <pkg>/bin/nao-skill.js init
# Then  足迹 = AGENTS.md + .pi/settings.json + .pi/npm(未跟踪) + .agents(shim)
#       且 shim `check` exit=0
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

t4_require_cmd node
t4_require_cmd npm
t4_require_cmd git
t4_require_cli init

fx="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"
t4_log "夹具: $fx"
t4_materialize "$fx"

t4_run_init "$fx"
t4_info "init rc=$T4_RC"
[ "$T4_RC" -eq 0 ] && t4_ok "init exit=0" || t4_bad "init exit=$T4_RC（$(printf '%s' "$T4_ERR" | head -2 | tr '\n' ' ')）"

# --- 足迹形状 ---------------------------------------------------------------
t4_assert_file "$fx/.pi/settings.json" "足迹: .pi/settings.json 存在"
t4_assert_contains "$(cat "$fx/.pi/settings.json" 2>/dev/null)" "npm:${PKG_NAME}@${PKG_VERSION}" ".pi/settings.json 记录 pin 版本 ${PKG_VERSION}"
t4_assert_dir "$fx/.pi/npm/node_modules/$PKG_NAME" "足迹: 包物化于 .pi/npm（项目内）"
t4_assert_file "$fx/AGENTS.md" "足迹: AGENTS.md 存在"
# T609：入口 = .pi/nao-fleet.sh（软链 → 包内 shim），不再是 .agents/scripts/nao-fleet.sh
entry="$fx/.pi/nao-fleet.sh"
{ [ -e "$entry" ] || [ -L "$entry" ]; } && t4_ok "足迹: .pi/nao-fleet.sh（入口）存在" || t4_bad "足迹: .pi/nao-fleet.sh 缺失"
t4_assert_eq "symlink" "$( [ -L "$entry" ] && echo symlink || echo other )" "入口形态 = symlink（AC1）"
target="$(readlink "$entry" 2>/dev/null || true)"
t4_info "入口 readlink → $target"
t4_assert_contains "$target" "npm/node_modules/${PKG_NAME}/bin/shim/nao-fleet.sh" "readlink 指向 .pi/npm 包内 shim（AC1 双证据之一）"
[ -e "$entry" ] && t4_ok "入口目标可解析（非悬空）" || t4_bad "入口悬空"

# T609：项目内不再有 .agents/ 机制文件（只剩可选项目自定义 skills）
t4_assert_absent "$fx/.agents/scripts" ".agents/scripts 未落盘（旧入口已废弃）"
t4_assert_absent "$fx/.agents/.nao-version" ".agents/.nao-version 未落盘（不再写版本戳）"
if [ -d "$fx/.agents" ]; then
  live_files="$(find "$fx/.agents" -type f -not -path '*/.nao-obsolete/*' -printf '%P\n' 2>/dev/null | sort)"
  t4_info ".agents live 文件: $(printf '%s' "$live_files" | tr '\n' ' ')"
  extra="$(printf '%s\n' "$live_files" | grep -vE '^skills/([^/]+/)?[^/]+$' || true)"
  t4_assert_eq "" "$extra" ".agents/ 仅含项目自定义 skills（无机制副本）"
fi

for d in prompts common checklists templates; do
  t4_assert_absent "$fx/.agents/$d" ".agents/$d 未落盘（机制在包内）"
done

# 项目根未平铺 nao 机制
top="$(ls -A "$fx" | grep -v '^\.git$' | sort | tr '\n' ' ')"
t4_info "项目根条目: $top"
bad_top="$(printf '%s\n' "$(ls -A "$fx")" | grep -vE '^(\.git|AGENTS\.md|\.gitignore|\.agents|\.pi|\.nao-fleet)$' || true)"
t4_assert_eq "" "$bad_top" "项目根无额外 nao 机制条目"

# .pi/npm 未跟踪（pi 自建 .gitignore）——node_modules 内容必须被忽略
untracked_all="$(cd "$fx" && git status --porcelain --untracked-files=all -- .pi/npm 2>/dev/null)"
node_mod_hits="$(printf '%s\n' "$untracked_all" | grep -c 'node_modules' || true)"
t4_info ".pi/npm 未跟踪条目: $(printf '%s' "$untracked_all" | tr '\n' ' ')"
t4_assert_eq "0" "$node_mod_hits" ".pi/npm/node_modules 未被 git 跟踪（.gitignore 生效）"
if ( cd "$fx" && git check-ignore -q ".pi/npm/node_modules/$PKG_NAME/package.json" ); then
  t4_ok "git check-ignore 命中 .pi/npm/node_modules/**"
else
  t4_bad "git check-ignore 未忽略 .pi/npm/node_modules/**（pi 自建 .gitignore 缺失？）"
fi

# T609/BR6：入口忽略只写 .git/info/exclude（本地），不改 tracked .gitignore
t4_assert_eq "1" "$(cd "$fx" && git check-ignore -q ".pi/nao-fleet.sh" && echo 1 || echo 0)" ".pi/nao-fleet.sh 被 .git/info/exclude 忽略"
t4_assert_not_contains "$(cat "$fx/.gitignore" 2>/dev/null)" "nao-fleet.sh" "tracked .gitignore 未写入入口规则"
t4_assert_contains "$(cat "$fx/.git/info/exclude" 2>/dev/null)" "/.pi/nao-fleet.sh" ".git/info/exclude 含 /.pi/nao-fleet.sh"

# --- check 走 shim，exit=0 --------------------------------------------------
t4_run_shim "$fx" "${T4_NAO_UNSET_ARGS[@]}" -u NAO_SHIM_ENTERED
t4_info "check rc=$T4_RC · out=$(printf '%s' "$T4_OUT" | head -1)"
t4_assert_eq "0" "$T4_RC" "shim check exit=0"
t4_assert_contains "$T4_OUT" "check: OK" "check 输出含 'check: OK'"
t4_assert_not_contains "$T4_OUT$T4_ERR" "DEGRADED" "正常路径无 DEGRADED 降级"

t4_exit
