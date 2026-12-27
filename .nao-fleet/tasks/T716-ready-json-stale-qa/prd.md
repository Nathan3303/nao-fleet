# PRD · tasks ready/blocked --json 与 stale 待验收缺 QA 报告提醒

- 任务：**T716**（Issue [#548](https://github.com/Nathan3303/nao-fleet/issues/548)）· 分支 `feat/548-t716` · 类型：feat
- 状态：已定稿 · 更新：2026-12-27 · Owner：PM
- 来源：对话结论（2026-12-27 用户「继续」→ 方向 C（ready/blocked 队列增强）+ F（stale 补盲区））

## TL;DR

- **做什么**：
  - **C**：`nao-fleet.sh tasks ready --json` / `tasks blocked --json` 机读输出（schema:1 单个合法 JSON 对象，字段：`schema` / `mode`（ready|blocked）/ `items`（数组，逐项 `id` / `title` / `status` / `owner` / `branch` / `path` / `workflow`（读任务目录 `workflow.txt`，未声明标「未声明」）/ `blocking`（阻塞原因数组，元素含 `id` / `status`；ready 恒为空数组））；默认无 `--json` 文本输出保持逐字不变；`--json` 与其它参数组合非法给用法错 rc=2（`tasks ready/blocked` 目前不接受参数，需调整守卫允许 `--json`，其它仍拒）。
  - **F**：`workbench stale` 本地巡检增扫：台账中状态为「待验收」的任务，若任务目录缺 `qa-verify.md` → `findings` 追加 `<任务号>\t待验收缺 qa-verify.md（<相对路径>）` 候选修补项（输出到既有「候选修补项」节，不新增输出节、不改变 rc）；状态非待验收/有 qa-verify/目录缺失不报（目录缺失由既有规则报）；`--all` 复用同一本地函数生效。
  - **文档**：参考页 `/reference/workbench` 的 stale 说明补该规则；`-h` 与 README/docs 任务运行层相关处（若提到 ready/blocked）补 `--json` 一句；用例：`tests/t4/cases/82-task-deps.sh`（ready/blocked --json 各态 + 文本不回归 + 变异）+ `tests/t4/cases/94-workbench.sh`（stale 待验收缺 qa-verify 夹具 + 变异）。
- **给谁**：想脚本化消费 ready/blocked 的 PM/工具；跨任务巡检的 PM。
- **成功标准**：`tasks ready --json | python3 -m json.tool` 合法、有 workflow/blocking 字段；文本输出零变化；stale 待验收缺 qa-verify 点名、有报告/非待验收不报、本仓零新噪音；既有用例（82/94/95/62/06 等）全绿。
- **不做什么**：不改依赖解析/ready/blocked 语义；不改 `tasks status`；不改 acceptance/draft/release；不改 workflow 定义/角色卡；不改历史任务/讨论/发布说明；不写文件。

## 五、业务规则

- `--json` 输出：stdout 仅 1 个 JSON 对象（单行或多行合法 JSON 均可，末尾换行），schema=1；键稳定顺序建议与文档一致；未知额外参数/`--json` 放错位置（如 `tasks --json ready` 不支持）给用法错 rc=2。
- workflow 值：读 `.nao-fleet/tasks/<任务目录>/workflow.txt` 首行去空白；缺失/空/读不到 ⇒ `未声明`；不校验类型是否合法（只报声明值）。
- blocking 元素：与文本既有 reason（`<id>(<status>)`）同源数据；决定 JSON 用 `{"id":"...","status":"..."}`（reference 页逐字对齐）。
- F 规则：只针对 `task-idx.md` Tasks 段 `状态 == 待验收`；任务目录查找沿用既有任务目录解析（index path）；`qa-verify.md` 存在即不报；相对路径写 `.nao-fleet/tasks/<dir>/qa-verify.md` 或 `<path>/qa-verify.md`（与 stale 既有措辞一致）。
- 新增函数同步 `.agents/scripts/fleet/functions.txt`；失败演练/变异至少 2 组（C：去 JSON 字段或文本回归；F：去掉待验收过滤/存在判断）。

## 七、AC

验证接缝候选：`--case 82` + `--case 94` + `--case 95` + `--case 62` + `--case 06` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 有 deps 夹具，When `tasks ready --json`，Then stdout 为合法 JSON 单对象（schema:1、mode=ready、items 含 id/title/status/owner/branch/path/workflow/blocking=[]）；`tasks blocked --json` items 的 blocking 含阻塞 id/status；带 `workflow.txt` 的任务 workflow 为声明值、未声明为「未声明」；无 `--json` 文本输出与既有逐字一致；非法参数 rc=2；`--case 82` PASS（精确数字）。

### 异常

- **AC2**：Given 夹具任务状态「待验收」且目录缺 `qa-verify.md`，When `workbench stale`，Then 候选修补项点名 `<任务号> · 待验收缺 qa-verify.md（…）`；Given 有 `qa-verify.md`/状态非「待验收」/目录缺失，Then 不报本条；本仓（当前无待验收任务）零新噪音；`--all` 生效；既有 stale 输出节/rc 不回归；`--case 94` PASS。

### 边界

- **AC3**：Given 文档，When 查看参考页 `/reference/workbench`、`-h`、README/文档站任务运行层页面，Then 有 stale 新规则说明与 `tasks ready/blocked --json` 用法/字段；用户视角 `$NAO_SKILLS`；user-view-check rc=0；文档站 build/check:links rc=0。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 82` / `--case 94` / `--case 95` / `--case 62` / `--case 06` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0；变异/失败演练至少 2 组通过；functions.txt 守恒；全量归发版前。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then 既有文本/输出节/rc 口径不回归；PR 正文含「文档同步」节与 `Closes #548`；归档行随本 PR。

## 八、上线闭环

- **发布节奏**：PATCH → 攒批后再发版。
- **回滚**：revert 本 PR（无数据迁移；只读输出增强）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；JSON 字段名/文案由 RD 按实现对齐后写入参考页。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 tasks/workbench 只读约定。
