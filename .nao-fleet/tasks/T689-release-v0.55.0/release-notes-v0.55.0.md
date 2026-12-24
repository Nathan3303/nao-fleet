# v0.55.0

- 版本：v0.55.0 · 发布日：2026-12-24 · 状态：待核验
- npm：待核验后回填（latest / dist.integrity / tarball 字节数）

## 本次更新

- **新增「随包技能一览」文档页**：一个页面看全自带的 14 个随包技能（7 个 NaoFleet 自有 + 7 个通用），每个都写了它能做什么、什么时候用；通用技能逐条标出作者、来源仓库链接与许可，另列出 15 份角色按需阅读的规程。
- **文档站改为用户视角**：文档里凡是机制包内的路径，统一写成 `$NAO_SKILLS/.agents/...`（会话里 `$NAO_SKILLS` 指向机制包根目录），不再把机制包当你的项目仓；你在项目仓里能敲的入口是 `.pi/nao-fleet.sh`。
- **新增按任务统计 token 用量的命令**：`.pi/nao-fleet.sh usage <任务号>` 汇总该任务各角色的输入 / 输出 / 缓存读取 token 与估算成本；支持 `--since` / `--until` 时间窗、`--json` 机读输出与 `--write` 写入任务目录。
- **文档站增加自动校验**：文档构建时检查页面有没有把机制包内路径裸写成项目仓路径，写错即拦下。
- **派发与协作约定更新**：worker 读 / 搜 / 写文件的省 token 约定，以及 PM 合并后关闭 Issue 的核对项，已写进清单。

## 修好了

- 文档站校验脚本在异常退出时不再残留临时目录；`--verbose` 输出区分夹具预置项与初始化产出项，不再误导。
- 已合并任务的台账与 Issue 状态补齐（索引归档、对应 Issue 关闭）。

## ⚠️ 请留意

- 本次为 MINOR 版本，无破坏性变更；升级后 `usage` 命令需在新版机制包下使用。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.55.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：文档站与 README 同步技能说明（T683）· 随包技能一览页（T684）· 用户视角路径与校验 app（T685）· worker 省 token 纪律（T686）· 用量命令与 CI 接线（T687）· Issue 收尾清单与校验脚本修复（T688）· 台账清账 PR #483。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · `npm run test:t4:full`（SKIP=0 · DEGRADE=0）· 文档站 `build` / `check:links` rc=0。
