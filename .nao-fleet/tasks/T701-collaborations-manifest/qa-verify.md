# QA 验收报告 · T701 联动仓 manifest 迁移

- 任务：T701（Issue #516）· 分支 `feat/516-collaborations-manifest` · 验收提交：`13f48a0`
- 日期：2026-12-25 · 角色：qa
- **结论：放行（AC1–AC5 全部 PASS）**。目标门禁全部 rc=0；全量 `npm test` 按批次口径留到发版前，本轮不重复跑。

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --case 39
bash tests/t4/run.sh --case 40
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 33
bash tests/t4/run.sh --case 37
bash tests/t4/run.sh --case 38
bash tests/t4/run.sh --case 78
npm run docs:build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
grep -rn 'fleet\.yaml' --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.vitepress .
```

另做独立数据通道/变异探针（不经 t4 夹具）：直接 `source core.sh + manifest.sh` 对临时夹具仓调 `fleet_manifest_load`，依次测「合法（含 description/default_branch）→ 顶层未知键 → 项未知键 → 改回合法 → 仅旧路径 → 新旧并存」。

## 二、实测数字（命令 + 输出）

- `bash .agents/scripts/nao-fleet.sh check`：rc=0，`check: OK · roles=7 · files=128`
- `npm run check:agents`：rc=0（tsc 无报错）
- `bash tests/t4/run.sh --case 39`：rc=0，PASS，断言 111 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 40`：rc=0，PASS，断言 52 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=2（白名单 `40:backend-gate` ×2）
- `bash tests/t4/run.sh --case 06`：rc=0，PASS，断言 399 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=2（白名单）
- `bash tests/t4/run.sh --case 33`：rc=0，PASS，断言 67 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=1（白名单）
- `bash tests/t4/run.sh --case 37`：rc=0，PASS，断言 32 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=0
- `bash tests/t4/run.sh --case 38`：rc=0，PASS，断言 40 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=2（白名单）
- `bash tests/t4/run.sh --case 78`：rc=0，PASS，断言 35 条全 PASS，SKIP=0 · DEGRADE=0 · NOTE=0
- `npm run docs:build`：rc=0，`build complete in 4.28s`
- `npm --prefix apps/document run check:links`：rc=0，扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处
- `node apps/user-view-check/check.mjs`：rc=0，扫描 37 个文件未发现裸写机制路径；init 基准 24 项（预置 9 + 产出 15）；白名单 4 条（其中旧 `.agents/fleet.yaml` 标为迁移兼容期）
- 变更规模：`git show --shortstat --oneline 13f48a0` ⇒ 13 files changed, 211 insertions(+), 56 deletions(-)；函数清单 `functions.txt` 未被改动，case 06 三向守恒断言 PASS。

独立探针输出：
- 合法 `.nao-fleet/collaborations.yaml`（`version: 1` + `description` + `default_branch`）⇒ rc=0，记录流 `ROOT|REPO api`，无 warn
- 顶层 `bogus: 1` ⇒ rc=1，`<repo>/.nao-fleet/collaborations.yaml:1 未知键 bogus（顶层只接受 version / repos；slug 为弃用键）`
- 项内 `surprise: x`（第 5 行）⇒ rc=1，`<repo>/.nao-fleet/collaborations.yaml:5 未知键 surprise（repos 项只接受 code / path / description / default_branch）`
- 改回合法 ⇒ rc=0 恢复绿（变异自证：塞未知键必 fail loud、改回必绿）
- 仅旧 `.agents/fleet.yaml` ⇒ rc=0，记录流含 `DEPRECATED path-old`，可读可用
- 新旧并存 ⇒ rc=0，记录流含 `DEPRECATED path-both`，取新路径

## 三、逐 AC 验收结果

- **AC1 PASS（主路径 + schema 可选字段）**：case 39 夹具 `write_manifest` 已切 `.nao-fleet/collaborations.yaml`，含 `version: 1`、`description: API 服务`、`default_branch: main`；B/C/D 断言 pane cwd = 目标仓、workspace/tab 归属与旧口径等价、`status` rc=0；J 断言 `close rd-fe@api` 按 manifest `code→path` 回落；F「version 缺省默认 1、ensure @api rc=0、无弃用 warn」PASS；`version: 2` 与 `default_branch: bad branch` 均 fail loud 且零 pane；未知顶层/项键失败并点名 `文件:行号 字段 原因`（新路径实际命中）。
- **AC2 PASS（旧路径兼容 / 并存 / 非法报错）**：M「仅旧路径」仍可读、`@api` 生效、stderr 恰 1 行弃用 warn 且提示迁移到 `.nao-fleet/collaborations.yaml`；N「并存」新路径生效、`oldrepo` 不可命中且报错列出新 manifest 可用 code、每命令恰 1 行 warn；F 非法 manifest 报错点名 `.nao-fleet/collaborations.yaml:<行>`；`ensure.sh` 报错文案已改指新路径。
- **AC3 PASS（PM 自然语言写入 + 文档 + user-view-check）**：`.agents/skills/nao-fleet-customize/SKILL.md` 新增「联动仓配置场景」：核对路径/代号 → 完整草案 → 用户确认后写 `.nao-fleet/collaborations.yaml` → `check`；明文禁静默添加默认仓、只写新路径、旧路径迁移需在草案明示。`docs/INSTALL.md`、`README.md`、`AGENTS.md`、文档站 `multi-project.md`/`fleet-config.md`/`07-recovery.md` 已切新路径并含旧路径兼容与迁移说明；`user-view-check` rc=0，旧路径白名单仅以「迁移兼容期」保留且打印可见。
- **AC4 PASS（负向闭环）**：`check`、`check:agents`、`--case 39`、`--case 40`、受影响用例 06/33/37/38/78、文档站 `build`/`check:links`、`user-view-check` 全部 rc=0；case 39 已新增旧路径仅存/并存两态断言与 schema 非法断言；case 40 夹具迁至新路径。
- **AC5 PASS（设计一致性 / live 引用清单）**：live 面剩余 `fleet.yaml` 引用逐处可解释，无漏改：
  - `.agents/scripts/fleet/lib/manifest.sh`：旧路径兼容读取、warn 单源文案、路径优先级注释（预期保留）
  - `.agents/scripts/fleet/lib/ensure.sh`：manifest 来源注释（预期保留）
  - `.agents/skills/nao-fleet-customize/SKILL.md`：旧路径迁移场景说明（预期保留）
  - `docs/INSTALL.md`、`README.md`、`AGENTS.md`、`apps/document/content/advanced/{multi-project,07-recovery}.md`：旧路径兼容/迁移说明（预期保留）
  - `tests/t4/cases/39-fleet-manifest.sh`：旧路径兼容夹具与静态断言（预期保留）
  - `apps/user-view-check/{README.md,check.mjs}`：迁移兼容期白名单（预期保留）
  - `docs/T595-multirepo-naming/design.md`、`docs/T619-ref-audit/qa-report.md`：历史任务文档（冻结面，未改）
  - 新路径统一为 `.nao-fleet/collaborations.yaml`；未改放置键语义与会话命名，未改 `.nao-fleet/` 台账，未改历史冻结目录；schema 仅按 PRD 新增 `version`/`description`/`default_branch` 并保持既有校验规则。

## 四、未覆盖项与风险

- **未覆盖**：全量 `npm test` / `test:t4:full` 本轮未跑（按项目口径：全量放批次收尾/发版前，本轮目标用例 + 受影响用例 + 门禁已覆盖）。无其它未覆盖项。
- **已知残留**：旧 `.agents/fleet.yaml` 仅兼容可读并按 PRD 保留至下个 MINOR 移除；历史任务文档中仍保留旧路径字样（冻结面不改）。
- **放行**：是（AC1–AC5 全 PASS，目标门禁 rc=0）。
