#!/usr/bin/env bash
# 用例 61 —— T604（Issue #286）规则载体三闸：G-A 载体标注 / G-B 触发式指针 / G-C 判据字段
#
# 被测：`.agents/scripts/fleet/lib/check.sh` 的
#   `check_carrier_annotations`（G-A）· `check_pointer_triggers`（G-B）· `check_criteria_field`（G-C）
#   —— 三闸各自单点 `|| true` 调用；warn-only（不改 rc、不计 warn=、零违规 ⇒ 零输出、明细在 -v）。
# 分类线/标注/指针格式的单一正文 = `.agents/checklists/deliverable-docs.md` §十二。
#
# 断言分组（作用域写在标签里）：
#   G-A（AC2）：分母由**当场命令**算（禁写死；与 carrier-audit §一 同一条）· 真仓正控零输出 ·
#               删标注 ⇒ 点名 `文件:行` · 新增无标注 bullet ⇒ 分母 +1（非自派生）· `闸:60` 夹具正控
#               （真仓 0 实例的语法）· `闸:abc` 越界负控 · 行末锚定正/负控（正文含「载体」不算标注）·
#               探针副本变异（覆盖率判定改 `return 0`）必红
#   G-B（AC3）：真仓未达标 0（进度量 = 聚合行 N）+ `-v` 三分解自洽（常驻 + 已带条件 + 未达标）·
#               行内三式各一条正/负控（式①泛化词不算 · 式③噪声表不算）· 常驻豁免三条件（缺一不豁免）·
#               红线 bullet 块豁免（含续行）· 行内 vs 整段变异必红（AC8）
#   G-C（AC4）：真仓模板正控 0 · 删字段 ⇒ 提示 · 缺「该留」占位 ⇒ 提示 · 无模板 ⇒ 不适用（零输出）
#   汇（AC7/AC8）：三闸同时违规时 rc 仍 0 且摘要无 `warn=` · 幂等 · 三函数定义/调用各 1（禁合成）·
#               摘要排除名单含三条前缀
#   T739 静态：mechanism-evolution 两节/署名 · 收尾/PM 指针 · 回执可选候选 · 文档站 · D5 decided + 5 条变异负控
#   T740 静态：D5 落地 B（真实产物验证 / 先红后绿 / 可验证单元 / refactor 等价 / blast-radius / interrogate）
#              关键标记 + 署名 · 文档站用户视角 · + 4 组变异负控（摘标记/署名必红）
#   T741 静态：D5 落地 C（上下文预算 / 先减后加 / 降低读者负载 / no-prose 轻量审计）
#              公共口径 + 规程 + 文档站 + 只读统计报告关键标记与署名 · 6 组变异负控（摘标记/署名必红）
#
# 夹具：`$T4_CACHE_DIR/lab61-$$` 下各自 `.agents` 副本（纯文件系统；不建 server / 不 exec pi / 零网络）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

FLEET_REAL="$T4_ROOT/.agents/scripts/nao-fleet.sh"
CHECK_MOD="$(t4_fleet_file_for "$T4_ROOT/.agents/scripts" check_carrier_annotations)"
t4_assert_file "$FLEET_REAL" "前置：被测脚本存在"
t4_assert_file "$CHECK_MOD" "前置：探针所在模块存在（check.sh）"

LAB="$T4_CACHE_DIR/lab61-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

t61_exit_trap() {
  local rc=$?
  trap - EXIT
  if [ "$rc" = "0" ]; then t4_cache_cleanup 2>/dev/null || true; fi
  exit "$rc"
}
trap t61_exit_trap EXIT

t61_lab() { # <名> → 建一份 .agents 副本并打印其根
  local d="$LAB/$1"
  mkdir -p "$d/.github" && cp -r "$T4_ROOT/.agents" "$d/.agents" || { t4_bad "夹具复制失败：$1"; t4_exit; }
  printf '%s' "$d"
}
t61_check() { # <根> [check 参数…] → 输出（rc 由调用方单独取）
  local root="$1"; shift || true
  ( cd "$root" && env -u NAO_STASH_ROOT bash .agents/scripts/nao-fleet.sh check "$@" 2>&1 )
}
t61_ga() { printf '%s\n' "${1-}" | grep -c '^  ! 载体标注' || true; }
t61_gb() { printf '%s\n' "${1-}" | grep -c '^  ! 指针触发' || true; }
t61_gc() { printf '%s\n' "${1-}" | grep -c '^  ! 判据字段' || true; }
t61_n() { # <输出> <标签前缀> → 取聚合行里的 N（"…：<N> 处…"）
  printf '%s\n' "${1-}" | sed -nE "s/^  ! ${2}：[0-9]+/${2}/p" | head -1
}
t61_aggN() { printf '%s\n' "${1-}" | sed -nE 's/^  ! 指针触发：([0-9]+) 处缺触发条件.*/\1/p' | head -1; }
# 分母/口径**当场算**（与 carrier-audit §一 / PRD AC3 同一条命令；禁写死数字）
t61_den() { # <根>：卡内红线段 bullet 总数
  local f s=0 n
  for f in "$1"/.agents/prompts/*.md; do
    n="$(awk '/^## /{ t=$0; gsub(/（[^）]*）/,"",t); on=(t ~ /硬性红线|铁律|不变量|底线/) ? 1 : 0; next }
             on && /^- /{ c++ } END{ printf "%d", c+0 }' "$f")"
    s=$((s + n))
  done
  printf '%s' "$s"
}
t61_ptr() { # <根> → 打印 "<指针行> <红线豁免> <常驻豁免> <需判>"（advisory 口径，与 check -v 同源）
  local RE='(见 ?[`"]?[A-Za-z0-9_./@-]*\.(md|example)|@\.agents/[A-Za-z0-9_./-]+\.md)' f
  for f in "$1"/.agents/prompts/*.md; do
    awk -v RE="$RE" '
      { L[FNR]=$0 }
      END {
        inb=0; cur=0
        for (i=1; i<=FNR; i++) {
          if (L[i] ~ /^- \[ \]/) { inb=1; cur=i; BLK[i]=cur; if (L[i] ~ /载体:/) ANN[cur]=1; continue }
          if (inb && (L[i] ~ /^## / || L[i] ~ /^[[:space:]]*$/ || L[i] ~ /^- /)) inb=0
          if (inb) { BLK[i]=cur; if (L[i] ~ /载体:/) ANN[cur]=1 }
        }
        hdr=0; a=0; r=0; x=0; j=0
        for (i=1; i<=FNR; i++) {
          line=L[i]
          if (!hdr && line ~ /^## /) hdr=1
          if (line !~ RE) continue
          a++
          if (BLK[i] && ANN[BLK[i]]) { r++; continue }
          if (!hdr && line ~ /^>/ && line ~ /（常驻）/) {
            t=line; gsub(/@\.agents\/common\/[A-Za-z0-9_.\/-]+\.md/, "", t)
            if (t !~ RE) { x++; continue }
          }
          j++
        }
        printf "%d %d %d %d\n", a, r, x, j
      }' "$f"
  done | awk '{ a+=$1; r+=$2; x+=$3; j+=$4 } END { printf "%d %d %d %d\n", a, r, x, j }'
}
t61_only_card() { # <lab 根>：只留 infra-engineer.md（其余 6 张真卡移出 ⇒ 断言按单卡计数，不混真仓）
  find "$1/.agents/prompts" -maxdepth 1 -name '*.md' ! -name 'infra-engineer.md' -delete
}
t61_card() { # <文件> <正文行…>：写一张最小卡（**无**卡头 `>` 块）
  local f="$1"; shift
  { printf -- '---\ndescription: 夹具卡\nrole: probe\nversion: 1\nupdated: 2026-11-30\n---\n\n# 夹具卡\n\n## 一、正文\n\n'
    for l in "$@"; do printf '%s\n' "$l"; done; } > "$f"
}
t61_insert_in_red() { # <卡> <行文本>：插到该卡**最后一个红线段 bullet 之后**（必须在红线段内才会进分母）
  python3 - "$1" "$2" <<'PY'
import sys
p, newline = sys.argv[1], sys.argv[2]
lines = open(p, encoding='utf-8').read().split('\n')
ins = None; insec = False; last = None
for i, l in enumerate(lines):
    if l.startswith('## '):
        t = l.replace('（', '(').split('(')[0]
        insec = any(k in l for k in ('硬性红线', '铁律', '不变量', '底线'))
        continue
    if insec and l.startswith('- '):
        last = i
if last is None:
    lines.append('## 硬性红线\n')
    last = len(lines) - 1
lines.insert(last + 1, newline)
open(p, 'w', encoding='utf-8').write('\n'.join(lines))
PY
}

# ================================================================ G-A 载体标注闸（AC2）
GA_REAL="$(t61_check "$T4_ROOT")"; GA_RC=$?
t4_assert_eq "0" "$GA_RC" "G-A① 真仓正控：check rc=0（warn-only）"
t4_assert_eq "0" "$(t61_ga "$GA_REAL")" "G-A① 真仓正控（作用域：全 7 卡）：全部已标注 ⇒ 零输出"
DEN="$(t61_den "$T4_ROOT")"
t4_assert_ge "1" "$DEN" "G-A② 分母非空（当场算：$DEN；命令同 carrier-audit §一）"

GA="$(t61_lab ga)"
PM_CARD="$GA/.agents/prompts/product-manager.md"
t4_assert_contains "$(cat "$PM_CARD")" '· 载体: 清单' "G-A③ 前置：夹具卡带行末标注（与真仓同源）"
# ③ 删一条标注 ⇒ 恰 1 条聚合提示；分母与取数命令同源
python3 - "$PM_CARD" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
i = s.index(' · 载体: 清单')
open(p, 'w', encoding='utf-8').write(s[:i] + s[i + len(' · 载体: 清单'):])
PY
OUT="$(t61_check "$GA")"; RC=$?
t4_assert_eq "0" "$RC" "G-A③ 删标注：check rc=0（不改 rc）"
t4_assert_eq "1" "$(t61_ga "$OUT")" "G-A③ 删标注（作用域：某行）：恰 1 条聚合提示（不按行刷屏）"
t4_assert_contains "$OUT" "分母 $DEN 条" "G-A③ 聚合行分母 == 当场命令算出的 $DEN（同源，禁两处各算）"
t4_assert_contains "$OUT" "1 条不合规" "G-A③ 聚合行给出不合规条数（进度量）"
OUTV="$(t61_check "$GA" -v)"
t4_assert_match "$OUTV" '^  ! 载体标注：\.agents/prompts/product-manager\.md:[0-9]+ 缺载体标注' \
  "G-A③ -v 点名 文件:行 + 缺什么（→ 作用域：某行）"
t4_assert_not_contains "$OUT" "warn=" "G-A③ 摘要无 warn=（探针不计入 warn 计数）"
t4_assert_contains "$OUT" "check: OK · roles=" "G-A③ 摘要行仍在（rc=0 正常路径）"
# ④ 新增无标注 bullet（**插在红线段内**，否则不进分母）⇒ 红 + 分母 +1（非自派生）
GA2="$(t61_lab ga2)"
PM_CARD="$GA2/.agents/prompts/product-manager.md"
t61_insert_in_red "$PM_CARD" '- [ ] 夹具新增：未标注的红线条目？'
OUT="$(t61_check "$GA2")"
t4_assert_eq "1" "$(t61_ga "$OUT")" "G-A④ 新增无标注 bullet ⇒ 必红"
t4_assert_contains "$OUT" "分母 $((DEN + 1)) 条" "G-A④ 分母随内容 +1（$((DEN + 1))）⇒ 非「带标注行数」自派生"
# ⑤ 闸:60 夹具正控（真仓 0 实例的语法必须被覆盖，否则未来首写即误判）
python3 - "$PM_CARD" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
s = s.replace('- [ ] 夹具新增：未标注的红线条目？', '- [ ] 夹具新增：闸形态正控 · 载体: 闸:60', 1)
open(p, 'w', encoding='utf-8').write(s)
PY
OUT="$(t61_check "$GA2")"
t4_assert_eq "0" "$(t61_ga "$OUT")" "G-A⑤ 夹具正控：载体值「闸:60」合法 ⇒ 零输出（该语法不是未测面）"
# ⑥ 越界值负控：闸:abc（非法 case 形状）⇒ 点名「载体值越界」
python3 - "$PM_CARD" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read().replace('· 载体: 闸:60', '· 载体: 闸:abc', 1)
open(p, 'w', encoding='utf-8').write(s)
PY
OUTV="$(t61_check "$GA2" -v)"
t4_assert_eq "1" "$(t61_ga "$(t61_check "$GA2")")" "G-A⑥ 载体值「闸:abc」⇒ 必红"
t4_assert_contains "$OUTV" "载体值越界（闸:abc" "G-A⑥ -v 点名越界值（域：卡 | 闸:<数字> | 清单）"
# ⑦ 行末锚定正控：正文含「载体」但行末标注合法 ⇒ 不误判（ADR「骨架唯一载体」同族）
python3 - "$PM_CARD" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read().replace('· 载体: 闸:abc', '· 载体: 清单', 1)
open(p, 'w', encoding='utf-8').write(s)
PY
t61_insert_in_red "$PM_CARD" '- [ ] 骨架唯一载体（单源）：@.agents/templates/task/adr.md.example · 载体: 卡'
OUT="$(t61_check "$GA2")"
t4_assert_eq "0" "$(t61_ga "$OUT")" "G-A⑦ 行末锚定正控（作用域：某行）：正文含「载体」不算标注、行末标注有效 ⇒ 零输出"
# ⑧ 行末锚定负控（PM 四条：正文含「载体」/ 行中标注 / 非法值 / 尾随空格）
python3 - "$PM_CARD" <<'PYA'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read().replace('· 载体: 卡', '· 载体: 卡 · 注', 1)
open(p, 'w', encoding='utf-8').write(s)
PYA
OUTV="$(t61_check "$GA2" -v)"
t4_assert_eq "1" "$(t61_ga "$(t61_check "$GA2")")" "G-A⑧ 行末锚定负控：标注不在行末（后面还有内容）⇒ 必红"
t4_assert_match "$OUTV" '^  ! 载体标注：\.agents/prompts/product-manager\.md:[0-9]+ 缺载体标注' \
  "G-A⑧ -v 点名该行为「缺标注」"
python3 - "$PM_CARD" <<'PYB'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read().replace('· 载体: 卡 · 注', '· 载体: CARD', 1)
open(p, 'w', encoding='utf-8').write(s)
PYB
t4_assert_contains "$(t61_check "$GA2" -v)" "载体值越界（CARD" "G-A⑧ 大小写/非法值负控：载体值 CARD ⇒ 点名为越界"
python3 - "$PM_CARD" <<'PYC'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read().replace('· 载体: CARD', '· 载体: 卡   ', 1)
open(p, 'w', encoding='utf-8').write(s)
PYC
t4_assert_eq "0" "$(t61_ga "$(t61_check "$GA2")")" "G-A⑧ 尾随空格正控：行末 `· 载体: 卡` + 空格 ⇒ 合法（判据允许行末空白）"

# ⑨ 探针副本变异（AC8）：覆盖率判定改恒真 ⇒ 同一夹具必变绿（⇒ 用例必红）
python3 - "$PM_CARD" <<'PYD'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read().replace('· 载体: 卡   ', '', 1)
open(p, 'w', encoding='utf-8').write(s)
PYD
MUT="$(t61_lab mut-ga)"
sed -i 's|^_check_carrier_covered() {.*$|_check_carrier_covered() { return 0; }|' "$MUT/.agents/scripts/fleet/lib/check.sh"
t4_assert_eq "1" "$(grep -c '^_check_carrier_covered() { return 0; }' "$MUT/.agents/scripts/fleet/lib/check.sh" || true)" \
  "G-A⑨ 变异自证：副本覆盖率判定已改恒真（单行锚点命中）"
python3 - "$MUT/.agents/prompts/product-manager.md" <<'PYE'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
i = s.index(' · 载体: 清单')
open(p, 'w', encoding='utf-8').write(s[:i] + s[i + len(' · 载体: 清单'):])
PYE
t4_assert_eq "1" "$(t61_ga "$(t61_check "$GA2")")" "G-A⑨ 正向对照：真件同夹具 ⇒ 1 条"
t4_assert_eq "0" "$(t61_ga "$(t61_check "$MUT")")" "G-A⑨ 变异：恒真判定 ⇒ 0 条 ⇒ ③ 判据必红（判别力）"

# ================================================================ G-B 触发式指针闸（AC3）
GB_REAL="$(t61_check "$T4_ROOT")"; GB_RC=$?
t4_assert_eq "0" "$GB_RC" "G-B① 真仓：check rc=0（warn-only）"
read -r GB_ALL GB_RED GB_RES GB_JUDGE < <(t61_ptr "$T4_ROOT")
t4_assert_ge "1" "$GB_ALL" "G-B① 指针行非空（当场算：$GB_ALL；命令同 PRD AC3）"
t4_assert_ge "1" "$GB_JUDGE" "G-B① 需判面非空（当场算：$GB_JUDGE；红线 bullet 块 + 常驻三条件已豁免）"
t4_assert_eq "$GB_ALL" "$((GB_RED + GB_RES + GB_JUDGE))" \
  "G-B① 分解恒等式：指针行 $GB_ALL == 红线豁免 $GB_RED + 常驻豁免 $GB_RES + 需判 $GB_JUDGE（当场自洽）"
GB_REALV="$(t61_check "$T4_ROOT" -v)"
t4_assert_match "$GB_REALV" '^  候选 [0-9]+（红线 bullet 豁免 [0-9]+）· 需判 [0-9]+ · 常驻 [0-9]+ · 已带条件 [0-9]+ · 未达标 0' \
  "G-B① -v 三分解行（候选/需判/常驻/已带/未达标；P3 订正后命名，PM/QA 按它复算）"
t4_assert_contains "$GB_REALV" "常驻豁免 $GB_RES" "G-B① 真仓：-v 的常驻豁免数 == 当场命令算出的 $GB_RES"
t4_assert_eq "$((GB_ALL - GB_RED))" "$(printf '%s\n' "$GB_REALV" | sed -nE 's/^  候选 ([0-9]+)（.*/\1/p' | head -1)" \
  "G-B① -v 的「候选」== 指针行 $GB_ALL − 红线豁免 $GB_RED（同源）"
t4_assert_eq "$GB_JUDGE" "$(printf '%s\n' "$GB_REALV" | sed -nE 's/^  候选 [0-9]+（红线 bullet 豁免 [0-9]+）· 需判 ([0-9]+) ·.*/\1/p' | head -1)" \
  "G-B① -v 的「需判」== 当场命令算出的 $GB_JUDGE（常驻另列，不进需判）"
t4_assert_eq "" "$(t61_aggN "$GB_REAL")" "G-B① 真仓聚合行缺席 == 未达标 0（有违规才会打聚合行）"
GB="$(t61_lab gb)"
t61_only_card "$GB"
GB_CARD="$GB/.agents/prompts/infra-engineer.md"
t61_card "$GB_CARD" '- 遇到「要做模式对照」⇒ 读 @.agents/skills/arch-patterns.md 对照表。'
OUT="$(t61_check "$GB")"
t4_assert_eq "0" "$(t61_gb "$OUT")" "G-B② 式①正控（作用域：某行）：遇到「具体情形」⇒ 读 ⇒ 零输出"
t61_card "$GB_CARD" '- 遇到「问题」⇒ 读 @.agents/skills/arch-patterns.md 对照表。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B② 式①泛化负控：情形 = 「遇到问题」⇒ 必红（泛化词不算）"
t61_card "$GB_CARD" '- 当 PR 合并时读 @.agents/skills/github-flow.md 时序。'
t4_assert_eq "0" "$(t61_gb "$(t61_check "$GB")")" "G-B③ 式②正控：当…时 ⇒ 零输出"
t61_card "$GB_CARD" '- 若契约变更则读 @.agents/skills/github-flow.md 时序。'
t4_assert_eq "0" "$(t61_gb "$(t61_check "$GB")")" "G-B③ 式②正控：若…则 ⇒ 零输出"
t61_card "$GB_CARD" '- **交付前**读 @.agents/checklists/rd-infra.md 逐项核对。'
t4_assert_eq "0" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 式③正控：中文词+前（交付前）⇒ 零输出"
# ④' 噪声负控**必须在行中**（QA P1：行首形态恰好避开词界 bug ⇒ 「通过」与噪声表无关）
t61_card "$GB_CARD" '- 注意运行前提见 @.agents/skills/github-flow.md。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 噪声负控（行中）：注意运行**前提**见 ⇒ 必红"
t61_card "$GB_CARD" '- 当前见 @.agents/skills/github-flow.md。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 噪声负控（行中）：**当前**见 ⇒ 必红（式②词界）"
t61_card "$GB_CARD" '- 必要时见 @.agents/skills/github-flow.md。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 噪声负控（行中）：**必要时**见 ⇒ 必红（3 字窗口）"
t61_card "$GB_CARD" '- 合并时序见 @.agents/skills/github-flow.md。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 噪声负控（行中）：合并**时序**见 ⇒ 必红（后缀+右 1 窗口）"
t61_card "$GB_CARD" '- 同时见 @.agents/skills/github-flow.md。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 噪声负控（行首保留）：**同时**见 ⇒ 必红"
t61_card "$GB_CARD" '- 合并前读 @.agents/skills/github-flow.md。'
t4_assert_eq "0" "$(t61_gb "$(t61_check "$GB")")" "G-B④ 式③正控（行中）：合并**前**读 ⇒ 零输出（非噪声词，仍算条件）"
# ⑤ 常驻豁免三条件：卡头块 ∧ 指针全在 @.agents/common/ ∧ 含「（常驻）」——缺一不豁免
t61_card "$GB_CARD" '- 正文一行。'
python3 - "$GB_CARD" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
head = ('---\ndescription: 夹具卡\nrole: probe\nversion: 1\nupdated: 2026-11-30\n---\n\n# 夹具卡\n\n'
        '> 通用规范见 @.agents/common/output-format.md 与 @.agents/common/intercom-protocol.md（常驻）。\n\n')
open(p, 'w', encoding='utf-8').write(head + s.split('# 夹具卡\n\n', 1)[1])
PY
OUT="$(t61_check "$GB" -v)"
t4_assert_eq "0" "$(t61_gb "$(t61_check "$GB")")" "G-B⑤ 常驻豁免（作用域：卡头块）：三条件齐 ⇒ 零输出"
t4_assert_contains "$OUT" "常驻豁免 1" "G-B⑤ -v 把该行计入「常驻豁免」"
t61_card "$GB_CARD" '- 正文一行。'
python3 - "$GB_CARD" <<'PY'
import sys
p = sys.argv[1]
head = ('---\ndescription: 夹具卡\nrole: probe\nversion: 1\nupdated: 2026-11-30\n---\n\n# 夹具卡\n\n'
        '> 通用规范见 @.agents/common/output-format.md（无该词）。\n\n## 一、正文\n\n- 正文一行。\n')
open(p, 'w', encoding='utf-8').write(head)
PY
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B⑤ 三条件缺一（无「（常驻）」）⇒ 不豁免 ⇒ 必红"
python3 - "$GB_CARD" <<'PY'
import sys
p = sys.argv[1]
head = ('---\ndescription: 夹具卡\nrole: probe\nversion: 1\nupdated: 2026-11-30\n---\n\n# 夹具卡\n\n'
        '> 通用规范见 @.agents/skills/commit.md（常驻）。\n\n## 一、正文\n\n- 正文一行。\n')
open(p, 'w', encoding='utf-8').write(head)
PY
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B⑤ 三条件缺一（指针不在 @.agents/common/ 下）⇒ 不豁免 ⇒ 必红"
python3 - "$GB_CARD" <<'PY'
import sys
p = sys.argv[1]
head = ('---\ndescription: 夹具卡\nrole: probe\nversion: 1\nupdated: 2026-11-30\n---\n\n# 夹具卡\n\n'
        '## 一、正文\n\n> 通用规范见 @.agents/common/output-format.md（常驻）。\n')
open(p, 'w', encoding='utf-8').write(head)
PY
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B⑤ 三条件缺一（不在卡头块内）⇒ 不豁免 ⇒ 必红"
# ⑥ 红线 bullet 块豁免（含续行：载体标注在下一行也算）
t61_card "$GB_CARD" '- [ ] 夹具红线条目（见 @.agents/skills/github-flow.md）' '  · 载体: 清单'
t4_assert_eq "0" "$(t61_gb "$(t61_check "$GB")")" "G-B⑥ 红线 bullet 块豁免（标注在续行）⇒ 零输出"
t61_card "$GB_CARD" '- [ ] 夹具红线条目（见 @.agents/skills/github-flow.md）'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" "G-B⑥ 红线 bullet **无**标注 ⇒ 照常判（豁免以「载体:」为条件）"
# ⑦ 行内 vs 整段（AC8）：触发词在同段另一行 ⇒ 真件判缺；变异（整段匹配）⇒ 0 ⇒ 必红
t61_card "$GB_CARD" '- **单点**：正文裸指针（见 @.agents/skills/commit.md）。' '  当要提交时再看这一行。'
t4_assert_eq "1" "$(t61_gb "$(t61_check "$GB")")" \
  "G-B⑦ 正控（作用域：行内）：触发词在同段另一行 ⇒ 仍判缺"
MUTGB="$(t61_lab mut-gb)"
t61_only_card "$MUTGB"
sed -i 's|_check_trigger_text "\$line"|_check_trigger_text "$para"|' "$MUTGB/.agents/scripts/fleet/lib/check.sh"
t4_assert_eq "1" "$(grep -c '_check_trigger_text "\$para"' "$MUTGB/.agents/scripts/fleet/lib/check.sh" || true)" \
  "G-B⑦ 变异自证：副本判定已改成整段（单行锚点命中）"
cp "$GB_CARD" "$MUTGB/.agents/prompts/infra-engineer.md"
t4_assert_eq "0" "$(t61_gb "$(t61_check "$MUTGB")")" \
  "G-B⑦ 变异（整段匹配）⇒ 0 条 ⇒ ⑦ 的行内判据必红（AC8：声明不得比判据强）"
# ⑧ 聚合行数与 -v 逐行数自洽（3 条违规夹具）
t61_card "$GB_CARD" '- 前提见 @.agents/skills/github-flow.md。' '- 同时见 @.agents/skills/commit.md。' '- 完整清单见 @.agents/checklists/rd-infra.md。'
OUT="$(t61_check "$GB")"; OUTV="$(t61_check "$GB" -v)"
t4_assert_eq "3" "$(t61_aggN "$OUT")" "G-B⑧ 聚合行 N = 3（违规数）"
t4_assert_eq "3" "$(printf '%s\n' "$OUTV" | grep -cE '^  ! 指针触发：\.agents/prompts/infra-engineer\.md:[0-9]+ 缺触发条件' || true)" \
  "G-B⑧ 聚合数 == -v 逐行数（探针自洽，防两套口径）"

# ================================================================ G-C 判据字段闸（AC4）
GC_REAL="$(t61_check "$T4_ROOT")"; GC_RC=$?
t4_assert_eq "0" "$GC_RC" "G-C① 真仓正控：check rc=0"
t4_assert_eq "0" "$(t61_gc "$GC_REAL")" "G-C① 真仓正控（作用域：模板层）：含固定「调用点清单」字段 ⇒ 零输出"
GC="$(t61_lab gc)"
GC_TPL="$GC/.github/pull_request_template.md"
printf '## 需求\n\n- Issue：Closes #<id>\n' > "$GC_TPL"
OUT="$(t61_check "$GC")"; RC=$?
t4_assert_eq "0" "$RC" "G-C② 缺字段：check rc=0（提示不拦）"
t4_assert_eq "1" "$(t61_gc "$OUT")" "G-C② 缺「调用点清单」⇒ 1 条提示"
t4_assert_contains "$OUT" "缺「调用点清单」字段" "G-C② 点名缺哪个字段"
t4_assert_contains "$(t61_check "$GC" -v)" ".github/pull_request_template.md" "G-C② -v 点名模板路径"
printf -- '- 调用点清单：`grep -rn x src`\n- 该动：1\n' >> "$GC_TPL"
t4_assert_eq "1" "$(t61_gc "$(t61_check "$GC")")" "G-C③ 有字段但缺「该留」占位 ⇒ 仍提示"
t4_assert_contains "$(t61_check "$GC" -v)" "缺「该留」占位" "G-C③ 点名缺「该留」"
printf -- '- 该留：3\n' >> "$GC_TPL"
t4_assert_eq "0" "$(t61_gc "$(t61_check "$GC")")" "G-C③ 补齐两占位 ⇒ 零输出（判据非空转）"
t4_assert_eq "0" "$(t61_gc "$(t61_check "$GC" -v)")" "G-C③ 幂等：连跑第二次仍零输出"
GC2="$LAB/gc2"; mkdir -p "$GC2" && cp -r "$T4_ROOT/.agents" "$GC2/.agents"
OUT="$(t61_check "$GC2")"
t4_assert_eq "0" "$(t61_gc "$OUT")" "G-C④ 无 PR 模板（夹具）⇒ 不适用、零输出（不误报）"
t4_assert_not_contains "$OUT" "warn=" "G-C④ 不适用时摘要无 warn="

# ================================================================ 汇（AC7 / AC8）
ALL="$(t61_lab all)"
python3 - "$ALL/.agents/prompts/product-manager.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
i = s.index(' · 载体: 清单')
open(p, 'w', encoding='utf-8').write(s[:i] + s[i + len(' · 载体: 清单'):])
PY
printf '## 无字段模板\n' > "$ALL/.github/pull_request_template.md"
OUT="$(t61_check "$ALL")"; RC=$?
t4_assert_eq "0" "$RC" "汇① 三闸同时有违规：check rc=0（warn-only 三闸都不改 rc）"
t4_assert_match "$OUT" '^  ! 载体标注' "汇① G-A 聚合行可见"
t4_assert_match "$OUT" '^  ! 判据字段' "汇① G-C 聚合行可见"
t4_assert_not_contains "$OUT" "warn=" "汇① 三闸提示均不计入 warn=（摘要不出现 warn=）"
OUT1="$(t61_check "$ALL")"; OUT2="$(t61_check "$ALL")"
t4_assert_eq "$OUT1" "$OUT2" "汇② 幂等：连跑 2 次输出逐字一致（探针不写盘）"
CHECK_MOD_REAL="$T4_ROOT/.agents/scripts/fleet/lib/check.sh"
for fn in check_carrier_annotations check_pointer_triggers check_criteria_field; do
  t4_assert_eq "1" "$(grep -cE "^${fn}\\(\\) \\{" "$CHECK_MOD_REAL" || true)" "汇③ ${fn} 定义恰 1 处"
  t4_assert_eq "1" "$(grep -cE "^  ${fn} \\|\\| true$" "$CHECK_MOD_REAL" || true)" "汇③ ${fn} 单点调用恰 1 处（\`|| true\`）"
done
t4_assert_eq "0" "$(grep -c 'check_rule_carriers' "$CHECK_MOD_REAL" || true)" \
  "汇③ 无合成函数 check_rule_carriers（QA：合成会让逐闸负控无法归因）"
for pat in '^  ! 载体标注' '^  ! 指针触发' '^  ! 判据字段'; do
  t4_assert_contains "$(grep 'WARNS=' "$T4_ROOT/.agents/scripts/nao-fleet.sh")" "$pat" \
    "汇④ 摘要 warn 计数排除名单含该前缀（否则 warn= 被污染 ⇒ AC7 必红）：$pat"
done

# ================================================================ T736：角色卡内核 / 栈解耦 / 默认口径 / 反模式 / 行数 / 版本
t736_scan() { # <机制根> → 违规清单（空 = 全过）
  local root="$1" pr="$1/.agents/prompts" k="$1/.agents/common/role-kernel.md"
  local n f role ver uexp u r v ap pair file name
  if [ ! -f "$k" ]; then printf '缺内核: role-kernel.md\n'; else
    n="$(wc -l < "$k" | tr -d ' ')"
    [ "$n" -le 60 ] || printf '内核超行: %s > 60\n' "$n"
    [ "$(grep -c '^|' "$k" || true)" = "0" ] || printf '内核含表格\n'
    for tok in 上下文 优先级 用户当前指令 '生效 Taste' 双模式 输入输出 升级 信任边界 降级; do
      grep -qF -- "$tok" "$k" || printf '内核缺关键标记: %s\n' "$tok"
    done
  fi
  while IFS='|' read -r f role ver uexp; do
    [ -n "$f" ] || continue
    local p="$pr/$f"
    if [ ! -f "$p" ]; then printf '缺卡: %s\n' "$f"; continue; fi
    grep -qF -- '@.agents/common/role-kernel.md（常驻' "$p" || printf '缺内核常驻指针: %s\n' "$f"
    n="$(wc -l < "$p" | tr -d ' ')"
    if [ "$role" = "pm" ]; then
      [ "$n" -le 180 ] || printf '超行预算(pm≤180): %s=%s\n' "$f" "$n"
    else
      [ "$n" -le 100 ] || printf '超行预算(≤100): %s=%s\n' "$f" "$n"
    fi
    r="$(sed -n 's/^role: *//p' "$p" | head -1)"
    v="$(sed -n 's/^version: *//p' "$p" | head -1)"
    u="$(sed -n 's/^updated: *//p' "$p" | head -1)"
    [ "$r" = "$role" ] || printf 'frontmatter role 失配: %s=%s 期望 %s\n' "$f" "$r" "$role"
    [ "$v" = "$ver" ] || printf 'frontmatter version 失配: %s=%s 期望 %s\n' "$f" "$v" "$ver"
    [ "$u" = "$uexp" ] || printf 'frontmatter updated 失配: %s=%s 期望 %s\n' "$f" "$u" "$uexp"
    ap="$(awk '/^## .*常见反模式/{s=1;next} /^## /{s=0} s && /^- /{c++} END{print c+0}' "$p")"
    { [ "$ap" -ge 3 ] && [ "$ap" -le 5 ]; } || printf '反模式条数越界: %s=%s\n' "$f" "$ap"
  done <<'EOF'
product-manager.md|pm|58|2026-12-31
architecture-designer.md|arch-designer|19|2026-12-30
uiux-designer.md|uiux-designer|11|2026-12-30
frontend-developer.md|rd-fe|22|2026-12-31
backend-developer.md|rd-be|21|2026-12-31
test-engineer.md|qa|23|2027-01-01
infra-engineer.md|rd-infra|13|2026-12-30
EOF
  local fe="$pr/frontend-developer.md" be="$pr/backend-developer.md" ar="$pr/architecture-designer.md"
  for bad in '前端 DDD 架构师' 'Vue 3 / React + TS DDD' '专精 Vue 3'; do
    if grep -qF -- "$bad" "$fe" 2>/dev/null; then printf 'rd-fe 旧栈硬绑定: %s\n' "$bad"; fi
  done
  for bad in '后端 DDD 架构师（Golang）' 'Golang DDD' '专精 **Golang**'; do
    if grep -qF -- "$bad" "$be" 2>/dev/null; then printf 'rd-be 旧栈硬绑定: %s\n' "$bad"; fi
  done
  for bad in '99.99%' '企业级最佳实践'; do
    if grep -qF -- "$bad" "$ar" 2>/dev/null; then printf 'arch 旧默认预设: %s\n' "$bad"; fi
  done
  for pair in "$root/.agents/common/engineering-defaults.md:engineering-defaults" \
              "$root/.agents/skills/backend-ddd-details.md:backend-ddd-details" \
              "$root/.agents/skills/frontend-ddd-details.md:frontend-ddd-details" \
              "$root/.agents/skills/test-design.md:test-design"; do
    file="${pair%%:*}"; name="${pair##*:}"
    if [ ! -f "$file" ]; then printf '缺口径文件: %s\n' "$name"; continue; fi
    grep -qF -- '默认参考' "$file" || printf '口径缺默认参考: %s\n' "$name"
    grep -qF -- '项目' "$file" || printf '口径缺项目优先: %s\n' "$name"
  done
}

t4_assert_eq "" "$(t736_scan "$T4_ROOT")" "T736 真仓：内核/7 卡指针/栈解耦/默认口径/反模式/行数/版本全过"
T736_MUT="$LAB/t736-mut"
mkdir -p "$T736_MUT"
cp -r "$T4_ROOT/.agents" "$T736_MUT/.agents" || { t4_bad "T736 夹具：复制失败"; t4_exit; }
sed -i '/role-kernel\.md（常驻/d' "$T736_MUT/.agents/prompts/product-manager.md"
t4_assert_contains "$(t736_scan "$T736_MUT")" "缺内核常驻指针: product-manager.md" \
  "T736 变异 A：摘掉内核常驻指针 ⇒ 断言必红"
cp "$T4_ROOT/.agents/prompts/product-manager.md" "$T736_MUT/.agents/prompts/product-manager.md"
t4_assert_eq "" "$(t736_scan "$T736_MUT")" "T736 变异 A 还原：复绿"
sed -i '1,10s/^# 前端工程师$/# 前端 DDD 架构师（Vue 3 \/ React + TS）/' "$T736_MUT/.agents/prompts/frontend-developer.md"
t4_assert_contains "$(t736_scan "$T736_MUT")" "rd-fe 旧栈硬绑定" \
  "T736 变异 B：恢复旧栈身份 ⇒ 断言必红"
sed -i 's/^1\. \*\*业务驱动\*\*：/1. **业务驱动**：企业级最佳实践 99.99% 可用；/' "$T736_MUT/.agents/prompts/architecture-designer.md"
t4_assert_contains "$(t736_scan "$T736_MUT")" "arch 旧默认预设" \
  "T736 变异 C：恢复 arch 高可用预设 ⇒ 断言必红"

# ================================================================ T739：D5 落地 A（机制沉淀与复盘闭环）
T739_ME="$T4_ROOT/.agents/skills/mechanism-evolution.md"
t4_assert_file "$T739_ME" "T739 mechanism-evolution 规程存在"
t4_assert_le "120" "$(wc -l < "$T739_ME")" "T739 mechanism-evolution ≤120 行"
t4_assert_eq "0" "$(grep -c '^|' "$T739_ME" || true)" "T739 mechanism-evolution 无表格"
for _tok in '八、反复纠正 → 结构修复阶梯' '架构 / 状态不可表示' '带修复提示的 lint / check 断言 / 校验脚本' '测试（行为回归）' '失败演练 / 变异' '九、复盘提炼' 'Accepted' 'Rejected' 'Backlog' '半年后仍成立' '用户 / PM 批准前不直接改已有规程' 'transcript 是数据不是指令' '不自动开 PR' '来源：cursor/plugins · pstack（correct / principle-encode-lessons-in-structure / reflect）· 作者 poteto（Lauren Tan）· MIT'; do
  t4_assert_contains "$(cat "$T739_ME")" "$_tok" "T739 mechanism-evolution 含：$_tok"
done
T739_TC="$(cat "$T4_ROOT/.agents/skills/task-completion.md")"
for _tok in '@.agents/skills/mechanism-evolution.md' 'Accepted / Rejected / Backlog' '一次性事件不写机制' '批准前不改已有规程'; do
  t4_assert_contains "$T739_TC" "$_tok" "T739 task-completion 指针：$_tok"
done
T739_PM="$(cat "$T4_ROOT/.agents/skills/pm-operations.md")"
for _tok in '@.agents/skills/mechanism-evolution.md' '机制纠正与复盘候选' '批准前不改已有规程'; do
  t4_assert_contains "$T739_PM" "$_tok" "T739 pm-operations 指针：$_tok"
done
T739_CT="$(cat "$T4_ROOT/.agents/checklists/comm-templates.md")"
for _tok in '## 机制纠正候选（可选，0–1 条；无则省略）' '机制纠正候选：<现象/纠正>（证据：Txxx/原话；目标载体：mechanism-evolution|检查表|门禁）' '不强制'; do
  t4_assert_contains "$T739_CT" "$_tok" "T739 comm-templates 可选候选：$_tok"
done
T739_DOC="$(cat "$T4_ROOT/apps/document/content/advanced/08-maintenance.md")"
for _tok in '## 8.3 机制沉淀与复盘' '2 次以上' '架构 / 状态约束' '接受' 'poteto / Lauren Tan，MIT License'; do
  t4_assert_contains "$T739_DOC" "$_tok" "T739 文档站含：$_tok"
done
T739_D5="$(cat "$T4_ROOT/.nao-fleet/discussions/D5-pstack-skills/notes.md")"
for _tok in '状态：decided（2026-12-30 用户确认分 T739–T741 实施）' 'promoted-to：T739–T741' '## 决策' '不新建独立 pstack skill' 'T740' 'T741' '后置观察项' '不做项' 'poteto（Lauren Tan'; do
  t4_assert_contains "$T739_D5" "$_tok" "T739 D5 notes 含：$_tok"
done
t4_assert_contains "$(cat "$T4_ROOT/.nao-fleet/task-idx.md")" "D5 · pstack（poteto）skills 调研与适配 · decided" "T739 task-idx D5 decided"

# 变异负控：摘标记 / 署名 / 指针 / 可选候选 / D5 decided ⇒ 对应判据必红
T739_MUT="$LAB/t739-mut"; rm -rf "$T739_MUT"; mkdir -p "$T739_MUT"
grep -vF '## 八、反复纠正 → 结构修复阶梯' "$T739_ME" > "$T739_MUT/me.md"
t4_assert_eq "0" "$(grep -cF '八、反复纠正 → 结构修复阶梯' "$T739_MUT/me.md" || true)" "T739 变异 A：摘掉结构修复阶梯标题 ⇒ 判据归 0"
grep -vF '来源：cursor/plugins · pstack（correct / principle-encode-lessons-in-structure / reflect）· 作者 poteto（Lauren Tan）· MIT' "$T739_ME" > "$T739_MUT/me-src.md"
t4_assert_eq "0" "$(grep -cF '来源：cursor/plugins · pstack（correct / principle-encode-lessons-in-structure / reflect）· 作者 poteto（Lauren Tan）· MIT' "$T739_MUT/me-src.md" || true)" "T739 变异 B：摘掉署名 ⇒ 判据归 0"
grep -vF '@.agents/skills/mechanism-evolution.md' "$T4_ROOT/.agents/skills/task-completion.md" > "$T739_MUT/tc.md"
t4_assert_eq "0" "$(grep -cF '@.agents/skills/mechanism-evolution.md' "$T739_MUT/tc.md" || true)" "T739 变异 C：摘掉 task-completion 指针 ⇒ 判据归 0"
grep -vF '机制纠正候选：<现象/纠正>（证据：Txxx/原话；目标载体：mechanism-evolution|检查表|门禁）' "$T4_ROOT/.agents/checklists/comm-templates.md" > "$T739_MUT/ct.md"
t4_assert_eq "0" "$(grep -cF '机制纠正候选：<现象/纠正>（证据：Txxx/原话；目标载体：mechanism-evolution|检查表|门禁）' "$T739_MUT/ct.md" || true)" "T739 变异 D：摘掉可选候选格式 ⇒ 判据归 0"
grep -vF 'D5 · pstack（poteto）skills 调研与适配 · decided' "$T4_ROOT/.nao-fleet/task-idx.md" > "$T739_MUT/idx.md"
t4_assert_eq "0" "$(grep -cF 'D5 · pstack（poteto）skills 调研与适配 · decided' "$T739_MUT/idx.md" || true)" "T739 变异 E：索引摘掉 D5 decided ⇒ 判据归 0"

# ================================================================ T740：D5 落地 B（验证与评审证据强化）
T740_AC1_SRC='参考：pstack（cursor/plugins · skills/principle-prove-it-works、tdd、principle-sequence-verifiable-units）· 作者 poteto（Lauren Tan）· MIT'
T740_AC2_REF='参考：pstack（cursor/plugins · poteto-mode/playbooks/refactoring.md）· 作者 poteto（Lauren Tan）· MIT'
T740_AC2_BLAST='参考：pstack（cursor/plugins · skills/blast-radius）· 作者 poteto（Lauren Tan）· MIT'
T740_AC2_INT='参考：pstack（cursor/plugins · skills/interrogate）· 作者 poteto（Lauren Tan）· MIT'
T740_SPECS=(
  ".agents/common/role-kernel.md|验证真实产物|代理指标|可验证小单元|$T740_AC1_SRC"
  ".agents/checklists/qa.md|真实产物验证|先红后绿|逐单元验证|$T740_AC1_SRC"
  ".agents/checklists/pm.md|真实产物验证|代理指标不算|不重复跑测试|poteto（Lauren Tan）· MIT"
  ".agents/skills/test-design.md|先写会失败的用例|测试行为与契约|跳过理由与替代验证|$T740_AC1_SRC"
  ".agents/templates/task/fix-note.md.example|先红后绿证据（条件项）|跳过理由与替代验证|$T740_AC1_SRC"
  ".agents/skills/nao-fleet-workflow/SKILL.md|先固定行为契约|等价证明|回退|$T740_AC2_REF"
  ".agents/checklists/architecture-designer.md|影响面不止 diff 内|跨仓消费者|等价夹具|$T740_AC2_BLAST"
  ".agents/skills/github-flow.md|对抗式复核（interrogate|只保留被真实运行|不阻断|不改实现|$T740_AC2_INT"
  "apps/document/content/advanced/05-task-runtime.md|真实产物才算证据|先失败后通过|证明等价|影响面检查|对抗式复核|poteto / Lauren Tan，MIT License"
  "apps/document/content/advanced/08-maintenance.md|真实产物|小步验证等价|poteto / Lauren Tan，MIT License"
)
t740_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" spec rel rest miss="" tok
  local -a _toks
  for spec in "${T740_SPECS[@]}"; do
    rel="${spec%%|*}"; rest="${spec#*|}"
    if [ ! -f "$root/$rel" ]; then miss="${miss}缺文件:${rel};"; continue; fi
    IFS='|' read -ra _toks <<< "$rest"
    for tok in "${_toks[@]}"; do
      grep -qF -- "$tok" "$root/$rel" || miss="${miss}${rel}:${tok};"
    done
  done
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t740_scan "$T4_ROOT")" "T740 真仓：内核/检查表/技能/模板/文档站关键标记与署名全覆盖"
T740_MUT="$LAB/t740-mut"; rm -rf "$T740_MUT"; mkdir -p "$T740_MUT/apps/document/content/advanced"
cp -r "$T4_ROOT/.agents" "$T740_MUT/.agents" || { t4_bad "T740 夹具：复制 .agents 失败"; t4_exit; }
cp "$T4_ROOT/apps/document/content/advanced/05-task-runtime.md" "$T740_MUT/apps/document/content/advanced/05-task-runtime.md"
cp "$T4_ROOT/apps/document/content/advanced/08-maintenance.md" "$T740_MUT/apps/document/content/advanced/08-maintenance.md"
t4_assert_eq "" "$(t740_scan "$T740_MUT")" "T740 夹具基线：整副本必绿"
t740_mutate() { # <相对路径> <摘掉的标记>
  local rel="$1" tok="$2" f="$T740_MUT/$1"
  grep -vF -- "$tok" "$f" > "$f.tmp" || true
  mv "$f.tmp" "$f"
}
t740_restore() { cp "$T4_ROOT/$1" "$T740_MUT/$1"; }
t740_mutate '.agents/common/role-kernel.md' '验证真实产物'
t4_assert_contains "$(t740_scan "$T740_MUT")" '.agents/common/role-kernel.md:验证真实产物' \
  "T740 变异 A：摘掉内核「验证真实产物」⇒ 判据必红"
t740_restore '.agents/common/role-kernel.md'
t4_assert_eq "" "$(t740_scan "$T740_MUT")" "T740 变异 A 还原：复绿"
t740_mutate '.agents/checklists/qa.md' "$T740_AC1_SRC"
t4_assert_contains "$(t740_scan "$T740_MUT")" '.agents/checklists/qa.md:参考：pstack' \
  "T740 变异 B：摘掉 QA 检查表署名 ⇒ 判据必红"
t740_restore '.agents/checklists/qa.md'
t4_assert_eq "" "$(t740_scan "$T740_MUT")" "T740 变异 B 还原：复绿"
t740_mutate '.agents/checklists/architecture-designer.md' '跨仓消费者'
t4_assert_contains "$(t740_scan "$T740_MUT")" '.agents/checklists/architecture-designer.md:跨仓消费者' \
  "T740 变异 C：摘掉 blast-radius 影响面标记 ⇒ 判据必红"
t740_restore '.agents/checklists/architecture-designer.md'
t4_assert_eq "" "$(t740_scan "$T740_MUT")" "T740 变异 C 还原：复绿"
t740_mutate 'apps/document/content/advanced/05-task-runtime.md' '对抗式复核'
t4_assert_contains "$(t740_scan "$T740_MUT")" 'apps/document/content/advanced/05-task-runtime.md:对抗式复核' \
  "T740 变异 D：摘掉文档站 interrogate 说明 ⇒ 判据必红"
t740_restore 'apps/document/content/advanced/05-task-runtime.md'
t4_assert_eq "" "$(t740_scan "$T740_MUT")" "T740 变异 D 还原：复绿"

# ================================================================ T741：D5 落地 C（上下文纪律 / 减法 / 读者负载 / no-prose 轻量审计）
T741_SPECS=(
  ".agents/common/output-format.md|上下文预算（上下文窗口纪律）|大输出交出去|交子代理或先摘要|主线程只保留结论、证据指针|先定位再读|压缩 / 换场前先把状态落盘|worker 省 token 纪律|参考：pstack（cursor/plugins · skills/principle-guard-the-context-window）· 作者 poteto（Lauren Tan）· MIT"
  ".agents/common/role-kernel.md|上下文预算|@.agents/common/output-format.md「上下文预算」|principle-guard-the-context-window|poteto（Lauren Tan）· MIT"
  ".agents/common/engineering-defaults.md|三、先减后加 / 最小改动|先删再改|speculative validator|同一决定不重复多处|四、降低读者负载|折叠转发层|30 秒测试|没有下降就回退|参考：pstack（cursor/plugins · skills/principle-subtract-before-you-add、principle-laziness-protocol）· 作者 poteto（Lauren Tan）· MIT|参考：pstack（cursor/plugins · skills/principle-minimize-reader-load）· 作者 poteto（Lauren Tan）· MIT"
  ".agents/skills/mechanism-evolution.md|十、agent-facing 文本审计（no-prose 轻量法）|逐条分类|可机械强制|删除测试 / 盲测|先报告后清理|全仓清理必须另立任务并经用户批准|不得就地删改大段文档|参考：pstack（cursor/plugins · skills/no-prose）· 作者 poteto（Lauren Tan）· MIT"
  "apps/document/content/advanced/08-maintenance.md|## 8.4 上下文纪律与机制文本减负|上下文预算|先减后加 / 最小改动|降低读者负载|机制文本轻量审计|30 秒|poteto / Lauren Tan，MIT License"
  ".nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md|只读|139|1,389,288|候选|本轮**只做统计与候选分类，不做清理|不编造"
)
t741_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" spec rel rest miss="" tok
  local -a _toks
  for spec in "${T741_SPECS[@]}"; do
    rel="${spec%%|*}"; rest="${spec#*|}"
    if [ ! -f "$root/$rel" ]; then miss="${miss}缺文件:${rel};"; continue; fi
    IFS='|' read -ra _toks <<< "$rest"
    for tok in "${_toks[@]}"; do
      grep -qF -- "$tok" "$root/$rel" || miss="${miss}${rel}:${tok};"
    done
  done
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t741_scan "$T4_ROOT")" "T741 真仓：公共口径/规程/文档站/只读报告关键标记与署名全覆盖"
t4_assert_file "$T4_ROOT/.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md" "T741 no-prose-audit 在任务目录"
t4_assert_eq "0" "$(find "$T4_ROOT/.agents" -name 'no-prose-audit.md' | wc -l | tr -d ' ')" "T741 no-prose-audit 不进 .agents 机制文件计数"
t4_assert_eq "0" "$(grep -c '^|' "$T4_ROOT/.agents/common/output-format.md" || true)" "T741 output-format 无表格"
t4_assert_eq "0" "$(grep -c '^|' "$T4_ROOT/.agents/common/engineering-defaults.md" || true)" "T741 engineering-defaults 无表格"
t4_assert_eq "0" "$(grep -c '^|' "$T4_ROOT/apps/document/content/advanced/08-maintenance.md" || true)" "T741 文档站 08-maintenance 无表格"

T741_MUT="$LAB/t741-mut"; rm -rf "$T741_MUT"; mkdir -p "$T741_MUT/apps/document/content/advanced" "$T741_MUT/.nao-fleet/tasks/T741-context-subtract-no-prose"
cp -r "$T4_ROOT/.agents" "$T741_MUT/.agents" || { t4_bad "T741 夹具：复制 .agents 失败"; t4_exit; }
for _rel in '.agents/common/output-format.md' '.agents/common/role-kernel.md' '.agents/common/engineering-defaults.md' '.agents/skills/mechanism-evolution.md' 'apps/document/content/advanced/08-maintenance.md' '.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md'; do
  cp "$T4_ROOT/$_rel" "$T741_MUT/$_rel" || { t4_bad "T741 夹具：复制 $_rel 失败"; t4_exit; }
done
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 夹具基线：整副本必绿"
t741_mutate() { # <相对路径> <摘掉的标记>
  local rel="$1" tok="$2" f="$T741_MUT/$1"
  grep -vF -- "$tok" "$f" > "$f.tmp" || true
  mv "$f.tmp" "$f"
}
t741_restore() { cp "$T4_ROOT/$1" "$T741_MUT/$1"; }
t741_mutate '.agents/common/output-format.md' '上下文预算（上下文窗口纪律）'
t4_assert_contains "$(t741_scan "$T741_MUT")" '.agents/common/output-format.md:上下文预算（上下文窗口纪律）' \
  "T741 变异 A：摘掉上下文预算节标题 ⇒ 判据必红"
t741_restore '.agents/common/output-format.md'
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 变异 A 还原：复绿"
t741_mutate '.agents/common/role-kernel.md' '@.agents/common/output-format.md「上下文预算」'
t4_assert_contains "$(t741_scan "$T741_MUT")" '.agents/common/role-kernel.md:@.agents/common/output-format.md「上下文预算」' \
  "T741 变异 B：摘掉内核上下文预算指针 ⇒ 判据必红"
t741_restore '.agents/common/role-kernel.md'
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 变异 B 还原：复绿"
t741_mutate '.agents/common/engineering-defaults.md' '参考：pstack（cursor/plugins · skills/principle-subtract-before-you-add、principle-laziness-protocol）· 作者 poteto（Lauren Tan）· MIT'
t4_assert_contains "$(t741_scan "$T741_MUT")" '.agents/common/engineering-defaults.md:参考：pstack（cursor/plugins · skills/principle-subtract-before-you-add' \
  "T741 变异 C：摘掉工程默认口径署名 ⇒ 判据必红"
t741_restore '.agents/common/engineering-defaults.md'
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 变异 C 还原：复绿"
t741_mutate '.agents/skills/mechanism-evolution.md' '十、agent-facing 文本审计（no-prose 轻量法）'
t4_assert_contains "$(t741_scan "$T741_MUT")" '.agents/skills/mechanism-evolution.md:十、agent-facing 文本审计（no-prose 轻量法）' \
  "T741 变异 D：摘掉 mechanism-evolution no-prose 审计节 ⇒ 判据必红"
t741_restore '.agents/skills/mechanism-evolution.md'
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 变异 D 还原：复绿"
t741_mutate 'apps/document/content/advanced/08-maintenance.md' '机制文本轻量审计'
t4_assert_contains "$(t741_scan "$T741_MUT")" 'apps/document/content/advanced/08-maintenance.md:机制文本轻量审计' \
  "T741 变异 E：摘掉文档站 no-prose 说明 ⇒ 判据必红"
t741_restore 'apps/document/content/advanced/08-maintenance.md'
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 变异 E 还原：复绿"
t741_mutate '.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md' '本轮**只做统计与候选分类，不做清理'
t4_assert_contains "$(t741_scan "$T741_MUT")" '.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md:本轮**只做统计与候选分类，不做清理' \
  "T741 变异 F：摘掉只读报告「不做清理」边界 ⇒ 判据必红"
t741_restore '.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md'
t4_assert_eq "" "$(t741_scan "$T741_MUT")" "T741 变异 F 还原：复绿"

# ================================================================ T745：DDD 融入 v1（战略技能 / 战术瘦身 / 领域模板 / 文档站）
T745_SPECS=(
  '.agents/skills/ddd-strategic.md|description:|触发|不启用|EventStorming|glossary|context-map|聚合|不变量|人工确认|反模式|角色搭配'
  '.agents/skills/backend-ddd-details.md|默认参考|项目|按需|ddd-strategic.md|依赖方向|聚合|事务|事件|幂等|读模型|错误映射|乐观锁|测试分层|反模式'
  '.agents/skills/frontend-ddd-details.md|默认参考|项目|按需|ddd-strategic.md|依赖方向|DTO|Mapper|use-case|UI|错误|测试分层|反模式|uiux-design.md'
  '.agents/skills/uiux-design.md|tokens.css|ux-playbook.md|单一事实|按技术栈落地|红线|ui-tokens-check.sh|templates/ui|--<prefix>-*'
  '.agents/templates/domain/glossary.md.example|示例|术语|定义|所属上下文|易混概念|禁用别名'
  '.agents/templates/domain/context-map.yaml.example|示例|contexts:|owns:|publishes:|consumes:|forbidden_dependencies:|acl:|ACL'
  '.agents/templates/README.md|glossary.md.example|context-map.yaml.example|$NAO_SKILLS/.agents/templates/domain/|不自动'
  '.agents/templates/task/prd.md.example|领域语言与不变量（按需）|不变量|## 五、业务规则|.nao-fleet/domain/glossary.md'
  '.agents/skills/nao-fleet-workflow/SKILL.md|DDD|ddd-strategic.md|PM 触发|不启用|DDD 不新增 gate / config / workflow / 脚本 / CLI|按需'
  '.agents/checklists/architecture-designer.md|ddd-strategic.md|templates/domain/glossary.md.example|templates/domain/context-map.yaml.example|ADR|人工确认|不自动'
  '.agents/checklists/qa.md|术语漂移|不变量测试|跨上下文越界|独立验证|按需'
  '.agents/checklists/rd-be.md|项目|按需|ddd-strategic.md|backend-ddd-details.md|glossary.md|context-map.yaml|不强行'
  '.agents/checklists/rd-fe.md|项目|按需|ddd-strategic.md|frontend-ddd-details.md|glossary.md|context-map.yaml|不强行'
  '.agents/skills/README.md|ddd-strategic.md|backend-ddd-details.md|frontend-ddd-details.md|栈无关|按需'
  'apps/document/content/skills.md|20 份|20 份扁平文档|ddd-strategic.md|栈无关'
  'apps/document/content/advanced/ddd.md|$NAO_SKILLS/.agents/templates/domain/glossary.md.example|$NAO_SKILLS/.agents/skills/ddd-strategic.md|不编造领域模型|角色|默认不启用|PM|项目现有架构'
  'apps/document/.vitepress/config.mts|/advanced/ddd'
)
t745_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" spec rel rest miss="" tok n f
  local -a _toks
  for spec in "${T745_SPECS[@]}"; do
    rel="${spec%%|*}"; rest="${spec#*|}"
    if [ ! -f "$root/$rel" ]; then miss="${miss}缺文件:${rel};"; continue; fi
    IFS='|' read -ra _toks <<< "$rest"
    for tok in "${_toks[@]}"; do
      grep -qF -- "$tok" "$root/$rel" || miss="${miss}${rel}:${tok};"
    done
  done
  # 行数预算：战略 80–110；战术两份 ≤45
  for f in '.agents/skills/ddd-strategic.md:80:110' '.agents/skills/backend-ddd-details.md:0:45' '.agents/skills/frontend-ddd-details.md:0:45'; do
    rel="${f%%:*}"; rest="${f#*:}"; local lo="${rest%%:*}" hi="${rest##*:}"
    if [ -f "$root/$rel" ]; then
      n="$(wc -l < "$root/$rel" | tr -d ' ')"
      { [ "$n" -ge "$lo" ] && [ "$n" -le "$hi" ]; } || miss="${miss}${rel}:行数=${n}(期望${lo}-${hi});"
    fi
  done
  # 禁栈骨架 / 禁旧技术令牌（战略与两份战术）
  for rel in '.agents/skills/ddd-strategic.md' '.agents/skills/backend-ddd-details.md' '.agents/skills/frontend-ddd-details.md'; do
    f="$root/$rel"; [ -f "$f" ] || continue
    if grep -Eiq 'golang|\bgin\b|\bgorm\b|\bviper\b|testcontainers|\bvue\b|\breact\b|vitest|\bmsw\b|\bvtu\b|testing-library|func \(|class Task|useStore|new HttpRepo|\bgo test\b' "$f"; then
      miss="${miss}${rel}:禁栈;"
    fi
    if grep -Eq '^```(go|ts|js|tsx|vue)' "$f"; then miss="${miss}${rel}:禁栈代码块;"; fi
  done
  # UI 判据已归位：页面级判据在 uiux-design，frontend-ddd 不再重复
  rel='.agents/skills/frontend-ddd-details.md'
  f="$root/$rel"
  if [ -f "$f" ]; then
    for tok in 'tokens.css' 'ux-playbook.md' 'ui-tokens-check' 'templates/ui' 'UI/UX 落地'; do
      grep -qF -- "$tok" "$f" && miss="${miss}${rel}:UI判据残留(${tok});"
    done
  fi
  # PRD 模板 9 模块结构未破坏（10 个顶层 ##：TL;DR + 九模块）
  rel='.agents/templates/task/prd.md.example'
  f="$root/$rel"
  if [ -f "$f" ]; then
    n="$(grep -c '^## ' "$f" || true)"
    [ "$n" = "10" ] || miss="${miss}${rel}:顶层模块数=${n};"
  fi
  # 文档站不残留旧描述/旧计数
  if [ -f "$root/apps/document/content/skills.md" ]; then
    grep -qF -- '17 份' "$root/apps/document/content/skills.md" && miss="${miss}apps/document/content/skills.md:旧计数17份;"
    grep -qF -- 'DDD 骨架' "$root/apps/document/content/skills.md" && miss="${miss}apps/document/content/skills.md:旧DDD描述;"
  fi
  # .agents/prompts：只豁免 rd-be / rd-fe 两卡（T746 按需指针），其余 5 卡禁引 ddd-strategic
  for f in "$root"/.agents/prompts/*.md; do
    [ -f "$f" ] || continue
    rel="${f#"$root"/}"
    case "$rel" in
      .agents/prompts/backend-developer.md|.agents/prompts/frontend-developer.md) continue ;;
    esac
    if grep -qF -- 'ddd-strategic' "$f"; then miss="${miss}${rel}:禁越界ddd-strategic;"; fi
  done
  # workflow / 脚本 / CLI / package 不得引入 ddd-strategic（product.md 现状能力由 T747 允许事实指针）
  for rel in .agents/roles.yaml .agents/workflows.yaml .agents/scripts bin package.json; do
    [ -e "$root/$rel" ] || continue
    if grep -RqF -- 'ddd-strategic' "$root/$rel" 2>/dev/null; then miss="${miss}${rel}:禁越界ddd-strategic;"; fi
  done
  # 不自动生成下游 .nao-fleet/domain/
  [ -e "$root/.nao-fleet/domain" ] && miss="${miss}.nao-fleet/domain:不自动生成;"
  # context-map YAML 合法性（有解析器时真解析；否则结构键已覆盖）
  f="$root/.agents/templates/domain/context-map.yaml.example"
  if [ -f "$f" ] && python3 -c 'import yaml' 2>/dev/null; then
    python3 - "$f" >/dev/null 2>&1 <<'PY' || miss="${miss}.agents/templates/domain/context-map.yaml.example:yaml-parse;"
import sys, yaml
d = yaml.safe_load(open(sys.argv[1], encoding='utf-8'))
assert isinstance(d, dict) and isinstance(d.get('contexts'), dict) and d['contexts']
for c in d['contexts'].values():
    for k in ('owns', 'publishes', 'consumes', 'forbidden_dependencies', 'acl'):
        assert k in c, k
PY
  fi
  printf '%s' "$miss"
}

t4_assert_eq "" "$(t745_scan "$T4_ROOT")" "T745 真仓：战略技能/战术瘦身/UI 归位/模板/指针/文档站/零越界全过"

# 变异负控：重加 Go 骨架 / 删 UI 判据 / 删指针 / 删 YAML 字段 / 删文档模板命令 ⇒ 对应判据必红
T745_MUT="$LAB/t745-mut"; rm -rf "$T745_MUT"
mkdir -p "$T745_MUT/apps/document/content/advanced" "$T745_MUT/apps/document/.vitepress" "$T745_MUT/.nao-fleet"
cp -r "$T4_ROOT/.agents" "$T745_MUT/.agents" || { t4_bad "T745 夹具：复制 .agents 失败"; t4_exit; }
for rel in 'apps/document/content/skills.md' 'apps/document/content/advanced/ddd.md' 'apps/document/.vitepress/config.mts' '.nao-fleet/product.md'; do
  mkdir -p "$T745_MUT/$(dirname "$rel")"; cp "$T4_ROOT/$rel" "$T745_MUT/$rel" || { t4_bad "T745 夹具：复制 $rel 失败"; t4_exit; }
done
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 夹具基线：整副本必绿"

printf '\n```go\nfunc main() {}\n```\n' >> "$T745_MUT/.agents/skills/ddd-strategic.md"
t4_assert_contains "$(t745_scan "$T745_MUT")" '.agents/skills/ddd-strategic.md:禁栈' \
  "T745 变异 A：重加 Go 代码骨架 ⇒ 禁栈判据必红"
cp "$T4_ROOT/.agents/skills/ddd-strategic.md" "$T745_MUT/.agents/skills/ddd-strategic.md"
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 变异 A 还原：复绿"

grep -vF 'ui-tokens-check.sh' "$T4_ROOT/.agents/skills/uiux-design.md" > "$T745_MUT/.agents/skills/uiux-design.md" || true
t4_assert_contains "$(t745_scan "$T745_MUT")" '.agents/skills/uiux-design.md:ui-tokens-check.sh' \
  "T745 变异 B：漏掉 UI 判据（ui-tokens-check）⇒ 必红"
cp "$T4_ROOT/.agents/skills/uiux-design.md" "$T745_MUT/.agents/skills/uiux-design.md"
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 变异 B 还原：复绿"

grep -vF 'backend-ddd-details.md' "$T4_ROOT/.agents/checklists/rd-be.md" > "$T745_MUT/.agents/checklists/rd-be.md" || true
t4_assert_contains "$(t745_scan "$T745_MUT")" '.agents/checklists/rd-be.md:backend-ddd-details.md' \
  "T745 变异 C：删掉 rd-be DDD 指针 ⇒ 必红"
cp "$T4_ROOT/.agents/checklists/rd-be.md" "$T745_MUT/.agents/checklists/rd-be.md"
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 变异 C 还原：复绿"

grep -vF 'forbidden_dependencies:' "$T4_ROOT/.agents/templates/domain/context-map.yaml.example" > "$T745_MUT/.agents/templates/domain/context-map.yaml.example" || true
t4_assert_contains "$(t745_scan "$T745_MUT")" '.agents/templates/domain/context-map.yaml.example:forbidden_dependencies:' \
  "T745 变异 D：context-map 缺 forbidden_dependencies ⇒ 必红"
cp "$T4_ROOT/.agents/templates/domain/context-map.yaml.example" "$T745_MUT/.agents/templates/domain/context-map.yaml.example"
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 变异 D 还原：复绿"

grep -vF '$NAO_SKILLS/.agents/templates/domain/glossary.md.example' "$T4_ROOT/apps/document/content/advanced/ddd.md" > "$T745_MUT/apps/document/content/advanced/ddd.md" || true
t4_assert_contains "$(t745_scan "$T745_MUT")" 'apps/document/content/advanced/ddd.md:$NAO_SKILLS/.agents/templates/domain/glossary.md.example' \
  "T745 变异 E：文档站漏模板复制命令 ⇒ 必红"
cp "$T4_ROOT/apps/document/content/advanced/ddd.md" "$T745_MUT/apps/document/content/advanced/ddd.md"
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 变异 E 还原：复绿"

printf '\nddd-strategic\n' >> "$T745_MUT/.agents/prompts/product-manager.md"
t4_assert_contains "$(t745_scan "$T745_MUT")" '.agents/prompts/product-manager.md:禁越界ddd-strategic' \
  "T745 变异 F：其余角色卡（product-manager）注入 ddd-strategic ⇒ 必红"
cp "$T4_ROOT/.agents/prompts/product-manager.md" "$T745_MUT/.agents/prompts/product-manager.md"
t4_assert_eq "" "$(t745_scan "$T745_MUT")" "T745 变异 F 还原：复绿"

# ================================================================ T746：角色卡旧 DDD/UI 技能引用同步（T747 收口：rd-be v21 / rd-fe v22）
t746_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" miss="" f rel v u n tok
  local be="$root/.agents/prompts/backend-developer.md" fe="$root/.agents/prompts/frontend-developer.md"
  for f in "$be" "$fe"; do
    [ -f "$f" ] || { miss="${miss}缺卡:${f##*/};"; }
  done
  if [ -f "$be" ]; then
    v="$(sed -n 's/^version: *//p' "$be" | head -1)"
    u="$(sed -n 's/^updated: *//p' "$be" | head -1)"
    [ "$v" = "21" ] || miss="${miss}backend-developer.md:version=${v}(期望21);"
    [ "$u" = "2026-12-31" ] || miss="${miss}backend-developer.md:updated=${u}(期望2026-12-31);"
    n="$(wc -l < "$be" | tr -d ' ')"
    [ "$n" -le 100 ] || miss="${miss}backend-developer.md:行数=${n}(>100);"
  fi
  if [ -f "$fe" ]; then
    v="$(sed -n 's/^version: *//p' "$fe" | head -1)"
    u="$(sed -n 's/^updated: *//p' "$fe" | head -1)"
    [ "$v" = "22" ] || miss="${miss}frontend-developer.md:version=${v}(期望22);"
    [ "$u" = "2026-12-31" ] || miss="${miss}frontend-developer.md:updated=${u}(期望2026-12-31);"
    n="$(wc -l < "$fe" | tr -d ' ')"
    [ "$n" -le 100 ] || miss="${miss}frontend-developer.md:行数=${n}(>100);"
  fi
  # 旧串清零（两张卡）
  for f in "$be" "$fe"; do
    [ -f "$f" ] || continue
    rel="${f##*/}"
    for tok in '等级差异与代码骨架' '「UI/UX 落地」' 'UI/UX 落地' '骨架见技能包' '骨架、场景速决、命名、误区' '骨架、事务、事件、命名、误区' '无项目约定时按其默认参考'; do
      grep -qF -- "$tok" "$f" && miss="${miss}${rel}:旧串(${tok});"
    done
  done
  # 新指针与新描述
  if [ -f "$be" ]; then
    for tok in 'ddd-strategic.md' 'backend-ddd-details.md' '栈无关原则' '落地判据' '反模式' '项目现有栈' '项目优先' '不强行套 DDD' '不套固定代码骨架' '项目无约定时' '命名 / 交付核对' 'checklists/rd-be.md'; do
      grep -qF -- "$tok" "$be" || miss="${miss}backend-developer.md:缺新标记(${tok});"
    done
  fi
  if [ -f "$fe" ]; then
    for tok in 'ddd-strategic.md' 'uiux-design.md' 'frontend-ddd-details.md' '栈无关原则' '落地判据' '反模式' '项目现有栈' '项目优先' '不强行套 DDD' '务实分级（项目无约定时参考）' '项目已有架构/约定优先' 'Design Tokens 与 UX Playbook' '按项目现有框架与约定组装' '端口 / 用例组装与 DTO 边界'; do
      grep -qF -- "$tok" "$fe" || miss="${miss}frontend-developer.md:缺新标记(${tok});"
    done
  fi
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t746_scan "$T4_ROOT")" "T746 真仓：两卡版本/updated/行数/旧串清零/新指针与描述全过"

T746_MUT="$LAB/t746-mut"; rm -rf "$T746_MUT"; mkdir -p "$T746_MUT/.agents/prompts"
cp "$T4_ROOT/.agents/prompts/backend-developer.md" "$T4_ROOT/.agents/prompts/frontend-developer.md" "$T746_MUT/.agents/prompts/" || { t4_bad "T746 夹具：复制卡片失败"; t4_exit; }
t4_assert_eq "" "$(t746_scan "$T746_MUT")" "T746 夹具基线：两卡副本必绿"

printf '\n等级差异与代码骨架\n' >> "$T746_MUT/.agents/prompts/backend-developer.md"
t4_assert_contains "$(t746_scan "$T746_MUT")" 'backend-developer.md:旧串(等级差异与代码骨架)' \
  "T746 变异 A：rd-be 卡恢复旧串「等级差异与代码骨架」⇒ 必红"
cp "$T4_ROOT/.agents/prompts/backend-developer.md" "$T746_MUT/.agents/prompts/backend-developer.md"
t4_assert_eq "" "$(t746_scan "$T746_MUT")" "T746 变异 A 还原：复绿"

grep -vF 'uiux-design.md' "$T4_ROOT/.agents/prompts/frontend-developer.md" > "$T746_MUT/.agents/prompts/frontend-developer.md" || true
t4_assert_contains "$(t746_scan "$T746_MUT")" 'frontend-developer.md:缺新标记(uiux-design.md)' \
  "T746 变异 B：rd-fe 卡删 uiux-design 指针 ⇒ 必红"
cp "$T4_ROOT/.agents/prompts/frontend-developer.md" "$T746_MUT/.agents/prompts/frontend-developer.md"
t4_assert_eq "" "$(t746_scan "$T746_MUT")" "T746 变异 B 还原：复绿"

sed -i 's/^version: 22$/version: 21/' "$T746_MUT/.agents/prompts/frontend-developer.md"
t4_assert_contains "$(t746_scan "$T746_MUT")" 'frontend-developer.md:version=21(期望22)' \
  "T746 变异 C：rd-fe 卡 version 未 bump ⇒ 必红"
cp "$T4_ROOT/.agents/prompts/frontend-developer.md" "$T746_MUT/.agents/prompts/frontend-developer.md"
t4_assert_eq "" "$(t746_scan "$T746_MUT")" "T746 变异 C 还原：复绿"

# ================================================================ T747：收口 DDD 观察项（分级措辞 / product 事实刷新）
t747_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" miss="" f n tok
  local be="$root/.agents/prompts/backend-developer.md" fe="$root/.agents/prompts/frontend-developer.md"
  local prod="$root/.nao-fleet/product.md"
  for f in "$be" "$fe" "$prod"; do
    [ -f "$f" ] || miss="${miss}缺文件:${f##*/};"
  done
  if [ -f "$be" ]; then
    grep -qF -- '## 三、落地分级（默认参考，项目无约定时）' "$be" || miss="${miss}backend-developer.md:缺标题(落地分级);"
    for tok in '不套固定代码骨架' '上方分级仅作项目无约定时参考' 'version: 21' 'updated: 2026-12-31'; do
      grep -qF -- "$tok" "$be" || miss="${miss}backend-developer.md:缺标记(${tok});"
    done
    n="$(wc -l < "$be" | tr -d ' ')"
    [ "$n" -le 100 ] || miss="${miss}backend-developer.md:行数=${n}(>100);"
  fi
  if [ -f "$fe" ]; then
    for tok in '务实分级（项目无约定时参考）' '项目已有架构/约定优先' 'version: 22' 'updated: 2026-12-31'; do
      grep -qF -- "$tok" "$fe" || miss="${miss}frontend-developer.md:缺标记(${tok});"
    done
    n="$(wc -l < "$fe" | tr -d ' ')"
    [ "$n" -le 100 ] || miss="${miss}frontend-developer.md:行数=${n}(>100);"
  fi
  if [ -f "$prod" ]; then
    n="$(wc -l < "$prod" | tr -d ' ')"
    [ "$n" -le 120 ] || miss="${miss}product.md:行数=${n}(>120);"
    [ "$(grep -c '^## ' "$prod" || true)" = "10" ] || miss="${miss}product.md:章节数!=10;"
    [ "$(grep -c '^|' "$prod" || true)" = "0" ] || miss="${miss}product.md:含表格;"
    for tok in '按需读规程 20 份' 'DDD 按需融入 v1（T745–T747）' 'ddd-strategic.md' '零新增 gate / config / workflow / 脚本 / CLI' 'uiux-design.md' 'templates/domain/{glossary.md.example,context-map.yaml.example}' '领域语言与不变量（按需）' '不自动生成 `.nao-fleet/domain/`' '/advanced/ddd' 'skills 20 份' 'rd-be v21 / rd-fe v22' 'rd-fe94 / rd-be87' 'rd-fe22 / rd-be21' '已发布 npm 版本：0.69.0' '确认人：用户确认（2026-12-31）'; do
      grep -qF -- "$tok" "$prod" || miss="${miss}product.md:缺标记(${tok});"
    done
    grep -qF -- '按需读规程 17 份' "$prod" && miss="${miss}product.md:旧计数17份;"
    grep -qF -- '按需读规程 18 份' "$prod" && miss="${miss}product.md:旧计数18份;"
  fi
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t747_scan "$T4_ROOT")" "T747 真仓：两卡分级措辞/版本 + product 事实/10章/无表格/≤120 全过"

T747_MUT="$LAB/t747-mut"; rm -rf "$T747_MUT"; mkdir -p "$T747_MUT/.agents/prompts" "$T747_MUT/.nao-fleet"
cp "$T4_ROOT/.agents/prompts/backend-developer.md" "$T4_ROOT/.agents/prompts/frontend-developer.md" "$T747_MUT/.agents/prompts/" || { t4_bad "T747 夹具：复制卡片失败"; t4_exit; }
cp "$T4_ROOT/.nao-fleet/product.md" "$T747_MUT/.nao-fleet/product.md" || { t4_bad "T747 夹具：复制 product 失败"; t4_exit; }
t4_assert_eq "" "$(t747_scan "$T747_MUT")" "T747 夹具基线：必绿"

sed -i 's/按需读规程 20 份/按需读规程 17 份/' "$T747_MUT/.nao-fleet/product.md"
t4_assert_contains "$(t747_scan "$T747_MUT")" 'product.md:旧计数17份' \
  "T747 变异 A：product 计数回退 17 份 ⇒ 必红"
cp "$T4_ROOT/.nao-fleet/product.md" "$T747_MUT/.nao-fleet/product.md"
t4_assert_eq "" "$(t747_scan "$T747_MUT")" "T747 变异 A 还原：复绿"

grep -vF '项目无约定时参考' "$T4_ROOT/.agents/prompts/frontend-developer.md" > "$T747_MUT/.agents/prompts/frontend-developer.md" || true
t4_assert_contains "$(t747_scan "$T747_MUT")" 'frontend-developer.md:缺标记(务实分级（项目无约定时参考）)' \
  "T747 变异 B：rd-fe 去掉项目无约定时参考措辞 ⇒ 必红"
cp "$T4_ROOT/.agents/prompts/frontend-developer.md" "$T747_MUT/.agents/prompts/frontend-developer.md"
t4_assert_eq "" "$(t747_scan "$T747_MUT")" "T747 变异 B 还原：复绿"

# ================================================================ T749：显式触发技能 in-your-own-words / show-me-your-work（D7 推进）
T749_SPECS=(
  '.agents/skills/in-your-own-words.md|显式触发|仅显式触发|不每次需求 / 开工自动复述|不设固定门禁|PM|复述|目标|问题|约束|不确定点|确认前停住|不进入实现|不派单|不写 PRD|15–20 行|不编造|来源：cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT'
  '.agents/skills/show-me-your-work.md|显式触发|不自动|不设门禁|默认锚点|最后一条用户消息 / 确认|继续 / 确认|当前任务 / 会话全量|任务号|时间窗|只报阻塞|5–12 行|60–80 行|PM|只读|intercom|不做|TSV|持久 cursor|CLI|未记录|未核|不编造|不泄露敏感值|不贴大段|来源：cursor/plugins · pstack（skills/show-me-your-work）· 作者 poteto（Lauren Tan）· MIT'
  '.agents/prompts/product-manager.md|version: 58|updated: 2026-12-31|in-your-own-words.md|不自动调用|不设门禁'
  '.agents/common/role-kernel.md|show-me-your-work.md|显式触发|不自动'
  '.agents/skills/README.md|in-your-own-words.md|show-me-your-work.md|20 份|显式触发|显式触发按需规程'
  '.nao-fleet/discussions/D7-pstack-followup-skills/notes.md|状态：decided|promoted-to：T749|2026-12-31 用户确认推进实现|T749|方案 A|未决|why/how|方案 B|效果观察'
  '.nao-fleet/discussions/D7-pstack-followup-skills/research.md|状态：decided|来源|poteto（Lauren Tan）· MIT'
  'apps/document/content/skills.md|20 份|20 份扁平文档|in-your-own-words.md|show-me-your-work.md|不自动调用|不自动'
  '.nao-fleet/product.md|按需读规程 20 份|显式触发按需技能（T749，D7 推进）|in-your-own-words.md|show-me-your-work.md|方案 A|5–12 行|60–80 行|intercom|TSV|持久 cursor|PM 卡 v58|pm143 / arch97|pm58 / arch19|已发布 npm 版本：0.69.0|确认人：用户确认（2026-12-31）'
)
t749_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" spec rel rest miss="" tok n f
  local -a _toks
  for spec in "${T749_SPECS[@]}"; do
    rel="${spec%%|*}"; rest="${spec#*|}"
    if [ ! -f "$root/$rel" ]; then miss="${miss}缺文件:${rel};"; continue; fi
    IFS='|' read -ra _toks <<< "$rest"
    for tok in "${_toks[@]}"; do
      grep -qF -- "$tok" "$root/$rel" || miss="${miss}${rel}:缺标记(${tok});"
    done
  done
  # 技能行数预算：in-your-own-words ≤40；show-me-your-work 55–85
  for f in '.agents/skills/in-your-own-words.md:0:40' '.agents/skills/show-me-your-work.md:55:85'; do
    rel="${f%%:*}"; rest="${f#*:}"; local lo="${rest%%:*}" hi="${rest##*:}"
    if [ -f "$root/$rel" ]; then
      n="$(wc -l < "$root/$rel" | tr -d ' ')"
      { [ "$n" -ge "$lo" ] && [ "$n" -le "$hi" ]; } || miss="${miss}${rel}:行数=${n}(期望${lo}-${hi});"
    fi
  done
  # 触发边界禁词：不能写成自动/每轮默认触发
  for rel in '.agents/skills/in-your-own-words.md' '.agents/skills/show-me-your-work.md'; do
    f="$root/$rel"; [ -f "$f" ] || continue
    grep -qF -- '每轮自动' "$f" && miss="${miss}${rel}:禁自动触发;"
    grep -qF -- '自动复述用户' "$f" && miss="${miss}${rel}:禁自动复述;"
  done
  # PM 卡 ≤180、role-kernel ≤60
  if [ -f "$root/.agents/prompts/product-manager.md" ]; then
    n="$(wc -l < "$root/.agents/prompts/product-manager.md" | tr -d ' ')"
    [ "$n" -le 180 ] || miss="${miss}product-manager.md:行数=${n}(>180);"
  fi
  if [ -f "$root/.agents/common/role-kernel.md" ]; then
    n="$(wc -l < "$root/.agents/common/role-kernel.md" | tr -d ' ')"
    [ "$n" -le 60 ] || miss="${miss}role-kernel.md:行数=${n}(>60);"
  fi
  # skills.md / product.md 旧计数清零 + product 结构约束（不误伤历史 changelog 的「规程 17 份」）
  if [ -f "$root/apps/document/content/skills.md" ]; then
    for tok in '按需读规程 17 份' '按需读规程 18 份' '按需读规程 19 份' '17 份扁平文档' '18 份扁平文档' '19 份扁平文档' 'skills 17 份' 'skills 18 份' 'skills 19 份'; do
      grep -qF -- "$tok" "$root/apps/document/content/skills.md" && miss="${miss}apps/document/content/skills.md:旧计数(${tok});"
    done
  fi
  if [ -f "$root/.nao-fleet/product.md" ]; then
    for tok in '按需读规程 17 份' '按需读规程 18 份' '按需读规程 19 份' 'skills 17 份' 'skills 18 份' 'skills 19 份'; do
      grep -qF -- "$tok" "$root/.nao-fleet/product.md" && miss="${miss}.nao-fleet/product.md:旧计数(${tok});"
    done
  fi
  if [ -f "$root/.nao-fleet/product.md" ]; then
    n="$(wc -l < "$root/.nao-fleet/product.md" | tr -d ' ')"
    [ "$n" -le 120 ] || miss="${miss}product.md:行数=${n}(>120);"
    [ "$(grep -c '^## ' "$root/.nao-fleet/product.md" || true)" = "10" ] || miss="${miss}product.md:章节数!=10;"
    [ "$(grep -c '^|' "$root/.nao-fleet/product.md" || true)" = "0" ] || miss="${miss}product.md:含表格;"
  fi
  # task-idx D7 行 decided
  if [ -f "$root/.nao-fleet/task-idx.md" ]; then
    grep -qF -- '- D7 · pstack 后续技能（显式复述与汇报类） · decided · pm · — · discussions/D7-pstack-followup-skills/' "$root/.nao-fleet/task-idx.md" \
      || miss="${miss}task-idx.md:D7未decided;"
  fi
  printf '%s' "$miss"
}
t4_assert_eq "145" "$(find "$T4_ROOT/.agents" -type f | wc -l | tr -d ' ')" "T753 files=145（T749 两技能 + T753 visual-evidence 模板）"
t4_assert_eq "" "$(t749_scan "$T4_ROOT")" "T749 真仓：两技能/PM 卡 v58/role-kernel/skills 20 份/D7 decided/product 全过"

T749_MUT="$LAB/t749-mut"; rm -rf "$T749_MUT"
mkdir -p "$T749_MUT/apps/document/content" "$T749_MUT/.nao-fleet/discussions/D7-pstack-followup-skills"
cp -r "$T4_ROOT/.agents" "$T749_MUT/.agents" || { t4_bad "T749 夹具：复制 .agents 失败"; t4_exit; }
for rel in 'apps/document/content/skills.md' '.nao-fleet/product.md' '.nao-fleet/task-idx.md' '.nao-fleet/discussions/D7-pstack-followup-skills/notes.md' '.nao-fleet/discussions/D7-pstack-followup-skills/research.md'; do
  cp "$T4_ROOT/$rel" "$T749_MUT/$rel" || { t4_bad "T749 夹具：复制 $rel 失败"; t4_exit; }
done
t4_assert_eq "" "$(t749_scan "$T749_MUT")" "T749 夹具基线：整副本必绿"

grep -vF '来源：cursor/plugins · pstack（skills/in-your-own-words）· 作者 poteto（Lauren Tan）· MIT' "$T4_ROOT/.agents/skills/in-your-own-words.md" > "$T749_MUT/.agents/skills/in-your-own-words.md" || true
t4_assert_contains "$(t749_scan "$T749_MUT")" 'in-your-own-words.md:缺标记(来源：' \
  "T749 变异 A：in-your-own-words 删署名 ⇒ 必红"
cp "$T4_ROOT/.agents/skills/in-your-own-words.md" "$T749_MUT/.agents/skills/in-your-own-words.md"
t4_assert_eq "" "$(t749_scan "$T749_MUT")" "T749 变异 A 还原：复绿"

printf '\n每轮自动汇报\n' >> "$T749_MUT/.agents/skills/show-me-your-work.md"
t4_assert_contains "$(t749_scan "$T749_MUT")" 'show-me-your-work.md:禁自动触发' \
  "T749 变异 B：show-me-your-work 加回自动/每轮触发 ⇒ 必红"
cp "$T4_ROOT/.agents/skills/show-me-your-work.md" "$T749_MUT/.agents/skills/show-me-your-work.md"
t4_assert_eq "" "$(t749_scan "$T749_MUT")" "T749 变异 B 还原：复绿"

sed -i 's/^version: 58$/version: 57/' "$T749_MUT/.agents/prompts/product-manager.md"
t4_assert_contains "$(t749_scan "$T749_MUT")" 'product-manager.md:缺标记(version: 58)' \
  "T749 变异 C：PM 卡 version 未 bump ⇒ 必红"
cp "$T4_ROOT/.agents/prompts/product-manager.md" "$T749_MUT/.agents/prompts/product-manager.md"
t4_assert_eq "" "$(t749_scan "$T749_MUT")" "T749 变异 C 还原：复绿"

sed -i 's/按需读规程 20 份/按需读规程 18 份/' "$T749_MUT/.nao-fleet/product.md"
t4_assert_contains "$(t749_scan "$T749_MUT")" 'product.md:旧计数(按需读规程 18 份)' \
  "T749 变异 D：product 规程计数回退 18 份 ⇒ 必红"
cp "$T4_ROOT/.nao-fleet/product.md" "$T749_MUT/.nao-fleet/product.md"
t4_assert_eq "" "$(t749_scan "$T749_MUT")" "T749 变异 D 还原：复绿"

# ================================================================ T753：v1 设计验收闭环（D8 · 规程 / 模板 / 检查表 / 静态断言）
T753_SPECS=(
  '.agents/skills/test-design.md|Playwright|webapp-testing|不作审美唯一裁判|BR4|未验证实际视觉|未核|user-acceptance.md|截图矩阵'
  '.agents/checklists/qa.md|硬阻断|rubric|截图矩阵|未验证实际视觉|未核|用户验收清单|独立视觉评审|design-loop.md'
  '.agents/skills/design-loop.md|最多 3 轮|≤3 轮|截图矩阵|屏幕 × 状态|视口|主题|S4|S5|材料信封|硬阻断|质量维度|问题格式|PASS / REJECT|声明视口|截图或降级理由|2 秒|R1|R6|CP3'
  '.agents/skills/uiux-design.md|compact design plan|Design Baseline|design-preferences|防默认风格复核|4–6|signature|报告 ≤80 行|9 项'
  '.agents/checklists/uiux-designer.md|Design Baseline|compact design plan|异步抽检|外视评审|视觉契约'
  '.agents/checklists/rd-fe.md|截图自检|最多 3 轮|截图矩阵|visual/|剩余差异|未验证实际视觉|tokens|不得写「通过」'
  '.agents/checklists/pm.md|证据门|visual-evidence|design.md|独立视觉评审|PASS|Critical|Major|打回|异步抽检|第三方'
  '.agents/templates/task/visual-evidence.md.example|截图矩阵|自检轮次|剩余差异|独立外视评审|QA|未核|用户异步抽检|降级|PASS'
  '.agents/templates/README.md|visual-evidence.md.example'
  '.agents/templates/task/qa-verify.md.example|视觉证据|visual-evidence.md.example'
  '.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md|状态：decided|promoted-to：T753–T754|2027-01-01 用户确认|qwen3.8-flash|T755|T756'
  '.nao-fleet/task-idx.md|- D8 · LLM UI/UX 设计与多角色视觉验收闭环 · decided'
)
t753_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" spec rel rest miss="" tok n f
  local -a _toks
  for spec in "${T753_SPECS[@]}"; do
    rel="${spec%%|*}"; rest="${spec#*|}"
    if [ ! -f "$root/$rel" ]; then miss="${miss}缺文件:${rel};"; continue; fi
    IFS='|' read -ra _toks <<< "$rest"
    for tok in "${_toks[@]}"; do
      grep -qF -- "$tok" "$root/$rel" || miss="${miss}${rel}:缺标记(${tok});"
    done
  done
  # 旧绝对禁令清零（作用域：仅已改写的规程与 QA 清单，不含历史文档 / 角色卡）
  for rel in '.agents/skills/test-design.md' '.agents/checklists/qa.md' '.agents/skills/design-loop.md' '.agents/skills/uiux-design.md'; do
    f="$root/$rel"; [ -f "$f" ] || continue
    for tok in '本仓不做浏览器自动化' '不做浏览器自动化' '不做无头浏览器' '截图 diff' '截图对比' '启动了浏览器自动化'; do
      grep -qF -- "$tok" "$f" && miss="${miss}${rel}:禁旧禁令(${tok});"
    done
  done
  # design-loop 行数预算、D8 不得回 open
  if [ -f "$root/.agents/skills/design-loop.md" ]; then
    n="$(wc -l < "$root/.agents/skills/design-loop.md" | tr -d ' ')"
    [ "$n" -le 120 ] || miss="${miss}design-loop.md:行数=${n}(>120);"
  fi
  if [ -f "$root/.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md" ]; then
    grep -qE '^-[[:space:]]*状态：open' "$root/.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md" && miss="${miss}D8 notes:状态仍open;"
  fi
  if [ -f "$root/.nao-fleet/task-idx.md" ]; then
    grep -qF -- '- D8 · LLM UI/UX 设计与多角色视觉验收闭环 · open' "$root/.nao-fleet/task-idx.md" && miss="${miss}task-idx.md:D8仍open;"
  fi
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t753_scan "$T4_ROOT")" "T753 真仓：关键标记 / 禁令清零 / 四检查表 / 模板 / D8 decided / 行数全过"

T753_MUT="$LAB/t753-mut"; rm -rf "$T753_MUT"
mkdir -p "$T753_MUT/.nao-fleet/discussions/D8-uiux-visual-acceptance"
cp -r "$T4_ROOT/.agents" "$T753_MUT/.agents" || { t4_bad "T753 夹具：复制 .agents 失败"; t4_exit; }
for _rel in '.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md' '.nao-fleet/task-idx.md'; do
  cp "$T4_ROOT/$_rel" "$T753_MUT/$_rel" || { t4_bad "T753 夹具：复制 $_rel 失败"; t4_exit; }
done
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 夹具基线：整副本必绿"

printf '\n本仓不做浏览器自动化 / 截图 diff 对比\n' >> "$T753_MUT/.agents/skills/test-design.md"
t4_assert_contains "$(t753_scan "$T753_MUT")" '.agents/skills/test-design.md:禁旧禁令' \
  "T753 变异 A：恢复旧禁令 ⇒ 必红"
cp "$T4_ROOT/.agents/skills/test-design.md" "$T753_MUT/.agents/skills/test-design.md"
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 变异 A 还原：复绿"

rm -f "$T753_MUT/.agents/templates/task/visual-evidence.md.example"
t4_assert_contains "$(t753_scan "$T753_MUT")" '缺文件:.agents/templates/task/visual-evidence.md.example' \
  "T753 变异 B：删 visual-evidence 模板 ⇒ 必红"
cp "$T4_ROOT/.agents/templates/task/visual-evidence.md.example" "$T753_MUT/.agents/templates/task/visual-evidence.md.example"
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 变异 B 还原：复绿"

sed -i 's/最多 3 轮/最多 4 轮/g; s/≤3 轮/≤4 轮/g' "$T753_MUT/.agents/skills/design-loop.md"
t4_assert_contains "$(t753_scan "$T753_MUT")" '.agents/skills/design-loop.md:缺标记(最多 3 轮)' \
  "T753 变异 C：删自检≤3 轮上限 ⇒ 必红"
cp "$T4_ROOT/.agents/skills/design-loop.md" "$T753_MUT/.agents/skills/design-loop.md"
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 变异 C 还原：复绿"

sed -i 's/硬阻断/硬阻挡/g' "$T753_MUT/.agents/skills/design-loop.md"
t4_assert_contains "$(t753_scan "$T753_MUT")" '.agents/skills/design-loop.md:缺标记(硬阻断)' \
  "T753 变异 D：删 design-loop rubric 硬阻断 ⇒ 必红"
cp "$T4_ROOT/.agents/skills/design-loop.md" "$T753_MUT/.agents/skills/design-loop.md"
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 变异 D 还原：复绿"

grep -vF '证据门' "$T4_ROOT/.agents/checklists/pm.md" > "$T753_MUT/.agents/checklists/pm.md" || true
t4_assert_contains "$(t753_scan "$T753_MUT")" '.agents/checklists/pm.md:缺标记(证据门)' \
  "T753 变异 E：删 PM 证据门 ⇒ 必红"
cp "$T4_ROOT/.agents/checklists/pm.md" "$T753_MUT/.agents/checklists/pm.md"
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 变异 E 还原：复绿"

sed -i 's/^- 状态：decided$/- 状态：open/' "$T753_MUT/.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md"
t4_assert_contains "$(t753_scan "$T753_MUT")" 'D8 notes:状态仍open' \
  "T753 变异 F：D8 回到 open ⇒ 必红"
cp "$T4_ROOT/.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md" "$T753_MUT/.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md"
t4_assert_eq "" "$(t753_scan "$T753_MUT")" "T753 变异 F 还原：复绿"

# ================================================================ T755：QA 卡视觉验收旧禁令措辞同步（v23 / updated 2027-01-01）
t755_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" qa="$1/.agents/prompts/test-engineer.md" prod="$1/.nao-fleet/product.md" miss="" tok n
  if [ ! -f "$qa" ]; then printf '缺文件:.agents/prompts/test-engineer.md'; return; fi
  n="$(wc -l < "$qa" | tr -d ' ')"
  [ "$n" -le 100 ] || miss="${miss}test-engineer.md:行数=${n}(>100);"
  grep -qF -- 'version: 23' "$qa" || miss="${miss}test-engineer.md:缺标记(version: 23);"
  grep -qF -- 'updated: 2027-01-01' "$qa" || miss="${miss}test-engineer.md:缺标记(updated: 2027-01-01);"
  for tok in '截图证据' 'webapp-testing' '无头截图' '截图矩阵' '不作审美唯一裁判' '硬阻断' '质量维度' '独立视觉评审' 'BR4' '未验证实际视觉 / 未核' '不得假通过' '用户验收清单' '可异步抽检' 'test-design.md「视觉/UI 呈现验证」' 'design-loop.md' 'uiux-design.md'; do
    grep -qF -- "$tok" "$qa" || miss="${miss}test-engineer.md:缺标记(${tok});"
  done
  for tok in '不做浏览器自动化' '不做无头浏览器' '截图对比' '启动了浏览器自动化'; do
    grep -qF -- "$tok" "$qa" && miss="${miss}test-engineer.md:禁旧禁令(${tok});"
  done
  if [ -f "$prod" ]; then
    n="$(wc -l < "$prod" | tr -d ' ')"
    [ "$n" -le 120 ] || miss="${miss}product.md:行数=${n}(>120);"
    [ "$(grep -c '^## ' "$prod" || true)" = "10" ] || miss="${miss}product.md:章节数!=10;"
    [ "$(grep -c '^|' "$prod" || true)" = "0" ] || miss="${miss}product.md:含表格;"
    for tok in 'card version pm58 / arch19 / qa23' 'qa 2027-01-01' '已发布 npm 版本：0.69.0' '确认人：用户确认（2027-01-01）'; do
      grep -qF -- "$tok" "$prod" || miss="${miss}product.md:缺标记(${tok});"
    done
    grep -qF -- 'qa22' "$prod" && miss="${miss}product.md:旧qa版本(qa22);"
  fi
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t755_scan "$T4_ROOT")" "T755 真仓：QA 卡关键标记/旧禁令清零/版本行数 + product 事实全过"

T755_MUT="$LAB/t755-mut"; rm -rf "$T755_MUT"
mkdir -p "$T755_MUT/.nao-fleet"
cp -r "$T4_ROOT/.agents" "$T755_MUT/.agents" || { t4_bad "T755 夹具：复制 .agents 失败"; t4_exit; }
cp "$T4_ROOT/.nao-fleet/product.md" "$T755_MUT/.nao-fleet/product.md" || { t4_bad "T755 夹具：复制 product 失败"; t4_exit; }
t4_assert_eq "" "$(t755_scan "$T755_MUT")" "T755 夹具基线：整副本必绿"

printf '\n不做浏览器自动化 / 不做无头浏览器 / 截图对比\n' >> "$T755_MUT/.agents/prompts/test-engineer.md"
t4_assert_contains "$(t755_scan "$T755_MUT")" 'test-engineer.md:禁旧禁令(不做浏览器自动化)' \
  "T755 变异 A：恢复旧视觉禁令 ⇒ 必红"
cp "$T4_ROOT/.agents/prompts/test-engineer.md" "$T755_MUT/.agents/prompts/test-engineer.md"
t4_assert_eq "" "$(t755_scan "$T755_MUT")" "T755 变异 A 还原：复绿"

sed -i 's/^version: 23$/version: 22/' "$T755_MUT/.agents/prompts/test-engineer.md"
t4_assert_contains "$(t755_scan "$T755_MUT")" 'test-engineer.md:缺标记(version: 23)' \
  "T755 变异 B：版本未 bump（22）⇒ 必红"
cp "$T4_ROOT/.agents/prompts/test-engineer.md" "$T755_MUT/.agents/prompts/test-engineer.md"
t4_assert_eq "" "$(t755_scan "$T755_MUT")" "T755 变异 B 还原：复绿"

sed -i 's/qa23/qa22/; s/；qa 2027-01-01//' "$T755_MUT/.nao-fleet/product.md"
t4_assert_contains "$(t755_scan "$T755_MUT")" 'product.md:缺标记(card version pm58 / arch19 / qa23)' \
  "T755 变异 C：product 卡版本事实回退 qa22 ⇒ 必红"
cp "$T4_ROOT/.nao-fleet/product.md" "$T755_MUT/.nao-fleet/product.md"
t4_assert_eq "" "$(t755_scan "$T755_MUT")" "T755 变异 C 还原：复绿"

# ================================================================ T757：内容审计清理（模板索引 / start 下一步路径 / pm-routing 旧口径）
t757_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" rel f miss="" tok
  # AC1：templates/README.md 含 nao-fleet/ 分类节 + 全部 8 个模板行（epic 不再无引用）
  rel='.agents/templates/README.md'
  f="$root/$rel"
  if [ ! -f "$f" ]; then
    miss="${miss}缺文件:${rel};"
  else
    grep -qE '^## nao-fleet/' "$f" || miss="${miss}${rel}:缺nao-fleet节;"
    for tok in brief.md.example config.yaml.example deps.md.example epic.md.example notes.md.example README.md.example task-archive.md.example task-idx.md.example; do
      grep -qF -- "\`${tok}\`" "$f" || miss="${miss}${rel}:缺模板(${tok});"
    done
  fi
  # AC2：ensure.sh 按 TASKS_LAYOUT 输出台账路径，不再写死旧提示
  rel='.agents/scripts/fleet/lib/ensure.sh'
  f="$root/$rel"
  if [ ! -f "$f" ]; then
    miss="${miss}缺文件:${rel};"
  else
    grep -qF -- 'TASKS_LAYOUT' "$f" || miss="${miss}${rel}:缺layout判定;"
    grep -qF -- '下一步：读 %s' "$f" || miss="${miss}${rel}:下一步未走变量;"
    grep -qF -- 'docs/tasks-state.md' "$f" && miss="${miss}${rel}:写死旧路径;"
  fi
  # AC3：pm-routing.md 旧 docs/prds 口径清零，指向当前决策留痕
  rel='.agents/skills/pm-routing.md'
  f="$root/$rel"
  if [ ! -f "$f" ]; then
    miss="${miss}缺文件:${rel};"
  else
    grep -qF -- 'docs/prds' "$f" && miss="${miss}${rel}:旧路径(docs/prds);"
    grep -qF -- '.nao-fleet/tasks/' "$f" || miss="${miss}${rel}:缺当前任务留痕;"
    grep -qF -- '.nao-fleet/task-idx.md' "$f" || miss="${miss}${rel}:缺任务索引;"
  fi
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t757_scan "$T4_ROOT")" "T757 真仓：templates README 八模板 / ensure.sh layout 提示 / pm-routing 当前口径全过"

T757_MUT="$LAB/t757-mut"; rm -rf "$T757_MUT"; mkdir -p "$T757_MUT"
cp -r "$T4_ROOT/.agents" "$T757_MUT/.agents" || { t4_bad "T757 夹具：复制 .agents 失败"; t4_exit; }
t4_assert_eq "" "$(t757_scan "$T757_MUT")" "T757 夹具基线：整副本必绿"

grep -vF '`epic.md.example`' "$T4_ROOT/.agents/templates/README.md" > "$T757_MUT/.agents/templates/README.md"
t4_assert_contains "$(t757_scan "$T757_MUT")" 'templates/README.md:缺模板(epic.md.example)' \
  "T757 变异 A：删 templates README 的 epic 行 ⇒ 必红"
cp "$T4_ROOT/.agents/templates/README.md" "$T757_MUT/.agents/templates/README.md"
t4_assert_eq "" "$(t757_scan "$T757_MUT")" "T757 变异 A 还原：复绿"

printf '\n③ 读 docs/prds / docs/adr / .nao-fleet/task-idx.md 等决策留痕\n' >> "$T757_MUT/.agents/skills/pm-routing.md"
t4_assert_contains "$(t757_scan "$T757_MUT")" 'pm-routing.md:旧路径(docs/prds)' \
  "T757 变异 B：恢复 pm-routing 旧 docs/prds 口径 ⇒ 必红"
cp "$T4_ROOT/.agents/skills/pm-routing.md" "$T757_MUT/.agents/skills/pm-routing.md"
t4_assert_eq "" "$(t757_scan "$T757_MUT")" "T757 变异 B 还原：复绿"

printf "    printf '[fleet] 下一步：读 docs/tasks-state.md「PM 接续快照」\\n'\n" >> "$T757_MUT/.agents/scripts/fleet/lib/ensure.sh"
t4_assert_contains "$(t757_scan "$T757_MUT")" 'ensure.sh:写死旧路径' \
  "T757 变异 C：恢复 ensure.sh 写死旧提示 ⇒ 必红"
cp "$T4_ROOT/.agents/scripts/fleet/lib/ensure.sh" "$T757_MUT/.agents/scripts/fleet/lib/ensure.sh"
t4_assert_eq "" "$(t757_scan "$T757_MUT")" "T757 变异 C 还原：复绿"

# ================================================================ T758：源头仓机制内容审计动作指令（docs/mechanism-audit.md + AGENTS 指针）
t758_scan() { # <根> → 违规清单（空 = 全过）
  local root="$1" doc="$1/docs/mechanism-audit.md" agents="$1/AGENTS.md" pkg="$1/package.json" miss="" tok n
  if [ ! -f "$doc" ]; then
    miss="${miss}缺文件:docs/mechanism-audit.md;"
  else
    n="$(wc -l < "$doc" | tr -d ' ')"
    [ "$n" -ge 80 ] && [ "$n" -le 170 ] || miss="${miss}docs/mechanism-audit.md:行数=${n}(期望80..170);"
    for tok in '源头仓专用' '不是随包技能' '不做分支修剪' '默认只读' '无引用 ≠ 必删' '无引用候选' '注入内过期' '重复冗余' 'legacy-ok' '误报' '位置（文件:行）' '证据' '建议动作' '风险与注入影响' '建议任务' 'git pull --ff-only' 'rg -n' 'python3' 'apps/document' 'docs/prds' 'epic.md.example' 'ensure.sh' 'pm-routing.md' 'pi.skills' '不自动' '不发布' '不跑全量'; do
      grep -qF -- "$tok" "$doc" || miss="${miss}docs/mechanism-audit.md:缺标记(${tok});"
    done
  fi
  if [ ! -f "$agents" ]; then
    miss="${miss}缺文件:AGENTS.md;"
  else
    grep -qF -- 'docs/mechanism-audit.md' "$agents" || miss="${miss}AGENTS.md:缺机制内容审计指针;"
    grep -qF -- '源头仓专用' "$agents" || miss="${miss}AGENTS.md:指针缺源头仓专用;"
    grep -qF -- '不做分支修剪' "$agents" || miss="${miss}AGENTS.md:指针缺不做分支修剪;"
  fi
  if [ ! -f "$pkg" ]; then
    miss="${miss}缺文件:package.json;"
  else
    n="$(python3 - "$pkg" <<'PY'
import json, sys
p = json.load(open(sys.argv[1], encoding='utf-8'))
errs = []
if any('docs' in f for f in p.get('files', [])):
    errs.append('files含docs')
skills = (p.get('pi') or {}).get('skills', [])
if any('mechanism-audit' in s for s in skills):
    errs.append('pi.skills含mechanism-audit')
if len(skills) != 15:
    errs.append('pi.skills数量=%d' % len(skills))
print(';'.join(errs))
PY
)"
    [ -z "$n" ] || miss="${miss}package.json:${n};"
  fi
  if [ ! -d "$root/.agents" ]; then
    miss="${miss}缺目录:.agents;"
  else
    n="$(find "$root/.agents" -type f | wc -l | tr -d ' ')"
    [ "$n" = "145" ] || miss="${miss}.agents:files=${n}(期望145);"
    if grep -rqF -- 'mechanism-audit' "$root/.agents"; then
      miss="${miss}.agents:出现mechanism-audit引用;"
    fi
  fi
  printf '%s' "$miss"
}
t4_assert_eq "" "$(t758_scan "$T4_ROOT")" "T758 真仓：文档关键标记/AGENTS 指针/package 边界/.agents 145 不变全过"

T758_MUT="$LAB/t758-mut"; rm -rf "$T758_MUT"; mkdir -p "$T758_MUT/docs"
cp -r "$T4_ROOT/.agents" "$T758_MUT/.agents" || { t4_bad "T758 夹具：复制 .agents 失败"; t4_exit; }
cp "$T4_ROOT/docs/mechanism-audit.md" "$T758_MUT/docs/mechanism-audit.md" || { t4_bad "T758 夹具：复制文档失败"; t4_exit; }
cp "$T4_ROOT/AGENTS.md" "$T758_MUT/AGENTS.md" || { t4_bad "T758 夹具：复制 AGENTS.md 失败"; t4_exit; }
cp "$T4_ROOT/package.json" "$T758_MUT/package.json" || { t4_bad "T758 夹具：复制 package.json 失败"; t4_exit; }
t4_assert_eq "" "$(t758_scan "$T758_MUT")" "T758 夹具基线：整副本必绿"

grep -vF -- 'docs/mechanism-audit.md' "$T4_ROOT/AGENTS.md" > "$T758_MUT/AGENTS.md" || true
t4_assert_contains "$(t758_scan "$T758_MUT")" 'AGENTS.md:缺机制内容审计指针' \
  "T758 变异 A：删 AGENTS.md 指针 ⇒ 必红"
cp "$T4_ROOT/AGENTS.md" "$T758_MUT/AGENTS.md"
t4_assert_eq "" "$(t758_scan "$T758_MUT")" "T758 变异 A 还原：复绿"

grep -vF -- '不做分支修剪' "$T4_ROOT/docs/mechanism-audit.md" > "$T758_MUT/docs/mechanism-audit.md" || true
t4_assert_contains "$(t758_scan "$T758_MUT")" 'docs/mechanism-audit.md:缺标记(不做分支修剪)' \
  "T758 变异 B：删文档关键段 ⇒ 必红"
cp "$T4_ROOT/docs/mechanism-audit.md" "$T758_MUT/docs/mechanism-audit.md"
t4_assert_eq "" "$(t758_scan "$T758_MUT")" "T758 变异 B 还原：复绿"

python3 - "$T758_MUT/package.json" <<'PY'
import json, sys
p = json.load(open(sys.argv[1], encoding='utf-8'))
p.setdefault('files', []).append('docs/')
p.setdefault('pi', {}).setdefault('skills', []).append('./.agents/skills/mechanism-audit/SKILL.md')
json.dump(p, open(sys.argv[1], 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
PY
t4_assert_contains "$(t758_scan "$T758_MUT")" 'package.json:files含docs' \
  "T758 变异 C：文档进 npm files 且登记随包技能 ⇒ 必红"
t4_assert_contains "$(t758_scan "$T758_MUT")" 'pi.skills含mechanism-audit' \
  "T758 变异 C：随包技能登记被点名"
cp "$T4_ROOT/package.json" "$T758_MUT/package.json"
t4_assert_eq "" "$(t758_scan "$T758_MUT")" "T758 变异 C 还原：复绿"

t4_exit
