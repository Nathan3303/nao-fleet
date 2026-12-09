#!/usr/bin/env bash
# 用例 60 —— T583-C（Issue #299）三道闸的持久用例：G1 清单计数 · G2 ADR 结构 · G3 release notes 编号
#
# 被测：`.agents/scripts/fleet/lib/check.sh` 的 `check_checklist_counts` / `check_adr_structure` /
#   `check_release_notes_probe`（warn-only：不改 rc、不计 warn 计数、零违规 ⇒ 零输出、明细在 -v）。
# 判据：
#   G1 ① 段头数字改错 ⇒ 恰 1 条提示（**逐段配对**：其余段头不受牵连）② 还原 ⇒ 零输出
#       ③ 本仓（三清单全一致）⇒ 零输出 ④ 提示不计入 warn= 计数
#   G2 ⑤ 追溯面内违规 ADR ⇒ 提示 ⑥ 良构 ADR ⇒ 不提示 ⑦ 非日期文件名（adr-index 骨架形）⇒ 不误判
#       ⑧ 老日期 ⇒ 不追溯 ⑨ -v 点名缺节 ⑭ 任务目录 adr-*.md 同判（违规提示 / 良构不提示）
#   G3 ⑩ 正文内部编号 ⇒ 提示 ⑪ 状态行 / 元数据行 / 技术细节段豁免（判 2 行不是 3+ 行）
#       ⑫ 老日期 notes ⇒ 不追溯
#   汇 ⑬ 本仓 check 与「三探针关闭」副本 md5 逐字一致（既有 golden 不受影响）
# 负控（判据非空转）：
#   N1 删 `check_checklist_counts || true` 调用 ⇒ ① 的提示必消失
#   N2 删 `check_release_notes_probe || true` 调用 ⇒ ⑩ 的提示必消失
#   N3 摘要计数排除名单去掉 `^  ! 清单计数` ⇒ ④ 必红（warn= 出现）
#
# 后端无关（只跑 bash + 夹具 `.agents`，不建 tmux/herdr；不 exec 真 pi）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

FLEET_REAL="$T4_ROOT/.agents/scripts/nao-fleet.sh"
t4_assert_file "$FLEET_REAL" "前置：被测脚本存在"

LAB="$T4_CACHE_DIR/lab60-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }
mkdir -p "$LAB/docs/adr" "$LAB/docs/TX60-gate" || t4_bad "夹具：建 docs 失败"

t60_exit_trap() {
  local rc=$?
  trap - EXIT
  if [ "$rc" = "0" ]; then t4_cache_cleanup 2>/dev/null || true; fi
  exit "$rc"
}
trap t60_exit_trap EXIT

t60_check() { # <根> [额外 env...] → 输出（rc 见返回值）
  local root="$1"; shift
  ( cd "$root" && env -u NAO_STASH_ROOT "$@" bash .agents/scripts/nao-fleet.sh check 2>&1 )
}
t60_g1()  { printf '%s\n' "$1" | grep -c '^  ! 清单计数' || true; }
t60_g2()  { printf '%s\n' "$1" | grep -c '^  ! ADR 结构' || true; }
t60_g3()  { printf '%s\n' "$1" | grep -c '^  ! release notes' || true; }

# ---------------------------------------------------------------- G1 ① 段头数字改错 ⇒ 恰 1 条（逐段配对）
PM_CL="$LAB/.agents/checklists/pm.md"
t4_assert_contains "$(cat "$PM_CL")" "完整 18 项" "① 前置：夹具红线段头 = 18（与仓库同源）"
sed -i 's/## 硬性红线（完整 18 项）/## 硬性红线（完整 17 项）/' "$PM_CL"
OUT1="$(t60_check "$LAB")"; RC1=$?
t4_assert_eq "0" "$RC1" "G1① 段头改错：check rc=0（warn-only 不改 rc）"
t4_assert_eq "1" "$(t60_g1 "$OUT1")" "G1① 恰 1 条提示（pm.md 多段 ⇒ 逐段配对，不全文计数）"
t4_assert_contains "$OUT1" "pm.md 段「硬性红线（完整 17 项）」声明 17 项，实际 18 行" "G1① 点名段头与两侧数字"

# ---------------------------------------------------------------- G1 ② warn= 不被污染
t4_assert_not_contains "$OUT1" "warn=" "G1② 摘要不出现 warn=（探针提示不计入 warn 计数）"
t4_assert_contains "$OUT1" "check: OK · roles=" "G1② 摘要行仍在（rc=0 正常路径）"

# ---------------------------------------------------------------- G1 ③ 还原 ⇒ 零输出
sed -i 's/## 硬性红线（完整 17 项）/## 硬性红线（完整 18 项）/' "$PM_CL"
OUT2="$(t60_check "$LAB")"
t4_assert_eq "0" "$(t60_g1 "$OUT2")" "G1③ 还原段头 ⇒ 清单计数零输出"

# ---------------------------------------------------------------- G2 ⑤ 追溯面内违规 ADR ⇒ 提示
BAD_ADR="$LAB/docs/adr/2026-12-01-bad.md"
{ printf '# 坏 ADR 夹具\n\n- 状态：随便写的\n\n## 背景\nx\n'; for i in $(seq 1 62); do printf -- '- 垫行 %d\n' "$i"; done; } > "$BAD_ADR"
OUT3="$(t60_check "$LAB")"; RC3=$?
t4_assert_eq "0" "$RC3" "G2⑤ 违规 ADR：check rc=0"
t4_assert_eq "1" "$(t60_g2 "$OUT3")" "G2⑤ 恰 1 条聚合提示（不按文件刷屏）"
t4_assert_contains "$OUT3" "追溯面内（docs/adr/ + 任务目录 adr-*.md）1 份缺结构" "G2⑤ 聚合提示给出违规份数"
OUT3V="$( cd "$LAB" && env -u NAO_STASH_ROOT bash .agents/scripts/nao-fleet.sh check -v 2>&1 )"
t4_assert_contains "$OUT3V" "2026-12-01-bad.md" "G2⑨ -v 点名违规文件"
t4_assert_contains "$OUT3V" "缺节" "G2⑨ -v 点名缺节"
t4_assert_contains "$OUT3V" "状态行不在 4 值域" "G2⑨ -v 点名状态行值域外"

# ---------------------------------------------------------------- G2 ⑥ 良构 ADR ⇒ 不提示；⑦ 非日期名不误判；⑧ 老日期不追溯
GOOD_ADR="$LAB/docs/adr/2026-12-01-good.md"
{ printf '# 良构 ADR 夹具\n\n- 状态：已接受（待落地）\n\n'
  for h in 背景 决策 理由 对照过的备选模式 后果与风险; do printf '## %s\nx\n\n' "$h"; done
} > "$GOOD_ADR"
printf '# 骨架示例（非日期名 ⇒ 必须被文件名过滤排除）\n\n- 状态：随便\n' > "$LAB/docs/adr/adr-index-example.md"
{ printf '# 老日期违规（< SINCE ⇒ 不追溯）\n\n- 状态：随便\n'; for i in $(seq 1 70); do printf -- '- 垫 %d\n' "$i"; done; } > "$LAB/docs/adr/2026-11-20-old-bad.md"
OUT4="$(t60_check "$LAB")"
t4_assert_eq "1" "$(t60_g2 "$OUT4")" "G2⑥⑦⑧ 良构 +1 / 骨架 +1 / 老日期 +1 ⇒ 仍恰 1 条（三者都不该新增提示）"
t4_assert_not_contains "$OUT4" "good.md" "G2⑥ 良构 ADR 不进提示"
t4_assert_not_contains "$OUT4" "adr-index-example" "G2⑦ 非日期文件名不被误判（骨架过滤）"
t4_assert_not_contains "$OUT4" "old-bad" "G2⑧ 老日期违规不追溯"

# ---------------------------------------------------------------- G2 ⑭ 新布局任务目录 adr-*.md 同判
TASK_BAD="$LAB/docs/TX60-gate/adr-task-bad.md"
{ printf '# 任务目录坏 ADR\n\n- 状态：随便\n\n## 背景\nx\n'; for i in $(seq 1 62); do printf -- '- 垫行 %d\n' "$i"; done; } > "$TASK_BAD"
OUT7="$(t60_check "$LAB")"
t4_assert_eq "1" "$(t60_g2 "$OUT7")" "G2⑭ 任务目录违规仍聚合成 1 条提示（不按文件刷屏）"
t4_assert_contains "$OUT7" "追溯面内（docs/adr/ + 任务目录 adr-*.md）2 份缺结构" "G2⑭ 聚合计数含任务目录（1→2）"
OUT7V="$( cd "$LAB" && env -u NAO_STASH_ROOT bash .agents/scripts/nao-fleet.sh check -v 2>&1 )"
t4_assert_contains "$OUT7V" "adr-task-bad.md" "G2⑭ -v 点名任务目录违规 ADR"
rm -f "$TASK_BAD"
TASK_GOOD="$LAB/docs/TX60-gate/adr-task-good.md"
{ printf '# 任务目录良构 ADR\n\n- 状态：已接受（待落地）\n\n'
  for h in 背景 决策 理由 对照过的备选模式 后果与风险; do printf '## %s\nx\n\n' "$h"; done
} > "$TASK_GOOD"
OUT8="$(t60_check "$LAB")"
t4_assert_eq "1" "$(t60_g2 "$OUT8")" "G2⑭ 良构任务目录 ADR 不新增提示"
t4_assert_contains "$OUT8" "追溯面内（docs/adr/ + 任务目录 adr-*.md）1 份缺结构" "G2⑭ 计数回落为 1（只历史那份）"

# ---------------------------------------------------------------- G3 ⑩ 正文编号 ⇒ 提示；⑪ 三处豁免；⑫ 老日期不追溯
NOTE="$LAB/docs/TX60-gate/release-notes-v0.99.0.md"
cat > "$NOTE" <<'NTEOF'
# v0.99.0 — 夹具

> 状态：待核验（夹具 · v0.99.0 · 306673 B）

日期：2026-12-01 · 归属任务：**T6XX** · 类型：夹具

## 本次更新

- 修好了 A（任务 T123）。
- 修好了 B（Issue #42）。

## 技术细节（可略过）

- 任务：T456（豁免区：应下沉于此，不计入正文违规）
NTEOF
OUT5="$(t60_check "$LAB")"; RC5=$?
t4_assert_eq "0" "$RC5" "G3⑩ 正文含编号：check rc=0"
t4_assert_eq "1" "$(t60_g3 "$OUT5")" "G3⑩ 恰 1 条聚合提示"
OUT5V="$( cd "$LAB" && env -u NAO_STASH_ROOT bash .agents/scripts/nao-fleet.sh check -v 2>&1 )"
t4_assert_contains "$OUT5V" "TX60-gate/release-notes-v0.99.0.md 正文 2 行含内部编号" \
  "G3⑪ 豁免自证：恰 2 行（状态行 / 元数据行 / 技术细节段的 T6XX·T456 都不计）"
OLDNOTE="$LAB/docs/TX60-gate/release-notes-v0.98.0.md"
sed 's/2026-12-01/2026-11-01/; s/v0.99.0/v0.98.0/' "$NOTE" > "$OLDNOTE"
OUT6="$(t60_check "$LAB")"
t4_assert_eq "1" "$(t60_g3 "$OUT6")" "G3⑫ 老日期 notes 不追溯（仍只 ⑩ 那 1 条）"

# ---------------------------------------------------------------- ⑬ 本仓 == 三探针关闭（md5 一致）
REF="$T4_CACHE_DIR/lab60-ref-$$"
mkdir -p "$REF" && cp -r "$T4_ROOT/.agents" "$REF/.agents" || t4_bad "⑬ 夹具：复制 .agents 失败"
REF_CHECK="$(t4_fleet_file_for "$REF/.agents/scripts" cmd_check)"
t4_assert_ne "" "${REF_CHECK:-}" "⑬ 夹具：定位到 cmd_check 所在模块"
sed -i '/^  check_checklist_counts || true$/d; /^  check_adr_structure || true$/d; /^  check_release_notes_probe || true$/d' "$REF_CHECK"
t4_assert_eq "0" "$(grep -c 'check_checklist_counts || true\|check_adr_structure || true\|check_release_notes_probe || true' "$REF_CHECK" || true)" \
  "⑬ 负控锚点：副本已删掉三探针调用（自证变异生效）"
OUT_REAL="$( cd "$T4_ROOT" && env -u NAO_STASH_ROOT bash "$FLEET_REAL" check 2>&1 )"
OUT_OFF="$( cd "$T4_ROOT" && env -u NAO_STASH_ROOT bash "$REF/.agents/scripts/nao-fleet.sh" check 2>&1 )"
t4_assert_eq "0" "$(t60_g1 "$OUT_REAL")" "⑬ 本仓：G1 零输出（三清单计数全一致）"
t4_assert_eq "0" "$(t60_g2 "$OUT_REAL")" "⑬ 本仓：G2 零输出（追溯面内无 ADR）"
t4_assert_eq "0" "$(t60_g3 "$OUT_REAL")" "⑬ 本仓：G3 零输出（存量 notes 全在追溯面外）"
t4_assert_eq "$(printf '%s\n' "$OUT_OFF" | md5sum | awk '{print $1}')" \
  "$(printf '%s\n' "$OUT_REAL" | md5sum | awk '{print $1}')" \
  "⑬ 本仓：check 输出与「三探针关闭」逐字一致（md5 相等 ⇒ 既有 golden 不受本闸影响）"

# ---------------------------------------------------------------- N1：删 G1 调用 ⇒ ① 必消失
N1LAB="$T4_CACHE_DIR/lab60-n1-$$"
mkdir -p "$N1LAB" && cp -r "$LAB/.agents" "$N1LAB/.agents" || t4_bad "N1 夹具：复制失败"
sed -i 's/## 硬性红线（完整 18 项）/## 硬性红线（完整 17 项）/' "$N1LAB/.agents/checklists/pm.md"
N1_CHECK="$(t4_fleet_file_for "$N1LAB/.agents/scripts" cmd_check)"
sed -i '/^  check_checklist_counts || true$/d' "$N1_CHECK"
OUTN1="$(t60_check "$N1LAB")"
t4_assert_eq "0" "$(t60_g1 "$OUTN1")" "N1 删调用 ⇒ 同一红夹具 0 条提示（G1 判据非空转）"

# ---------------------------------------------------------------- N2：删 G3 调用 ⇒ ⑩ 必消失
N2LAB="$T4_CACHE_DIR/lab60-n2-$$"
mkdir -p "$N2LAB/docs/TX60-gate" && cp -r "$LAB/.agents" "$N2LAB/.agents" || t4_bad "N2 夹具：复制失败"
cp "$NOTE" "$N2LAB/docs/TX60-gate/release-notes-v0.99.0.md"
N2_CHECK="$(t4_fleet_file_for "$N2LAB/.agents/scripts" cmd_check)"
sed -i '/^  check_release_notes_probe || true$/d' "$N2_CHECK"
OUTN2="$(t60_check "$N2LAB")"
t4_assert_eq "0" "$(t60_g3 "$OUTN2")" "N2 删调用 ⇒ 同一红夹具 0 条提示（G3 判据非空转）"

# ---------------------------------------------------------------- N3：排除名单去掉 G1 前缀 ⇒ warn= 必现
N3LAB="$T4_CACHE_DIR/lab60-n3-$$"
mkdir -p "$N3LAB" && cp -r "$LAB/.agents" "$N3LAB/.agents" || t4_bad "N3 夹具：复制失败"
sed -i 's/## 硬性红线（完整 18 项）/## 硬性红线（完整 17 项）/' "$N3LAB/.agents/checklists/pm.md"
sed -i "s/ -e '\\^  ! 清单计数'//" "$N3LAB/.agents/scripts/nao-fleet.sh"
OUTN3="$(t60_check "$N3LAB")"
t4_assert_contains "$OUTN3" "warn=" "N3 摘要排除名单去掉清单计数前缀 ⇒ warn= 必现（④ 的判据承重）"

t4_exit
