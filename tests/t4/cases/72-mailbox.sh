#!/usr/bin/env bash
# 用例 72 —— T637（Issue #390）文件邮箱基线
#
# 判据（PRD AC1–AC10）：
#   ① send → list → read 主路径；信封字段齐
#   ② ack 幂等；list --unread 排除已读
#   ③ repo / role 隔离；空邮箱 rc=0
#   ④ 非法 role / type ⇒ rc=2；不存在的合法 id ⇒ rc=1
#   ⑤ purge --days 只删过期；新鲜保留
#   ⑥ 静态：脚本不依赖 pi-intercom；字段与协议文档一致
#
# 夹具：纯文件系统；邮箱根注入 NAO_FLEET_META_DIR；不建会话、不调后端、零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

MAIL="$T4_ROOT/.agents/scripts/nao-mail.sh"
PROTO="$T4_ROOT/.agents/common/mailbox-protocol.md"
t4_assert_file "$MAIL" "前置：nao-mail.sh 存在"
t4_assert_file "$PROTO" "前置：mailbox-protocol.md 存在"

LAB="$T4_CACHE_DIR/lab72-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }
REPO="$(basename "$LAB" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9_-]+/-/g')"
export NAO_FLEET_META_DIR="$LAB/state"
export NAO_FLEET="$T4_ROOT"
m() { ( cd "$LAB" && bash "$MAIL" "$@" ); }

# ============================================================ ① 空邮箱 + 主路径
OUT="$(m list --role nobody --repo "$REPO")"; RC=$?
t4_assert_eq "0" "$RC" "① 空邮箱 list rc=0"
t4_assert_eq "0" "$(printf '%s\n' "$OUT" | grep -c . || true)" "① 空邮箱 0 行"

OUT="$(m send rd-be --from pm --type task --summary 'T1 实现 X' --body '详情见 docs/T1/prd.md' --repo "$REPO")"; RC=$?
t4_assert_eq "0" "$RC" "① send rc=0"
ID="$(printf '%s\n' "$OUT" | head -1)"
t4_assert_match "$ID" '^[0-9]{10,}-[0-9]+-[0-9]+$' "① send 返回合法 id"

LIST="$(m list --role rd-be --repo "$REPO")"
t4_assert_contains "$LIST" "$ID" "① list 含该 id"
t4_assert_contains "$LIST" "T1 实现 X" "① list 含摘要"
JSON="$(m read "$ID" --role rd-be --repo "$REPO")"
for f in id from to type reply_to deadline created_at summary body; do
  t4_assert_contains "$JSON" "\"$f\":" "① 信封含字段 $f"
done

# ============================================================ ② ack 幂等 + unread
t4_assert_eq "0" "$(m ack "$ID" --role rd-be --repo "$REPO" >/dev/null; echo $?)" "② 首次 ack rc=0"
t4_assert_eq "0" "$(m ack "$ID" --role rd-be --repo "$REPO" >/dev/null; echo $?)" "② 重复 ack 仍 rc=0（幂等）"
UNREAD="$(m list --unread --role rd-be --repo "$REPO")"
t4_assert_eq "0" "$(printf '%s\n' "$UNREAD" | grep -cF "$ID" || true)" "② acked 后 unread 不再列出"
t4_assert_contains "$(m read "$ID" --role rd-be --repo "$REPO")" "$ID" "② acked 后 read 仍可读全文"

# ============================================================ ③ 隔离
m send qa --from pm --type notice --summary 'qa 的私有消息' --repo "$REPO" >/dev/null
t4_assert_eq "0" "$(m list --role rd-be --repo "$REPO" | grep -cF 'qa 的私有消息' || true)" "③ rd-be 看不到 qa 的消息"
t4_assert_contains "$(m list --role qa --repo "$REPO")" "qa 的私有消息" "③ qa 能看到自己的消息"

# ============================================================ ④ 非法输入
set +e
m send '../evil' --from pm --type task --summary x --repo "$REPO" >/dev/null 2>&1; RC=$?
set -e
t4_assert_eq "2" "$RC" "④ 非法 role（路径穿越）⇒ rc=2"
set +e
m send rd-be --from pm --type bogus --summary x --repo "$REPO" >/dev/null 2>&1; RC=$?
set -e
t4_assert_eq "2" "$RC" "④ 非法 type ⇒ rc=2"
set +e
m read 1234567890-1-1 --role rd-be --repo "$REPO" >/dev/null 2>&1; RC=$?
set -e
t4_assert_eq "1" "$RC" "④ 不存在的合法 id ⇒ rc=1"

# ============================================================ ⑤ purge 只删过期
FRESH="$(m send rd-be --from pm --type notice --summary fresh --repo "$REPO" | head -1)"
OLD="$(m send rd-be --from pm --type notice --summary old --repo "$REPO" | head -1)"
OLDF="$LAB/state/nao-fleet/mailbox/$REPO/rd-be/$OLD.json"
touch -d '2 days ago' "$OLDF" 2>/dev/null || t4_bad "夹具：无法改 mtime（$OLDF）"
m purge --days 1 --role rd-be --repo "$REPO" >/dev/null
t4_assert_eq "0" "$([[ -f "$OLDF" ]] && echo 1 || echo 0)" "⑤ 过期消息被清理"
t4_assert_eq "1" "$([[ -f "$LAB/state/nao-fleet/mailbox/$REPO/rd-be/$FRESH.json" ]] && echo 1 || echo 0)" "⑤ 新鲜消息保留"

# ============================================================ ⑥ 静态
t4_assert_eq "0" "$(grep -cF 'pi-intercom' "$MAIL" || true)" "⑥ 脚本不依赖 pi-intercom"
for f in reply_to created_at summary body; do
  t4_assert_contains "$(cat "$PROTO")" "$f" "⑥ 协议文档含字段 $f"
  t4_assert_contains "$(cat "$MAIL")" "$f" "⑥ 脚本含字段 $f"
done

t4_exit
