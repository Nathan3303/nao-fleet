# PRD · 任务用量记录命令与 user-view-check 接入 CI

- 任务：**T687**（Issue [#484](https://github.com/Nathan3303/nao-fleet/issues/484)）· 分支 `feat/484-usage-command-and-ci` · 类型：feat
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」）

## TL;DR

- **做什么**：新增按任务统计 token 用量的命令（`nao-fleet.sh usage <任务号>`），并把 `apps/user-view-check` 接进文档站 CI（`pages.yml`）。
- **给谁**：PM（每任务记账 / 复测省 token 纪律）；文档维护者（防用户视角回归）。
- **成功标准**：一条命令输出该任务分角色与合计 token/成本；CI 在 PR/push 跑 user-view-check，违规即红。
- **不做什么**：不改会话记录格式、不改 Pi/供应商侧、不做跨机器汇总。

## 一、问题证据

- T685 用量分析是手工脚本读取会话 JSONL 算出来的（pm 窗口切分 + rd-infra/qa 整份会话），每次都手写容易出错（初版还重复计了 `cost.total`，造成 cost 虚高一倍）。
- `apps/user-view-check` 已建好但 `.github/workflows/pages.yml` 没有调用它，写回源仓视角的文档只靠人工发现，不会拦。
- 反证（不是问题）：会话 JSONL 本身已含 `usage` 全字段（input/output/cacheRead/cacheWrite/reasoning/cost.total），数据源够用，不需要新埋点。

## 二、目标指标

- 任务用量统计：手工脚本 → 1 条命令（同一任务输出与手工口径一致）。
- CI 覆盖 user-view-check：0 → 1（PR/push 的 docs 相关变更必跑，失败阻断部署）。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 3 × Confidence 100%) / 1 人天 = 3。

## 三、范围 / 非范围

- **范围内**：`nao-fleet.sh` 新增 `usage` 子命令（读会话记录、按任务归属汇总、支持 `--json` / `--write`、help 有自篇）；`.github/workflows/pages.yml` 增加 user-view-check step 与触发路径；回归用例（夹具 JSONL）。
- **非范围**：不读取/不修改 provider 账单 —— 理由：cost 取会话记录里的估算即可。
- **非范围**：不改 Pi 会话文件结构或 intercom —— 理由：只在读侧聚合。
- **非范围**：不做跨仓/跨机聚合 —— 理由：会话记录按仓分目录存储，先做单仓单任务。

## 四、用户场景

- **PM 收尾**：`nao-fleet.sh usage T685 --write` → 任务目录生成/更新 `token-usage.md`；`--json` 给脚本消费。
- **关键路径**：命令读取 `${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/sessions/<仓编码>/` 下 JSONL → 按会话归属过滤 → 汇总 usage → stdout（或写文件）。
- **异常态**：任务无记录 / 会话目录不存在 / JSONL 行不可解析 ⇒ 明确报错与退出码，不静默当 0。

## 五、业务规则

- **归属**：`ensure --task <编号>` 拉起的派生会话（整份会话文件）归该任务；常驻角色会话（如 pm）按时间窗切分（可用 `--since`/`--until` 显式指定 ISO 时间；未给时按任务可用时间事实并在输出注明口径）。
- **口径**：cost 取 `usage.cost.total`（不得与明细字段重复相加）；`token` 字段分别累计（input/output/cacheRead/cacheWrite/reasoning）。
- **不静默**：找不到对应会话/记录时给「不可判定」说明，不输出 0 冒充结果。
- **CI**：user-view-check 作为 pages.yml build job 的 step，PR 与 main push 都跑；改它要同步 `push.paths` 与 `pull_request.paths`（两列表一致）。

## 六、NFRs

- **离线**：不联网、不调用 pi / herdr。
- **可回滚**：脚本与 workflow 改动，单条 revert 可退。
- **可测**：夹具 JSONL 驱动，断言精确数字；命令输出对同一输入确定性一致。
- **兼容**：现有 `logs` / `tasks` 等子命令与 help 结构（`FLEET_COMMANDS` 单一事实）不被破坏。

## 七、AC

验证接缝候选：新增 `tests/t4/cases/<nn>`（夹具 JSONL + 断言输出数字）+ `pages.yml` 文本断言 + `bash .agents/scripts/nao-fleet.sh check`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具会话 JSONL（1 个派生会话 + 1 个常驻会话，含已知 input/output/cacheRead/reasoning/cost），When 运行 `nao-fleet.sh usage <任务号>`（带显式 `--since`/`--until` 时），Then stdout 含分角色行与合计行，字段数字与夹具精确一致，cost 不重复计。

### 异常

- **AC2**：Given 会话目录不存在或 JSONL 含坏行，When 运行 usage，Then 清楚报错（点名路径/行或「不可判定」）并以非 0 退出，不输出伪造的 0 值。

### 边界

- **AC3**：Given 任务无任何派生会话且未给 `--since`，When 运行 usage，Then 输出明确口径说明（哪些会话未计入/不可判定）并按约定退出码，不静默。

### 负向闭环

- **AC4**：Given `pages.yml` 改动，When 检查 workflow 与触发 paths，Then PR 与 push 两个 paths 列表一致、build job 含调用 `apps/user-view-check/check.mjs` 的 step（失败即 job 失败）；且 `usage` 在 `nao-fleet.sh --help` 顶层与自篇可见（`FLEET_COMMANDS` 登记）。

### 设计一致性

- **AC5**：Given 全量门禁，When 运行 `bash .agents/scripts/nao-fleet.sh check` 与新增用例，Then rc=0；`--json` 输出合法 JSON；未改会话记录格式与改名既有子命令。

## 八、上线闭环

- **发布节奏**：MINOR（新增命令）→ 随本迭代 v0.55.0。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；全量 `npm test` 归发版前。

## 九、变更治理

- **谁定**：PM；用量口径（归属/时间窗/字段）如变更须同批更新本 PRD 条款与用例。
- **怎么改**：新增 usage 字段或归属规则须改用例夹具；CI step 改动须保持两条 paths 列表一致。
- **ADR**：不需要 —— 理由：读侧聚合命令与 CI 接线，无架构取舍。
