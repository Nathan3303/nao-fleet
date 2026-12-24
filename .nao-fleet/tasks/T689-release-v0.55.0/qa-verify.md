# QA 独立验收 · T689 准备 v0.55.0 发布

- 验收对象：`ff56053`（分支 `feat/488-release-v0.55.0`，PR #489 Draft，base `main`）
- 验收日期：2026-12-24 · 角色：qa
- 结论：**放行**（发布前门禁全绿；发布后核验项见「未覆盖」）

## 一、跑了什么命令（逐字）

1. `env -u NAO_SKILLS -u NAO_FLEET npm run test:t4:full`
2. `NAO_SKILLS=<仓库根> bash .agents/scripts/nao-fleet.sh check`
3. `npm run check:agents`
4. `node apps/user-view-check/check.mjs`
5. `npm run build --prefix apps/document`
6. `npm run check:links --prefix apps/document`
7. 辅助核验：`git rev-parse HEAD` / `git rev-parse main` / `git merge-base HEAD main` / `git status --porcelain` / `bash tests/t4/run.sh --list | tail -n +2 | wc -l` / `find .agents -type f | wc -l` / `gh pr view 489 --json body,...`

## 二、实测数字

| 门禁命令 | rc | 结果 |
| :--- | :--- | :--- |
| `env -u NAO_SKILLS -u NAO_FLEET npm run test:t4:full` | 0 | 例数 **81/81 PASS** · 断言 PASS 行 **4318** · FAIL **0** · SKIP **0** · DEGRADE **0** · NOTE **17**（全部白名单命中 17/17）· 收口行：`RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` |
| `NAO_SKILLS=<仓库根> bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=125`（`find .agents -type f` = 125，同口径一致） |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过 |
| `node apps/user-view-check/check.mjs` | 0 | 扫描 37 个文件，未发现裸写机制路径 |
| `npm run build --prefix apps/document` | 0 | 构建完成（3.86s） |
| `npm run check:links --prefix apps/document` | 0 | 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件 |

- 用例数口径：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` = **81**；本报告不以外推最大编号计数。
- NOTE=17 明细（全部在白名单内）：`06:static-contract` ×2、`09:backend-gate`、`15:backend-gate` ×3、`19:backend-gate`、`20:backend-gate`、`30:backend-gate`、`31:backend-gate`、`32:backend-gate`、`33:backend-gate`、`34:backend-gate`、`38:backend-gate` ×2、`40:backend-gate` ×2。
- 无功能代码改动（分支相对 `main` 仅 `package.json` 版本号 / `README.md` / 文档站 1 页 / 任务文档与台账）。

### 执行说明（如实记录）

- 首轮 `test:t4:full` 在 shell 额外 export 了 `NAO_SKILLS` 的情况下执行，用例 06 / 18 的宿主环境渗漏致 2 条断言红（夹具读到真仓而非夹具副本）；该跑次于用例 69 处达到工具 30 分钟上限被中断。清空 `NAO_SKILLS` / `NAO_FLEET` 后完整复跑，81 例全 PASS（上表数字即该次结果）。
- 该现象暴露测试继承宿主 `NAO_SKILLS` 的隔离缺口（`tests/t4/lib.sh` 仅 `unset NAO_FLEET`，用例 06/18 调用变形脚本时未带 `T4_NAO_UNSET_ARGS`）。属 main 上既有问题、与本发布改动无关，建议另开任务跟进，不阻塞本次发布。
- `npm test` 未单独重跑：其组成 `test:agents`（`check` + `check:agents`）与 `test:t4`（同一 81 例，`full` 模式更严）已分别覆盖，避免重复约 40 分钟全量。

## 三、逐条 AC

- **AC1：PASS**
  - `package.json` version = `0.55.0`。
  - `.nao-fleet/tasks/T689-release-v0.55.0/release-notes-v0.55.0.md` 存在且全仓唯一（`find` 1 个文件）；状态行 `状态：待核验`；正文无表格（`grep '^|'` 0 命中）；面向用户的「本次更新」段置前；「技术细节（可略过）」之前正文零内部编号/哈希泄漏（`T\d{3}` / `#\d+` / `DEF-` / 长哈希 0 命中）。
  - `README.md` 新增 1 行 `usage <任务号>` 命令示例；`apps/document/content/advanced/05-task-runtime.md` 新增 1 处 `usage` 小节（5.6），路径均为 `.pi/nao-fleet.sh usage ...` 与 `$NAO_SKILLS/.agents/...` 用户视角；`user-view-check` rc=0。
  - PR #489 正文含 `## 文档同步` 一节（列 README 与文档站改动路径）。
- **AC2：PASS（本阶段可验部分）· 发布后核验待 PM 执行**
  - 发布前守卫满足：notes 状态为「待核验」，未出现「已核验」；npm 行标注待核验后回填。发布后若 `npm view` latest≠0.55.0 或 integrity 不符，应保持「待核验」并报用户（下一个 PATCH 修正，不删 tag）。
- **AC3：PASS（发布前可验三项）· tag 校验待发布步骤**
  - 分支基于 `main`：`git merge-base HEAD main` = `git rev-parse main` = `0358f07`；`git status --porcelain` 为空（本报告提交前核验）；全量门禁全绿。
  - `v0.55.0` tag 尚未创建（本地与远场均无），符合「尚未合并发布」的当前阶段；合并后须核对 tag 指向 `main` 合并提交。
- **AC4：PASS**
  - 全量门禁 rc=0；`SKIP=0`、`DEGRADE=0`、`FAIL=0`（81/81 例 PASS），不存在「不干净结果写成发布成功」。
- **AC5：PASS（发布前可验部分）· Release 同源/标题待发布步骤**
  - `docs/README.md` 未加行（`v0.55.0` 0 命中，符合新布局只登记 task-idx；`check` rc=0）。
  - 归档行与台账一致：`.nao-fleet/task-archive.md:54` 新增 T688 归档行，`.nao-fleet/task-idx.md` 已移除 T688 并登记 T689。
  - 待发布步骤核对：GitHub Release 用同一 `release-notes-v0.55.0.md` 通过 `--notes-file` 创建，标题为裸 `v0.55.0`。

## 四、未覆盖项与理由 / 发布建议

### 未覆盖项

- **发布后动作未执行**：tag `v0.55.0` 创建与指向校验、GitHub Release 创建（同源/裸标题）、`npm publish`（恒由用户本地执行）、npm registry latest/integrity 核验（AC2）。理由：属合并后的发布步骤，由 PM / 用户执行；本阶段为发布前验收。
- **`npm test` 未单独重跑**：见「执行说明」，组成命令已分别覆盖且 `test:t4:full` 更严。
- **无视觉/UI 呈现类改动**：无需用户人工验收清单。

### 发布建议

**放行。** 建议 PM 验收后按流程合并 PR #489，再以 `main` 合并提交打 tag `v0.55.0`，用同一份 `release-notes-v0.55.0.md`（`--notes-file`）创建标题为裸 `v0.55.0` 的 GitHub Release；提醒用户本地执行 `npm publish`，发布后按唯一判据（latest=0.55.0 且 integrity 与本地 tarball 一致）核验并回填 notes 状态。

已知残留（非阻塞、非本次改动引入）：测试套件对宿主已导出的 `NAO_SKILLS` 隔离不完整（用例 06/18），建议另开任务修复。
