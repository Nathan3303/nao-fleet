#!/usr/bin/env bash
# 用例 92 —— T687：`nao-fleet.sh usage <任务号>` 按任务统计 token 用量 + pages.yml 接 user-view-check
#
# 断言分组（作用域写在标签里）：
#   AC1（主路径）：夹具 1 派生 + 1 常驻（含已知 input/output/cacheRead/cacheWrite/reasoning/cost）
#                 ⇒ 角色行与合计行逐字段精确；cost 只取 cost.total（明细 decoy 不重复相加）；
#                 派生整份计入（窗口外消息仍计入）；常驻按 --since/--until 切窗（窗外消息不计）；
#                 --json 合法 JSON 且字段同口径；--write 落 token-usage.md 且内容不变不重写。
#   AC2（异常）：会话目录不存在 / JSONL 坏行 ⇒ stderr 点名路径:行 + 非 0，stdout 空（不伪造 0）；
#                移除坏行后复绿（三段证据）。
#   AC3（边界）：任务无派生会话且未给 --since ⇒ 明确口径说明（哪些会话未计入/不可判定）+ 非 0，不静默。
#   AC4（负向闭环）：pages.yml push/pull_request paths 一致且含 apps/user-view-check/**；
#                 build job 含调用 node apps/user-view-check/check.mjs 的 step（无 continue-on-error）；
#                 usage 在 --help 顶层与 usage -h 自篇可见 + FLEET_COMMANDS 登记。
#   AC5（设计一致性）：未改既有命令；usage 命令对同一输入确定性（连跑两次输出逐字一致）。
#   五态：成功 / 无记录 / 坏行 / 目录缺失 / 无参数 各有断言（PASS，不中止）。
#
# 夹具：纯文件系统临时仓（不建会话、不调后端、零网络；只读 JSONL + .ledger）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
t4_require_cmd node

R="$T4_ROOT"
FLEET="$R/.agents/scripts/nao-fleet.sh"
HELP_MOD="$R/.agents/scripts/fleet/lib/help.sh"
WF="$R/.github/workflows/pages.yml"
t4_assert_file "$FLEET" "前置：被测入口存在"
t4_assert_file "$HELP_MOD" "前置：帮助模块存在"
t4_assert_file "$WF" "AC4 前置：pages.yml 存在"

LAB="$T4_CACHE_DIR/lab92-$$"
REPO="$LAB/repo"
STATE="$LAB/state"
mkdir -p "$REPO/.nao-fleet/tasks/T900-demo" "$REPO/.nao-fleet/tasks/T901-demo" "$STATE/nao-fleet/sessions" \
  || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }
REPO_PHYS="$(cd "$REPO" && pwd -P)"
ENC="$(printf '%s' "${REPO_PHYS#/}" | sed -e 's#[/\\:]#-#g')"
SESS="$STATE/nao-fleet/sessions/--$ENC--"
mkdir -p "$SESS" || { t4_bad "夹具：建会话目录失败"; t4_exit; }

iso2epoch() { date -u -d "$1" +%s 2>/dev/null || date -u -j -f "%Y-%m-%dT%H:%M:%SZ" "$1" +%s; }
mk_header() { # <file> <name> <start_iso> <cwd>
  {
    printf '{"type":"session","version":3,"id":"s","timestamp":"%s","cwd":"%s"}\n' "$3" "$4"
    printf '{"type":"session_info","id":"a","parentId":null,"timestamp":"%s","name":"%s"}\n' "$3" "$2"
  } > "$1"
}
mk_usage() { # <file> <iso> <in> <out> <cacheRead> <cacheWrite> <reasoning> <cost.total>
  printf '{"type":"message","id":"m","timestamp":"%s","message":{"role":"assistant","content":[{"type":"text","text":"ok"}],"usage":{"input":%s,"output":%s,"cacheRead":%s,"cacheWrite":%s,"reasoning":%s,"cost":{"input":9.99,"output":8.88,"cacheRead":7.77,"cacheWrite":6.66,"total":%s}}}}\n' \
    "$2" "$3" "$4" "$5" "$6" "$7" "$8" >> "$1"
}

# ---- 夹具：派生 rd-infra（整份计入，含窗口外 05:00 消息）+ 常驻 pm（切窗） ----
RD="$SESS/rd-infra.jsonl"
mk_header "$RD" rd-infra "2026-12-24T03:00:00Z" "$REPO_PHYS"
mk_usage "$RD" "2026-12-24T03:01:00Z" 100 20 1000 5 7 0.010
mk_usage "$RD" "2026-12-24T05:00:00Z" 50 10 500 0 0 0.005
PM="$SESS/pm.jsonl"
mk_header "$PM" pm "2026-12-24T02:50:00Z" "$REPO_PHYS"
mk_usage "$PM" "2026-12-24T02:55:00Z" 999 999 999 999 999 9.999
mk_usage "$PM" "2026-12-24T03:02:00Z" 30 5 300 0 2 0.003
mk_usage "$PM" "2026-12-24T03:05:00Z" 20 4 200 0 1 0.002
mk_usage "$PM" "2026-12-24T06:00:00Z" 888 888 888 888 888 8.888
{
  printf '%s\tspawn\tpm\tpm\t-\t%s\n' "$(iso2epoch 2026-12-24T02:50:00Z)" "$REPO_PHYS"
  printf '%s\tspawn\trd-infra\trd-infra\tT900\t%s\n' "$(iso2epoch 2026-12-24T03:00:00Z)" "$REPO_PHYS"
} > "$SESS/.ledger"

URC=0; UOUT=""; UERR=""; RUN_REPO="$REPO"
run_usage_with_state() { # <state_root> <args...>（工作目录 = RUN_REPO）
  local st="$1"; shift
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  ( cd "$RUN_REPO" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_FLEET_META_DIR="$st" \
      bash "$FLEET" "$@" ) >"$of" 2>"$ef"
  URC=$?; UOUT="$(cat "$of")"; UERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}
run_usage() { run_usage_with_state "$STATE" "$@"; }
row_fields() { # <label> → 该行第 2..8 列（空白归一）
  printf '%s\n' "$UOUT" | awk -v l="$1" '$1 == l { for (i = 2; i <= NF; i++) printf "%s%s", $i, (i < NF ? " " : "\n"); exit }'
}

# ============================================================ AC1 主路径（逐字段）
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_eq "0" "$URC" "AC1 usage T900（显式窗口）rc=0"
t4_assert_eq "2 50 9 500 0 3 0.005000" "$(row_fields pm)" \
  "AC1 pm 常驻行按窗口计入（窗外 02:55/06:00 不计；calls/input/output/cacheRead/cacheWrite/reasoning/cost 精确）"
t4_assert_eq "2 150 30 1500 5 7 0.015000" "$(row_fields rd-infra)" \
  "AC1 rd-infra 派生行整份计入（窗口外 05:00 仍计；cost 只取 cost.total，不重复加明细）"
t4_assert_eq "4 200 39 2000 5 10 0.020000" "$(row_fields 合计)" \
  "AC1 合计行 = 各角色逐字段之和（cost 0.020000，非 0.020000+明细 decoy）"
t4_assert_contains "$UOUT" "cost(USD)" "AC1 stdout 含字段表头"
t4_assert_not_contains "$UOUT" "9.99" "AC1 cost 明细 decoy 未参与相加"

# 确定性：连跑两次逐字一致
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_eq "0" "$URC" "AC5 复跑 rc=0"
OUT_SECOND="$UOUT"
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_eq "$OUT_SECOND" "$UOUT" "AC5 同输入连跑两次 stdout 逐字一致（确定性）"

# --json 合法 JSON + 字段精确
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z --json
t4_assert_eq "0" "$URC" "AC1 usage --json rc=0"
JSON_SUM="$(printf '%s' "$UOUT" | node -e '
  const fs = require("node:fs");
  const j = JSON.parse(fs.readFileSync(0, "utf8"));
  const row = (a) => [a.calls, a.input, a.output, a.cacheRead, a.cacheWrite, a.reasoning, a.cost].join(" ");
  const roles = Object.fromEntries(j.roles.map((r) => [r.role, r]));
  console.log("schema=" + j.schema);
  console.log("pm=" + row(roles.pm));
  console.log("rd=" + row(roles["rd-infra"]));
  console.log("total=" + row(j.total));
' 2>&1)"; JRC=$?
t4_assert_eq "0" "$JRC" "AC1 --json 输出合法 JSON（node JSON.parse 成功）"
t4_assert_contains "$JSON_SUM" "schema=1" "AC1 JSON schema=1"
t4_assert_contains "$JSON_SUM" "pm=2 50 9 500 0 3 0.005" "AC1 JSON pm 字段精确"
t4_assert_contains "$JSON_SUM" "rd=2 150 30 1500 5 7 0.015" "AC1 JSON rd-infra 字段精确"
t4_assert_contains "$JSON_SUM" "total=4 200 39 2000 5 10 0.02" "AC1 JSON total 字段精确（cost 不重复计）"

# --write：落 token-usage.md，内容不变不重写（幂等）
WRITTEN="$REPO/.nao-fleet/tasks/T900-demo/token-usage.md"
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z --write
t4_assert_eq "0" "$URC" "AC1 usage --write rc=0"
t4_assert_file "$WRITTEN" "AC1 --write 生成任务目录 token-usage.md"
t4_assert_contains "$(cat "$WRITTEN")" "| **合计** | 4 | 200 | 39 | 2000 | 5 | 10 | 0.020000 |" \
  "AC1 --write 合计行与 stdout 同口径"
t4_assert_contains "$UOUT" "已写入：$WRITTEN" "AC1 --write stdout 点名写入路径"
MD5_A="$(md5sum "$WRITTEN" | awk '{print $1}')"
touch -t 202601010000 "$WRITTEN" 2>/dev/null || true
MT_A="$(stat -c %Y "$WRITTEN" 2>/dev/null || stat -f %m "$WRITTEN")"
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z --write
t4_assert_eq "0" "$URC" "AC1 --write 第二次 rc=0"
MT_B="$(stat -c %Y "$WRITTEN" 2>/dev/null || stat -f %m "$WRITTEN")"
t4_assert_eq "$MT_A" "$MT_B" "AC1 --write 幂等：内容不变则重跑不重写（mtime 不变）"
t4_assert_eq "$MD5_A" "$(md5sum "$WRITTEN" | awk '{print $1}')" "AC1 --write 内容逐字不变（无重复条目）"

# 其他任务会话不计入且不静默（归属 T901）
QA_F="$SESS/qa.jsonl"
mk_header "$QA_F" qa "2026-12-24T03:03:00Z" "$REPO_PHYS"
mk_usage "$QA_F" "2026-12-24T03:04:00Z" 10000 10000 10000 10000 10000 10.0
printf '%s\tspawn\tqa\tqa\tT901\t%s\n' "$(iso2epoch 2026-12-24T03:03:00Z)" "$REPO_PHYS" >> "$SESS/.ledger"
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_eq "0" "$URC" "AC1 追加他任务会话后 usage T900 still rc=0"
t4_assert_eq "4 200 39 2000 5 10 0.020000" "$(row_fields 合计)" "AC1 他任务会话未计入合计（未静默计入）"
t4_assert_not_contains "$UOUT" "10000" "AC1 他任务会话数字未出现在输出"
t4_assert_contains "$UOUT" "qa: 归属任务 T901" "AC1 未计入清单点名他任务归属（不静默）"
rm -f "$QA_F"

# ============================================================ AC2 异常（目录缺失 / 坏行）
EMPTY_STATE="$LAB/empty-state"
mkdir -p "$EMPTY_STATE"
MISSING_DIR="$EMPTY_STATE/nao-fleet/sessions/--$ENC--"
run_usage_with_state "$EMPTY_STATE" usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_ne "0" "$URC" "AC2 会话目录不存在 ⇒ 非 0"
t4_assert_eq "1" "$URC" "AC2 会话目录不存在 ⇒ rc=1"
t4_assert_contains "$UERR" "$MISSING_DIR" "AC2 缺失目录报错点名路径"
t4_assert_contains "$UERR" "不存在" "AC2 缺失目录报错说明不存在"
t4_assert_eq "" "$UOUT" "AC2 目录缺失不输出伪造的 0 表（stdout 空）"

BROKEN="$SESS/broken.jsonl"
printf '{"type":"session","version":3}\n{not-valid-json\n' > "$BROKEN"
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_eq "1" "$URC" "AC2 JSONL 坏行 ⇒ rc=1"
t4_assert_contains "$UERR" "$BROKEN:2" "AC2 坏行报错点名 文件:行（broken.jsonl:2）"
t4_assert_contains "$UERR" "JSONL" "AC2 坏行报错说明 JSONL 解析失败"
t4_assert_eq "" "$UOUT" "AC2 坏行不输出伪造的 0 表（stdout 空）"
rm -f "$BROKEN"
run_usage usage T900 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z
t4_assert_eq "0" "$URC" "AC2 移除坏行后复绿 rc=0（三段证据）"
t4_assert_eq "4 200 39 2000 5 10 0.020000" "$(row_fields 合计)" "AC2 还原后数字与主路径一致"

# ============================================================ 五态：无参数 / AC3 无记录
run_usage usage
t4_assert_eq "1" "$URC" "五态·无参数 usage ⇒ rc=1（用法守卫）"
t4_assert_contains "$UERR" "任务号" "五态·无参数报错点名缺任务号"
t4_assert_contains "$UERR" "-h" "五态·无参数指路 -h"
t4_assert_eq "" "$UOUT" "五态·无参数 stdout 空"

# AC3：无派生会话且未给 --since ⇒ 明确口径说明 + 非 0，不静默
REPO2="$LAB/repo2"; STATE2="$LAB/state2"
mkdir -p "$REPO2" "$STATE2/nao-fleet/sessions"
REPO2_PHYS="$(cd "$REPO2" && pwd -P)"
ENC2="$(printf '%s' "${REPO2_PHYS#/}" | sed -e 's#[/\\:]#-#g')"
SESS2="$STATE2/nao-fleet/sessions/--$ENC2--"
mkdir -p "$SESS2"
PM2="$SESS2/pm.jsonl"
mk_header "$PM2" pm "2026-12-24T02:50:00Z" "$REPO2_PHYS"
mk_usage "$PM2" "2026-12-24T02:55:00Z" 10 2 100 0 1 0.001
printf '%s\tspawn\tpm\tpm\t-\t%s\n' "$(iso2epoch 2026-12-24T02:50:00Z)" "$REPO2_PHYS" > "$SESS2/.ledger"
RUN_REPO="$REPO2"
run_usage_with_state "$STATE2" usage T903
t4_assert_eq "1" "$URC" "AC3 无派生且未给 --since ⇒ rc=1"
t4_assert_contains "$UERR" "不可判定" "AC3 输出明确「不可判定」说明"
t4_assert_contains "$UERR" "T903" "AC3 口径说明点名任务号"
t4_assert_contains "$UERR" "pm" "AC3 点名未计入的常驻会话（pm）"
t4_assert_contains "$UERR" "未给 --since" "AC3 说明缺 --since 导致窗口不可判定"
t4_assert_eq "" "$UOUT" "AC3 不输出伪造的 0 表（stdout 空）"
RUN_REPO="$REPO"

# 五态·无记录：目录存在但零 jsonl
EMPTY_STATE3="$LAB/state3"; mkdir -p "$EMPTY_STATE3/nao-fleet/sessions/--$ENC--"
run_usage_with_state "$EMPTY_STATE3" usage T904 --since 2026-12-24T03:00:00Z
t4_assert_eq "1" "$URC" "五态·无记录（空目录）⇒ rc=1"
t4_assert_contains "$UERR" "不可判定" "五态·无记录输出不可判定"
t4_assert_contains "$UERR" "无 .jsonl" "五态·无记录说明目录内无记录"
t4_assert_eq "" "$UOUT" "五态·无记录 stdout 空（不伪造 0）"

# ============================================================ AC4 帮助可见 + CI 接线
HELP_TOP="$( cd "$R" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$FLEET" -h 2>&1 )"; HRC=$?
t4_assert_eq "0" "$HRC" "AC4 顶层 -h rc=0"
t4_assert_contains "$HELP_TOP" "usage" "AC4 usage 在顶层帮助可见"
HELP_US="$( cd "$R" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash "$FLEET" usage -h 2>&1 )"; HRC2=$?
t4_assert_eq "0" "$HRC2" "AC4 usage -h rc=0"
t4_assert_contains "$HELP_US" "nao-fleet.sh usage <任务号>" "AC4 usage 自篇可见（用法行）"
for flag in --since --until --json --write; do
  t4_assert_contains "$HELP_US" "$flag" "AC4 usage 自篇说明 $flag"
done
CMDS="$(bash -c 'source "$1" >/dev/null 2>&1 || exit 1; printf "%s\n" "${FLEET_COMMANDS[@]}"' _ "$HELP_MOD" 2>/dev/null)"
t4_assert_contains "$CMDS" "usage" "AC4 FLEET_COMMANDS 已登记 usage（单一事实）"

ci_paths() { # <push|pull_request> → paths 条目（逐行）
  awk -v key="$1" '
    $0 ~ "^  " key ":$" { in_evt = 1; next }
    in_evt && /^  [a-z_]+:/ { exit }
    in_evt && /^    paths:[[:space:]]*$/ { in_paths = 1; next }
    in_paths && /^    [a-z_]+:/ { exit }
    in_paths && /^  [a-z_]+:/ { exit }
    in_paths && /^      - / { sub(/^      - /, ""); print }
  ' "$WF"
}
PUSH_PATHS="$(ci_paths push)"
PR_PATHS="$(ci_paths pull_request)"
t4_assert_ge 1 "$(printf '%s\n' "$PUSH_PATHS" | grep -c .)" "AC4 push.paths 非空"
t4_assert_eq "$PUSH_PATHS" "$PR_PATHS" "AC4 push.paths == pull_request.paths（两列表逐项一致）"
t4_assert_contains "$PUSH_PATHS" "'apps/user-view-check/**'" "AC4 push.paths 含 apps/user-view-check/**"
t4_assert_contains "$PR_PATHS" "'apps/user-view-check/**'" "AC4 pull_request.paths 含 apps/user-view-check/**"
t4_assert_eq "1" "$(grep -cF 'run: node apps/user-view-check/check.mjs' "$WF" || true)" \
  "AC4 pages.yml 含调用 apps/user-view-check/check.mjs 的 step（恰 1 处）"
t4_assert_eq "1" "$(awk '/^  build:/{b=1} /^  deploy:/{b=0} b && /run: node apps\/user-view-check\/check\.mjs/{n++} END{print n+0}' "$WF")" \
  "AC4 该 step 位于 build job 内（失败即 job 失败）"
t4_assert_eq "0" "$(grep -cE '^[[:space:]]*continue-on-error:' "$WF" || true)" \
  "AC4 pages.yml 无 continue-on-error step 键（违规不吞；注释不算）"

t4_exit
