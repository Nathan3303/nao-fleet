# v0.59.0

- 版本：v0.59.0 · 发布日：2026-12-25 · 状态：已核验
- npm：`latest=0.59.0` · `dist.integrity = sha512-URm5O7ste2a7HbYN3crh03HP+KgcdCoiO1V9Qtnon5EWlMOughk9lMw9kL0KXLl0szed8HwLyr5m1JtmgImGeg==`（与本地 tarball 逐字节一致 · 464441 字节）

## 本次更新

- **新增 PM 工作台命令 `workbench`**（只读核对工具，帮你把验收与发布前的机械劳动变成命令）：
  - `workbench acceptance <任务号>`：汇总 PR 状态、分支与工作区、归档行、QA 门禁数字、需求 AC 列表、任务用量，并生成可粘贴的验收评论草稿；缺文件或无网络时对应项标「未核」，不当成通过。
  - `workbench stale`：巡检本地台账 / 任务目录 / 分支，以及（联网时）Issue 与 PR 状态，列出该补没补的候选修补项；离线时标「未核」继续跑。
  - `workbench release prep <任务号>` / `workbench release verify <版本号>`：通用发布助手——按你仓库的发布方式工作：发 npm 包的仓核 `latest` 与 tarball 一致性、只打 tag/Release 的仓核 tag 与 Release、部署类项目跑你在配置里写的校验命令、没有发布环节的仓标「不适用」。核验通过时给出可粘贴的回填文字，但不会替你发布、打 tag 或改文件。
- **联动仓清单迁到 `.nao-fleet/collaborations.yaml`**：把「主仓之外一起协作的仓」配置挪进项目配置目录，支持 `version` 与可选的 `description` / `default_branch`；旧 `.agents/fleet.yaml` 仍兼容读取（会提示迁移，后续版本移除）。**你还可以直接跟 PM 说**「把 ../api 和 ../web 加为联动仓，代号 api / web」——PM 会核对路径与代号、给你看草案，确认后写入并跑体检。
- **项目配置新增 `release:` 段**：在 `.nao-fleet/config.yaml` 里写 `release.kind`（`auto` / `npm` / `tag` / `none` / `custom`）与 `verify`（custom 用的校验命令），不写默认 `auto`（自动识别 npm 发布包还是 tag 发布）。
- **文档与手册**：文档站、README 同步了 `workbench`、`release` 配置与联动仓新路径；PM 运行手册新增「用户侧视角原则」——所有功能先按用户自己仓里的环境过一遍。

## ⚠️ 请留意

- 无破坏性变更；npm 版本从 0.57.0 直接到 0.59.0（0.58.0 未发布，已跳过）。
- `workbench` 全部是只读命令：不会写文件、不会发评论、不会合并、不会打 tag、不会执行 `npm publish`。
- 联动仓清单路径变更：`.agents/fleet.yaml` 仍可读但会打弃用提示，建议迁到 `.nao-fleet/collaborations.yaml`。
- 离线或无 `gh` 时在线相关项会标「未核（离线）」，命令不失败但也不代表通过。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.59.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T698 PM 工作台命令 workbench（验收汇总 + 生命周期巡检）· T699 通用发布助手 workbench release（prep/verify，按发布形态配置）· T701 联动仓 manifest 迁至 `.nao-fleet/collaborations.yaml`（旧路径兼容 + schema 可选字段 + `nao-fleet-customize` 自然语言场景）· T702 本发布。
- 新增/变更：`workbench` 顶层命令（`acceptance` / `stale` / `release prep` / `release verify`）；`.nao-fleet/config.yaml` 的 `release.kind` / `release.verify`；`.nao-fleet/collaborations.yaml`（`version` / `repos[].code|path|description|default_branch`）；`tests/t4/cases/94` / `95`；`cases/39` / `40` 迁移 + 兼容断言。
- 说明：v0.58.0 的 tag 与 GitHub Release 保留但未发布（npm 跳过 0.58.0）。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（83→84 例全 PASS · SKIP=0 · DEGRADE=0）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
