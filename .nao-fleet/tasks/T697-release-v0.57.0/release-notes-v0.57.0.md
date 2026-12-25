# v0.57.0

- 版本：v0.57.0 · 发布日：2026-12-25 · 状态：已核验
- npm：`latest=0.57.0` · `dist.integrity = sha512-CP/WTUSGcf645VyVprmjKQtaRRCZfCSzWkWs3m3MwVJ6d/jdvDJvdAQpNpDs7YXzeLw8+xR1+fVfifWxhDa/8A==`（与本地 tarball 逐字节一致 · 450360 字节）

## 本次更新

- **任务用量更好用**：`usage` 命令新增预算告警（设 `NAO_USAGE_WARN_COST` 超阈值时提示）、`--write` 同时落一份机读的 `token-usage.json`（与 `--json` 同源）、以及 `--history` 跨任务汇总成本与合计；PM 验收前会把用量写进任务目录。
- **测试跑得更快**：全量测试套件改为并行执行（默认 4 个并发，可用 `-j` / `T4_JOBS` 调整），每个用例独立隔离缓存与临时目录；全量耗时从约 33 分钟降到约 14 分钟，结果与原来一致，断言一条没少。
- **文档与模板小修**：去掉维护章节里重复的一段发版说明；统一两份 PR 模板的正文与头注释路径；文档站补了更多通往「随包技能一览」的入口；版本号与锁文件保持同步。
- **并行更稳**：修复了测试夹具在并行跑时互相清扫导致偶发假红的问题。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.56.0 → 0.57.0。
- 升级后 `usage --history` 只汇总此前用 `--write` 写过 `token-usage.json` 的任务（更早的任务没有历史数据）。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.57.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T694 观察清账（`08-maintenance.md` 去重 / PR 模板对齐 / `package-lock.json` 与 `package.json` 版本同步 / case27 并行隔离 / 文档站 3 处 `/skills` 链接）· T695 用量可观测深化（预算告警 / `token-usage.json` / `--history` / PM 清单接入 / 新用例 93）· T696 全量测试并行执行池与用例隔离提速（默认 4 并发 · 全量 862s vs 基线 1989s · 82/82 PASS）· T697 本发布。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（82/82 PASS · SKIP=0 · DEGRADE=0 · NOTE=17）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
