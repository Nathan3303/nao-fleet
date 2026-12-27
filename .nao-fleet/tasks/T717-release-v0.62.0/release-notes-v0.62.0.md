# v0.62.0

- 版本：v0.62.0 · 发布日：2026-12-27 · 状态：已核验
- npm：`latest=0.62.0` · `dist.integrity = sha512-0PQpgvkxTrFuJT7nmhztJb6sFnNRdkbK578Nl1Nnky+g73fIgstLok1FGTF0Q2/XcZ45Cg2RtsltGUykkNQPMA==`（与本地 tarball 逐字节一致 · 483467 字节）

## 本次更新

- **验收能看出「证据是否过期」**：`workbench acceptance` 会把 QA 报告里记录的「被测提交」与当前分支 HEAD 对比——一致标 ✅；之后只改了文档/台账标「过期（仅文档/台账变更）」；改了脚本/测试/源码等标「过期（代码等变更，需 QA 复验）」；查不到记录、无法比对或非 git 仓如实标注，不会把旧的当成通过。`acceptance --json` 同步新增证据字段（`qa_evidence`，向后兼容）。
- **发版说明有草稿了**：新增 `workbench draft release-notes <任务号> <版本号>`，从上一版本 tag 到当前 HEAD 的提交自动生成发版说明草稿骨架（只读输出，由 PM 定稿；不含「已核验」；无上一 tag / 非 git 仓时给出降级说明；参数非法退出码 2）。
- **任务队列可机读**：`tasks ready --json` / `tasks blocked --json` 输出单个合法 JSON 对象，每项含任务号、标题、状态、负责人、分支、路径、流程类型（未声明标「未声明」）与阻塞原因（任务号/状态）；默认文本看板不变；其它多余参数退出码 2。
- **巡检多查一项**：`workbench stale` 本地巡检会点名「待验收但缺 QA 报告」的任务（列入候选修补项；有报告或非待验收不报；`stale --all` 同样生效）。
- **文档**：工作台参考页（`/reference/workbench`）、任务运行层文档、README 与安装说明同步上述用法与字段。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.61.0 → 0.62.0。
- `workbench` 全部是只读命令；新增 JSON 字段向后兼容。
- `tasks ready/blocked --json` 只认子命令后的 `--json`（如 `tasks ready --json`）；其它写法按用法错误退出码 2。
- 证据对比只看提交是否一致与改动文件类别，不替代 QA 复验与 PM 判断。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.62.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T715 验收证据绑定 commit + draft release-notes · T716 tasks ready/blocked --json + stale 待验收缺 qa-verify.md · T717 产品基线事实更新 + 本发布。
- 实现要点：`workbench_qa_evidence`（解析 `qa-verify.md` 的「被测…提交 `<hex>`」/`HEAD=<hex>`；状态 ok/stale_docs/stale_code/not_comparable/unrecorded/unknown/no_record；`--json` 增 `qa_evidence`）；`workbench draft release-notes <任务号> <X.Y.Z>`（只读 stdout，排除目标版本 tag）；`tasks_deps_view` 增 `--json`（schema:1，items 含 workflow/blocking）；`workbench_stale_local_lines` 增扫 `待验收` 缺 `qa-verify.md`；未新增顶层函数，functions.txt 371。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T715–T716、已发布版本与事实源指针更新（v0.62.0 核验后回填）。
- 文档同步：README、`docs/INSTALL.md`、`apps/document/content/reference/workbench.md`、`05-task-runtime.md`、`advanced/nao-fleet.md`、task-runtime SKILL、help。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
