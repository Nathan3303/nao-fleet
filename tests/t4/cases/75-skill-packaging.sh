#!/usr/bin/env bash
# 用例 75 —— P4（pi-only）知识层 SKILL 化：协议入口 + 角色卡分层 + 首条读卡降级
#
# 判据：
#   ① 协议 SKILL 存在、frontmatter 合法、已登记 package.json pi.skills（恰 1 次）
#   ② SKILL 只做路由：引用角色卡 / 流程 / 邮箱 / 清单，不复制正文
#   ③ `nao-role-prompt.sh <role>` 输出卡路径 + 角色 + 卡版本 + 不变量；未知角色 fail loud
#   ④ 角色卡仍在 prompts（未迁成 skill），ensure 仍以 --append-system-prompt 注入
#   ⑤ 宿主接入指南存在，且非 pi 条目明确标「待验证」
#
# 夹具：纯文件系统；不建会话、不调后端、零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

SKILL="$T4_ROOT/.agents/skills/nao-fleet-protocol/SKILL.md"
RP="$T4_ROOT/.agents/scripts/nao-role-prompt.sh"
GUIDE="$T4_ROOT/docs/T640-skill-packaging/host-integration.md"
t4_assert_file "$SKILL" "① 协议 SKILL 存在"
t4_assert_file "$RP" "③ role-prompt 脚本存在"
t4_assert_file "$GUIDE" "⑤ 宿主接入指南存在"

t4_assert_contains "$(cat "$SKILL")" "name: nao-fleet-protocol" "① frontmatter name"
DESC="$(sed -n 's/^description:[[:space:]]*//p' "$SKILL" | head -1)"
t4_assert_ne "" "$DESC" "① frontmatter description 非空"

REG="$(node -e '
const fs=require("fs");const p=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
const s="./.agents/skills/nao-fleet-protocol/SKILL.md";
console.log((p.pi&&Array.isArray(p.pi.skills)?p.pi.skills:[]).filter(x=>x===s).length);
' "$T4_ROOT/package.json" 2>/dev/null || true)"
t4_assert_eq "1" "$REG" "① 协议 SKILL 在 package.json pi.skills 恰登记 1 次"

for ref in '@.agents/skills/pm-operations.md' '@.agents/skills/github-flow.md' \
           '@.agents/common/mailbox-protocol.md' '@.agents/prompts/' '@.agents/roles.yaml'; do
  t4_assert_contains "$(cat "$SKILL")" "$ref" "② SKILL 路由引用 $ref"
done
t4_assert_eq "0" "$(grep -c '^## 一、' "$SKILL" || true)" "② SKILL 不复制 PRD 正文"

OUT="$(NAO_FLEET="$T4_ROOT" bash "$RP" qa 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "③ role-prompt qa rc=0"
t4_assert_contains "$OUT" "Read this role card" "③ 首条读卡消息有指令"
t4_assert_contains "$OUT" "test-engineer.md" "③ 输出卡路径"
t4_assert_contains "$OUT" "Role: qa" "③ 输出角色"
t4_assert_contains "$OUT" "card version:" "③ 输出卡版本"
t4_assert_contains "$OUT" "回执必须经协议通道" "③ 输出不变量"

NAO_FLEET="$T4_ROOT" bash "$RP" nope >/dev/null 2>&1; RC=$?
t4_assert_ne "0" "$RC" "③ 未知角色 fail loud"

t4_assert_eq "1" "$(grep -cF -- '--append-system-prompt' "$T4_ROOT/.agents/scripts/fleet/lib/host-pi.sh" || true)" \
  "④ host-pi 仍以 --append-system-prompt 注入角色卡"
t4_assert_eq "0" "$(grep -c '^name: test-engineer\|^name: product-manager' "$T4_ROOT/.agents/skills"/*/SKILL.md 2>/dev/null | grep -c '[1-9]' || true)" \
  "④ 角色卡未迁成 skill（skills 下无角色名）"

t4_assert_contains "$(cat "$GUIDE")" "pi" "⑤ 指南含 pi"
t4_assert_contains "$(cat "$GUIDE")" "待验证" "⑤ 指南含「待验证」"
for h in claude codex opencode commandcode; do
  t4_assert_contains "$(cat "$GUIDE")" "$h" "⑤ 指南列出 $h"
done

t4_exit
