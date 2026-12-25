# T698 缺陷台账

## DEF-698-01 · 未认证 gh 下多已合并任务只标首个「未核（离线）」，其余被跳过

- **状态**：**Closed**（Fixed → Verify → Closed）
- **严重度**：一般
- **优先级**：P2（不阻塞主流程；降级态可能漏看在线复核项）
- **发现者 / 归属**：qa / rd-infra
- **环境版本**：分支 `feat/510-workbench` · 发现于 `e2b099a` · 修复于 `b7f3f9a` · GNU bash 5.3.20 · 2026-12-25
- **关联 AC**：PRD §七 AC4 · PRD §五「stale 在线面」「输出确定性」

### 复现步骤

1. 准备本地夹具仓：`task-archive.md` 含两条已合并任务 `T931`、`T932`（各带 `kickoff.md` 中 Issue 编号、任务目录与 `prd.md`/`qa-verify.md`）。
2. 放置假 `gh`（存在但所有调用 `exit 4`，模拟未认证/断网/超时），不设 `NAO_WORKBENCH_OFFLINE`。
3. 在夹具仓运行：`NAO_FLEET=<包根> PATH=<假gh目录>:$PATH bash .agents/scripts/nao-fleet.sh workbench stale`。

### 预期 vs 实际

- **预期**：`== 在线复核 ==` 对两条已合并任务逐条标注「未核（离线）」（PRD §五：gh 不可用/未认证/超时 ⇒「未核（离线）」；逐条输出、条目按任务号排序）。
- **实际**：仅输出 `- T931 · Issue #931：未核（离线）`；`T932` 整条缺失，未标未核也未提示；rc=0。
- **原因定位（修复前 `e2b099a`）**：`.agents/scripts/fleet/lib/workbench.sh:458` 在首个 gh 失败后置 `gh_broken=1` 并 `break` 退出合并任务循环（行 464/486），未给剩余合并任务补「未核（离线）」行。

### 影响范围

- 仅影响 `workbench stale` 在线复核在「`gh` 可执行但调用失败（未认证/网络不可用/超时）」且存在 ≥2 个已合并/已发布任务时的输出完整性；不会把未核写成通过，rc 仍为 0，本地巡检与正常离线开关路径不受影响。

### 修复建议（供 rd-infra 参考）

- gh 失败后不要 `break` 丢弃剩余任务：可保持 `gh_broken` 避免重复调用，但对后续每条已合并任务仍输出 `- <任务号> · 在线复核：未核（离线）`，确保逐条可追溯。
- 回归用例建议在 `tests/t4/cases/94-workbench.sh` 的 AC4 增加「假 gh 失败 + 2 条已合并任务 ⇒ 两条均标未核」断言。

### 修复（RD `b7f3f9a`）

- `workbench_stale` 在线复核移除失败后的 `break`：gh 已判定不可用后不再重复调用，但对当前及后续每个已合并任务逐条输出 Issue/PR 的「未核（离线）」行，仍 rc=0、不写成通过。
- `tests/t4/cases/94-workbench.sh` 新增假 gh 失败 + 2 个已合并任务（T940/T941）夹具与 4 条在线项未核断言。

### Verify（QA 独立复验，2026-12-25，HEAD `b7f3f9a`）

- 独立探针（假 gh `exit 4` + 2 个已合并任务 T931/T932）：rc=0，输出 `T931 · Issue #931：未核（离线）`、`T931 · PR（feat/931-x）：未核（离线）`、`T932 · Issue #932：未核（离线）`、`T932 · PR（feat/932-x）：未核（离线）` 共 4 条，无漏任务，无任何未核写成 ✅/通过。
- 回归与门禁：`--case 94` rc=0、PASS=81 / FAIL=0（较修复前 +7 断言）；`--case 06` rc=0、PASS=399 / FAIL=0 / NOTE=2；`--case 62` rc=0、PASS=196 / FAIL=0；`check` rc=0（roles=7 · files=128）；`check:agents` rc=0。
- 结论：修复有效，缺陷关闭。
