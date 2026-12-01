# T609 QA 验收报告 —— 下游入口迁移 `.pi/nao-fleet.sh`

- 状态：已定稿（待 PM 验收） · 更新：2026-12-01 · Owner：qa
- 指针：`docs/T609-pi-entry/prd.md`（AC1–AC15 + R1/R2/R3/R4）· `docs/T609-pi-entry/kickoff.md`

## 结论（首屏）

**放行，附环境 SKIP 说明**：HEAD `be708d2` 两档实测 —— 默认档 `npm test` **rc=0（52/52 PASS，0 FAIL）**；full 档 52/52 PASS、0 FAIL，**rc=1 仅由 `T4_REQUIRE_FULL=1` 与 `SKIP=1` 触发**（`cases/32` 的 `form=app` 无 herdr TUI 生产端点，环境所致，非代码红）。D1/D2/D3 全部关闭。无开放缺陷。
- 环境 SKIP 说明：本机 `NAO_TERMINAL=app` ⇒ `cases/32` 段内 2 条端点断言 `[SKIP]`（`缺 HERDR_SOCKET_PATH 且缺 HERDR_SESSION；form=app`）；TUI 形态下应 SKIP=0。`DEGRADE=0`、`NOTE=18` 全白名单。
- 已知残留：软链形态缺包 = bash ENOENT（R1 接受）；Windows 未真机（非范围）。

## 环境与命令

- worktree `/home/nathan/Projects/nao-skills-t609` · 门禁 HEAD **`be708d2`** · **静默工作区**（两档前后 `git status --porcelain` 均空；`qa-report.md` 落盘在门禁之后，未跟踪）。
- 依赖：`npm ci`（原 worktree 无 `node_modules`，`tsc` 缺失 ⇒ 首次 `npm test` exit=127；仅装 devDeps，已 gitignore）。
- 默认档：`npm test` → **EXIT=0**（日志 `/tmp/t609-npmtest2.log`）。
- full 档：`bash tests/t4/run.sh --full` **不是有效旗标**（`参数错误: 未知选项: --full`）；按项目单源跑 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`（= `npm run test:t4:full`）→ **EXIT=1**（日志 `/tmp/t609-full2.log`）。

## 全量分项数字（HEAD be708d2）

- 默认档 `npm test`：cases **52** · PASS **52** · FAIL **0** · SKIP=**1** · DEGRADE=**0** · NOTE=**18**（全白名单）；断言行 **3332**（PASS 3332 / FAIL 0）。`RESULT: PASS（SKIP=1 · DEGRADE=0 · NOTE=18 · NOTE白名单=18）`。
- full 档（`T4_REQUIRE_FULL=1`）：cases **52** · PASS **52** · FAIL **0** · SKIP=**1** · DEGRADE=**0** · NOTE=**18**；断言行 **3332**（PASS 3332 / FAIL 0）。唯一失败行：`RESULT: FAIL（T4_REQUIRE_FULL=1 且 SKIP=1 + DEGRADE=0 >0 —— 发布前置要求两者均为 0）`。
- 取数：`grep -cE '^  [0-9]{2}  (PASS|FAIL|SKIP|BLOCKED)'` = 52；`grep -cE '^  [0-9]{2}  PASS'` = 52；`grep -cE '^\s+\[FAIL\]'` = 0；SKIP 行 = `cases/32` 2 条（`form=app`）。
- 目标用例：`--case 06` PASS（`SKIP=0 · DEGRADE=0 · NOTE=2`）· `--case 36` PASS（`SKIP=0 · DEGRADE=0 · NOTE=0`）。

## D1–D3 闭环

- **D1 已关闭**：PRD `144 行`（≤150），`check` 3 行、无 `! PRD 结构`（`bash .agents/scripts/nao-fleet.sh check | wc -l` → 3）。复跑 `--case 06` PASS · `--case 36` PASS；默认档 52/52、full 档 0 FAIL。修复链 `fe08e7a` → `9777b5c`（实测③「截至」）→ `be708d2`（AC1 pin 带包名，`@` 打断 loose 正则）。
- **D2 已关闭**：`prd.md:95` AC6 现写「短包装（含缺失守卫，实测 6 行）」，与实测 `wc -l .pi/nao-fleet.sh` = 6 一致。
- **D3 已关闭（R4 接受）**：`prd.md:142` 写入 R4 —— AC2 按「rc + 主要结论行一致；上下文相关行允许差异」，不再要求修 check。

## AC 逐条（判据 → 命令 → 关键输出 → 结论）

- **AC1 PASS**：`init` ⇒ `readlink` = `npm/node_modules/nao-fleet/bin/shim/nao-fleet.sh`（无版本），`check` rc=0。变异：改指错误目标 ⇒ `readlink` 断言必红。
- **AC2 PASS（R4）**：子目录 `../.pi/nao-fleet.sh check` rc=0、核心行一致；全文少 2 行 warn-only（台账/判据字段，既有行为，R4 接受）。
- **AC3 PASS（模拟）**：入口不动、物化版本与 pin 同升 0.40.1 ⇒ `readlink` 不变、`check` rc=0。（真实 `pi update --extensions` 未跑，见未覆盖。）
- **AC4 PASS**：`.pi` chmod 0555 + 无入口 ⇒ 工厂 `NO_THROW`，stderr 恰 1 行 `[nao-entry]`（EACCES），不落入口。
- **AC5 PASS**：非 git 目录 init ⇒ 软链创建成功、无 `.git`、无 exclude 写入。
- **AC6 PASS**：`NAO_ENTRY_SYMLINK=off` ⇒ 6 行短包装（含缺失守卫）、`check` rc=0。
- **AC7/BR4 PASS**：`init` 连跑 2 次 ⇒ mtime/readlink 不变；`ensureEntry` 两次 = `keep/keep`；旧包名目标 ⇒ 重建；`migrate` 二次 ⇒ 入口 mtime 不变、rc=0。
- **AC8 PASS**：`NAO_ENTRY=off` ⇒ 无入口、exclude 干净、`ensureEntry` = `{"action":"skip","warn":0}`。
- **AC9 PASS**：旧布局 migrate ⇒ 两文件删除、入口建立、自定义 skill md5 不变、`check` rc=0。
- **AC10 PASS（包装形态）**：删 `.pi/npm/node_modules` ⇒ rc=**2**、`DEGRADED:` 恰 **1** 行、含恢复命令、无 ENOENT、入口 md5 不变。软链形态 = rc=127（R1 已知，不判 FAIL）。
- **AC11 PASS（模拟）**：删包后重装 `.pi/npm`（不碰入口）⇒ `check` 恢复 rc=0。
- **AC12 PASS**：手改 pin `0.0.1` ⇒ rc=2 + `机制包版本不符（pin=0.0.1，实得=0.40.0）`。
- **AC13 PASS**：`git diff --stat <base>..HEAD -- docs/{reports,prds,adr,research,releases}` **空**；`docs/T*` 仅本任务活目录；活文档旧路径 21 处均白名单。
- **AC14 PASS**：入口形态 `symlink→` / `wrapper` / `missing` / `dangling→` 四态实测 + 残留 warn-only；P3 收窄：`tests/`+`docs/T*` 植 2 条 ⇒ 0，活文档植 1⇒1、再植⇒2、删回⇒0，rc 恒 0。
- **AC15 PASS**：金丝雀迁移并提交后 `git ls-files` 舰队相关 = `.pi/settings.json` + 项目 skill `.agents/skills/nue-ui/*`；旧入口/版本戳 0 条。

## 金丝雀（nao-todo 副本 `/tmp/t609-canary/proj`，用户仓零写）

- 基线 `git -C nao-todo archive HEAD`（真实旧布局：pin `@nathan33/nao-skill@0.30.0`、`.nao-version` 0.26.0、skill `nue-ui`）。`npm pack`：80 文件、`shasum e069c61e…`、`integrity sha512-u4R6/8QgUM7y9…`。
- `pi install -l file:<tgz>` 只登记路径、不作 `.pi/npm` 物化（实测）；等价物化 = `.pi/npm` `npm install <tgz>` + settings `npm:nao-fleet@0.40.0`。
- `migrate --dry-run` 盘面零写；`migrate` rc=0：`readlink` = `npm/node_modules/nao-fleet/bin/shim/nao-fleet.sh`，`.agents/scripts/nao-fleet.sh` 与 `.agents/.nao-version` 消失，skill md5 不变。
- 提交前 `git status --porcelain`：`D .agents/.nao-version` · `D .agents/scripts/nao-fleet.sh` · `M .pi/settings.json`（两条 D 为预期删除；提交后清零）。
- `./.pi/nao-fleet.sh check` rc=0；残留 warn 2 文件（`AGENTS.md`、`docs/archive/…`，warn-only，下游随迁移自改）。

## 机制本体与变异自证

- `git diff --numstat <base>..HEAD -- .agents/scripts/` = **`1 1 .agents/scripts/fleet/lib/term.sh`**（仅第 85 行 printf 路径，PM 授权）；无其他行改动。
- 变异 1：入口改指 `npm/node_modules/wrong/...` ⇒ `readlink` 断言必红。
- 变异 2：旧路径仅植 `tests/`+`docs/T*` ⇒ 探针 0 命中；植活文档 ⇒ +1/+2；删回 ⇒ 0（双向）。
- 变异 3：包装形态删 `.pi/npm/node_modules` ⇒ 单行 DEGRADED rc=2。
- 基线对照：`git archive 1d6395e` 实跑 `check` = 3 行；D1 期间 HEAD 多出第 4 行为 PRD warn（现已恢复 3 行）。

## 未覆盖与理由

- 真 `pi` 升级重物化（AC3/AC11 的真实 `pi update --extensions`）：0.40.1 未发布、0.40.0 未上 registry，无法离线复现；以「版本同升 + 路径无版本」等价验证。
- Windows 真机（symlink EPERM 真机路径）：PRD §三 非范围；以 `NAO_ENTRY_SYMLINK=off` 与只读 `.pi` 注入覆盖代码路径。
- 其余四仓迁移：PRD 金丝雀口径，验收后再推。

- 修订：2026-12-01 首版（52 例 2 红）；2026-12-01 二版（D1–D3 关闭；默认档 rc=0 / full 档仅环境 SKIP）。
