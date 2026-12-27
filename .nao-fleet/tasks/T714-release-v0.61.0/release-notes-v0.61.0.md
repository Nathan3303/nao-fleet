# v0.61.0

- 版本：v0.61.0 · 发布日：2026-12-27 · 状态：待核验
- npm：待核验后回填（latest / dist.integrity / tarball 字节数）

## 本次更新

- **PM 工作台命令有一页可查的参考了**：文档站新增「PM 工作台命令」（`/reference/workbench`，在「参考手册」里），把 `workbench acceptance [--json]`、`stale [--all]`、`release prep` / `release verify`、`draft issue|kickoff|dispatch` 一次讲清：做什么、怎么用、退出码、状态标记（✅ / ❌ / 未核 / 无记录）与示例，含 `acceptance --json` 的 schema:1 字段表。
- **`stale` 巡检多查两类容易漏的事**：
  - `open` 状态的 D 型讨论缺产物（`notes.md` / `research.md`）或三条 gate 证据还没核时，列入候选修补项（`decided` / `dropped` 不报）；
  - 任务目录里的发版说明仍是「待核验」但本地已有对应 tag 时点名（提醒发布后回填）；还没打 tag 或已核验不报。
  - 两者都只读；`stale --all` 跨联动仓同样生效。
- **`check` 多一句提醒**：有在办任务但 `task-idx.md` 顶部「PM 接续快照」的「当前阶段」缺失/为空/占位时给出 warn-only 提示（不计 warn、不改 rc）；空闲或快照齐全不提示。
- **文档**：工作台参考页里「workflow 契约」节的措辞已与实现对齐（未声明 `workflow.txt` 也会输出该节标题并标「未声明（跳过契约核对）」）；`stale` 说明补上「发布说明待核验」口径。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.60.0 → 0.61.0。
- `workbench` 全部是只读命令；`check` 的新提示是 warn-only，不会因它让 `check` 失败。
- `stale` 的发布说明判定只认任务目录内 `release-notes-v<版本>.md` 且头部 `- 状态：待核验` + 本地已有 `v<版本>` tag。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.61.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T712 工作台参考页 + stale 扫 open D 讨论 + check 快照提醒 · T713 参考页措辞精确化 + stale 扫发布说明待核验 + 快照刷新 · T714 产品基线事实更新 + 本发布。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T710–T713、已发布版本与事实源指针更新。
- 文档同步：README、`apps/document/content/reference/workbench.md`、`05-task-runtime.md`、产品基线；用例 85 例（94/95/62/06 等有增补）。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
