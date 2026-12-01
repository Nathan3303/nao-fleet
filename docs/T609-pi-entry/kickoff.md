# 开工确认卡 · T609（入口迁移：`.pi/nao-fleet.sh` + 下游仓去机制文件）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T609（Issue [#313](https://github.com/Nathan3303/nao-fleet/issues/313)） |
| 目标（一句话） | 下游仓的机制入口从 `.agents/scripts/nao-fleet.sh`（123 行复制品）迁到 `.pi/nao-fleet.sh`（软链进 `.pi/npm` 包内 shim，Windows 回落 3 行包装），由 pi 扩展在工厂期幂等铺设 + `init` 兜底；迁移后下游仓与舰队相关的 tracked 文件只剩 `.pi/settings.json`，升级只需一条命令 |
| 角色链 | `pm` → `rd-infra` → `qa`（**跳过** `arch-designer`：无新依赖/无技术选型，定位算法与包根解析序已在 PRD §七「判据实现约束」给定；**跳过** `uiux-designer`：无界面/交互/视觉变更）<br>1. **`pm`**：把需求变成 PRD + AC + 门禁红线，写开工卡、派单并在合并前做验收<br>2. **`rd-infra`**：按 PRD 改 shim 定位 / 扩展 / CLI / check 探针 / 用例与 283 处引用，开 worktree 实现并给可复现自查命令<br>3. **`qa`**：跑目标用例与发版前全量，出「命令 → 实测数字 → 未覆盖项 → 放行/不放行」报告，含故障注入与幂等复跑 |
| AC 指针 | `docs/T609-pi-entry/prd.md` §七（AC1–AC15，五覆盖 + 判据实现约束） |
| 门禁 | `bash .agents/scripts/nao-fleet.sh check` rc=0 · 目标用例 `--case 01` / `05` / `08` / `10` + 新增入口形态用例全绿 · **本地 `npm pack` 安装到 `nao-todo` 金丝雀**（`pi install -l <tarball>` → 迁移 → `check` rc=0）· 发版前 QA 跑一次全量 `npm test` + `test:t4:full`（本任务动核心机制 ⇒ 不适用「验收轮不跑全量」的宽松口径） |
| 红线 | **不动机制本体**（`.agents/scripts/nao-fleet.sh` 305 行 + `fleet/lib/*.sh` 7599 行）· **不重写归档文档**（`docs/{reports,prds,adr,research,releases,T*}`）· 不改 pi 宿主 · 不碰 `.pi/npm` 物化机制 · 不自行发版 / 不 `npm publish` / 不 push main · 不删项目自定义 `.agents/skills/` |
| 待澄清 / 待拍 | **已拍（2026-12-01，ask-me 五问全选推荐档）**：① 入口创建 = **扩展自动 + `init` 兜底** ② 老路径 = **直接删 + 批量替换（归档不动）** ③ 建链时机 = **扩展工厂期** ④ Windows = **试软链、失败回落包装** ⑤ 下游迁移 = **发版后统一迁（先 `nao-todo` 金丝雀）**；**待拍**：无 |
| 设计类 | 不适用（CLI 布局变更，无界面/交互/视觉规范） |
| 发布节奏 | `0.40.0`（MINOR，含必须执行一次的 `migrate`）；金丝雀 `nao-todo` 验收通过后再推其余四仓 |
| 用户确认结论 | **待确认**（PRD 完稿 2026-12-01，开工闸门未过） |

## 变更记录（字段改动只追加，不改原文）

- 2026-12-01 · `角色链` 字段增二级有序列表（每角色一句职责）—— 用户要求，开工卡尚未确认，故直接改本卡并留此记录。

## 开工确认（PM 2026-12-01 填 · **待用户确认**）

- **交付物 1 · shim 定位改造**（`bin/shim/nao-fleet.sh`）：项目根改由「调用路径形状（`.pi/x` ⇒ 上一级 / `.agents/scripts/x` ⇒ 上两级）+ `git rev-parse --show-toplevel` + `$PWD`」判定；包根新增「真实路径上溯两级」候选（仅当含 `.agents/roles.yaml`）；真实路径解析用 node（`fs.realpathSync`，跨平台，不依赖 `readlink -f`）；**保留** pin==物化校验、`NAO_SHIM_ENTERED` 防重入、`DEGRADED` 恢复提示。
- **交付物 2 · 入口铺设**：新增 `.agents/extensions/nao-entry.mjs`（工厂期执行、幂等、失败仅 warn、`NAO_ENTRY=off` 逃生）；`package.json` 的 `pi.extensions` 追加；忽略写 `.git/info/exclude`（幂等，不改 tracked `.gitignore`）；`symlinkSync` 失败回落 3 行 `exec` 包装。
- **交付物 3 · CLI**（`bin/nao-skill.js`）：`init` 建入口（`--no-entry` 跳过）；`migrate` 识别旧布局并清理（删 `.agents/scripts/nao-fleet.sh`、`.agents/.nao-version`，**保留** `.agents/skills/`）；`--dry-run` 输出计划。
- **交付物 4 · check 探针**：入口形态一行（`symlink→目标` / `wrapper` / `missing` / `dangling`）+「活文档残留旧路径」**warn-only**（不改 rc）。
- **交付物 5 · 引用替换**：78 文件 / 283 处（tests 46 · apps document 源码 17 · `.agents` 7 · bin 2 · docs 2 · README/AGENTS/package.json/`.github` 各 1）；归档 163 文件**逐字不动**，须给 `git diff --stat` 空证据。
- **交付物 6 · 用例**：调整 `cases/01`（live 文件集）·`05``08`（`.nao-version` 旧标记）·`10`（shim 锁→入口锁/迁移）；新增入口形态用例（symlink / wrapper 回落 / dangling / 非 git / `.pi` 只读 / `NAO_ENTRY=off`）。
- **不做**：机制本体改动 · 归档重写 · Windows 真机验证 · `--legacy-shim` 兼容指针 · 其余四仓迁移（金丝雀验收后另行安排）。
- **验收方式**：QA 逐条勾 AC1–AC15（含故障注入：只读 `.pi`、非 git、mock `EPERM`；幂等须连跑两次比 `stat`）+ 门禁四条 + 金丝雀仓 `nao-todo` 迁移报告 + 归档 diff 为空证据。
