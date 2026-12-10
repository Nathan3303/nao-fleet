#!/usr/bin/env bash
# =============================================================================
# nao-mail.sh — 宿主无关的文件邮箱（P1 · Issue #390）
#
# 定位：没有结构化回执能力的宿主（hosts.yaml: structured_reply=none）用它做回执基线。
#   pi 仍走 intercom 快路径；本工具**不依赖任何插件、不联网**。
#
# 明确不承诺：唤醒（wake）、ask 线程、取消、跨机。PM 必须按任务边界轮询。
#
# 路径：${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/mailbox/<repo-key>/<role>/
# 信封：id / from / to / type / reply_to / deadline / created_at / summary / body
# 类型：task | question | reply | receipt | notice
#
# 用法见 `nao-mail.sh -h`。
# =============================================================================
set -uo pipefail

MAIL_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=fleet/lib/core.sh
source "$MAIL_SCRIPT_DIR/fleet/lib/core.sh"

MAIL_ROOT="${FLEET_STATE_ROOT}/mailbox"
MAIL_TYPES="task question reply receipt notice"
MAIL_NAME_RE='^[a-z0-9][a-z0-9_-]{0,31}$'
MAIL_ID_RE='^[0-9]{10,}-[0-9]+-[0-9]+$'

mail_udie() { printf '[nao-mail] %s\n' "${1:-用法错误}" >&2; exit 2; }
mail_fail() { printf '[nao-mail] %s\n' "${1:-失败}" >&2; exit 1; }

mail_usage() {
  cat <<'EOF'
nao-mail.sh — 宿主无关的文件邮箱（P1 基线；无唤醒、需轮询）

用法
  nao-mail.sh send <to> --from <role> --type <类型> --summary <摘要>
                       [--body <正文> | --body-file <路径>] [--reply-to <id>]
                       [--deadline <epoch|ISO>] [--repo <key>]
  nao-mail.sh list [--role <role>] [--repo <key>] [--unread] [--json]
  nao-mail.sh read <id> --role <role> [--repo <key>]
  nao-mail.sh ack <id> --role <role> [--repo <key>]
  nao-mail.sh purge [--days N] [--role <role>] [--repo <key>]
  nao-mail.sh root

类型
  task | question | reply | receipt | notice

边界
  无唤醒；PM 按任务边界轮询 list。跨机不可用；邮箱落状态根，不写业务仓。
EOF
}

mail_repo_key() {  # [dir] → 稳定 repo-key（git 仓名；非 git 目录用目录名）
  local d="${1:-$PWD}" k=""
  k="$(cd "$d" 2>/dev/null && git rev-parse --show-toplevel 2>/dev/null)" || k="$d"
  k="$(basename "${k:-$d}")"
  k="$(printf '%s' "$k" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9_-]+/-/g; s/^-+//; s/-+$//')"
  printf '%s\n' "${k:-repo}"
}

mail_name_ok() { [[ "${1-}" =~ $MAIL_NAME_RE ]]; }
mail_id_ok() { [[ "${1-}" =~ $MAIL_ID_RE ]]; }

mail_role_dir() {  # <repo> <role>
  printf '%s/%s/%s\n' "$MAIL_ROOT" "$1" "$2"
}

mail_send() {  # <to> <from> <type> <summary> <body> <reply_to> <deadline> <repo>
  local to="${1-}" from="${2-}" type="${3-}" summary="${4-}" body="${5-}" reply="${6-}" deadline="${7-}" repo="${8-}"
  mail_name_ok "$to" || mail_udie "to 非法: $to（允许 ^[a-z0-9][a-z0-9_-]{0,31}$）"
  mail_name_ok "$from" || mail_udie "--from 非法: $from"
  mail_name_ok "$repo" || mail_udie "--repo 非法: $repo"
  [[ " $MAIL_TYPES " == *" $type "* ]] || mail_udie "--type 非法: $type（允许: $MAIL_TYPES）"
  [[ -n "$summary" ]] || mail_udie "缺少 --summary（≤200 字）"
  (( ${#summary} <= 200 )) || mail_udie "--summary 超过 200 字（详情放 --body 或 body-file）"
  [[ "$summary" == *$'\n'* ]] && mail_udie "--summary 不得含换行"
  if [[ -n "$reply" ]]; then mail_id_ok "$reply" || mail_udie "--reply-to 非法: $reply"; fi

  local dir id created json tmp
  dir="$(mail_role_dir "$repo" "$to")"
  mkdir -p "$dir" || mail_fail "无法创建邮箱目录: $dir"
  id="$(date +%s%N)-$$-$RANDOM"
  created="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  command -v node >/dev/null 2>&1 || mail_fail "需要 node（生成/解析 JSON）"
  json="$(node -e '
const a = process.argv.slice(1);
process.stdout.write(JSON.stringify({
  id: a[0], from: a[1], to: a[2], type: a[3],
  reply_to: a[4] || null, deadline: a[5] || null,
  created_at: a[6], summary: a[7], body: a[8]
}));
' "$id" "$from" "$to" "$type" "$reply" "$deadline" "$created" "$summary" "$body")" \
    || mail_fail "生成信封失败（node）"

  tmp="$dir/.tmp.$$.$RANDOM"
  printf '%s\n' "$json" > "$tmp" || mail_fail "写入临时文件失败: $tmp"
  mv -f "$tmp" "$dir/$id.json" || { rm -f "$tmp"; mail_fail "原子落盘失败: $dir/$id.json"; }
  printf '%s\n' "$id"
}

mail_list() {  # <repo> <role|ALL> <unread:0|1> <json:0|1>
  local repo="${1-}" role="${2:-ALL}" unread="${3:-0}" json="${4:-0}"
  mail_name_ok "$repo" || mail_udie "--repo 非法: $repo"
  [[ "$role" == "ALL" ]] || mail_name_ok "$role" || mail_udie "--role 非法: $role"
  command -v node >/dev/null 2>&1 || mail_fail "需要 node（解析 JSON）"
  node -e '
const fs = require("fs"), path = require("path");
const [root, repo, role, unread, jsonOut] = process.argv.slice(1);
const out = [];
let roles = [];
if (role && role !== "ALL") roles = [role];
else { try { roles = fs.readdirSync(path.join(root, repo)); } catch (e) { roles = []; } }
for (const r of roles) {
  const dir = path.join(root, repo, r);
  let files = [];
  try { files = fs.readdirSync(dir); } catch (e) { continue; }
  for (const f of files) {
    if (!f.endsWith(".json") || f.startsWith(".")) continue;
    const id = f.slice(0, -5);
    if (unread === "1" && fs.existsSync(path.join(dir, id + ".ack"))) continue;
    try {
      const e = JSON.parse(fs.readFileSync(path.join(dir, f), "utf8"));
      out.push(Object.assign({}, e, { _path: path.join(dir, f) }));
    } catch (e) { /* 跳过损坏文件（不静默改数据） */ }
  }
}
out.sort((a, b) => String(a.created_at).localeCompare(String(b.created_at)) || String(a.id).localeCompare(String(b.id)));
if (jsonOut === "1") process.stdout.write(JSON.stringify(out) + "\n");
else for (const e of out) console.log([e.id, e.created_at, e.from, e.to, e.type, e.reply_to || "-", e.summary, e._path].join("\t"));
' "$MAIL_ROOT" "$repo" "$role" "$unread" "$json"
}

mail_locate() {  # <repo> <role> <id> → 文件路径（不存在 ⇒ 空）
  local repo="${1-}" role="${2-}" id="${3-}"
  mail_name_ok "$repo" || mail_udie "--repo 非法: $repo"
  mail_name_ok "$role" || mail_udie "--role 必填且合法: $role"
  mail_id_ok "$id" || mail_udie "id 非法: $id"
  local f
  f="$(mail_role_dir "$repo" "$role")/$id.json"
  [[ -f "$f" ]] || { printf '' ; return 0; }
  printf '%s\n' "$f"
}

mail_read() {  # <repo> <role> <id>
  local f
  f="$(mail_locate "$1" "$2" "$3")"
  [[ -n "$f" ]] || mail_fail "未找到消息: $3（role=$2 repo=$1）"
  cat "$f"
}

mail_ack() {  # <repo> <role> <id>
  local f
  f="$(mail_locate "$1" "$2" "$3")"
  [[ -n "$f" ]] || mail_fail "未找到消息: $3（role=$2 repo=$1）"
  local ack="${f%.json}.ack" tmp
  if [[ -f "$ack" ]]; then printf 'acked\t%s\n' "$3"; return 0; fi
  tmp="$(dirname "$f")/.tmp.ack.$$.$RANDOM"
  printf '{"id":"%s","acked_at":"%s"}\n' "$3" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$tmp" \
    || mail_fail "写入 ack 临时文件失败: $tmp"
  mv -f "$tmp" "$ack" || { rm -f "$tmp"; mail_fail "ack 落盘失败: $ack"; }
  printf 'acked\t%s\n' "$3"
}

mail_purge() {  # <repo> <role|ALL> <days>
  local repo="${1-}" role="${2:-ALL}" days="${3:-7}"
  mail_name_ok "$repo" || mail_udie "--repo 非法: $repo"
  [[ "$role" == "ALL" ]] || mail_name_ok "$role" || mail_udie "--role 非法: $role"
  [[ "$days" =~ ^[0-9]+$ ]] || mail_udie "--days 须为非负整数: $days"
  local base="$MAIL_ROOT/$repo"
  [[ -d "$base" ]] || { printf 'purged\t0\n'; return 0; }
  [[ "$role" == "ALL" ]] || base="$base/$role"
  [[ -d "$base" ]] || { printf 'purged\t0\n'; return 0; }
  local before after n
  before="$(find "$base" -type f \( -name '*.json' -o -name '*.ack' \) 2>/dev/null | wc -l | tr -d ' ')"
  if (( days == 0 )); then
    find "$base" -type f \( -name '*.json' -o -name '*.ack' \) -delete 2>/dev/null || true
  else
    find "$base" -type f \( -name '*.json' -o -name '*.ack' \) -mtime "+$days" -delete 2>/dev/null || true
  fi
  after="$(find "$base" -type f \( -name '*.json' -o -name '*.ack' \) 2>/dev/null | wc -l | tr -d ' ')"
  n=$(( before - after ))
  printf 'purged\t%s\n' "$n"
}

cmd_mail() {
  local sub="${1:-}" to="" id="" from="" type="" summary="" body="" body_file="" reply="" deadline="" repo="" role="" days="7" unread=0 json=0
  [[ -n "$sub" ]] || { mail_usage >&2; exit 2; }
  shift || true
  case "$sub" in
    -h|--help|help) mail_usage; exit 0 ;;
    send|list|read|ack|purge|root) ;;
    *) mail_udie "未知子命令: $sub（send/list/read/ack/purge/root）" ;;
  esac

  while (( $# > 0 )); do
    case "$1" in
      -h|--help) mail_usage; exit 0 ;;
      --from) from="${2:-}"; shift 2 ;;
      --type) type="${2:-}"; shift 2 ;;
      --summary) summary="${2:-}"; shift 2 ;;
      --body) body="${2:-}"; shift 2 ;;
      --body-file) body_file="${2:-}"; shift 2 ;;
      --reply-to) reply="${2:-}"; shift 2 ;;
      --deadline) deadline="${2:-}"; shift 2 ;;
      --repo) repo="${2:-}"; shift 2 ;;
      --role) role="${2:-}"; shift 2 ;;
      --days) days="${2:-}"; shift 2 ;;
      --unread) unread=1; shift ;;
      --json) json=1; shift ;;
      -*) mail_udie "未知选项: $1" ;;
      *)
        if [[ "$sub" == "send" && -z "$to" ]]; then to="$1"
        elif [[ ( "$sub" == "read" || "$sub" == "ack" ) && -z "$id" ]]; then id="$1"
        else mail_udie "多余参数: $1"
        fi
        shift ;;
    esac
  done

  repo="${repo:-$(mail_repo_key "$PWD")}"

  case "$sub" in
    root) printf '%s\n' "$MAIL_ROOT" ;;
    send)
      [[ -n "$to" ]] || mail_udie "send 需要 <to>"
      [[ -n "$from" ]] || mail_udie "send 需要 --from <role>"
      [[ -n "$type" ]] || mail_udie "send 需要 --type"
      [[ -n "$summary" ]] || mail_udie "send 需要 --summary"
      [[ -z "$body_file" || -z "$body" ]] || mail_udie "--body 与 --body-file 不可同用"
      if [[ -n "$body_file" ]]; then
        [[ -f "$body_file" ]] || mail_udie "--body-file 不存在: $body_file"
        body="$(cat "$body_file")"
      fi
      mail_send "$to" "$from" "$type" "$summary" "$body" "$reply" "$deadline" "$repo"
      ;;
    list) mail_list "$repo" "${role:-ALL}" "$unread" "$json" ;;
    read)
      [[ -n "$id" ]] || mail_udie "read 需要 <id>"
      [[ -n "$role" ]] || mail_udie "read 需要 --role"
      mail_read "$repo" "$role" "$id"
      ;;
    ack)
      [[ -n "$id" ]] || mail_udie "ack 需要 <id>"
      [[ -n "$role" ]] || mail_udie "ack 需要 --role"
      mail_ack "$repo" "$role" "$id"
      ;;
    purge) mail_purge "$repo" "${role:-ALL}" "$days" ;;
  esac
}

cmd_mail "$@"
