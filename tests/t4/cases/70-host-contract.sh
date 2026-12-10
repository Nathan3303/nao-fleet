#!/usr/bin/env bash
# 用例 70 —— T636（Issue #386）宿主契约：hosts.yaml 解析 + spawn 命令逐字节等价
#
# 判据（PRD AC1 / AC7 / AC10）：
#   ① hosts.yaml 存在且可解析；host_default=pi；host_caps 能力位正确
#   ② host_spawn_cmd(pi) 输出 == T636 之前 ensure.sh 内联拼出的字符串（无 model / 有 model+trust 两态）
#   ③ 静态面：ensure.sh 零 `exec pi`；host-pi.sh 恰 1 处
#   ④ 非法 hosts.yaml（缺 default / 枚举越界）⇒ rc≠0，报错点名文件与原因
#
# 夹具：只 source host.sh + host-pi.sh（不 source core / 不调后端 / 不 exec pi / 零网络）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

HOSTS="$T4_ROOT/.agents/hosts.yaml"
HOST_SH="$T4_ROOT/.agents/scripts/fleet/lib/host.sh"
HOST_PI="$T4_ROOT/.agents/scripts/fleet/lib/host-pi.sh"
ENSURE="$T4_ROOT/.agents/scripts/fleet/lib/ensure.sh"

t4_assert_file "$HOSTS" "前置：hosts.yaml 存在"
t4_assert_file "$HOST_SH" "前置：host.sh 存在"
t4_assert_file "$HOST_PI" "前置：host-pi.sh 存在"

# 只加两个适配层模块（host.sh 仅依赖 SKILLS_DIR；host-pi.sh 源期无依赖）
run_host() {
  SKILLS_DIR="$T4_ROOT" bash -c '
    set -u
    source "$1" || exit 9
    source "$2" || exit 9
    host_manifest_load || exit 9
    shift 2
    "$@"
  ' _ "$HOST_SH" "$HOST_PI" "$@"
}

# ============================================================ ① 解析与能力位
t4_assert_eq "pi" "$(run_host host_default)" "① host_default=pi"
t4_assert_eq "native" "$(run_host host_system_prompt_mode pi)" "① system_prompt=native"
CAPS="$(run_host host_caps pi)"
t4_assert_contains "$CAPS" $'cap\tkind\tpi' "① host_caps 含 kind=pi"
t4_assert_contains "$CAPS" $'cap\tbinary\tpi' "① host_caps 含 binary=pi"
t4_assert_contains "$CAPS" $'cap\tintegration\tpi' "① host_caps 含 integration=pi"
t4_assert_contains "$CAPS" $'cap\thook_authority\ttrue' "① host_caps 含 hook_authority=true"

# ============================================================ ② spawn 命令逐字节 golden
# 顺序契约：name → [--approve] → [--model] → --append-system-prompt → --session-dir
WANT1="cd $(printf %q /work/repo) && export CODEGRAPH_TELEMETRY=0 && exec pi --name $(printf %q rd-fe) --append-system-prompt $(printf %q /tmp/prompt.md) --session-dir $(printf %q /tmp/sessions)"
GOT1="$(run_host host_spawn_cmd pi rd-fe card "" /work/repo rd-fe /tmp/prompt.md /tmp/sessions false)"
t4_assert_eq "$WANT1" "$GOT1" "② 无 model / 无 trust：spawn 命令逐字节一致"

WANT2="cd $(printf %q /work/repo) && export CODEGRAPH_TELEMETRY=0 && exec pi --name $(printf %q rd-be) --approve --model $(printf %q gpt-x) --append-system-prompt $(printf %q /tmp/p.md) --session-dir $(printf %q /tmp/s)"
GOT2="$(run_host host_spawn_cmd pi rd-be card gpt-x /work/repo rd-be /tmp/p.md /tmp/s true)"
t4_assert_eq "$WANT2" "$GOT2" "② model + trust：spawn 命令逐字节一致（参数顺序不变）"

# ============================================================ ③ 静态面
t4_assert_eq "0" "$(grep -cF 'exec pi' "$ENSURE")" "③ ensure.sh 不再内联 exec pi"
t4_assert_eq "1" "$(grep -cF 'exec pi' "$HOST_PI")" "③ host-pi.sh 恰 1 处 exec pi"

# ============================================================ ④ 非法清单 fail loud
LAB="$T4_CACHE_DIR/lab70-$$"
mkdir -p "$LAB/.agents" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

printf 'version: 1\nhosts:\n  pi:\n    kind: pi\n    binary: pi\n    system_prompt: native\n' > "$LAB/.agents/hosts.yaml"
ERR="$(SKILLS_DIR="$LAB" bash -c 'source "$1"; source "$2"; host_manifest_load' _ "$HOST_SH" "$HOST_PI" 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "④ 缺 default ⇒ rc≠0"
t4_assert_contains "$ERR" "default" "④ 缺 default 点名原因"
t4_assert_contains "$ERR" "hosts.yaml" "④ 报错含文件名"

printf 'version: 1\ndefault: pi\nhosts:\n  pi:\n    kind: pi\n    binary: pi\n    system_prompt: bogus\n' > "$LAB/.agents/hosts.yaml"
ERR="$(SKILLS_DIR="$LAB" bash -c 'source "$1"; source "$2"; host_manifest_load' _ "$HOST_SH" "$HOST_PI" 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "④ system_prompt 枚举越界 ⇒ rc≠0"
t4_assert_contains "$ERR" "system_prompt 非法" "④ 枚举越界点名字段"

t4_exit
