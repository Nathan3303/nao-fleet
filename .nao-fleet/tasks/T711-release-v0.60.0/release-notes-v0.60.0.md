# v0.60.0

- 版本：v0.60.0 · 发布日：2026-12-26 · 状态：已核验
- npm：`latest=0.60.0` · `dist.integrity = sha512-Yd9dc2QxbHUBHXohYMCe9AcEOyakAOv1eUEpBMiiE24j3KhqgNLPkSxHC0kHW2BwYsEpkC/oMjSpjrYL2RCUzg==`（与本地 tarball 逐字节一致 · 476959 字节）

## 本次更新

- **工作流更贴合任务类型**：内置 workflow 从 3 类扩到 6 类——新增 `docs`（纯文档/站点内容）、`chore`（维护/发布准备/清账）、`refactor`（不改行为的结构改造）。任务目录可以放一个 `workflow.txt` 声明自己的类型；`tasks brief` 按类型检查产物（`docs`/`chore` 不再强制 9 模块 PRD）；`workbench acceptance` 的「workflow 契约」节能核对必需产物（✅/❌）与 gates 状态（`check`/`docs-build`/`repro`/`regression-test` 按证据判，未知 gate 标「未核（人工）」）。
- **D 型讨论也能验收**：新增讨论模板（`notes.md` / `research.md`）；`workbench acceptance D<编号>` 可核对讨论的产物与三条 gate（选项对比 / 倾向或推荐 / 未决问题）。
- **workbench 工具继续完善**：新增 `workbench draft issue|kickoff|dispatch`（只读草稿，自动带固定末句、三身份、三段与省 token 行）；`acceptance --json` 机读输出（schema:1）；`stale --all` 按联动仓清单只读巡检多仓；`release prep` 增加发布环境提示（干净目录先 `npm ci` 或 `--ignore-scripts`）。
- **首次接手路径更清楚**：入口 skill、文档站与 README 写入同一条路径——`init → check → 产品交接（生成 .nao-fleet/product.md）→ 第一个任务`；发布 skill 补上 `workbench release prep/verify` 的核对与回填流程。
- **修好了**：`tasks workflow --list` 不再被 `--list` 守卫误拦；PM 角色卡 workflow 列表同步六类（v55）；`task-idx.md` 顶部新增「PM 接续快照」区。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.59.0 → 0.60.0。
- `workflow.txt` 是可选声明：不写时保持旧行为（要求 `prd.md` + AC）。
- `workbench` 全部是只读命令：不会写文件、不会发评论、不会合并、不会打 tag、不会执行 `npm publish`。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.60.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T703 workbench draft/发布防呆 · 产品基线 `.nao-fleet/product.md` · T704 workflow 六类预设 · T705 workflow 可检查（workflow.txt + acceptance 契约节）· T706 PM 卡 v55 指针同步 · T707 brief 启动期产物 + gates 可核 · T708 D 讨论模板/发布模板统一/Onboarding · T709 acceptance --json + stale --all · 产品基线更新 · T710 文档收尾（D3 research、现状能力、workbench 文档、task-idx 快照）· T711 本发布。
- 文档同步：README / docs/INSTALL.md / 文档站（05-task-runtime、fleet-config、multi-project、skills、glossary、quickstart/install）与本次行为一致。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
