# v0.58.0

- 版本：v0.58.0 · 发布日：— · 状态：未发布（2026-12-25 决定跳过发布，由 v0.59.0 一次带完；tag v0.58.0 与 GitHub Release 保留，npm 未发布）
- npm：未发布（npm latest 仍为 0.57.0；下次发布 v0.59.0）

## 本次更新

- **新增 PM 工作台命令 `workbench`**：给 PM 用的只读核对工具，把每次验收与合并前的机械劳动变成一条命令——
  - `workbench acceptance <任务号>`：汇总 PR 状态、分支与工作区、归档行、QA 门禁数字、需求 AC 列表、任务用量，并生成可粘贴的验收评论草稿；缺文件或无网络时对应项标「未核」，不会当成通过。
  - `workbench stale`：巡检本地台账 / 任务目录 / 分支，以及（联网时）Issue 与 PR 状态，列出该补没补的候选修补项；离线时标「未核」继续跑。
  - `workbench release prep <任务号>` / `workbench release verify <版本号>`：**通用发布助手**——按你仓库的发布方式工作：发 npm 包的仓库核 `latest` 与 tarball 一致性、只打 tag/Release 的仓库核 tag 与 Release、部署类项目跑你在配置里给的校验命令、没有发布环节的仓库直接标「不适用」。核验通过时给出可粘贴的回填文字，但不会替你发布、打 tag 或改文件。
- **项目配置新增 `release:` 段**：在 `.nao-fleet/config.yaml` 里写 `release.kind`（`auto` / `npm` / `tag` / `none` / `custom`）与 `verify`（custom 用的校验命令）；不写默认 `auto`（自动识别 npm 发布包还是 tag 发布）。
- **文档与手册**：文档站补了 `release` 配置示例与 `workbench` 用法；README 同步；PM 运行手册新增「用户侧视角原则」——所有功能先按用户自己仓里的环境过一遍，而不是只按机制仓视角。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.57.0 → 0.58.0。
- `workbench` 全部是只读命令：不会写文件、不会发评论、不会合并、不会打 tag、不会执行 `npm publish`。
- 离线或无 `gh` 时在线相关项会标「未核（离线）」，命令不失败但也不代表通过。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.58.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T698 PM 工作台命令 workbench（验收汇总 + 生命周期巡检）· T699 通用发布助手 workbench release（prep/verify，按发布形态配置）· D3 讨论与决策记录 · T700 本发布。
- 新增：`workbench` 顶层命令（`acceptance` / `stale` / `release prep` / `release verify`）；`.nao-fleet/config.yaml` 的 `release.kind` / `release.verify`；`tests/t4/cases/94`、`95`。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（84/84 PASS · SKIP=0 · DEGRADE=0）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
