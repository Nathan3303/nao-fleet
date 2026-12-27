# T724 缺陷记录

## T724-DEF-01 · 发布前全量 T4 用例 96 断言失败（`workbench -h` draft 用法行）

- 状态：Open
- 严重度：严重
- 优先级：P0（阻塞发布）
- 关联：AC4 / T4 用例 96（T703 帮助与文档同步断言）
- 环境：分支 `feat/564-release-v0.63.0` · 提交 `805de91374e8039a0b7fb33e7a39cc11eb24602a`（基线 `origin/main` = `16c738d`，同一失败在基线已存在）
- 标题：`workbench -h` 用法行补入 `acceptance-comment` 后，T4 用例 96 仍断言旧子串，发布前全量 rc=1

### 复现步骤

```bash
cd <仓库根>
bash .agents/scripts/nao-fleet.sh workbench -h | grep 'workbench draft'
T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh
```

### 预期 vs 实际

- 预期：`npm run test:t4:full` rc=0，85 例全 PASS、FAIL=0、SKIP=0、DEGRADE=0。
- 实际：rc=1，84 PASS / 1 FAIL / 85 例；失败断言为用例 96 的
  `AC5 workbench -h 可见 draft 用法（未包含: workbench draft issue|kickoff|dispatch <任务号> [角色]）`。
- 实际输出（`workbench -h`，`.agents/scripts/fleet/lib/help.sh:267`）：
  `nao-fleet.sh workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色]`
  因中间插入 `|acceptance-comment`，不再包含用例 96 在 `tests/t4/cases/96-workbench-draft.sh:601` 里断言的旧子串。
- 用例内断言结果：FAIL=1（其余用例 84 个 PASS；SKIP=0 · DEGRADE=0 · NOTE=17 白名单命中）。

### 根因

- `f134ad9`（T718「发布说明正文体检与验收评论草稿」）在 `help.sh:267` 的 `draft` 用法行加入 `acceptance-comment`，但未同步更新 `tests/t4/cases/96-workbench-draft.sh:601` 的精确子串断言。
- 该提交已是 `origin/main` 基线（`git merge-base --is-ancestor f134ad9 origin/main` rc=0）；T724 的 RD 提交 `805de91` 未触及 `help.sh` 或 `tests/t4/`，因此不是本单代码改动引入，但本单 AC4 要求发布前全量 rc=0，故阻塞本单发布。

### 证据

- 全量日志：`/tmp/t724-t4-full.log`（`RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）`，墙钟 925s）
- 用例 96 保留日志：`/tmp/nao-t4.4pmHRD/case-96.log`
- 失败断言行：`tests/t4/cases/96-workbench-draft.sh:601`
- 帮助行：`.agents/scripts/fleet/lib/help.sh:267`

### 修复建议（由 RD/PM 决定，QA 不改代码）

二选一后由 QA 复验并重跑全量：

1. 更新 `tests/t4/cases/96-workbench-draft.sh:601` 的断言，纳入 `acceptance-comment`（使测试与 T718 已发布帮助一致）；
2. 或调整 `help.sh:267` 用法行，保留旧子串同时记录 `acceptance-comment`。

### 生命周期

- 2026-12-27 New → Open（QA 验收发现；待 RD 修复，未 Verify 不关闭）
