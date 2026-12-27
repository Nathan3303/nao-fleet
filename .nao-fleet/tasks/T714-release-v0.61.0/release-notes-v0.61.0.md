# v0.61.0

- 版本：v0.61.0 · 发布日：2026-12-27 · 状态：已核验
- npm：`latest=0.61.0` · `dist.integrity = sha512-vVXpYBV6q7B2DYpOEnppUAuDawHalM4HpVxGXQHRNDoBfzqa3b28OvyBrl4SSZ8AMGEdR/EqJlUM6qjTiiw8rw==`（与本地 tarball 逐字节一致 · 478983 字节）

## 本次更新

- **PM 工作台命令有了一页可查的参考**：文档站「参考手册」新增「PM 工作台命令」（`/reference/workbench`），把 `workbench` 的验收汇总、巡检、发布助手与草稿命令一次讲清：做什么、怎么用、退出码、状态标记（✅ / ❌ / 未核 / 无记录）与示例，含 `acceptance --json` 的字段说明。
- **`stale` 巡检多查两类容易漏的事**：
  - 还没定论的 D 型讨论缺产物（讨论记录或调研），或三项必需结论还没核时，列入候选修补项（已定论 / 已放弃的不报）；
  - 任务里的发版说明仍是「待核验」、但对应版本 tag 已经存在时点名（提醒发布后回填）；还没打 tag 或已核验不报。
  - 两者都只读；`stale --all` 跨联动仓同样生效。
- **`check` 多一句提醒**：有在办任务、但顶部接续快照的「当前阶段」缺失 / 为空 / 占位时给出提示；只是提示，不计入失败，也不影响 `check` 通过；空闲或快照齐全不提示。
- **文档**：工作台参考页里「workflow 契约」节的措辞与实现对齐（未声明任务类型时也会输出该节并标「未声明（跳过契约核对）」）；`stale` 说明补上「发布说明待核验」口径。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.60.0 → 0.61.0。
- `workbench` 全部是只读命令，不会写文件 / 发评论 / 合并 / 打 tag / 发布。
- `check` 的新提示只是提醒，不会让它失败。
- `stale` 对发版说明的判定：只认任务目录内的发版说明，且头部状态为待核验、本地已有对应版本 tag。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.61.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T712 工作台参考页 + stale 扫 open D 讨论 + check 快照提醒 · T713 参考页措辞精确化 + stale 扫发布说明待核验 + 快照刷新 · T714 产品基线事实更新 + 本发布。
- 实现要点：`workbench acceptance --json`（schema:1）字段表入 `/reference/workbench`；`workbench_stale_local_lines` 增扫 `.nao-fleet/discussions/D*/`（notes.md / research.md 缺失与 iteration gates 未核，仅 open）与 `.nao-fleet/tasks/*/release-notes-v*.md`（`- 状态：待核验` + 本地 tag `v<版本>` 存在）；`check_snapshot_phase` warn-only（`task-idx.md` 顶部 PM 接续快照）；未新增函数，functions.txt 369。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T710–T713、已发布版本与事实源指针更新（v0.61.0 核验后回填）。
- 文档同步：README、`apps/document/content/reference/workbench.md`、`05-task-runtime.md`、产品基线。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE=17 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
