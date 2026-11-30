#!/usr/bin/env bash
# 用例 34 —— 端前提声明一致性单点 warn（#124 · AC5/AC6）
#
# 判据来源：Issue #124（§范围 5 · §AC5 · §AC6）· 上游 `docs/reports/118-mechanism-review.md`
#   §四 T1（`.agents/**/*.md` 0 次 herdr，实现默认 herdr ⇒ 口径整层脱节）与 §八 D4
#   （裁定：**不加新闸门**，改为现有 `check` 内**单点 warn** —— 比对「协议 / `AGENTS.md` 声明的默认后端」
#   与「`nao-fleet.sh` 唯一赋值点的默认后端」；不一致 ⇒ warn，**不改 rc**）。
#
# 断言分组：
#   A 一致（基座原样）⇒ 摘要无 `warn=` 字段、`-v` 零端前提 warn；显式 `=tmux` 下默认摘要仍 2 行（golden 不破）
#   B 负控①（AC6）：协议改回旧口径「唯一路径 … tmux」⇒ 恰 1 条 warn，点名协议 + 实现来源，rc 仍 0，
#     且摘要 `warn=1`（计入 warn=N）；还原 ⇒ warn 消失（双向）
#   C 负控②（AC2）：`AGENTS.md` 声明改成「默认 tmux」⇒ 恰 1 条 warn，点名 `AGENTS.md`（且不误点名协议），
#     rc 仍 0；还原 ⇒ warn 消失（双向）
#   D 静态面：单点实现 + 单点调用且 warn-only（`|| true`）· 默认后端仍只有唯一赋值点（warn 不重述字面量）
#     · 仓库口径已对齐（`.agents` 有 herdr、无「唯一路径 … tmux」旧口径）
#
# 夹具：`$FX` = `.agents` 副本 + `AGENTS.md` 副本 —— 被测比对目标就是 `$SKILLS_DIR` 下的这两个文件，
#   故负控只动夹具、**不碰仓库工作区**。后端可用性用桩（herdr / tmux / pi）⇒ 两后端跑同一组断言。
#
# 读数口径：warn 行只在 `-v`（或失败展开）时可见，摘要模式只露 `warn=N` ⇒ 两种读数各断言一次
#   （「看得见」与「被计数」是两条判据，缺一即是静默或不计分）。
#
# 能力门：无（纯 bash + 夹具副本；不建 server / 不 spawn pane / 零网络）。
set -uo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

FLEET="$T4_ROOT/.agents/scripts/nao-fleet.sh"
FLEET_BUNDLE="$(t4_fleet_bundle "$T4_ROOT/.agents/scripts")"   # T567-A：只读内容断言按文件集（入口 + fleet/lib）
t4_assert_file "$FLEET" "被测脚本存在（nao-fleet.sh）"

# ---------------------------------------------------------------- 夹具
# 每次重建（避免二次跑沿用到上一轮变异过的副本）
rm -rf "$T4_CACHE_DIR/c34"
FX="$T4_CACHE_DIR/c34/repo"
BIN="$T4_CACHE_DIR/c34/bin"
AGENT_EMPTY="$T4_CACHE_DIR/c34/pi-empty"
BAK="$T4_CACHE_DIR/c34/bak"
mkdir -p "$FX" "$BIN" "$AGENT_EMPTY" "$BAK"
cp -r "$T4_ROOT/.agents" "$FX/.agents" || t4_blocked "夹具复制 .agents 失败"
cp "$T4_ROOT/AGENTS.md" "$FX/AGENTS.md" || t4_blocked "夹具复制 AGENTS.md 失败"
PROTO="$FX/.agents/common/intercom-protocol.md"
AGENTS="$FX/AGENTS.md"
cp "$PROTO" "$BAK/intercom-protocol.md"
cp "$AGENTS" "$BAK/AGENTS.md"

# 桩：只满足「运行前提」段与 pi 版本断言的机械面（不建任何 session / pane / server）
printf '#!/usr/bin/env bash\nprintf "herdr 0.9.1\\n"\n' > "$BIN/herdr"
printf '#!/usr/bin/env bash\nprintf "pi 1.5.2\\n"\n' > "$BIN/pi"
printf '#!/usr/bin/env bash\nexit 0\n' > "$BIN/tmux"
chmod +x "$BIN/herdr" "$BIN/pi" "$BIN/tmux"

# 环境：清掉宿主继承的 HERDR_*（枚举清，不只 -u 已知变量 —— 与 lib-backend 同纪律），
#   否则在 herdr pane 内跑本用例会把真实 HERDR_SESSION 带进夹具 ⇒ check 去问真 server（假红/串台）。
C34_CLEAN=(env -u NAO_STASH_ROOT)   # #126 P3④：夹具 check 不适用 stash 闸 ⇒ 摘掉宿主注入根
for _v in $(env | grep -o '^HERDR_[A-Z_]*' || true); do C34_CLEAN+=(-u "$_v"); done
C34_ENV=("${C34_CLEAN[@]}" NAO_SKILLS="$FX" PI_CODING_AGENT_DIR="$AGENT_EMPTY" PATH="$BIN:$PATH")

C34_RC=0; C34_OUT=""; C34_SUM=""
run_check() { # 参数透传（如 -v）；$FX = 夹具包根
  local of ef; of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$FX" && "${C34_ENV[@]}" bash .agents/scripts/nao-fleet.sh check "$@" ) >"$of" 2>"$ef"
  C34_RC=$?
  C34_OUT="$(cat "$of"; cat "$ef")"
  rm -f "$of" "$ef"
}
premise_warns() { printf '%s\n' "$C34_OUT" | grep -c '^  ! 端前提' || true; }
# 变异 helper（T555/QA P1 加固）：把某行的**后端声明**改成 tmux —— 锚 = 「默认后端」+ 其后的后端名，
#   锚的**硬前缀**是「默认后端」（与实现 `premise_declared_backend` 的解析式一致）；其后等号/空格可有可无：
#   `默认后端 = herdr` / `默认后端 herdr` 都认，**`默认herdr`（无「后端」二字）不认** —— 与实现同步，
#   不再声称超出实现的覆盖面（QA P3-5：注释曾写「`默认herdr` 也认」，实测不认）。
#   为什么：上一版硬编码 `s/默认 herdr/默认 tmux/`，PM 把 AGENTS.md 改写成「默认后端 = herdr」后
#   变异静默失配（0 命中 ⇒ 下方自证断言才红）—— 自证断言是最后一道闸，锚本身要更稳。
mut_decl_tmux() { # <file> <line>
  sed -i "${2}s/默认后端[[:space:]]*\(=[[:space:]]*\)\?herdr/默认后端\1tmux/" "$1"
}
decl_is_tmux() { # <line 文本> → 0/1
  grep -qE '默认后端[[:space:]]*(=[[:space:]]*)?tmux' <<< "$1"
}
restore() { cp "$BAK/intercom-protocol.md" "$PROTO"; cp "$BAK/AGENTS.md" "$AGENTS"; }

# ============================================================ A 一致（基座原样）
run_check
C34_SUM="$C34_OUT"
t4_assert_eq "0" "$C34_RC" "A1 一致：check rc=0"
t4_assert_not_contains "$C34_SUM" "warn=" "A2 一致：摘要无 warn= 字段（端前提 warn 不是常驻噪音）"
t4_assert_contains "$C34_SUM" "check: OK" "A3 一致：摘要行照常输出"
if [ "${NAO_TERMINAL:-}" = "tmux" ]; then
  t4_assert_eq "2" "$(printf '%s\n' "$C34_SUM" | grep -c . || true)" \
    "A4 一致 + 显式 =tmux：默认摘要仍 2 行（一致时零输出 ⇒ 旧 golden 不破）"
else
  t4_note backend-gate "A4 行数断言仅 tmux 后端（herdr 摘要另含「生效后端」行，口径见 cases/06）"
fi
run_check -v
t4_assert_eq "0" "$(premise_warns)" "A5 一致 + -v：报告里也零端前提 warn（不是只在摘要里隐身）"
t4_assert_eq "0" "$C34_RC" "A6 一致 + -v：rc=0"

# ============================================================ B 负控①（AC6）：协议改回 tmux 唯一
# T555：协议已改为「唯一后端 = herdr」⇒ 本组改为**直接注入旧后端声明**（`默认后端 = tmux`），
#   判据对象 = 「声明 tmux ⇒ warn 点名『已移除』+ 实现来源」。
sed -i -e 's/默认后端 = herdr/默认后端 = tmux/g' -e 's/默认后端 herdr/默认后端 = tmux/g' "$PROTO"
t4_assert_eq "1" "$(grep -c '默认后端 = tmux' "$PROTO" || true)" \
  "B0 变异自证：夹具协议已含旧后端声明「默认后端 = tmux」（判据非空转）"
t4_assert_eq "0" "$(grep -c '默认\(后端 \)\?herdr' "$PROTO" || true)" \
  "B0b 变异自证：夹具协议已无「默认 … herdr」声明"
run_check -v
t4_assert_eq "0" "$C34_RC" "B1 协议回退 tmux：warn 不改 rc（仍 0）"
t4_assert_eq "1" "$(premise_warns)" "B2 协议回退 tmux：恰 1 条端前提 warn（单点，不重复）"
t4_assert_contains "$C34_OUT" "端前提声明不一致：.agents/common/intercom-protocol.md:" \
  "B3 warn 点名声明来源（路径 + 行号形态）"
t4_assert_match "$C34_OUT" 'intercom-protocol\.md:[0-9]+ 声明默认后端 = tmux' \
  "B3b warn 给出「文件:行号 + 解析值」（不是只给文件名）"
t4_assert_contains "$C34_OUT" "nao-fleet.sh" "B4 warn 点名实现来源（nao-fleet.sh 默认后端）"
t4_assert_eq "0" "$(printf '%s\n' "$C34_OUT" | grep -c 'AGENTS\.md:' || true)" \
  "B5 只点名真正不一致的那一处（不误伤 AGENTS.md）"
run_check
t4_assert_eq "0" "$C34_RC" "B6 摘要模式：rc 仍 0（warn 不改 rc）"
t4_assert_match "$C34_OUT" 'warn=1' "B7 摘要模式：该 warn 计入 warn=N（被计数，不静默）"

restore
run_check -v
t4_assert_eq "0" "$(premise_warns)" "B8 还原一致：warn 消失（双向）"
t4_assert_eq "0" "$C34_RC" "B9 还原一致：rc=0"

# ============================================================ C 负控②（AC2 + P2-1）：AGENTS.md 单行 / 双行回退
# P2-1 背景（QA 复核）：旧实现只取「第一条能解析出后端的前提行」⇒ 只回退 `:18`（#124 的原始症状行）
#   而 `:33` 仍是 herdr 时判「一致」⇒ 守护静默失效。本组三种形态都断言：
#   ① 仅 `:18` 回退旧文（不可比对 ⇒ nodecl）② 仅 `:33` 声明改成 tmux ③ 两行都改（条数 = 声明行数，不刷屏）
L18="$(grep -n '仅 pi 宿主' "$AGENTS" | head -1 | cut -d: -f1)"
L33="$(grep -n '布局/宿主/句柄语义' "$AGENTS" | head -1 | cut -d: -f1)"
t4_assert_ne "" "$L18" "C0a 夹具定位：AGENTS.md「仅 pi 宿主」行 = :$L18"
t4_assert_ne "" "$L33" "C0b 夹具定位：AGENTS.md「布局/宿主/句柄语义」行 = :$L33"

# C1 仅 :18 回退成 v0.23.0 前的原文（#124 的原始症状行；解析不出后端 ⇒ nodecl）
sed -i "${L18}s/.*/- **仅 pi 宿主（唯一，无第二宿主）**：机制只支持 **pi ≥1.4.0 + tmux**。/" "$AGENTS"
t4_assert_eq "0" "$(sed -n "${L18}p" "$AGENTS" | grep -c '默认' || true)" \
  "C1a 变异自证：:${L18} 已无「默认 …」声明（回退到旧文形态）"
run_check -v
t4_assert_eq "0" "$C34_RC" "C1b 仅 :${L18} 回退：warn 不改 rc（仍 0）"
t4_assert_eq "1" "$(premise_warns)" "C1c 仅 :${L18} 回退：恰 1 条端前提 warn（**P2-1 盲区：旧实现此处为 0**）"
t4_assert_contains "$C34_OUT" "AGENTS.md:${L18}" "C1d warn 点名 :${L18}（行号级定位）"
t4_assert_contains "$C34_OUT" "端前提行未给出可比对的后端声明" \
  "C1d2 nodecl 分支文案 = 「端前提行未给出可比对的后端声明」（P3-8：不再把下游项目的『运行前提』称作端前提声明）"
t4_assert_eq "0" "$(printf '%s\n' "$C34_OUT" | grep -c "AGENTS\.md:${L33}" || true)" \
  "C1e 不误点名未改动的 :${L33}"
restore

# C2 仅 :33 声明改成 tmux（:18 仍 herdr）
mut_decl_tmux "$AGENTS" "$L33"
t4_assert_eq "1" "$(decl_is_tmux "$(sed -n "${L33}p" "$AGENTS")" && echo 1 || echo 0)" \
  "C2a 变异自证：仅 :${L33} 改成 tmux（锚按「默认后端」定位，不绑等号写法）"
run_check -v
t4_assert_eq "0" "$C34_RC" "C2b 仅 :${L33} 改 tmux：warn 不改 rc（仍 0）"
t4_assert_eq "1" "$(premise_warns)" "C2c 仅 :${L33} 改 tmux：恰 1 条端前提 warn"
t4_assert_contains "$C34_OUT" "AGENTS.md:${L33}" "C2d warn 点名 :${L33}（check 认这处，不只认协议文件）"
t4_assert_contains "$C34_OUT" "nao-fleet.sh" "C2e warn 点名实现来源"
t4_assert_eq "0" "$(printf '%s\n' "$C34_OUT" | grep -c 'intercom-protocol\.md:' || true)" \
  "C2f 不误伤协议文件（协议本就一致）"
restore

# C3 两行都改 ⇒ 条数 = 声明行数（各 1 条，不重复刷屏、不合并吞行号）
sed -i "${L18}s/.*/- **仅 pi 宿主（唯一，无第二宿主）**：机制只支持 **pi ≥1.4.0 + tmux**。/" "$AGENTS"
mut_decl_tmux "$AGENTS" "$L33"
run_check -v
t4_assert_eq "0" "$C34_RC" "C3a 两行都改：warn 不改 rc（仍 0）"
t4_assert_eq "2" "$(premise_warns)" "C3b 两行都改：恰 2 条（= 声明行数；不重复刷屏）"
t4_assert_eq "1" "$(printf '%s\n' "$C34_OUT" | grep -c "AGENTS\.md:${L18}" || true)" \
  "C3c :${L18} 恰 1 条（无重复）"
t4_assert_eq "1" "$(printf '%s\n' "$C34_OUT" | grep -c "AGENTS\.md:${L33}" || true)" \
  "C3d :${L33} 恰 1 条（无重复）"
t4_assert_eq "0" "$(printf '%s\n' "$C34_OUT" | grep -c 'AGENTS\.md（AGENTS\.md）' || true)" \
  "C3e warn 文案无 label 重复（P3-3：不再出现「AGENTS.md（AGENTS.md）」）"

restore
run_check -v
t4_assert_eq "0" "$(premise_warns)" "C4 还原一致：warn 消失（双向）"
t4_assert_eq "0" "$C34_RC" "C5 还原一致：rc=0"

# ============================================================ E 不适用面（P1-1）：absent ⇒ 零输出、零 warn
# P1-1（QA 二轮）：`absent` 曾是**单 token**输出，调用方读成 `n=absent, decl=""` ⇒ 落进「不一致」分支 ⇒
#   npm 安装态（包内不带 `AGENTS.md`）每次 `check` 常驻一条乱码式假 warn。本组把「不适用」钉成判据：
#   **判定** = 文件不存在 / 存在但无任何端前提声明行 ⇒ **零输出**（不产生 warn、不进 warn=N）。
# E1 夹具无 `AGENTS.md`（= npm 包根形态）：零 warn + rc=0
mv "$AGENTS" "$BAK/AGENTS.e1"
run_check -v
t4_assert_eq "0" "$(premise_warns)" "E1 无 AGENTS.md（npm 包根形态）：零端前提 warn"
t4_assert_eq "0" "$C34_RC" "E1b 无 AGENTS.md：rc=0（不因缺文件置红）"
mv "$BAK/AGENTS.e1" "$AGENTS"

# E2 `AGENTS.md` 存在但无任何声明行（下游项目常见）：零 warn + rc=0
#   注意：夹具正文**不得**出现标记词（`运行前提|机制只支持|端前提`）—— 出现标记却无声明 = `nodecl` ⇒ 必 warn（by design）
printf '# 夹具 AGENTS.md\n\n- 项目属性：仅测试夹具，不谈终端后端。\n' > "$AGENTS"
run_check -v
t4_assert_eq "0" "$(premise_warns)" "E2 AGENTS.md 无端前提声明行：零端前提 warn（不适用）"
t4_assert_eq "0" "$C34_RC" "E2b AGENTS.md 无端前提行：rc=0"
cp "$BAK/AGENTS.md" "$AGENTS"

# E3 仅协议文件在场（AGENTS.md 缺失）+ 协议缺失对照：前者零 warn；后者 warn 也为 0（rc 由既有「公共规范缺失」判红）
mv "$AGENTS" "$BAK/AGENTS.e3"
mv "$PROTO" "$BAK/proto.e3"
run_check -v
t4_assert_eq "0" "$(premise_warns)" "E3 协议文件也缺失：端前提 warn 仍 0（不适用不刷屏）"
mv "$BAK/proto.e3" "$PROTO"
run_check -v
t4_assert_eq "0" "$(premise_warns)" "E3b 仅协议在场：端前提 warn 0"
t4_assert_eq "0" "$C34_RC" "E3c 仅协议在场：rc=0"
mv "$BAK/AGENTS.e3" "$AGENTS"

# E4 回归位（真实安装信道的最小化形态）：无 AGENTS.md 时摘要**不得**出现 warn= 字段
# P3-7（QA 三轮 · 防空转）：`not_contains` 单用会被「check 早退且输出为空」空转通过 ⇒ 每条各配**正锚**
#   （E4 = 摘要行正锚 + rc；E4b = `-v` 的「运行前提」段正锚 + rc）。变异自证见报告 §P3-7。
mv "$AGENTS" "$BAK/AGENTS.e4"
run_check
t4_assert_eq "0" "$C34_RC" "E4a 无 AGENTS.md：rc=0（正锚 ⇒ 早退且非 0 不会混过）"
t4_assert_contains "$C34_OUT" "check: OK" "E4b 无 AGENTS.md：摘要行在场（正锚 ⇒ 空输出不会空转通过）"
t4_assert_not_contains "$C34_OUT" "warn=" "E4c 无 AGENTS.md：默认摘要无 warn= 字段（不常驻）"
run_check -v
t4_assert_eq "0" "$C34_RC" "E4d 无 AGENTS.md + -v：rc=0（正锚）"
t4_assert_contains "$C34_OUT" "== 运行前提" "E4e 无 AGENTS.md + -v：报告正文在场（正锚 ⇒ 空输出不会空转通过）"
t4_assert_not_contains "$C34_OUT" "AGENTS.md:absent" "E4f 无 AGENTS.md：不再出现 \`AGENTS.md:absent\` 乱码式文案"
mv "$BAK/AGENTS.e4" "$AGENTS"

# ============================================================ F 矛盾守卫（T603/AC9 · Issue #301）：显式 app ∧ HERDR_ENV=1
# 判据（PRD §七 AC9）：`term_backend` **单点** ⇒ 一行 stderr + `exit 2`（命令未执行），点名两个键并给
#   `NAO_TERMINAL=herdr` 的**可粘贴行**；**不做任何形态自判**（自判另立项，AC7 不激活）。
# 三态负控（都要断言）：② 仅 HC_*（无 HERDR_ENV）⇒ 放行 · ③ 显式 herdr ∧ HERDR_ENV=1 ⇒ 放行。
#   ③ 的「未设」形态 = 显式 herdr —— `NAO_TERMINAL="${NAO_TERMINAL:-herdr}"` 是唯一赋值点（D3 已钉），
#   `:`-默认等价 ⇒ 不另造 unset 探针（否则要在 cases/06 的默认值探针白名单上加文件）。
F_RC=0; F_OUT=""; F_ERR=""
run_guard() { # <脚本路径> [KEY=VALUE…]：额外 env 只许赋值形态（选项落在赋值之后会被 env 拒）
  local script="${1-}" of ef; shift || true
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$FX" && "${C34_ENV[@]}" "$@" timeout 120 bash "$script" check ) >"$of" 2>"$ef"
  F_RC=$?; F_OUT="$(cat "$of")"; F_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}
FLEET_F="$FX/.agents/scripts/nao-fleet.sh"
run_guard "$FLEET_F" NAO_TERMINAL=app HERDR_ENV=1
t4_assert_ne "124" "$F_RC" "F0 守卫调用未超时（timeout 120 兜底；超时不能混成「守卫生效」）"
t4_assert_eq "2" "$F_RC" "F1 显式 app ∧ HERDR_ENV=1 ⇒ exit 2（fail loud，不静默降级）"
t4_assert_eq "1" "$(grep -c . <<< "$F_ERR" || true)" "F2 stderr 恰 1 行（不刷屏）"
t4_assert_contains "$F_ERR" "NAO_TERMINAL=app" "F3 点名第一个键（NAO_TERMINAL=app）"
t4_assert_contains "$F_ERR" "HERDR_ENV=1" "F3b 点名第二个键（HERDR_ENV=1）"
t4_assert_contains "$F_ERR" "NAO_TERMINAL=herdr" "F4 给可粘贴的修正行（NAO_TERMINAL=herdr …）"
t4_assert_eq "0" "$(printf '%s\n' "$F_OUT" | grep -c . || true)" "F5 命令未执行（stdout 空 ⇒ 不是「先跑再报」）"
t4_assert_not_contains "$F_OUT" "check: OK" "F5b 真没跑 check（不以 rc 单独判「未执行」）"

# ② 仅 HC_*（无 HERDR_ENV）：app 终端的真实形态 ⇒ 放行
run_guard "$FLEET_F" NAO_TERMINAL=app HC_SCOPE=c34 HC_TERMINAL_ID=t0 HC_TERMINAL_SOCKET=/tmp/nao-c34-notapp.sock
t4_assert_eq "0" "$F_RC" "F6 仅 HC_*（无 HERDR_ENV）⇒ 放行（rc=0）"
t4_assert_not_contains "$F_ERR" "后端身份冲突" "F6b 不误报冲突"
t4_assert_contains "$F_OUT" "check: OK" "F6c 命令真的执行了（正锚 ⇒ 放行不是空转）"
# ③ 显式 herdr ∧ HERDR_ENV=1（= herdr pane 的日常形态）⇒ 放行
run_guard "$FLEET_F" NAO_TERMINAL=herdr HERDR_ENV=1
t4_assert_eq "0" "$F_RC" "F7 显式 herdr ∧ HERDR_ENV=1 ⇒ 放行（rc=0）"
t4_assert_not_contains "$F_ERR" "后端身份冲突" "F7b 不误报冲突"
t4_assert_contains "$F_OUT" "check: OK" "F7c 命令照跑（正锚）"

# 变异自证（每条判据至少一条「改空 / 改错 ⇒ 必红」）
F_MUT="$T4_CACHE_DIR/c34/mut"
[ -d "$F_MUT/.agents" ] || { mkdir -p "$F_MUT"; cp -r "$FX/.agents" "$F_MUT/.agents"; }
F_MUT_TERM="$F_MUT/.agents/scripts/fleet/lib/term.sh"
cp "$F_MUT_TERM" "$BAK/term.mut.bak"
# 变异 A（改空：守卫条件置假）⇒ F1 的 rc=2 必消失
grep -c 'if \[\[ "${HERDR_ENV:-}" == "1" \]\]; then' "$F_MUT_TERM" | grep -qx 1 \
  || t4_bad "F8 变异锚点缺失（term_backend 的守卫条件行；改文案/改形状须同步本断言）"
python3 - "$F_MUT_TERM" <<'PYC34'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
anchor='if [[ "${HERDR_ENV:-}" == "1" ]]; then'
assert anchor in s, 'mutation anchor missing'
open(p,'w',encoding='utf-8').write(s.replace(anchor,'if false; then',1))
PYC34
t4_assert_eq "1" "$(grep -c 'if false; then' "$F_MUT_TERM" || true)" "F8a 变异自证：副本守卫条件已置假（判据非空转）"
run_guard "$F_MUT/.agents/scripts/nao-fleet.sh" "NAO_SKILLS=$F_MUT" NAO_TERMINAL=app HERDR_ENV=1
t4_assert_eq "0" "$F_RC" "F8b 变异 A（条件置假）⇒ rc=0：F1 的 rc=2 确实由守卫产生"
t4_assert_not_contains "$F_ERR" "后端身份冲突" "F8c 变异 A：冲突文案同时消失（文案不是常驻噪音）"
# 变异 B（改错：`exit 2` → `:` = warn-only）⇒ 命令照跑、rc=0 ⇒ F1 必红
cp "$BAK/term.mut.bak" "$F_MUT_TERM"
python3 - "$F_MUT_TERM" <<'PYC34B'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
old=">&2\n        exit 2\n      fi"
assert s.count(old)==1, 'mutation anchor count != 1'
open(p,'w',encoding='utf-8').write(s.replace(old,">&2\n        :\n      fi",1))
PYC34B
run_guard "$F_MUT/.agents/scripts/nao-fleet.sh" "NAO_SKILLS=$F_MUT" NAO_TERMINAL=app HERDR_ENV=1
t4_assert_eq "0" "$F_RC" "F9 变异 B（warn-only：把 exit 2 改成冒号）⇒ rc=0 ⇒ F1 的「exit 2」判据必红"
t4_assert_contains "$F_ERR" "后端身份冲突" "F9b 变异 B：文案仍在（假处理 = warn-only 已被 F1 拦下）"
# 变异 C（改错：抹掉可粘贴行）⇒ F4 必红
cp "$BAK/term.mut.bak" "$F_MUT_TERM"
sed -i 's/`NAO_TERMINAL=herdr bash .agents\/scripts\/nao-fleet.sh <子命令>`/\<子命令\>/' "$F_MUT_TERM"
run_guard "$F_MUT/.agents/scripts/nao-fleet.sh" "NAO_SKILLS=$F_MUT" NAO_TERMINAL=app HERDR_ENV=1
t4_assert_not_contains "$F_ERR" "NAO_TERMINAL=herdr" "F10 变异 C（抹掉修正行）⇒ F4 的「可粘贴行」判据必红"
cp "$BAK/term.mut.bak" "$F_MUT_TERM"
run_guard "$F_MUT/.agents/scripts/nao-fleet.sh" "NAO_SKILLS=$F_MUT" NAO_TERMINAL=app HERDR_ENV=1
t4_assert_contains "$F_ERR" "NAO_TERMINAL=herdr" "F10b 复原后复绿（修正行回来）"
t4_assert_eq "2" "$F_RC" "F10c 复原后复绿：rc 回到 2（先红后绿）"
# 单点静态面：冲突守卫只在 `term_backend` 里一处（业务层零命中）
t4_assert_eq "1" "$(grep -rc '后端身份冲突' "$T4_ROOT/.agents/scripts" | awk -F: '{s+=$2} END{print s+0}')" \
  "F11 守卫文案全脚本唯一（单点；两个出口各写一份 ⇒ 2 命中必红）"
t4_assert_eq "0" "$(grep -l '后端身份冲突' "$T4_ROOT/.agents/scripts/fleet/lib"/*.sh | grep -vc 'term\.sh$' || true)" \
  "F12 守卫不在 term.sh 之外（业务模块/实现层零命中）"

# ============================================================ D 静态面（单点 + warn-only + 默认值单源）
t4_assert_ge "2" "$(t4_fleet_count 'check_backend_premise' "$T4_ROOT/.agents/scripts")" \
  "D1 单点实现 + 单点调用（定义 1 + 调用 1）"
t4_assert_eq "1" "$(t4_fleet_count 'check_backend_premise [|][|] true' "$T4_ROOT/.agents/scripts")" \
  "D2 调用点 warn-only（\`|| true\` ⇒ 不改 check rc）"
t4_assert_eq "1" "$(t4_fleet_count '^NAO_TERMINAL=' "$T4_ROOT/.agents/scripts")" \
  "D3 默认后端仍只有唯一赋值点（warn 比对从该点解析，不重述字面量）"
t4_assert_eq "0" "$(grep -c '唯一路径.*tmux' "$T4_ROOT/.agents/common/intercom-protocol.md" || true)" \
  "D4 仓库协议文件已无「唯一路径 … tmux」旧口径（AC1 负向）"
t4_assert_ge "3" "$(grep -rhn 'herdr' "$T4_ROOT/.agents" --include=*.md | wc -l | tr -d ' ')" \
  "D5 .agents/**/*.md 提到 herdr ≥3 行（AC1 正向）"

t4_exit
