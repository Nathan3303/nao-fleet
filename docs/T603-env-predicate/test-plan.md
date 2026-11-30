# T603 测试判据设计 —— 三形态矩阵 / AC8 变异 / AC5-AC6 env 断言 / SKIP 阈值语义

- 状态：**判据设计（口径先行，不落地）** · 日期：2026-11-30 · Owner：qa
- 指针：PRD `docs/T603-env-predicate/prd.md` §五/§七/§九 · Issue [#301](https://github.com/Nathan3303/nao-fleet/issues/301) · 分支 `feat/301-env-predicate` · 开工卡 `docs/T603-env-predicate/kickoff.md`
- 落地归 `rd-infra`（用例/夹具/spawn 注入）；本文件**零代码改动**，只给判据、矩阵、变异与复现命令。
- 体例：本文件 500+ 行（超出常规篇幅）—— 按 §一…§十二 分节承载「矩阵 / 五态 / 变异 / 夹具 / 阈值」五类判据，**不构成新默认**。

## TL;DR（四块结论 + 二轮补充）

1. **三形态矩阵**：只有 `cases/27` 真形态敏感（app 红 / TUI 绿，实测）；`cases/32`、`cases/41` 三形态**同数字**，红因是**夹具前提缺失**而非形态 —— 按「环境既有 ⇒ SKIP」处置会把夹具缺陷洗成免检证，必须补夹具前提。
2. **AC8 变异**：两变异（`M1 无条件执行` / `M2 无条件跳过`）用「前提谓词真值表」判是否必红（M1 在 app/CI 行红、M2 在 TUI 行红）＋ 行为级复跑；只做「条纹改回」而不建谓词单点，AC8 不可证。
3. **AC5/AC6**：AC5 的「恰 1 次」只能判在 **payload 层**（进程 env 是映射，`env` 每键恰一行，"次数"在 env 层不可观测）；TUI 负控判 payload 中 `NAO_TERMINAL=` 出现 0 次。
4. **阈值语义**：现成机制已够（`[SKIP]`/`SKIP:` 行已计入 `T4_REQUIRE_FULL=1` 的 `skip_cases`，SKIP>0 ⇒ rc=1）；**不新增白名单**，禁 NOTE 替代、禁把 27/41 拉进 `FAST_CASES`。
5. **二轮补充（2026-11-30）**：真 TUI 取证 = 用户执行**单行命令**（§十一）；AC1a/AC1b/AC9 的阶段 2 判据（含整例跳过负控、SKIP 站点 allowlist、矛盾守卫三态）见 §十二。

> 表格说明：本仓文档默认不用表格；此处矩阵按派单要求（行 = 形态、列 = 用例）保留表格，其余为清单/正文。

---

## 一、范围与取证能力（先说能测什么）

**本轮测**：`cases/27`、`cases/32`、`cases/41` 的判据分层设计、三形态期望、AC8 变异设计、AC5/AC6 env 判据、阈值语义。
**本轮不测**：全量 `npm test` / `test:t4:full`（留验收轮，攒批口径）；不测落点 B（AC7 —— arch 已判「本单不做 B」见 `design.md` §零，仅留最小冲突守卫待 PM D1）；不测真 desktop app 的 UI 收养效果（人工验收面）。

### 1.1 前提二分（本设计的核心口径，PRD 未写，建议补入 §五）

| 前提种类 | 谁能提供 | 缺了怎么判 | 为什么 |
| :--- | :--- | :--- | :--- |
| **环境前提**（机器形态：TUI 端点 / app 三件套 / CI 三无） | 测试**造不出** | **SKIP + 原因行** | 真实形态由宿主决定；强造 = 拿隔离端点自证 |
| **夹具前提**（私有 herdr session / trust-gated 仓库 / 桩 pi / hc 替身） | 测试**必须**造 | **夹具自检断言（缺则红）** | 夹具前提缺失是**测试资产缺陷**；若改判 SKIP，等于"长期跳过"重犯「长期红」同款病 |
| **被测行为** | — | **FAIL** | 前提齐了但不符 = 真回归 |

一句话：**只有第一种允许 SKIP**。`32`/`41` 的红因属第二种 ⇒ 修夹具（PASS），不是 SKIP。

### 1.2 本机取证能力（2026-11-30 实测）

- app 形态：**可测**（本机 fleet 终端 HC_* 齐备、`HERDR_ENV` 未设）。
- CI 形态：**可测**（`env -u` 清六键即可合成）。
- TUI 形态：**只可"形似"合成**（另起私有 herdr 会话 + `HERDR_ENV=1` + 真 socket）。真 TUI pane 不可得（本机无 TUI 形态）⇒ **AC2 的"真 TUI 列"本机不可取证**，见 §八.2。
- 真 `hc`：可用（`command -v hc` 有解析，如 `$HOME/.local/bin/hc`；app core socket = `$XDG_RUNTIME_DIR/herdr-core/default.sock`）⇒ AC5 可真 env 取证，但**必须私有 core**（`XDG_RUNTIME_DIR`/`XDG_STATE_HOME`/`HC_SESSION`），不碰用户 core。

---

## 二、先红基线（本轮实测，非转抄）

命令：`bash tests/t4/run.sh --case <27|32|41>`（app 形态，即本机 fleet 终端 env；`run.sh` 内部固定 `NAO_TERMINAL=herdr`）。

| 用例 | 形态 | 结论 | 已执行断言 | 失败断言（逐字） | 证据 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 27 | app（实测） | FAIL 1 | 19（18 PASS + 1 FAIL） | `生产端点不可判定：herdr 后端需要 HERDR_SOCKET_PATH（或可派生的 HERDR_SESSION），实际均空 —— fail loud，不静默跳过` | `/tmp/nao-t4.PfWyop/case-27.log` |
| 27 | TUI 形似（实测） | **PASS** | 65 | 无 | `/tmp/nao-t4.CcEkNy/case-27.log` |
| 27 | CI（实测） | FAIL 1 | 19（18 + 1） | 同 app 一条（逐字相同） | `/tmp/nao-t4.zsACcR/case-27.log` |
| 32 | app（实测） | FAIL 2 | 92（90 + 2）· NOTE=1（`32:backend-gate` 白名单） | `⑦' 反证：超时输出点名「pi 的 Trust project folder? 提示」…（未包含: Trust project folder）` / `⑦' 反证：指路给出可执行处置（预置 defaultProjectTrust=always）（未包含: defaultProjectTrust=always）` | `/tmp/nao-t4.9aL4hN/case-32.log` |
| 32 | TUI 形似（实测） | FAIL 2 | 92 | 同上两条（逐字相同） | `/tmp/nao-t4.ULOCY3/case-32.log` |
| 32 | CI（实测） | FAIL 2 | 92 | 同上两条（逐字相同） | `/tmp/nao-t4.qdjwkb/case-32.log` |
| 41 | app（实测） | FAIL 1 | 74（73 + 1） | `⑤ 非 cleanup 子命令带 -S ⇒ 仍 rc=2（既有守卫保留，同一口径）（期望=2 实际=3）` | `/tmp/nao-t4.3jjqzg/case-41.log` |
| 41 | TUI 形似（实测） | FAIL 1 | 74 | 同上一条（逐字相同） | `/tmp/nao-t4.CcEkNy/case-41.log` |
| 41 | CI（实测） | FAIL 1 | 74 | 同上一条（逐字相同） | `/tmp/nao-t4.LJcbvt/case-41.log` |

**四条必须写进验收结论的事实**：

1. **27 的 app 形态红会截断覆盖**：`t4_exit` 在锚点后早退 ⇒ 只执行 19 条，其后 **46 条**（隔离 / 零渗透 / 孤儿 sweep / 拆场 / 零残留）根本没跑。⇒ 分层必须用**段内 `[SKIP]` 继续执行**，不能用整例 `t4_skip`（PRD §九允许 SKIP，但整例 SKIP 会把 46 条一起丢掉）。
2. **32 不是"pi 文案漂移"**（订正 `docs/reports/583c-qa.md` §1.8 的表述）：**截至 pi 1.6.0**（2026-11-30 实测）二进制里仍有 `Trust project folder?`；红因是**夹具仓库是空目录**，该版 pi 只在存在 trust-gated 资源（`.pi` / `.agents/skills`）时才弹信任门。实测反证见 §三.2。
3. **CI 与 app 同数字**（实测 9 格全满）：`27` 19/1、`32` 92/2、`41` 74/1 在 app 与 CI 两列**逐字相同** ⇒ 本机的"app 形态"并不是这些红的成因，形态轴只对 `27` 的端点锚有效。
4. **41 的 ⑤ 在任何形态都红**：`cases/41` 的 `c41()` 与每条 `t4_run_in_dir` 都带 `env "${T4_HERDR_UNSET_ARGS[@]}"`（自己把前提清了）⇒ 与形态无关。实测有前提时 rc=2、无前提时 rc=3（§三.3）。

**TUI 形似复现命令**（同名不同根的私有会话；锚点必须在 run.sh 的 cache 之外，否则 27 会拿隔离端点自证）：

> ⚠️ **命名有坑（本轮实测踩到）**：夹具根**不要**用 `nao-t4.*` 段 —— `run.sh` 起跑孤儿 sweep 会把「含 `nao-t4.*` 段 / 在 `BE_CACHE_ROOT` 下」的根判成**死 run 遗留**并 `session stop` 掉，用例随即报「SOCKET 不存在（stale env？）」（本轮实测：`孤儿 sweep: 停掉死 run 遗留的 herdr server 1 个` ⇒ case27 rc=1 PASS=18）。改用不带该段的路径（如 `/tmp/qa603-tui-anchor`）即 `rc=0 PASS=65`。

```bash
export T4_ROOT=$PWD; source tests/t4/lib.sh; source tests/t4/lib-backend.sh
EXT="/tmp/nao-t4.tui-$$"; BE_CACHE_ROOT="$EXT"
be_init "$EXT/lab" "nao-t4-tui-$$" && be_start_server >/dev/null
SOCK="$BE_CFGROOT/herdr/sessions/$BE_SESSION/herdr.sock"
env HERDR_ENV=1 "HERDR_SESSION=$BE_SESSION" "HERDR_SOCKET_PATH=$SOCK" \
  bash tests/t4/run.sh --case 27          # 期望 PASS（65 PASS / 0 FAIL）
be_teardown; rm -rf "$EXT"
```

---

## 三、三形态矩阵（逐格：修前现状 / 修后期望 + 原因文案逐字要求）

形态定义（**判据键不含 `NAO_TERMINAL`** —— `run.sh:222` 恒导出 `NAO_TERMINAL=herdr`，拿它判形态必然误判）：

- `TUI` = `HERDR_ENV=1` ∧ `HERDR_SESSION` 合法 ∧ `HERDR_SOCKET_PATH` 在 `$XDG_CONFIG_HOME/herdr/sessions/<s>/` 下 ∧ 端点可达（protocol=22）
- `app` = `HC_SCOPE` / `HC_TERMINAL_ID` / `HC_TERMINAL_SOCKET` 任一在场 ∧ 无 `HERDR_ENV`
- `CI` = 以上六键全空
- **共现（两类都在）已实测存在**（来源 `docs/T603-env-predicate/design.md` §四：从 app 终端起的 herdr TUI pane 整段生命周期继承 `HERDR_ENV=1` + `HC_*`）⇒ 测试侧谓词**必须 TUI 优先**（见 `HERDR_ENV=1` ⇒ `tui`，不论 `HC_*` 是否在场），否则在 TUI pane 内跑 27 会被误判成 app 而假 SKIP。
- `conflict` 只属**产品侧** AC7 的语义（arch 判「本单不做 B」⇒ 本轮不激活）；测试侧不引入 `conflict` 分支，但须把共现事实打成一行记录（`form=tui(+HC_*)`），禁静默。

### 3.1 `cases/27`（后端抽象层自检）

| 形态 | 修前（实测） | 修后期望 | 原因文案逐字要求 |
| :--- | :--- | :--- | :--- |
| TUI | PASS（65/0） | **PASS**（65 + 新增谓词正控断言） | 无 SKIP 行 |
| app | FAIL 1（19 条后早退） | **`[SKIP]` + 原因行**，其余 46+ 条继续执行并 PASS | 见下 `R27` |
| CI | FAIL 1（实测，与 app 同款） | 同 app | 见下 `R27` |

- **判据 `M27-A1`**（作用域：**整段**「生产端点锚」= 现 3 条独立判据：非空 / 存在 / 不在实验根内）
  - 修后：app/CI 打印**恰 1 行** `  [SKIP] 生产端点锚：本形态无 herdr TUI 生产端点（缺 HERDR_SOCKET_PATH 且缺 HERDR_SESSION；form=<app|none>）⇒ 渗透对照面不可判定`
  - 逐字要求：必须含 `生产端点锚`（段名）+ `HERDR_SOCKET_PATH` + `HERDR_SESSION`（点名缺哪个变量）+ `form=app|form=none`（点名形态）+ `不可判定`；**禁**写「视情况」；TUI 形态下该行计数必须为 **0**。
  - 命令 / 期望 / 判据：
    ```bash
    env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH HC_SCOPE=x HC_TERMINAL_ID=t0 \
      HC_TERMINAL_SOCKET="$XDG_RUNTIME_DIR/herdr-core/default.sock" \
      bash tests/t4/run.sh --case 27 2>&1 | tee /tmp/m27-app.log
    grep -cE '^  \[SKIP\] 生产端点锚：.*HERDR_SOCKET_PATH.*HERDR_SESSION.*form=app' /tmp/m27-app.log   # 期望 1
    grep -c '^  \[FAIL\]' /tmp/m27-app.log                                                            # 期望 0
    # 期望 ≥ 63（= TUI 基线 65 PASS − 本组 2 条显式断言：锚点 ≠ 实验目录 / 快照 diff；实现若增删断言须按实测重算，禁硬编码）
    grep -c '^  \[PASS\]' /tmp/m27-app.log
    ```
- **判据 `M27-A2`**（作用域：**某行** = 生产端点快照 diff 断言）
  - 修后：app/CI 打印 `  [SKIP] 生产端点快照：同 M27-A1（无生产端点 ⇒ 快照 diff 无意义，不当绿灯）`；TUI 恒 PASS。
  - 判据：`grep -c '^  \[SKIP\] 生产端点快照：' == 1`（app/CI）· `== 0`（TUI）· 全形态 `[FAIL] == 0`。
- **收口断言（防"三形态都 SKIP"）**：`grep -cE '^  \[SKIP\]'` 在 TUI 形态必须为 **0**，在 app/CI 必须**恰 2**（A1+A2）。这是矩阵自检，写进用例内（见 §五 M2）。
- **早退禁令**：`t4_bad … && t4_exit` 形态的锚点判据必须改为"谓词 + 段内 SKIP 继续"；判据：修后 app 形态执行断言数 ≥ 63（现状 19）。

### 3.2 `cases/32`（真机整轮 herdr）

| 形态 | 修前（实测） | 修后期望 | 原因文案逐字要求 |
| :--- | :--- | :--- | :--- |
| TUI | FAIL 2（90/2，92 条） | **PASS**（92 条，0 SKIP 0 FAIL） | 无 SKIP 行（夹具前提 ⇒ 不许 SKIP） |
| app | FAIL 2（同数字） | **PASS**（同上） | 同上 |
| CI | FAIL 2（实测：本机有 herdr ⇒ 跑到同两条红）；真 CI 无 herdr / protocol≠22 时走整例 `SKIP`（现成 `t4_skip`，属环境前提） | 有 herdr ⇒ **PASS**（92 条）；无 herdr ⇒ `SKIP` + 原因行（含版本/协议号） | `herdr protocol=<x> ≠ 22` / `环境缺少 herdr`（现成文案已达标） |

- **判据 `M32-A1`**（作用域：**某字段** = ⑦' 反证夹具的 `$NEG_LAB/repo` 内容）
  - 夹具前提：`$NEG_LAB/repo/.agents/skills/demo/SKILL.md` 必须在场（触发 pi 信任门）。
  - **夹具自检断言（先断扫描面，再判行为）**：`pane read` 的屏幕文本必须含 `Trust project folder`；不含 ⇒ **FAIL**（夹具腐败），**禁 SKIP**。
  - **实测反证**（本轮已跑，证明前提可确定性提供）：空 repo ⇒ 指路 0 次；加 `.agents/skills/demo/SKILL.md` ⇒ `ensure` 输出 `grep -c 'Trust project folder'` = **1**，pane 文本含 `Trust project folder?`。
  - 修后两条断言（原文不动）：`超时输出含 Trust project folder` / `含 defaultProjectTrust=always` ⇒ 三形态均 PASS。
  - 命令 / 期望 / 判据：
    ```bash
    bash tests/t4/run.sh --case 32 2>&1 | tee /tmp/m32.log
    grep -c '^  \[FAIL\]' /tmp/m32.log            # 期望 0
    grep -c 'Trust project folder' /tmp/m32.log   # 期望 ≥2（夹具自检 1 条 + 指路 1 条）
    ```
- **判据 `M32-A2`**（作用域：**整段** = 就绪门七条件的分层归属，见 §四.2）—— 这条决定"32 会不会变成只要超时就 SKIP"。

### 3.3 `cases/41`（纯 herdr 化 · fail loud 三态）

| 形态 | 修前（实测） | 修后期望 | 原因文案逐字要求 |
| :--- | :--- | :--- | :--- |
| TUI | FAIL 1（73/1） | **PASS**（74/0） | 无 SKIP 行（**⑤ 不得有 SKIP 分支**，见下） |
| app | FAIL 1（73/1） | **PASS**（74/0） | 同上 |
| CI | FAIL 1（实测；替身不需要真 herdr ⇒ 三形态同款） | **PASS**（74/0） | 同上 |

- **判据 `M41-A1`**（作用域：**某行** = ⑤ `status -S` 的 rc 断言）
  - 修法（**唯一允许**的修法）：夹具给前提 —— 在 `herdr-double` 上起一个私有会话场（`be_init "$LAB" lab` + `be_start_server`，替身已答 `api schema` = `protocol: 22`），⑤ 调用时带 `HERDR_ENV=1 HERDR_SESSION=lab HERDR_SOCKET_PATH=$BE_CFGROOT/herdr/sessions/lab/herdr.sock`；**不要**改成 SKIP。
  - **实测**（本轮）：同形命令 `env HERDR_ENV=1 … status -S /tmp/x` ⇒ **rc=2**（替身，无需真 herdr）；无前提 ⇒ rc=3（与现红一致）。
  - 注意顺序：⑤ 现值在 `cases/41` 的 `be_init`/`be_ensure_scene`（⑦）之前执行 ⇒ 需把 ⑤ 移到私有场建立之后（或在其前补一次 `be_init`+`be_start_server`），否则前提仍缺。
  - 判据：`grep -c '^  \[FAIL\]' == 0` 且 ⑤ 判据行以 `[PASS]` 开头（`grep -c '^  \[PASS\] ⑤ 非 cleanup 子命令带 -S'` == 1）。
  - **打回条件**：若 RD 给 ⑤ 加 SKIP 分支而不补前提 ⇒ AC2（变异必红）在该形态失效（改坏 `-S` 守卫也绿）⇒ 打回。
- **判据 `M41-A2`**（作用域：**整段** = ①②③④⑥ 的 fail loud 组）—— 现状已三形态 PASS，不得因本次改造回归（`grep -c '^  \[FAIL\]' == 0`）。

### 3.4 矩阵自检（矩阵本身也要有判据）

1. **每格有结论**：3 例 × 3 形态 = 9 格，逐格 `PASS | SKIP+原因 | FAIL`，禁空格（QA 报告逐格列，不许合并成"三例已修"）。
2. **SKIP 总量上限**：**每列** SKIP 行数必须 = 2（`27` 的 A1+A2）或 0（`32`/`41`），且 `TUI` 列必须全 0。任一行 >2 或 TUI 列 >0 ⇒ 说明分层漏到了"一刀切跳过"。
3. **PASS 数不得下降**（PASS 与"执行断言数"两轴分开报）：TUI 列 PASS = `27` 65 / `32` 90 / `41` 73，执行断言数 = 65 / 92 / 74（= PASS + FAIL），低于基线 ⇒ 打回。

---

## 四、各态 wired 断言（五态逐条）

口径（PM 派单 + `checklists/qa.md`）：**前提探测的五态都必须落到 PASS（前提在 ⇒ 继续执行）或 `[SKIP]`+原因行；禁 FAIL、禁中止（含禁挂死）**。FAIL 只允许出现在"前提已满足 ∧ 被测行为不符"，并须在用例内标注为行为类。

### 4.1 `27` 的生产端点锚（整段）

1. **成功**（TUI：`HERDR_SOCKET_PATH` 非空 + 存在 + 不在实验根内）⇒ 三条真判据执行 ⇒ **PASS**。
2. **失败有输出**（端点存在但 `stat`/`ls` 报错，如权限）⇒ 快照取到空 ⇒ 必须 `[SKIP]`+原因行（点名路径 + `stale/权限`），**禁 PASS**（空 ↔ 空 diff 是真空转），禁 FAIL。
3. **失败无输出**（路径存在但读取静默失败 / `realpath` 失败）⇒ 同上 `[SKIP]`，原因行必须点名"取不到快照"。
4. **无凭据**（`HERDR_SOCKET_PATH` 与 `HERDR_SESSION` 均空 = app/CI）⇒ `[SKIP]`（M27-A1 文案）。
5. **超时**（`stat` 挂住，如 NFS）⇒ 每条探测必须带 `timeout 5`；超时 ⇒ `[SKIP]` + 原因行含 `超时` 与秒数。**禁**让整例挂住。

### 4.2 `32` 的端点五态 + 就绪门七条件归属

**(a) 端点五态**（会话起/ensure 的每次交互；每态都要有 wired 断言，结论只能是 PASS 或 `[SKIP]`+原因行，禁 FAIL、禁中止）：

| 态 | 夹具/环境怎么让它发生 | 结论要求 | 断言形态（作用域） |
| :--- | :--- | :--- | :--- |
| 成功 | 私有 server 就绪（`be_start_server`） | **PASS** | `session-start rc=0` + `socket 存在`（整段） |
| 失败有输出 | 替身旋钮 `run_fail` / 真 herdr 拒绝 | 归入七条件判定：前提类 ⇒ `[SKIP]`+原因行；行为类 ⇒ FAIL | 断言文本必须含后端回显的首行（某字段） |
| 失败无输出 | `pi_seq=0` 之类静默不满足 | `[SKIP]`+原因行（点名缺哪条信号 + rc） | 七条件逐条断言（整段） |
| 无凭据 | 无 `herdr` 二进制 / 无 protocol 22 | 整例 `SKIP`+原因行（现成文案含版本/协议号） | `RESULT`/`SKIP:` 行（整例） |
| 超时 | 就绪门 5s / ensure 90s 到点 | `[SKIP]`+原因行（点名 wall-clock 与轮询参数：`50×0.1s` / `5000ms`） | 超时结论行（某行） |

**(b) 七条件归属**（决定“超时即 SKIP”会不会敲掉真回归）：

| 就绪门条件 | 缺了属哪类 | 结论要求 |
| :--- | :--- | :--- |
| `herdr` 不在 PATH / protocol ≠ 22 | 环境前提 | 整例 `SKIP` + 原因行 |
| `agent_session == null` / `screen_detection_skipped != true` | 环境前提（pi-herdr 集成契约面） | `[SKIP]` + 原因行点名缺哪条信号（与 §4.2a “失败无输出”同一断言） |
| 信任门截停（屏幕命中 `Trust project folder`） | 夹具前提 | **FAIL**（夹具自检 `M32-A1`） |
| `pane` 不存在 / `argv --name` ≠ 期望 / `agent_status` ≠ idle（其余信号齐备） | 被测行为 | **FAIL** |

> 反向要求：不得把整条就绪门超时一律 SHOW 成 `[SKIP]` —— 必须先按上表把“缺哪条”点名，再定类；只写“超时”而不点名条件的跳过行 ⇒ 打回。

### 4.3 `41` 的 ⑤（某行；五态均须 wired）

前提由**夹具**提供（§3.3），因此五态里 4/5 两态断言的是**契约行为**（而非环境缺失），全部应为 PASS：

1. **成功**（私有场在 + 守卫在）⇒ `status -S` rc=**2** ⇒ **PASS**。
2. **失败有输出**（守卫被改坏：rc 非 2 且 stderr 有指路）⇒ **FAIL**（行为类；AC2 变异点）。
3. **失败无输出**（rc 非 2 且 stderr 空）⇒ **FAIL**（静默失败比报错更重）。
4. **无凭据**（显式 `env -u HERDR_ENV` 跑同一条）⇒ 断言 `rc=3` ∧ stderr 含 `HERDR_ENV=1 缺失` ⇒ **PASS**（前提闸门按契约工作；这是 wired 正控，不是 SKIP）。
5. **超时**（`timeout 60` 到点）⇒ 打一条 **FAIL** 并点名耗时，**继续跑后续断言**（不 `exit`）；禁中止整个用例。

> 与 §3.3 打回条件的关系：⑤ 不引入 SKIP 分支；4 号态断言的是“前提闸门先于 -S 守卫”这一**现行序秩序**，它与 `M41-A1`（前提齐 ⇒ rc=2）共同钉死两条路径，二者互不掩盖。

---

## 五、AC8 变异设计（两变异 × 真值表 + 行为级）

AC8 要证的是"分层不是障眼法"。**前提**：SKIP 判定必须收进**单一谓词函数**（下文 `t4_premise`），否则"改回无条件执行/跳过"没有单点可改，AC8 不可证。

### 5.1 谓词契约（RD 落地的接口面，本文件只定契约）

- `t4_form` → `tui|app|none|conflict`（**纯函数**，只读 `HERDR_ENV`/`HERDR_SESSION`/`HERDR_SOCKET_PATH`/`HC_*`；**禁读 `NAO_TERMINAL`**）
- `t4_premise tui_prod_endpoint` → `0`（在）/ `1`（缺），并置 `T4_PREMISE_REASON`（逐字原因行）
- `t4_skip_premise <desc> <scope>` → 打印 `  [SKIP] <reason>（作用域：<scope>）`（**必须**走这个标记；`t4_info`/`t4_note` 印原因 = 免检 ⇒ 打回）
- 注入点：`T4_ENVPRED_LIB`（默认 `tests/t4/lib-envform.sh`），供变异副本替换（与 `T4_BACKEND_LIB` 同型先例）。

### 5.2 两变异与必红断言

- **M1「无条件执行」**（`t4_premise` 恒 `return 0`）
  - 必红断言：**app / CI 行** —— 真值表期望 `1`（缺），实得 `0` ⇒ 探针 FAIL 并点名 `form=app tui_prod_endpoint`。
  - 行为级：`--case 27` 在 app 形态由 `PASS+SKIP` 变 `FAIL`（锚点断言炸出），`grep -c '^  \[FAIL\]' >= 1`。
- **M2「无条件跳过」**（`t4_premise` 恒 `return 1`）
  - 必红断言：**TUI 行** —— 真值表期望 `0`（在），实得 `1` ⇒ 探针 FAIL 并点名 `form=tui`。
  - 行为级：`--case 27` 在 TUI 形态出现 `[SKIP]` 行（期望 0）⇒ `grep -cE '^  \[SKIP\]'` 由 0 变 ≥1。
- **正控（未变异必须复绿）**：同一探针在未变异 lib 上 `rc=0`；`--case 27` 在 app 形态 `[FAIL]=0 且 [SKIP]=2`。
  没有这条正控，"探针恒红"会被误当"变异成功"。

### 5.3 命令（三件套）

```bash
# 变异副本（sed 只动单点谓词体；副本落在 cache，不入仓）
cp tests/t4/lib-envform.sh /tmp/mut1.sh
sed -i 's/^\(\s*\)t4_premise() {.*$/\1t4_premise() { return 0; }/' /tmp/mut1.sh   # M1（需谓词单行可替换，见 5.1 契约）
cp tests/t4/lib-envform.sh /tmp/mut2.sh
sed -i 's/^\(\s*\)t4_premise() {.*$/\1t4_premise() { return 1; }/' /tmp/mut2.sh   # M2

T4_ENVPRED_LIB=/tmp/mut1.sh bash tests/t4/run.sh --case 27 2>&1 | grep -E '\[FAIL\]|RESULT:'
#   期望：含 form=app 行点名 + RESULT: FAIL（未变异时 RESULT: PASS，[FAIL]=0）
```

**真值表探针**（应作为 `cases/27` 新增的一段，或独立最小组；作用域 = 谓词函数的输出字段）：

```
行 = {tui, app, none} × 列 = {tui_prod_endpoint} 期望 {0, 1, 1}
变异 M1 ⇒ app/none 行 0≠1 必红；变异 M2 ⇒ tui 行 1≠0 必红
```

> 为什么用真值表而不是只跑用例：TUI 行在本机不可真跑（§1.2），真值表能把 TUI 行**喂**给谓词（显式 env），使 M2 在本机也可证。

---

## 六、AC5 / AC6 env 断言

### 6.1 判在哪个面（先定面，再定夹具）

- **payload 层**（`hc run … -- <shell> -lc "<payload>"` 的 payload 串）：唯一能判"恰 1 次"的面。
- **env 层**（子进程 `env` 输出）：只能判"存在且值 = `app`"；进程 env 是映射，**不存在重复键** ⇒ AC5 原文的"env 中恰 1 次"是空转表述（见 §八.1）。
- **嵌套 ensure 层**：判 `rc ≠ 3` + stderr 无 `需要 herdr pane` + `HERDR_ENV=1 缺失`，且后端确实收到第二跳 `run`（强形态）。

### 6.2 AC5 断言（app 分支注入）

- **`AC5-A1`（作用域：某字段 = payload 的导出前缀）**
  - 期望：payload **以** `export NAO_TERMINAL=app` 开头，其后是分隔符（`;` 或 ` && `，分隔符形态由实现定，判据不锁），再接**原 `inner` 逐字不变**（判据：剥掉该前缀后与未注入前的 `inner` 逐字相等 —— 这是"TUI/app 共用串未被改写"的硬证据）；全 payload 中 `grep -o 'NAO_TERMINAL=app' | wc -l` == **1**（出现 2 次 ⇒ 双写，必红）。
  - 判据形态：**`grep -o` 计数**（不是 `grep -c`，`-c` 数行不数出现次数；payload 是单行，`grep -c` 恒 ≤1 ⇒ 抓不到双写）。禁子串式 `grep -q NAO_TERMINAL`（会放过 `NAO_TERMINAL=herdr`）。
- **`AC5-A2`（作用域：某字段 = 子会话 env 的 `NAO_TERMINAL` 行）**
  - 期望：`grep -cE '^NAO_TERMINAL=' <child-env>` == 1 且 `sed -nE 's/^NAO_TERMINAL=(.*)$/\1/p'` == `app`。
  - 必要性：`run.sh` 恒导出 `NAO_TERMINAL=herdr`；若注入缺失、子会话又继承了父 env，则行数 = 1 但**值 = herdr** ⇒ 只判计数会假绿。**值断言不可省**。
- **`AC5-A3`（作用域：整段 = 嵌套 ensure 的端前提）**
  - 期望：`rc ≠ 3` ∧ stderr 不含 `需要 herdr pane` ∧ 不含 `HERDR_ENV=1 缺失` ∧ 后端日志新增 1 条 `run`（第二跳真的发出去了）。
  - 只判"stderr 不含某串"是弱形态（ensure 可能因别的原因早失败而仍 rc≠3），故必须叠加"第二跳 run 计数 +1"。

### 6.3 AC6 负控（TUI 必须零写入）

- **`AC6-A1`（作用域：整个 payload 字段）**
  - 期望：TUI 分支 spawn 的 payload 中 `grep -o 'NAO_TERMINAL=' | wc -l` == **0**，且 payload 仍以 `cd ` 开头、含 `export CODEGRAPH_TELEMETRY=0 && exec pi`（形态未变）。
  - **不判真 TUI 子会话 env**：真 herdr server 的 env 由宿主提供，可能自带 `NAO_TERMINAL` ⇒ env 层计数不确定；payload 层是确定面。
- **`AC6-A2`（静态锁 · **写位判据**，不是字面出现次数）**
  - **旧文案作废**：`grep -c 'NAO_TERMINAL=app' term-app.sh == 1` **不成立** —— 该文件基线（`c9ec706`）已有 **2 处**（文件头注释 + 排障指路文案），RD 落地后 **3 处**；"字面出现次数"随注释/文案漂移，不能作锁。
  - **主判据（写位，作用域：某行）**：`grep -rn 'export NAO_TERMINAL=' .agents/scripts` **恰 1 处**（实测 `4151b1d` = `fleet/lib/term-app.sh:727`），且该行**落在 `_term_app_spawn()` 函数体起止行内**（实测函数体 `645..775`；取法与 `cases/27` 的 `_be_herdr_exec` 同源：`grep -n '^_term_app_spawn()'` + 其后首个 `^}`）。
  - **负控（各 0 处）**：`fleet/lib/term-herdr.sh` · `fleet/lib/ensure.sh`（arch Q3：写进业务层 = 破门面纪律且 TUI 侧被写入 ⇒ 反例①）。
  - **扫描面收口**：若扫 `.agents/` 全树（含 prompts/skills/`*.md`），必须先剥注释行与代码围栏，否则机制文档**引述**该串会假红；推荐主判据面 = `.agents/scripts/**/*.sh` 的**非注释行**。行号**只作红文案里的定位输出**，主键 = "唯一写位 + 在函数体内"（RD 一改行号就漂移，禁把 727 写成断言常量）。
  - **保持不变**：全脚本 `grep -cE '^NAO_TERMINAL='` 仍 == 1（`cases/06` P2③ 已钉，不得破）。

### 6.4 夹具怎么做

1. **payload 取证（app，确定性）**：`tests/t4/fixtures/hc-double` 已把每次调用写 `$HC_DOUBLE_STATE/log`（`_log_call "$cmd $*"`），`run` 行的 `--` 之后即 payload。**要求替身补一条**：把 `--` 之后原样落 `$ST/last-payload`（单行），避免 `$*` 空格拼接影响逐字前缀断言（这是夹具改动，归 rd-infra）。
2. **env 取证（真 hc，私有 core）**：复用 `cases/44` 的 `be_app_init` + 私有 `XDG_RUNTIME_DIR`/`XDG_STATE_HOME`/`HC_SESSION`；spawn 的 inner 换成 `env > $LAB/child-env.txt; sleep 30`（**不 exec pi**），轮询文件存在后断言。无真 `hc` ⇒ `[SKIP]` + 原因行（现成先例：`44 ⑪`）。
3. **嵌套 ensure（确定性，无真 hc）**：
   - 取 `hc-double` 记录的 payload，**截断点** = `&& exec pi`（前缀内容全部保留），拼 `bash -lc "<prefix> && env > f && bash .agents/scripts/nao-fleet.sh ensure --task T9 qa@<repo2>"`。
   - 外层 env = app 终端仿真：`HC_*` 在场、**`NAO_TERMINAL` 未设**、`PATH` 前置 `hc-double`。
   - 断言 AC5-A2/A3。
   - **截断合法性自检**：断言"期望串（导出前缀）在被截掉的部分之前出现"——前缀在第 1 段，天然满足；并额外断言 raw payload（未截断）同样含该前缀 ⇒ 不允许只凭截断后文本下结论（防"截断假红/假绿"）。
4. **TUI 负控（确定性）**：`fixtures/herdr-double` 已支持 `T4_HERDR_SPAWN_LOG`（`herdr-double.cjs:497` 落 `pane run` 的完整命令串，`cases/23/24/51` 已用同一机制）⇒ `grep -o 'NAO_TERMINAL=' | wc -l == 0`。**首选落点**：`cases/51`（已有 SPAWN_LOG 段）新增 1 条；app 侧落 `cases/44`（已有 hc-double 全件）。

---

## 七、SKIP 与阈值语义（复用现成机制，不新增白名单）

**现状（`tests/t4/run.sh` 已实现，无需改代码）**：

- 用例级 SKIP = `exit 77`（`t4_skip`）；段内 SKIP = 行首 `[SKIP]` / `SKIP:` / `SKIP `。
- 汇总层把**两者都计入** `skip_cases`（正则 `^[[:space:]]*(\[SKIP\]|SKIP[[:space:]:])`）。
- `T4_REQUIRE_FULL=1` 且 `skip_cases + degrade_lines > 0` ⇒ `RESULT: FAIL` + rc=1。
- ⇒ **"SKIP 计入阈值、不当绿灯"已经成立**；本任务唯一要守的是"原因行必须走这两个标记之一"。

**红线（写进 PR 的评审项）**：

1. **禁 NOTE 替代**：`[NOTE] <tag>` 在 full 下只有**非白名单**才计分；把"前提缺失"印成 `t4_note backend-gate …` = 白名单 tag 下**零计分免检** ⇒ 打回。
2. **禁 `t4_degrade` 替代**：它计分但语义是"能力降级且继续跑"，不是"跳过"；用它表达"前提缺失"会让后续断言在错误前提下继续跑 ⇒ 打回。
3. **禁 `T4_ALLOW_MISSING` 复用**：它只把缺 T2 产物从 FAIL(1) 变 BLOCKED(78)，与 full 判据正交，且严格默认下仍 FAIL。
4. **禁动 `FAST_CASES`**：`27`/`32` 在 `FAST_SKIP_REAL`、`41` 在 `FAST_SKIP_PRICE`（`run.sh:117` / `run.sh:119`）；把任一条拉进快档白名单 = 改门禁覆盖面，须同步 `docs/reports/143-profile.md`「未覆盖」段 ⇒ 不在本任务范围。
5. **禁新增 SKIP 白名单**：不存在"按环境豁免某个 SKIP"的机制，也不许新增；`AC3` 的"语义未放宽"由下面这条命令证明。

**AC3 判据（可执行）**：

```bash
# CI 形态 + 发布前置：SKIP 必须让 rc=1（不是 0），且点名 SKIP 数
env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH -u HC_SCOPE -u HC_TERMINAL_ID -u HC_TERMINAL_SOCKET \
  T4_REQUIRE_FULL=1 bash tests/t4/run.sh --case 27 2>&1 | tail -5
#   期望：RESULT: FAIL（T4_REQUIRE_FULL=1 且 SKIP=2 + DEGRADE=0 >0 …）；rc=1
#   反控：同命令去掉 T4_REQUIRE_FULL ⇒ RESULT: PASS（SKIP=2 计数可见）
```

**最小改动要点（只写要点，不写实现）**：

- 若 PM 要求"汇总段直接列出 SKIP 原因"（便于逐条点名，PRD NFR 可诊断性）：复用同一正则从 `case-<NN>.log` 取 marker 行，按 `NN: <reason>` 打印；**不动 rc 语义、不动 SKIP 计数口径**；改动后须同步 `tests/README.md`「计数可见」段。
- 若引入谓词库：`functions.txt` 是 **fleet 机制**函数清单（`cases/06` 三向守恒），`tests/t4/lib-*.sh` **不**入该清单 ⇒ 只加测试侧文件不影响；但若在 `fleet/lib/*.sh` 新加函数，必须同批更新 `functions.txt`。

---

## 八、AC 可测性评审（我提的问题）—— **二轮已全部闭环（2026-11-30）**

| # | 我提的问题 | PM / PRD 处置 | 本文件落点 |
| :--- | :--- | :--- | :--- |
| 8.1 | AC5 的"恰 1 次"判在 env 层（面错） | **已改判 payload 层**：前缀恰 1 次 + 位于首位 + 剥前缀后原 `$inner` 逐字不变；env 层只判值 == `app` | §六.2 |
| 8.2 | AC2 真 TUI 列本机不可取证 | **用户拍板**：验收轮由他在自己 herdr TUI 会话内执行 QA 给的单行命令并回贴（形似仅作分支覆盖） | **§十一**（命令 + 判读表） |
| 8.3 | 三例红因混淆（只有 `27` 形态敏感） | **AC1 拆 AC1a / AC1b**：27 仅 2 条端点断言 SKIP、其余 46 条继续；32/41 修夹具、三形态 PASS **禁 SKIP** | **§十二.1 / §十二.2**（含整例跳过负控） |
| 8.4 | AC4 期望串清单扫描面未定义 | **已要求 RD 给「清单 + 扫描面」**；闭合率分母 = 命中点总数 | §三 判定方法不变；QA 按「命中点 → 是否需改 → 改后复核」逐条核 |
| 8.5 | AC7 原文案与实测冲突（共现是日常路径） | **原文案作废**；落点 B 不做、另立 **Issue #303**；本单改做 **AC9**（显式 `app` ∧ `HERDR_ENV=1` ⇒ 一行 stderr + exit 2，单点、零自判） | **§十二.3**（三态 + 两向变异） |

**我提的 1 条（**已采纳**：PRD `1231233` 落了限定）**

- **AC1b 的"三形态 0 SKIP"与真 CI 无 herdr 冲突**（PM 2026-11-30 采纳，PRD AC1b 已加限定「禁 SKIP 仅限夹具前提分支」）：`27` 有 3 处、`32` 有 2 处**环境前提** `t4_skip`（`环境缺少 herdr` / `--version 无法解析` / `protocol≠22`），真 CI 无 herdr 时它们**必须** SKIP（否则 CI 恒红）。
  ⇒ 建议 AC1b 加限定："**禁 SKIP 仅限夹具前提分支**；环境前提（缺 herdr / 协议不符）仍整例 SKIP + 原因行"。判据已按此写进 §十二.2（SKIP 站点 allowlist 只放这 5 处；`41` 为 0 处）。

**不可测清单（本轮结论）**：仅 **AC2 的真 TUI 列** —— 不由 QA 本机取证，改由用户按其 TUI 会话执行 §十一 单行命令后回贴。其余 AC 均已可测：AC5 改面后按 payload 层判、AC1a/AC1b/AC9 判据见 §十二、AC3/AC6/AC8 见 §五/§六/§七。

---

## 九、验收轮执行顺序（攒批口径；本轮不跑）

1. 单例矩阵（9 跑 = 3 例 × 3 形态）：app `27/32/41` + TUI 形似 `27/32/41` + CI `27/32/41`，逐格数字入报告。
2. **真 TUI 取证（AC2）**：用户在真 TUI 会话执行 §十一 的单行命令并回贴（QA 收到回贴后按 §11.1/§11.2 判读）。
3. 变异（M1/M2 4 跑 + §十二 的 A1a-N 1 跑 + B2/B3 2 跑 + C4 2 跑）：每条都要正控复绿 + 变异必红。
4. AC5/AC6（3 跑）：`cases/44` 新增组、`cases/51` 新增组、真 hc 私有 core 段。
5. 全量（发版前）：`npm test` + `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`，两轮 FAIL 集合必须为空（目标），SKIP 必须为 0（否则 full 红）。
6. 计数口径：例数 `bash tests/t4/run.sh --list | tail -n +2 | wc -l`；断言数 `… | grep -c '\[PASS\]'`（`tests/README.md`「取数命令」）。

---

## 十、风险与未覆盖

- **真 TUI 列（AC2）依赖用户回贴**（§十一）：回贴到达前，验收报告只能写「真 TUI 未取证（待用户回贴）+ 形似 65 PASS 仅作分支覆盖」，**不得**写「AC2 已验」。
- **TUI 形似夹具的两难（本轮实测订正上文早期建议）**：锚点必须在 `$T4_CACHE_DIR` 之外（否则 27 拿隔离端点自证），而 run.sh 起跑 sweep 只杀「含 `nao-t4.*` 段 / 在 `BE_CACHE_ROOT` 下」的根 ——
  - 命名带 `nao-t4.` ⇒ **起跑即被当死残留停掉**（实测：`停掉死 run 遗留的 herdr server 1 个` ⇒ case27 立刻红）；
  - 命名不带该段 ⇒ sweep 不认、**不会被回收** ⇒ 夹具必须自己在 EXIT trap 里 `session stop` + `delete` + `rm -rf`，并被记进本段作为已知泄漏风险（进程被 SIGKILL 时无人收）。
  ⇒ 推荐：**形似夹具仅用于分支覆盖**、默认不开（AC2 已由真 TUI 回贴覆盖）；若必须开，按第二条（自带 teardown + 明确风险登记）。
- **真 hc 私有 core 的时长/抖动**：spawn+就绪有异步收养；AC5 的 env 取证段必须带 `timeout`，失败按"无真 hc 能力"`[SKIP]`+原因行处理，不得让 rc 抖动。
- **新增用例登记**：若加最小用例编号，必须同批进 `run.sh` 的 `CASE_IDS`/`CASE_TITLES` 与 `FAST_CASES`/`FAST_SKIP_*`（`cases/06` 断言"最大编号 = CASE_IDS 末位"、`run.sh` 对未登记例硬错）。
- **观察项（`--case 28` 偶发；RD 报、待攒批确认）**：RD 报首轮 4 条 `identity④` FAIL、随后连跑 3 次全绿、基线 worktree 亦绿。攒批全量时留意：若复现，按「**夹具/时序偶发**」与「**真回归**」**分开计数** —— 偶发**不进 FAIL 集合**，记入「观察项」并给复现次数 + 命令 + 日志路径；复现 ≥2 次且能给出触发条件 ⇒ 转缺陷入库（严重度按影响面定）。禁把偶发并入 FAIL 数（否则 FAIL 集合失去信号价值）。
- **本设计未覆盖**：真 desktop app 的 UI 收养/视觉（人工验收面，非本单 AC）；`logs`/`status` 等无关面。

---

## 十一、真 TUI 取证（AC2 · 用户执行；验收轮一条命令）

**谁跑 / 在哪跑**：用户，在其 **herdr TUI 会话的 pane 内**（不是 desktop app 的终端）。`HERDR_ENV` / `HERDR_SESSION` / `HERDR_SOCKET_PATH` 由 host 直给，命令不做任何 env 注入。

**前提门槛（本版已订正 —— 旧版过严，产出过假阴性）**：与机制/用例同口径 —— **`HERDR_ENV=1` ∧ 端点（`HERDR_SOCKET_PATH`；缺失且 `HERDR_SESSION` 非空时按 `$XDG_CONFIG_HOME/herdr/sessions/<会话>/herdr.sock` **同款派生**）非空 ∧ 存在 ∧ 可读** ⇒ 判 TUI。
`HERDR_SESSION` **空或 `default` 都合法**（herdr 默认会话本就不导出该键；`cases/27:188` 的 `t27_form` 只读 `HERDR_ENV`，`t27_premise` 只查端点，均不读会话名；机制侧 `check.sh:1064/1079` 同样把空/`default` 视为合法 —— 只是 `status` 会 `exit 3`）。空/`default` 时命令会在 `form:` 行标注「默认会话」，**这不是缺前提**。

**单行命令（整行复制粘贴）**：

```bash
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" 2>/dev/null; { s="${HERDR_SESSION:-}"; k="${HERDR_SOCKET_PATH:-}"; [ -n "$k" ] || [ -z "$s" ] || k="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/sessions/$s/herdr.sock"; d=""; if [ "${HERDR_ENV:-}" = 1 ]; then case "$s" in ""|default) d=" · 默认会话（HERDR_SESSION 未导出或=default，herdr 设计如此 ⇒ 合法）";; esac; fi; p=""; [ "${HERDR_ENV:-}" = 1 ] || p="HERDR_ENV≠1"; [ -n "$k" ] || p="$p 无端点(HERDR_SOCKET_PATH 空且 HERDR_SESSION 空)"; if [ -n "$k" ]; then [ -e "$k" ] || p="$p 端点不存在"; [ -r "$k" ] || p="$p 端点不可读"; fi; printf 'form: HERDR_ENV=%s SESSION=%s 端点=%s 存在=%s 可读=%s%s%s\n' "${HERDR_ENV:-<unset>}" "${s:-<未导出>}" "${k:-<无>}" "$([ -n "$k" ] && [ -e "$k" ] && echo yes || echo no)" "$([ -n "$k" ] && [ -r "$k" ] && echo yes || echo no)" "$d" "${p:+ ← 前提缺:$p}"; if [ ! -f tests/t4/run.sh ]; then echo "NOT-IN-REPO: 先 cd 到 nao-skills 仓根（需 tests/t4/run.sh）再粘本行 —— 这不是被测对象红"; elif [ -n "$p" ]; then echo "NOT-IN-TUI: 前提不足（见 form 行「← 前提缺」）—— 这不是被测对象红；请在 herdr TUI 会话的 pane 内重跑"; else bash tests/t4/run.sh --case 27 >/tmp/t603-tui.log 2>&1; rc=$?; echo "case27 rc=$rc PASS=$(grep -c '^  \[PASS\]' /tmp/t603-tui.log) FAIL=$(grep -c '^  \[FAIL\]' /tmp/t603-tui.log) SKIP=$(grep -cE '^  \[SKIP\]|^SKIP:' /tmp/t603-tui.log)"; grep -nE '^  \[(PASS|FAIL|SKIP)\] (锚点：生产端点目录|default 不可达：生产端点快照 diff 空)' /tmp/t603-tui.log; echo "log=/tmp/t603-tui.log"; fi; }
```

- 为什么**不写死仓路径**：`cd "$(git rev-parse --show-toplevel …)"` 自适应（用户仓可在任意位置），且避免在仓内落**绝对家目录路径**（`AGENTS.md` 零敏感值红线）。
- 为什么**不用 `exit`**：粘贴到交互式 shell 里 `exit` 会关掉用户的 pane；本命令用 `if/elif/else` 分叉，**任何分支都不退出 shell**。

### 11.1 合格输出（PASS 判据，三件套逐条核）

```text
form: HERDR_ENV=1 SESSION=<未导出> 端点=$XDG_CONFIG_HOME/herdr/herdr.sock 存在=yes 可读=yes · 默认会话（HERDR_SESSION 未导出或=default，herdr 设计如此 ⇒ 合法）
case27 rc=0 PASS=96 FAIL=0 SKIP=0
24:  [PASS] 锚点：生产端点目录 ≠ 实验会话 A 目录（未拿隔离端点自证）
72:  [PASS] default 不可达：生产端点快照 diff 空（tmux=pane 清单 / herdr=socket inode+目录条目；全程未触及生产端点）
log=/tmp/t603-tui.log
```

- **PASS 判据**：`rc=0` ∧ `FAIL=0` ∧ `SKIP=0` ∧ `PASS ≥ 96`（阶段 3 AC8 落地后的 TUI 基线；更早基线 65/78 仅供对照）∧ 两条标签行都以 `[PASS]` 开头（行号可变）。`PASS ≥ 96` + 两行 `[PASS]` = **2 条端点断言真实执行了**（不是早退 SKIP）。
- **RD 硬约束**：这两条断言的**标签必须逐字保留**（`锚点：生产端点目录` / `default 不可达：生产端点快照 diff 空`）——否则用户回贴的文本无法机判，本判据作废。

### 11.2 失败判读（什么**不算**被测对象红）

| 观察到 | 判读 | 结论 |
| :--- | :--- | :--- |
| `NOT-IN-REPO: …` | 粘命令时 cwd 不在 nao-skills 仓根（`tests/t4/run.sh` 不存在） | **不可判**；先 `cd` 到仓根再粘（命令自身会先跳到 git 顶层） |
| `NOT-IN-TUI: …` 且 `form:` 行「← 前提缺」里**只有** `HERDR_ENV≠1` | 当前 shell 不在 herdr TUI pane | **不可判**，不是被测对象红；`herdr session attach <名>` 后在 pane 内重跑 |
| `form:` 行 `存在=no` / `可读=no`（前提缺里出现「端点不存在/不可读」） | 端点缺失/不可读（stale env / 会话已停 / 权限） | 同上，不可判 |
| `form:` 行有「默认会话」标注（`SESSION=<未导出>` 或 `=default`） | **合法**（见 §十一 前提门槛） | **不得**据此判 NOT-IN-TUI；继续看 `rc/PASS/FAIL/SKIP` |
| `rc=0` 但 `PASS=19`、`FAIL=1` | 仍在端点闸门**整例早退**（分层没生效） | **红**：AC1a 不达标（覆盖被截断） |
| `rc=0` 但 `SKIP ≥ 1` | 把 TUI 也跳过了（M2 型） | **红**：AC8/M2 |
| `rc≠0` 且 `FAIL ≥ 1` | 真回归 | **红**：贴 `FAIL` 行 + `log=` 文件尾部 5 行 |
| `rc=124` / 长时间无输出 | 挂死（超预算） | **红**：贴耗时与最后输出；`run.sh` 有 per-case 无超时上限 ⇒ 由用户 Ctrl-C 后贴日志 |

**回贴要求**（贴 PM 即可）：`form:` 行 + `case27 rc=… PASS=… FAIL=… SKIP=…` 行 + 两条标签行的 `grep` 输出；若红，再贴 `[FAIL]` 行与 `log=` 尾部 5 行。

### 11.3 本轮自证（形似 + 门槛修正前后对照，**不代替**用户真 TUI 回贴）

| # | 场景 | 实测（`ed7085a` 之后的用例代码；私有 herdr 会话，非用户环境） |
| :--- | :--- | :--- |
| ① | **默认会话形态**（`HERDR_ENV=1` · `HERDR_SESSION` 未导出 · 端点存在）—— 用户第一轮那一跑的形状 | 门槛通过 → `case27 rc=0 PASS=96 FAIL=0 SKIP=0`，两条标签行 **24 / 72** 行 `[PASS]` |
| ② | 同一形状跑**旧门槛** | `old-form: HERDR_SESSION空` ⇒ `NOT-IN-TUI`（**假阴性复现**，见报告 §七） |
| ③ | `HERDR_ENV=1` 但无端点、无会话 | `NOT-IN-TUI`（不可判） |
| ④ | 非 TUI（六键全清） | `NOT-IN-TUI`（不可判） |
| ⑤ | 非仓目录 | `NOT-IN-REPO` |

这证明**命令可用、五种形态判读可机判**；`HERDR_SOCKET_PATH` 由 host 直给这一层仍须由用户的真 TUI 回贴覆盖（§八.2 已定）。

---

## 十二、阶段 2 判据（RD 落地 AC1a / AC1b / AC9 时按此写断言）

**通用纪律**：判据与被测**分离**——一个 judge（函数/探针）喂两个 subject（真件 / `$T4_CACHE_DIR` 内的变异副本），两个方向都要跑。只跑真件 = 无法证明 judge 有判别力（恒绿探针）。

### 12.1 AC1a（`27`）：仅 2 条 SKIP、其余 46 条继续执行

- **`A1a-P` 正向（作用域：整段"后段哨兵组" + 某行"2 条 SKIP 段名"）**
  - 形状要求（app 形态与 CI 形态各跑一次，逐条断言）：
    - `rc == 0`
    - `[SKIP]` 行数 **恰 2**，且分别以 `生产端点锚：` / `生产端点快照：` 开头（逐字前缀）
    - `[FAIL]` == 0；**整例级** `SKIP:` 行数 == 0（区分"整例跳过"与"段内跳过"的唯一机械面）
    - **后段哨兵 ≥ 4 条为 `[PASS]`**（这 4 组只能靠真执行产生，且在锚点之后）：`隔离：两会话 terminal_id 交集为空` · `孤儿 sweep③` · `拆场②` · `零残留⑤`
    - 执行断言数 ≥ 63（TUI 基线 65 − 2 条端点断言）
  - **为什么必须给哨兵**：只数 `PASS` 数会被"删断言"骗过；哨兵点名的是**锚点之后**的 4 个独立组，等于给"没早退"做结构性取证。
  - 命令：`env -u HERDR_ENV -u HERDR_SESSION -u HERDR_SOCKET_PATH HC_SCOPE=x HC_TERMINAL_ID=t0 HC_TERMINAL_SOCKET=<真 app core socket> bash tests/t4/run.sh --case 27 2>&1 | tee /tmp/a1a-app.log`（CI 形同，去掉 `HC_*`）。
  - 判据：`grep -cE '^  \[SKIP\] (生产端点锚|生产端点快照)：' == 2` ∧ `grep -c '^SKIP:' == 0` ∧ `grep -c '^  \[FAIL\]' == 0` ∧ 4 条哨兵各 `grep -c '^  \[PASS\] .*<哨兵>' == 1`。
- **`A1a-N` 负控（整例跳过变异；作用域：某字段 = rc）**
  - 变异：复制 `cases/27-*.sh` 为 `$T4_CACHE_DIR/mut-27-wholeskip.sh`，把段内 skip 调用换成整例 `t4_skip`（用例内需留**单行锚点**，如 `# >>> T603-PREMISE-SKIP`，供 `sed` 单点替换；与 `T4_BACKEND_LIB` 同型先例）。
  - **必红断言**：同一 judge 喂 mutant ⇒ `rc == 77` ∧ 哨兵命中 **0** ∧ `SKIP:` 行数 **1** ⇒ judge 判"不合格"并点名 `整例跳过(rc=77) ≠ 段内 SKIP`。
  - **变异自证（判据自身）**：把 judge 的期望临时反转为"要求 rc==77" ⇒ 喂**真件**必红（rc=0）。两条合读 = judge 有判别力、不是恒绿。
  - 作用域：N 段 = **某字段**（rc=77 vs 0）与**整段**（哨兵组命中 0 vs ≥4）。

### 12.2 AC1b（`32`/`41`）：修夹具后三形态 0 SKIP，"禁 SKIP"要有牙齿

- **`B1` 行为正向（作用域：整段 = 全例 SKIP 计数）**：`--case 32`、`--case 41` 在 app 与 CI 形态 ⇒ `[SKIP] == 0` ∧ `[FAIL] == 0` ∧ `rc == 0`；TUI 列用形似（两例自建私有场/替身，形态不敏感 —— 实测三形态同数字，见 §二）。
- **`B2` 静态 allowlist（作用域：某行 = grep 行号；某字段 = reason 串）**
  - 允许集（**环境前提，必须保留**）：`27` 3 处（`环境缺少 herdr` / `herdr --version 无法解析` / `herdr api schema protocol=`）· `32` 2 处（`环境缺少 herdr` / `herdr protocol=`）· `41` 0 处。
  - 判据：`grep -nE 't4_skip|t4_skip_premise' tests/t4/cases/32-*.sh` 的**每一行**都要落进 allowlist；**主键 = reason 子串**（`环境缺少 herdr` / `--version 无法解析` / `protocol=`），**行号只作红文案里的定位输出**（RD 一改文件即漂移，行号写成常量 ⇒ 假红）。多一处即红，红文案**必须**含：`夹具缺陷不得洗成免检（AC1b）：cases/32 新增 SKIP 站点 <行>: <原文>`。
  - 变异自证：把一条断言改成 `t4_skip_premise "夹具缺 trust-gated 仓库"` 注入到 `$T4_CACHE_DIR/cases-copy/32-*.sh`，judge（形参 `CASES_DIR`）必须命中 **1** 处并给出上述文案；真件命中 **0** 处 ⇒ 双向（非空转、非恒红）。
- **`B3` 行为负控（作用域：整段 = 新增 1 条 SKIP 是否被咬住）**：同一条 mutant 跑一次 app 形态 ⇒ `[SKIP] ≥ 1`（行为判据红）；真件 `[SKIP] == 0`（绿）。与 `B2` 合读 = 静态面与行为面互相兜底。
- **AC1b 的边界（务必写进断言注释）**：环境前提 SKIP（缺 herdr / 协议不符）**不算违规**，否则真 CI 无 herdr 时恒红（我提的 §八 新待办）。

### 12.3 AC9（矛盾守卫 · 新 AC，本单内）：三态 + 两向变异

- **`C1` 正控（作用域：某行 = stderr 唯一行；某字段 = rc）**：`env NAO_TERMINAL=app HERDR_ENV=1 HC_SCOPE=x HC_TERMINAL_ID=t0 HC_TERMINAL_SOCKET=<真实 app core socket> bash .agents/scripts/nao-fleet.sh status` ⇒
  - `rc == 2`（**不是 3** —— 证明守卫在 `term_require` 之前，`nao-fleet.sh:250` 早于 `:257`）
  - `stdout` 空 ∧ `stderr` **恰 1 行** ∧ 含 `NAO_TERMINAL=app` ∧ 含 `HERDR_ENV=1` ∧ 含可粘贴行 `NAO_TERMINAL=herdr`
- **`C2`/`C3` 负控（作用域：整段）**：① `NAO_TERMINAL=app` + `HERDR_ENV` 未设 + `HC_*` ⇒ **放行**（不是 rc=2，且不出现 C1 文案）；② `NAO_TERMINAL=herdr` / 未设 + `HERDR_ENV=1` ⇒ **放行**。两态都要断言，否则"恒拒"能骗过 C1。
- **`C4` 两向变异**：① 守卫改空 ⇒ `C1` 必红（rc 变 0/3 且无文案）；② 守卫改成恒拒 ⇒ `C2`/`C3` 必红。各一条命令 + 输出。
- **`C5` 单点静态（作用域：某行）**：该判定只在 `fleet/lib/term.sh::term_backend` 出现 **1** 处；`ensure.sh` / `status.sh` / `close.sh` / `cleanup.sh` 各 **0** 处（PRD AC9 的"单点、零自判"）。
- **对三形态矩阵的影响 = 无**：`tests/t4/run.sh:222` 恒导出 `NAO_TERMINAL=herdr` ⇒ 矩阵 9 格不含"显式 app ∧ HERDR_ENV=1"，AC9 不会让 27/32/41 变色（别为此重跑矩阵）。

---

## 附 · 本轮取证记录（已回收）

- 命令：`bash tests/t4/run.sh --case 27|32|41`（app 形态，本机 fleet 终端）；TUI 形似用私有 herdr 会话（§二）。
- 反证探针（一次性，不入仓）：空 repo ⇒ 信任指路 0 次；加 `.agents/skills/demo/SKILL.md` ⇒ 指路 1 次、pane 文本含 `Trust project folder?`；`status -S` 有前提 rc=2 / 无前提 rc=3。
- 回收：私有 herdr 会话已 `session stop`+`delete` 并杀掉 2 个残留 server；`/tmp/qa603-*`、`/tmp/hcd`、重复 cache 已删；孤儿扫描：`ps -eo pid,args | grep -E 'herdr .*--session|herdr server'` ⇒ 仅剩用户 app core server（PID 1062，非本次创建，未触）。
- 保留作证据（9 格）：`/tmp/nao-t4.PfWyop`（27 app）· `/tmp/nao-t4.9aL4hN`（32 app）· `/tmp/nao-t4.3jjqzg`（41 app）· `/tmp/nao-t4.CcEkNy`（27+41 TUI 形似）· `/tmp/nao-t4.ULOCY3`（32 TUI 形似）· `/tmp/nao-t4.zsACcR`（27 CI）· `/tmp/nao-t4.qdjwkb`（32 CI）· `/tmp/nao-t4.LJcbvt`（41 CI）。
- **第二轮（2026-11-30 派单 seq12）取证**：
  - 真 TUI 单行命令（§十一）用**形似**跑通：`form: HERDR_ENV=1 … SOCKET存在=yes` · `case27 rc=0 PASS=65 FAIL=0 SKIP=0` · 两条标签行在 **21 / 68** 行以 `[PASS]` 出现。
  - **sweep 命名实验**（订正早期建议）：夹具根命名含 `nao-t4.` ⇒ 起跑被当死残留停掉（`孤儿 sweep: 停掉死 run 遗留的 herdr server 1 个` ⇒ `case27 rc=1 PASS=18 FAIL=1`，红因 `SOCKET 不存在（stale env？）`）；改为 `/tmp/qa603-tui-anchor`（不含该段）⇒ `rc=0 PASS=65`。
  - **AC1b allowlist 站点实测**（作用域：某行）：`tests/t4/cases/27-*.sh` L83 / L95 / L97（3 处环境前提）· `tests/t4/cases/32-*.sh` L42 / L52（2 处）· `tests/t4/cases/41-*.sh` **0 处**。
  - 工作区：`/tmp/qa603`（detached @ `35bd67b`，按 PM 要求不在主工作区切分支）。
  - 回收：夹具 server 已 teardown；`/tmp/qa603-tui-anchor`、`/tmp/nao-t4.*`（本轮新建的 3 个）已删；孤儿扫描只余用户 app core server（PID 1062，未触）。
- **第三轮（2026-11-30 派单 seq15）取证**（阶段 1 落地后 `4151b1d`，我自测的静态面）：
  - `git grep -n 'export NAO_TERMINAL=' -- .agents/scripts` ⇒ **恰 1 处** = `fleet/lib/term-app.sh:727`，落在 `_term_app_spawn()` 函数体 `645..775` 内；`term-herdr.sh` / `ensure.sh` 各 **0 处**。
  - `grep -c 'NAO_TERMINAL=app' term-app.sh`：基线 `c9ec706` = **2**（文件头注释 + 指路文案）· `4151b1d` = **3** ⇒ 该计数**不作锁**（§6.3 已改写位判据）。
  - AC9 守卫：实现单点 `term.sh:85`（函数 `term_backend` 起于 `:77`）、调用点仍 `nao-fleet.sh:250` ⇒ 与 `§12.3 C5` 一致。
  - 真 TUI 单行命令**三分支**复测（TUI 形似 PASS 65/0/0 标签行 21/68 · 无 TUI ⇒ `NOT-IN-TUI` · 非仓 ⇒ `NOT-IN-REPO`）。
  - 回收：夹具 server 已 teardown，`/tmp/qa603-tui-anchor`、`/tmp/qa603-notrepo` 已删；孤儿扫描只余用户 app core server（PID 1062，未触）。
- 位置：`docs/T603-env-predicate/test-plan.md`
