#!/usr/bin/env bash
# 用例 65 —— T613 机制接管 `.pi/.gitignore`（Issue #321 · AC1–AC8）
#
# 硬规则（AC2）：`.pi/.gitignore` **已存在 ⇒ 零写入**（内容 md5 + mtime 双比）；
#   不存在才创建（机制标记块 + settings.json + nao-fleet.sh；只这两个名字，禁通配）。
# check 三态 warn-only（不改 rc；非 git 仓零输出）：
#   ① 缺失提示 init ② 未覆盖两名字提示手工/删后重跑 ③ pin 仍 tracked ⇒ 给 `git rm --cached` 命令。
# 失败不致命（AC5）：`.pi` 只读 ⇒ 一行 warn，init 其余步骤照常。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

t4_require_cmd node
t4_require_cmd git

CLI="$T4_ROOT/bin/nao-skill.js"
[ -f "$CLI" ] || t4_blocked "bin/nao-skill.js 缺失"
C65_EXPECT_BLOCK='# >>> nao-fleet（工具层：机制包声明与入口，升级不产生提交）>>>
settings.json
nao-fleet.sh
# <<< nao-fleet <<<'

c65_run() { # <dir> <args...> → T4_RC/T4_OUT/T4_ERR
  local d="$1"; shift
  t4_run_in_dir "$d" node "$CLI" "$@" 
}
c65_check() { # <dir> → T4_RC/T4_OUT/T4_ERR（跑仓库机制 check，cwd=夹具）
  local d="$1"; shift
  t4_run_in_dir "$d" env -u NAO_STASH_ROOT "${T4_NAO_UNSET_ARGS[@]}" bash "$T4_ROOT/.agents/scripts/nao-fleet.sh" check -v "$@"
}
both() { printf '%s\n%s' "$T4_OUT" "$T4_ERR"; }
# check -v 会打印包根绝对路径；本仓目录名就叫 nao-fleet ⇒ A10e/f 的「无机制字样」断言
#   在路径层面恒红（与 #381 的 env 渗漏无关）。断言前把包根路径换成占位。
c65_scrub() { local s; s="$(both)"; s="${s//$T4_ROOT/<pkg>}"; s="${s//.nao-fleet/<fleetdir>}"; printf '%s' "$s"; }
pi_warn_n() { printf '%s\n' "$(both)" | grep -cE '^  ! \.pi/' || true; }
pi_warn_missing() { printf '%s\n' "$(both)" | grep -c '^  ! \.pi/\.gitignore 缺失' || true; }
pi_warn_uncovered() { printf '%s\n' "$(both)" | grep -c '^  ! \.pi/\.gitignore 未覆盖' || true; }
pi_warn_tracked() { printf '%s\n' "$(both)" | grep -c '^  ! \.pi/settings\.json 仍被 Git 跟踪' || true; }
md5f() { md5sum "$1" 2>/dev/null | awk '{print $1}'; }
mtimef() { stat -c %Y "$1" 2>/dev/null; }

# ---------------------------------------------------------------- A1 dry-run create
fx="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fx"
rm -f "$fx/.pi/.gitignore"
c65_run "$fx" init --dry-run
t4_assert_eq "0" "$T4_RC" "A1 --dry-run exit=0"
t4_assert_contains "$T4_OUT" ".pi/.gitignore: create（将写入：）" "A1/AC1 dry-run 明示 create"
t4_assert_contains "$T4_OUT" "# >>> nao-fleet（工具层：机制包声明与入口，升级不产生提交）>>>" "A1/AC1 dry-run 打印机制标记块（与真跑同源）"
t4_assert_contains "$T4_OUT" "    nao-fleet.sh" "A1/AC1 dry-run 含 nao-fleet.sh 行"
t4_assert_contains "$T4_OUT" "    # <<< nao-fleet <<<" "A1/AC1 dry-run 含结束标记"
t4_assert_absent "$fx/.pi/.gitignore" "A1 --dry-run 盘面零写入（文件不存在）"

# ---------------------------------------------------------------- A2 创建成功 + 只忽略两个名字
c65_run "$fx" init
t4_assert_eq "0" "$T4_RC" "A2 init exit=0"
t4_assert_file "$fx/.pi/.gitignore" "A2/AC1 创建 .pi/.gitignore"
t4_assert_eq "$C65_EXPECT_BLOCK" "$(cat "$fx/.pi/.gitignore")" "A2/AC1 内容 == 预期机制标记块（逐字）"
t4_assert_eq "0" "$(grep -c '\*' "$fx/.pi/.gitignore" || true)" "A2/AC8 内容不含通配（*）"
t4_assert_eq "1" "$(cd "$fx" && git check-ignore -q .pi/settings.json && echo 1 || echo 0)" "A2/AC8 settings.json 被忽略"
t4_assert_eq "1" "$(cd "$fx" && git check-ignore -q .pi/nao-fleet.sh && echo 1 || echo 0)" "A2/AC8 nao-fleet.sh 被忽略"
mkdir -p "$fx/.pi/other"; printf 'x\n' > "$fx/.pi/other/keep.txt"
t4_assert_eq "0" "$(cd "$fx" && git check-ignore -q .pi/other/keep.txt && echo 1 || echo 0)" "A2/AC8 其它 .pi 文件不被吞"

# ---------------------------------------------------------------- A3 已存在零写入（AC2 硬规则）
fx2="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fx2"
printf '*.log\n' > "$fx2/.pi/.gitignore"      # 不覆盖两个名字，也不得被改
m0="$(md5f "$fx2/.pi/.gitignore")"; t0="$(mtimef "$fx2/.pi/.gitignore")"; sleep 1
c65_run "$fx2" init
c65_run "$fx2" init -v
t4_assert_eq "0" "$T4_RC" "A3 已存在时 init -v exit=0"
t4_assert_eq "$m0" "$(md5f "$fx2/.pi/.gitignore")" "A3/AC2 已存在 ⇒ 内容 md5 不变（零写入）"
t4_assert_eq "$t0" "$(mtimef "$fx2/.pi/.gitignore")" "A3/AC2 已存在 ⇒ mtime 不变"
t4_assert_contains "$T4_OUT" "已存在，跳过（未改动）" "A3/AC2 -v 打一行「已存在，跳过（未改动）」"
# dry-run 也必须 skip
c65_run "$fx2" init --dry-run
t4_assert_contains "$T4_OUT" ".pi/.gitignore: skip（已存在，零写入）" "A3 --dry-run 对已存在报 skip"
t4_assert_eq "$m0" "$(md5f "$fx2/.pi/.gitignore")" "A3 dry-run 后内容仍不变"

# ---------------------------------------------------------------- A4 check 覆盖检测（双向）
# 先清空 info/exclude（init 会把入口加进去 ⇒ 否则「nao-fleet.sh 未覆盖」被它兜住，测不到双向）
: > "$fx2/.git/info/exclude"
c65_check "$fx2"
t4_assert_eq "0" "$T4_RC" "A4 未覆盖时 check rc=0（warn-only）"
t4_assert_contains "$(both)" ".pi/.gitignore 未覆盖 settings.json nao-fleet.sh" "A4/AC3 未覆盖 ⇒ 一条 warn 点名两名字"
t4_assert_eq "1" "$(pi_warn_uncovered)" "A4/AC3 未覆盖 ⇒ 未覆盖 warn 恰 1 条"
t4_assert_eq "1" "$(pi_warn_n)" "A4/AC3 未覆盖态 .pi warn 总数 = 1（无其它噪音）"
# 覆盖齐（只两行，**无机制标记块** ⇒ 覆盖检测不得按整段匹配）
printf 'settings.json\nnao-fleet.sh\n' > "$fx2/.pi/.gitignore"
c65_check "$fx2"
t4_assert_not_contains "$(both)" "未覆盖" "A4/AC3 覆盖齐 ⇒ 零 warn（双向）"
t4_assert_eq "0" "$(pi_warn_n)" "A4/AC3 覆盖齐且 pin 未跟踪 ⇒ .pi warn 总数 = 0"
# 只覆盖一个（settings.json）⇒ 恰 1 条未覆盖；不得因「已覆盖那个」再报
printf 'settings.json\n' > "$fx2/.pi/.gitignore"
c65_check "$fx2"
t4_assert_eq "1" "$(pi_warn_uncovered)" "A4/AC3 只覆盖一个 ⇒ 未覆盖 warn 恰 1 条"
t4_assert_contains "$(both)" "未覆盖 nao-fleet.sh" "A4/AC3 只覆盖一个 ⇒ 点名缺的那个"
# 缺失
rm -f "$fx2/.pi/.gitignore"
c65_check "$fx2"
t4_assert_contains "$(both)" ".pi/.gitignore 缺失" "A4/AC3 缺失 ⇒ 一条 warn（提示 init）"
t4_assert_eq "1" "$(pi_warn_missing)" "A4/AC3 缺失态 缺失 warn 恰 1 条"
t4_assert_eq "1" "$(pi_warn_n)" "A4/AC3 缺失态 .pi warn 总数 = 1"

# ---------------------------------------------------------------- A5 pin 仍 tracked（AC4）
fx3="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fx3"; c65_run "$fx3" init >/dev/null 2>&1
( cd "$fx3" && git add -f .pi/settings.json ) >/dev/null 2>&1
c65_check "$fx3"
t4_assert_contains "$(both)" ".pi/settings.json 仍被 Git 跟踪" "A5/AC4 tracked ⇒ warn"
t4_assert_contains "$(both)" "git rm --cached .pi/settings.json" "A5/AC4 给可复制命令"
# 主缺口（QA AC4）：覆盖齐 + pin 仍 tracked ⇒ **恰 1 条**，且必须是 tracked 那条；
#   若探针用 `git check-ignore -q`（不带 --no-index），tracked 文件恒判「未忽略」⇒ 2 条（红）。
t4_assert_eq "1" "$(pi_warn_tracked)" "A5/AC4 tracked warn 恰 1 条"
t4_assert_eq "1" "$(pi_warn_n)" "A5/AC4 覆盖齐+tracked ⇒ .pi warn 总数 = 1（不得掺未覆盖误报）"
t4_assert_eq "0" "$(pi_warn_uncovered)" "A5/AC4 覆盖齐时不得出现「未覆盖」（探针须 --no-index）"
( cd "$fx3" && git rm --cached -q .pi/settings.json ) >/dev/null 2>&1
c65_check "$fx3"
t4_assert_not_contains "$(both)" "仍被 Git 跟踪" "A5/AC4 移出索引 ⇒ 零 warn（双向）"
t4_assert_eq "0" "$(pi_warn_n)" "A5/AC4 覆盖齐+未 tracked ⇒ .pi warn 总数 = 0"

# ---------------------------------------------------------------- A6 .pi 只读失败不致命（AC5）
fx4="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fx4"; rm -f "$fx4/.pi/.gitignore"
chmod 0555 "$fx4/.pi"
c65_run "$fx4" init -v
rc4=$T4_RC; out4="$(both)"
chmod 0755 "$fx4/.pi"
t4_assert_eq "0" "$rc4" "A6/AC5 .pi 只读 ⇒ init rc=0（不致命）"
t4_assert_eq "1" "$(printf '%s\n' "$out4" | grep -c '写 .pi/.gitignore 失败' || true)" "A6/AC5 只给一行 warn"
t4_assert_file "$fx4/AGENTS.md" "A6/AC5 其余步骤照常完成（AGENTS.md 已生成）"

# ---------------------------------------------------------------- A7 非 git 仓探针零输出（AC3）
fx5="$(mktemp -d "$T4_CACHE_DIR/nogit65.XXXXXX")"
mkdir -p "$fx5/.pi"; printf '{"packages":["npm:nao-fleet@0.0.0"]}\n' > "$fx5/.pi/settings.json"
[ -e "$fx5/.git" ] || true
c65_check "$fx5"
t4_assert_not_contains "$(both)" ".pi/.gitignore" "A7/AC3 非 git 仓 ⇒ 探针零输出"

# ---------------------------------------------------------------- A8 缺 .pi 目录自动建 + A9 dry-run skip
fx6="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"
c65_run "$fx6" init
t4_assert_eq "0" "$T4_RC" "A8 无 .pi 目录 init exit=0"
t4_assert_dir "$fx6/.pi" "A8 .pi 目录自动创建"
t4_assert_file "$fx6/.pi/.gitignore" "A8 .gitignore 一并创建"
c65_run "$fx6" init --dry-run
t4_assert_contains "$T4_OUT" ".pi/.gitignore: skip（已存在，零写入）" "A9 dry-run 已存在 ⇒ skip"

# ---------------------------------------------------------------- A10 T618：声明缺失 / 未物化 / 版本不符 / 非舰队
pin_missing() { printf '%s\n' "$(both)" | grep -c '^  ! \.pi/settings\.json 缺失或未声明' || true; }
pin_unmat()   { printf '%s\n' "$(both)" | grep -c '机制包未物化' || true; }
pin_ver()     { printf '%s\n' "$(both)" | grep -c '机制包版本不符' || true; }
pin_total()   { printf '%s\n' "$(both)" | grep -cE '^  ! (\.pi/|机制包)' || true; }
GI_OK='# >>> nao-fleet（工具层：机制包声明与入口，升级不产生提交）>>>
settings.json
nao-fleet.sh
# <<< nao-fleet <<<'

# A10a 声明缺失：有机制痕迹（gitignore 机制块）但无 settings ⇒ 恰 1 条 + 恢复命令
fxa="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; mkdir -p "$fxa/.pi"; printf '%s\n' "$GI_OK" > "$fxa/.pi/.gitignore"
c65_check "$fxa"
t4_assert_eq "1" "$(pin_missing)" "A10a/AC1 声明缺失 ⇒ 恰 1 条 warn"
t4_assert_contains "$(both)" "pi install --local npm:nao-fleet@<版本>" "A10a/AC1 给可复制恢复命令"
t4_assert_eq "1" "$(pi_warn_n)" "A10a 该态 .pi warn 总数 = 1（无其它噪音）"
t4_assert_eq "0" "$T4_RC" "A10a/AC5 warn-only 不改 rc"

# A10b 已声明但未物化 ⇒ 恰 1 条 + pi update --extensions
fxb="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; mkdir -p "$fxb/.pi"
printf '%s\n' "$GI_OK" > "$fxb/.pi/.gitignore"
printf '{"packages":["npm:nao-fleet@9.9.9"]}\n' > "$fxb/.pi/settings.json"
c65_check "$fxb"
t4_assert_eq "1" "$(pin_unmat)" "A10b/AC2 已声明未物化 ⇒ 恰 1 条 warn"
t4_assert_contains "$(both)" "pi update --extensions" "A10b/AC2 给物化恢复命令"
t4_assert_eq "1" "$(pin_total)" "A10b 该态 pin/物化 warn 总数 = 1"
t4_assert_eq "0" "$T4_RC" "A10b/AC5 rc 不变"

# A10c 版本不符 ⇒ 恰 1 条（未物化不重复报）
fxc="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; mkdir -p "$fxc/.pi/npm/node_modules/nao-fleet"
printf '%s\n' "$GI_OK" > "$fxc/.pi/.gitignore"
printf '{"packages":["npm:nao-fleet@9.9.9"]}\n' > "$fxc/.pi/settings.json"
printf '{"name":"nao-fleet","version":"0.0.1"}\n' > "$fxc/.pi/npm/node_modules/nao-fleet/package.json"
c65_check "$fxc"
t4_assert_eq "1" "$(pin_ver)" "A10c/AC2 版本不符 ⇒ 恰 1 条 warn"
t4_assert_eq "0" "$(pin_unmat)" "A10c 版本不符不得同时报未物化"
t4_assert_eq "1" "$(pin_total)" "A10c 该态 pin/物化 warn 总数 = 1"

# A10d 正常态 ⇒ 恰 0 条 .pi warn（AC3）
fxd="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; t4_materialize "$fxd"; c65_run "$fxd" init >/dev/null 2>&1
c65_check "$fxd"
t4_assert_eq "0" "$(pin_missing)" "A10d/AC3 正常态 ⇒ 声明缺失 0"
t4_assert_eq "0" "$(pin_unmat)" "A10d/AC3 正常态 ⇒ 未物化 0"
t4_assert_eq "0" "$(pi_warn_n)" "A10d/AC3 正常态 ⇒ .pi warn 恰 0 条"

# A10f 编辑器 `.pi/.gitignore`（*.log）但无任何 nao 痕迹 ⇒ 不得当舰队仓（QA S6 缺陷）
fxf="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; mkdir -p "$fxf/.pi"; printf '*.log\n' > "$fxf/.pi/.gitignore"
c65_check "$fxf"
t4_assert_eq "0" "$(pi_warn_n)" "A10f/AC3 仅编辑器 .pi/.gitignore ⇒ .pi warn 0 条"
t4_assert_eq "0" "$(printf '%s\n' "$(c65_scrub)" | grep -c 'nao-fleet' || true)" "A10f 全文不得出现 nao-fleet"

# A10e 非舰队仓 ⇒ 零输出（防噪音 AC3）
fxe="$(t4_fixture)" || t4_abort "夹具创建失败（t4_fixture；T4_CACHE_DIR=$T4_CACHE_DIR）" "$?"; mkdir -p "$fxe/docs"; printf '# plain\n' > "$fxe/README.md"
c65_check "$fxe"
t4_assert_eq "0" "$(pi_warn_n)" "A10e/AC3 非舰队仓 ⇒ .pi warn 0 条（零输出）"
t4_assert_not_contains "$(c65_scrub)" "nao-fleet" "A10e 非舰队仓不得出现机制包字样"

t4_exit
