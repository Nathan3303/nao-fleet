# v0.65.1

- 版本：v0.65.1 · 发布日：2026-12-28 · 状态：已核验
- npm：`latest=0.65.1` · `dist.integrity = sha512-cpDPpz8RMTGoDPOMaAdOisln5yOOkcG7YBfSfJPnOHLf6sl18EGL8TEMOBqHEa6yjLvwc3prVtVXnEb4wNtmwg==`（与本地 tarball 逐字节一致 · 500324 字节）

## 本次更新

- **修复：任务索引仓用 Windows 换行（CRLF）时解析失败**。当仓库的 `.editorconfig` 或格式化工具把任务索引、归档、流程说明、依赖说明等任务层文本写成 CRLF 时，`tasks brief`、`ensure --task`、`workbench acceptance`、`tasks status` / `ready` / `blocked` / `land` 等会误报「任务目录不存在」或读不到字段；现在这些读取入口统一只读忽略行尾 CR，CRLF 与 LF 行为一致，**不会修改或转换你的磁盘文件**。
- **回归保障**：新增 CRLF/LF 同结果回归用例（覆盖任务状态/简报/依赖/讨论验收/发布准备/检查探针与 ensure 上下文生成等入口、字段无 CR、磁盘文件保持原样、LF 行为不变）；安装文档与任务层文档补充兼容说明。

## ⚠️ 请留意

- 补丁版本，无破坏性变更；npm 版本 0.65.0 → 0.65.1。
- 只读解析：机制不会替你改写或转码仓库文件。
- 原先 LF 仓库的行为、输出与退出码保持不变。
- CRLF 仓无需改回 LF 即可正常使用任务层命令。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.65.1
pi update --extensions
```

## 技术细节（可略过）

- 任务：T731 修复 CRLF 任务索引仓解析失败（源 Issue #578 / 任务 Issue #579）· T732 产品基线同步 + 本发布。
- 实现要点：`tasks-index.sh`（`tasks_index_parse` / `tasks_index_parse_archive`）awk 逐行 `sub(/\r$/, "", $0)` + trim 去 CR；`tasks.sh`（legacy 台账/deps.md/标题/brief 段/kickoff 目标/prd 兜底）、`workbench.sh`（AC 行/stale notes 状态/release notes 头/draft AC·TL;DR·优先级·feedback 标题/notes lint/release prep）、`check.sh` 快照探针、`session.sh` legacy 分类同源去 CR；新增 `tests/t4/cases/97-crlf-task-layer.sh`（PASS=144；`--list` 用例数 86）；`functions.txt` 378；`files=135`。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补任务层 CRLF 兼容与用例数 86、已发布版本与事实源指针更新（v0.65.1 核验后回填）。
- 文档同步：`docs/INSTALL.md`、`apps/document/content/advanced/nao-fleet.md`。
- 门禁：`check` rc=0（roles=7 · files=135）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（86 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
