#!/usr/bin/env bash
# =============================================================================
# fleet/lib/help.sh — T605 · 帮助分级（顶层命令表 + 各命令自篇）
#
#   顶层 `-h` = 命令表（7 个一级命令各 1 行）+ 用法 1 行 + 示例 3 行 + 退出码 + 前提指针；
#   `<命令> -h` / `<命令> --help` = 该命令自篇（描述 + 用法 + 示例 + 该命令独有的说明/注意）。
#   文案源 = docs/T605-help-tiered/help-copy.md（PM 交付物，**逐字**落地；勿在此自拟措辞）。
#
# 单一事实（AC6 · 三处同读，禁第二份命令清单）：
#   ① 顶层展示 = fleet_help_top 由 FLEET_COMMANDS + FLEET_CMD_DESC **生成**（顶层不硬编码命令行）；
#   ② 解析分派 = nao-fleet.sh 的解析循环按 FLEET_COMMANDS 成员判定（不再逐个 `case <命令>)` 硬编码）；
#   ③ 用例断言 = tests/t4/cases/62 用 `source fleet/lib/help.sh` 读同一数组比对输出。
#   ⇒ 命令只在 FLEET_COMMANDS 加一项：漏写 FLEET_CMD_DESC ⇒ 顶层该行描述为空（62 必红）；
#     漏写 fleet_help_cmd 分支 ⇒ `<命令> -h` rc=1（62 必红）。
#
# 「一句话作用」的单一来源 = FLEET_CMD_DESC（PM 2026-11-30 裁：取**顶层那句**，短句表格友好）：
#   顶层表那一行与子篇首行**都从它渲染** ⇒ 措辞结构性不可能漂移（PRD §五/§九）。
#
# 帮助打印零副作用：纯 printf / heredoc —— 不探测端点、不读环境、不写盘、不建会话。
# 行数口径（tests/t4/cases/62）：渲染行数用 `awk 'END{print NR}'`；上限 顶层 ≤25 / 子命令 ≤20。
# =============================================================================

# 一级命令唯一清单（顺序 = 顶层展示顺序）。新增命令 = 这里 + FLEET_CMD_DESC + fleet_help_cmd 三处。
FLEET_COMMANDS=(check start status tasks ensure close logs cleanup session-start usage workbench)

# 各命令「一句话作用」= 顶层表那一行 = 该命令自篇首行的破折号后文字（同源渲染）
declare -A FLEET_CMD_DESC=(
  [check]='静态体检：配置、角色卡、交叉引用、端前提（不改任何东西）'
  [start]='一键开工：先自检（失败即停），再拉起 PM 会话'
  [status]='角色的会话是否在线 / 忙闲 / 归属哪个仓（可机读）'
  [tasks]='台账 + git 证据：每个进行中任务断在哪（只读，不联网）'
  [ensure]='拉起角色会话（可指定目标仓、模型、任务、自定义卡）'
  [close]='回收已完成的会话（含忙闲与台账闸门）'
  [logs]='查看与清理会话记录（不建会话、不调后端）'
  [cleanup]='拆掉专用 herdr session（stop + delete）'
  [session-start]='起专用 herdr session 的 server'
  [usage]='按任务统计 token 用量与成本（只读会话记录）'
  [workbench]='PM 验收汇总与生命周期巡检（只读，gh 离线降级）'
)

# 用法错误提示的统一指路句（顶层用法行与 guard 文案共用同一措辞；改这里即改全）
FLEET_HELP_HINT='加 -h 看该命令的用法与示例'

# 顶层帮助（≤25 行；命令行由 FLEET_COMMANDS 生成，不硬编码）
fleet_help_top() {
  cat <<'EOF'
nao-fleet.sh — 按角色拉起与管理 pi 会话（nao 团队工具箱）
用法
  nao-fleet.sh <命令> [参数]        加 -h 看该命令的用法与示例

命令
EOF
  local c
  for c in "${FLEET_COMMANDS[@]}"; do
    printf '  %-15s%s\n' "$c" "${FLEET_CMD_DESC[$c]:-}"
  done
  cat <<'EOF'

示例
  nao-fleet.sh ensure qa
  nao-fleet.sh ensure qa@main
  nao-fleet.sh logs qa

退出码
  0 成功 · 1 已执行但失败 · 2 用法守卫 · 3 前提不满足（命令未执行）· 前提与环境变量：README「前置环境」· docs/INSTALL.md
EOF
}

# 子命令自篇（≤20 行）：未登记的命令 ⇒ rc=1（顶层清单有、帮助缺 ⇒ 调用方 fail loud）
fleet_help_cmd() {
  local c="${1:-}"
  # 成员判定读 FLEET_COMMANDS（与顶层表/解析分派同一事实；此处**不得**再写一份命令名清单）
  [[ " ${FLEET_COMMANDS[*]} " == *" $c "* ]] || return 1
  # 描述行由 FLEET_CMD_DESC 生成 ⇒ 顶层那一行与自篇首行**结构上不可能漂移**（PRD §五/§九）
  printf 'nao-fleet.sh %s — %s\n' "$c" "${FLEET_CMD_DESC[$c]:-}"
  case "$c" in
  check) cat <<'EOF'

用法
  nao-fleet.sh check [--strict] [-v]

  --strict  警告也当作失败
  -v        展开完整报告（默认只打 2–3 行摘要）

示例
  nao-fleet.sh check
  nao-fleet.sh check --strict -v

注意
  失败时始终展开，不需要 -v；退出码 0 = 通过（有警告仍为 0）。
EOF
    ;;
  start) cat <<'EOF'

用法
  nao-fleet.sh start [-v] [--strict]

  先跑 check：不通过就打印摘要 + 完整报告并停止（不起任何会话，退出码非 0）。
  通过后只拉起 PM（ensure pm），最后给一行下一步提示。

示例
  nao-fleet.sh start
  nao-fleet.sh start -v

注意
  固定只起 pm，不接受角色参数；其他角色仍用 ensure <角色>。
EOF
    ;;
  status) cat <<'EOF'

用法
  nao-fleet.sh status [--json]

  --json  机读输出（schema:1）；文本输出逐字不变，另出 JSON

示例
  nao-fleet.sh status
  nao-fleet.sh status --json

注意
  在线判定只取结构化事实（pane 标签 + agent 状态），不读终端标题。
  证据异常（残留 / 归属不可判定）会单列，不会当成「未运行」。
EOF
    ;;
  tasks) cat <<'EOF'

用法
  nao-fleet.sh tasks status [<任务号>]
  nao-fleet.sh tasks stale | brief <任务号> [--role <角色>]
  nao-fleet.sh tasks ready [--json] | blocked [--json] | land <任务号> | memory <任务号> | workflow <类型> | workflow --validate

  status / status <任务号>   看板；传任务号只看一个（含 git 证据）
  stale            反向发现：有分支没记账 / 账实不符（退出码即健康度）
  brief <任务号>    生成任务上下文包（目标/状态/决策/下一步/AC/Taste；--role 附角色生效条目）
  ready / blocked  依赖就绪 / 被阻塞任务；--json 输出 schema:1 单个 JSON（含 workflow/blocking）
  land <任务号>     验收后进入合并队列；memory/workflow 查看记忆/流程（--validate 校验 workflow 契约）

示例
  nao-fleet.sh tasks status
  nao-fleet.sh tasks ready --json

注意
  只读：不写文件、不联网、不自动 fetch；workflow --validate 只读校验（未知 gate 仅警告）；--json 仅限 ready/blocked 且须置于子命令之后。
  不可解析行 ⇒ 点名 文件:行 并非 0，不输出半截看板。
EOF
    ;;
  ensure) cat <<'EOF'

用法
  nao-fleet.sh ensure <别名>[@<仓>] [更多...]        可一次给多个目标
  nao-fleet.sh ensure --task <编号> <别名>           任务派生：名字 <别名>[N]，任务号只进元数据
  nao-fleet.sh ensure --resume --task <编号> <别名>   恢复该任务最近会话（须有记录）
  nao-fleet.sh ensure -m <模型> <别名>...            显式模型（须命中白名单）
  nao-fleet.sh ensure --role-model <角色>=<模型> ... 按角色指定（优先于 -m 与 roles.yaml）
  nao-fleet.sh ensure --card <卡路径> [--as <名>]    下游仓自定义角色（一次性）
  常用开关：--force（忽略「已在运行」判重）· --trust-project（本次免确认；等价 NAO_TRUST_NEW_REPO=1）

示例
  nao-fleet.sh ensure qa
  nao-fleet.sh ensure --task T605 rd-infra
  nao-fleet.sh ensure pm@main qa@/path/to/repo

说明
  幂等：同仓同角色已在运行 ⇒ 跳过（--force 越）。
  @<仓> 只选目标仓，不进会话名；会话名契约 = <角色>[槽位 2..99]。
  目标解析为 pm 时，就绪后会投递一条「机制包版本自检」提示（NAO_UPDATE_ON_ENSURE=0 关闭）。
EOF
    ;;
  close) cat <<'EOF'

用法
  nao-fleet.sh close <别名|派生会话名> [--task <编号>] [--force]

  --task    按任务匹配（同角色跑多个任务时用）
  --force   跳过闸门（在跑 turn / 台账未推进 / 忙闲）

示例
  nao-fleet.sh close qa
  nao-fleet.sh close --task T605 rd-infra
  nao-fleet.sh close --force qa

注意
  默认 fail-closed：忙闲、在跑 turn、台账未推进都**拒绝**，force 才越。
  回收的是「程序已退出、终端还在」的会话；程序仍在跑时不回收。
  常驻不在而其派生在场 ⇒ 判歧义拒绝，先收派生。
EOF
    ;;
  logs) cat <<'EOF'

用法
  nao-fleet.sh logs <角色> [--task <编号>] [--raw|--list|--purge|--audit [--days N]]
  nao-fleet.sh logs --audit [--task <编号>]

  默认     按 turn 摘要：用户首行 + 回复首行 + 工具名
  --audit  审计摘要：时间 · 角色 · 任务 · 结果（可无角色参数；不替代 receipts/台账）
  --raw    原样输出
  --list   列出该角色 / 该仓的记录文件
  --purge  按结果分级清理：正常 24h、异常 7 天；--days N 统一保质期

示例
  nao-fleet.sh logs qa --list
  nao-fleet.sh logs qa --raw
  nao-fleet.sh logs qa --purge --days 3

注意
  记录按仓分目录存放；没有记录时打印一行提示且退出码 0（不是错误）。
EOF
    ;;
  cleanup) cat <<'EOF'

用法
  nao-fleet.sh cleanup --session <名>
  nao-fleet.sh cleanup --worktrees [--force]

    --worktrees  清理任务 worktree（默认跳过脏 worktree；--force 显式强删）

示例
  nao-fleet.sh cleanup --session nao-fleet
  nao-fleet.sh close --task T605 qa && nao-fleet.sh cleanup --session nao-fleet

注意
  --session 必填且不能是 default；判的是效果（stop 非幂等），不看返回码。
  旧 tmux 时代的 -S 已移除：任一子命令带 -S 会退出 2 并指路 --session。
EOF
    ;;
  session-start) cat <<'EOF'

用法
  nao-fleet.sh session-start --session <名>

示例
  nao-fleet.sh session-start --session nao-fleet
  NAO_HERDR_READY_TIMEOUT_MS=10000 nao-fleet.sh session-start --session nao-fleet

注意
  --session 必填且不能是 default；起 server 前会清宿主终端句柄并枚举清后端相关变量。
  就绪最长等 5s（NAO_HERDR_READY_TIMEOUT_MS 可调），超时直接失败并说明。
  起好后在它的 pane 内跑 ensure / status / close / cleanup。
EOF
    ;;
  usage) cat <<'EOF'

用法
  nao-fleet.sh usage <任务号> [--since <ISO>] [--until <ISO>] [--json] [--write]
  nao-fleet.sh usage --history [--json]

  --since / --until  常驻会话计入窗口（ISO8601；派生会话整份计入）
  --json             输出机读 JSON（schema:1）
  --write            写任务目录 token-usage.md + token-usage.json（内容不变则不重写）
  --history          跨任务汇总 .nao-fleet/tasks/*/token-usage.json（坏文件点名非 0）

示例
  nao-fleet.sh usage T687
  nao-fleet.sh usage T687 --since 2026-12-24T03:00:00Z --until 2026-12-24T04:00:00Z --write
  nao-fleet.sh usage --history --json

注意
  只读会话记录 JSONL（${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/sessions/<仓编码>/*.jsonl），不联网。
  NAO_USAGE_WARN_COST=<USD> 超阈 stderr 一行告警（stdout 与 rc=0 不变）；非法值 rc=2。
EOF
    ;;
  workbench) cat <<'EOF'

用法
  nao-fleet.sh workbench acceptance <任务号> [--json]
  nao-fleet.sh workbench stale [--all]
  nao-fleet.sh workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色]
  nao-fleet.sh workbench draft release-notes <任务号> <X.Y.Z>
  nao-fleet.sh workbench draft feedback [<任务号>]
  nao-fleet.sh workbench release prep <任务号>
  nao-fleet.sh workbench release verify <版本号>

示例
  nao-fleet.sh workbench acceptance T698 --json
  nao-fleet.sh workbench stale --all
  nao-fleet.sh workbench draft dispatch T703 rd-infra  # 或 draft release-notes T715 0.62.0 / acceptance-comment T718 / feedback
  nao-fleet.sh workbench release prep T699
  nao-fleet.sh workbench release verify 0.57.0

注意
  只读：只输出到 stdout，不写文件、不发评论、不合并、不关单、不打 tag/Release、不 publish；draft 仅草稿（acceptance-comment 必要时只读 gh pr view 取关闭号，不调 gh 写）；draft feedback 只读生成对齐机制反馈模板的 Issue 正文草稿（含去重/用户确认/提交示例，不调 gh、不联网）。 acceptance/stale 在线项缺 gh/超时标「未核」；acceptance/stale/draft 按任务目录 workflow.txt（可选声明，单行类型名）输出 workflow 契约核对（缺产物点名、未知类型标未核、不阻断）；acceptance 在 QA 门禁后输出「证据提交：…」行（✅ 一致 / ⚠️ 过期仅文档 / ⚠️ 过期代码需复验 / ⚠️ 不可比 / 未记录 / 未核 / 无记录），--json 输出单个合法 JSON（schema:1，增 qa_evidence 字段）；draft release-notes 只读输出上一 tag..HEAD 的发版说明草稿（状态待核验）；draft acceptance-comment 输出 PM 验收评论草稿（结论二选一/逐 AC/门禁/证据/归档/Closes/固定末句，缺 prd 或 QA 报告如实降级）；stale 本地巡检另扫台账状态「待验收」且任务目录缺 qa-verify.md 时点名「待验收缺 qa-verify.md（…）」（有报告/非待验收/目录缺失不报本条），stale --all 按调用方仓根联动仓清单逐仓只读聚合本地 stale（缺路径标未核、不跨仓调 gh）；release prep 固定 5 节缺项标未核（有 prepack 且缺 node_modules/.bin/tsc 时加 1 行提示；有发版说明时另输出「notes 用户正文核对」行，只扫本次更新/请留意节，内部痕迹列行号 ⚠️ 不阻断）；release verify 通过 rc=0（已核验）/不通过 rc=1/未核或用法错 rc=2。
EOF
    ;;
  *) return 1 ;;
  esac
}
