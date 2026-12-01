# PRD · 入口迁移：`.pi/nao-fleet.sh`（链入机制包）+ 下游仓去机制文件

- 任务：**T609** · Issue [#313](https://github.com/Nathan3303/nao-fleet/issues/313) · 分支 `feat/313-pi-entry`
- 类型：机制布局变更（下游仓文件面 + 入口定位 + 安装/迁移路径）
- 成熟度判定：**命中 3 条**（用户已就「工具与项目文件脱离」给结论 · 可复现实测齐备 · 5 项实现分支 2026-12-01 逐条拍板）⇒ 免 grill

## TL;DR

下游仓靠 `.agents/scripts/nao-fleet.sh`（**123 行复制品**）进入舰队：包一升级就得跑 `init` 才不漂，仓库还得背着 `.agents/{scripts,.nao-version}`。本单把入口迁到 **`.pi/nao-fleet.sh`**——软链指向 `.pi/npm` 包内 shim（Windows 回落短包装，含缺失守卫，实测 6 行），由 pi 扩展工厂期幂等铺设；下游仓只剩 `.pi/settings.json`，路径不含版本号 ⇒ **升级后自动指新版，更新只要一条命令**。

## 一、问题证据

- **实测①（位置即身份，硬阻塞）**：shim 软链到 `.pi/` 后调用，`bash -x` 显示 `SHIM_DIR=<proj>/.pi` → **`PROJ_ROOT=/tmp`（父目录）** → `SETTINGS=/tmp/.pi/settings.json` ⇒ `DEGRADED` **rc=2**（包明明在）。根因 `bin/shim/nao-fleet.sh:31-33`：项目根由自身位置上推两级。
- **实测②（同文件放回原位就正常）**：软链留在 `<proj>/.agents/scripts/` ⇒ `check: OK` **rc=0**。坏的只是「位置算术」，不是软链本身。
- **实测③（复制品会漂）**：截至 0.39.0 升级轮，三个下游仓的 shim 与包内 `bin/shim` 有 18 行实变，须 `init` 刷 `shim write`；同轮 `.nao-version` 与 pin 漂移（`nao-guesthouse` pin `0.24.0` / 文件 `0.22.6`；`nue-ui` 更旧）。
- **实测④（`.nao-version` 无人读）**：唯一读者是 `bin/nao-skill.js:175` 的旧版全量安装路径（打一条「检测到旧版安装」warn）；shim-only 布局下零读点。
- **5 Whys**：升级麻烦 ⇒ 入口是复制品要 `init` 同步 ⇒ 为何复制 ⇒ shim 靠自身位置推项目根、位置一变就崩 ⇒ 为何靠位置 ⇒ `<脚本>/../..` 最省事、没打算让它离开 `.agents/scripts/` ⇒ **根因：入口「我在哪个项目」绑在「文件位置」上，于是只能复制在项目内，无法指向包内唯一副本。**

## 优先级（战略筛子 + RICE）

- **战略筛子 · 产品定位**：用户裁定「工具与项目文件应当脱离，下游仓重点在功能而非舰队版本与流程」；现布局让每仓长期背负「机制副本 + 版本戳 + 同步动作」，与之相反。
- **RICE**：Reach 5 · Impact 3 · Confidence 0.8（Windows 回落未真机）· Effort 3 ⇒ **≈ 4.0**。
- **MoSCoW**：软链入口 + 扩展自动铺 + `init` 兜底 + 旧文件清理 = Must；Windows 回落包装 = Should；`--legacy-shim` 兼容指针 = Won't。

## 二、目标指标

- 下游仓与机制相关的文件面只剩 **1 个**（`.pi/settings.json`）；`.agents/scripts/nao-fleet.sh`、`.agents/.nao-version` **消失**（项目自定义 `.agents/skills/` 保留）。
- **升级 = 1 条命令**（`pi update --extensions` 或改 pin 后 pi 启动物化）：入口**无需**刷新。
- 入口路径 `.pi/nao-fleet.sh <cmd>`（16 字符 vs 旧 30 字符）。
- `check` 可诊断入口形态（`symlink→` / `wrapper` / `missing` / `dangling`）。
- **不回归**：pin==物化校验、`NAO_SHIM_ENTERED` 防重入、`DEGRADED` 单行、`NAO_FLEET`/`NAO_SKILLS` 解析序、全部命令行为与退出码语义逐字不变。

## 三、范围 / 非范围

**范围内**

- **shim 定位改造**（`bin/shim/nao-fleet.sh`）：项目根改由「调用路径形状 + git toplevel + `$PWD`」判定；包根增加「真实路径上溯」候选（node `fs.realpathSync`，跨平台）。
- **入口铺设**：新增 pi 扩展（工厂期）幂等建 `<proj>/.pi/nao-fleet.sh`；软链被拒时回落短包装；忽略写 `.git/info/exclude`。
- **CLI**：`init` 建入口（`--no-entry` 跳过）；`migrate` 清理旧布局（删两份机制文件，保留 `.agents/skills/`）；`--dry-run`。
- **探针**：`check` 报入口形态 + 活文档残留旧路径（warn-only，扫描面限活文档）。
- **引用替换与用例**：活文档/用例/bin 的推荐用法；`cases/01`·`05`·`08`·`10` 调整 + 新增 `63-pi-entry.sh`。
- **首发版本** `0.40.0`（MINOR，含必须执行一次的 `migrate`）。

**非范围**

- **不改机制本体**：`.agents/scripts/nao-fleet.sh`（305 行）+ `fleet/lib/*.sh`（7599 行）零改动（唯一例外见文末裁定记录）。
- 不改命令行为/参数/退出码语义与 `--json` 机读面。
- 不重写归档（`docs/{reports,prds,adr,research,releases,T*}`）。
- 不承诺 Windows 真机验证；不动 pi 宿主与 `.pi/npm` 物化机制。
- 不保留 `--legacy-shim` 兼容期（用户裁定直接删）。

## 四、用户场景

- **A · 日常**：进仓 `./.pi/nao-fleet.sh check`，任何子目录都能跑（cwd/git 定位，不依赖自身位置）。
- **B · 升级**：改 pin → `pi update --extensions`，入口不用碰，`check` 立刻反映新版。
- **C · CI / 无 pi 会话**：`npx nao-fleet@<pin> init` 一条命令铺好入口（离线可跑）。
- **D · 排障**：`.pi/npm` 被删时入口给单行恢复命令，而不是 `No such file or directory`（软链形态局限见 R1）。

**关键路径**：`pi install -l` → 开 pi（建链）→ `check` → `ensure pm …` → `pi update --extensions` → 入口自动最新。
**页面状态清单**：不适用（CLI 布局，无 UI 呈现面）—— 显式声明。

## 五、业务规则

- **BR1 单一入口**：迁移后 `<proj>/.pi/nao-fleet.sh` 是唯一入口；`.agents/scripts/nao-fleet.sh` 不再生成。
- **BR2 零副本**：项目内不存机制副本；入口为软链或短包装，都不含机制逻辑。
- **BR3 路径不含版本**：目标固定 `.pi/npm/node_modules/nao-fleet/…` ⇒ 升级后自动指新版。
- **BR4 幂等**：已正确 ⇒ 零写；缺失/旧包名/悬空 ⇒ 重建；连跑两次 effect = 0、rc = 0。
- **BR5 不阻塞会话**：建链失败（只读、无权限、非 git、符号链接被拒）仅一行 warn，绝不 throw。
- **BR6 不污染 tracked 文件**：只写 `.git/info/exclude`。
- **BR7 校验不降级**：pin 校验、防重入、`DEGRADED` 提示全部保留。
- **BR8 归档不动**：归档目录内旧路径保持原样。
- **BR9 项目技能保留**：`.agents/skills/<项目自定义>/` 不得删除。
- **BR10 逃生阀**：`NAO_ENTRY=off`（不建链）/ `init --no-entry`；需守卫的部署用 `NAO_ENTRY_SYMLINK=off` 强制包装形态。

## 六、NFRs（业务视角）

- **启动开销**：入口检查为单次 fs 检查，p95 < 5ms，不 fork 子进程、不联网。
- **静默**：入口已正确 ⇒ 零输出；异常恰一行 warn 进 stderr。
- **可诊断**：`check` 报入口形态与 pin 一致性，排障不读源码。
- **零网络**：`init`/`migrate`/扩展建链不访问网络。
- **可回滚**：`rm` 入口即回「无入口」；旧版 pin + `init` 可完整回退。

## 七、AC（五覆盖分组）

### 主路径

- **AC1**：Given 包已物化、pin `nao-fleet@0.40.0`，When 开一次 pi 会话，Then `<proj>/.pi/nao-fleet.sh` 为指向 `npm/node_modules/nao-fleet/bin/shim/nao-fleet.sh` 的相对软链（`readlink` 断言）且 `./.pi/nao-fleet.sh check` rc=0。
- **AC2**：Given 入口就绪，When 从子目录执行 `../.pi/nao-fleet.sh check`，Then rc=0 且主要结论行与根目录一致；**上下文相关行允许差异**（实测少 2 行：codegraph / 台账段，属既有 check 行为，2026-12-01 裁定接受）。
- **AC3**：Given 入口就绪，When 升级 pin 并 `pi update --extensions`，Then 入口未被修改（`readlink` 不变）且物化版本 == 新 pin。

### 异常

- **AC4**：Given `.pi` 只读，When 扩展建链，Then 仅一行 warn，pi 正常启动（不 throw、不 exit）。
- **AC5**：Given 非 git 目录，When 建链，Then 软链创建成功且跳过 `.git/info/exclude` 写入。
- **AC6**：Given `symlinkSync` 被拒（mock `EPERM`），When 建链，Then 回落写入短包装（含缺失守卫，实测 6 行）且 `./.pi/nao-fleet.sh check` rc=0。

### 边界

- **AC7**：Given 入口指向旧包名或目标不存在，When 扩展启动，Then 重建为当前包路径；连跑两次后 `stat`/内容不再变化（幂等）。
- **AC8**：Given `NAO_ENTRY=off`，When 入口缺失，Then 不建链、不写 exclude（零动作）。
- **AC9**：Given 旧布局仓（旧入口 + `.nao-version` + 自定义 `.agents/skills/x/`），When `npx nao-fleet migrate`，Then 两份机制文件被删、入口建好、`skills/x/` 保留、`check` rc=0。

### 负向闭环

- **AC10**：Given `.pi/npm` 被删，When 执行 `./.pi/nao-fleet.sh check`，Then 单行含恢复命令 + **rc=2**；**按包装形态验收**（R1：软链形态 bash 层 ENOENT 拦不到，属已知局限）。
- **AC11**：Given 删包后重开 pi（pi 自行重物化），When 再跑 `check`，Then 恢复 rc=0（路径不含版本 ⇒ 自愈）。
- **AC12**：Given 手改 pin 致版本不符，When 执行任一命令，Then `DEGRADED: 机制包版本不符` rc=2。

### 设计一致性

- **AC13**：活文档**推荐用法零残留**（`README` / `AGENTS.md` / `docs/INSTALL.md` / `.agents/{prompts,skills,checklists,common}` / `.github` / `bin` 用户可见输出）；白名单不算残留 = tests lab 副本与 `$T4_ROOT` fixtures · 机制仓指向包内真脚本的引用 · `bin/` 迁移字面量 · `$NAO_FLEET/.agents/…` 跨仓调用 · 说明「旧路径被删」的句子；归档 **`git diff --stat` 为空**。
- **AC14**：`check` 有入口形态行 + 活文档残留 warn-only（不改 rc）；`tests/`、`docs/T*` 内旧路径**不计数**。
- **AC15**：迁移后与舰队相关的 tracked 文件**仅** `.pi/settings.json`（`.agents/skills/` 按项目实际保留）。

### 判据实现约束（防作弊）

- 入口存在不得作通过判据：AC1/AC3 须 `readlink` + rc 双证据。
- 幂等须「连跑两次比 `stat`/内容」，不得只跑一次。
- AC4/AC5/AC6 须故障注入实测，不得以「代码里有 try/catch」代替。
- AC10 须断言「含恢复命令 + rc=2」；退化成 bash ENOENT 视为不通过。
- AC13 须给「归档 diff 为空」证据行，不得只报替换处数。

## 八、上线闭环

- **版本** `0.40.0`；release notes 首段必须写「升级后需跑一次 `npx nao-fleet migrate`」。
- **顺序**：PRD → 开工卡 → RD → QA → PM 验收 → RD squash 合并 → tag `v0.40.0` → Release → 用户 `npm publish` → PM 核验 integrity。
- **金丝雀（用户裁定）**：先只迁 `nao-todo`（装包 → `migrate` → `check` rc=0 → 旧入口消失）；用户验收后再推其余四仓。
- **回滚**：装回 `0.39.0` + `npx nao-fleet@0.39.0 init` 恢复旧布局；`rm` 入口即回无入口。无数据迁移。
- **可逆性**：被删的两份机制文件可由旧版 `init` 重新生成；不删项目自定义 `.agents/skills/`。

## 九、变更治理

- 合并后机制仓新写引用一律 `.pi/nao-fleet.sh`，回潮由 AC14 探针拦。
- `docs/INSTALL.md` 增「入口与迁移」一节（旧仓迁移三步 · CI 用 `npx nao-fleet init` · 形态与局限）。
- 到期条目：某下游仓在 `0.40.0` 后 2 个 MINOR 仍未迁 ⇒ 台账记遗留，走三出口。

## 附：PM 裁定记录（2026-12-01）

- **R1 · AC10 按包装形态验收**：软链形态缺包时 bash 解析阶段 ENOENT（实测），任何脚本拦不到；恢复路径 = pi 重物化 / `npx nao-fleet init`，需守卫的部署用 `NAO_ENTRY_SYMLINK=off`。
- **R2 · 探针落 shim 接受**（守机制本体零改动）：仅 `check` 首参数触发，扫描面限活文档，排除 `tests` · `T[0-9]*` · `scripts` · 归档目录。
- **R3 · AC13 口径修正**：原「78 文件 / 283 处」为 PM 计数错误（含 tests lab 副本），改按「推荐用法零残留 + 归档逐字不动 + 白名单」。REWORK 补出三处真实缺陷：`init`/`install` 收尾命令指旧路径、`term.sh` 冲突提示指旧路径、`--no-shim` 措辞。
- **R4 · AC2 输入差异接受**：子目录调用比根目录少 2 行 warn-only 上下文行（既有行为，非本任务引入）。
- **红线一次性例外**：`fleet/lib/term.sh` 仅第 85 行 printf 字符串内路径，逻辑零改动（`numstat` = `1 1`）。
- **Windows 未真机验证**：按非范围接受，由 `NAO_ENTRY_SYMLINK=off` 覆盖代码路径。
