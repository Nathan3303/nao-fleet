#!/usr/bin/env bash
# 用例 41 —— 纯 herdr 化（T555）
#
# PRD：docs/prds/2026-11-22-herdr-only.md（AC2/AC3/AC4/AC5/AC6/AC8）
# ADR：docs/adr/2026-11-22-herdr-only.md（supersede 2026-10-27-strict-tmux-pi）
# 判据：docs/reports/555-lite-spec.md（§2 退役清单 · §3 各态 wired · §4 静态 lint 设计 · §7 PM 拍板 D1–D5）
#
# 断言分组（编号 ↔ 依据）：
#   ①②③ 旧后端变量 fail loud（D2=rc2）：`ensure` / `check` / 任意子命令 ⇒ rc=2 + stderr **恰 1 行**含
#        「已移除」「herdr」，stdout 空，PATH 桩（herdr/tmux）**0 命中** ⇒ 守卫先于一切副作用
#   ④⑤  `cleanup -S`（AC4/D2）：rc=2 + 指路 `--session`；非 cleanup 子命令带 `-S` 同口径
#   ⑥   `cleanup` 缺 `--session` ⇒ rc=2（显式目标必给）
#   ⑦   `cleanup --session default` 无 `--force` ⇒ 拒；`--session <隔离名>` 空场 ⇒ effect=0（与 v0.27.0 一致）
#   ⑧   测试侧 S1 等价：`NAO_TEST_TERMINAL=<任意值>` ⇒ run.sh rc=1 + 指路（fail loud，不静默全跑）
#   ⑨   退役编号：`--case 12` ⇒ rc=1 + 「用例不存在」（**不得**退化为 PENDING/SKIP）
#   ⑩   退役面不存在（AC5/AC6）：`tests/t4/backends/`、`run-dual.sh`、`package.json:test:t4:full:dual`、
#       脚本内 `term-impl-tmux` 区间、run.sh 的 `PENDING|TMUX-ONLY` 概念
#   ⑪   AC8 静态 lint 正控（必红）：命令位 / 原样 `tmux)` 臂 / 比较式 / 单行 case 臂 / `herdr|tmux)` / `tmux*)` /
#        声明边界（`case "$TERM" in tmux)` —— P3-2 取「声明」方案，见 lib.sh 注释）
#   ⑫   AC8 守卫臂白名单（P3-1 双重条件）双向：真守卫（「已移除」+ `exit 2`）放行；
#        `;; esac # 已移除`（注释穿透）/ 只有文案无 `exit|return 2` / 改赋值式 ⇒ 必红
#   ⑬   AC8 静态 lint 负控（不红）：注释迁移提示 / `command -v tmux` / 注释旧命令 / 名册字段+宿主句柄 /
#        非 tmux case 臂（screen）/ `(herdr|tmux)` 正则字面量（`|` 臂判据的边界自证）
#   ⑭   AC8 正控（真件）：真脚本 + run.sh + 其余 `.agents/scripts/*.sh` 全部 0 命中
#   ⑮   D3 删除面：脚本无 `NAO_TMUX_LAYOUT|MAIN_WIDTH|MIN_PANE_WIDTH`，check 无「== tmux 布局 ==」节
#
# 零敏感值：本用例只造临时夹具（$T4_CACHE_DIR）；不写仓库、不碰真 herdr/tmux。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
source "$T4_ROOT/tests/t4/lib-backend.sh"

# ---------------------------------------------------------------- T603/AC1b：SKIP 站点 allowlist judge（判据与被测分离）
# 口径（QA §12.2）：**环境前提** SKIP 允许（27 3 处 / 32 2 处 / 41 0 处）；**夹具前提** SKIP 必红。
#   judge 在 lib-backend（`be_judge_skip_allowlist`，主键 = reason 串；行号只作红文案定位）。
#   本组把「静态 allowlist」与「行为面（新增一条 SKIP 是否被咬住）」两面合读，任一面单跑都可能空转。
C41_CASES="$T4_ROOT/tests/t4/cases"

FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"
FLEET_BUNDLE="$(t4_fleet_bundle "$T4_ROOT/.agents/scripts")"   # T567-A：只读内容断言按文件集（入口 + fleet/lib）
PATH="$T4_ROOT/tests/t4/fixtures/herdr-double:$PATH"; export PATH
LAB="$T4_CACHE_DIR/lab41-$$"; mkdir -p "$LAB/bin"
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }
# PATH 桩：记录每一次后端调用（守卫必须**先于**任何后端调用 ⇒ 日志 0 行）
CALL_LOG="$T4_CACHE_DIR/c41-calls-$$.log"; : > "$CALL_LOG"
cat > "$LAB/bin/herdr" <<SH
#!/usr/bin/env bash
printf 'herdr %s\n' "\$*" >> "$CALL_LOG"
exit 0
SH
cat > "$LAB/bin/tmux" <<SH
#!/usr/bin/env bash
printf 'tmux %s\n' "\$*" >> "$CALL_LOG"
exit 0
SH
chmod +x "$LAB/bin/herdr" "$LAB/bin/tmux"

c41() { # <env 前缀…> -- 由调用方内联；这里只做「干净环境 + PATH 桩」的统一入口
  ( cd "$T4_ROOT" && env "${T4_HERDR_UNSET_ARGS[@]}" \
      PATH="$LAB/bin:$PATH" PI_CODING_AGENT_DIR="$T4_CACHE_DIR/c41-pi" "$@" )
}

# ---------------------------------------------------------------- ①②③ 旧后端变量 ⇒ rc=2（D2）
mkdir -p "$T4_CACHE_DIR/c41-pi"
: > "$CALL_LOG"
t4_run_in_dir "$T4_ROOT" env "${T4_HERDR_UNSET_ARGS[@]}" NAO_TERMINAL=tmux PATH="$LAB/bin:$PATH" \
  PI_CODING_AGENT_DIR="$T4_CACHE_DIR/c41-pi" timeout 60 bash "$FLEET" ensure pm
t4_assert_eq "2" "$T4_RC" "① 旧后端变量 ensure ⇒ rc=2（D2：用法守卫，命令未执行）"
t4_assert_eq "" "$T4_OUT" "① stdout 为空（提示只走 stderr，不谎报结果）"
t4_assert_eq "1" "$(printf '%s\n' "$T4_ERR" | grep -c .)" "② stderr **恰 1 行**（D2 文案契约）"
t4_assert_match "$T4_ERR" '已移除 tmux 后端' "② stderr 点名「已移除 tmux 后端」"
t4_assert_match "$T4_ERR" 'herdr' "② stderr 指路唯一后端 herdr"
t4_assert_eq "0" "$(grep -c . "$CALL_LOG" || true)" "③ 零副作用：PATH 桩（herdr/tmux）0 命中"
t4_run_in_dir "$T4_ROOT" env "${T4_HERDR_UNSET_ARGS[@]}" NAO_TERMINAL=tmux PATH="$LAB/bin:$PATH" \
  PI_CODING_AGENT_DIR="$T4_CACHE_DIR/c41-pi" timeout 60 bash "$FLEET" check
t4_assert_eq "2" "$T4_RC" "① 旧后端变量 check ⇒ rc=2（与 ensure 同口径，不做「体检照跑」例外）"
t4_run_in_dir "$T4_ROOT" env NAO_TERMINAL=bogus PATH="$LAB/bin:$PATH" timeout 60 bash "$FLEET" status
t4_assert_eq "2" "$T4_RC" "① 其他非 herdr 值 ⇒ 同样 rc=2（不静默回落）"
t4_assert_eq "0" "$(grep -c . "$CALL_LOG" || true)" "③ 同口径零副作用（桩仍 0 命中）"

# ---------------------------------------------------------------- ④⑤⑥ cleanup 参数面（AC4）
t4_run_in_dir "$T4_ROOT" env NAO_TERMINAL=herdr timeout 60 bash "$FLEET" cleanup -S /tmp/c41-sock
t4_assert_eq "2" "$T4_RC" "④ cleanup -S ⇒ rc=2（旧实验场 socket 面已随 tmux 移除 —— AC4）"
t4_assert_contains "$T4_ERR" "--session" "④ 指路新写法 --session <名>（fail loud，不静默吞参）"
t4_assert_eq "1" "$(printf '%s\n' "$T4_ERR" | grep -c .)" "④ 提示恰 1 行"
# ---- ⑤ 前置（T603/AC1b · QA §3.3 M41-A1）：`-S` 守卫位于**前提闸门之后**（term_require 先于 -S 判）
#   ⇒ 必须给私有场前提（herdr-double 私有会话，真 server 不需要）。**唯一允许的修法 = 补前提**；
#   **禁**给 ⑤ 加 SKIP 分支 —— 那会让 AC2 变异（改坏 -S 守卫）在本形态失效（改坏也绿）。
BE_CACHE_ROOT="$T4_CACHE_DIR"
be_init "$LAB/s41" "nao-t4-41-$$" || { t4_bad "⑤ 前提：be_init 失败"; t4_exit; }
be_start_server >/dev/null || { t4_bad "⑤ 前提：herdr-double server 起不来"; t4_exit; }
P41_ROOT="$BE_CFGROOT"; P41_SESS="$BE_SESSION"
p41_env() { printf '%s\n' "NAO_TERMINAL=herdr" "HERDR_ENV=1" "HERDR_SESSION=$P41_SESS" \
  "HERDR_SOCKET_PATH=$P41_ROOT/herdr/sessions/$P41_SESS/herdr.sock" "XDG_CONFIG_HOME=$P41_ROOT"; }
run_p41() { # <fleet 脚本> [额外 env…]：统一「私有场前提 + timeout 60 + status -S」
  local script="$1"; shift
  t4_run_in_dir "$T4_ROOT" env $(p41_env) "$@" timeout 60 bash "$script" status -S /tmp/c41-sock
}
run_p41 "$FLEET"
t4_assert_ne "124" "$T4_RC" "⑤-超时态：命令未挂住（timeout 60 兜底 ⇒ 超时不许把整例拖死/中止）"
t4_assert_eq "2" "$T4_RC" "⑤ 非 cleanup 子命令带 -S ⇒ 仍 rc=2（既有守卫保留，同一口径）"
t4_assert_contains "$T4_ERR" "--session" "⑤ 守卫给指路（-S → --session；前提齐时也照旧 fail loud）"
# ② 失败有输出（守卫被删空）：探针必须**不再**得 2 ⇒ 证明 ⑤ 的 rc=2 承重（AC2 变异点）
M41="$LAB/mut41"; mkdir -p "$M41" && cp -r "$T4_ROOT/.agents" "$M41/.agents"
python3 - "$M41/.agents/scripts/nao-fleet.sh" <<'PYM41'
import sys, re
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
old=re.search(r'if \[\[ -n "\$\{CLEANUP_SOCK:-\}" \]\]; then.*?\nfi\n', s, re.S)
assert old, 'mutation anchor missing (nao-fleet.sh -S guard)'
open(p,'w',encoding='utf-8').write(s[:old.start()] + s[old.end():])
PYM41
t4_assert_eq "0" "$(grep -cF 'if [[ -n "${CLEANUP_SOCK:-}" ]]; then' "$M41/.agents/scripts/nao-fleet.sh" || true)" \
  "⑤-变异自证A：副本的 -S 守卫块已删空（按守卫结构判，不按文案判 —— 文案在 help 里还有一处）"
run_p41 "$M41/.agents/scripts/nao-fleet.sh"
t4_assert_ne "2" "$T4_RC" "⑤-失败有输出态：守卫删空 ⇒ rc ≠ 2（⑤ 的 rc=2 确实由守卫产生）"
# ③ 失败无输出（静默）：守卫改成静默 exit 0 ⇒ rc=0 且 stderr 空（比报错更重，必须被 ⑤ 拦下）
M41B="$LAB/mut41b"; mkdir -p "$M41B" && cp -r "$T4_ROOT/.agents" "$M41B/.agents"
python3 - "$M41B/.agents/scripts/nao-fleet.sh" <<'PYM41B'
import sys, re
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
old=re.search(r'if \[\[ -n "\$\{CLEANUP_SOCK:-\}" \]\]; then.*?\nfi\n', s, re.S)
assert old, 'mutation anchor missing'
open(p,'w',encoding='utf-8').write(s[:old.start()] + 'if [[ -n "${CLEANUP_SOCK:-}" ]]; then exit 0; fi\n' + s[old.end():])
PYM41B
t4_assert_eq "1" "$(grep -c 'then exit 0; fi' "$M41B/.agents/scripts/nao-fleet.sh" || true)" \
  "⑤-变异自证B：副本的 -S 守卫改成静默 exit 0"
run_p41 "$M41B/.agents/scripts/nao-fleet.sh"
t4_assert_eq "0" "$T4_RC" "⑤-失败无输出态：静默守卫 ⇒ rc=0（不是 2）"
t4_assert_eq "0" "$(printf '%s\n' "$T4_ERR" | grep -c . || true)" \
  "⑤-失败无输出态：stderr 为空（静默失败形态 —— ⑤ 的「rc=2 + 指路」判据把它判红）"
# ④ 无凭据（前提闸门先于 -S 守卫）：显式清 HERDR_* ⇒ rc=3 + 点名缺 HERDR_ENV（这是 wired 正控，不是 SKIP）
t4_run_in_dir "$T4_ROOT" env "${T4_HERDR_UNSET_ARGS[@]}" NAO_TERMINAL=herdr timeout 60 bash "$FLEET" status -S /tmp/c41-sock
t4_assert_eq "3" "$T4_RC" "⑤-无凭据态：清掉 HERDR_* ⇒ rc=3（前提闸门先于 -S 守卫 —— 现行序秩序）"
t4_assert_contains "$T4_ERR" "HERDR_ENV=1 缺失" "⑤-无凭据态：点名缺 HERDR_ENV（可诊断，不是笼统 3）"
be_teardown >/dev/null 2>&1 || true
t4_run_in_dir "$T4_ROOT" env NAO_TERMINAL=herdr timeout 60 bash "$FLEET" cleanup
t4_assert_eq "2" "$T4_RC" "⑥ cleanup 缺 --session ⇒ rc=2（显式目标必给）"
t4_assert_contains "$T4_ERR" "--session" "⑥ 缺参给可执行指路"

# ---------------------------------------------------------------- ⑦ cleanup --session 行为（D5：逐字一致）
PATH="$T4_ROOT/tests/t4/fixtures/herdr-double:$PATH"; export PATH
BE_CACHE_ROOT="$T4_CACHE_DIR"
be_init "$LAB" "lab" || { t4_bad "be_init 失败"; t4_exit; }
be_ensure_scene || { t4_bad "be_ensure_scene 失败"; t4_exit; }
BE_FLEET_NO_HANDLES=1 be_run_fleet "$LAB" cleanup --session default
t4_assert_eq "2" "$BE_RC" "⑦ cleanup --session default 无 --force ⇒ 拒（BR9，不碰用户会话）"
be_run_fleet "$LAB" cleanup --session "$BE_SESSION"
t4_assert_eq "0" "$BE_RC" "⑦ cleanup --session <隔离名>（空场）⇒ rc=0（幂等 effect=0）"
t4_assert_match "$BE_OUT" 'effect=(0|已消失)' "⑦ 明确报 effect（0 = 无动作 / 已消失 = 真拆；判 effect 不看 rc）"
be_teardown >/dev/null 2>&1 || true

# ---------------------------------------------------------------- ⑧ 测试侧 fail loud（§0）
t4_run_in_dir "$T4_ROOT" env NAO_TEST_TERMINAL=tmux timeout 120 bash tests/t4/run.sh --list
t4_assert_eq "1" "$T4_RC" "⑧ NAO_TEST_TERMINAL=tmux ⇒ run.sh rc=1（测试侧 S1 等价，fail loud）"
t4_assert_contains "$T4_ERR" "已移除" "⑧ stderr 点名「已移除」（不静默按 herdr 跑）"
t4_assert_contains "$T4_ERR" "herdr 是唯一后端" "⑧ 指路唯一后端 herdr"
t4_run_in_dir "$T4_ROOT" env NAO_TEST_TERMINAL=herdr timeout 120 bash tests/t4/run.sh --list
t4_assert_eq "1" "$T4_RC" "⑧ 反向对照：开关本身已删除 ⇒ 任意非空值（含 herdr）一律拒（不保留「合法取值」）"

# ---------------------------------------------------------------- ⑨ 退役编号（§3 态 6）
t4_run_in_dir "$T4_ROOT" timeout 120 bash tests/t4/run.sh --case 12
t4_assert_eq "1" "$T4_RC" "⑨ --case 12（已退役）⇒ rc=1（参数错误，不跑）"
t4_assert_contains "$T4_ERR" "用例不存在" "⑨ 明确报「用例不存在」（不得退化为 PENDING/SKIP）"
t4_assert_not_contains "$T4_OUT" "PENDING" "⑨ 输出无 PENDING 概念（登记集已删 —— D4）"
t4_assert_not_contains "$T4_OUT" "SKIP" "⑨ 也不伪装成 SKIP"

# ---------------------------------------------------------------- ⑩ 退役面不存在（AC5/AC6）
t4_assert_absent "$T4_ROOT/tests/t4/backends" "⑩ 登记集目录 tests/t4/backends/ 已删（D4）"
t4_assert_absent "$T4_ROOT/tests/t4/run-dual.sh" "⑩ run-dual.sh 已删（单后端后双跑编排无对象）"
t4_assert_eq "0" "$(node -e 'const p=require(process.argv[1]);process.stdout.write(Object.keys(p.scripts).includes("test:t4:full:dual")?"1":"0")' "$T4_ROOT/package.json")" \
  "⑩ package.json 无 test:t4:full:dual script（防复活）"
t4_assert_eq "0" "$(grep -c 'term-impl-tmux' "$FLEET_BUNDLE" || true)" "⑩ 脚本内 term-impl-tmux 区间标记 0 处"
t4_assert_eq "0" "$(grep -vE '^[[:space:]]*#' "$T4_ROOT/tests/t4/run.sh" | grep -cE 'PENDING|TMUX-ONLY' || true)" \
  "⑩ run.sh 逻辑面无 PENDING/TMUX-ONLY（注释里的历史注记允许保留）"
t4_assert_absent "$T4_ROOT/tests/t4/cases/12-derived-pane-window.sh" "⑩ 用例 12 文件已删（退役不复用编号）"
t4_assert_absent "$T4_ROOT/tests/t4/cases/25-layout-guard-capacity.sh" "⑩ 用例 25 文件已删（D3 整组删）"

# ---------------------------------------------------------------- ⑪⑫⑬ AC8 静态 lint 双向
t4_assert_eq "" "$(t4_scan_tmux_residue "$T4_ROOT/.agents/scripts")" "⑭ 正控（真件）：入口 + fleet/lib 文件集 0 处旧面残留"
t4_assert_eq "" "$(t4_scan_tmux_residue "$T4_ROOT/tests/t4/run.sh")" "⑭ 正控（真件）：run.sh 0 处旧面残留"
for _s in "$T4_ROOT"/.agents/scripts/*.sh "$T4_ROOT"/.agents/scripts/fleet/lib/*.sh; do
  t4_assert_eq "" "$(t4_scan_tmux_residue "$_s")" "⑭ 正控（真件）：$(basename "$_s") 0 处旧面残留"
done
# --- ⑪ 正控：三种**真实复活形态**（T555/QA P2-2；旧 lint 只认命令位与赋值字面量 ⇒ 全放过）---
NEG41="$(mktemp "$T4_CACHE_DIR/c41-neg-XXXXXX.sh")"

# ⑪-a 原样 `tmux)` 臂（无「已移除」文案）⇒ 必红（不改写成 lint 认识的其他形状）
cat > "$NEG41" <<'SH'
case "${NAO_TERMINAL:-}" in
  tmux) printf 'tmux 回退已启用\n' >&2; return 0 ;;
esac
SH
out="$(t4_scan_tmux_residue "$NEG41")"
t4_assert_ne "" "$out" "⑪-a 正控（必红）：原样「tmux)」分支 ⇒ 命中（旧 lint 此处漏判）"
t4_assert_match "$out" '^2:tmux\)' "⑪-a 命中带**行号 + 原文**（可定位）"

# ⑪-b 比较式（含参数展开默认值）⇒ 必红
cat > "$NEG41" <<'SH'
if [ "${NAO_TERMINAL:-herdr}" = "tmux" ]; then :; fi
SH
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑪-b 正控（必红）：\`[ \"\${NAO_TERMINAL:-herdr}\" = \"tmux\" ]\` 比较式 ⇒ 命中"
printf 'if [ "$NAO_TERMINAL" != tmux ]; then :; fi\n' > "$NEG41"
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑪-b2 正控（必红）：\`\"$NAO_TERMINAL\" != tmux\`（短路/反向比较同样禁止）"

# ⑪-c 单行 case 臂 + 臂内命令位调用 ⇒ 必红
printf 'case "$BE" in tmux) exec tmux new -s nao ;; esac\n' > "$NEG41"
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑪-c 正控（必红）：单行 \`case … in tmux) exec tmux …\` ⇒ 命中"

# ⑪-d 臂前缀带 `|` 且处于 `case … in` 形态 ⇒ 必红（QA P3-1 漏判形态之一）
printf 'case "$BE" in herdr|tmux) printf x ;; esac\n' > "$NEG41"
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑪-d 正控（必红）：\`case … in herdr|tmux)\` ⇒ 命中"
# ⑪-e glob 臂 `tmux*)` ⇒ 必红（QA P3-1 漏判形态之二）
printf 'case "$NAO_TERMINAL" in tmux*) printf x ;; esac\n' > "$NEG41"
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑪-e 正控（必红）：\`tmux*)\` glob 臂 ⇒ 命中"
# ⑪-f 声明边界（P3-2 取「声明」方案）：`case "$TERM" in tmux)` 同样红 —— 它本身就是按 tmux 分支
printf 'case "$TERM" in tmux) : ;; esac\n' > "$NEG41"
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" '⑪-f 已声明边界（必红）：`case "$TERM" in tmux)` ⇒ 命中（迁移建议：`command -v tmux`）'

# ⑫ 守卫臂白名单（P3-1：文案 + 真出口 exit/return 2，且先剥注释、截到 `;;`）
NEG41B="$T4_CACHE_DIR/c41-neg-b.sh"
sed 's/^    tmux)$/    NAO_TERMINAL=tmux) :/' "$(t4_fleet_file_for "$T4_ROOT/.agents/scripts" term_backend)" > "$NEG41B"
out="$(t4_scan_tmux_residue "$NEG41B")"
t4_assert_ne "" "$out" "⑫ 正控②（必红）：守卫改回赋值式分支 ⇒ 命中规则②"
t4_assert_match "$out" 'NAO_TERMINAL=tmux' "⑫ 命中并回显该字面量"
t4_assert_eq "" "$(t4_scan_tmux_residue "$T4_ROOT/.agents/scripts")" "⑫ 守卫臂（原样，含「已移除」文案）⇒ 白名单放行（真件 0 命中）"
NEG41D="$T4_CACHE_DIR/c41-neg-d.sh"
sed "s/已移除 tmux 后端/旧后端/" "$(t4_fleet_file_for "$T4_ROOT/.agents/scripts" term_backend)" > "$NEG41D"
out="$(t4_scan_tmux_residue "$NEG41D")"
t4_assert_ne "" "$out" "⑫-b 正控（必红）：守卫臂摘掉「已移除」文案 ⇒ \`tmux)\` 臂立刻命中（白名单非恒放行）"
t4_assert_match "$out" '^[0-9]+:tmux\)' "⑫-b 命中点正是守卫臂（行号 + 原文）"
# ⑫-c 注释穿透回归（QA P3-1 实测假绿）：`;; esac # 已移除` ⇒ 必红
printf 'case "$BE" in tmux) printf x ;; esac  # 已移除\n' > "$NEG41"
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑫-c 正控（必红）：\`;; esac  # 已移除\` 不得穿透白名单（先剥注释再截 \`;;\`）"
# ⑫-d 只有文案、没有 fail loud 出口 ⇒ 必红（`return 0` 不是守卫）
cat > "$NEG41" <<'SH'
case "$NAO_TERMINAL" in
  tmux) printf '已移除 tmux 后端\n' >&2; return 0 ;;
esac
SH
t4_assert_ne "" "$(t4_scan_tmux_residue "$NEG41")" "⑫-d 正控（必红）：臂体含「已移除」但出口是 \`return 0\` ⇒ 仍红（白名单要求 \`exit|return 2\`）"
# ⑫-e 真守卫形态（文案 + exit 2）⇒ 放行（白名单做活：防做死导致真件误报）
cat > "$NEG41" <<'SH'
case "${NAO_TERMINAL:-}" in
  tmux) printf '已移除 tmux 后端：唯一后端 = herdr\n' >&2; exit 2 ;;
esac
SH
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" "⑫-e 负控（不红）：真守卫（「已移除」+ \`exit 2\`）⇒ 白名单放行"

# --- ⑬ 负控（不红）---
printf '# 迁移提示：旧版可 `command -v tmux` 判断是否装过 tmux（本版已不调用）\n' > "$NEG41"
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" "⑬-a 负控（不红）：注释里的迁移提示不误伤"
printf '%s\n' 'command -v tmux >/dev/null 2>&1 && echo 旧版 tmux 已移除' > "$NEG41"
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" "⑬-b 负控（不红）：\`command -v tmux\` 探测（迁移诊断）不误伤"
printf '%s\n' '# tmux list-panes  # 迁移指路示例' > "$NEG41"
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" "⑬-c 负控（不红）：注释里的旧命令示例不误伤"
printf 'X=1  # 名册字段 "tmuxPane" 是外部契约\n_TERM_HOST_HANDLE_VARS=(TMUX TMUX_PANE TMUX_TMPDIR)\n' > "$NEG41"
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" "⑬-d 负控（不红）：名册字段与宿主句柄名表在白名单内"
printf 'case "$TERM" in screen) : ;; esac\n' > "$NEG41"
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" "⑬-e 负控（不红）：非 tmux 的 case 臂（screen）不误伤"
# ⑬-f `|` 臂判据的边界自证：`(herdr|tmux)` 正则字面量（不在 case 形态）不红
printf 'decl="$(printf %%s "$line" | grep -oE "\''默认(后端)?(herdr|tmux)\''" | head -1)"\n' > "$NEG41"
t4_assert_eq "" "$(t4_scan_tmux_residue "$NEG41")" '⑬-f 负控（不红）：`(herdr|tmux)` 正则字面量不误伤（`|` 只在 `case … in` 形态算臂）'
rm -f "$NEG41"

# ---------------------------------------------------------------- ⑮ D3 删除面
t4_assert_eq "0" "$(grep -cE 'NAO_TMUX_LAYOUT|NAO_TMUX_MAIN_WIDTH|NAO_TMUX_MIN_PANE_WIDTH' "$FLEET_BUNDLE" || true)" \
  "⑮ 死配置整组删：脚本内 NAO_TMUX_LAYOUT / MAIN_WIDTH / MIN_PANE_WIDTH 0 处（D3）"
t4_assert_eq "0" "$(grep -c '== tmux 布局 ==' "$FLEET_BUNDLE" || true)" "⑮ check 的「== tmux 布局 ==」节已删（D3）"
t4_assert_eq "0" "$(grep -cE 'main_row2_geom|_layout_checksum|build_main_row2_layout' "$FLEET_BUNDLE" || true)" \
  "⑮ tmux 布局几何函数（checksum / main-row2 算式）已整组删"

# ---------------------------------------------------------------- T603/AC1b judge（静态 allowlist + 变异 + 行为面）
t4_assert_eq "" "$(be_judge_skip_allowlist "$C41_CASES")" \
  "AC1b-B2 真件（静态）：27/32/41 的 SKIP 站点全部落**环境前提** allowlist（夹具前提 0 处）"
t4_assert_eq "0" "$(grep -cE '^[[:space:]]*t4_skip' "$C41_CASES"/41-*.sh || true)" \
  "AC1b-B2 真件（静态）：cases/41 零 SKIP 站点（⑤ 只许补前提）"
# 变异副本：往 32 的夹具前提处注入一条 SKIP ⇒ judge 必须命中并给固定文案（行号只作定位）
# 副本必须落在「有 lib.sh 的兄弟目录」下（用例靠 `$(dirname $0)/../lib.sh`，裸放会变成无 lib 脚本）
MUT_CASES_ROOT="$T4_CACHE_DIR/cases-copy-$$"
mkdir -p "$MUT_CASES_ROOT/cases" && cp "$T4_ROOT"/tests/t4/lib*.sh "$MUT_CASES_ROOT/"
MUT_CASES="$MUT_CASES_ROOT/cases"
cp "$C41_CASES"/27-*.sh "$C41_CASES"/32-*.sh "$C41_CASES"/41-*.sh "$MUT_CASES"/
python3 - "$MUT_CASES/32-real-herdr-roundtrip.sh" <<'PYAC1B'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
anchor='t4_assert_eq "22" "$PROTO" "① 前提：herdr protocol=22（AC1.5 第一类）"\n'
assert anchor in s, 'mutation anchor missing'
open(p,'w',encoding='utf-8').write(s.replace(anchor, anchor + 't4_skip "夹具缺 trust-gated 仓库（变异注入）"\n', 1))
PYAC1B
t4_assert_eq "1" "$(grep -c '夹具缺 trust-gated 仓库（变异注入）' "$MUT_CASES/32-real-herdr-roundtrip.sh" || true)" \
  "AC1b-B2 变异自证：副本已注入 1 条夹具前提 SKIP（判据非空转）"
C41_BAD="$(be_judge_skip_allowlist "$MUT_CASES")"
t4_assert_contains "$C41_BAD" "夹具缺陷不得洗成免检（AC1b）：cases/32" \
  "AC1b-B2 变异：judge 命中并给固定红文案（含 cases/32 与行号定位）"
t4_assert_contains "$C41_BAD" "夹具缺 trust-gated 仓库" "AC1b-B2 变异：红文案回显该站点原文（可定位到具体断言）"
t4_assert_eq "1" "$(printf '%s\n' "$C41_BAD" | grep -c . || true)" "AC1b-B2 变异：命中恰 1 处（不多报环境前提站点）"
# 行为面（B3）：同一条变异**真跑** ⇒ 以整例 SKIP 退出（rc=77）⇒ 32 的「0 SKIP」行为判据必红
MUT_B1_LOG="$T4_CACHE_DIR/mut-32-b1-$$.log"
env "${T4_HERDR_UNSET_ARGS[@]}" timeout 120 bash "$MUT_CASES/32-real-herdr-roundtrip.sh" >"$MUT_B1_LOG" 2>&1
MUT_B1_RC=$?
t4_assert_eq "77" "$MUT_B1_RC" "AC1b-B3 行为负控：变异件整例 SKIP ⇒ rc=77（真件 rc=0）"
t4_assert_eq "1" "$(grep -cE '^[[:space:]]*SKIP:' "$MUT_B1_LOG" || true)" \
  "AC1b-B3 行为负控：整例 SKIP: 行恰 1（行为面与静态面同样咬得住）"
t4_assert_eq "1" "$(grep -cE '^  \[PASS\]' "$MUT_B1_LOG" || true)" \
  "AC1b-B3 行为负控：早退 ⇒ 只剩门前的协议断言 1 条 PASS（不是「先跳过再声称覆盖」）"
t4_assert_eq "0" "$(grep -cE '^  \[PASS\] ③' "$MUT_B1_LOG" || true)" \
  "AC1b-B3 行为负控：门后的布局/生命周期组 0 条 PASS（确实没跑）"

t4_exit
