#!/usr/bin/env bash
# 用例 62 —— T605（Issue #307）帮助分级：顶层命令表 + `<命令> -h` 各自成篇
#
# 被测：`.agents/scripts/fleet/lib/help.sh`（帮助文案 + 命令清单单一事实）与
#   `.agents/scripts/nao-fleet.sh` 的用法分派（`usage` / 解析循环成员判定）。
# 文案源：`docs/T605-help-tiered/help-copy.md`（PM 交付物；本用例只判**结构**，不复制措辞 ——
#   措辞一致由「顶层表与子篇首行同源渲染」结构性保证，见 AC6 与变异②）。
#
# 断言分组（作用域写在标签里）：
#   AC1（顶层）：rc=0 · **渲染行数 ≤25** · 命令表恰 N 行（N = FLEET_COMMANDS 长度，8）·
#               每行「命令 + 非空描述」· 描述 ≤80 字符 · 用法 1 行 · 示例 3 行 · 退出码段 0/1/2/3 四码齐 · 前提指针
#   AC2（子篇）：8/8 各 rc=0 · 行数 ≤20 · 首行 = `nao-fleet.sh <命令> — <顶层句>` · 有用法行 · 示例 ≥2 ·
#               不含**其它命令的用法行特征串**（不判「不含别的命令名」：描述天然互提）· 不含顶层独有的
#               「退出码」表头 / 「详细前提…」指针行
#   AC3（异常）：清空 HERDR_ENV + 值非法（NAO_TERMINAL=tmux）时 `-h` 仍 rc=0（帮助不得降到端闸门之后）·
#               连跑两次逐字一致（确定性）· 帮助不写盘（夹具目录前后一致）
#   AC4（异常）：未知命令 rc 语义不变（0）+ 顶层表自带 `-h` 指路；非法组合（`ensure --json`）rc=1 + 指路 `-h`
#   AC5（边界）：顶层**不含**参数细节（`--task`/`--purge`/`--card`/`--trust-project`/`--json`/`--strict`/
#               `--session`/`--days`）；这些细节改在对应子篇断言（`ensure -h` / `logs -h`）
#   AC6（同源）：`FLEET_COMMANDS` 定义恰 1 处 · 顶层表命令行**由它生成**（函数体内 0 处硬编码命令行）·
#               入口解析循环 0 处逐命令 `case` 臂 · 顶层行集合 == 清单 == 有子篇的命令集合
#   变异（AC3/AC7/AC8 承重性自证，全部在整棵 `scripts/` 副本上做 —— 只 cp 入口会 source 失败 127 假绿）：
#     ① 副本在解析循环**之前**插 `[[ -z ${HERDR_ENV:-} ]] && exit 3` ⇒ AC3 的 rc=0 必红（证明帮助确实早于闸门）
#     ② 清单加一项（`bogus`）而不加描述/自篇 ⇒ 顶层出现空描述行 + `bogus -h` 非 0（证明单一事实承重）
#     ③ 改掉一条自篇分支名（`logs` ⇒ `logs-removed`）⇒ `logs -h` 非 0（证明「漏写帮助 ⇒ 必红」）
#     ④ 让自篇先打顶层全文 ⇒ 「不含其它命令用法特征串」必红（AC2 的正文判法承重）
#
# 行数口径（QA 2026-11-30 约束）：一律 `awk 'END{print NR}'` 数**渲染行**；
#   **不用** `printf … | wc -l`（顶层无尾空行 ⇒ 会多算 1，25/26 反复咬）。
# 夹具：`$T4_CACHE_DIR/lab62-$$` 下的整棵 scripts 副本（纯文件系统；不建 server / 不 exec pi / 零网络）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"
HELP_MOD="$T4_ROOT/.agents/scripts/fleet/lib/help.sh"
t4_assert_file "$FLEET" "前置：被测入口存在（nao-fleet.sh）"
t4_assert_file "$HELP_MOD" "前置：帮助模块存在（fleet/lib/help.sh）"

LAB="$T4_CACHE_DIR/lab62-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

t62_exit_trap() {
  local rc=$?
  trap - EXIT
  if [ "$rc" = "0" ]; then t4_cache_cleanup 2>/dev/null || true; fi
  exit "$rc"
}
trap t62_exit_trap EXIT

# 实测行数上限（PRD AC1 / AC2）
C62_TOP_CAP=25
C62_CMD_CAP=20
# 「命令行」形态（仅用于**源码扫描**：顶层表不得硬编码命令行）；输出面的行解析走 c62_section "命令"
C62_ROW_RE='^  [a-z][a-z-]*  +[^ ]'

T6_RC=0; T6_OUT=""; T6_ERR=""
c62_run() { # <入口> [参数…] —— 清 HERDR_*（缺端前提形态）；结果写 T6_RC/T6_OUT/T6_ERR
  local f="$1"; shift
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$T4_ROOT" && env "${T4_HERDR_UNSET_ARGS[@]}" bash "$f" "$@" ) >"$of" 2>"$ef"
  T6_RC=$?
  T6_OUT="$(cat "$of")"; T6_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}
c62_lines() { awk 'END{print NR}' <<< "$1"; }   # 渲染行数（QA 口径）
c62_section() { # <文本> <节名> → 该标题到下一个空行之间的正文（空行 = 节尾）
  printf '%s\n' "$1" | awk -v t="$2" '$0==t{f=1;next} f&&$0==""{exit} f{print}'
}
# 顶层命令表 = 「命令」段的全部非空行（**空描述行也在内**：清单加项而不给描述必须可见）
c62_rows() { c62_section "$1" "命令" | grep . || true; }
c62_row_cmd() { printf '%s\n' "$1" | sed -E 's/^  ([^ ]+).*$/\1/'; }
c62_row_cmds() { sed -E 's/^  ([^ ]+).*$/\1/'; }   # 行集合 → 命令名集合（stdin 过滤器）
c62_row_desc() { printf '%s\n' "$1" | sed -E 's/^  [^ ]+ *(.*)$/\1/'; }

# 命令清单（**从被测模块读**，不在此再写一份）：与顶层表 / 解析分派同一事实
CMDS=()
mapfile -t CMDS < <(bash -c 'source "$1" >/dev/null 2>&1 || exit 1; printf "%s\n" "${FLEET_COMMANDS[@]}"' _ "$HELP_MOD")
t4_assert_eq "$(printf '%s\n' "${CMDS[@]}" | grep -c .)" "${#CMDS[@]}" "AC6 前置：FLEET_COMMANDS 可读且非空（读 $HELP_MOD）"
for c in "${CMDS[@]}"; do
  t4_assert_match "$c" '^[a-z][a-z-]*$' "AC6 前置：命令名形如 [a-z][a-z-]*（成员判定的空格分隔安全）：$c"
done

C62_CMD_N="${#CMDS[@]}"
t4_assert_eq "11" "$C62_CMD_N" "AC6 一级命令数 = 11（check/start/status/tasks/ensure/close/logs/cleanup/session-start/usage/workbench；T629 增 tasks · T634 增 start · T687 增 usage · T698 增 workbench）"

# 各命令「用法行特征串」= 其自篇「用法」段首行的前三个 token（如 `nao-fleet.sh logs <角色>`）。
#   AC2 的「不含其它命令正文」判**特征串**而非命令名（描述天然互提，判名字必然误红）。
declare -A C62_SIG=()
for c in "${CMDS[@]}"; do
  c62_run "$FLEET" "$c" -h
  first_usage="$(c62_section "$T6_OUT" "用法" | head -1 | sed -E 's/^ +//')"
  C62_SIG[$c]="$(printf '%s' "$first_usage" | awk '{print $1" "$2" "$3}')"
done
t4_assert_eq "$C62_CMD_N" "$(for c in "${CMDS[@]}"; do printf '%s\n' "${C62_SIG[$c]}"; done | grep -c 'nao-fleet.sh ')" \
  "AC2 前置：$C62_CMD_N/$C62_CMD_N 个命令都取到用法行特征串（取不到 ⇒ 下面的互斥断言会空转）"
t4_assert_eq "$C62_CMD_N" "$(for c in "${CMDS[@]}"; do printf '%s\n' "${C62_SIG[$c]}"; done | sort -u | grep -c .)" \
  "AC2 前置：用法行特征串两两不同（同一串 ⇒ 互斥断言恒真）"

# ============================================================ AC1 顶层
c62_run "$FLEET" -h
TOP="$T6_OUT"
t4_assert_eq "0" "$T6_RC" "AC1 顶层 -h rc=0"
t4_assert_eq "" "$T6_ERR" "AC1 顶层 -h 无 stderr 输出"
t4_assert_le "$C62_TOP_CAP" "$(c62_lines "$TOP")" "AC1 顶层渲染行数 ≤25（awk END{print NR} 口径）"

C62_TOP_ROWS="$(c62_rows "$TOP")"   # 「命令」段逐行（空描述行不会被吞）
t4_assert_eq "$C62_CMD_N" "$(printf '%s\n' "$C62_TOP_ROWS" | grep -c .)" \
  "AC1/AC6 顶层命令表行数 == FLEET_COMMANDS 长度（$C62_CMD_N；多一行少一行 ⇒ 必红）"
t4_assert_eq "$(printf '%s\n' "${CMDS[@]}" | sort)" "$(printf '%s\n' "$C62_TOP_ROWS" | c62_row_cmds | sort)" \
  "AC6 顶层命令集合 == FLEET_COMMANDS 集合（单一事实：清单加项 ⇒ 顶层自动跟随）"
t4_assert_eq "" "$(printf '%s\n' "$C62_TOP_ROWS" | while IFS= read -r r; do [ -n "$r" ] || continue; [ -n "$(c62_row_desc "$r")" ] || c62_row_cmd "$r"; done)" \
  "AC1 顶层每行都有非空描述（空描述 = 清单有项、描述漏写 ⇒ 必红；变异②）"
declare -A C62_TOP_DESC=()
while IFS= read -r r; do
  [ -n "$r" ] || continue
  C62_TOP_DESC["$(c62_row_cmd "$r")"]="$(c62_row_desc "$r")"
done <<< "$C62_TOP_ROWS"
t4_assert_eq "" "$(printf '%s\n' "$C62_TOP_ROWS" | awk -v n=80 '{ d=$0; sub(/^  [a-z][a-z-]*  +/,"",d); if (length(d) > n) print length(d)": "$0 }')" \
  "AC1/AC5 描述行 ≤80 字符（AC5 可机判项）"

t4_assert_eq "1" "$(c62_section "$TOP" "用法" | grep -c .)" "AC1 用法段恰 1 行"
t4_assert_contains "$(c62_section "$TOP" "用法")" "-h" "AC1 用法行指路 -h（`加 -h 看该命令的用法与示例`）"
C62_EX="$(c62_section "$TOP" "示例")"
t4_assert_eq "3" "$(printf '%s\n' "$C62_EX" | grep -c .)" "AC1 示例段 3 行"
t4_assert_eq "3" "$(printf '%s\n' "$C62_EX" | grep -cE '^  nao-fleet\.sh [a-z]')" "AC1 示例行均可直接粘贴（`  nao-fleet.sh <命令> …`）"

C62_EXIT="$(c62_section "$TOP" "退出码")"
t4_assert_eq "1" "$(printf '%s\n' "$C62_EXIT" | grep -c .)" "AC1 退出码段存在（上限内可压 1 行 —— PM 2026-11-30 改判「四码齐」）"
for code in 0 1 2 3; do
  t4_assert_contains "$C62_EXIT" "$code " "AC1 退出码段含码 $code（四码齐：0/1/2/3）"
done
t4_assert_contains "$TOP" "README" "AC1 前提改指针：指向 README（运行前提全文不进顶层）"
t4_assert_contains "$TOP" "docs/INSTALL.md" "AC1 前提改指针：指向 docs/INSTALL.md"

# ============================================================ AC5 顶层不含参数细节
# PM 2026-11-30 收紧：顶层**不含任何 `--` 长旗标**（含示例段、无豁免）；唯一允许的短旗标 = 用法行的 `-h`。
#   判据用「长旗标形态」而非枚举表（枚举永远漏一个：QA 实测枚举先放过 `--list`，再放过 `--json` 类）。
#   判据 = QA 给的正则原样（`grep -oE ' --[a-z-]+'` 输出**必须为空**）；
#     不写枚举表：QA 实测枚举既漏 `--list` 也不覆盖将来新增的 `--xxx`。
c62_long_flags() { grep -oE ' --[a-z-]+' <<< "$1" || true; }
t4_assert_eq "" "$(c62_long_flags "$TOP")" \
  "AC5 顶层 0 个「 --xxx」长旗标（判据 grep -oE ' --[a-z-]+' 输出为空）"
t4_assert_contains "$(c62_section "$TOP" "用法")" "-h" "AC5 唯一允许的短旗标 -h 在用法行（指路）"
# 示例段金标（PM 文案：首例 `logs qa` 不带长旗标 —— 否则被 AC5 自己打红）
t4_assert_eq "  nao-fleet.sh ensure qa
  nao-fleet.sh ensure qa@main
  nao-fleet.sh logs qa" "$C62_EX" "AC5 顶层 3 条示例逐字（含「logs qa」无长旗标）"
c62_run "$FLEET" ensure -h
t4_assert_contains "$T6_OUT" "--card" "AC5 改判：ensure -h 含 --card"
t4_assert_contains "$T6_OUT" "--task" "AC5 改判：ensure -h 含 --task"
t4_assert_contains "$T6_OUT" "--trust-project" "AC5 改判：ensure -h 含 --trust-project"
t4_assert_contains "$T6_OUT" "NAO_TRUST_NEW_REPO" "AC5 改判：ensure -h 含等价环境变量 NAO_TRUST_NEW_REPO（旧顶层帮助原话迁移）"
c62_run "$FLEET" logs -h
t4_assert_contains "$T6_OUT" "--purge" "AC5 改判：logs -h 含 --purge"
t4_assert_contains "$T6_OUT" "--raw" "AC5 改判：logs -h 含 --raw"

# ============================================================ AC2 子篇（8/8）
for c in "${CMDS[@]}"; do
  c62_run "$FLEET" "$c" -h
  OUT="$T6_OUT"
  t4_assert_eq "0" "$T6_RC" "AC2 $c -h rc=0"
  t4_assert_le "$C62_CMD_CAP" "$(c62_lines "$OUT")" "AC2 $c -h 渲染行数 ≤20"
  t4_assert_eq "nao-fleet.sh $c — ${C62_TOP_DESC[$c]}" \
    "$(printf '%s\n' "$OUT" | head -1)" "AC2 $c 首行 = 「nao-fleet.sh <命令> — <顶层句>」（同源渲染，措辞不漂移）"
  t4_assert_ge 1 "$(c62_section "$OUT" "用法" | grep -c .)" "AC2 $c 有用法段（≥1 行）"
  t4_assert_contains "$(c62_section "$OUT" "用法")" "nao-fleet.sh $c" "AC2 $c 用法段点名自身命令"
  t4_assert_ge 2 "$(c62_section "$OUT" "示例" | grep -c .)" "AC2 $c 示例 ≥2 行（可粘贴）"
  t4_assert_eq "0" "$(printf '%s\n' "$OUT" | grep -c '^退出码$')" "AC2 $c 不含顶层独有的「退出码」表头"
  t4_assert_not_contains "$OUT" "详细前提（" "AC2 $c 不含顶层独有的前提指针行"
  foreign=""
  for o in "${CMDS[@]}"; do
    [ "$o" = "$c" ] && continue
    grep -qF -- "${C62_SIG[$o]}" <<< "$OUT" && foreign+=" $o"
  done
  t4_assert_eq "" "$(printf '%s' "$foreign" | sed 's/^ //')" \
    "AC2 $c 不含其它命令的用法行特征串（判特征串而非命令名；变异④）"
done

# `-h` 与 `--help` 等价（PRD §三：8 篇内两种写法同篇；避免用户分叉踩坑）
c62_run "$FLEET" --help
t4_assert_eq "$TOP" "$T6_OUT" "AC1 顶层 -h == --help（等价）"
for c in "${CMDS[@]}"; do
  c62_run "$FLEET" "$c" -h; A="$T6_OUT"
  c62_run "$FLEET" "$c" --help; B="$T6_OUT"
  t4_assert_eq "$A" "$B" "AC2 $c：-h == --help（等价）"
done

# ============================================================ AC6 同源（源码结构）
t4_assert_eq "1" "$(grep -c '^FLEET_COMMANDS=(' "$HELP_MOD" || true)" \
  "AC6 清单定义恰 1 处（FLEET_COMMANDS；两份硬编码守不住「漏写帮助 ⇒ 必红」）"
t4_assert_eq "1" "$(grep -c '^declare -A FLEET_CMD_DESC=' "$HELP_MOD" || true)" \
  "AC6 描述表定义恰 1 处（FLEET_CMD_DESC = 顶层句单一来源）"
t4_assert_eq "0" "$(sed -n '/^fleet_help_top()/,/^}/p' "$HELP_MOD" | grep -cE "$C62_ROW_RE" || true)" \
  "AC6 顶层表**命令行不硬编码**（fleet_help_top 体内 0 行命令行 ⇒ 必须由 FLEET_COMMANDS 生成）"
t4_assert_eq "0" "$(grep -cE '^    (check|status|ensure|close|logs|cleanup|session-start)\)' "$FLEET" || true)" \
  "AC6 入口解析循环无逐命令 case 臂（分派读 FLEET_COMMANDS 成员，新增命令不必改入口）"
t4_assert_eq "1" "$(grep -c 'FLEET_COMMANDS\[\*\]' "$FLEET" || true)" \
  "AC6 入口的成员判定恰 1 处（' \${FLEET_COMMANDS[*]} ' 子串匹配）"
t4_assert_ge 1 "$(grep -c 'FLEET_COMMANDS\[\*\]' "$HELP_MOD" || true)" \
  "AC6 子篇自派也按清单成员判定（fleet_help_cmd 内读 FLEET_COMMANDS）"

# ============================================================ AC3 端形态 / 零副作用
t4_assert_eq "0" "$T6_RC" "AC3 前置：上一步（logs -h）rc=0"
# ① 缺 HERDR_ENV（c62_run 已清 HERDR_*）+ 后端值非法（tmux）⇒ 帮助照打
C62_US="$T6_OUT"
of="$(mktemp)"; ef="$(mktemp)"
( cd "$T4_ROOT" && env "${T4_HERDR_UNSET_ARGS[@]}" NAO_TERMINAL=tmux bash "$FLEET" -h ) >"$of" 2>"$ef"
rc_bad=$?
t4_assert_eq "0" "$rc_bad" "AC3 NAO_TERMINAL=tmux（后端值非法）+ 缺 HERDR_ENV ⇒ -h 仍 rc=0（不得先撞端闸门）"
t4_assert_eq "$C62_TOP_ROWS" "$(c62_rows "$(cat "$of")")" "AC3 非法后端值下顶层表逐行一致（帮助内容不受端形态影响）"
t4_assert_eq "" "$(cat "$ef")" "AC3 非法后端值下 -h 无 stderr（不谎报失败）"
rm -f "$of" "$ef"
# ② 确定性
c62_run "$FLEET" -h; A1="$T6_OUT"
c62_run "$FLEET" -h; A2="$T6_OUT"
t4_assert_eq "$A1" "$A2" "AC3 连跑 2 次输出逐字一致（确定性）"
# ③ 零写盘：把**可能被写的两个根**（HOME 里的 .pi 配置面 + NAO_FLEET_META_DIR 状态面）都指进夹具再快照。
#   QA 打回点：原实现只快照 $LAB，而被测脚本的 cwd/HOME 在 $T4_ROOT ⇒ 目录集与写入面不相交 = 恒等空转。
C62_HOME="$LAB/home62"
C62_META="$C62_HOME/.local/state/nao-fleet"
mkdir -p "$C62_HOME/.pi" "$C62_META"
t4_assert_dir "$C62_META" "AC3 前置：夹具 meta 根已建（快照不为空集 —— 防空转）"
c62_run_isolated() { # 同 c62_run，但 HOME / NAO_FLEET_META_DIR 都指进夹具
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$T4_ROOT" && env "${T4_HERDR_UNSET_ARGS[@]}" HOME="$C62_HOME" NAO_FLEET_META_DIR="$C62_META" \
      bash "$FLEET" "$@" ) >"$of" 2>"$ef"
  T6_RC=$?; T6_OUT="$(cat "$of")"; T6_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}
SNAP62_BEFORE="$(find "$C62_HOME" | sort)"
t4_assert_ge 3 "$(printf '%s\n' "$SNAP62_BEFORE" | grep -c .)" "AC3 前置：快照覆盖 ≥3 条路径（HOME / .pi / meta）"
c62_run_isolated -h
t4_assert_eq "0" "$T6_RC" "AC3 隔离 HOME 下 -h 仍 rc=0"
t4_assert_eq "$SNAP62_BEFORE" "$(find "$C62_HOME" | sort)" \
  "AC3 打印帮助不写盘（HOME + NAO_FLEET_META_DIR 均指夹具，前后逐条一致）"
for c in "${CMDS[@]}"; do c62_run_isolated "$c" -h >/dev/null 2>&1; done
t4_assert_eq "$SNAP62_BEFORE" "$(find "$C62_HOME" | sort)" \
  "AC3 打印 8 篇子命令帮助同样不写盘（含 ensure/close 等有状态面的命令）"

# ============================================================ AC4 退出码语义不变 + 指路
c62_run "$FLEET" bogus-command
t4_assert_eq "0" "$T6_RC" "AC4 未知命令 rc 语义不变（现状 = 0，打印顶层表）"
t4_assert_contains "$T6_OUT" "-h" "AC4 未知命令的提示指路 -h（顶层表内建指路句）"
c62_run "$FLEET" ensure --json
t4_assert_eq "1" "$T6_RC" "AC4 非法组合 ensure --json ⇒ rc=1（用法守卫，语义不变）"
t4_assert_contains "$T6_ERR" "--json 仅用于 status" "AC4 非法组合点名违例开关"
t4_assert_contains "$T6_ERR" "-h" "AC4 用法错误提示指路 -h（文案新增，见 PR 描述的受影响断言清单）"
c62_run "$FLEET" --raw
t4_assert_eq "1" "$T6_RC" "AC4 非法组合 --raw（非 logs）⇒ rc=1"
t4_assert_contains "$T6_ERR" "-h" "AC4 _need_logs 的用法错同样指路 -h"

# ============================================================ 变异自证（整棵 scripts 副本）
c62_mut() { # <名> → 克隆整棵 scripts/ 并打印**副本脚本目录**（只 cp 入口会 source 失败 127 假绿 —— AC8）
  t4_fleet_clone "$T4_ROOT/.agents/scripts" "$LAB/$1/scripts" >/dev/null
  printf '%s' "$LAB/$1/scripts"
}

# ① AC3 承重：把端闸门提到解析循环之前 ⇒ 帮助被吃掉（rc=3）
M1_DIR="$(c62_mut m1-gate)"; M1="$M1_DIR/nao-fleet.sh"
t4_assert_file "$M1" "变异①：副本入口存在（$M1）"
t4_assert_file "$M1_DIR/fleet/lib/help.sh" "变异①：副本整棵 scripts 在场（含 fleet/lib/help.sh）"
awk '{ if ($0 ~ /^CMD=""; FORCE=false;/) { print "[[ -z ${HERDR_ENV:-} ]] && exit 3   # 变异：端闸门提到解析循环之前"; } print }' \
  "$M1" > "$M1.new" && mv "$M1.new" "$M1"
chmod +x "$M1"
c62_run "$M1" -h
t4_assert_eq "3" "$T6_RC" "变异① 闸门前置 ⇒ -h 被拦（rc=3）：证明真仓的 rc=0 依赖「帮助早于闸门」，不是恒真"
t4_assert_not_contains "$T6_OUT" "退出码" "变异① 闸门前置后帮助正文为空（不是「换个顺序照打」的假绿）"

# ② AC6 承重：清单加一项而不加描述/自篇 ⇒ 顶层空描述行 + 该命令 -h 非 0
M2_DIR="$(c62_mut m2-newcmd)"; M2="$M2_DIR/nao-fleet.sh"
sed -i 's/^FLEET_COMMANDS=(check /FLEET_COMMANDS=(bogus check /' "$M2_DIR/fleet/lib/help.sh"
t4_assert_contains "$(sed -n '/^FLEET_COMMANDS=/p' "$M2_DIR/fleet/lib/help.sh")" "bogus" "变异② 夹具自证：清单里已插入 bogus"
c62_run "$M2" -h
t4_assert_eq "0" "$T6_RC" "变异② 顶层仍可打印（新增项未崩）"
t4_assert_contains "$(c62_rows "$T6_OUT")" "bogus" "变异② 清单加项 ⇒ 顶层表自动多一行（单一事实生效，不需要改文案）"
t4_assert_eq "bogus" "$(printf '%s\n' "$(c62_rows "$T6_OUT")" | while IFS= read -r r; do [ -n "$r" ] || continue; [ -z "$(c62_row_desc "$r")" ] && c62_row_cmd "$r"; done)" \
  "变异② 该行描述为空 ⇒ 真仓断言「每行非空描述」必红（判据承重）"
c62_run "$M2" bogus -h
t4_assert_ne "0" "$T6_RC" "变异② 清单有项但无自篇 ⇒ bogus -h 非 0（fail loud，不回落到顶层表）"

# ③ AC8 承重：改掉一条自篇分支名 ⇒ 该命令 -h 非 0
M3_DIR="$(c62_mut m3-noarm)"; M3="$M3_DIR/nao-fleet.sh"
sed -i 's/^  logs) cat <<.EOF.$/  logs-removed) cat <<'"'"'EOF'"'"'/' "$M3_DIR/fleet/lib/help.sh"
t4_assert_eq "0" "$(grep -c '^  logs) cat' "$M3_DIR/fleet/lib/help.sh" || true)" "变异③ 夹具自证：logs 分支名已改掉"
c62_run "$M3" logs -h
t4_assert_ne "0" "$T6_RC" "变异③ 删掉 logs 的 -h 分派 ⇒ logs -h 非 0（AC8：漏写帮助必红）"
c62_run "$M3" -h
t4_assert_eq "0" "$T6_RC" "变异③ 顶层不受影响（仍 rc=0）"

# ④ AC2 承重·特征串判法：把**另一篇**的帮助正文灌进每个子篇 ⇒ 「不含其它命令用法特征串」必红
M4_DIR="$(c62_mut m4-foreign)"; M4="$M4_DIR/nao-fleet.sh"
# 注入方式：把 **logs 的用法行**塞进 cleanup 篇（不递归调用 ⇒ 只污染一篇；判据必须点出 logs）
awk '{ print } /^  nao-fleet.sh cleanup --session <名>$/ { print "  nao-fleet.sh logs <角色>   # 变异：另一篇的用法行" }' \
  "$M4_DIR/fleet/lib/help.sh" > "$M4_DIR/fleet/lib/help.sh.new" && mv "$M4_DIR/fleet/lib/help.sh.new" "$M4_DIR/fleet/lib/help.sh"
t4_assert_eq "1" "$(grep -c '变异：另一篇的用法行' "$M4_DIR/fleet/lib/help.sh" || true)" "变异④ 夹具自证：注入点恰 1 处"
c62_run "$M4" cleanup -h
t4_assert_eq "0" "$T6_RC" "变异④ 子篇仍可打印（rc=0）"
foreign4=""
for o in "${CMDS[@]}"; do
  [ "$o" = "cleanup" ] && continue
  grep -qF -- "${C62_SIG[$o]}" <<< "$T6_OUT" && foreign4+=" $o"
done
t4_assert_contains "$foreign4" "logs" \
  "变异④ cleanup 篇灌入 logs 正文 ⇒ 「不含其它命令用法特征串」必红（AC2 正文判法承重）"

# ⑤ AC2 承重·顶层全文判法：把**顶层表**灌进每个子篇 ⇒ 「不含顶层独有退出码表头」+ 行数上限必红
M5_DIR="$(c62_mut m5-toppaste)"; M5="$M5_DIR/nao-fleet.sh"
awk '{ print } /^  printf .nao-fleet.sh %s — %s/ { print "  fleet_help_top   # 变异：把顶层全文灌进每个子篇" }' \
  "$M5_DIR/fleet/lib/help.sh" > "$M5_DIR/fleet/lib/help.sh.new" && mv "$M5_DIR/fleet/lib/help.sh.new" "$M5_DIR/fleet/lib/help.sh"
c62_run "$M5" cleanup -h
t4_assert_eq "0" "$T6_RC" "变异⑤ 子篇仍可打印（rc=0）"
t4_assert_ge 1 "$(printf '%s\n' "$T6_OUT" | grep -c '^退出码$')" \
  "变异⑤ 子篇灌入顶层全文 ⇒ 「不含『退出码』表头」必红（AC2 的另一条正文判法）"
t4_assert_ge "$((C62_CMD_CAP + 1))" "$(c62_lines "$T6_OUT")" \
  "变异⑤ 行数同时顶破 ≤20 上限（$C62_CMD_CAP+1 行起；AC2 的行数判据承重）"

t4_exit
