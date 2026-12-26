---
name: nao-fleet
description: nao 多角色 AI 开发舰队的单一入口。当用户要在当前项目启用/运行 nao 工作流时加载——按角色拉起 7 个常驻会话（pm / arch-designer / uiux-designer / rd-fe / rd-be / qa / rd-infra）、跑机制体检 check、迁移旧版安装。本 skill 只做入口与说明书：加载后按指引调用项目内 `.pi/nao-fleet.sh`（shim）；角色卡仍由 fleet 以 `--append-system-prompt` 常驻注入，不由 skill 承载。
---

# nao 舰队入口

## 何时加载

- 用户要在当前项目**启用 nao 工作流**（立项、拆任务、派活、验收、发版）。
- 用户要**拉起舰队**或查看会话状态。
- 用户要**迁移旧版 nao 安装**（项目内平铺 `.agents/` → 包内单一来源 + 项目 shim）。
- 用户要用自然语言新增/修改 workflow、角色、overlay 或项目配置 → 转 `nao-fleet-customize` skill（先草案确认，再落盘并 check）。
- 任务执行/恢复/发版 → 按需加载 `nao-fleet-workflow`、`nao-fleet-task-runtime`、`nao-fleet-release`。

## 四条核心命令

- **`ensure`（拉起）**：`bash .pi/nao-fleet.sh ensure pm arch-designer uiux-designer rd-fe rd-be qa rd-infra`（任务派生 `ensure --task <编号> <别名>`；task 只落元数据，名字仍是 `<role>[N]`）
- **`check`（体检）**：`bash .pi/nao-fleet.sh check`——exit=0 即可开工；非 0 看报告
- **`status`（状态）**：`bash .pi/nao-fleet.sh status`（任务会话回收 `close --task <编号> <别名>`，按元数据匹配）
- **`logs`（会话记录）**：`bash .pi/nao-fleet.sh logs <角色> [--repo <仓名|all>] [--task <编号>] [--raw|--list|--purge [--days N]]`——默认只看**当前仓**、按 turn 摘要（user 首行 + assistant 首行 + 工具名）；`--list` 列仓/日期/角色/大小/路径；`--purge` 按结果分级清理（正常 24h / 异常 7 天，异常会在该仓 `.nao-fleet/task-idx.md` 点名）。记录落 `${NAO_FLEET_META_DIR:-~/.local/state}/nao-fleet/sessions/--<编码 cwd>--/`，不占 `~/.pi/agent/sessions/`（所以在 `/resume` 里看不到舰队会话）。

硬约束：角色仍是 7 个独立会话；角色卡仍由 fleet `--append-system-prompt` 常驻注入，**不得**改为按需 skill 加载。完整用法见 `$NAO_SKILLS/docs/INSTALL.md`（前置环境 = herdr + pi 版本 · 布局 · `--card` 按需角色 · 迁移 · 离线 CI）。

## 第一次接手

第一次接手路径：init → check → product-brief（product.md）→ 首任务。具体：`npx nao-fleet init`（已装跳过）→ `.pi/nao-fleet.sh check` rc=0 → `ensure pm` 后说「开始做这个项目」触发 `nao-fleet-product-brief` 产 `.nao-fleet/product.md` → 提第一个任务（PM 按 `nao-fleet-workflow` 选类型，任务目录可选 `workflow.txt`）。
