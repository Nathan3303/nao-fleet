# PRD · 入口迁移：`.pi/nao-fleet.sh`（链入机制包）+ 下游仓去机制文件

- 任务：**T609** · Issue [#313](https://github.com/Nathan3303/nao-fleet/issues/313) · 分支 `feat/313-pi-entry`
- 类型：机制布局变更（下游仓文件面 + 入口定位 + 安装/迁移路径）
- 成熟度判定：**命中 3 条**（用户已就「工具与项目文件脱离」给结论 · 已给可复现实测 · 5 项实现分支已逐条拍板 2026-12-01）⇒ 免 grill，直接成稿

## TL;DR

下游仓现在靠 `.agents/scripts/nao-fleet.sh`（**123 行复制品**）进入舰队。它是复制品，所以包一升级就得跑 `init` 才不漂；且下游仓为「用一个工具」被迫承载 `.agents/{scripts,.nao-version}` 两处机制文件。本单把入口迁到 **`.pi/nao-fleet.sh`**：它是**软链**（Windows 回落为 3 行包装）指向 `.pi/npm` 包内的 shim，由 pi 扩展启动时幂等铺设，下游仓只剩 `.pi/settings.json`；入口路径不含版本号 ⇒ **升级后自动指新版，更新只要一条命令**。

## 一、问题证据

- **实测①（入口位置即身份，硬阻塞）**：把 shim 软链到 `.pi/`（目标 = 包内 `bin/shim/nao-fleet.sh`）后调用，`bash -x` 显示 `SHIM_DIR=<proj>/.pi` → `AGENTS_DIR=<proj>` → **`PROJ_ROOT=/tmp`（父目录）** → `SETTINGS=/tmp/.pi/settings.json` ⇒ `DEGRADED: 机制包未物化…` **rc=2**（包明明在）。根因在 `bin/shim/nao-fleet.sh:31-33`：项目根由**自身位置**上推两级得到。
- **实测②（同文件放回原位就正常）**：同一份 shim 软链在 `<proj>/.agents/scripts/` 指向包内 `bin/shim` ⇒ `check: OK · roles=7 · files=74` **rc=0**。证明坏的只是「位置算术」，不是软链本身。
- **实测③（复制品漂移面）**：截至 0.39.0 升级轮（历史实测），三个下游仓的 `.agents/scripts/nao-fleet.sh` 与包内 `bin/shim` 有 18 行实变（`NAO_FLEET` 优先 / 降级提示包名），必须靠 `init` 刷 `shim write` 才能对齐；同轮还发现 `.agents/.nao-version` 与 pin 漂移（`nao-guesthouse` pin `0.24.0` / 文件 `0.22.6`；`nue-ui` pin `0.28.0` / 文件更旧）。
- **实测④（`.nao-version` 无人读）**：全仓唯一读者是 `bin/nao-skill.js:175` 的**旧版全量安装**路径（用于「检测到旧版安装」warn）；shim-only 布局下**零读点**，纯记账。
- **实测⑤（引用面可切分）**：`.agents/scripts/nao-fleet.sh` 全仓共 **605 处 / 241 文件**；其中**归档类 163 文件（reports/prds/adr/research/releases/T\*）不得改写**，需改的活文档 + 用例 + bin 共 **78 文件 / 283 处**（tests 46 · apps document 源码 17 · `.agents` 7 · bin 2 · docs 2 · README/AGENTS/package.json/`.github` 各 1）。
- **5 Whys**：为什么升级麻烦？⇒ 入口是复制品，必须 `init` 同步 ⇒ 为什么复制？⇒ shim 靠自身位置推项目根，位置一变就崩（实测①）⇒ 为什么靠位置？⇒ `PROJ_ROOT=<脚本>/../..` 是最省事的写法，当初没打算让它离开 `.agents/scripts/` ⇒ **根因：入口的「身份（我在哪个项目）」绑在「文件位置」上，于是入口只能复制在项目内，无法指向包内唯一副本。**

## 优先级（战略筛子 + RICE）

- **战略筛子**：**产品定位**。用户裁定「工具与项目文件应当脱离，下游仓重点在功能而非舰队版本与流程」。当前布局让每个下游仓长期背负「机制副本 + 版本戳 + 同步动作」，与本定位相反。
- **RICE**：Reach 5（5 个已知下游仓 + 后续全部使用者）· Impact 3（每次升级少一条命令、少一个漂移面）· Confidence 0.8（实测支撑，Windows 回落未真机验证）· Effort 3（shim 改造 + 扩展 + migrate + 283 处替换 + 用例）⇒ **≈ 4.0**。
- **MoSCoW**：软链入口 + 扩展自动铺 + `init` 兜底 + 旧文件清理 = **Must**；Windows 回落包装 = **Should**；`--legacy-shim` 兼容指针 = **Won't**（用户 2026-12-01 裁定直接删）。

## 二、目标指标

- 下游仓**舰队相关文件面**：与机制相关只剩 **1 个**（`.pi/settings.json`）；`.agents/scripts/nao-fleet.sh` 与 `.agents/.nao-version` **消失**（项目自定义 `.agents/skills/` 保留）。
- **升级动作 = 1 条命令**（`pi update --extensions`，或改 pin 后由 pi 启动物化）：入口**不需要**任何刷新动作，`pi` 物化完成后入口自动指向新版。
- 入口路径：`.pi/nao-fleet.sh <cmd>`（16 字符 vs 旧的 30 字符）。
- 入口形态可诊断：`check` 报告入口形态（symlink / wrapper / missing / dangling）。
- **不回归**：pin==物化版本校验、`NAO_SHIM_ENTERED` 防重入、`DEGRADED` 单行恢复提示、`NAO_FLEET`/`NAO_SKILLS` 解析序、`nao-fleet.sh` 全部命令行为与退出码语义**逐字不变**。

## 三、范围 / 非范围

**范围内**

- **shim 定位改造**（`bin/shim/nao-fleet.sh`）：项目根改由「调用路径形状 + cwd」判定，包根解析增加「真实路径上溯」候选；pin 校验与 D7 防重入保留。
- **入口铺设**：新增 pi 扩展（工厂期执行）幂等创建 `<proj>/.pi/nao-fleet.sh`；Windows 无权限时回落 3 行 `exec` 包装；忽略规则写 `.git/info/exclude`（不改 tracked `.gitignore`）。
- **CLI 路径**：`init` 能建入口（CI/离线/排障兜底）；`migrate` 识别旧布局并清理（删 `.agents/scripts/nao-fleet.sh`、`.agents/.nao-version`，保留 `.agents/skills/`）。
- **引用替换**：活文档 + 用例 + bin 的 **78 文件 / 283 处**；归档 163 文件**不动**。
- **用例**：`cases/01`（live 文件集）、`cases/10`（入口锁/迁移）、`cases/05`·`08`（`.nao-version` 旧标记）调整；新增入口形态用例。
- **文档**：`README`、`docs/INSTALL.md`、`AGENTS.md`（机制仓自身）、`.agents/{prompts,skills,checklists,common}` 内命令引用、`docs/README.md` 索引。
- **首发版本**：`0.40.0`（MINOR；含必须执行一次的 `migrate`）。

**非范围**

- **不改机制本体**：`.agents/scripts/nao-fleet.sh`（305 行入口）与 `.agents/scripts/fleet/lib/*.sh`（7599 行模块）**零改动**。
- 不改任何命令的行为、参数、退出码语义；不改 `--json` 机读面。
- 不重写归档文档（`docs/reports` · `docs/prds` · `docs/adr` · `docs/research` · `docs/releases` · `docs/T*`）。
- 不承诺 Windows 真机验证（回落分支以代码路径 + 单测覆盖为准；pi 宿主本身仍是唯一支持宿主）。
- 不动 pi 宿主、不改 `.pi/npm` 物化机制、不自造包管理器。
- 不新增 `--legacy-shim` 兼容期（用户裁定直接删）。

## 四、用户场景

- **画像 A · 下游仓日常**：进仓先 `./.pi/nao-fleet.sh check`。期望：一条短路径，任何子目录下都能跑（cwd/git 定位，不依赖自身位置）。
- **画像 B · 升级机制包**：改 pin → `pi update --extensions`。期望：入口**不用碰**，`check` 立刻反映新版；不再出现「shim 落后于包」。
- **画像 C · CI / 无 pi 会话**：克隆后直接跑命令。期望：`npx nao-fleet@<pin> init` 一条命令把入口铺好（离线可跑、不联网）。
- **画像 D · 新人 clone**：看到仓库里跟舰队有关的只有 `.pi/settings.json`。期望：开一次 pi 就绪，不被告知「先跑 init 再跑…」。
- **画像 E · 排障者**：`.pi/npm` 被删 / pin 写错。期望：入口给**单行恢复命令**，而不是 `No such file or directory`。

**关键路径**：装包（`pi install -l`）→ 开 pi（扩展建链）→ `./.pi/nao-fleet.sh check` → `ensure pm …` → 升级（`pi update --extensions`）→ 入口自动最新。

**页面状态清单**：不适用（CLI 布局，无 UI 呈现面）—— 显式声明。

## 五、业务规则

- **BR1 单一入口**：迁移后 `<proj>/.pi/nao-fleet.sh` 是**唯一**入口；`.agents/scripts/nao-fleet.sh` 不再生成（旧仓由 `migrate` 删除）。
- **BR2 零副本**：项目内**不存**机制副本。入口或为软链（指向包内 `bin/shim/nao-fleet.sh`），或为 3 行包装（`exec` 包内真路径），两者都不含机制逻辑。
- **BR3 路径不含版本**：入口目标路径固定为 `.pi/npm/node_modules/nao-fleet/…`（包名稳定），故升级后自动指向新版，无需重铺。
- **BR4 幂等**：扩展每次启动检查入口；已正确 ⇒ **零写**；缺失/指向旧包名/悬空 ⇒ 重建。同一输入连跑两次 effect = 0、rc = 0。
- **BR5 不阻塞会话**：建链任何失败（只读 `.pi`、无权限、非 git、Windows 符号链接被拒）**仅 warn 一行**，绝不 throw、不影响 pi 启动。
- **BR6 不污染 tracked 文件**：忽略规则只写 `.git/info/exclude`（本地生效）；**不改**仓库 `.gitignore`、不生成需要提交的文件。
- **BR7 校验不降级**：pin==物化版本校验、`NAO_SHIM_ENTERED` 防重入、`DEGRADED` 恢复提示**全部保留**（软链形态下 shim 仍是唯一解析入口）。
- **BR8 归档不动**：`docs/reports`/`prds`/`adr`/`research`/`releases`/`T*` 内的旧路径**保持原样**（历史记录）。
- **BR9 项目技能保留**：`.agents/skills/<项目自定义>/` 属项目资产（pi 从其发现技能），迁移**不得删除**。
- **BR10 逃生阀**：`NAO_ENTRY=off` ⇒ 扩展不建链、不写 exclude；`init --no-entry` ⇒ CLI 跳过建链。

## 六、NFRs（业务视角，技术指标待 arch 转译）

- **启动开销**：入口检查为单次 fs 检查（stat/readlink），**p95 < 5ms**，不引入子进程、不联网。
- **静默**：正常路径（入口已正确）**零输出**；异常路径恰一行 warn，进入 stderr。
- **可诊断**：`check` 明确报告入口形态（`symlink→<相对目标>` / `wrapper` / `missing` / `dangling`）与 pin 一致性；排障不需要读源码。
- **零网络**：`init`/`migrate`/扩展建链全程不访问网络（包缺失时只给恢复命令）。
- **幂等与可回滚**：任意时刻删掉 `.pi/nao-fleet.sh` 即回到「无入口」；`pi install -l npm:nao-fleet@0.39.0` + `npx nao-fleet@0.39.0 init` 可完整回退旧布局。

## 七、AC（五覆盖分组）

### 主路径

- **AC1**：Given 仓已 pin `nao-fleet@0.40.0` 且包已物化，When 打开一次 pi 会话，Then `<proj>/.pi/nao-fleet.sh` 存在且为指向 `npm/node_modules/nao-fleet/bin/shim/nao-fleet.sh` 的相对软链（`readlink` 断言），且 `./.pi/nao-fleet.sh check` rc=0。
- **AC2**：Given 入口已就绪，When 从项目子目录（如 `docs/`）执行 `../.pi/nao-fleet.sh check`，Then 与项目根执行结果一致（rc=0，输出同）。
- **AC3**：Given 入口已就绪，When 升级 pin 到下一版并 `pi update --extensions`，Then 入口**未被修改**（`readlink` 目标不变）且 `check` 反映新版本（物化版本 == 新 pin）。

### 异常

- **AC4**：Given `.pi` 目录只读，When 打开 pi 会话，Then 只输出一行 warn 且 pi 正常启动、其他功能不受影响（不 throw、不 exit）。
- **AC5**：Given 仓不是 git 仓库，When 扩展建链，Then 软链创建成功且**跳过** `.git/info/exclude` 写入（无副作用）。
- **AC6**：Given `symlinkSync` 被拒绝（模拟 `EPERM`），When 扩展建链，Then 回落写入 3 行 `exec` 包装，且 `./.pi/nao-fleet.sh check` rc=0。

### 边界

- **AC7**：Given 入口指向旧包名（`@nathan33/nao-skill`）或目标不存在，When 扩展启动，Then 入口被重建为当前包路径（幂等：连续两次启动后 `stat` mtime 与内容不再变化）。
- **AC8**：Given `NAO_ENTRY=off`，When 扩展启动且入口缺失，Then 不创建入口、不写 exclude（零动作）。
- **AC9**：Given 旧布局仓（`.agents/scripts/nao-fleet.sh` + `.agents/.nao-version` + 项目自定义 `.agents/skills/x/`），When `npx nao-fleet migrate`，Then 两处机制文件被删、入口被建、`.agents/skills/x/` **保留**，且 `check` rc=0。

### 负向闭环

- **AC10**：Given `.pi/npm` 被删除，When 执行 `./.pi/nao-fleet.sh check`，Then 输出**单行**含恢复命令（`pi install -l --approve npm:nao-fleet@<pin>`）且 rc=2（不得是无声的 `No such file or directory`）。
  - **形态限定（2026-12-01 PM 裁定 R1）**：本 AC 按**包装形态**验收。软链形态下 bash 在解析链接阶段即 ENOENT（任何脚本都拦不到），属**已知局限**——恢复路径 = pi 下次启动重物化 / `npx nao-fleet init`；需要「缺失即给恢复提示」的部署用 `NAO_ENTRY_SYMLINK=off` 强制包装形态。
- **AC11**：Given `.pi/npm` 被删除后重新打开 pi（pi 自行重新物化），When 再次执行 `check`，Then 恢复正常 rc=0（入口目标路径不含版本 ⇒ 自愈）。
- **AC12**：Given 入口存在但 pin 与物化版本不一致（手改 pin），When 执行任一命令，Then `DEGRADED: 机制包版本不符` rc=2（校验未被绕过）。

### 设计一致性

- **AC13**：活文档中 `bash .agents/scripts/nao-fleet.sh` **作为推荐用法零残留**（`README` / `AGENTS.md` / `docs/INSTALL.md` / `.agents/{prompts,skills,checklists,common}` / `.github` / `bin` 的用户可见输出）；**保留项白名单**（不算残留）= `tests/` 内 lab 副本与 `$T4_ROOT` fixtures · 机制仓自身指向包内真脚本的引用 · `bin/` 迁移/删除逻辑中的字面量 · `$NAO_FLEET/.agents/…` 跨仓调用 · 迁移说明里描述「旧路径被删除」的句子。归档目录**逐字未变**（`git diff --stat` 对 `docs/{reports,prds,adr,research,releases,T*}` 为空）。
- **AC14**：`check` 新增「入口形态」一行 + 「活文档残留旧路径」**warn-only** 探针（不改 rc）。
- **AC15**：下游仓迁移后与舰队相关的 tracked 文件**仅** `.pi/settings.json`（`git status` / `git ls-files` 断言；`.agents/skills/` 按项目实际保留）。

### 判据实现约束（防作弊口径，RD 必须照此实现）

- 入口存在**不得**作为通过判据：AC1/AC3 必须断言 `readlink` 目标 + `check` rc 双证据。
- 幂等（AC7/BR4）必须用「连续两次启动后 `stat`/内容不变」证明，不得只跑一次。
- AC4/AC5/AC6 必须用故障注入（chmod 只读、非 git 目录、mock `EPERM`）实测，不得以「代码里 try/catch 了」代替。
- AC10 必须校验**输出含恢复命令且 rc=2**；退化成 bash 的 `No such file or directory` 视为不通过。
- AC13 必须有「归档目录 diff 为空」的证据行，不得只报「已替换 N 处」。

## 八、上线闭环

- **版本**：`0.40.0`（MINOR；对下游是**一次性迁移**，release notes 首段必须写「升级后需跑一次 `npx nao-fleet migrate`」）。
- **发布顺序**：PRD → 开工卡 → RD 实现 → QA 报告 → PM 验收 → RD squash 合并 → PM 打 tag `v0.40.0` → GitHub Release → 用户 `npm publish` → PM 直连 registry 核验 integrity。
- **金丝雀（用户 2026-12-01 裁定）**：先只迁 `nao-todo` 一个仓（`pi install -l npm:nao-fleet@0.40.0` → `npx nao-fleet migrate` → `check` rc=0 → 旧入口确认消失）；用户验收后才推其余四仓（`nao-guesthouse` · `nue-ui` · `nao-todo-server` · `nao-omarchy-plugins`）。
- **下游仓同步**：各仓自己 README / AGENTS.md 若写死旧路径，随该仓迁移一并改；机制仓内 78 文件随本任务 PR。
- **回滚路径**：`pi install -l npm:nao-fleet@0.39.0` + `npx nao-fleet@0.39.0 init`（恢复 `.agents/scripts/nao-fleet.sh` 复制品布局）；入口文件 `rm` 即回「无入口」。**无数据迁移**，回滚无残留风险。
- **不可逆项**：删除 `.agents/scripts/nao-fleet.sh` / `.nao-version`（可由 `0.39.0` 的 `init` 重新生成，故可逆）；不删任何项目自定义 `.agents/skills/`。

## 九、变更治理

- 本任务合并后，机制仓内**新写**的命令引用一律用 `.pi/nao-fleet.sh`；`check` 的 warn-only 探针负责拦回潮（AC14）。
- `docs/INSTALL.md` 增「入口与迁移」一节（含旧仓迁移三步、CI 里 `npx nao-fleet init`、Windows 回落说明）。
- `.agents/skills/nao-fleet/SKILL.md` 与角色卡内命令同步更新（属 78 文件范围）。
- **到期条目**：若某下游仓在 `0.40.0` 后 2 个 MINOR 仍未迁移，由 PM 在 `docs/tasks-state.md` 记一笔遗留（接受含到期日 / 转办 / 关闭三出口）。
- 归档不重写：本次不产生「历史文档路径统一」类任务；如将来需要，另立只读索引任务。

## 附：PM 裁定记录（2026-12-01 · RD 首轮回执后）

- **R1 · AC10 按包装形态验收**：软链形态缺包时 bash 层 ENOENT 无法拦截（实测：`rm -rf .pi/npm` 后 `./.pi/nao-fleet.sh` ⇒ `No such file or directory`）。保留软链为默认（用户偏好 + 路径不含版本 ⇒ AC11 自愈），包装形态承担 AC10；`NAO_ENTRY_SYMLINK=off` 供需要守卫的部署强制包装。AC10 已按此改写。
- **R2 · check 探针落 shim 接受**：为守「机制本体零改动」红线，探针在 shim 转发前打印（仅 `check` 首参数触发，`NAO_ENTRY_PROBE=off` 可关）。**收窄要求**：扫描面限于活文档（`README.md` / `AGENTS.md` / `docs` / `.agents`），排除 `tests` · `T[0-9]*` · `scripts` · 归档目录 —— 否则下游仓有 `tests/` 即永久 warn。
- **R3 · AC13 口径修正**：原 78 文件 / 283 处为 PRD 计数口径错误（含 tests lab 副本与机制仓自我引用），改按「推荐用法零残留 + 归档逐字不动 + 保留项白名单」验收；AC13 已按此改写。REWORK 期间补出三处**真实缺陷**：`init`/`install` 收尾的下一步命令仍指旧路径（照抄必 ENOENT）、`term.sh` 后端冲突提示指旧路径、`--no-shim`/`shim` 措辞承诺写入已不存在的文件。
- **红线一次性例外（PM 授权）**：`.agents/scripts/fleet/lib/term.sh` **仅第 85 行** 的 printf 字符串内入口路径改为 `./.pi/nao-fleet.sh`，逻辑/变量零改动（`git diff --numstat` = `1 1`）。
- **Windows 未真机验证** = 按 §三 非范围接受；由 `NAO_ENTRY_SYMLINK=off` 注入覆盖代码路径。
