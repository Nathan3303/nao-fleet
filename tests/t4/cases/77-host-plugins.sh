#!/usr/bin/env bash
# 用例 77 —— T643（Issue #408）插件管理下沉到宿主层
#
# 判据：
#   ① hosts.yaml 能力位：pi 有 capabilities，host_caps 输出；非法值 fail loud
#   ② 插件清单单源：hosts/pi/plugins.tsv 5 行；host_plugin_pkg 按能力返回包名；无此能力 rc≠0
#   ③ host_check_plugins 只分派：pi 的 web 缺失/已装两态提示，未装不算 rc
#   ④ CLI 读清单：plugins list 列出 5 个插件；核心 CLI / check / core 无硬编码 pi 包名
#   ⑤ 文档分轨：通用页无 pi 包名；pi 页仍保留安装命令与 5 个插件
#
# 夹具：纯文件系统 + source host.sh / host-pi.sh；CLI 用假 HOME；零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

TSV="$T4_ROOT/.agents/hosts/pi/plugins.tsv"
HOST_SH="$T4_ROOT/.agents/scripts/fleet/lib/host.sh"
HOST_PI="$T4_ROOT/.agents/scripts/fleet/lib/host-pi.sh"
CORE="$T4_ROOT/.agents/scripts/fleet/lib/core.sh"
CHECK="$T4_ROOT/.agents/scripts/fleet/lib/check.sh"
BIN="$T4_ROOT/bin/nao-skill.js"
t4_assert_file "$TSV" "② 插件清单存在"
t4_assert_file "$HOST_SH" "前置：host.sh"
t4_assert_file "$HOST_PI" "前置：host-pi.sh"

FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT

# ------------------------------------------------------------------ ① 能力位
CAPS="$(SKILLS_DIR="$T4_ROOT" bash -c '
  set -u
  source "$1" || exit 9
  source "$2" || exit 9
  host_manifest_load || exit 9
  host_caps pi
' _ "$HOST_SH" "$HOST_PI" 2>&1)"
t4_assert_contains "$CAPS" $'cap\tcapabilities\tsystem_prompt,structured_reply' "① host_caps 输出 capabilities"
t4_assert_contains "$CAPS" 'approval' "① capabilities 含 approval"

BAD_DIR="$FX/bad"; mkdir -p "$BAD_DIR/.agents"
sed 's/^    capabilities: .*/    capabilities: Bad-Cap/' "$T4_ROOT/.agents/hosts.yaml" > "$BAD_DIR/.agents/hosts.yaml"
OUT="$(SKILLS_DIR="$BAD_DIR" bash -c '
  set -u
  source "$1" || exit 9
  host_manifest_load
' _ "$HOST_SH" 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "① 非法 capabilities rc≠0"
t4_assert_contains "$OUT" "capabilities 非法" "① 非法 capabilities 点名原因"

# ------------------------------------------------------------------ ② 清单与分派
ROWS="$(awk -F'\t' '$1 !~ /^#/ && NF >= 5 { n++ } END { print n+0 }' "$TSV")"
t4_assert_eq "5" "$ROWS" "② 插件清单恰 5 行"
t4_assert_contains "$(cat "$TSV")" $'intercom\tpi-intercom\tstructured_reply\ttrue' "② intercom 标 required"

PKG="$(SKILLS_DIR="$T4_ROOT" bash -c '
  set -u
  source "$1" || exit 9
  source "$2" || exit 9
  host_manifest_load || exit 9
  host_plugin_pkg pi codegraph
' _ "$HOST_SH" "$HOST_PI" 2>&1)"
t4_assert_eq "@sean_pedersen/pi-codegraph" "$PKG" "② host_plugin_pkg codegraph"

SKILLS_DIR="$T4_ROOT" bash -c '
  set -u
  source "$1" || exit 9
  source "$2" || exit 9
  host_manifest_load || exit 9
  host_plugin_pkg pi nope
' _ "$HOST_SH" "$HOST_PI" >/dev/null 2>&1; RC=$?
t4_assert_ne "0" "$RC" "② host_plugin_pkg 无此能力 rc≠0"

# ------------------------------------------------------------------ ③ 插件体检两态
AG="$FX/agent"; mkdir -p "$AG"
printf '{"packages":[]}\n' > "$AG/settings.json"
OUT="$(PI_AGENT_DIR="$AG" SKILLS_DIR="$T4_ROOT" bash -c '
  set -u
  source "$1" || exit 9
  source "$2" || exit 9
  host_manifest_load || exit 9
  host_check_plugins pi
' _ "$HOST_SH" "$HOST_PI" 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "③ 缺插件不改变 rc"
t4_assert_contains "$OUT" "pi-web-access 未装" "③ web 缺失提示包名与安装命令"
printf '{"packages":["npm:pi-web-access"]}\n' > "$AG/settings.json"
OUT="$(PI_AGENT_DIR="$AG" SKILLS_DIR="$T4_ROOT" bash -c '
  set -u
  source "$1" || exit 9
  source "$2" || exit 9
  host_manifest_load || exit 9
  host_check_plugins pi
' _ "$HOST_SH" "$HOST_PI" 2>&1)"
t4_assert_contains "$OUT" "pi-web-access ✓ 已装" "③ web 已装提示"

# ------------------------------------------------------------------ ④ CLI 读清单 + 核心无包名
CLI="$(HOME="$FX" node "$BIN" plugins list 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "④ plugins list rc=0"
for n in intercom ask-me subagents web-access codegraph; do
  t4_assert_contains "$CLI" "$n" "④ plugins list 含 $n"
done
for f in "$BIN" "$CHECK" "$CORE"; do
  t4_assert_eq "0" "$(grep -cE 'pi-intercom|pi-web-access|pi-ask-me|pi-subagents|@sean_pedersen/pi-codegraph' "$f" || true)" \
    "④ $(basename "$f") 不硬编码 pi 插件包名"
done
t4_assert_contains "$(cat "$BIN")" "readPiPlugins" "④ CLI 从清单读取"
t4_assert_contains "$(cat "$CHECK")" "host_check_plugins" "④ check 只分派宿主插件体检"

# ------------------------------------------------------------------ ⑤ 文档分轨
INDEX="$T4_ROOT/apps/document/content/index.md"
HOSTDOC="$T4_ROOT/apps/document/content/host.md"
PIDOC="$T4_ROOT/apps/document/content/plugins.md"
t4_assert_file "$HOSTDOC" "⑤ 通用「宿主与能力」页存在"
t4_assert_contains "$(cat "$HOSTDOC")" "structured_reply" "⑤ 通用页讲能力位"
for f in "$INDEX" "$HOSTDOC"; do
  t4_assert_eq "0" "$(grep -cE 'pi-intercom|pi-web-access|plugins install-all' "$f" || true)" \
    "⑤ $(basename "$f") 不出现 pi 包名/插件命令"
done
t4_assert_contains "$(cat "$PIDOC")" "pi-intercom" "⑤ pi 页仍列出包名"
t4_assert_contains "$(cat "$PIDOC")" "plugins install-all" "⑤ pi 页仍保留安装命令"

t4_exit
