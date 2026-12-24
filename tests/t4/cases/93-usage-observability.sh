#!/usr/bin/env bash
# 用例 93 —— T695：usage 可观测深化（预算告警 / --write 落 token-usage.json / --history / 文档接入）
#
# 断言分组（作用域写在标签里）：
#   AC1（主路径）：夹具任务 `usage T900 --write` ⇒ 生成 token-usage.md + 合法 token-usage.json
#                 （与 `--json` stdout 同源逐字节一致）；连跑 2 次内容不变且 mtime/md5 相同（幂等）。
#   AC2（异常）：NAO_USAGE_WARN_COST 三态 —— 超阈 ⇒ stderr 恰 1 行告警（含阈值与合计）+ stdout 正常 + rc=0；
#                 未超（含等于）⇒ 无告警；非法值（abc / -1）⇒ stderr 提示 + rc=2 + stdout 空。
#   AC3（边界）：usage --history 有记录 ⇒ 每任务行 + 合计行（--json 合法且字段精确）；
#                 无文件 ⇒ 提示「暂无历史记录」+ rc=0；坏 JSON / 缺字段 ⇒ 点名文件 + rc=1，
#                 还原后复绿（三段证据）。
#   AC4（文档接入）：pm.md 收尾核对含 usage <编号> --write 条目且计数一致；pm-operations.md §五指针；
#                 README 与文档站 05-task-runtime.md 含 --history 与 NAO_USAGE_WARN_COST。
#   AC5（帮助）：usage -h 自篇含 --history / NAO_USAGE_WARN_COST / token-usage.json。
#
# 夹具：纯文件系统临时仓（JSONL 夹具 + 临时任务目录，不调后端、零网络）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
t4_require_cmd node

R="$T4_ROOT"
FLEET="$R/.agents/scripts/nao-fleet.sh"
t4_assert_file "$FLEET" "前置：被测入口存在"

LAB="$T4_CACHE_DIR/lab93-$$"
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

RD="$SESS/rd-infra.jsonl"
mk_header "$RD" rd-infra "2026-12-24T03:00:00Z" "$REPO_PHYS"
mk_usage "$RD" "2026-12-24T03:01:00Z" 100 20 1000 5 7 0.015
mk_usage "$RD" "2026-12-24T03:02:00Z" 50 10 500 0 0 0.005
QA="$SESS/qa.jsonl"
mk_header "$QA" qa "2026-12-24T03:10:00Z" "$REPO_PHYS"
mk_usage "$QA" "2026-12-24T03:11:00Z" 10 5 100 0 0 0.030
{
  printf '%s\tspawn\trd-infra\trd-infra\tT900\t%s\n' "$(iso2epoch 2026-12-24T03:00:00Z)" "$REPO_PHYS"
  printf '%s\tspawn\tqa\tqa\tT901\t%s\n' "$(iso2epoch 2026-12-24T03:10:00Z)" "$REPO_PHYS"
} > "$SESS/.ledger"

URC=0; UOUT=""; UERR=""; RUN_REPO="$REPO"
run_usage_env() { # <state_root> <warn_cost|__unset__> <args...>
  local st="$1" wc="$2"; shift 2
  local of ef
  of="$(mktemp)"; ef="$(mktemp)"
  if [ "$wc" = "__unset__" ]; then
    ( cd "$RUN_REPO" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_USAGE_WARN_COST NAO_FLEET="$R" NAO_FLEET_META_DIR="$st" \
        bash "$FLEET" "$@" ) >"$of" 2>"$ef"
  else
    ( cd "$RUN_REPO" && env "${T4_NAO_UNSET_ARGS[@]}" NAO_USAGE_WARN_COST="$wc" NAO_FLEET="$R" NAO_FLEET_META_DIR="$st" \
        bash "$FLEET" "$@" ) >"$of" 2>"$ef"
  fi
  URC=$?; UOUT="$(cat "$of")"; UERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}
run_usage() { run_usage_env "$STATE" __unset__ "$@"; }
err_lines() { printf '%s\n' "$1" | grep -c . || true; }

# ============================================================ AC3 前置：空历史（无文件 ⇒ 提示 + rc=0）
run_usage usage --history
t4_assert_eq "0" "$URC" "AC3 无历史文件 ⇒ rc=0"
t4_assert_contains "$UOUT" "暂无历史记录" "AC3 无历史文件 ⇒ 提示「暂无历史记录」"
t4_assert_eq "" "$UERR" "AC3 无历史文件 ⇒ stderr 空"

# ============================================================ AC2 三态：超阈 / 未超 / 非法
run_usage usage T900
t4_assert_eq "0" "$URC" "AC2 基准 usage T900 rc=0"
BASE_OUT="$UOUT"
t4_assert_eq "" "$UERR" "AC2 基准（未设阈值）stderr 空"

run_usage_env "$STATE" 0.005 usage T900
t4_assert_eq "0" "$URC" "AC2 超阈 ⇒ rc=0（不变）"
t4_assert_eq "$BASE_OUT" "$UOUT" "AC2 超阈 ⇒ stdout 正常输出与基准逐字一致"
t4_assert_eq "1" "$(err_lines "$UERR")" "AC2 超阈 ⇒ stderr 恰 1 行告警"
t4_assert_contains "$UERR" "NAO_USAGE_WARN_COST" "AC2 告警点名阈值环境变量"
t4_assert_contains "$UERR" "0.005" "AC2 告警含阈值"
t4_assert_contains "$UERR" "0.020000" "AC2 告警含合计 cost"

run_usage_env "$STATE" 1.0 usage T900
t4_assert_eq "0" "$URC" "AC2 未超阈 ⇒ rc=0"
t4_assert_eq "" "$UERR" "AC2 未超阈 ⇒ 无告警（stderr 空）"
t4_assert_eq "$BASE_OUT" "$UOUT" "AC2 未超阈 ⇒ stdout 与基准一致"

run_usage_env "$STATE" 0.02 usage T900
t4_assert_eq "0" "$URC" "AC2 等于阈值 ⇒ rc=0"
t4_assert_eq "" "$UERR" "AC2 严格大于才告警：等于阈值无告警"

run_usage_env "$STATE" abc usage T900
t4_assert_eq "2" "$URC" "AC2 非法阈值 abc ⇒ rc=2"
t4_assert_contains "$UERR" "NAO_USAGE_WARN_COST" "AC2 非法阈值点名变量"
t4_assert_eq "" "$UOUT" "AC2 非法阈值 stdout 空"

run_usage_env "$STATE" -1 usage T900
t4_assert_eq "2" "$URC" "AC2 负阈值 -1 ⇒ rc=2"
t4_assert_contains "$UERR" "NAO_USAGE_WARN_COST" "AC2 负阈值报错点名变量"
t4_assert_eq "" "$UOUT" "AC2 负阈值 stdout 空"

# ============================================================ AC1 --write 产物 + 幂等
RUN_REPO="$REPO"
run_usage usage T900 --write
t4_assert_eq "0" "$URC" "AC1 usage T900 --write rc=0"
MD_FILE="$REPO/.nao-fleet/tasks/T900-demo/token-usage.md"
JSON_FILE="$REPO/.nao-fleet/tasks/T900-demo/token-usage.json"
t4_assert_file "$MD_FILE" "AC1 --write 生成 token-usage.md"
t4_assert_file "$JSON_FILE" "AC1 --write 生成 token-usage.json"
t4_assert_contains "$(cat "$MD_FILE")" "| **合计** | 2 | 150 | 30 | 1500 | 5 | 7 | 0.020000 |" \
  "AC1 token-usage.md 合计行同口径"
t4_assert_contains "$UOUT" "已写入：$MD_FILE" "AC1 stdout 点名 md 写入路径"
t4_assert_contains "$UOUT" "已写入：$JSON_FILE" "AC1 stdout 点名 json 写入路径"

run_usage usage T900 --json
t4_assert_eq "0" "$URC" "AC1 usage T900 --json rc=0"
printf '%s\n' "$UOUT" > "$LAB/json-stdout.json"
t4_assert_eq "" "$(cmp -s "$LAB/json-stdout.json" "$JSON_FILE" || echo DIFF)" \
  "AC1 token-usage.json 与 --json stdout 同源逐字节一致"
JSON_SUM="$(node -e '
  const fs = require("node:fs");
  const j = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
  console.log("schema=" + j.schema + " task=" + j.task + " calls=" + j.total.calls + " cost=" + j.total.cost.toFixed(6) + " roles=" + j.roles.map((r) => r.role).join(","));
' "$JSON_FILE" 2>&1)"; JRC=$?
t4_assert_eq "0" "$JRC" "AC1 token-usage.json 合法 JSON（node JSON.parse 成功）"
t4_assert_eq "schema=1 task=T900 calls=2 cost=0.020000 roles=rd-infra" "$JSON_SUM" \
  "AC1 token-usage.json 含任务号/口径/分角色/合计且数值精确"

MD5_MD="$(md5sum "$MD_FILE" | awk '{print $1}')"
MD5_JSON="$(md5sum "$JSON_FILE" | awk '{print $1}')"
touch -t 202601010000 "$MD_FILE" "$JSON_FILE" 2>/dev/null || true
MT_MD="$(stat -c %Y "$MD_FILE" 2>/dev/null || stat -f %m "$MD_FILE")"
MT_JSON="$(stat -c %Y "$JSON_FILE" 2>/dev/null || stat -f %m "$JSON_FILE")"
run_usage usage T900 --write
t4_assert_eq "0" "$URC" "AC1 --write 第二次 rc=0"
t4_assert_eq "$MD5_MD" "$(md5sum "$MD_FILE" | awk '{print $1}')" "AC1 token-usage.md 内容不变（md5 相同）"
t4_assert_eq "$MD5_JSON" "$(md5sum "$JSON_FILE" | awk '{print $1}')" "AC1 token-usage.json 内容不变（md5 相同）"
t4_assert_eq "$MT_MD" "$(stat -c %Y "$MD_FILE" 2>/dev/null || stat -f %m "$MD_FILE")" \
  "AC1 token-usage.md 内容不变不重写（mtime 相同）"
t4_assert_eq "$MT_JSON" "$(stat -c %Y "$JSON_FILE" 2>/dev/null || stat -f %m "$JSON_FILE")" \
  "AC1 token-usage.json 内容不变不重写（mtime 相同）"
t4_assert_eq "1" "$(grep -c '^# 任务 token 用量' "$MD_FILE" || true)" "AC1 重跑不产生重复条目"

# T901 落盘用于历史汇总
run_usage usage T901 --write
t4_assert_eq "0" "$URC" "AC1 T901 --write rc=0"
t4_assert_file "$REPO/.nao-fleet/tasks/T901-demo/token-usage.json" "AC1 T901 token-usage.json 已生成"

# ============================================================ AC3 历史汇总
run_usage usage --history
t4_assert_eq "0" "$URC" "AC3 usage --history rc=0"
t4_assert_contains "$UOUT" "T900" "AC3 历史输出含 T900 行"
t4_assert_contains "$UOUT" "T901" "AC3 历史输出含 T901 行"
t4_assert_contains "$UOUT" "0.020000" "AC3 历史输出含 T900 cost"
t4_assert_contains "$UOUT" "0.030000" "AC3 历史输出含 T901 cost"
t4_assert_contains "$UOUT" "合计" "AC3 历史输出含合计行"
t4_assert_contains "$UOUT" "0.050000" "AC3 合计 cost = 0.050000"
t4_assert_contains "$UOUT" "3" "AC3 合计 calls = 3"
t4_assert_eq "" "$UERR" "AC3 历史正常输出 stderr 空"

run_usage usage --history --json
t4_assert_eq "0" "$URC" "AC3 usage --history --json rc=0"
H_SUM="$(printf '%s' "$UOUT" | node -e '
  const fs = require("node:fs");
  const j = JSON.parse(fs.readFileSync(0, "utf8"));
  const m = Object.fromEntries(j.tasks.map((t) => [t.task, t.calls + "/" + t.cost.toFixed(6)]));
  console.log("schema=" + j.schema + " n=" + j.tasks.length + " T900=" + m.T900 + " T901=" + m.T901 + " total=" + j.total.calls + "/" + j.total.cost.toFixed(6));
' 2>&1)"; HRC=$?
t4_assert_eq "0" "$HRC" "AC3 --history --json 合法 JSON"
t4_assert_eq "schema=1 n=2 T900=2/0.020000 T901=1/0.030000 total=3/0.050000" "$H_SUM" \
  "AC3 --history --json 每任务行 + 合计精确"

# 预算告警同样作用于历史合计
run_usage_env "$STATE" 0.001 usage --history
t4_assert_eq "0" "$URC" "AC2 历史超阈 ⇒ rc=0"
t4_assert_eq "1" "$(err_lines "$UERR")" "AC2 历史超阈 ⇒ stderr 恰 1 行告警"
t4_assert_contains "$UERR" "0.050000" "AC2 历史告警含合计 cost"

# 坏 JSON / 缺字段 ⇒ 点名文件 + rc=1（三段证据）
BAD_DIR="$REPO/.nao-fleet/tasks/T902-bad"
BAD_FILE="$BAD_DIR/token-usage.json"
mkdir -p "$BAD_DIR"
printf '{not-valid-json\n' > "$BAD_FILE"
run_usage usage --history
t4_assert_eq "1" "$URC" "AC3 坏 JSON ⇒ rc=1"
t4_assert_contains "$UERR" "$BAD_FILE" "AC3 坏 JSON 报错点名文件"
t4_assert_eq "" "$UOUT" "AC3 坏 JSON 不输出伪造汇总（stdout 空）"

printf '{"schema":1,"task":"T902"}\n' > "$BAD_FILE"
run_usage usage --history
t4_assert_eq "1" "$URC" "AC3 缺字段 total ⇒ rc=1"
t4_assert_contains "$UERR" "$BAD_FILE" "AC3 缺字段报错点名文件"
t4_assert_contains "$UERR" "total" "AC3 缺字段说明缺什么"
t4_assert_eq "" "$UOUT" "AC3 缺字段 stdout 空"

rm -rf "$BAD_DIR"
run_usage usage --history
t4_assert_eq "0" "$URC" "AC3 移除坏文件后复绿 rc=0（三段证据）"
t4_assert_contains "$UOUT" "0.050000" "AC3 复绿后合计与主路径一致"

# ============================================================ AC4 文档接入 / AC5 帮助
PM_CK="$R/.agents/checklists/pm.md"
PM_OPS="$R/.agents/skills/pm-operations.md"
DOC_RT="$R/apps/document/content/advanced/05-task-runtime.md"
t4_assert_contains "$(cat "$PM_CK")" "usage <编号> --write" "AC4 pm.md 含 usage <编号> --write 条目"
t4_assert_contains "$(sed -n '/^## 收尾核对/,/^## /p' "$PM_CK")" "usage <编号> --write" \
  "AC4 该条目位于收尾核对段（两通道中立）"
t4_assert_contains "$(sed -n '/^## 收尾核对/,/^## /p' "$PM_CK")" "完整 2 项" \
  "AC4 收尾核对段头声明确已同步（G1 计数不破）"
t4_assert_contains "$(sed -n '/^## 五、交付归档/,/^## /p' "$PM_OPS")" "usage <编号> --write" \
  "AC4 pm-operations.md §五 含 usage 指针"
t4_assert_contains "$(cat "$R/README.md")" "usage --history" "AC4 README 同步 --history"
t4_assert_contains "$(cat "$R/README.md")" "NAO_USAGE_WARN_COST" "AC4 README 同步 NAO_USAGE_WARN_COST"
t4_assert_contains "$(cat "$DOC_RT")" "--history" "AC4 文档站 05-task-runtime 同步 --history"
t4_assert_contains "$(cat "$DOC_RT")" "NAO_USAGE_WARN_COST" "AC4 文档站 05-task-runtime 同步 NAO_USAGE_WARN_COST"
t4_assert_contains "$(cat "$DOC_RT")" "token-usage.json" "AC4 文档站同步 --write 落 token-usage.json"

HELP_US="$( cd "$R" && env "${T4_NAO_UNSET_ARGS[@]}" -u NAO_USAGE_WARN_COST NAO_FLEET="$R" bash "$FLEET" usage -h 2>&1 )"; HRC2=$?
t4_assert_eq "0" "$HRC2" "AC5 usage -h rc=0"
t4_assert_contains "$HELP_US" "--history" "AC5 usage -h 说明 --history"
t4_assert_contains "$HELP_US" "NAO_USAGE_WARN_COST" "AC5 usage -h 说明 NAO_USAGE_WARN_COST"
t4_assert_contains "$HELP_US" "token-usage.json" "AC5 usage -h 说明 --write 落 token-usage.json"

t4_exit
