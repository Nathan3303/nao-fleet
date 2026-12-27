# QA 独立验收 · T715 验收证据绑定 commit + workbench draft release-notes 草稿

- 状态：已定稿 · 更新：2026-12-27 · Owner：qa
- 被测：分支 `feat/546-t715` · 提交 `c9100d2` · PR #547（Draft，OPEN）· 验收前工作区干净（`git status --porcelain` 空）
- 指针：`.nao-fleet/tasks/T715-evidence-commit-notes-draft/prd.md` §五/§七（AC1–AC5）· `kickoff.md`
- 派单范围：独立验收 AC1–AC5（A 证据绑定 commit 六态 + 变异；B draft release-notes 各态 + 只读 + 变异；文档同步；门禁；既有口径不回归）；全量 `npm test` / `test:t4:full` 归发版前，本轮不跑
- 测试计划（范围 / 风险 / 不测）：测 A 六态+不可比/非 git 的文本与 `--json` 一致与只读、B 有 tag/无 tag/非 git/用法错/只读/确定性、参考页/-h/README 同步、门禁精确数字与既有 acceptance/draft/stale 回归；风险点：过期分类误判（代码归文档）、JSON 破坏 schema:1、draft 写文件、既有 rc 回归、夹具污染真仓。不测：全量 `npm test`/`test:t4:full`（发版前）、视觉/UI 呈现（纯 CLI 与 Markdown 参考页）、业务表造数回滚（仅 `/tmp` 临时 git 夹具，无业务表写入）
- 分层对齐：shell/CLI 回归（cases 94 · 95 · 62 · 06）+ 文档站 build/check:links + user-view-check；无 DB/网络层
- 数据通道：文件静态核对 + 夹具/命令 stdout + rc + JSON 字段 + `git status` 只读自证；无跨进程数据传递

## 结论

**放行**：AC1–AC5 全部 PASS；缺陷 0 条，无阻塞与已知残留。检查清单：未过：无；其余 pass。

## ① 跑了什么命令（逐字）

- `git status --porcelain`；`git log --oneline -5`；`git show --stat c9100d2`；`gh pr view 547 --json title,state,isDraft,headRefName,body,url,files`
- `bash .agents/scripts/nao-fleet.sh check`；`npm run check:agents`
- `bash tests/t4/run.sh --case 94` / `--case 95` / `--case 62` / `--case 06`
- `npm run build --prefix apps/document`；`npm run check:links --prefix apps/document`；`NAO_SKILLS=/home/nathan/Projects/nao-fleet node apps/user-view-check/check.mjs`
- QA 独立 `/tmp` 临时 git 夹具（已清理）：`env -u NAO_SKILLS -u NAO_FLEET NAO_FLEET=<仓> NAO_WORKBENCH_OFFLINE=1 bash .agents/scripts/nao-fleet.sh workbench acceptance T930|T931|T932|T934|T935|T936|T938 [--json]`（六态）；`... draft release-notes T940 9.1.0` / `T950 0.1.0`（无 tag）/ `T951 0.2.0`（非 git）及用法错探针；本仓 `... draft release-notes T715 0.62.0`
- 变异副本（`/tmp` 克隆 scripts）：A 去过期判定（`elif [[ "$sha" == "$head" ]]` → `elif [[ -n "$sha" ]]`）；B release-notes 入口追加写文件
- 回归抽查：本仓 `... workbench acceptance T715` / `T715 --json`；`... workbench stale`；`... draft issue|kickoff|dispatch T715`

## ② 实测数字（PASS/FAIL/SKIP/NOTE/DEGRADE + 例数/断言数）

- 实测时点：HEAD `c9100d2` · `git status --porcelain` 空 · 本轮门禁串行执行
- `check`：`exit=0` · `check: OK · roles=7 · files=130`
- `check:agents`：`exit=0`（tsc 零报错）
- `--case 94`：`exit=0 · PASS=490 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 95`：`exit=0 · PASS=126 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 62`：`exit=0 · PASS=196 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0`
- `--case 06`：`exit=0 · PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2`（白名单 `06:static-contract`×2）
- 目标用例合计 4 例：PASS=1211 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2）
- 文档站 `build`：`exit=0`（`build complete in 4.45s`）；`check:links`：`exit=0`（扫描 121 文件 / html 39 / 校验 311 个资源属性 / 外链 0）
- `user-view-check`（`$NAO_SKILLS` 视角）：`exit=0`（扫描 38 文件，未发现裸写机制路径）
- A 六态独立夹具均 `rc=0` 且文本/JSON 一致：`ok`（HEAD= 兼容，`证据提交：✅ 一致`，sha=head，changed_files_total=0）· `stale_docs`（×3 文件，含 `.nao-fleet/...` 与 `*.md`）· `stale_code`（×4 文件，含 `scripts/demo.sh`，`需 QA 复验`）· `unrecorded`（`未记录（人工核）`，sha=null）· `no_record`（`无记录（缺 qa-verify.md）`，既有 QA 门禁仍 `未核（缺 qa-verify.md）`）· `unknown`（坏 sha/非 git，`未核（非 git/无法解析）`，非 git head=null）· `not_comparable`（兄弟提交，`⚠️ 证据不可比（需人工）`）；各态前后 `git status` 不变；`--json` `schema=1` 且既有键不变、新增 `qa_evidence{status,sha,head,changed_files,changed_files_total,note,line}`
- A 变异 1 组：去过期判定 ⇒ `T930` 旧提交输出 `证据提交：✅ 一致`（误标，原过期断言必红）
- B 独立夹具：有上一 tag `v9.0.0` → `T940 9.1.0` `rc=0`、stderr 空，输出 `# v9.1.0` / `状态：待核验` / 范围 `v9.0.0..HEAD` / 本次更新去重（主题重复 2 次计 1 条）/ 升级说明代码块 / 技术细节含 T720、T721；排除 `v9.0.0` 前旧提交；无「已核验」；连跑两次逐字节一致；前后 `git status` 不变。无上一 tag → `rc=0` 输出降级说明；非 git → `rc=0` 输出「未找到 git 仓」；用法错 7 探针（缺任务号/缺版本/9.1/v9.1.0/abc/坏任务号/多余参数）均 `rc=2`、stdout 空、stderr 点名
- 本仓 `draft release-notes T715 0.62.0`：`rc=0`，输出 `# v0.62.0`（范围 `v0.61.0..HEAD`）、无「已核验」、前后 `git status` 不变
- B 变异 1 组：release-notes 写文件 ⇒ 产生 `.nao-fleet-draft-leak`，`git status --porcelain` 由空变 `?? .nao-fleet-draft-leak`（只读断言必红；已清理）
- 回归抽查：本仓 `acceptance T715` / `--json` `rc=0` 且 `schema=1`（key 集含 `qa_evidence`）；`draft issue|kickoff|dispatch` 各 `rc=0`；`stale` `rc=0`

## ③ 逐 AC 结论

- **AC1 PASS**：六态文本与 `--json` `qa_evidence` 字段逐项核对一致（见上）；只读、rc 不回归（均 `rc=0`）；`--case 94` PASS（490/0）；独立复跑 A 变异（去过期判定）必红并点名。
- **AC2 PASS**：`draft release-notes <任务号> <X.Y.Z>` 有 tag/无 tag/非 git/用法错/只读/确定性均符合；输出含标题/待核验/提交主题与任务号/升级说明/技术细节，无「已核验」；`--case 94` PASS；独立复跑 B 变异（写文件）必红。
- **AC3 PASS**：参考页 `apps/document/content/reference/workbench.md` 含 A 状态标记说明、`qa_evidence` 字段表与 B 用法/示例/降级/退出码；`workbench -h` 含 A/B 说明与示例；`README.md` 含 `draft release-notes` 与 `qa_evidence`；`$NAO_SKILLS` 视角 `user-view-check` `rc=0`；文档站 build/check:links `rc=0`。
- **AC4 PASS**：`check` / `check:agents` / `--case 94`·`95`·`62`·`06` / 文档站 build·check:links / user-view-check 全 `rc=0`；`--case 06` NOTE=2 属白名单 `static-contract`；含 A/B 变异自证；未触发中止/降级。
- **AC5 PASS**：既有 acceptance/draft/stale 输出与 rc 抽查不回归；`functions.txt` 371 守恒（`--case 06` 三向守恒 PASS）；PR #547 正文含 `## 文档同步` 节与 `Closes #546`（`gh pr view` 核对）；归档行待 PM 合并前提交（本分支 `task-idx.md` 含 T715 进行中行，`task-archive.md` 无归档行）。

## ④ 未覆盖项与理由 · 放行 / 不放行

- 未覆盖：全量 `npm test` 与 `test:t4:full` —— 按 PM 派单归发版前，本轮不跑；已跑目标 4 例与全部门禁。
- 未覆盖：视觉/UI 呈现验收 —— 不适用（仅 CLI 只读输出增强与文档站 Markdown 参考页/README，无独立视觉或交互呈现改造）。
- 未覆盖：造数/探针类业务表回滚与孤儿扫描 —— 不适用（仅 `/tmp` 临时 git 夹具与临时目录，无业务表写入；临时夹具已清理）。
- 残留风险：无阻塞残留；PR #547 待 PM 验收；归档行与空闲快照待 PM 合并前提交。
- **放行 / 不放行**：**放行**（交 PM 验收；缺陷 0 条）。
