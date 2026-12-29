#!/usr/bin/env bash
# T4 用例运行器 —— PRD #18
#
# 用法:
#   bash tests/t4/run.sh                     # 跑全部用例（默认严格：T2 产物缺失=FAIL）
#   bash tests/t4/run.sh --list              # 只列用例（不执行）
#   bash tests/t4/run.sh --preflight         # 打印前置探测（不执行用例）
#   bash tests/t4/run.sh --case 03           # 只跑指定编号
#   bash tests/t4/run.sh -t                  # 同上，另加 per-case 耗时（每例一行 + 末尾合计）
#   bash tests/t4/run.sh --timings           # -t 的长写法（等价）
#     ⇒ **仅 `-t`/`--timings` 时**多打印 `[TIMING]` 行；默认输出逐字不变（golden 类断言不受影响）。
#   bash tests/t4/run.sh --fast              # 快档：只跑白名单（PRD #143）· 显式打印跳过的例与未覆盖清单
#   bash tests/t4/run.sh --fast -t           # 快档 + per-case 计时（可组合）
#   bash tests/t4/run.sh --fast -v           # 快档 + 逐例展开跳过原因（AC5）
#     ⇒ 快档白名单与判据单点定义在下面的 FAST_CASES（每条一行注释写依据）；未登记的新用例会硬错。
#   bash tests/t4/run.sh -j 4                # 并行执行池：并发 4 例（默认 4；T4_JOBS=4 等价）
#     ⇒ 每例独立 T4_CACHE_DIR（独立 nao-t4.XXXX/<id>）与 TMPDIR（run 私有临时根 tmp-<id>）；
#        输出与汇总按 CASE_IDS 顺序确定性打印，-t 的 per-case 计时与判据语义不变。
#   T4_JOBS=2 bash tests/t4/run.sh           # 并行度配置（-j/--jobs 优先；1 = 串行）
#   T4_ALLOW_MISSING=1 bash tests/t4/run.sh  # 宽松：依赖缺失=BLOCKED（仅显式 1）
#   T4_REQUIRE_FULL=1 bash tests/t4/run.sh   # 发布前置：SKIP+DEGRADE 计数>0 即 FAIL，非白名单 NOTE 亦 FAIL（与上者正交）
#
# 后端（T555 / ADR 2026-11-22-herdr-only）：**唯一后端 = herdr**（与生产一致）。
#   多后端时代的「登记集（backends/herdr.txt）+ PENDING 点名 + TMUX-ONLY」概念已删除 ——
#   用例清点单一事实 = `tests/t4/cases/*.sh` + 本文件的 CASE_IDS/CASE_TITLE（新增用例未分类 ⇒ 参数错误）。
#   `NAO_TEST_TERMINAL` 传入任意值 ⇒ rc=1 + 指路（fail loud，等价生产侧 `NAO_TERMINAL=tmux` 的守卫）。
#
# NOTE 白名单（T531）：用例产出 `[NOTE] <tag> <msg>`；tag 枚举单点定义于 lib.sh 的 T4_NOTE_TAGS。
# 非 full ⇒ 仅计数 + 未登记 tag 给警告（不阻断，日常 `npm test` 不因旧式调用变红）；
# full ⇒ 未登记 tag / 无 tag（`[NOTE] (untagged) ...`）一律 RESULT: FAIL + rc≠0，并点名 tag + 用例号。
#
# 退出码:
#   0 = 汇总全部 PASS/SKIP（严格默认下不会出现 BLOCKED）
#   1 = 有 FAIL / 参数错误 / 未识别状态（MISSING、NOT_RUN、未知值）/ (full) SKIP+DEGRADE>0 / (full) 非白名单 NOTE>0
#   2 = 有 BLOCKED（仅宽松 T4_ALLOW_MISSING=1 下可能出现）
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"

CASE_IDS=("01" "02" "03" "04" "05" "06" "07" "08" "09" "10" "13" "14" "15" "16" "17" "18" "19" "20" "21" "22" "23" "24" "26" "27" "28" "29" "30" "31" "32" "33" "34" "35" "36" "37" "38" "39" "40" "41" "42" "43" "44" "45" "51" "52" "53" "54" "58" "59" "60" "61" "62" "63" "64" "65" "66" "67" "68" "69" "70" "71" "72" "73" "74" "75" "76" "77" "78" "79" "80" "81" "82" "83" "84" "85" "86" "87" "88" "89" "90" "91" "92" "93" "94" "95" "96" "97" "98")
CASE_TITLES=(
  "主路径足迹 + check exit=0（AC1）"
  "设计一致性：注册 skill 数==2 且无 collision（AC1/AC6）"
  "异常/边界：未物化 exit 2 + DEGRADED + 恢复命令；D7 防重入（AC3/NFR3/D5/D6/D7）"
  "零网络可执行断言：无网 check exit=0（NFR2/闸门B）"
  "迁移精准删除 + .nao-obsolete 备份 + 共享 skills 保留（AC4/§12-C/D）"
  "契约守护：AC6 机制侧 + AC8 manifest/注入 + AC2 静态替代"
  "真实 pi install -l --approve 与 tarball 布局对照"
  "评审修复回归：F1 lock 保缩进 + F2 init --force 走 migrate 防混装"
  "T509 别名解析 / check 守卫 / close 跨仓回收（#19）"
  "T510 migrate 收尾：shim 判定式 / 开关 / 单行 lock 去重 / B2（#21）"
  "close 前提与末段（T555 纯 herdr）：旧后端变量 ⇒ rc=2 单行 fail loud；herdr 空场 ⇒ 「未运行」rc=0（T529 AC1/AC4）"
  "夹具缓存生命周期：成功清理 / 失败保留 / 用户目录永不删（T524 · BR3–BR10）"
  "子代理会话（subagent-*）在 status/close 的显式识别与排除（T525 · AC2–AC8；T555：tmux 名册/孤儿面退役）"
  "子代理桥口径：模板 G1–G3 + 协议条款 + 配置 schema（T526 · AC2–AC7）"
  "角色→子代理 agent 单一事实：装配字节比对 + 锚点 cross-assert + 命名双向 + 幂等 + 三态负控（T527 · AC2–AC7）"
  "codegraph 四态检测 / 默认零 codegraph 调用 / warn 口径 / 遥测注入 / 契约文案 + 变异负控（T532 · AC1/AC2/AC7/AC11）"
  "派生会话归属三态（本仓/他仓/不可判定）+ 单行谓词双向变异必红（T535 · AC1/AC2）"
  "下游仓自定义角色会话 ensure --card：主路径/反冒充/语法绑定/托管三接线（T537 · AC1/AC3/AC4/AC6/AC7）"
  "下游卡零副作用边界 + check 分级 + status 未识别节（T537 · AC2/AC5⑤/AC8）"
  "ensure 三态输出互斥 + 摘要三类计数（成功/跳过/失败）+ 桩构造失败分支（T539 · AC1–AC4）"
  "ensure pm 就绪后投递下游版本自检（仅提示）+ 两通道送达/幂等/失败语义 + 命令行逐字不变 + 零网络（T548 · AC1–AC5）"
  "ensure 多目标每 pane 用目标自己的角色卡（含 --card 完整路径通道）+ 全局 PROMPT 负控（#75）"
  "真 pi 冒烟受限重试护栏（#86 A）：超时才重试 / 非超时失败不重试（按调用次数证）/ 无凭据不重试"
  "后端抽象层自检（#96 一期步 1）：两场隔离 / 零渗透 / 拆场幂等 / 零残留 / default 不可达 + 护栏变异自证"
  "命名契约 v3 + 元数据 + 身份还原（T571）：C1 纯函数 + 构造器拒 task + app/herdr 元数据 + sidecar 孤儿清理 + 四向变异必红"
  "herdr 就绪门反假阳性（#96 B4）：已 idle 但 state_change_seq 不动 ⇒ 超时 fail loud（全败 ⇒ rc=1）"
  "herdr 幽灵 pane（#96 B4）：label 在、agent 无 ⇒ 不判在线 / ensure 不判已在运行（复用重跑）"
  "herdr 集成缺失 fail loud（#96 B4）：agent_session 空 / 钩子权威缺 ⇒ 点名不可投递，不退化 idle"
  "真机整轮 herdr（#96 三期 P1 · AC3.5/AC3.1/AC3.2）：四件私有 env + 布局 A + 迁移无损 + 小空间 J1/J4"
  "舰队身份单一来源（T547 · ADR 2026-11-17）：AC1–AC12（含 legacy 等价/名长双态/D4 体检行）+ N1/N2 变异负控"
  "端前提声明一致性单点 warn（#124 · AC5/AC6）：一致零输出 / 协议与 AGENTS.md 双向负控 / warn 不改 rc"
  "stash 滞留机械闸（#126 · B2-2）：无 stash 零输出 / 有 stash 恰 1 条 warn + warn=1 且 rc 仍 0 / pop 双向 / 只碰临时仓"
  "PRD 结构探针（Q8 · warn-only）：缺 AC 组 / 超行数 / 老日期不追溯 / 空文件拒判合格 / SINCE 非法回落 / warn= 不污染 / 本仓输出与探针关闭逐字一致 + 三条变异负控"
  "close 裸名解析的仓来源（#146 · T551）：五态 a/b/b2/c/c2/d/d2/d3/e + 卡目标子目录 f + 锚过滤与「按名唯一 cwd」三态 + 探针 ≤1 次 + 六向变异负控 + 动态作用域守卫自证"
  "close 全名解析的仓来源（#151 · T552）：唯一命中 a/b + 不退化 b3/a2 + 多命中 c/d/m（die 零回收；m = 重复条目 + 另一路径）+ 同仓重复去重 g1/g2（g2-herdr 绑拒绝理由）+ 0 命中 e + 名册不可用 f + 探针 ≤1 次 + 七向变异负控"
  "联动仓 manifest（#139 · T553）：A 无 manifest 逐字旧行为 + B/C/D 派生与同 workspace + tab 组前缀 + E 未命中 + F 11 项字段非法 + G/H 放置来源一致性 + I 三预算 + J close 回落 + K 并列不猜 + L 无缓存 + AC10 单源"
  "舰队模型 v2（T554）：13 态（S1–S13）—— 放置键=仓 / 槽位名 / @code / default 放行 / 弃用 warn / status ego"
  "纯 herdr 化（T555）：fail loud 三态（旧后端变量 / cleanup -S / NAO_TEST_TERMINAL）+ 旧面静态 lint 双向 + 退役面不存在"
  "设计循环静态契约（T557 · AC1–AC7）：M1 七节 + 路由/循环/外视/验收关键词 + 零第三方原句 3 条 + 双卡 bump 与指针 + qa 四项 + 两向变异负控"
  "ensure 空 ws 判据护栏（#160 P0 · T558）：访问器空字段不左移 + 静态闸两向正控 + 不关用户 ws 三向自证 + 真空 ws 可关 + 判重/槽位/仓归属同族断言"
  "herdr desktop app 第二后端（T562 · #168）：静态闸两向 + 三件套闸门 + AC3b 不建终端 + 放置读回/回滚/就绪/回收 + keep 残留 + AC1 逐字 + 真 hc 私有 core"
  "app 后端放置验证失败（T565 · #175）：doc 校验陈旧 space + 异步收养轮询 + 三句分类报错 + check 前提 warn-only + 变异必红"
  "舰队 session 记录治理（T573 · #206）：--session-dir 落 state 独立目录 / logs turn 摘要 + --list / 分级保留（24h vs 7 天 + 点名）/ purge 幂等"
  "close 假成功（T574 · #207）：真 hc 键序下按名定位恒空 / live+done 真回收（effect 判据）/ 不撞 name_taken / working 仍拒 + --force 放行"
  "docs 一级索引一致性探针（T579 · warn-only）：目录↔行/版本↔文件/ADR↔时间线三处双向 + 半启用 + 老仓零输出 + 本仓 md5 + 三条变异负控"
  "台账 / 开工卡结构探针（T580 · warn-only）：批次索引锚点双向 + 状态 6 值 + 完成即收 + 有卡无行 + 卡 10 字段 + 超长 + 表格边界两向 + 本仓 md5 + 三条变异负控"
  "判据体检 lint（T589）：R1–R6 反例 6/6 逐条点名 + 合格 5/5 零误报 + 无 Then 块跳过计数 rc≠0 + 围栏不参与 + 三条变异负控"
  "ensure 显式信任开关（T586-B · #248）：--help 明示 + 带 flag/env 的 argv 含 --approve、不带则不含、同给不重复 + 不写持久配置（快照 diff）+ 用法守卫"
  "T583-C 三道闸：清单计数 / ADR 结构 / release notes 编号（Issue #299）"
  "T604 规则载体三闸：载体标注 / 触发式指针 / 判据字段（Issue #286）"
  "T605 帮助分级（Issue #307）：顶层命令表 ≤25 行 + 8/8 子篇自足 + 命令清单单一事实 + 四条变异自证"
  "T609 入口迁移（Issue #313）：.pi/nao-fleet.sh 软链/包装/悬空/非 git/只读/NAO_ENTRY=off + 幂等 + AC10/AC12/AC14 + 变异负控"
  "T612 后端形态自判（Issue #316）：四组合（无证据/HERDR_ENV/HC_*/并存）+ 冲突/空串/不 stat/零 fork/单点常量 + AC1–AC14"
  "T613 .pi/.gitignore 接管（Issue #321）：创建/已存在零写入（md5+mtime）/覆盖双向/只读不致命/非 git 零输出 + dry-run create|skip"
  "T615 herdr 默认会话（Issue #324）：无 HERDR_SESSION ⇒ default + 根 socket；命名/非 pane/非法名/越界 socket 六态 + check 三态文案"
  "T629 台账读取器（Issue #354）：tasks status/status <号>/stale + 严格解析/旧表/重复/反向发现/账实不符 + 五态 wired + 三条变异负控"
  "start 一键开工（T634 · #375）：check 绿⇒真调 ensure pm（替身 spawn argv）· check 红⇒零会话+rc≠0+摘要 · pm 已在线⇒幂等 · 拒角色参数/ensure 专属参数"
  "start 残留窗口假在线 + 就绪门不识别 finished + close 同名歧义不按仓过滤（T635 · #379）：三处五态 + 三条变异自证"
  "宿主契约（T636 · #386）：hosts.yaml 解析 + host_spawn_cmd 逐字节等价 + ensure 零内联 exec pi + 非法清单 fail loud"
  "就绪判据去 pi 化（T636-P0b · #386）：kind mismatch / lenient 双态 / lenient+seq=0 仍红 / 静态面"
  "文件邮箱基线（T637 · #390）：send/list/read/ack 幂等 / unread / 隔离 / 非法输入 / purge 按年龄"
  "夹具忽略宿主 NAO_FLEET（#381）：单点清两变量 / 无裸 -u NAO_SKILLS / 正控读夹具 + 负控读真仓"
  "按角色模型（P3 · pi-only）：roles.yaml 默认 / -m 全局 / --role-model 覆盖 / 非法角色与白名单 / 表格形态"
  "知识层 SKILL 化（P4 · pi-only）：协议入口注册 / 路由引用 / 首条读卡降级 / 角色卡仍常驻 / 宿主指南待验证"
  "支持级别与矩阵（P5 · pi-only）：三档定义 / 双轨文档 / 矩阵证据可跑 / 未支持宿主显式拒绝"
  "插件下沉宿主层（T643）：能力位 / 插件清单单源 / host-pi 分派 / 通用页无包名"
  "项目运行配置（T644）：解析 / 合并 / 优先级 / 非法 fail loud / 无文件零变化"
  "任务层（T645）：.nao-fleet 索引解析 / 校验 / 编号 / init / Roadmap 模板"
  "worktree（T647）：create/list/path/remove / 脏保护 / ensure 解析"
  "任务上下文包（T650）：tasks brief 固定字段 / 可选 brief.md / 缺字段 fail loud / ensure 注入"
  "任务依赖图（T651）：deps.md / tasks ready / tasks blocked / 未知与循环 fail loud"
  "Fleet outcome eval（T652）：3 场景 / 证据缺失不得 PASS / 不改业务仓 HEAD / 报告"
  "worktree 生命周期（T653）：setup shared/include / status 展示 / cleanup --worktrees"
  "恢复与续接（T655）：logs --audit / ensure --resume 守卫与记录查找"
  "合并队列（T656）：验收准入 / 串行 active / done fail / 幂等"
  "任务记忆（T657）：brief 三节 / --check / 缺失 fail loud"
  "Overlay v1（T662–T665）：文件覆盖 / 自定义角色 / 模板清单 skills / 非法校验"
  "Workflow / hooks / tools（T666–T668）：任务类型 / beforeLand afterLand / --tools"
  "Overlay 质量改进（T671）：workflow 校验 / description / hook 超时 / status 队列 / 子目录"
  "Workflow 预设（T673–T675 · T704）：feat/fix/iteration/docs/chore/refactor / deliverable / D-only / overlay"
  "usage 命令（T687）：按任务 token 统计 / 坏行与缺目录 fail loud / pages.yml user-view-check 接线"
  "用量可观测深化（T695）：预算告警三态 / --write 双产物幂等 / --history 三态 / 文档与帮助接入（AC1–AC5）"
  "PM 工作台 workbench（T698）：验收汇总 7 节 / 离线未核 / 本地与在线 stale 巡检 / 只读 + 假 gh（AC1–AC5）"
  "通用发布助手 workbench release（T699）：prep 5 节 / verify 四形态 + auto / config 非法值 fail loud / 只读（AC1–AC5）"
  "工作台 draft 只读草稿（T703）：issue/kickoff/dispatch 三态 + prep 发布防呆提示 + 帮助/文档（AC1–AC5）"
  "CRLF 任务索引仓解析（T731）：LF/CRLF 同结果 + 字段无 CR + 只读不写回 + 去 CR 变异必红"
  "Taste 决策习惯记忆（T734）：模板/规程 + brief/ensure 注入各态 + check warn-only lint + 变异 3 组"
)
declare -A CASE_TITLE=()
for i in "${!CASE_IDS[@]}"; do CASE_TITLE[${CASE_IDS[$i]}]="${CASE_TITLES[$i]}"; done

# ---------------------------------------------------------------- 快档白名单（--fast · PRD #143 §五 修订判据）
# 判据（**三条同时满足**，逐例依据就写在本数组每项的注释里）：
#   ① 不 exec **真 `pi` 会话进程** —— `pi --version` 这类 ~40ms 探针**豁免**（不联网/无凭据/非会话），注释须标注；
#   ② 不起**真 herdr server** —— `fixtures/herdr-double` 替身不算真 server；
#   ③ 实测单价 ≤15s（profile `docs/reports/143-profile.md` 全量冷跑数字；`test:fast` 总目标 ≤120s）。
# 集合由实测数据决定（不按改动面、不按主观分类）；**改本数组 = 改门禁覆盖面**，须同步 profile 报告「未覆盖」段。
FAST_CASES=(
  01  # 3.5s · 无真 pi（豁免：check 的 `pi --version` ~40ms 探针，非会话进程）· 无 server
  03  # 4.9s · 同上豁免（shim check ×5）· 无 server
  04  # 5.0s · 同上豁免（零网络 check：unshare-net / 代理黑洞 / strace connect）· 无 server
  05  # 3.2s · 同上豁免（迁移后 check）· 无 server
  08  # 3.7s · 同上豁免（lock 缩进 / init --force 走 migrate）· 无 server
  10  # 3.6s · 零 pi / 零 herdr（shim 判定式 / 开关 / lock 去重 / B2，纯文件系统）
  13  # 2.2s · 零 pi / 零 herdr（close 前提用 tmux 假句柄，不建真 server）
  14  # 12.4s · 零 pi / 零 herdr（只驱 run.sh 模式；内嵌 `--case 01` 不继承 --fast —— 快档状态不 export）
  16  # 1.5s · 零 pi / 零 herdr（子代理桥契约：只读 Node 探针）
  17  # 2.8s · 无真 pi（豁免：check 的 `pi --version` 探针）· 无 server（桩/纯 Node 探针）
  26  # 11.4s · 桩 pi（非真 pi，PATH 桩 + t4_pi_smoke）· 无 herdr
  31  # 11.9s · 零 pi · 替身 herdr（非真 server；判据②③通过 —— profile 归「替身」但单价 ≤15s）
  34  # 8.6s · 桩 pi/herdr（非真）· 无 server（端前提声明一致性 warn）
  35  # 14.0s · 桩 pi/herdr（非真）· 无 server（stash 滞留 warn）
  67  # 12.2–14.4s（本机 3 轮空载；QA 实测 8.1s）· 零 pi / 零 herdr（纯文件系统夹具 + 真仓 `check -v` 两轮）
  # T690 补登：81–91 均为纯文件系统 / bash 夹具，零真 pi / 零真 herdr（实测为 `run.sh --case NN -t` 单跑合计，见任务报告）。
  81  # 0.587s · 零 pi / 零 herdr（tasks brief 渲染 + ensure 提示注入 + 缺字段 fail loud，纯文件系统）
  82  # 0.440s · 零 pi / 零 herdr（deps.md / tasks ready / blocked，纯文件系统）
  83  # 0.717s · 零 pi / 零 herdr（eval 4 场景跑 tests/eval/run.sh，纯 bash/git 夹具）
  84  # 0.474s · 零 pi / 零 herdr（worktree 生命周期，临时 git 仓 + 配置解析）
  85  # 0.655s · 零 pi / 零 herdr（logs --audit + ensure --resume，纯文件系统）
  86  # 1.044s · 零 pi / 零 herdr（合并队列，纯文件系统）
  87  # 0.372s · 零 pi / 零 herdr（任务记忆 brief.md，纯文件系统）
  88  # 0.272s · 零 pi / 零 herdr（overlay v1，纯文件系统）
  89  # 0.475s · 零 pi / 零 herdr（workflow / hooks / tools，纯文件系统）
  90  # 1.468s · 零 pi / 零 herdr（overlay 质量 + 1s hook 超时夹具，纯文件系统）
  91  # 0.350s · 零 pi / 零 herdr（workflow 预设，纯文件系统）
  94  # 纯文件系统临时 git 仓 + 假 gh/离线开关，零 pi / 零 herdr（T698 workbench）
  95  # 纯文件系统临时 git 仓 + 假 npm/gh/离线开关，零 pi / 零 herdr（T699 workbench release）
  96  # 纯文件系统临时 git 仓 + 假 gh/intercom 桩，零 pi / 零 herdr（T703 workbench draft + prep 提示）
)

# 未纳入快档的例与其类别（AC9：**显式列出未覆盖面**，防「快档绿 = 全绿」误解；禁止静默跳过）。
# 这四组的并集 + FAST_CASES 必须 == CASE_IDS（下方起跑前自检，缺登记 ⇒ 硬错）。
FAST_SKIP_REAL=(02 07 27 32)                             # 真机类：真 pi 会话 / 真 `pi install` / 真 herdr server
FAST_SKIP_DOUBLE=(09 15 19 20 21 22 23 24 28 29 30 33 37 38 39 40 43 44 45 51 52 68 69 71 74)  # 替身 herdr 重档：无真机，但单价 >15s（37 = 假名册 + 两仓 pane + 六向变异副本；38 = 假名册 + 三仓 pane + 七向变异副本，实测 herdr 31.0s / tmux 17.7s ⇒ 按最慢后端计价超预算；39 = 多仓 pane + 11 项非法 manifest 组合；43 = #160 P0 守卫（6 个场景场 + 3 个变异副本，实测 20.7s ⇒ 超 15s 预算）；44 = app 后端（替身场景场 + 真 hc 私有 core，含超时/回滚分支 ⇒ 单价超 15s）；45 = app 放置验证（#175：陈旧 id / 异步收养 / 分类报错 / 两向变异副本 ⇒ 同属替身重档）；51 = T573 session 记录治理（替身起场 + ensure 一次 + 五段 logs/purge 场景 ⇒ 同属替身重档）；52 = T574 close 假成功（app 替身 + 变异副本 + 五段回收场景 ⇒ 同属替身重档）；69 = T635 start/就绪门/close 三处修复（app 替身 + check 真跑 + 三条变异副本 ⇒ 同属替身重档）
FAST_SKIP_PRICE=(06 18 36 41 42 53 54 58 59 60 61 62 63 64 65 66 70 72 73 75 76 77 78 79 80 92 93 97 98)                         # 静态/契约主档：06=56.7s · 18=17.1s（单价超限）· 36=14s · 41=41（T555 静态 lint + fail loud，单价合格但属「契约档」；扩快档面须同步 profile 报告「未覆盖」段 ⇒ 归 PM 裁定，不夹带）· 42=0.66s（T557 设计循环静态契约：只读文件 + 两向副本变异，单价合格但同属契约档 ⇒ 归组不扩白名单）· 53=docs 索引探针（T579：夹具 8 段 + 变异副本 3 条 + 本仓 md5，纯文件系统但同属契约档）· 54=台账/卡结构探针（T580：夹具 9 段 + 变异副本 3 条 + 本仓 md5，同契约档）· 58=判据体检 lint（T589：反例 6 + 合格 5 + 变异 3，纯文件读取，同契约档）· 59=ensure 信任开关（T586-B：替身 argv 取证 + 快照 diff，同契约档）· 60=T583-C 三闸（清单计数 / ADR 结构 / release notes 编号：纯文件系统夹具 + 三条变异副本，同契约档） · 61=T604 规则载体三闸（载体标注 / 触发式指针 / 判据字段：纯文件系统夹具 + 三条变异副本，同契约档） · 62=T605 帮助分级（顶层表 + 7 篇子命令结构断言 + 四条变异副本：纯文件系统、零 pi/零 herdr，单价合格但同属契约档） · 63=T609 入口迁移（多夹具物化 + 只读/悬空/包装故障注入 + 变异负控：纯文件系统，物化开销使单价超 15s ⇒ 同契约档） · 64=T612 自判（env 组合 × 8 + 静态面：纯文件系统、零 pi/零 herdr，同契约档） · 65=T613 .pi/.gitignore（多夹具物化 + 只读/非 git 注入：纯文件系统，同契约档） · 66=T615 herdr 默认会话（替身 herdr + 六态 env：零真 server，同契约档） · 70=T636 宿主契约（hosts.yaml 解析 + spawn 命令 golden + 静态 `exec pi` 面：纯文件系统，零 pi/零 herdr，同契约档） · 92=T687 usage 命令（纯文件系统夹具 JSONL + pages.yml 静态断言，同契约档） · 93=T695 usage 可观测深化（纯文件系统夹具 JSONL + 临时任务目录，覆盖告警/幂等/历史三态/文档与帮助，同契约档） · 97=T731 CRLF 任务层兼容（纯文件系统临时 git 仓 + CRLF 转换副本 + 去 CR 变异，零 pi/零 herdr，同契约档）


declare -A FAST_SET=() FAST_SKIP_GROUP=()
for id in "${FAST_CASES[@]}"; do FAST_SET[$id]=1; done
for id in "${FAST_SKIP_REAL[@]}";    do FAST_SKIP_GROUP[$id]="真机类"; done
for id in "${FAST_SKIP_DOUBLE[@]}";  do FAST_SKIP_GROUP[$id]="替身重档"; done
for id in "${FAST_SKIP_PRICE[@]}";   do FAST_SKIP_GROUP[$id]="单价超限"; done

mode="run"; only=""; arg_err=""; timings=0; fast=0; verbose=0; jobs_arg=""
while [ $# -gt 0 ]; do
  a="$1"; shift
  case "$a" in
    --list) mode="list" ;;
    --preflight) mode="preflight" ;;
    -t|--timings) timings=1 ;;
    --fast) fast=1 ;;
    -v|--verbose) verbose=1 ;;
    -j|--jobs)
      if [ $# -eq 0 ]; then arg_err="-j/--jobs 缺少参数值"; break; fi
      jobs_arg="$1"; shift ;;
    --jobs=*) jobs_arg="${a#--jobs=}" ;;
    -j*) jobs_arg="${a#-j}" ;;
    --case)
      if [ $# -eq 0 ]; then arg_err="--case 缺少参数值"; break; fi
      # 静默丢参陷阱（T573/T574 QA 实测）：重复 `--case A --case B` 曾只跑最后一个（rc=0 ⇒ 假绿）。
      if [ "$mode" = "case" ]; then arg_err="重复 --case（已知 ${only}，又给 $1）：一次只跑一例，多例请分次跑或跑全量"; break; fi
      mode="case"; only="$1"; shift ;;
    --case=*)
      if [ "$mode" = "case" ]; then arg_err="重复 --case（已知 ${only}，又给 ${a#--case=}）：一次只跑一例，多例请分次跑或跑全量"; break; fi
      mode="case"; only="${a#--case=}" ;;
    --*) arg_err="未知选项: $a" ;;
    *) arg_err="不支持的裸位置参数: $a（指定用例请用 --case <编号>）" ;;
  esac
done

if [ -z "$arg_err" ] && [ "$fast" = 1 ] && [ "$mode" = "case" ]; then
  arg_err="--fast 与 --case 不可组合（快档只跑白名单；单例请直接 --case <编号>）"
fi
# 发布前置（T4_REQUIRE_FULL=1）不接受快档：它会跳过 20 例却可能报 PASS ⇒ 假绿。发布前置请用 `npm run test:t4:full`。
if [ -z "$arg_err" ] && [ "$fast" = 1 ] && [ "${T4_REQUIRE_FULL:-0}" = "1" ]; then
  arg_err="--fast 不接受 T4_REQUIRE_FULL=1（发布前置必须全量：npm run test:t4:full）"
fi
if [ -z "$arg_err" ] && [ "$mode" = "case" ]; then
  [ -n "$only" ] || arg_err="--case 缺少参数值"
  if [ -n "$only" ]; then
    matched=0
    for id in "${CASE_IDS[@]}"; do [ "$only" = "$id" ] && matched=1; done
    [ "$matched" = "1" ] || arg_err="用例不存在: $only（tests/t4/cases/ 无此编号；已退役用例不复用编号 —— 旧 12/25 已随 tmux 后端退役，见 docs/reports/555-lite-spec.md）"
  fi
fi
if [ -z "$arg_err" ]; then
  t4_jobs="${jobs_arg:-${T4_JOBS:-4}}"
  case "$t4_jobs" in
    ''|*[!0-9]*) arg_err="并行度非法: $t4_jobs（需正整数；-j N / T4_JOBS）" ;;
    *) [ "$t4_jobs" -ge 1 ] || arg_err="并行度非法: $t4_jobs（需 ≥1；-j N / T4_JOBS）" ;;
  esac
fi

if [ -n "$arg_err" ]; then
  printf '参数错误: %s\n' "$arg_err" >&2
  printf '用法: bash tests/t4/run.sh [--list | --preflight | --case <用例编号> | --fast] [-t] [-v] [-j N]\n' >&2
  exit 1
fi

# 快档分类自检（AC9 · 禁止静默漏测）：① 每个用例要么在白名单、要么在跳过分组；② 两组不得重叠。
# 新增用例不登记 ⇒ 快档**硬错**（而不是悄悄不跑）；改动本文件的白名单必须同步 profile 报告。
if [ "$fast" = 1 ]; then
  # T690：分类自检升级为「并集 = CASE_IDS + 互斥（四组各自/彼此无重复）+ 无未知编号」。
  declare -A _case_known=() _group_of=() _ov_seen=()
  _unclassified=(); _overlap=(); _unknown=()
  for id in "${CASE_IDS[@]}"; do _case_known[$id]=1; done
  _fast_register() { # <组名> <id...>
    local g="$1"; shift
    local id
    for id in "$@"; do
      if [ -z "${_case_known[$id]:-}" ]; then _unknown+=("$id"); fi
      if [ -n "${_group_of[$id]:-}" ]; then
        [ -n "${_ov_seen[$id]:-}" ] || { _overlap+=("$id"); _ov_seen[$id]=1; }
      else
        _group_of[$id]="$g"
      fi
    done
  }
  _fast_register FAST_CASES "${FAST_CASES[@]}"
  _fast_register FAST_SKIP_REAL "${FAST_SKIP_REAL[@]}"
  _fast_register FAST_SKIP_DOUBLE "${FAST_SKIP_DOUBLE[@]}"
  _fast_register FAST_SKIP_PRICE "${FAST_SKIP_PRICE[@]}"
  for id in "${CASE_IDS[@]}"; do
    [ -n "${_group_of[$id]:-}" ] || _unclassified+=("$id")
  done
  if [ "${#_unclassified[@]}" -gt 0 ] || [ "${#_overlap[@]}" -gt 0 ] || [ "${#_unknown[@]}" -gt 0 ]; then
    [ "${#_unclassified[@]}" -gt 0 ] && printf '参数错误: 快档分类缺失用例 %s —— 新增用例必须在 run.sh 的 FAST_CASES 或 FAST_SKIP_* 中登记（AC9：禁止静默漏测）\n' "${_unclassified[*]}" >&2
    [ "${#_overlap[@]}" -gt 0 ] && printf '参数错误: 用例 %s 在 FAST_CASES / FAST_SKIP_* 中重复或重叠（白名单自相矛盾）\n' "${_overlap[*]}" >&2
    [ "${#_unknown[@]}" -gt 0 ] && printf '参数错误: 快档分类含未知用例 %s（不在 CASE_IDS 中）\n' "${_unknown[*]}" >&2
    exit 1
  fi
  unset _unclassified _overlap _unknown _case_known _group_of _ov_seen _fast_register
  unset id g
fi

# ---------------------------------------------------------------- per-case 计时（-t / --timings · PRD #143 AC2）
# 只读测量：不改变用例脚本、不改判据、不改日志内容（用例日志仍只含用例自身的输出）。
# 默认（无 -t）⇒ 零输出、零新增行 ⇒ 与改动前逐字一致。
timing_ns_total=0
timing_rows=()
_t4_now_ns() { local n; n="$(date +%s%N 2>/dev/null)"; printf '%s' "${n%%[!0-9]*}"; }
_t4_fmt_ns() { printf '%d.%03d' "$(( $1 / 1000000000 ))" "$(( ($1 / 1000000) % 1000 ))"; }
_t4_timing_row() { # $1=用例编号 $2=耗时 ns（并行池：各例在 worker 内计时，汇总按用例编号顺序输出）
  local ns="$2"
  case "$ns" in ''|*[!0-9]*) ns=0 ;; esac
  timing_ns_total=$(( timing_ns_total + ns ))
  timing_rows+=("$1")
  printf '  [TIMING] 用例 %s %ss\n' "$1" "$(_t4_fmt_ns "$ns")"
}

# ---------------------------------------------------------------- 后端开关（PRD #96 · 三期 P2 默认翻 herdr）
# 单后端（T555）：唯一后端 = herdr。旧的 `NAO_TEST_TERMINAL` 开关已删除 —— **传入任意值即 fail loud**
#   （rc=1 + 指路；等价生产侧 `NAO_TERMINAL=tmux` 的 rc=2 守卫，测试侧沿用「参数错误 = 1」口径）。
if [ -n "${NAO_TEST_TERMINAL:-}" ]; then
  printf '参数错误: NAO_TEST_TERMINAL=%s 已移除（T555：herdr 是唯一后端）—— 删掉该变量后重试；tmux 回退已随 v0.28.0 移除\n' "$NAO_TEST_TERMINAL" >&2
  exit 1
fi
BACKEND="herdr"

# #96 三期 P2（默认翻 herdr）· **测试不依赖默认值**
#   生产默认已 = herdr ⇒ 若用例靠「未设」搭车，同一份用例会在不同机器/不同默认下走不同后端（不可复现）。
#   在这里按 BACKEND **显式导出**：每个用例脚本继承一个确定的 NAO_TERMINAL（arch 原则：CI 固定后端）。
#   唯一允许 unset 的地方是「验默认值」的那几段（cases/06 默认值段、cases/28 B1① 反向断言），
#   它们必须包在 `# >>> default-value-probe BEGIN/END` 标记块内 —— 静态断言（cases/06）扫全部用例，
#   标记块外的 `unset NAO_TERMINAL` / `env -u NAO_TERMINAL` / `NAO_TERMINAL=` 一律 0 命中。
export NAO_TERMINAL="$BACKEND"


if [ -n "$arg_err" ]; then
  printf '参数错误: %s\n' "$arg_err" >&2
  printf '用法: bash tests/t4/run.sh [--list | --preflight | --case <用例编号>]\n' >&2
  exit 1
fi

export T4_ROOT="$ROOT"
export T4_ALLOW_MISSING="${T4_ALLOW_MISSING:-0}"
export T4_REQUIRE_FULL="${T4_REQUIRE_FULL:-0}"

if [ "$mode" = "list" ]; then
  printf 'T4 用例清单（PRD #18）\n'
  _listed=0
  for i in "${!CASE_IDS[@]}"; do
    id="${CASE_IDS[$i]}"
    if [ "$fast" = 1 ] && [ -z "${FAST_SET[$id]:-}" ]; then continue; fi
    printf '  %s  %s\n' "$id" "${CASE_TITLES[$i]}"
    _listed=$((_listed + 1))
  done
  if [ "$fast" = 1 ]; then
    printf '  （--fast：仅白名单 %d 例；另 %d 例被跳过，类别见 run.sh FAST_SKIP_* / `run.sh --fast` 起跑段）\n' \
      "$_listed" "$(( ${#CASE_IDS[@]} - _listed ))"
  fi
  exit 0
fi

if [ "$mode" = "preflight" ]; then
  printf 'T4 前置探测（T4_ALLOW_MISSING=%s（0=严格默认） · T4_REQUIRE_FULL=%s）\n' "$T4_ALLOW_MISSING" "$T4_REQUIRE_FULL"
  printf '  仓库根            : %s\n' "$ROOT"
  printf '  包版本            : %s\n' "$(node -p "require('$ROOT/package.json').version" 2>/dev/null || echo '?')"
  printf '  bin/nao-skill.js  : %s\n' "$([ -f "$ROOT/bin/nao-skill.js" ] && echo 存在 || echo 缺失)"
  for sub in init migrate exec; do
    if bash -c "T4_CACHE_NO_CREATE=1 source '$HERE/lib.sh'; t4_cli_supports '$sub'" 2>/dev/null; then st=已交付; else st='未交付(T2 pending)'; fi
    printf '  CLI %-8s      : %s\n' "$sub" "$st"
  done
  printf '  package.json pi   : %s\n' "$(node -p "(require('$ROOT/package.json').pi)?'有 manifest':'无 manifest(T2 pending)'" 2>/dev/null || echo '?')"
  printf '  shim 源脚本       : %s\n' "$([ -f "$ROOT/.agents/scripts/nao-fleet.sh" ] && echo 存在 || echo 缺失)"
  printf '  bwrap 网络隔离    : %s\n' "$(bash -c "T4_CACHE_NO_CREATE=1 source '$HERE/lib.sh'; t4_bwrap_available && echo 可用 || echo 不可用")"
  printf '  strace connect    : %s\n' "$(bash -c "T4_CACHE_NO_CREATE=1 source '$HERE/lib.sh'; t4_strace_available && echo 可用 || echo 不可用")"
  printf '  pi CLI            : %s\n' "$(command -v pi >/dev/null 2>&1 && echo 可用 || echo 缺失)"
  exit 0
fi

# ---------------------------------------------------------------- 快档起跑声明（AC5/AC9 · 禁止静默跳过）
# 快档**只跑** FAST_CASES；其余按类别分成四组，**必须显式点名**（默认一行列编号，`-v` 逐例展开名称+类别）。
# 「未覆盖」声明也在起跑时就打印（不等失败才说），防把「快档绿」误读成「全绿」。
if [ "$fast" = 1 ]; then
  _skip_ids=()
  for id in "${CASE_IDS[@]}"; do [ -n "${FAST_SKIP_GROUP[$id]:-}" ] && _skip_ids+=("$id"); done
  printf '快档（--fast）：只跑白名单 %d 例（判据与逐例依据见 tests/t4/run.sh 的 FAST_CASES 注释）\n' "${#FAST_CASES[@]}"
  printf '跳过 %d 例（真机类/重档）：%s\n' "${#_skip_ids[@]}" "${_skip_ids[*]}"
  printf '本档未覆盖（快档绿 ≠ 全绿）：真机类 %s · 替身重档 %s · 单价超限 %s\n' \
    "${FAST_SKIP_REAL[*]}" "${FAST_SKIP_DOUBLE[*]}" "${FAST_SKIP_PRICE[*]}"
  printf '  （全量语义不变：`npm test` = 全部用例照跑；发布前置 `test:t4:full` 也必跑全量）\n'
  if [ "$verbose" = 1 ]; then
    for id in "${_skip_ids[@]}"; do
      printf '  · %s  %s —— %s\n' "$id" "${CASE_TITLE[$id]:-}" "${FAST_SKIP_GROUP[$id]}"
    done
  fi
  unset _skip_ids
fi

# 夹具缓存创建下移到早退之后（BR8）：--list/--preflight/参数错误均已 exit，不建目录。
# 单点清理逻辑复用 lib.sh（BR10）：source 时创建 $T4_CACHE_DIR 并装 EXIT trap（失败非 0 退出，BR9）。
# T4_CACHE_NO_CREATE 仅供 --preflight 的 `source lib.sh` 子进程使用，run 路径须忽略可能继承的值。
unset T4_CACHE_NO_CREATE
source "$HERE/lib.sh"
export T4_PKG_VERSION="$PKG_VERSION"   # T690 提速：子用例 lib.sh 复用，免每例再 spawn 一次 node

# ---------------------------------------------------------------- 读数可信性不变量（Issue #365 · M20261204-t4-cache-wipe）
# 背景（实测）：2026-12-04 一次全量中途缓存目录被**整体删除**，`tee` 失败但 `PIPESTATUS[0]` 仍是用例 rc ⇒
#   该例照判 PASS；收口又按 `[ -f "$log" ]` 计数 ⇒ 缺日志的例 SKIP/NOTE 记 0 ⇒ **SKIP=0/NOTE=0 的假读数**能出厂。
# 三条不变量（正常路径零输出，任一破坏 ⇒ 收口 FAIL 且 rc≠0）：
#   ① 身份自证：起跑记 (dev:inode)，每例写日志后比对；目录消失 / inode 变（= 被删后重建）⇒ 读数作废。
#   ② 日志落地：每例 `tee` 后校验非空，否则点名 `LOG_LOST`（不再静默判 PASS）。
#   ③ 完整性地基：收口断言「已跑例数 == 有日志份数 == 有 `RESULT:`/`SKIP:` 份数」，不齐 ⇒ 读数不完整。
# 另：活性 marker（`$T4_CACHE_PARENT/.nao-t4.active/<pid>`，pid + 起跑）供**带外清理**拒删，规则见 tests/README.md。
T4_CACHE_ID="$(stat -c '%d:%i' -- "$T4_CACHE_DIR" 2>/dev/null || true)"
T4_CACHE_TRUST=1
T4_MARKER="${T4_CACHE_PARENT}/.nao-t4.active"
T4_MARKER_FILE="${T4_MARKER}/$$"
EXPECTED_IDS=(); LOG_LOST_IDS=()
# 并行池元数据放 run 临时目录（不在 T4_CACHE_DIR 内：缓存根被删时 runner 仍能收口并如实报 WIPED/LOG_LOST）
# 元目录名不含 nao-t4.* 段：cases/14 断言「外层夹具 cwd 不落在任何 nao-t4.* 之下」（其 TMPDIR 落在这里）
# 每例缓存根单独 mktemp（nao-t4.XXXX，比原缓存根短 2 字符）：既保持实验根形态（cases/27 扫描判据），
# 又不撑爆 cases/32 真 herdr socket 的 sun_path 108 上限。
T4_CASE_RUN_META="$(mktemp -d "$T4_CACHE_PARENT/t4.XXXXXX" 2>/dev/null)" || {
  printf 'T4 runner 元数据目录创建失败（mktemp: %s/t4.XXXXXX）\n' "$T4_CACHE_PARENT" >&2
  exit 1
}
T4_CASE_CACHE_ROOT="$(mktemp -d "$T4_CACHE_PARENT/nao-t4.XXXX" 2>/dev/null)" || {
  printf 'T4 runner 用例缓存根创建失败（mktemp: %s/nao-t4.XXXX）\n' "$T4_CACHE_PARENT" >&2
  exit 1
}
_t4_meta_cleanup() {
  [ -n "${T4_CASE_RUN_META:-}" ] && _t4_rm_cache_dir "$T4_CASE_RUN_META"
  [ -n "${T4_CASE_CACHE_ROOT:-}" ] && _t4_rm_cache_dir "$T4_CASE_CACHE_ROOT"
  return 0
}
if t4_marker_acquire; then
  # 链在既有 EXIT trap 前面（T524 的缓存生命周期必须最后跑且拿到原 $?）：收掉自己的 marker 不改 rc
  trap '_t4_rc=$?; t4_marker_release; _t4_meta_cleanup; ( exit "$_t4_rc" ); t4_cache_cleanup' EXIT
else
  printf 'T4-MARKER-WARN: 活性标记写不了（%s）⇒ 带外清理无 marker 可依（读数可信性不受影响）\n' "$T4_MARKER_FILE" >&2
  trap '_t4_rc=$?; _t4_meta_cleanup; ( exit "$_t4_rc" ); t4_cache_cleanup' EXIT
fi

# 孤儿 sweep（#96 P2 缺陷修复）：herdr server 用 setsid 脱离进程组 ⇒ 失败/被中断的跑次会遗留常驻 server。
# 起跑前清扫「死 run 遗留」并 stop；**不碰用户 ~/.config/herdr**、**不碰活 run 的 cache**（防并发互杀）。
# 只在真扫到东西时说一句话（零输出 = 干净现场）。
source "$HERE/lib-backend.sh"
if be_sweep_orphans; then
  if [ "${BE_SWEEP_EFFECT:-0}" -gt 0 ]; then
    printf '孤儿 sweep: 停掉死 run 遗留的 herdr server %d 个（活 run 跳过 %d / 非实验根跳过 %d）\n' \
      "$BE_SWEEP_EFFECT" "$BE_SWEEP_SKIPPED_LIVE" "$BE_SWEEP_SKIPPED_FOREIGN"
  fi
else
  printf '孤儿 sweep: WARN 有 %d 个遗留 server 停不掉（见上逐条点名；下次起跑重试）\n' "$BE_SWEEP_FAILED"
fi

declare -A results=()
declare -A running_pid=()

# 用例选择（保持 CASE_IDS 顺序；快档跳过项只登记状态不执行）
run_ids=()
for i in "${!CASE_IDS[@]}"; do
  id="${CASE_IDS[$i]}"
  if [ "$mode" = "case" ] && [ "$only" != "$id" ]; then continue; fi
  if [ "$fast" = 1 ] && [ -z "${FAST_SET[$id]:-}" ]; then results[$id]="FAST-SKIP"; continue; fi
  run_ids+=("$id")
done

# worker：每例独立 T4_CACHE_DIR（<nao-t4.XXXX>/<id>，路径比原缓存根更短/含 nao-t4 实验根段）
# 与 TMPDIR（<runner 短根>/tmp-<id>），隔离固定夹具名（例：cases/15 的 lab、cases/06 的 b1-*）；
# 日志同时写 run 根（既有口径 `$T4_CACHE_DIR/case-<id>.log`）与用例自己的 T4_CACHE_DIR/case-<id>.log
# （cases/27 自判读后者）。
_t4_case_worker() { # <id> <script>
  local id="$1" script="$2"
  local run_cache="$T4_CACHE_DIR"
  local case_cache="$T4_CASE_CACHE_ROOT/$id"
  local case_tmp="$T4_CASE_RUN_META/tmp-$id"
  local meta="$T4_CASE_RUN_META/m-$id"
  local log_root="$run_cache/case-${id}.log"
  local log_case="$case_cache/case-${id}.log"
  local t0=0 ns=0 rc=0 st=0
  mkdir -p "$case_cache" "$case_tmp" "$meta"
  if [ "$timings" = 1 ]; then t0="$(_t4_now_ns)"; fi
  if [ -z "$script" ]; then
    printf '%s\n' 'MISSING' > "$meta/status"
    printf '%s\n' 0 > "$meta/timing_ns"
    printf '%s\n' 1 > "$meta/done"
    return 0
  fi
  T4_CACHE_DIR="$case_cache" TMPDIR="$case_tmp" bash "$script" 2>&1 \
    | tee "$log_root" "$log_case" >/dev/null
  rc="${PIPESTATUS[0]}"
  if [ "$timings" = 1 ]; then
    ns=$(( $(_t4_now_ns) - t0 ))
    [ "$ns" -lt 0 ] && ns=0
  fi
  printf '%s\n' "$rc" > "$meta/rc"
  printf '%s\n' "$ns" > "$meta/timing_ns"
  printf '%s\n' 1 > "$meta/expected"
  # ① 身份自证：run 根缓存目录被整体删除 / 重建（inode 变）⇒ 读数作废
  if [ ! -d "$run_cache" ] || [ "$(stat -c '%d:%i' -- "$run_cache" 2>/dev/null || true)" != "$T4_CACHE_ID" ]; then
    printf '%s\n' 1 > "$meta/wiped"
  fi
  # ② 日志落地：两份日志都必须非空（tee 失败不改 ``PIPESTATUS[0]``）
  if [ ! -f "$log_root" ] || [ ! -s "$log_root" ] || [ ! -f "$log_case" ] || [ ! -s "$log_case" ]; then
    printf '%s\n' 1 > "$meta/loglost"
  fi
  case "$rc" in
    0) st="PASS" ;;
    1) st="FAIL" ;;
    77) st="SKIP" ;;
    78) st="BLOCKED" ;;
    124) st="FAIL(timeout)" ;;
    *) st="FAIL(rc=$rc)" ;;
  esac
  printf '%s\n' "$st" > "$meta/status"
  printf '%s\n' 1 > "$meta/done"
  return 0
}

# 独占用例（并行池里等槽位清空后单独跑）：真机 herdr/真 pi 的 27 与 32 对并发负载/用户环境快照敏感，
# 单跑以保持与串行基线同形（不以放大超时/放宽断言换稳定）。
EXCLUSIVE_CASES=(27 32)
declare -A EXCLUSIVE_SET=()
for id in "${EXCLUSIVE_CASES[@]}"; do EXCLUSIVE_SET[$id]=1; done

# 并行池：最多 $t4_jobs 个 worker 同时跑；按 CASE_IDS 顺序冲刷已完成用例（输出/汇总确定性）
t4_jobs="${t4_jobs:-4}"
run_total=${#run_ids[@]}
next_run=0
next_print=0
active_ids=()
exclusive_active=0
while [ "$next_print" -lt "$run_total" ]; do
  while [ "${#active_ids[@]}" -lt "$t4_jobs" ] && [ "$next_run" -lt "$run_total" ] && [ "$exclusive_active" -eq 0 ]; do
    id="${run_ids[$next_run]}"
    if [ -n "${EXCLUSIVE_SET[$id]:-}" ]; then
      [ "${#active_ids[@]}" -eq 0 ] || break
      script="$(ls "$HERE/cases/${id}-"*.sh 2>/dev/null | head -1)"
      _t4_case_worker "$id" "$script" &
      running_pid[$id]=$!
      active_ids+=("$id")
      exclusive_active=1
      next_run=$((next_run + 1))
      break
    fi
    script="$(ls "$HERE/cases/${id}-"*.sh 2>/dev/null | head -1)"
    _t4_case_worker "$id" "$script" &
    running_pid[$id]=$!
    active_ids+=("$id")
    next_run=$((next_run + 1))
  done
  # 冲刷已完成的队首（严格按 CASE_IDS 顺序）
  while [ "$next_print" -lt "$run_total" ]; do
    id="${run_ids[$next_print]}"
    meta="$T4_CASE_RUN_META/m-$id"
    [ -f "$meta/done" ] || break
    printf '\n===== 用例 %s: %s =====\n' "$id" "${CASE_TITLE[$id]:-}"
    log_root="$T4_CACHE_DIR/case-${id}.log"
    if [ -f "$log_root" ]; then cat "$log_root"; fi
    st="$(cat "$meta/status" 2>/dev/null || true)"
    [ -n "$st" ] || st="NOT_RUN"
    results[$id]="$st"
    if [ -f "$meta/wiped" ]; then
      if [ "$T4_CACHE_TRUST" = "1" ]; then
        printf 'T4-CACHE-WIPED: 用例 %s 期间缓存目录被删除/重建（起跑 inode=%s）⇒ 本次读数作废\n' \
          "$id" "${T4_CACHE_ID:-?}" >&2
      fi
      T4_CACHE_TRUST=0
    fi
    if [ -f "$meta/loglost" ]; then
      printf 'LOG_LOST: 用例 %s 的日志未写入（tee 失败 / 缓存目录不可写 / 路径不可写为普通文件）\n' "$id" >&2
      LOG_LOST_IDS+=("$id")
    fi
    if [ -f "$meta/expected" ]; then EXPECTED_IDS+=("$id"); fi
    if [ "$timings" = 1 ]; then
      tns="$(cat "$meta/timing_ns" 2>/dev/null || true)"
      _t4_timing_row "$id" "${tns:-0}"
    fi
    next_print=$((next_print + 1))
  done
  # 回收已完成的 worker 并释放并发槽位
  if [ "${#active_ids[@]}" -gt 0 ]; then
    keep_ids=()
    for aid in "${active_ids[@]}"; do
      if [ -f "$T4_CASE_RUN_META/m-$aid/done" ]; then
        wait "${running_pid[$aid]:-}" 2>/dev/null || true
        unset "running_pid[$aid]"
        if [ -n "${EXCLUSIVE_SET[$aid]:-}" ]; then exclusive_active=0; fi
      else
        keep_ids+=("$aid")
      fi
    done
    active_ids=()
    [ "${#keep_ids[@]}" -gt 0 ] && active_ids=("${keep_ids[@]}")
  fi
  [ "$next_print" -lt "$run_total" ] && sleep 0.05
done

# ③ 完整性地基：已跑例数 == 有日志份数 == 有收口行（`RESULT:` / `SKIP:`）份数；不齐 ⇒ 读数不完整（不静默）
INCOMPLETE_IDS=()
for id in "${EXPECTED_IDS[@]:-}"; do
  [ -n "$id" ] || continue
  log="$T4_CACHE_DIR/case-${id}.log"
  if [ ! -f "$log" ] || [ ! -s "$log" ]; then INCOMPLETE_IDS+=("$id"); continue; fi
  # T633：`BLOCKED:` 与 `RESULT:`/`SKIP:` 同权 —— 宽松模式（T4_ALLOW_MISSING=1）的用例收口行就是它；
  #   漏认 ⇒ BLOCKED 被误判「读数不完整」⇒ 落 rc=1，宽松模式的 78 在真实入口上等于没生效。
  grep -qE '^(RESULT:|SKIP:|BLOCKED:)' "$log" 2>/dev/null || INCOMPLETE_IDS+=("$id(未收口)")
done

printf '\n==================== T4 汇总 ====================\n'
fail=0; blocked=0; skip_cases=0; degrade_lines=0; note_lines=0; fast_skipped=0
# NOTE 白名单聚合（T531 · BR1/BR2）：逐条解析行首 `[NOTE]` 后的首个 token，合法性判定只在此处。
note_wl=(); note_bad=()
for i in "${!CASE_IDS[@]}"; do
  id="${CASE_IDS[$i]}"
  if [ "$mode" = "case" ] && [ "$only" != "$id" ]; then continue; fi
  st="${results[$id]:-NOT_RUN}"
  # 快档跳过：不计 PASS/SKIP、不计 FAIL，但汇总结算里**点名计数**（AC5/AC9，禁止静默）
  if [ "$st" = "FAST-SKIP" ]; then fast_skipped=$((fast_skipped + 1)); continue; fi
  log="$T4_CACHE_DIR/case-${id}.log"
  sub_skip=0; sub_degrade=0; sub_note=0
  if [ -f "$log" ]; then
    # 三类标记均行首锚定（`^[[:space:]]*`），避免行中提及字面被误计：
    #   [SKIP]（T513 内部标记）/ SKIP:（t4_skip）/ SKIP+空格（T517 子项标记）
    #   [DEGRADE]（t4_degrade）/ [NOTE]（t4_note）
    sub_skip="$(grep -cE '^[[:space:]]*(\[SKIP\]|SKIP[[:space:]:])' "$log" 2>/dev/null || true)"
    sub_degrade="$(grep -cE '^[[:space:]]*\[DEGRADE\]' "$log" 2>/dev/null || true)"
    sub_note="$(grep -cE '^[[:space:]]*\[NOTE\]' "$log" 2>/dev/null || true)"
  fi
  sub_skip="${sub_skip:-0}"; sub_degrade="${sub_degrade:-0}"; sub_note="${sub_note:-0}"
  if [ -f "$log" ] && [ "$sub_note" -gt 0 ]; then
    # 每行取 `[NOTE]` 后第一个非空 token（无 tag ⇒ 打印形态为 `(untagged)`，必不在白名单内）
    while IFS= read -r tag; do
      [ -n "$tag" ] || continue
      if t4_note_tag_registered "$tag"; then note_wl+=("$id:$tag"); else note_bad+=("$id:$tag"); fi
    done < <(sed -nE 's/^[[:space:]]*\[NOTE\][[:space:]]*([^[:space:]]*).*/\1/p' "$log" 2>/dev/null)
  fi
  printf '  %s  %-12s %s\n' "$id" "$st" "${CASE_TITLES[$i]}"
  case "$st" in
    PASS|SKIP) ;;       # 白名单：仅 PASS/SKIP 视为通过
    BLOCKED) blocked=1 ;;
    *) fail=1 ;;        # FAIL* / MISSING / NOT_RUN / 未知值 一律 rc≠0
  esac
  if [ "$st" = "SKIP" ] || [ "$sub_skip" -gt 0 ]; then skip_cases=$((skip_cases + 1)); fi
  degrade_lines=$((degrade_lines + sub_degrade))
  note_lines=$((note_lines + sub_note))
done
join_by() { local sep="$1" out="" x; shift; for x in "$@"; do out="${out:+$out$sep}$x"; done; printf '%s' "$out"; }
printf '  ---\n'
printf '  SKIP=%d · DEGRADE=%d · NOTE=%d\n' "$skip_cases" "$degrade_lines" "$note_lines"
printf '  （SKIP 含用例内 [SKIP]/SKIP: 行；DEGRADE=能力降级，默认豁免、full 计分；NOTE 按白名单分轴）\n'
if [ "$fast" = 1 ]; then
  printf '  快档：白名单已跑 %d 例 · 跳过 %d 例（真机类/重档；清单见起跑段与 -v；未覆盖声明同处）\n' \
    "${#FAST_CASES[@]}" "$fast_skipped"
fi
if [ "${#note_wl[@]}" -gt 0 ]; then
  printf '  NOTE 白名单命中（%d 条）：%s\n' "${#note_wl[@]}" "$(join_by ' · ' "${note_wl[@]}")"
else
  printf '  NOTE 白名单命中（0 条）：无\n'
fi
if [ "${#note_bad[@]}" -gt 0 ]; then
  printf '  NOTE 非白名单（%d 条）：%s\n' "${#note_bad[@]}" "$(join_by ' · ' "${note_bad[@]}")"
  if [ "$T4_REQUIRE_FULL" != "1" ]; then
    printf '  WARN: 非白名单 NOTE（非 full 仅警告，不阻断；T4_REQUIRE_FULL=1 时判 FAIL）\n'
  fi
fi

if [ "$timings" = 1 ]; then
  printf '\n==================== T4 耗时 ====================\n'
  printf '  [TIMING] 合计 %ss · %d 例（每例一行见上）\n' "$(_t4_fmt_ns "$timing_ns_total")" "${#timing_rows[@]}"
fi

# 最终 rc 与三态 disposition 先算好，保证打印与磁盘实况一致（BR6）：
# 清理在 EXIT trap 内执行（BR5），此处预告 disposition，退出后即为实况。
# 读数可信性优先于其它判定（根因先报）：不可信 / 不完整 ⇒ rc=1，且**不得**按缺日志计数当正常读数
final_rc=0
if [ "${T4_CACHE_TRUST:-1}" != "1" ] || [ "${#INCOMPLETE_IDS[@]}" -gt 0 ]; then final_rc=1
elif [ "$fail" = "1" ]; then final_rc=1
elif [ "$blocked" = "1" ]; then final_rc=2
elif [ "$T4_REQUIRE_FULL" = "1" ] && [ "$((skip_cases + degrade_lines))" -gt 0 ]; then final_rc=1
elif [ "$T4_REQUIRE_FULL" = "1" ] && [ "${#note_bad[@]}" -gt 0 ]; then final_rc=1
fi
if [ "${T4_CACHE_OWNED:-0}" != "1" ]; then
  disposition="用户提供 · 不删"
elif [ "${T4_KEEP_CACHE:-0}" = "1" ]; then
  disposition="已保留（T4_KEEP_CACHE=1）"
elif [ "$final_rc" = "0" ]; then
  disposition="已清理"
else
  disposition="已保留：失败证据"
fi
printf '缓存目录: %s（%s）\n' "$T4_CACHE_DIR" "$disposition"

if [ "$final_rc" = "1" ]; then
  if [ "${T4_CACHE_TRUST:-1}" != "1" ]; then
    printf 'RESULT: FAIL(读数不可信)\n'
    printf '  原因: 缓存目录在本次 run 期间被删除/重建（起跑 inode=%s，现 inode=%s）—— 本次 PASS/SKIP/NOTE 计数一律不得引用\n' \
      "${T4_CACHE_ID:-?}" "$(stat -c '%d:%i' -- "$T4_CACHE_DIR" 2>/dev/null || echo 已消失)"
    if [ "${#INCOMPLETE_IDS[@]}" -gt 0 ]; then
      printf '  连带: 读数不完整 —— 缺/未收口 %d 例: %s\n' "${#INCOMPLETE_IDS[@]}" "$(join_by ' ' "${INCOMPLETE_IDS[@]}")"
    fi
    if [ "${#LOG_LOST_IDS[@]}" -gt 0 ]; then
      printf '  连带: LOG_LOST %d 例: %s\n' "${#LOG_LOST_IDS[@]}" "$(join_by ' ' "${LOG_LOST_IDS[@]}")"
    fi
  elif [ "${#INCOMPLETE_IDS[@]}" -gt 0 ]; then
    printf 'RESULT: FAIL(读数不完整)\n'
    printf '  原因: 已跑 %d 例，日志缺/未收口 %d 例: %s\n' \
      "${#EXPECTED_IDS[@]}" "${#INCOMPLETE_IDS[@]}" "$(join_by ' ' "${INCOMPLETE_IDS[@]}")"
    if [ "${#LOG_LOST_IDS[@]}" -gt 0 ]; then
      printf '  LOG_LOST %d 例: %s（tee 失败不改 PIPESTATUS[0] ⇒ 旧实现会静默判 PASS）\n' \
        "${#LOG_LOST_IDS[@]}" "$(join_by ' ' "${LOG_LOST_IDS[@]}")"
    fi
  elif [ "$fail" = "1" ]; then
    printf 'RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）\n'
  elif [ "$((skip_cases + degrade_lines))" -gt 0 ]; then
    printf 'RESULT: FAIL（T4_REQUIRE_FULL=1 且 SKIP=%d + DEGRADE=%d >0 —— 发布前置要求两者均为 0）\n' "$skip_cases" "$degrade_lines"
  else
    printf 'RESULT: FAIL（T4_REQUIRE_FULL=1 且 NOTE 非白名单 %d 条 —— 发布前置要求非白名单 NOTE 为 0；点名: %s）\n' \
      "${#note_bad[@]}" "$(join_by ' · ' "${note_bad[@]}")"
    printf '  （登记新 tag 需同时改 lib.sh 的 T4_NOTE_TAGS + tests/README.md「NOTE 白名单」；或改用 t4_degrade/t4_skip 表达能力缺失）\n'
  fi
  exit 1
fi
if [ "$final_rc" = "2" ]; then
  printf 'RESULT: BLOCKED（T2 产物缺失；仅宽松 T4_ALLOW_MISSING=1 下出现）\n'
  exit 2
fi
printf 'RESULT: PASS（SKIP=%d · DEGRADE=%d · NOTE=%d · NOTE白名单=%d）\n' \
  "$skip_cases" "$degrade_lines" "$note_lines" "${#note_wl[@]}"
exit 0
