# T724 缺陷记录

## T724-DEF-01 · 发布前全量 T4 用例 96 断言失败（`workbench -h` draft 用法行）

- 状态：Closed（Fixed → 复验通过）
- 严重度：严重
- 优先级：P0（曾阻塞发布；已闭环）
- 关联：AC4 / T4 用例 96（T703 帮助与文档同步断言）
- 环境：分支 `feat/564-release-v0.63.0` · 原被测提交 `805de91` · 修复提交 `a4fdc852d08aea4c3ede11eca2af8eaa26cb8258`
- 标题：`workbench -h` 用法行补入 `acceptance-comment` 后，T4 用例 96 仍断言旧子串，发布前全量失败

### 复现步骤（修复前）

```bash
cd <仓库根>
bash .agents/scripts/nao-fleet.sh workbench -h | grep 'workbench draft'
T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh
```

### 预期 vs 实际（修复前）

- 预期：`npm run test:t4:full` 通过，85 例全 PASS、FAIL=0、SKIP=0、DEGRADE=0。
- 实际：首轮全量 84 通过 / 1 失败；失败断言为用例 96 的
  `AC5 workbench -h 可见 draft 用法（未包含: workbench draft issue|kickoff|dispatch <任务号> [角色]）`。
- 实际输出（`workbench -h`，`.agents/scripts/fleet/lib/help.sh:267`）：
  `nao-fleet.sh workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色]`
  因中间插入 `|acceptance-comment`，不再包含用例 96 在 `tests/t4/cases/96-workbench-draft.sh:601` 里断言的旧子串。

### 根因

- `f134ad9`（T718「发布说明正文体检与验收评论草稿」）在 `help.sh:267` 的 `draft` 用法行加入 `acceptance-comment`，但未同步更新 `tests/t4/cases/96-workbench-draft.sh:601` 的精确子串断言。
- 该提交已在 `origin/main` 基线；T724 的 `805de91` 未触及 `help.sh` 或 `tests/t4/`，但 AC4 要求发布前全量通过，故当时阻塞发布。

### 修复（rd-infra · `a4fdc85`）

- `git show --stat --oneline a4fdc85`：`tests/t4/cases/96-workbench-draft.sh | 2 +-`（仅 1 行改动，1 insertion / 1 deletion）。
- 该行旧子串改为 `workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色]`，断言标签同步为「（含 acceptance-comment）」；未改 `help.sh`、功能代码、notes、product.md、QA 报告。
- 核对 `help.sh:267` 实际输出与断言一致；用例 96 内其余 `-h` 断言（rc=0、示例 `workbench draft dispatch T703 rd-infra`）无需改动，不存在其它同类旧断言。

### 复验证据（QA）

- 目标用例：`bash tests/t4/run.sh --case 96` → RESULT: PASS · 断言 270 PASS / 0 FAIL · SKIP=0 · DEGRADE=0 · NOTE=0 · 墙钟 7s（缓存已清理）。
- 发布前全量重跑（本轮只跑一次）：`T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1 bash tests/t4/run.sh` → **RESULT: PASS · 用例数=85 · PASS=85 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单命中 17 条）· 断言 5765 PASS / 0 FAIL · 墙钟 923s**。
- `check` rc=0 · `check: OK · roles=7 · files=134`。
- 全量日志：`/tmp/t724-t4-full-rerun.log`；首轮失败日志保留 `/tmp/t724-t4-full.log`、`/tmp/nao-t4.4pmHRD/case-96.log`。

### 生命周期

- 2026-12-27 New → Open（QA 验收发现）→ Fixed（`a4fdc85`）→ Verify（QA 目标用例 + 全量重跑通过）→ Closed（qa，2026-12-27）
