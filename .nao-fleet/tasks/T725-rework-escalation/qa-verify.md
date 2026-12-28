# QA 独立验收报告 · T725（返工循环、缺陷台账与阻塞升级协议）

- 状态：已定稿 · 更新：2026-12-28 · Owner：qa
- 指针：`.nao-fleet/tasks/T725-rework-escalation/kickoff.md`（docs 类型，无 prd.md）
- 被测：分支 `feat/566-t725` · 提交 `dbd84d6`（交付提交；父提交 `d7e1bc4` 为立项 kickoff）
- 派单范围：独立验收 AC1–AC4 + 门禁精确数字 + PR #567 核对；不跑全量（归发版前），不改功能代码
- 派单作用域与变异：断言作用域 = 四类模板字段 / defects 台账字段 / 指针单一出处 / 文档站说明一致 / counts golden 同步 / 门禁 rc；无代码行为改动（变异自证归 RD 门禁与 case 06/61/62 覆盖）

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=na

## 测试计划

- 测什么：AC1 四模板完整性与格式兼容；AC2 defects 模板字段/状态流转与指针单一出处、files 计数同步；AC3 文档站返工循环/阻塞升级说明与用户视角；AC4 各门禁与触达用例；AC5 PR 正文与提交范围。
- 不测什么：全量测试与发版门禁（归发版前）；无运行时功能行为改动。
- 风险评估：低。主要风险为模板与既有口径不一致/计数漂移，均以静态 diff + 门禁复核覆盖。

## 分层对齐

- 文档/模板静态核对 + 测试脚本契约守护（case 06/61/62 等）；各态断言由既有 t4 用例保持 PASS/SKIP 不中止。
- 各态断言（成功/失败有输出/失败无输出/无凭据/超时）：本轮仅静态文档与门禁，无网络/凭据态；t4 用例门禁全 PASS。

## 数据通道

- 文件静态核对 + 命令 stdout/rc + git diff/stat；无跨进程数据传递。

## ① 跑了什么命令（逐字）

```bash
git status --porcelain; git branch --show-current; git log --oneline -5
git show --stat dbd84d6
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
node apps/user-view-check/check.mjs
(cd apps/document && npm run build)
(cd apps/document && npm run check:links)
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 42
bash tests/t4/run.sh --case 67
bash tests/t4/run.sh --case 93
bash tests/t4/run.sh --case 95
bash tests/t4/run.sh --case 96
bash tests/t4/run.sh --case 81
bash tests/t4/run.sh --case 75
gh pr view 567 --json number,title,state,isDraft,body,headRefName,baseRefName,url
```

## ② 实测数字

- 工作区：`git status --porcelain` 空（静默）· 分支 `feat/566-t725` · HEAD=`dbd84d6` · `origin/feat/566-t725`=`dbd84d6`（与 PR headRefOid 一致）
- `check`：rc=0 · `check: OK · roles=7 · files=135`
- `npm run check:agents`：rc=0
- 文档站 `build`：rc=0（build complete in 6.84s）；`check:links`：rc=0 · 扫描 124 个文件（html 40）· 校验 319 个资源属性
- `user-view-check`：rc=0 · 扫描 39 个文件，未发现裸写机制路径
- `--case 06`：PASS（SKIP=0 · DEGRADE=0 · NOTE=2）
- `--case 62`：PASS（SKIP=0 · DEGRADE=0 · NOTE=0）
- `--case 61`：PASS（SKIP=0 · DEGRADE=0 · NOTE=0）
- 触达用例 42/67/93/95/96/81/75：全部 PASS（各自 SKIP=0 · DEGRADE=0 · NOTE=0，rc=0）
- `git show --stat dbd84d6`：11 文件（+106 / -8），与派单清单一致
- PR #567：OPEN/Draft，base=main，head=feat/566-t725；正文含「## 文档同步」节与 `Closes #566`

## 缺陷（闭环）

- 无。注：RD 消息所称 HEAD=`d7e1bc4` 实为父提交（立项提交），交付提交为 `dbd84d6`；QA 已在 `dbd84d6` 独立重跑全部门禁，数字成立（非阻塞，仅回执口径提示）。

## ③ 逐 AC 结论

- **AC1**：PASS —— `.agents/checklists/comm-templates.md` 追加「返工通知 / 返工回执 / 复验回执 / 阻塞升级」四节（diff +48 行），含缺陷编号（DEF-<任务号>-<n>）/严重级别 P0–P3/现象与判据/修复与复验范围/原分支同分支修复不另开/回执要求/升级触发条件与权限域（跨仓 issue、不可逆动作须用户确认；PM 不代答用户权限域）；与既有派发/回执/三身份格式无冲突。
- **AC2**：PASS —— 新增 `.agents/templates/task/defects.md.example`（34 行）含编号/严重级别/状态 Open→Fixed→Verified→Closed（及 Won't Fix）/owner/发现时点/现象与判据/期望修复/关闭条件/复验证据/状态流转表；`pm-operations.md`、`task-completion.md`、`qa.md`、`rd-infra.md`、`rd-fe.md`、`rd-be.md` 仅加指针或一句要点，无规则正文双写、无矛盾表述；`tests/t4/cases/06-contract-guards.sh` golden 134→135 且 case 06 PASS、`check` files=135。
- **AC3**：PASS —— `apps/document/content/basics/04-collab.md` 4.2/4.4 增返工循环与阻塞升级用户可见说明（触发/形态/权限域/原分支修复/台账入口），与规程一致；`advanced/05-task-runtime.md` 补 defects 模板指针；user-view-check rc=0（39 文件）。
- **AC4**：PASS —— 上述全部门禁/用例精确数字均独立实测通过。
- **AC5/PR**：PASS —— PR #567 正文有「## 文档同步」节与 `Closes #566`；`dbd84d6` 为交付提交、工作区静默且已 push；归档行尚未提交（按约定待 PM 合并前提交，符合预期）。

## ④ 未覆盖项与理由

- 全量测试（`npm test` / `test:t4:full`）：归发版前跑，本轮按派单未跑。
- 无视觉/UI 呈现项，不适用用户验收清单。

## 结论（放行 / 不放行）

放行。AC1–AC5 全部 PASS，门禁数字全绿且独立复现；无已知残留（全量测试按约定归发版前；归档行由 PM 合并前提交）。
