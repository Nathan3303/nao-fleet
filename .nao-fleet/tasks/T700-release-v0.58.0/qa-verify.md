# QA 独立验收报告 · T700 准备 v0.58.0 发布

- 任务：T700（Issue #514）· 验证 HEAD `fc7cd949b09136f983ddb87f09732722bd61921a`（分支 `feat/514-release-v0.58.0`，PR [#515](https://github.com/Nathan3303/nao-fleet/pull/515) Draft）· 验收人：qa · 日期：2026-12-25
- 环境：GNU bash / Node（随仓工具链）· 工作区静默（跑前/跑后 `git status --porcelain` 均为空）· 无并行门禁进程 · 全量只跑 1 次
- **结论：不放行（AC3 / AC4 失败）**——发布前全量门禁 `npm run test:t4:full` rc=1：84 例中 **83 PASS / 1 FAIL**（用例 23），SKIP=0 / DEGRADE=0 / NOTE=17。按 AC4 发布中止、修复后重跑。

## ① 跑了什么命令（逐字）

1. `git status --porcelain` → 空；`git rev-parse HEAD` → `fc7cd949b09136f983ddb87f09732722bd61921a`；`git rev-parse origin/main` → `23357536b268df3af21f28186c741c96aabdfdeb`；`git merge-base HEAD origin/main` → `23357536b268df3af21f28186c741c96aabdfdeb`
2. `bash .agents/scripts/nao-fleet.sh check` → rc=0
3. `npm run check:agents` → rc=0
4. `node apps/user-view-check/check.mjs` → rc=0
5. `npm run build --prefix apps/document` → rc=0
6. `npm run check:links --prefix apps/document` → rc=0
7. `bash .agents/scripts/nao-fleet.sh workbench release prep T700` → rc=0
8. `npm run test:t4:full`（即 `T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh`；全量只跑 1 次，墙钟 `date +%s` 前后实测）→ **rc=1**
9. 静态核对：`git diff origin/main..HEAD -- package.json package-lock.json`；`grep -n '"version"' package.json package-lock.json`；`grep -n '|' .nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md`；awk 截取 notes「技术细节」之前正文 grep 编号；`gh pr view 515 --json title,body,headRefName,baseRefName,state,isDraft`；`git diff origin/main..HEAD -- .nao-fleet/task-idx.md`；`git tag --list 'v0.58.0'`；`grep -nE 'npm[[:space:]]+view|gh[[:space:]]+release|curl|wget' .agents/scripts/fleet/lib/workbench.sh`

## ② 实测数字（HEAD `fc7cd94`，静默工作区）

### 发布前全量门禁

- `npm run test:t4:full`：**rc=1** · 墙钟 **884s**（14m44s）· 用例 **84 例：83 PASS / 1 FAIL**（`^===== 用例 ` = 84；`^RESULT: PASS` = 83；用例 23 `RESULT: FAIL (1 项断言未过)` = 1）· 断言 `^  \[PASS\]` = **4620**、`^  \[FAIL\]` = **1** · **SKIP=0 · DEGRADE=0 · NOTE=17**（白名单 17 条命中）· 汇总行 `RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）` · 缓存目录 `/tmp/nao-t4.3lPlgz`（失败证据已保留）· 跑后工作区仍干净
  - **唯一失败断言**（`tests/t4/cases/23-ensure-pm-update-check.sh:236`）：
    `[FAIL] AC7 fleet 内除常量块外无网络/外部命令（npm view / gh release / curl / wget）（期望= 实际=11679:    latest="$(npm view "$pkg" dist-tags.latest 2>/dev/null | tr -d '\r\n' || true)"`
  - 命中来源：`.agents/scripts/fleet/lib/workbench.sh`（T699 新增）5 处命中——L822 / L823 `npm view`、L825 错误文案「npm view」、L899 `workbench_gh release view`、L909 错误文案「gh release」；常量块（`NAO_UPDATE_MSG`）之外的全 fleet 静态扫描未豁免用户主动调用的 `workbench release verify`
  - 其余 83 例含目标用例 94（T698 workbench）与 95（T699 release assistant）均 PASS
- `bash .agents/scripts/nao-fleet.sh check`：**rc=0** · `check: OK · roles=7 · files=128`（生效后端 `NAO_TERMINAL=app`）
- `npm run check:agents`：**rc=0**（`tsc -p tsconfig.agents.json` 无输出）
- `node apps/user-view-check/check.mjs`：**rc=0** · 扫描 37 个文件，未发现裸写机制路径
- `npm run build --prefix apps/document`：**rc=0** · `build complete in 3.88s`（旧产物已清理）
- `npm run check:links --prefix apps/document`：**rc=0** · 扫描 118 个文件（html 38）· 校验 303 个资源属性 · 外链 0 处 · 图标 76 条 / 2 个唯一文件
- `bash .agents/scripts/nao-fleet.sh workbench release prep T700`：**rc=0** · 发版说明「存在：是 / 状态：待核验 / 表格：无表格 / 标题版本：v0.58.0」；版本一致 `package.json=0.58.0 · package-lock.json=0.58.0`；PR `#515 OPEN`、正文含「文档同步」=是、含 `Closes #n`=是；门禁数字「未核（缺 qa-verify.md）」；台账仍有 T700 行（未删除）、task-archive 缺归档行（按流程待 PM 合并前补）、工作区干净

### 版本号与变更面

- `package.json` version = **0.58.0**；`package-lock.json` 顶层 version = **0.58.0**，`packages[""].version` = **0.58.0**
- `git diff origin/main..HEAD --stat`：共 6 文件（`package.json` 1+/1−、`package-lock.json` 2+/2−、PRD / kickoff / notes / task-idx），仅版本字符串变化，依赖段未改动；无功能代码改动
- 分支基于 main（merge-base = origin/main = `2335753`）；`git status --porcelain` 空；tag `v0.58.0` 尚未创建（合并前预期）

### 发版说明、PR 与文档同步

- `.nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md`：标题 `# v0.58.0`；状态行「待核验」；无 `|`（无表格）；「技术细节（可略过）」之前用户正文无 `Txxx` / `DEF-xx` / `#编号` / 提交哈希；覆盖 v0.57.0 之后用户可见变化（T698 `workbench` acceptance/stale、T699 `workbench release` prep/verify、`release:` 配置、文档/手册更新）；内部编号仅出现在末尾「技术细节」段
- PR #515（OPEN · Draft · base `main` · head `feat/514-release-v0.58.0`）：正文含 `## 文档同步` 一节（列 README / docs/INSTALL / 文档站 05-task-runtime / fleet-config / skills / glossary / overlay / 模板手册）与 `Closes #514`
- 文档同步抽核：`README.md`、`apps/document/content/advanced/05-task-runtime.md`、`apps/document/content/advanced/fleet-config.md` 均含 `workbench` / `release` 说明，与 PR 正文一致

## 逐 AC 结论

- **AC1：PASS**（含 1 条注记）——`package.json` / `package-lock.json`（顶层 + `packages[""]`）= 0.58.0 且依赖未动；notes 状态「待核验」、无表格、用户正文无内部编号、覆盖 v0.57.0 之后用户可见变化；PR 正文含「文档同步」一节与 `Closes #514`。
  - 注记：notes 用户正文出现 `.nao-fleet/config.yaml`、`release.kind`、`workbench` 等面向用户的命令 / 配置键名（非内部编号），符合 AC1「无内部编号」判据；如需更严格下沉「技术细节」由 PM 决定（非阻塞）。
- **AC2：待发布后验证（当前不触发，前提合规）**——notes 状态保持「待核验」，未出现「已核验」；npm `latest` / integrity 核验待用户 `npm publish` 后由 PM 按唯一判据执行。
- **AC3：FAIL**——分支基于 main、工作区干净成立；但**门禁全绿不成立**（全量门禁 rc=1，用例 23 FAIL）。tag `v0.58.0` 未创建（合并前预期，合并后由 PM 指向 main 合并提交创建）。
- **AC4：FAIL**——全量门禁结果 FAIL（83/84 PASS，FAIL=1；SKIP=0 / DEGRADE=0 / NOTE=17），按 AC4 触发「发布中止、修复重跑」。
- **AC5：部分待 PM/发布后（当前无违背）**——notes 为唯一权威落盘、标题裸 `v0.58.0`；Release 未建（建时须 `--notes-file` 同源）；`task-idx` 仅 T700 进行中行，归档行按 T692 新规待 PM 验收通过后、合并前随本分支提交；PR 正文含 `Closes #514`，Issue 自动关闭待合并。

## ③ 未覆盖项与理由

- 未执行 `npm publish`、`git tag`、`gh release create`（红线：由用户 / PM 执行）；故 npm latest / integrity 核验、tag 指向 main 合并提交、Release 正文同源一致性均待发布阶段验证。
- 未修复失败用例或改功能代码：失败点是 T548 旧静态守卫（fleet 除常量块外禁网络命令）与 T699 新增 `workbench release verify` 合法网络调用（`npm view` / `gh release`，用户主动调用，非 ensure 路径）的契约冲突；需 PM/RD 裁定守卫作用域（例如排除 `workbench.sh` 或限 ensure/spawn 路径并补正控/负控）后重跑全量，不属 QA 在发布分支擅改范围。
- 无 UI 呈现变更，不涉及用户验收清单；造数 / 探针类不适用（无数据库 / 业务表）。

## ④ 放行结论与发布建议

- **不放行。** 发布中止，待修复后重跑全量门禁。
- **阻塞项（1）**：`npm run test:t4:full` 用例 23 断言 `AC7 fleet 内除常量块外无网络/外部命令` 被 `workbench.sh` 的 5 处 `npm view` / `gh release` 命中（T699 增量）。建议由 RD 裁定并落修复（最小面：将 T548 守卫扫描范围收窄到 ensure/spawn 相关模块或显式豁免 `workbench_release_verify` 的用户主动调用路径，同时保留对 ensure 路径零网络的正控；若坚持全 fleet 零网络则需 T699 方案变更），QA 复核修复后**全量重跑一次**（约 14 分钟）并要求 rc=0、FAIL=0、SKIP=0、DEGRADE=0。
- **修复后待办**：PM 验收通过 → 补 `task-archive` 归档行随本分支提交 → 授权 RD squash 合并 → 打 tag `v0.58.0` 指向 main 合并提交 → 建 Release（标题裸 `v0.58.0`，`--notes-file .nao-fleet/tasks/T700-release-v0.58.0/release-notes-v0.58.0.md`）→ 用户执行 `npm publish` → PM 用 `workbench release verify 0.58.0` 核验并回填 notes 状态与实测值。
- 已知残留：全量失败证据目录 `/tmp/nao-t4.3lPlgz`（已保留）；本次未修改任何代码 / 文档（仅新增本报告）。
