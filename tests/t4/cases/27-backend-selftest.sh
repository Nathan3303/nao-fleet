#!/usr/bin/env bash
# 用例 27 —— 后端抽象层自检（PRD #96 一期**步 1** · AC1.4/AC1.5/AC1.7 · BR4/BR6/BR9 · 附一）
#
# 被测对象：`tests/t4/lib-backend.sh`（**测试侧**后端抽象；生产 `nao-fleet.sh` 本批**零改动**）
# 后端开关：`NAO_TEST_TERMINAL=tmux|herdr|auto`（#96 三期 P2：未设 = **herdr**，与生产默认一致；auto = herdr）
#
# 断言映射（PRD #96 §七 AC / §五 BR）：
#   AC1.7 就绪与幂等：`be_start_server` 已就绪 ⇒ effect=0；就绪 = **50×100ms 轮询 + 5s 上限**
#          （禁固定 sleep）；超时 fail loud（`BE-READY-FAIL:`）
#   AC1.4 隔离：两个实验场（各自 lab 根）pane `terminal_id` 交集为空；会话名唯一含 `$$`；
#          A 增建 pane 不动 B；herdr 侧「起 server 前已清 env」由 BR6 四条判据覆盖
#   AC1.5 依赖门槛：**协议/版本不兼容 ⇒ SKIP 并给原因**；而 lab 根不在 cache 下 / 缺 `--session`
#          ⇒ **FAIL**（fail loud，不 SKIP）—— 后两条由护栏断言 + 变异自证守
#   BR6 清环境（含反向护栏）：pane 内 `env | grep -c '^TMUX'` == 0 · `HERDR_SESSION` == 期望名 ·
#          `HERDR_SOCKET_PATH` 前缀 == 实验根下该会话目录 · 只隔离 `XDG_CONFIG_HOME` 而
#          **`XDG_STATE_HOME` 透传未改**（mise 等工具会写它）· 任何 herdr 调用缺 `--session` ⇒ FAIL
#   BR9 default 不可达：私有根下 `default` == stopped 且目录在私有根内（碰不到用户会话）；
#          tmux 侧对偶 = 生产 server 快照 diff 空
#   BR4 拆场：`stop` 容忍非 0 + `delete` 幂等（连跑 2 次 effect=0）+ 零残留（`sessions/` 空 / 无 server / 无进程）
#
# 夹具纪律：两实验场都在 `$T4_CACHE_DIR` 下（herdr 私有 `XDG_CONFIG_HOME` / tmux 隔离 socket）；
#   全程 `env -u TMUX -u TMUX_PANE -u TMUX_TMPDIR` + `HERDR_*` 枚举清除（由 lib-backend 单点完成）；
#   等待一律轮询（`be_wait_until`），无固定 sleep。变异自证只动 `$T4_CACHE_DIR` 的 lib **副本**。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
BE_SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"   # 静态自检要扫本文件

# 变异自证用：允许指向 **副本**（护栏改松后子进程跑本用例必须翻红并点名）
BE_LIB="${T4_BACKEND_LIB:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib-backend.sh}"
[ -f "$BE_LIB" ] || { t4_bad "后端抽象层不存在: $BE_LIB"; t4_exit; }
# shellcheck disable=SC1090
source "$BE_LIB"

# ---------------------------------------------------------------- JSON 取值（herdr 响应解析）
json_probe() { # <expr>（env JS=JSON）⇒ 打印取值；解析失败非 0
  node -e '
let j;try{j=JSON.parse(process.env.JS||"")}catch(e){process.exit(2)}
let v;try{v=eval("j."+(process.env.EXPR||""))}catch(e){process.exit(3)}
process.stdout.write(v===undefined?"":String(v))'
}

# ---------------------------------------------------------------- 护栏组（可单独跑：变异自证子集）
GUARD_ONLY="${T4_BACKEND_GUARD_ONLY:-0}"
if [ "$GUARD_ONLY" = "1" ]; then
  # 只跑护栏三条：变异要翻红的正是这一组（子进程路径本身要能被证「未变异时复绿」）
  GUARD_LAB="$T4_CACHE_DIR/guardon-$$"
  BE_CFGROOT="$GUARD_LAB/config"
  BE_CACHE_ROOT="$T4_CACHE_DIR"
  out="$(be_guard_session "" 2>&1)"; rc=$?
  t4_assert_ne "0" "$rc" "护栏①：空 session 被拒（缺 --session ⇒ FAIL；实测无 --session 会静默读到用户 default）"
  t4_assert_contains "$out" "缺 --session" "护栏①：拒绝理由点名「缺 --session」"
  out="$(be_guard_session "default" 2>&1)"; rc=$?
  t4_assert_ne "0" "$rc" "护栏②：会话名 default 被拒（用户会话，绝不作为实验场）"
  t4_assert_contains "$out" "不得为 default" "护栏②：拒绝理由点名「不得为 default」"
  # 护栏③：会话根指向**用户 herdr 根** ⇒ 拒（sweep 与守卫共用的结构性边界；BR9 碰不到）
  root_saved="$BE_CFGROOT"; BE_CFGROOT="$HOME/.config/herdr"
  out="$(be_guard_session "nao-t4-27-guard" 2>&1)"; rc=$?
  BE_CFGROOT="$root_saved"
  t4_assert_ne "0" "$rc" "护栏③：会话根指向用户 herdr 根被拒（绝不碰用户 default）"
  t4_assert_contains "$out" "用户 herdr 根" "护栏③：拒绝理由点名「用户 herdr 根」"
  # 护栏④：实验根不在 \$T4_CACHE_DIR 下 ⇒ be_init FAIL（AC1.5 第二类：fail loud，不 SKIP）
  out="$(NAO_TEST_TERMINAL=herdr NAO_T4_BE_CFGROOT="${T4_CACHE_DIR%/*}/nao-outside-$$" \
          be_init "$GUARD_LAB/lab4" "nao-t4-27-guard4" 2>&1)"; rc=$?
  t4_assert_ne "0" "$rc" "护栏④：实验根不在 \$T4_CACHE_DIR 下 ⇒ be_init FAIL（AC1.5 第二类）"
  t4_assert_contains "$out" "实验根不在" "护栏④：拒绝理由点名「实验根不在」（含 cache 根对照）"
  # 护栏⑤（P3-2）：实验根过深 ⇒ 前置拒绝并把 sun_path 上限 + 改法说清（不许退化成「rc=9 兜底未点火」误导）
  long_cache="$T4_CACHE_PARENT/nao-t4-$(printf 'y%.0s' $(seq 1 60))"
  cache_saved="$BE_CACHE_ROOT"
  BE_CACHE_ROOT="$long_cache"
  out="$(NAO_TEST_TERMINAL=herdr be_init "$long_cache/lab" "nao-t4-27-long-$$" 2>&1)"; rc=$?
  BE_CACHE_ROOT="$cache_saved"
  t4_assert_ne "0" "$rc" "护栏⑤：实验根过深（sun_path 108 上限）⇒ be_init 直接拒绝（不等到 bind 才炸）"
  t4_assert_contains "$out" "sun_path" "护栏⑤：报错点名 sun_path 上限（不再是裸 Error 栈）"
  t4_assert_contains "$out" "108" "护栏⑤：报错给出上限数值（108 含结尾 NUL）"
  t4_assert_contains "$out" "T4_CACHE_DIR" "护栏⑤：报错给出可执行改法（换短 T4_CACHE_DIR / 缩短会话名）"
  t4_assert_contains "$out" "当前长度" "护栏⑤：报错给出当前长度（可判定超多少）"
  t4_assert_not_contains "$out" "rc=9" "护栏⑤：不再是「rc=9 兜底未点火」那种误导定位"
  rm -rf "$long_cache"                     # 长路径夹具不留在 /tmp（be_init 会先建 lab 根再判护栏）
  t4_exit
fi

# ---------------------------------------------------------------- 依赖门槛（AC1.5 第一类 ⇒ SKIP）
BE_NAME="herdr"   # T555：唯一后端（be_backend 已删）
command -v herdr >/dev/null 2>&1 || t4_skip "环境缺少 herdr（AC1.5 第一类：能力/版本缺失 ⇒ SKIP 并给原因）" 

LAB="$T4_CACHE_DIR/be27-$$"
mkdir -p "$LAB"

# 依赖门槛细节（herdr）：版本 + 协议——不兼容 ⇒ SKIP 并给原因（不静默降级）
  # 最小上下文（仅探元数据，不起 server）：be_guard_session 要求实验根已在 cache 下
  BE_CFGROOT="$LAB/config"; BE_CACHE_ROOT="$T4_CACHE_DIR"
  # 版本探针也走**唯一入口**（#96 步 2b · P3-3：白名单是整行等值，不容忍「捕获写法」）：
  #   实测 herdr 0.9.1 接受 `--session <s> --version`（输出与裸 `--version` 一致，rc=0）。
  H_VER="$(be_herdr "nao-t4-27-probe-$$" --version 2>/dev/null | sed -nE 's/^herdr[[:space:]]+([0-9.]+)$/\1/p' | head -1)"
  H_PROTO="$(be_herdr_protocol "nao-t4-27-probe-$$" 2>/dev/null || true)"
  if [ -z "$H_VER" ]; then t4_skip "herdr --version 无法解析 ⇒ 协议/版本不兼容（AC1.5 第一类）"; fi
  if [ "$H_PROTO" != "22" ]; then
    t4_skip "herdr api schema protocol=${H_PROTO:-?}（依赖边界要求 22；AC1.5 第一类 ⇒ SKIP 并给原因）"
  fi
  t4_assert_eq "0" "$(printf '%s\n%s\n' "$H_VER" "0.9.1" | sort -V | head -1 | grep -qx '0.9.1' && echo 0 || echo 1)" \
    "依赖门槛①：herdr 版本 ${H_VER} ≥ 0.9.1（依赖边界）"
  t4_assert_eq "22" "$H_PROTO" "依赖门槛②：herdr api schema protocol == 22"

# ---------------------------------------------------------------- 变异自证：护栏改松 ⇒ 必红并点名
MUT_LIB="$LAB/mut-lib-backend.sh"
{ cat "$BE_LIB"; printf '\n# 变异（用例内自证用）：把「缺 --session ⇒ FAIL」护栏改松为恒放行\nbe_guard_session() { return 0; }\n'; } \
  > "$MUT_LIB"
real_out="$(T4_BACKEND_LIB="$BE_LIB"   T4_BACKEND_GUARD_ONLY=1 bash "$0" 2>&1)"; real_rc=$?
mut_out="$( T4_BACKEND_LIB="$MUT_LIB" T4_BACKEND_GUARD_ONLY=1 bash "$0" 2>&1)"; mut_rc=$?
t4_assert_eq "0" "$real_rc" "变异自证：未变异 lib 跑护栏组复绿（证明红来自变异，不是子进程路径坏）"
t4_assert_ne "0" "$mut_rc" "变异自证：护栏改松 ⇒ 自检例必红（缺 --session 不再被拒）"
t4_assert_contains "$mut_out" "护栏①" "变异自证：红得点名「护栏①」（不是笼统失败）"

# ---------------------------------------------------------------- 静态自检：调用点位单一 + 禁固定 sleep
FXG="$LAB/lint"
mkdir -p "$FXG"; cp "$BE_LIB" "$FXG/lib-backend.sh"
viol="$(t4_scan_host_pane_refs "$FXG")"
t4_assert_eq "" "$viol" "静态①：lib-backend 无命令行位裸 tmux 调用（复用 #84 行级 lint；tmux 恒经 _be_tmux 带 -S）"
# herdr 裸调用点位：行级静态只认**命令位**（行首 / `;` / `$(` / `{` 之后，可带 exec/setsid 前缀）；
#   字符串字面量里的 `herdr xxx` 不纳管（本文件报错文案含该类文本）—— 与 #84 行级 lint 同口径。
#   前缀集注：本文件的内联判据**比公共 lint 窄**（`lib.sh::t4_scan_herdr_bare_calls` 另有 `| & (`；
#   那条负责全 `cases` 目录，见 `cases/06`）—— 本处只自扫单文件，宽窄不同不影响二者合取从严。
# BR6④ 口径（P3-3）：调用必须带 `--session`（经唯一入口 `_be_herdr_exec` 注入）；
#   **白名单只此一条且整行等值**：整行恰为 `[exec|setsid] herdr --version`
#   （纯本地元数据：无会话参数、不读写任何会话/用户文件）。行内出现 `herdr --version` **不豁免**
#   （`herdr workspace list # herdr --version` / `herdr --version ; herdr workspace list` 均违规）。
#   注：本文件的内联判据**不剥行尾注释**（本文件无「尾注白名单」写法；剥注释在公共 lint 里）；
#   本文件现已**零豁免使用**：版本探针也改走唯一入口（旧写法 `$(herdr --version | …)` 属捕获壳，
#   在整行等值口径下就是裸调用）—— 白名单的正控留在 fixtures，不靠真实调用占位。
HRE='(^|;|\$\(|\{)[[:space:]]*(exec[[:space:]]+)?(setsid[[:space:]]+)?herdr([[:space:]]|$)'
HWL='^[[:space:]]*(exec[[:space:]]+|setsid[[:space:]]+)?herdr[[:space:]]+--version[[:space:]]*$'
herdr_raw="$(grep -nE "$HRE" "$BE_LIB" | grep -vE '^[0-9]+:[[:space:]]*#')"
t4_assert_ge "2" "$(printf '%s\n' "$herdr_raw" | grep -c .)" "静态②：lib-backend 的 herdr 裸调用点位可被检出（非空转；口径 = 命令位）"
t4_assert_eq "0" "$(printf '%s\n' "$herdr_raw" | grep -v -- '--session' | grep -c .)" \
  "静态②：lib-backend 的裸调用点位 0 处缺 --session（--session 由唯一入口注入）"
be_fstart="$(grep -nE '^_be_herdr_exec[[:space:]]*\(\)' "$BE_LIB" | cut -d: -f1)"
be_fend="$(awk -v s="${be_fstart:-0}" 'NR>s && /^}/ {print NR; exit}' "$BE_LIB")"
be_outside="$(printf '%s\n' "$herdr_raw" | cut -d: -f1 | awk -v s="${be_fstart:-0}" -v e="${be_fend:-0}" '$1<s||$1>e')"
t4_assert_eq "" "$be_outside" "静态②：lib-backend 的裸 herdr 调用全部在 _be_herdr_exec 函数体内（唯一入口，无旁路）"
# 用例侧：白名单**零豁免使用**（P3-3 收紧：捕获壳写法不再算白名单；探针已走唯一入口）
case_raw="$(grep -nE "$HRE" "$BE_SELF" | grep -vE '^[0-9]+:[[:space:]]*#')"
case_wl="$(printf '%s\n' "$case_raw" | grep -E "$HWL")"
case_other="$(printf '%s\n' "$case_raw" | grep -vE "$HWL")"
t4_assert_eq "0" "$(printf '%s\n' "$case_wl" | grep -c .)" \
  "静态②：cases/27 白名单 0 处使用（版本探针走唯一入口；整行等值口径下捕获壳 = 裸调用）"
t4_assert_eq "" "$case_other" "静态②：cases/27 除白名单外无命令位裸 herdr 调用（其余一律经唯一入口）"
# 双向负控：① 伪造 `herdr workspace list` 裸调用 ⇒ 同一判据必红 ② 只放 `herdr --version` ⇒ 判据放行
NEG1="$LAB/lint-herdr-neg-bare.sh"; NEG2="$LAB/lint-herdr-neg-wl.sh"
printf 'herdr workspace list\n' > "$NEG1"
printf 'herdr --version\n' > "$NEG2"
t4_assert_eq "1" "$(grep -E "$HRE" "$NEG1" | grep -vE "$HWL" | grep -c .)" \
  "静态② 负控：伪造裸 herdr 调用 ⇒ 判据命中 1 处（非白名单 ⇒ 必红）"
t4_assert_eq "0" "$(grep -E "$HRE" "$NEG2" | grep -vE "$HWL" | grep -c .)" \
  "静态② 正控：仅 herdr --version ⇒ 判据放行（白名单不是空转）"
# P3-3 安全洞负控：白名单必须是**整行等值** —— 「裸调用 + 附带白名单片段」两形态必红
NEG3="$LAB/lint-herdr-neg-trick.sh"; NEG4="$LAB/lint-herdr-neg-semicolon.sh"
printf 'herdr workspace list # herdr --version\n' > "$NEG3"
# 夹具正文用 @H@ 占位再替换：本行若直接写 `; herdr …`，会被公共 lint 判成字符串字面量假阳
printf '@H@ --version ; @H@ workspace list\n' > "$NEG4"; sed -i 's/@H@/herdr/g' "$NEG4"
t4_assert_eq "1" "$(grep -E "$HRE" "$NEG3" | grep -vE "$HWL" | grep -c .)" \
  "静态② 负控（P3-3①）：裸调用 + 行尾注释伪造白名单 ⇒ 仍命中 1 处（整行等值才放行）"
t4_assert_eq "1" "$(grep -E "$HRE" "$NEG4" | grep -vE "$HWL" | grep -c .)" \
  "静态② 负控（P3-3②）：herdr --version 后接 ; 裸调用 ⇒ 仍命中 1 处（不是「行内出现即豁免」）"
t4_assert_eq "0" "$(grep -cE '(^|[[:space:];|&(])sleep[[:space:]]+[0-9]' "$BE_LIB" || true)" \
  "静态③：无固定 sleep（禁固定等待；就绪/等待只用轮询间隔）"
t4_assert_contains "$(grep -E 'BE_POLL_MAX|BE_POLL_INT' "$BE_LIB")" 'BE_POLL_MAX:-50' \
  "静态③：轮询参数单点 = 50 次（5s 上限 / 100ms 间隔见下一断言）"
t4_assert_contains "$(grep -E 'BE_POLL_MAX|BE_POLL_INT' "$BE_LIB")" 'BE_POLL_INT:-0.1' \
  "静态③：轮询间隔单点 = 100ms"

# ---------------------------------------------------------------- 两实验场：初始化 + 起 server
SESS_A="nao-t4-27-a-$$"; SESS_B="nao-t4-27-b-$$"
be_ctx() { be_init "$LAB/$1" "$2"; }   # 切换上下文（各自 lab 根 ⇒ 各自 socket / 私有 XDG 根）
be_ctx a "$SESS_A" || { t4_bad "be_init A 失败（$BE_NAME）"; t4_exit; }
SOCK_A="${BE_SOCK:-}"; ROOT_A="${BE_CFGROOT:-}"
be_ctx b "$SESS_B" || { t4_bad "be_init B 失败（$BE_NAME）"; t4_exit; }
SOCK_B="${BE_SOCK:-}"; ROOT_B="${BE_CFGROOT:-}"
# ---------------------------------------------------------------- 生产端点锚（**按生效后端**取 · 不可判定 ⇒ fail loud）
# 渗透检查的对照面必须是**生产**端点，而不是本用例的实验端点（否则拿隔离端点自证 = 空转假绿）。
#   tmux：`$TMUX` 首段 = host 直给的生产 server socket；未设 ⇒ 生产默认候选（原语义保留）。
#   herdr：**HERDR_SOCKET_PATH 是权威** —— 它是 host 直给的实际端点（本机实测
#     `$XDG_CONFIG_HOME/herdr/sessions/<会话>/herdr.sock`）；由 `HERDR_SESSION` 反推是**猜目录布局**，
#     只在 socket 缺失时降级派生。两者都不可判定 ⇒ 红（静默跳过正是本仓反复打的假绿类型）。
# 生产端点锚 —— **T603/AC1a 分层**（QA §3.1 / §4.1）：端点不可判定 ⇒ 段内 `[SKIP]` + 原因行（**不早退、不断言红**），
#   其余 46+ 条继续执行；TUI 形态下两条端点断言**真实执行**且标签逐字保留（QA 真 TUI 机判按标签 grep）。
#   形态谓词：**禁读 `NAO_TERMINAL`**（`run.sh:222` 恒导出 ⇒ 拿它判形态必然误判）；共现按 **TUI 优先**（QA §三）。
t27_form() { # → tui|app|none（谓词只读形态键；禁读后端身份键，理由见调用点注释）
  if [ "${HERDR_ENV:-}" = "1" ]; then printf 'tui'
  elif [ -n "${HC_SCOPE:-}${HC_TERMINAL_ID:-}${HC_TERMINAL_SOCKET:-}" ]; then printf 'app'
  else printf 'none'; fi
}
PROD_SOCK=""; PROD_HERDR_SOCK=""; T27_FORM="$(t27_form)"; T27_SKIP_N=0; T27_ANCHOR=0
# 端点定值（权威 = `HERDR_SOCKET_PATH`；缺失才按 `HERDR_SESSION` 派生 —— 不改原语义）
t27_prod_sock() {
  local s="${HERDR_SOCKET_PATH:-}"        # 局部变量：定值不是判定（判定只在谓词块内，静态判据按 $PROD_HERDR_SOCK 的判定形态扫）
  if [ -z "$s" ] && [ -n "${HERDR_SESSION:-}" ]; then
    s="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/sessions/$HERDR_SESSION/herdr.sock"
  fi
  if [ -z "$s" ]; then                    # app 回退（T631/#364）：app 形态的端点是 HC_TERMINAL_SOCKET
    s="${HC_TERMINAL_SOCKET:-}"           #   它同样只**证明端点身份**，不证明快照灵敏度 ⇒ 灵敏度由「零渗透⑤」承重
  fi
  PROD_HERDR_SOCK="$s"
}
t27_prod_sock
# ---------------------------------------------------------------- T603/AC8 · 前提谓词（**单点**；QA §5.1 契约的本地实现）
# 结构要求（AC8 的可证前提）：① 定义恰 1 处 ② 块外**零**处硬编码形态/端点判定 ③ 调用恰 2 处（锚段 + 快照段）。
#   M1（无条件执行）/ M2（无条件跳过）只替换本标记块里的谓词体 —— 成败由它解释，别处不许再判。
# >>> T603-PREMISE-27 BEGIN
# 语义（T631/#364 起）：判的是**端点可判定性**，与形态无关 —— tui / app / none 同构：
#   路径非空（HERDR_SOCKET_PATH → HERDR_SESSION 派生 → HC_TERMINAL_SOCKET 回退，解析单点在 t27_prod_sock）
#   ∧ 端点存在 ∧ 端点可读。判不出 ⇒ 段内 `[SKIP]` + 逐字原因（**不早退、不断言红**）。
t27_premise() { # <key> → 0 前提在 / 1 缺（缺 ⇒ 置 T27_PREMISE_REASON 逐字原因行）
  T27_PREMISE_REASON=""
  case "${1-}" in
    prod_endpoint)
      if [ -z "$PROD_HERDR_SOCK" ]; then
        T27_PREMISE_REASON="端点不可判定（缺 HERDR_SOCKET_PATH / HERDR_SESSION / HC_TERMINAL_SOCKET，或端点不存在/不可读；form=$T27_FORM）⇒ 渗透对照面不可判定"
        return 1
      fi
      if ! timeout 5 test -e "$PROD_HERDR_SOCK" || ! timeout 5 test -r "$PROD_HERDR_SOCK"; then
        T27_PREMISE_REASON="端点不可判定（缺 HERDR_SOCKET_PATH / HERDR_SESSION / HC_TERMINAL_SOCKET，或端点不存在/不可读：$PROD_HERDR_SOCK；form=$T27_FORM）⇒ 渗透对照面不可判定"
        return 1
      fi
      return 0 ;;
    *)
      t4_bad "AC8：未知前提键「${1-}」（白名单外的键 = 判据漂移：先补谓词，再补调用点）"
      return 1 ;;
  esac
}
# <<< T603-PREMISE-27 END
# 段内 SKIP 的唯一打印点（两条 SKIP 行同批出；A1a-N 的**整例跳过变异**只替换下一行的调用）
t27_skip_anchor() { printf '  [SKIP] 生产端点锚：%s\n' "$1"
                    printf '  [SKIP] 生产端点快照：同 M27-A1（无生产端点 ⇒ 快照 diff 无意义，不当绿灯）\n'; }
# 调用点 ①：锚段
if t27_premise prod_endpoint; then
  T27_ANCHOR=1
  # 前提已判「在」⇒ 这 3 条是**一致性断言**（谓词说在而端点不可用 = 判据自相矛盾；M1 变异在此炸出）
  t4_assert_ne "" "$PROD_HERDR_SOCK" "锚点：生产端点路径非空（谓词已判「在」⇒ 空即判据自相矛盾）"
  t4_assert_eq "1" "$([ -e "$PROD_HERDR_SOCK" ] && echo 1 || echo 0)" "锚点：生产端点存在（谓词已判「在」）"
  case "$PROD_HERDR_SOCK" in
    "$ROOT_A"/*|"$ROOT_B"/*|"$T4_CACHE_DIR"/*)
      t4_bad "锚点：生产端点落在实验根内（$PROD_HERDR_SOCK）—— 渗透检查会拿隔离端点自证" ;;
    *) t4_ok "锚点：生产端点不在任何实验根内（取证：$PROD_HERDR_SOCK）" ;;
  esac
  t4_assert_ne "$(dirname "$PROD_HERDR_SOCK")" "$ROOT_A/herdr/sessions/$SESS_A" "锚点：生产端点目录 ≠ 实验会话 A 目录（未拿隔离端点自证）"
else
  t27_skip_anchor "$T27_PREMISE_REASON"
  T27_SKIP_N=$((T27_SKIP_N + 2))
fi
# 生产端点快照（只读；不连 server）：
#   herdr = socket 文件的 inode/size + 会话目录条目名（停/删/重建会话都会变；**连接**既有 server
#           不改 inode ⇒ 不误报。不纳入会话日志 mtime：本 run 自身 pane 就在写它）
prod_anchor_snapshot() {
{ timeout 5 stat -c '%i %s' "$PROD_HERDR_SOCK" 2>/dev/null
           timeout 5 ls -A "$(dirname "$PROD_HERDR_SOCK")" 2>/dev/null | sort; } || true
}
if [ "$T27_ANCHOR" = "1" ]; then before_prod="$(prod_anchor_snapshot)"; fi

t4_assert_ne "$SESS_A" "$SESS_B" "隔离：两会话名唯一且不同（含 \$\$ 唯一化）"
t4_assert_match "$SESS_A" '^nao-t4-27-a-[0-9]+$' "隔离：会话名带 \$\$（跨次/并发不撞名）"
  t4_assert_ne "$ROOT_A" "$ROOT_B" "隔离：两实验场各自私有 XDG_CONFIG_HOME 根（互不可见）" 

be_ctx a "$SESS_A" || { t4_bad "be_init A 复入失败"; t4_exit; }
be_start_server >/dev/null || { t4_bad "A server 起不来（$BE_NAME）"; t4_exit; }
t4_assert_eq "1" "$BE_START_EFFECT" "就绪：A server 首次起（effect=1）且 5s 轮询内就绪（无固定 sleep）"
be_start_server >/dev/null || { t4_bad "A server 二次起失败"; t4_exit; }
t4_assert_eq "0" "$BE_START_EFFECT" "幂等：A 已就绪时再起 ⇒ effect=0（AC1.7 连跑 2 次 effect=0）"
PANE_A="$(be_new_pane)" || { t4_bad "A 建 pane 失败"; t4_exit; }

be_ctx b "$SESS_B" || { t4_bad "be_init B 复入失败"; t4_exit; }
be_start_server >/dev/null || { t4_bad "B server 起不来（$BE_NAME）"; t4_exit; }
t4_assert_eq "1" "$BE_START_EFFECT" "就绪：B server 首次起（effect=1；两场各自独立）"
PANE_B="$(be_new_pane)" || { t4_bad "B 建 pane 失败"; t4_exit; }

PA="$(be_ctx a "$SESS_A" && be_panes)"; PB="$(be_ctx b "$SESS_B" && be_panes)"
t4_assert_ge "1" "$(printf '%s\n' "$PA" | grep -c .)" "隔离：A 实验场 pane 视图可观测（≥1；会话/workspace 自带）"
t4_assert_ge "1" "$(printf '%s\n' "$PB" | grep -c .)" "隔离：B 实验场 pane 视图可观测（≥1）"
inter="$(comm -12 <(printf '%s\n' "$PA" | cut -f2 | sort -u) <(printf '%s\n' "$PB" | cut -f2 | sort -u) | grep -c . || true)"
t4_assert_eq "0" "$inter" "隔离：两会话 terminal_id 交集为空（AC1.4 互不可见）"
n_a0="$(printf '%s\n' "$PA" | grep -c .)"
be_ctx a "$SESS_A" >/dev/null || true
PANE_A2="$(be_new_pane)" || { t4_bad "A 增建 pane 失败"; t4_exit; }
t4_assert_eq "$((n_a0 + 1))" "$(be_panes | grep -c .)" "隔离：A 增建 pane ⇒ A pane 数 +1（pane 视图与实际一致）"
PB2="$(be_ctx b "$SESS_B" && be_panes)"
t4_assert_eq "$(printf '%s\n' "$PB" | sort)" "$(printf '%s\n' "$PB2" | sort)" "隔离：A 增建 pane 后 B 的 pane 集合逐字不变"

# ---------------------------------------------------------------- 反向护栏：清环境（BR6 四条）
be_ctx a "$SESS_A" >/dev/null || true
ENVF="$LAB/pane-env-a.txt"
be_run "$PANE_A" "env > $ENVF" || { t4_bad "A pane 内 env 落盘失败"; t4_exit; }
be_wait_until 50 0.1 test -s "$ENVF" || { t4_bad "A pane 内 env 未在 5s 内落盘"; t4_exit; }
  t4_assert_eq "0" "$(grep -c '^TMUX' "$ENVF" || true)" \
    "零渗透①：pane 内 env | grep -c '^TMUX' == 0（TMUX/TMUX_PANE/TMUX_TMPDIR 全清）"
  t4_assert_eq "$SESS_A" "$(sed -nE 's/^HERDR_SESSION=(.*)$/\1/p' "$ENVF")" \
    "零渗透②：pane 内 HERDR_SESSION == 期望会话名（未读到别的会话）"
  t4_assert_eq "$ROOT_A/herdr/sessions/$SESS_A/herdr.sock" \
    "$(sed -nE 's/^HERDR_SOCKET_PATH=(.*)$/\1/p' "$ENVF")" \
    "零渗透③：pane 内 HERDR_SOCKET_PATH == 实验根下该会话目录（验收口径：前缀在根内）"
  t4_assert_eq "$ROOT_A" "$(sed -nE 's/^XDG_CONFIG_HOME=(.*)$/\1/p' "$ENVF")" \
    "零渗透④：pane 内 XDG_CONFIG_HOME == 私有实验根（唯一被隔离的 XDG 变量）"
  st="$({ sed -nE 's/^XDG_STATE_HOME=(.*)$/\1/p' "$ENVF"; } || true)"
  if [ -n "${XDG_STATE_HOME:-}" ]; then
    t4_assert_eq "$XDG_STATE_HOME" "$st" "零渗透④反向：XDG_STATE_HOME 透传未改（== 调用方值；不得指向实验根，mise 等会写它）"
  else
    t4_assert_ne "$ROOT_A" "${st%/}" "零渗透④反向：XDG_STATE_HOME 未被指向实验根（mise 等工具会写它）"
  fi
  # >>> T631-HC5 BEGIN（M5 变异锚点：由 t27_mut_drop_hc5 按这对标记整块删除；BEGIN/END 必须各恰 1）
  # 零渗透⑤（T631/AC1 承重件）：pane env 里**任何** `^HC_` 键都必须为 0。
  #   app 形态下 HC_* 是**生产端点身份键**（HC_TERMINAL_SOCKET 等）：漏清 = 把生产端点交给夹具，
  #   而 inode 快照对它**不敏感**（实测 default.sock inode 自 12-03 未变）⇒ 灵敏度只能由本断言承重。
  #   匹配面 = pane env 落盘文件的 `^HC_` 行（不是本进程 env，也不是注释）。
  t4_assert_eq "0" "$(grep -cE '^HC_' "$ENVF" || true)" \
    "零渗透⑤：pane 内 env | grep -c '^HC_' == 0（app 形态生产端点身份键整族清掉；形态无关 · ⑤ 承重快照灵敏度）"
  # <<< T631-HC5 END
  sockpath="$(sed -nE 's/^HERDR_SOCKET_PATH=(.*)$/\1/p' "$ENVF")"
  case "$sockpath" in
    "$ROOT_A/herdr/sessions/$SESS_A/"*) t4_ok "零渗透③：HERDR_SOCKET_PATH 前缀在实验根内（实验根下该会话目录）" ;;
    *) t4_bad "零渗透③：HERDR_SOCKET_PATH 前缀不在实验根内（实际=$sockpath 期望前缀=$ROOT_A/herdr/sessions/$SESS_A/）" ;;
  esac

# ---------------------------------------------------------------- default 不可达（BR9）
  JS_A="$(be_herdr "$SESS_A" session list --json 2>/dev/null)"
  def_state="$(JS="$JS_A" EXPR='sessions.find(s=>s.default)?.running' json_probe 2>/dev/null)"
  def_dir="$(JS="$JS_A" EXPR='sessions.find(s=>s.default)?.session_dir' json_probe 2>/dev/null)"
  t4_assert_eq "false" "$def_state" "default 不可达：私有根下 default == stopped（用户 default 本次视角不可见）"
  t4_assert_eq "$ROOT_A/herdr" "$def_dir" "default 不可达：私有根的 default 目录在实验根内（结构上碰不到用户会话）"
  t4_assert_ne "" "$(printf '%s' "$JS_A" | grep -o "$SESS_A" | head -1)" \
    "default 不可达：私有根会话表里只有自己的会话（无用户会话条目）"

# ---------------------------------------------------------------- 孤儿 sweep（P2 缺陷修复）
# 缺陷现场（PM 实测）：server 用 `setsid` 脱离进程组 ⇒ 用例被中断/失败时 EXIT 钩子杀不掉它，
#   而 T524 口径「失败保留 cache」⇒ 每次失败留一个常驻 server（比目录泄漏更重）。
# 三层防护：① 起跑前扫孤儿 ② 失败/中断 EXIT 兜底 ③ 正常拆场。本组按 **effect** 断言，不看 rc。
  t4_assert_eq "no" "$(_be_is_lab_root "$HOME/.config/herdr" && echo yes || echo no)" \
    "孤儿 sweep①：用户 herdr 根结构上不算实验根（判据里根本选不中它）"
  user_before="$(_be_scan_herdr_servers | awk -F'\t' '$3 !~ /nao-t4\./ {print $1}' | sort -u)"
  # 造孤儿：陈旧 cache 形态的实验根（**无活 run 持有**，与实测现场同形）+ 起 server 后「不 teardown」
  # M20261207-t4-sweep-residue（修）：旧实现直接建在**真实** `$T4_CACHE_PARENT/nao-t4.sweep-$$` ⇒ 一旦中断
  #   就留一个真实父目录下的残留（实测：`/tmp/nao-t4.sweep-1597637`，且它不在任何 cache 内 ⇒ 缓存回收也不扫它）。
  #   现改为落**私有父目录**（本次 cache 内）再在其内建兄弟 —— 保住被测形态的「父目录下一层 + 名 nao-t4.*」语义，
  #   中断后的残留只在本次 cache 内（T524 证据面），不污染真实 `$T4_CACHE_PARENT`。
  # 形态（T633 第三轮返工）：被测语义 = 「死 run 残留」必须**被 sweep 选中**（实验根）且**不在活 cache 列表**。
  #   不再要求「与真实 live cache 同父」：真实父目录不许写（中断留残）与该要求互斥；在 sweep 判据里
  #   「兄弟/死 run」的实际承重 = `_be_is_lab_root` 的 `nao-t4.*` 形态 + `_be_live_cache_dirs` 不命中。
  # 私有根优先落 XDG_RUNTIME_DIR（既非真实父目录、也不在 cache 内）；缺失时回落 TMPDIR，但回落即
  #   「不落真实 $T4_CACHE_PARENT」不可满足 ⇒ 走双态通道（严格 FAIL 1 / T4_ALLOW_MISSING=1 BLOCKED 78），
  #   不是裸 exit、也不记成断言 FAIL。
  # 路径长度预算：herdr unix socket 上限 108；t4s.XXXXXX 短名 + 短会话名，实测 ≈91 字符。
  SWEEP_ROOT="$(mktemp -d "${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/t4s.XXXXXX" 2>/dev/null)" \
    || t4_blocked "孤儿 sweep 私有根创建失败（XDG_RUNTIME_DIR / TMPDIR 不可写）" >&2
  if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
    # 回落 TMPDIR = 真实 $T4_CACHE_PARENT ⇒「不落真实父目录」不可满足 ⇒ 双态通道（不是断言红）。
    rm -rf "$SWEEP_ROOT"
    t4_blocked "孤儿 sweep 私有根回落到真实 \$T4_CACHE_PARENT（缺 XDG_RUNTIME_DIR）⇒ 隔离前提不可满足" >&2
  fi
  SWEEP_CACHE="$SWEEP_ROOT/nao-t4.sweep"
  SWEEP_LAB="$SWEEP_CACHE/lab"
  # 形态守卫（作用域：具体路径值 / 判据返回值）——两种变异都必须红：
  #   (a) 改回真实 $T4_CACHE_PARENT ⇒ 「父目录 ≠ 真实父目录」红；
  #   (b) 改成 live cache 的子目录 ⇒ 「私有根不在 live cache 内」红。
  t4_assert_eq "$SWEEP_ROOT" "$(dirname "$SWEEP_CACHE")" \
    "孤儿 sweep 夹具：残留 = 私有根下一层（兄弟形态，不是缓存内部的多级嵌套）"
  t4_assert_match "$(basename "$SWEEP_CACHE")" '^nao-t4\.' \
    "孤儿 sweep 夹具：基名仍为 nao-t4.*（sweep 的实验根判据才认）"
  t4_assert_ne "$T4_CACHE_PARENT" "$(dirname "$SWEEP_CACHE")" \
    "孤儿 sweep 夹具：父目录 ≠ 真实 \$T4_CACHE_PARENT（中断不往真实父目录留兄弟）"
  t4_assert_eq "yes" "$(_be_is_lab_root "$SWEEP_LAB/config" && echo yes || echo no)" \
    "孤儿 sweep 夹具：被 _be_is_lab_root 判为实验根（sweep 会选中它 —— 承重判据）"
  # 「死 run」判据（有实义）：be_sweep_orphans 用 _be_live_cache_dirs 跳过活 cache ⇒ SWEEP_CACHE 必须不在列表。
  #   正控：临时进程把 T4_CACHE_DIR 指向它 ⇒ 同一判据必须能命中（证明不是恒空转）；进程退出后必须不命中。
  t27_live_has() { _be_live_cache_dirs | grep -qxF -- "$1"; }
  # 正控持有进程用长寿命 sleeper（只由 kill 结束），不随等待窗口到期消失 ——
  # 旧夹具 `sleep 5` + 50×0.1s 扫 /proc 在并行负载下等待耗尽后进程已退出 ⇒ 假红（T694）。
  env T4_CACHE_DIR="$SWEEP_CACHE" sleep 300 & s_live_pid=$!
  be_wait_until 100 0.1 t27_live_has "$SWEEP_CACHE" || true
  t4_assert_eq "1" "$(t27_live_has "$SWEEP_CACHE" && echo 1 || echo 0)" \
    "孤儿 sweep 夹具：活 cache 判据正控 —— 持有 T4_CACHE_DIR 的进程能把它标成活（判据非空转）"
  # 变异自证（同进程、不改盘）：把活判据打空 ⇒ 正控读数必翻 0（上一条断言必红，判据非恒绿）。
  t4_assert_eq "0" "$(
    _be_live_cache_dirs() { :; }
    t27_live_has "$SWEEP_CACHE" && echo 1 || echo 0
  )" "孤儿 sweep 夹具：活 cache 判据变异自证 —— 判据恒空 ⇒ 正控读数翻 0（断言非空转）"
  kill "$s_live_pid" 2>/dev/null || true; wait "$s_live_pid" 2>/dev/null || true
  t27_not_live() { ! t27_live_has "$SWEEP_CACHE"; }
  be_wait_until 50 0.1 t27_not_live || true
  t4_assert_eq "0" "$(t27_live_has "$SWEEP_CACHE" && echo 1 || echo 0)" \
    "孤儿 sweep 夹具：_be_live_cache_dirs 不含 SWEEP_CACHE（真「死 run」⇒ sweep 该清它而不是跳过）"
  t4_assert_eq "$SWEEP_CACHE" "$(_be_cache_of_root "$SWEEP_LAB/config")" \
    "孤儿 sweep 夹具：sweep 的 cache 归属判据把残留认成它自己（命中死 run 分支，不是 live cache）"
  # containment：私有根既不在 live cache 内、也不在真实父目录内（两条硬约束的机械锚）。
  case "$SWEEP_ROOT" in
    "$T4_CACHE_DIR"/*) t4_bad "孤儿 sweep 夹具：私有根落在 live cache 内（$SWEEP_ROOT）—— 判据被换成「缓存内部目录」" ;;
    *) t4_ok "孤儿 sweep 夹具：私有根不在 live cache 内（$SWEEP_ROOT）" ;;
  esac
  case "$SWEEP_ROOT" in
    "$T4_CACHE_PARENT"/*) t4_bad "孤儿 sweep 夹具：私有根落在真实 \$T4_CACHE_PARENT 内（$SWEEP_ROOT）—— 中断会留残" ;;
    *) t4_ok "孤儿 sweep 夹具：私有根不在真实 \$T4_CACHE_PARENT 内（$SWEEP_ROOT）" ;;
  esac
  BE_CFGROOT="$SWEEP_LAB/config"; BE_SESSION="nao-t4-27-s-$$"; BE_CACHE_ROOT="$SWEEP_CACHE"
  if ! sw_start_out="$(be_start_server 2>&1)"; then
    t4_bad "孤儿构造：server 起不来（$BE_NAME）：$(printf '%s' "$sw_start_out" | tail -3 | tr '\n' ' ')"
  fi
  SWEEP_PID="$(_be_scan_herdr_servers | awk -F'\t' -v r="$SWEEP_LAB/config" '$3==r{print $1; exit}')"
  t4_assert_ne "" "${SWEEP_PID:-}" "孤儿 sweep②：复现现场 —— 「失败/中断未收尾」的 server 仍在跑（pid 已取，无人 stop）"
  t4_assert_eq "1" "$(be_orphan_server_count "$SWEEP_LAB/config")" "孤儿 sweep②：该实验根下 server 数 = 1（与 PM 实测同形）"
  # 并行隔离（T694-QA-01）：sweep 全局限定在本 run 自己的孤儿夹具根，避免两份并行 / M5·R3 子进程
  #   互扫对方刚造好的孤儿（A 先停掉 B 的 ⇒ B 的 effect 变 0 假红）。未设 filter 的 run.sh 起跑清扫仍全局。
  BE_SWEEP_ROOT_FILTER="$SWEEP_LAB/config"
  be_sweep_orphans; sw_rc=$?
  t4_assert_eq "0" "$sw_rc" "孤儿 sweep③：sweep rc=0（失败逐条点名，不静默）"
  # P3-1（QA · 假红修正）：sweep 语义是「清**所有**死残留」⇒ 断「本 run 自己的 root 归零 + effect 非零」，
  #   **不**断绝对值 —— 否则把用例与「环境里恰好只有我这一个残留」耦合（直跑遇到别的死残留就假红）。
  t4_assert_ge "1" "${BE_SWEEP_EFFECT:-0}" "孤儿 sweep③：sweep effect ≥ 1（实际 ${BE_SWEEP_EFFECT:-0}；真停掉了死残留，不断绝对值）"
  t4_assert_eq "0" "$(be_orphan_server_count "$SWEEP_LAB/config")" "孤儿 sweep③：本 run 自己的 root 已归零（server 数 = 0）"
  be_sweep_orphans; sw_rc2=$?
  unset BE_SWEEP_ROOT_FILTER
  t4_assert_eq "0" "$BE_SWEEP_EFFECT" "孤儿 sweep④：幂等 —— 连跑 2 次 effect=0（rc=$sw_rc2）"
  t4_assert_eq "0" "$(ls -A "$SWEEP_LAB/config/herdr/sessions" 2>/dev/null | grep -c . || true)" \
    "孤儿 sweep④：遗留会话场一并清掉（sessions/ 空）"
  rm -rf "$SWEEP_ROOT"
  t4_assert_eq "0" "$(ls -d "$T4_CACHE_PARENT"/nao-t4.sweep-* 2>/dev/null | grep -c . || true)" \
    "孤儿 sweep 夹具收尾：真实缓存父目录下 nao-t4.sweep-* 残留 = 0（M20261207-t4-sweep-residue 修后不变式）"
  t4_assert_ge "1" "$(be_orphan_server_count "$ROOT_A")" \
    "孤儿 sweep⑤ 负控：本 run 自己的场（活 cache）不被 sweep 误杀"
  # 失败路径兜底（EXIT 钩子）：子进程起 server 后 exit 1、**不调 teardown** ⇒ 退出即被停
  # 短 TMPDIR 预算（T633 返工 · QA 口径）：EXIT 兜底夹具也用短名 —— 否则 ``herdr-client.sock``
  #   在 /tmp/t633short 下会到 108 字符（超 sun_path 1 位），与本案修的东西无关地假红。
  EXIT_LAB="$LAB/ex"
  ch_out="$(bash -c 'set -uo pipefail; source "$1"; source "$2"; be_init "$3" "$4" || exit 9; be_start_server || exit 9; exit 1' \
            _ "$T4_ROOT/tests/t4/lib.sh" "$BE_LIB" "$EXIT_LAB" "nao-t4-27-x-$$" 2>&1)"; ch_rc=$?
  t4_assert_eq "1" "$ch_rc" "孤儿 sweep⑥：子进程按预期 rc=1 退出（失败路径；EXIT 兜底不得改退出码）"
  t4_assert_contains "$ch_out" "BE-CLEANUP" "孤儿 sweep⑥：兜底钩子点火（BE-CLEANUP 点名本场会话）"
  t4_assert_eq "0" "$(be_orphan_server_count "$EXIT_LAB/config")" "孤儿 sweep⑥：子进程退出后该 root server 数 = 0（EXIT 兜底生效）"
  user_after="$(_be_scan_herdr_servers | awk -F'\t' '$3 !~ /nao-t4\./ {print $1}' | sort -u)"
  t4_assert_eq "$user_before" "$user_after" \
    "孤儿 sweep⑦ 负控：用户 herdr server 集合 sweep 前后逐字一致（未被误杀；本机基线 ${user_before:-<无>}）"
  # 归位：恢复本 run 的 cache 根与失败兜底（sweep 停过 scratch 场，可能已卸 flag）
  BE_CACHE_ROOT="$T4_CACHE_DIR"
  be_ctx a "$SESS_A" >/dev/null 2>&1 || true
  be_arm_cleanup

# ---------------------------------------------------------------- 零残留前置：pane 内长驻进程（拆场应带走）
printf 'sleep 600\n' > "$LAB/marker-a.sh"
printf 'sleep 600\n' > "$LAB/marker-b.sh"
be_ctx a "$SESS_A" >/dev/null || true
be_run "$PANE_A2" "exec bash $LAB/marker-a.sh"
be_wait_until 50 0.1 pgrep -f "$LAB/marker-a.sh" || t4_bad "A 标记进程未在 5s 内起来（零残留断言前提）"
PID_A="$(be_pane_pid "$PANE_A2" || true)"
be_ctx b "$SESS_B" >/dev/null || true
be_run "$PANE_B" "exec bash $LAB/marker-b.sh"
be_wait_until 50 0.1 pgrep -f "$LAB/marker-b.sh" || t4_bad "B 标记进程未在 5s 内起来（零残留断言前提）"
PID_B="$(be_pane_pid "$PANE_B" || true)"
t4_assert_ne "" "${PID_A:-}" "零残留前置：A pane 进程 pid 取到（$BE_NAME 结构化字段，非标题解析）"
t4_assert_ne "" "${PID_B:-}" "零残留前置：B pane 进程 pid 取到"

# ---------------------------------------------------------------- 拆场：effect 判据（不信 rc）
be_ctx a "$SESS_A" >/dev/null || true
be_teardown; rc_a1=$?
t4_assert_eq "0" "$rc_a1" "拆场①：A stop+delete rc=0（stop 第二次非 0 由实现容忍，判据看 effect）"
t4_assert_eq "1" "$BE_TEARDOWN_EFFECT" "拆场①：A 首次拆场 effect=1（会话真的被清掉）"
be_teardown; rc_a2=$?
t4_assert_eq "0" "$rc_a2" "拆场②：A 二次拆场 rc=0（delete 幂等）"
t4_assert_eq "0" "$BE_TEARDOWN_EFFECT" "拆场②：A 二次拆场 effect=0（连跑 2 次 effect=0）"
be_ctx b "$SESS_B" >/dev/null || true
be_teardown; rc_b1=$?
t4_assert_eq "1" "$BE_TEARDOWN_EFFECT" "拆场③：B 拆场 effect=1（rc=$rc_b1）"

# ---------------------------------------------------------------- 零残留
t4_assert_eq "0" "$(pgrep -f "$LAB/marker-a.sh" | grep -c . || true)" "零残留①：A 标记进程 0 个（后端拆场带走 pane 内进程）"
t4_assert_eq "0" "$(pgrep -f "$LAB/marker-b.sh" | grep -c . || true)" "零残留②：B 标记进程 0 个"
ok_a=0; kill -0 "$PID_A" 2>/dev/null && ok_a=1
ok_b=0; kill -0 "$PID_B" 2>/dev/null && ok_b=1
t4_assert_eq "0" "$ok_a" "零残留③：A pane shell pid 已退出"
t4_assert_eq "0" "$ok_b" "零残留④：B pane shell pid 已退出"
  t4_assert_eq "0" "$(ls -A "$(be_sessions_dir)" 2>/dev/null | grep -c . || true)" \
    "零残留⑤：实验根 sessions/ 为空（BR4：stop+delete 后无残留会话场）" 
# 调用点 ②：快照段（同一谓词再咨询一次；与锚段结论不一致 = 端点中途漂移 ⇒ 判红，不许静默）
if t27_premise prod_endpoint; then T27_END=1; else T27_END=0; fi
t4_assert_eq "$T27_ANCHOR" "$T27_END" \
  "AC8 单点谓词：锚段与快照段结论一致（端点不可中途漂移；不一致即判据自相矛盾）"
if [ "$T27_ANCHOR" = "1" ]; then
  after_prod="$(prod_anchor_snapshot)"
  t4_assert_eq "$before_prod" "$after_prod" "default 不可达：生产端点快照 diff 空（tmux=pane 清单 / herdr=socket inode+目录条目；全程未触及生产端点）"
fi
# ---------------------------------------------------------------- T603/AC1a：矩阵自检 + judge（判据与被测分离）
# 收口断言（QA §3.1「防三形态都 SKIP」）：TUI 列 SKIP 必须 0；app/CI 列必须恰 2（A1+A2）。
t4_assert_eq "$([ "$T27_ANCHOR" = "1" ] && echo 0 || echo 2)" "$T27_SKIP_N" \
  "AC1a 收口：段内 SKIP 数 = $T27_SKIP_N（form=$T27_FORM；端点可判定 ⇒ 0 / 不可判定 ⇒ 2 —— 与形态无关）"
t4_assert_eq "0" "$(grep -c 'NAO_TERMINAL' <<< "$(sed -n '/^t27_form()/,/^}/p' "$BE_SELF")" || true)" \
  "AC1a 谓词：形态判定不读 NAO_TERMINAL（run.sh 恒导出 ⇒ 读它必误判）"
if [ "$T27_FORM" = "tui" ] && [ -n "${HC_SCOPE:-}${HC_TERMINAL_ID:-}${HC_TERMINAL_SOCKET:-}" ]; then
  t4_info "形态：form=tui(+HC_*) —— 共现按 TUI 优先（QA §三：app 起的 TUI pane 整段继承两族键）"
fi

# R1（T631 返工）：两条端点锚一致性断言在日志里的条数（0..2）—— want=0 与「ANCHOR=1 独立锚」共用。
#   为什么要单独数：`T27_SKIP_N` 只在锚段 else 分支 +2，而收口式的期望也由 `T27_ANCHOR` 推导
#   ⇒ 该式两边同源、恒真；「两条断言真跑了」必须另有一条与收口式解耦的机械证据。
t27_anchor_pass_n() { # <日志>
  { grep -cF -- '  [PASS] 锚点：生产端点路径非空' "$1" || true
    grep -cF -- '  [PASS] 锚点：生产端点存在（谓词已判「在」）' "$1" || true; } \
    | awk '{s+=$1} END{printf "%d", s+0}'
}
# judge（**只读日志**；同一函数喂两个 subject：真件 / 变异副本）—— 合格 = 段内 2 SKIP ∧ 0 FAIL ∧ 0 整例 SKIP ∧ 4 哨兵 ∧ PASS≥63
t27_judge() { # <日志> <rc> <期望段内 SKIP 数> → 打印 ok | bad:<原因…>
  local log="$1" rc="$2" want="$3"; local -a bad=()
  [ -f "$log" ] || { printf 'bad:日志缺失（%s）' "$log"; return 0; }
  [ "$rc" = "0" ] || bad+=("rc=$rc")
  [ "$(grep -cE '^  \[FAIL\]' "$log" || true)" = "0" ] || bad+=("[FAIL]>0")
  [ "$(grep -cE '^[[:space:]]*SKIP:' "$log" || true)" = "0" ] || bad+=("整例跳过(SKIP: 行数>0) ≠ 段内 SKIP")
  if [ "$want" = "2" ]; then
    # R3（T631 返工）：want=2 必须**与形态无关**。旧判据把拒因里的 form 枚举成 `(app|none)` ⇒
    #   「TUI + 端点不可判定」（合法态）被误判假红（form=tui 不匹配）。现在只要求 `form=` 有非空值
    #   （拒因保留可读性），**不枚举形态值** —— 端点可判定性已与形态解耦，judge 不得再把两者绑回去。
    #   也不是放宽成 `.*` 空正则：三个候选键 + 拒因尾句「⇒ 渗透对照面不可判定」仍逐字钉住。
    [ "$(grep -cE '^  \[SKIP\] 生产端点锚：端点不可判定（缺 HERDR_SOCKET_PATH / HERDR_SESSION / HC_TERMINAL_SOCKET，或端点不存在/不可读.*form=[A-Za-z0-9_-]+）⇒ 渗透对照面不可判定' "$log" || true)" = "1" ] \
      || bad+=("生产端点锚 SKIP 行 ≠ 1（期望逐字含「端点不可判定」+ 三个候选键 + form=<非空> + 拒因尾句；形态值不参与判定）")
    [ "$(grep -cE '^  \[SKIP\] 生产端点快照：' "$log" || true)" = "1" ] || bad+=("生产端点快照 SKIP 行 ≠ 1")
  elif [ "$want" = "0" ]; then
    # R1（T631 返工）：want=0 的前提是两条端点一致性断言**真执行**；收口式两边同源（恒真）不算证据。
    [ "$(t27_anchor_pass_n "$log")" = "2" ] || bad+=("锚点一致性 PASS 行 ≠ 2（want=0 必须真执行两条端点断言）")
  fi
  [ "$(grep -cE '^  \[SKIP\]' "$log" || true)" = "$want" ] || bad+=("段内 SKIP 总数 ≠ $want")
  local s
  for s in '隔离：两会话 terminal_id 交集为空' '孤儿 sweep③' '拆场②' '零残留⑤'; do
    [ "$(grep -cF -- "  [PASS] $s" "$log" || true)" -ge 1 ] || bad+=("哨兵缺失：$s")
  done
  [ "$(grep -c '^  \[PASS\]' "$log" || true)" -ge 63 ] || bad+=("执行断言数 < 63（PASS 计数）")
  if [ "${#bad[@]}" -eq 0 ]; then printf 'ok'; else local IFS='|'; printf 'bad:%s' "${bad[*]}"; fi
}
WANT_SKIP=2; [ "$T27_ANCHOR" = "1" ] && WANT_SKIP=0   # 由「端点可判定」推导（形态不再参与）
REAL_LOG="${T4_CACHE_DIR:-}/case-27.log"
# 变异子进程（AC1a-N / AC8 M1·M2）不跑自判面与再变异（防递归；它们各自的判据由父进程读其日志完成）
if [ "${T4_T603_MUT:-0}" != "1" ]; then
if [ -s "${REAL_LOG:-/nonexistent}" ]; then
  t4_assert_eq "ok" "$(t27_judge "$REAL_LOG" 0 "$WANT_SKIP")" \
    "AC1a judge 正控：真件日志判合格（段内 SKIP=$WANT_SKIP · 哨兵 4 · 0 FAIL · 无整例跳过）"
  t4_assert_match "$(t27_judge "$REAL_LOG" 77 "$WANT_SKIP")" '^bad:.*rc=77' \
    "AC1a judge 判据自证：同一日志把期望反转成 rc=77 ⇒ 必红（judge 非恒绿）"
  # R1（T631 返工）：ANCHOR=1 时，AC1a 收口式（`echo 0` vs `T27_SKIP_N`）两边同源 ⇒ 恒真、单独不可失败。
  #   这里补一条**独立**锚：真日志必须确有 2 条端点锚一致性 PASS 行；并从同一日志抽掉那 2 行做变异自证。
  if [ "$T27_ANCHOR" = "1" ]; then
    t4_assert_eq "2" "$(t27_anchor_pass_n "$REAL_LOG")" \
      "R1 独立锚：ANCHOR=1 ⇒ 真日志含 2 条端点锚一致性 PASS 行（不靠 T27_SKIP_N 收口式的恒真）"
    R1_LOG="${T4_CACHE_DIR}/mut27-r1-$$.log"
    grep -vF -e '  [PASS] 锚点：生产端点路径非空' \
             -e '  [PASS] 锚点：生产端点存在（谓词已判「在」）' "$REAL_LOG" > "$R1_LOG"
    t4_assert_eq "0" "$(t27_anchor_pass_n "$R1_LOG")" \
      "R1 变异自证：从真日志抽掉那 2 行 ⇒ 读数 0（≠ 期望 2 ⇒ 上一条断言对同一输入必红）"
    t4_assert_match "$(t27_judge "$R1_LOG" 0 0)" '^bad:.*锚点一致性 PASS 行' \
      "R1 变异自证：judge(want=0) 对抽行日志必红并点名「锚点一致性 PASS 行」"
  fi
else
  printf '  [SKIP] AC1a judge 正控：本次非 run.sh 路径（无 %s）⇒ 自判面跳过（变异面仍跑）\n' "$REAL_LOG"
fi
# ---------------------------------------------------------------- T603/AC1a-N：整例跳过变异（rc=77 负控）
  # 副本必须落在「有 lib.sh 的兄弟目录」下：用例靠 `source $(dirname $0)/../lib.sh` 取 t4_* 函数，
  #   裸放到 $T4_CACHE_DIR 会让变异件变成无 lib 的脚本（实测：t4_skip 未定义 ⇒ 后续静默挂住）
  MUT_ROOT="${T4_CACHE_DIR}/mut-t4-$$"
  # 同时要 lib-backend.sh（用例按 `dirname/../lib-backend.sh` 定位后端抽象层）
  mkdir -p "$MUT_ROOT/cases" && cp "$T4_ROOT"/tests/t4/lib*.sh "$MUT_ROOT/"
  MUT_CASE="$MUT_ROOT/cases/27-backend-selftest.sh"
  sed 's|^  t27_skip_anchor "\$T27_PREMISE_REASON"$|  t4_skip "生产端点锚：$T27_PREMISE_REASON"|' "$BE_SELF" > "$MUT_CASE"
  t4_assert_eq "1" "$(grep -cE '^  t4_skip "生产端点锚：' "$MUT_CASE" || true)" \
    "AC1a-N 变异自证：副本已把段内 SKIP 换成整例 t4_skip（单行锚点命中；锚定行首 ⇒ 不数 sed/断言自身）"
  t4_assert_eq "0" "$(grep -cE '^  t27_skip_anchor ' "$MUT_CASE" || true)" \
    "AC1a-N 变异自证：副本内段内 SKIP 调用已 0 处（替换是真生效，不是两处共存）"
  MUT_LOG="${T4_CACHE_DIR}/mut-27-wholeskip-$$.log"
  # 变异子进程跑 **app 形态**（无 HERDR_ENV；HC_* 在场）⇒ reason 非空 ⇒ 在锚点处整例退出（早退区之前的静态段很快）
  env "${T4_HERDR_UNSET_ARGS[@]}" T4_T603_MUT=1 HC_SCOPE=c27 HC_TERMINAL_ID=t0 \
    HC_TERMINAL_SOCKET=/nonexistent/c27.sock \
    bash "$MUT_CASE" >"$MUT_LOG" 2>&1
  MUT_RC=$?
  t4_assert_ne "0" "$MUT_RC" "AC1a-N 负控：变异副本 rc ≠ 0（真件 rc=0）"
  t4_assert_eq "77" "$MUT_RC" "AC1a-N 负控：变异副本 rc=77（**整例跳过**的机械特征，与段内 SKIP 的 rc=0 可分）"
  t4_assert_eq "0" "$(grep -cF -- '  [PASS] 隔离：两会话 terminal_id 交集为空' "$MUT_LOG" || true)" \
    "AC1a-N 负控：哨兵命中 0（早退 ⇒ 锚点之后的组一条没跑）"
  t4_assert_eq "1" "$(grep -cE '^[[:space:]]*SKIP:' "$MUT_LOG" || true)" \
    "AC1a-N 负控：整例 SKIP: 行恰 1（与「段内 2 行 [SKIP]」互斥）"
  t4_assert_match "$(t27_judge "$MUT_LOG" "$MUT_RC" 2)" '^bad:.*rc=77' \
    "AC1a-N judge：喂变异件必红且点名 rc=77（不是笼统失败）"
  t4_assert_contains "$(t27_judge "$MUT_LOG" "$MUT_RC" 2)" "整例跳过" \
    "AC1a-N judge：红文案点明「整例跳过(rc=77) ≠ 段内 SKIP」"

# ---------------------------------------------------------------- T603/AC8：真值表 + 单点静态钉 + M1/M2（QA §5.1/§5.2）
# 1) §5.1 真值表（**用例内可执行**）：三形态 × 期望段内 SKIP 数（tui 0 / app 2 / none 2）。
#    做法 = 在子 shell 里喂形态 env 给**同一个谓词**（现实现只判「缺/在」，SKIP 行数 = 2 × 缺失）。
PROBE_SOCK="$T4_CACHE_DIR/c27-probe-$$.sock"; : > "$PROBE_SOCK"
t27_probe() { # <tui|app|none> <sock|空> → "<form>:<SKIP 数>"
  local form="$1" sock="$2"
  ( case "$form" in
      tui)  HERDR_ENV=1; HERDR_SESSION=c27probe; HERDR_SOCKET_PATH="$sock"; export HERDR_ENV HERDR_SESSION HERDR_SOCKET_PATH
            unset HC_SCOPE HC_TERMINAL_ID HC_TERMINAL_SOCKET ;;
      app)  unset HERDR_ENV HERDR_SESSION HERDR_SOCKET_PATH
            HC_SCOPE=c27; HC_TERMINAL_ID=t0; HC_TERMINAL_SOCKET="$sock"
            export HC_SCOPE HC_TERMINAL_ID HC_TERMINAL_SOCKET ;;
      none) unset HERDR_ENV HERDR_SESSION HERDR_SOCKET_PATH HC_SCOPE HC_TERMINAL_ID HC_TERMINAL_SOCKET ;;
    esac
    T27_FORM="$(t27_form)"
    t27_prod_sock
    t27_premise prod_endpoint; local r=$?
    printf '%s:%s' "$T27_FORM" "$((2 * r))" )
}
t4_assert_eq "tui:0" "$(t27_probe tui "$PROBE_SOCK")" \
  "AC8 真值表（§5.1）：row=tui ⇒ SKIP 0（前提在 ⇒ 两条端点断言真执行）"
t4_assert_eq "app:0" "$(t27_probe app "$PROBE_SOCK")" \
  "AC8 真值表（§5.1 · T631 改判）：row=app 且端点可判定 ⇒ SKIP 0（app 回退 HC_TERMINAL_SOCKET 后与 tui 同构）"
t4_assert_eq "app:2" "$(t27_probe app "")" \
  "AC8 真值表（§5.1）：row=app 但端点缺 ⇒ SKIP 2（判的是端点，不是形态）"
t4_assert_eq "none:2" "$(t27_probe none "")" \
  "AC8 真值表（§5.1）：row=none ⇒ SKIP 2（无端点键；none 形态的正控不在本次范围）"
t4_assert_eq "tui:2" "$(t27_probe tui "$T4_CACHE_DIR/does-not-exist-$$.sock")" \
  "AC8 真值表（§5.1）边界：row=tui 但端点缺失 ⇒ SKIP 2（形态 ≠ 前提；前提缺仍跳过，不因「像 TUI」放行）"
rm -f "$PROBE_SOCK"
# 2) 单点静态钉（「第二处出现 ⇒ 红」）——judge 与被测分离：judge 吃 case 文件，喂真件 + 负控副本
# >>> T603-PREMISE-27-JUDGE BEGIN（judge 自身也要被排除在扫描面外 —— 否则会被自己的模式串自命中）
t27_premise_static() { # <case 文件> → 违规清单（空 = 合格）
  local f="$1" ps pe js je
  ps="$(grep -n '^# >>> T603-PREMISE-27 BEGIN' "$f" | cut -d: -f1)"
  pe="$(grep -n '^# <<< T603-PREMISE-27 END' "$f" | cut -d: -f1)"
  js="$(grep -n '^# >>> T603-PREMISE-27-JUDGE BEGIN' "$f" | cut -d: -f1)"
  je="$(grep -n '^# <<< T603-PREMISE-27-JUDGE END' "$f" | cut -d: -f1)"
  ms="$(grep -n '^# >>> T603-PREMISE-27-MUT BEGIN' "$f" | cut -d: -f1)"
  me="$(grep -n '^# <<< T603-PREMISE-27-MUT END' "$f" | cut -d: -f1)"
  { [ -n "$ps" ] && [ -n "$pe" ] && [ -n "$js" ] && [ -n "$je" ] && [ -n "$ms" ] && [ -n "$me" ]; } \
    || { printf '标记块缺失（谓词/judge/变异构造的 BEGIN/END 须成对）\n'; return 0; }
  [ "$(grep -cE '^t27_premise\(\) \{' "$f")" = "1" ] || printf '谓词定义 ≠ 1 处\n'
  [ "$(grep -cE '^[[:space:]]*if t27_premise prod_endpoint' "$f")" = "2" ] \
    || printf '两段调用点 ≠ 2 处（锚段 + 快照段）\n'
  awk -v s="$ps" -v e="$pe" -v js="$js" -v je="$je" -v ms="$ms" -v me="$me" \
      '(NR<s||NR>e) && (NR<js||NR>je) && (NR<ms||NR>me)' "$f" \
    | grep -nE '\[ -z "\$PROD_HERDR_SOCK" \]|test -[er] "\$PROD_HERDR_SOCK"' \
    | sed 's/^/块外硬编码判定: /'
}
# <<< T603-PREMISE-27-JUDGE END
t4_assert_eq "" "$(t27_premise_static "$BE_SELF")" \
  "AC8 单点静态：谓词恰 1 定义 + 调用恰 2 + 谓词块外 0 处硬编码形态/端点判定"
NEG_PREM="$T4_CACHE_DIR/c27-prem-neg-$$.sh"
cp "$BE_SELF" "$NEG_PREM"
# 负控样本用**拼接**构造：本行不得出现被扫的字面判定形态（否则 judge 会自命中）
NEG_PREM_VAR='PROD_HERDR_SOCK'
printf 'if [ -z "$%s" ]; then printf x; fi\n' "$NEG_PREM_VAR" >> "$NEG_PREM"
t4_assert_contains "$(t27_premise_static "$NEG_PREM")" "块外硬编码判定" \
  "AC8 单点静态（判据非空转）：块外塞一处形态判定 ⇒ judge 必红并点名"
rm -f "$NEG_PREM"
# 3) M1（无条件执行）/ M2（无条件跳过）：只替换谓词块 ⇒ 真值表与行为面都必须翻红
MUT8_ROOT="$T4_CACHE_DIR/mut-t4-ac8-$$"
mkdir -p "$MUT8_ROOT/cases" && cp "$T4_ROOT"/tests/t4/lib*.sh "$MUT8_ROOT/"
# >>> T603-PREMISE-27-MUT BEGIN（变异构造：只在这里生成「替换后的谓词体」字符串；judge 扫描时排除本块）
t27_mutate() { # <目标文件> <return 值> —— 单点替换谓词块（标记之间整体换掉）
  python3 - "$BE_SELF" "$1" "$2" <<'PYM27'
import re, sys
src, out, val = open(sys.argv[1], encoding='utf-8').read(), sys.argv[2], sys.argv[3]
m = re.search(r'^# >>> T603-PREMISE-27 BEGIN\n.*?^# <<< T603-PREMISE-27 END\n', src, re.S | re.M)
assert m, 'premise markers missing'
body = ('# >>> T603-PREMISE-27 BEGIN\n'
        't27_premise() { T27_PREMISE_REASON="MUT-%s"; return %s; }\n'
        '# <<< T603-PREMISE-27 END\n') % (val, val)
open(out, 'w', encoding='utf-8').write(src[:m.start()] + body + src[m.end():])
PYM27
}
# <<< T603-PREMISE-27-MUT END
for spec in "M1:0" "M2:1"; do
  mid="${spec%%:*}"; val="${spec##*:}"
  MUT8="$MUT8_ROOT/cases/27-backend-selftest.sh"
  t27_mutate "$MUT8" "$val"
  t4_assert_eq "1" "$(grep -cE "^t27_premise\(\) \{ T27_PREMISE_REASON=\"MUT-$val\"; return $val; \}" "$MUT8" || true)" \
    "AC8 变异自证（$mid）：副本谓词已固定 return $val（单点被替换，块外无判据）"
done
# M1 行为面（app 形态但端点**不存在**：真件 = 2 SKIP；M1 让谓词恒「在」⇒ SKIP 0 且一致性断言炸出 FAIL）
#   注：T631 起 app 形态在端点可判定时不再 SKIP（真件 SKIP=0），故 M1 的判别锚用「非空+存在+可读三条一致性断言」，
#   仍是「谓词说了在而实测不在」⇒ FAIL。
MUT8_M1="$MUT8_ROOT/cases/27-backend-selftest.sh"; t27_mutate "$MUT8_M1" 0
M1_LOG="$T4_CACHE_DIR/mut27-m1-$$.log"
env "${T4_HERDR_UNSET_ARGS[@]}" T4_T603_MUT=1 HC_SCOPE=c27 HC_TERMINAL_ID=t0 \
  HC_TERMINAL_SOCKET=/nonexistent/c27.sock timeout 600 bash "$MUT8_M1" >"$M1_LOG" 2>&1
M1_RC=$?
t4_assert_eq "app:2" "$(t27_probe app "")" \
  "AC8 M1（正向对照）：真件 app 行 SKIP = 2（下面 M1 的 0 才有判别力）"
t4_assert_eq "0" "$(grep -cE '^  \[SKIP\]' "$M1_LOG" || true)" \
  "AC8 M1 行为面：谓词恒「在」⇒ app 形态 SKIP 变 0（真值表期望 2 ⇒ 必红）"
t4_assert_ge "1" "$(grep -cE '^  \[FAIL\]' "$M1_LOG" || true)" \
  "AC8 M1 行为面：锚点一致性断言炸出 FAIL（rc=$M1_RC；M1 不是「悄悄多跑」）"
t4_assert_ne "0" "$M1_RC" "AC8 M1 行为面：整例 rc ≠ 0"
# M2 行为面（TUI 形态：真件 = 0 SKIP；M2 让谓词恒「缺」⇒ SKIP 2 ⇒ 必红）
MUT8_M2="$MUT8_ROOT/cases/27-backend-selftest.sh"; t27_mutate "$MUT8_M2" 1
M2_LOG="$T4_CACHE_DIR/mut27-m2-$$.log"
M2_SOCK="$T4_CACHE_DIR/c27-m2-probe-$$.sock"; : > "$M2_SOCK"   # 端点**存在** ⇒ 真件 TUI 行 SKIP=0；M2 才必红
env "${T4_HERDR_UNSET_ARGS[@]}" T4_T603_MUT=1 HERDR_ENV=1 HERDR_SESSION=c27mut \
  HERDR_SOCKET_PATH="$M2_SOCK" timeout 600 bash "$MUT8_M2" >"$M2_LOG" 2>&1
M2_RC=$?
rm -f "$M2_SOCK"
t4_assert_eq "2" "$(grep -cE '^  \[SKIP\]' "$M2_LOG" || true)" \
  "AC8 M2 行为面：谓词恒「缺」⇒ TUI 形态 SKIP 变 2（真值表期望 0 ⇒ 必红）"
t4_assert_eq "0" "$(grep -cE '^  \[PASS\] 锚点：生产端点目录' "$M2_LOG" || true)" \
  "AC8 M2 行为面：两条端点断言未执行（M2 不是「先执行再声称跳过」）"
t4_assert_match "$(t27_judge "$M2_LOG" "$M2_RC" 0)" '^bad:' \
  "AC8 M2 judge：喂 M2 日志（期望 0 SKIP）必红（判别力）"

# ---------------------------------------------------------------- T631/AC1 · AC3 · AC5：M3 / M4 / M5（#364）
# M3（app 回退承重）：删掉 t27_prod_sock 的 app 回退 ⇒ app 形态（端点真实可判定）又回落 SKIP 2 ⇒ 必红。
# M4（⑤ 承重）：把净化面的 `HC_` 从动态枚举摘掉 ⇒ 夹具 pane 继承 HC_* ⇒ `零渗透⑤` 期望 0 实际 3 ⇒ 必红。
# M5（反例锚，证明 ⑤ 不可省）：删掉 ⑤ 那条断言（净化面保持原样）⇒ **仍全绿** ——「只留 inode 快照」这条路
#   本身不会红，灵敏度缺口只能由 ⑤ 兜住。
T27_MUT_LAB="$T4_CACHE_DIR/mut-t4-t631-$$"
mkdir -p "$T27_MUT_LAB/cases"
cp "$T4_ROOT"/tests/t4/lib*.sh "$T27_MUT_LAB/"
t27_mut_app_fallback() { # <源 case 文件> <目标文件>：删掉 app 回退三行（M3）
  python3 - "$1" "$2" <<'PYM3'
import sys
src, out = open(sys.argv[1], encoding='utf-8').read(), sys.argv[2]
start = src.index('  if [ -z "$s" ]; then')          # app 回退块的起点（注释同行）
end = src.index('  fi\n', src.index('s="${HC_TERMINAL_SOCKET:-}"')) + len('  fi\n')
open(out, 'w', encoding='utf-8').write(src[:start] + src[end:])
PYM3
}
t27_mut_drop_hc_clean() { # <lib-backend 源> <目标>：净化面的 HC_ 从动态枚举摘掉（M4）
  python3 - "$1" "$2" <<'PYM4'
import sys
src, out = open(sys.argv[1], encoding='utf-8').read(), sys.argv[2]
old = "| grep -E '^(HERDR_|HC_|TMUX|NAO_)'"
assert old in src, 'ambient regex missing'
open(out, 'w', encoding='utf-8').write(src.replace(old, "| grep -E '^(HERDR_|TMUX|NAO_)'", 1))
PYM4
}
t27_mut_drop_hc5() { # <case 源> <目标>：按唯一 BEGIN/END 锚点整块删除「零渗透⑤」断言（M5 反例锚）
  # Issue #370（修）：旧实现用裸子串 `src.index('  # 零渗透⑤…')` —— 同名字面量也出现在**本函数的 heredoc 里**，
  #   ⑤ 在时「碰巧」取到断言块；⑤ 不在时就命中变异函数自身 ⇒ 产出「几乎未改」的副本，
  #   而「副本已删掉⑤」自证仍空转通过（0 命中被当成功）。
  #   现改为：① 只认成对标记 `T631-HC5 BEGIN/END`；② 删前断言两边各恰 1（重复/缺失一律 fail loud，
  #   不许「找不到就算了」）；③ 标记串在这里由**分段拼接**构造，绝不与本文件字面量自命中。
  python3 - "$1" "$2" <<'PYM5'
import re, sys
src, out = open(sys.argv[1], encoding='utf-8').read(), sys.argv[2]
begin = '# >>> ' + 'T631-HC5 BEGIN'
endm  = '# <<< ' + 'T631-HC5 END'
nb, ne = src.count(begin), src.count(endm)
if nb != 1 or ne != 1:
    sys.exit('M5 锚点不唯一（BEGIN=%d · END=%d；期望各 1）—— 拒绝产出「几乎未改」的假副本' % (nb, ne))
m = re.search('^[ \\t]*' + re.escape(begin) + r'[^\n]*\n.*?^[ \\t]*' + re.escape(endm) + r'[^\n]*\n', src, re.S | re.M)
if not m:
    sys.exit('M5 锚点块不完整（BEGIN/END 不成对或顺序错）—— fail loud')
open(out, 'w', encoding='utf-8').write(src[:m.start()] + src[m.end():])
PYM5
}
# --- M3（只在 app 形态 + 端点真实可判定时才有判别力；否则记 SKIP）---
if [ "$T27_FORM" = "app" ] && [ -n "$PROD_HERDR_SOCK" ] && [ -e "$PROD_HERDR_SOCK" ]; then
  M3_CASE="$T27_MUT_LAB/cases/27-backend-selftest.sh"
  t27_mut_app_fallback "$BE_SELF" "$M3_CASE"
  t4_assert_eq "0" "$(sed -n '/^t27_prod_sock()/,/^}/p' "$M3_CASE" | grep -c 'HC_' || true)" \
    "AC6 M3 变异自证：副本的 t27_prod_sock 里已无 HC_（app 回退被删，端点解析只剩 HERDR_*）"
  M3_LOG="$T4_CACHE_DIR/mut27-m3-$$.log"
  env "${T4_HERDR_UNSET_ARGS[@]}" T4_T603_MUT=1 HC_SCOPE=c27 HC_TERMINAL_ID=t0 \
    HC_TERMINAL_SOCKET="$PROD_HERDR_SOCK" timeout 120 bash "$M3_CASE" >"$M3_LOG" 2>&1 || true
  t4_assert_eq "1" "$(grep -cE '^  \[SKIP\] 生产端点锚：端点不可判定' "$M3_LOG" || true)" \
    "AC6 M3 行为面：删掉 app 回退 ⇒ app 形态又报「端点不可判定」⇒ SKIP（真件 app = 0 SKIP ⇒ 命题被证伪）"
  t4_assert_eq "2" "$(grep -cE '^  \[SKIP\]' "$M3_LOG" || true)" \
    "AC6 M3 行为面：段内 SKIP = 2（真件 = 0 ⇒ M3 必红）"
else
  # 用 t4_io 族而非 `[SKIP]`：TUI 形态下 AC2 要求段内 SKIP 恒 0（M3 无判别力是**本次不适用**，不是跳过判据）
  t4_info "AC6 M3：本次非 app 形态或端点不可判定（form=$T27_FORM）⇒ M3 无判别力，不适用"
fi
# --- M4：净化面漏 HC_ ⇒ 零渗透⑤ 必红（期望 0 实际 3）---
M4_ROOT="$T27_MUT_LAB/m4"; mkdir -p "$M4_ROOT/cases"
cp "$T4_ROOT"/tests/t4/lib.sh "$M4_ROOT/"
t27_mut_drop_hc_clean "$(cd "$(dirname "$0")/.." && pwd)/lib-backend.sh" "$M4_ROOT/lib-backend.sh"
t4_assert_eq "1" "$(grep -cE '\^\(HERDR_\|TMUX\|NAO_\)' "$M4_ROOT/lib-backend.sh" || true)" \
  "AC3 M4 变异自证：净化面副本已把 HC_ 从动态枚举摘掉（单点改坏）"
cp "$BE_SELF" "$M4_ROOT/cases/27-backend-selftest.sh"
M4_LOG="$T4_CACHE_DIR/mut27-m4-$$.log"
env "${T4_HERDR_UNSET_ARGS[@]}" T4_T603_MUT=1 HC_SCOPE=c27 HC_TERMINAL_ID=t0 \
  HC_TERMINAL_SOCKET="${PROD_HERDR_SOCK:-/nonexistent/c27.sock}" timeout 300 \
  bash "$M4_ROOT/cases/27-backend-selftest.sh" >"$M4_LOG" 2>&1 || true
t4_assert_eq "1" "$(grep -cE '^  \[FAIL\] 零渗透⑤' "$M4_LOG" || true)" \
  "AC3 M4 行为面：净化面漏 HC_ ⇒ 「零渗透⑤」必红（夹具 pane 拿到生产端点身份键）"
t4_assert_contains "$(grep -E '^  \[FAIL\] 零渗透⑤' "$M4_LOG" || true)" "期望=0 实际=3" \
  "AC3 M4 行为面：红得给出实数（期望 0 / 实际 3：HC_SCOPE·HC_TERMINAL_ID·HC_TERMINAL_SOCKET）"
# --- M5：删掉 ⑤（净化面原样）⇒ 仍全绿（反例锚：只留 inode 快照不会红）---
M5_CASE="$T27_MUT_LAB/cases5/27-backend-selftest.sh"; mkdir -p "$(dirname "$M5_CASE")"   # 兄弟目录须含 lib*.sh
M5_MUT_ERR="$T27_MUT_LAB/m5-mut.err"
t27_mut_drop_hc5 "$BE_SELF" "$M5_CASE" >/dev/null 2>"$M5_MUT_ERR"; M5_MUT_RC=$?
t4_assert_eq "0" "$M5_MUT_RC" \
  "AC5 M5 变异构造：按唯一标记删块 rc=0（stderr=$(tr '\n' ' ' < "$M5_MUT_ERR" | cut -c1-80)）"
t4_assert_eq "0" "$(grep -cE '^[[:space:]]*# (>>>|<<<) T631-HC5 (BEGIN|END)' "$M5_CASE" || true)" \
  "AC5 M5 变异自证：副本内锚点标记行 0 处（整块真删，不是只动注释/自身 1 行）"
t4_assert_ge "5" "$(( $(wc -l < "$BE_SELF") - $(wc -l < "$M5_CASE") ))" \
  "AC5 M5 变异自证：副本比源少 ≥5 行（⑤ 断言块整块消失；Issue #370 修前只少 1 行）"
# 锚点负控（Issue #370 原缺陷形态）：把「已删块」的副本再交给变异器 ⇒ 标记缺失必须 fail loud，且**不产出**目标文件。
M5_NEG_OUT="$T27_MUT_LAB/m5-neg.sh"; M5_NEG_ERR="$T27_MUT_LAB/m5-neg.err"
t27_mut_drop_hc5 "$M5_CASE" "$M5_NEG_OUT" >/dev/null 2>"$M5_NEG_ERR"; M5_NEG_RC=$?
t4_assert_ne "0" "$M5_NEG_RC" "AC5 M5 锚点负控：源里无 BEGIN/END ⇒ 变异器 rc ≠ 0（fail closed，不静默产假副本）"
t4_assert_contains "$(cat "$M5_NEG_ERR")" "M5 锚点" \
  "AC5 M5 锚点负控：报错点名「M5 锚点」并给出 BEGIN/END 计数（可定位）"
t4_assert_eq "absent" "$([ -e "$M5_NEG_OUT" ] && echo present || echo absent)" \
  "AC5 M5 锚点负控：失败时不产出目标文件（空跑副产物不得留在盘上）"
# 唯一性守卫自证（PM 派单「抽出 count 守卫 ⇒ 必红」的承重面）：把 ⑤ 块复制一份（BEGIN=2/END=2），
#   count 守卫必须 fail loud；若把守卫抽掉，第一条 rc≠0 断言即必红（copy 会被静默截断一份）。
M5_DUP="$T27_MUT_LAB/m5-dup.sh"; M5_DUP_ERR="$T27_MUT_LAB/m5-dup.err"
python3 - "$BE_SELF" "$M5_DUP" <<'PYDUP'
import re, sys
src, out = open(sys.argv[1], encoding='utf-8').read(), sys.argv[2]
begin = '# >>> ' + 'T631-HC5 BEGIN'
endm  = '# <<< ' + 'T631-HC5 END'
m = re.search('^[ \\t]*' + re.escape(begin) + r'[^\n]*\n.*?^[ \\t]*' + re.escape(endm) + r'[^\n]*\n', src, re.S | re.M)
assert m, 'anchor block missing in source'
open(out, 'w', encoding='utf-8').write(src[:m.end()] + m.group(0) + src[m.end():])
PYDUP
t4_assert_eq "2" "$(grep -cE '^[[:space:]]*#[[:space:]]*>>>[[:space:]]*T631-HC5' "$M5_DUP" || true)" \
  "AC5 M5 唯一性守卫前置：复制块后 BEGIN 行 = 2 处（构造生效，不是没复制上）"
t27_mut_drop_hc5 "$M5_DUP" "$M5_DUP.out" >/dev/null 2>"$M5_DUP_ERR"; M5_DUP_RC=$?
t4_assert_ne "0" "$M5_DUP_RC" \
  "AC5 M5 唯一性守卫：BEGIN/END 各 2 处 ⇒ 变异器 rc ≠ 0（PM 判据：抽掉 count 守卫 ⇒ 本断言必红）"
t4_assert_contains "$(cat "$M5_DUP_ERR")" "不唯一" \
  "AC5 M5 唯一性守卫：报错点名「不唯一」并给出 BEGIN/END 计数"
M5_A='零渗透⑤'                       # 分段拼 needle：整串不在本文件里出现 ⇒ 断言文本不会自命中
M5_NEEDLE="$M5_A：pane 内 env"
t4_assert_eq "0" "$(grep -cF "$M5_NEEDLE" "$M5_CASE" || true)" \
  "AC5 M5 变异自证：副本已删掉「零渗透⑤」断言（其余判据原样；needle 由变量拼，防断言文本自命中）"
M5_LOG="$T4_CACHE_DIR/mut27-m5-$$.log"
env "${T4_HERDR_UNSET_ARGS[@]}" T4_T603_MUT=1 HC_SCOPE=c27 HC_TERMINAL_ID=t0 \
  HC_TERMINAL_SOCKET="${PROD_HERDR_SOCK:-/nonexistent/c27.sock}" timeout 300 bash "$M5_CASE" >"$M5_LOG" 2>&1
M5_RC=$?
t4_assert_eq "0" "$M5_RC" "AC5 M5 反例锚：删掉 ⑤ 后整例仍 rc=0（只留 inode 快照 ⇒ 恒真、不会红）"
t4_assert_eq "0" "$(grep -cE '^  \[FAIL\]' "$M5_LOG" || true)" \
  "AC5 M5 反例锚：删掉 ⑤ 后 0 FAIL ⇒ 证明灵敏度缺口只能由 ⑤ 兜住（⑤ 不可省）"

# ---------------------------------------------------------------- T631/R3（返工 · 判据自相矛盾）：TUI + 端点不可判定
# 背景（验收打回）：judge 的 want=2 分支曾把拒因里的 form 枚举成 `(app|none)`，于是「TUI 形态 + 端点不可判定」
#   （stale env / sock 文件消失 = 合法态）被判假红。修法见 judge；本块把该路径钉成可执行断言（只改正则不加断言 = 不验收）：
#   TUI 形态（HERDR_* 齐备）+ 端点不存在 + HC_* unset ⇒ rc=0 · 段内 SKIP=2 · FAIL=0 · judge(want=2) 判 ok。
# 子进程带 T4_T603_MUT=1：只跑被测面、不再递归进 judge/变异组；judge 由父进程喂它的日志（与 AC1a-N 同款）。
R3_LOG="$T4_CACHE_DIR/mut27-r3-tui-undecidable-$$.log"
env "${T4_HERDR_UNSET_ARGS[@]}" -u HC_SCOPE -u HC_TERMINAL_ID -u HC_TERMINAL_SOCKET \
  T4_T603_MUT=1 HERDR_ENV=1 HERDR_SESSION="nao-t4-27-r3-$$" \
  HERDR_SOCKET_PATH="$T4_CACHE_DIR/c27-r3-missing-$$.sock" \
  timeout 600 bash "$BE_SELF" >"$R3_LOG" 2>&1
R3_RC=$?
t4_assert_eq "tui" "$(sed -nE 's/^  \[SKIP\] 生产端点锚：.*form=([A-Za-z0-9_-]+)）.*$/\1/p' "$R3_LOG" | head -1)" \
  "R3 前置：子进程拒因行确为 form=tui（TUI 形态 + 端点不存在；不是 app/none 搭车）"
t4_assert_eq "0" "$R3_RC" \
  "R3 路径：TUI+端点不可判定 ⇒ rc=0（修前 rc=1，FAIL 行点名「生产端点锚 SKIP 行 ≠ 1」）"
t4_assert_eq "2" "$(grep -cE '^  \[SKIP\]' "$R3_LOG" || true)" \
  "R3 路径：段内 SKIP=2（A1 锚 + A2 快照；不早退、不整例跳过）"
t4_assert_eq "0" "$(grep -cE '^  \[FAIL\]' "$R3_LOG" || true)" \
  "R3 路径：FAIL=0（端点不可判定 = 合法态，判据不得自相矛盾）"
t4_assert_eq "ok" "$(t27_judge "$R3_LOG" "$R3_RC" 2)" \
  "R3 judge：form=tui 的不可判定日志按 want=2 判 ok（修前 = bad:生产端点锚 SKIP 行 ≠ 1）"

fi   # /T4_T603_MUT
t4_exit
