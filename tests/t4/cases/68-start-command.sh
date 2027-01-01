#!/usr/bin/env bash
# 用例 68 —— `start` 一键开工（T634 · Issue #375）
#
# 语义（用户 2026-12-08 定）：① 先 check（rc≠0 打印摘要 + 完整报告并停，零会话、退出码非 0）
#   ② check 绿 ⇒ ensure pm ③ 起完一行下一步提示。固定只起 pm，不接受角色参数。
#
# 断言映射（AC1–AC4）：
#   AC1 check 绿 ⇒ 真调 ensure pm（桩 pi argv 取证 `--name pm`）· 摘要「已拉起 1 个会话」· 下一步提示在位
#   AC2 check 红 ⇒ 零会话（pi 调用数 / pane 数都不变）+ rc≠0 + `start: 前置自检未通过` 摘要 + 报告可见
#   AC3 pm 已在线 ⇒ 第二次 start 不重复起（替身 `--name pm` 仍恰 1 条；输出点名「PM 已在线」）
#   AC4 拒绝角色参数（`start qa` ⇒ rc≠0 + 点名）· 拒绝 ensure 专属 `--card`（解析期 `_need_ensure`）
#
# 夹具纪律：herdr 走 `tests/t4/fixtures/herdr-double`（私有 XDG 根，不碰真 server）+ 桩 pi（只记 argv 后长驻）；
#   被测脚本 = 复制到夹具里的 `.agents/scripts/nao-fleet.sh`（check 读的是这份副本，注入 CRLF 即可造红）。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
source "$T4_ROOT/tests/t4/lib-backend.sh"

BE_NAME="herdr"
LAB="$T4_CACHE_DIR/lab68-$$"
PATH="$T4_ROOT/tests/t4/fixtures/herdr-double:$PATH"; export PATH

FIXTURE_TOP="$(git -C "$T4_CACHE_DIR" rev-parse --show-toplevel 2>/dev/null || true)"
if [ -n "$FIXTURE_TOP" ]; then
  t4_bad "夹具根落在 git 仓内（$FIXTURE_TOP）⇒ 锚根/归属判定会被污染；请把 TMPDIR 指到仓外"
  t4_exit
fi

mkdir -p "$LAB" "$LAB/bin" "$LAB/pi-empty"
cp -r "$T4_ROOT/.agents" "$LAB/.agents" || { t4_bad "夹具复制 .agents 失败"; t4_exit; }
# 当前新布局夹具（T757）：.nao-fleet/task-idx.md 存在 ⇒ start 下一步提示读新台账
mkdir -p "$LAB/.nao-fleet"
cat > "$LAB/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
# pi 桩：只服务 check 的 `pi --version` 探针；替身**不执行** pane run 的命令，
#   ensure 的 argv 取证走替身的 raw 命令落盘口（T4_HERDR_SPAWN_LOG，每行一条命令串）。
cat > "$LAB/bin/pi" <<'SH'
#!/usr/bin/env bash
[ "${1:-}" = "--version" ] && { echo "1.4.0"; exit 0; }
exec sleep 900
SH
chmod +x "$LAB/bin/pi"
SPAWN_LOG="$LAB/spawn.log"; export T4_HERDR_SPAWN_LOG="$SPAWN_LOG"

export PATH="$LAB/bin:$PATH"
export NAO_SKILLS="$LAB" PI_CODING_AGENT_DIR="$LAB/pi-empty"

BE_CACHE_ROOT="$T4_CACHE_DIR"
be_init "$LAB" "lab68" || { t4_bad "be_init 失败（$BE_NAME）"; t4_exit; }
be_ensure_scene || { t4_bad "be_ensure_scene 失败（$BE_NAME）"; t4_exit; }
t4_assert_ne "" "$(be_caller_pane)" "夹具：调用者 pane 已建立（isolated herdr 替身场）"

FLEET="$LAB/.agents/scripts/nao-fleet.sh"
BE_FLEET_SCRIPT="$FLEET"
run_start() { be_run_fleet "$LAB" start "$@"; START_RC="$BE_RC"; START_OUT="$BE_OUT"; START_ERR="$BE_ERR"; }
pi_pm_n() { # 替身落盘的 raw 命令串里 `--name pm` 的次数（argv 取证）
  grep -c -- '--name pm' "$SPAWN_LOG" 2>/dev/null || true
}
pane_n() { be_pane_count; }

# ---------------------------------------------------------------- AC1：check 绿 ⇒ ensure pm
run_start
t4_assert_eq "0" "$START_RC" "AC1 start（check 绿）rc=0"
t4_assert_contains "$START_OUT" "check: OK" "AC1 绿态：check 摘要可见（check: OK）"
t4_assert_contains "$START_OUT" "已拉起 1 个会话" "AC1 绿态：ensure 摘要「已拉起 1 个会话」（只起 pm）"
t4_assert_contains "$START_OUT" "下一步：读 .nao-fleet/task-idx.md" "AC1 绿态：给出下一步提示（新布局读 .nao-fleet/task-idx.md）"
t4_assert_eq "1" "$(pi_pm_n)" "AC1 绿态：替身收到 1 条含 \`--name pm\` 的 spawn 命令（ensure pm 真被调用）"
t4_assert_eq "1" "$(printf '%s\n' "$START_OUT" | grep -c '已拉起 1 个会话')" \
  "AC1 绿态：ensure 汇总摘要恰 1 行（不重复）"

# ---------------------------------------------------------------- AC3：pm 已在线 ⇒ 幂等
n_before="$(pi_pm_n)"; p_before="$(pane_n)"
run_start
t4_assert_eq "0" "$START_RC" "AC3 二次 start rc=0（纯跳过不报失败）"
t4_assert_contains "$START_OUT" "start 档案已在线" "AC3 二次 start：点名「PM 已在线」并跳过拉起"
t4_assert_eq "$n_before" "$(pi_pm_n)" "AC3 二次 start：替身 \`--name pm\` 命令数不变（不重复起）"
t4_assert_eq "$p_before" "$(pane_n)" "AC3 二次 start：pane 数不变（幂等）"

# ---------------------------------------------------------------- AC2：check 红 ⇒ 零会话 + rc≠0 + 摘要
n_before="$(pi_pm_n)"; p_before="$(pane_n)"
# 造红：机制副本里注入 CRLF（check 的「文本文件全 LF」项必红；不碰被测包本体）
printf 'T634 red probe\r\n' >> "$LAB/.agents/README.md"
run_start
t4_assert_ne "0" "$START_RC" "AC2 check 红：start rc≠0"
t4_assert_contains "$START_OUT" "start: 前置自检未通过（check rc=" "AC2 红态：摘要行点名「前置自检未通过」并带 check rc"
t4_assert_contains "$START_OUT" "EOL 全 LF" "AC2 红态：完整报告可见（check 报告段「文本契约 … EOL 全 LF」）"
t4_assert_eq "$n_before" "$(pi_pm_n)" "AC2 红态：替身零新 spawn（ensure 一次都没被调）"
t4_assert_eq "$p_before" "$(pane_n)" "AC2 红态：pane 数不变（没起任何会话）"
sed -i '$d' "$LAB/.agents/README.md"   # 还原副本（后续断言/收尾不受污染）

# ---------------------------------------------------------------- AC2b：legacy 布局 ⇒ 提示回落 docs/tasks-state.md
mv "$LAB/.nao-fleet/task-idx.md" "$LAB/.nao-fleet/task-idx.md.off"
run_start
t4_assert_eq "0" "$START_RC" "AC2b legacy start rc=0（pm 已在线，幂等跳过）"
t4_assert_contains "$START_OUT" "下一步：读 docs/tasks-state.md" "AC2b legacy 布局：下一步提示读 docs/tasks-state.md"
t4_assert_contains "$START_OUT" "start 档案已在线" "AC2b legacy 布局：仍走幂等跳过（不重复起）"
mv "$LAB/.nao-fleet/task-idx.md.off" "$LAB/.nao-fleet/task-idx.md"

# ---------------------------------------------------------------- AC4：用法边界
run_start qa
t4_assert_ne "0" "$START_RC" "AC4 \`start qa\` rc≠0（用法守卫，命令未执行；die=1）"
t4_assert_contains "$START_ERR" "不接受角色参数" "AC4 \`start qa\`：点名「不接受角色参数」"
t4_assert_eq "1" "$(pi_pm_n)" "AC4 \`start qa\`：替身无新 spawn（用法守卫在 ensure 之前）"
run_start --card .agents/prompts/x.md
t4_assert_ne "0" "$START_RC" "AC4 \`start --card\` rc≠0（ensure 专属参数不得误挂）"
t4_assert_contains "$START_ERR" "仅用于 ensure 子命令" "AC4 \`start --card\`：解析期 \`_need_ensure\` 拒绝并指路"

t4_exit
