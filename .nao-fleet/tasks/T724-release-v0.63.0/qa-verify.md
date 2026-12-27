# QA 独立验收报告 · T724（更新产品基线并发布 v0.63.0）

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 指针：`.nao-fleet/tasks/T724-release-v0.63.0/prd.md` §七 AC · `kickoff.md` · `release-notes-v0.63.0.md` · `defects.md`
- 被测：分支 `feat/564-release-v0.63.0` · 提交 `a4fdc852d08aea4c3ede11eca2af8eaa26cb8258`（被测基线：`805de91` 发布准备提交 + `fe94984` QA 报告 + `a4fdc85` 缺陷修复；此前 `805de91` 首次验收因 T724-DEF-01 阻塞）
- 派单范围：复验 T724-DEF-01 并闭环；重跑发布前全量门禁一次（只跑一次、不并行）与其它门禁；更新 QA 报告/缺陷。不执行 `npm publish`，不打 tag/Release，不合并 PR，不改功能代码。范围外：npm 发布后核验回填、tag/Release、归档行（PM/用户合并后动作）。
- 派单作用域与变异：静态断言作用域 = `package.json` + `package-lock.json` 3 行版本号、notes 用户正文（本次更新/请留意）逐行、`product.md` 90 行/10 章/0 表格与逐条事实、2 处文档同步与实现逐字、缺陷修复 1 行测试断言、门禁 rc 与计数；无功能代码改动。变异自证：由 T4 用例内自带变异负控覆盖（全量 85 例全 PASS）；QA 未对被测仓做代码变异。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=0

## 测试计划

- 测什么：复验 T724-DEF-01（修复仅 1 行测试断言、与 `help.sh` 输出一致、无同类旧断言）；目标用例 96 + 全量 T4 重跑；其余门禁复跑；复核 AC1–AC6 与准备态（基线/干净/无 tag/未写已核验）。
- 不测什么：`npm publish` 及发布后 `workbench release verify` 回填（用户/PM 发布后）；tag、GitHub Release、归档行提交（PM 合并前后动作）；UI 视觉呈现（本单仅静态文档/测试断言改动，不适用）。
- 风险评估：首轮风险（用例 96 旧断言导致的整数全量失败）已由 `a4fdc85` 修复并复验通过；当前无阻塞风险，残留为发布后核验回填环节。

## 分层对齐

- 静态契约/文档核对（版本号、notes、product.md、PR 元数据）+ 单元粒度的 CLI 帮助断言（用例 96 目标复跑）+ 全量 t4 回归套件（85 例）；无源码/构建配置改动，仅 1 行测试断言同步。
- 各态断言：全量重跑实测 PASS=85 例 / FAIL=0 例 / SKIP=0 / DEGRADE=0 / NOTE=17（白名单）；目标用例 96：RESULT PASS · 断言 270 PASS / 0 FAIL；`check`、`check:agents`、`user-view-check`、文档站 `build`/`check:links`、`release prep` 均通过。

## 数据通道

- 不适用：静态发布准备 + 门禁执行，无跨进程数据传递。被测数据经文件读写（`.nao-fleet/product.md`、`package*.json`、任务目录文档、测试断言文件）与 `gh pr view` 元数据读取；未依赖全局状态。

## ① 跑了什么命令（逐字）

```bash
cd <仓库根>
git log --oneline -3
git show --stat --oneline a4fdc85
git show a4fdc85 -- tests/t4/cases/96-workbench-draft.sh
bash .agents/scripts/nao-fleet.sh workbench -h | grep -n "draft"
grep -n "workbench -h|WB_OUT|draft issue|kickoff|dispatch" tests/t4/cases/96-workbench-draft.sh
sed -n '596,614p' tests/t4/cases/96-workbench-draft.sh
bash tests/t4/run.sh --case 96
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
npm run build --prefix apps/document
npm run check:links --prefix apps/document
bash .agents/scripts/nao-fleet.sh workbench release prep T724
bash tests/t4/run.sh --list | tail -n +2 | wc -l
T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh
```

> 全量命令等价于 `npm run test:t4:full`（`package.json` 脚本即 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`）；本轮重跑日志 `/tmp/t724-t4-full-rerun.log`；目标用例日志 `/tmp/t724-case96.log`。首轮失败证据保留于 `/tmp/t724-t4-full.log`（历史记录，非本次结论）。

## ② 实测数字

- `git show --stat a4fdc85`：`tests/t4/cases/96-workbench-draft.sh | 2 +-`，1 file changed, 1 insertion(+), 1 deletion(-)；仅 line 601 旧子串同步为含 `acceptance-comment` 的当前帮助输出，未改功能/help/notes/product.md/QA 报告。
- 目标用例：`bash tests/t4/run.sh --case 96` → RESULT: PASS · 断言 270 PASS / 0 FAIL · SKIP=0 · DEGRADE=0 · NOTE 0 条 · 墙钟 7s（缓存 `/tmp/nao-t4.183TQR` 已清理）。
- 发布前全量重跑：**`test:t4:full` rc=0 · RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）· 用例数=85（`--list` 85 行）· PASS=85 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 · 断言 5765 PASS / 0 FAIL · 墙钟 923s**。
- 其它门禁复跑：`check` rc=0 · `check: OK · roles=7 · files=134`；`check:agents` rc=0；`user-view-check` rc=0 · 扫描 39 个文件；文档站 `build` rc=0（build complete in 3.98s）；`check:links` rc=0 · 扫描 124 文件（html 40）· 319 资源属性；`workbench release prep T724` rc=0 · notes 用户正文核对 ✅ 无内部痕迹 · 版本一致 0.63.0 · notes 状态待核验/无表格/标题 v0.63.0 · PR #565 含「文档同步」与 `Closes #564` · 归档行待 PM 合前提交（预期）。
- 准备态复核：分支 `feat/564-release-v0.63.0` 基于 `origin/main`（16c738d 为祖先）；工作区干净；本地/远端无 `v0.63.0` tag；无 `v0.63.0` Release；未写「已核验」（notes 状态待核验，product.md 已发布版本仍写 0.62.0 待回填）。
- 静态核对复用首轮结果（仅多出 1 行测试断言改动，不触及 baseline/docs/版本/notes）：`product.md` 90 行 / 10 章 / 0 表格；版本三行 = 0.63.0 且依赖未动；notes 用户正文无内部痕迹。

## 缺陷（闭环）

- **T724-DEF-01**（**Closed** · 严重 · P0）：T4 用例 96 旧断言与 `workbench -h` 新 draft 用法行不匹配；`a4fdc85` 仅同步 1 行测试断言；QA 复验 `--case 96` RESULT PASS（270/0）且全量重跑 85/85 PASS（断言 5765/0，923s），缺陷闭环；详见 `defects.md`。

## ③ 逐 AC 结论

- **AC1**：PASS —— `product.md` 90 行 / 10 固定章 / 0 表格；现状能力补 T718（notes 正文核对、draft acceptance-comment）、T721（canonical 门禁结果行 + `gates_evidence`，`workbench.sh:399/745`）、T722（`templates/task/{qa-verify,fix-note,repro}.md.example` 存在 + `tasks.sh:868` 模板与门禁段）、T723（`reference/model-recommendations.md` 存在 + 文档站/INSTALL 链接）；已发布版本 `0.62.0（v0.63.0 发布核验后回填…）`；事实源指针含 T724 notes 并保留 T717/T714/T711 历史；变更记录追加 1 行且含确认人；非目标段 diff 为空。
- **AC2**：PASS —— `package.json`/`package-lock.json` 三行 = 0.63.0 且依赖未动；notes 标题 `# v0.63.0`、状态待核验、无表格；用户正文（本次更新/请留意）逐行核对无内部文件名/路径/内部任务号/实现术语，`workbench release prep T724` rc=0 且 notes 用户正文核对 ✅ 无内部痕迹、版本一致 0.63.0；PR #565 正文含「文档同步」节与 `Closes #564`。
- **AC3**：PASS —— 准备态：分支基于 `origin/main`（16c738d 为祖先）、工作区干净、`v0.63.0` tag 未创建（本地/远端 0 条）、无 GitHub Release；notes 状态待核验、product.md 仅写 0.62.0 待回填，无违规「已核验」。
- **AC4**：PASS —— 发布前全量 `test:t4:full` rc=0 · RESULT PASS · 85 例全 PASS（85/0）· SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 断言 5765 PASS / 0 FAIL · 墙钟 923s；`check`/`check:agents`/`user-view-check`/文档站 `build`·`check:links`/`release prep` 全 rc=0。首轮阻塞缺陷 T724-DEF-01 已修复并复验闭环。
- **AC5**：PASS（准备态）—— notes 待发布、与 Release 同源待 PM 发布时使用，标题裸 `v0.63.0`；归档行由 PM 合前提交（当前 task-archive 缺行属预期，release prep 已如实报缺）；tag/Release/Issue 自动关闭为发布后动作，未提前执行。
- **AC6**：PASS —— product.md 新补能力逐条与实现/文档一致（T718/T721/T722/T723 均可在代码/模板/文档站找到对应）；文档同步 2 处：`advanced/nao-fleet.md` 任务目录产物改为 workflow 产物 + `$NAO_SKILLS/.agents/templates/task/` 指针与 `tasks brief` 注释，`docs/INSTALL.md` 模型提示补 `reference/model-recommendations.md` 链接（目标文件存在且文档站 build/check:links 通过）；未发布仍写 0.62.0，无夸大。

## ④ 未覆盖项与理由

- `npm publish` / `workbench release verify 0.63.0` / product.md 回填 0.63.0 / tag / GitHub Release / 归档行 / Issue 自动关闭：非 QA 职责或发生在合并与用户发布之后（用户/PM 执行），本报告仅验收发布准备态。
- UI 视觉呈现：不适用（本单无 UI 呈现改动，仅文档/基线/版本静态改动与 1 行测试断言）。

## 结论（放行 / 不放行）

**放行**。AC1–AC6 全部核对通过；T724-DEF-01 已由 `a4fdc85` 修复并复验闭环；发布前全量 `test:t4:full` rc=0（85 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17 白名单 · 断言 5765/0 · 923s），其余门禁全 rc=0。已知残留：npm publish 后仍需由用户/PM 执行 `workbench release verify 0.63.0` 并回填 notes 状态/product.md 已发布版本/变更记录；归档行由 PM 合前提交。
