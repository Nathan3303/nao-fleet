# v0.54.0

- 版本：v0.54.0 · 发布日：2026-12-23 · 状态：已核验
- npm：`latest=0.54.0` · `dist.integrity = sha512-4VmD2tSarQyJBd1tM9Wvj+WWTtYVs5f3lyiQ8cc0+UtO5gNSgMvmCiOgoPFT5WDkfsGgpGETVVvlezRrrhY5Fg==`（与本地 tarball 逐字节一致）

## 本次更新

- **PM 自然语言配置**：新增 `nao-fleet-customize` skill。用户可以直接对 PM 描述要什么 workflow、角色或规则，PM 先给变更草案与 diff，确认后写入 `.nao-fleet/config.yaml` 或 `overlay/` 并运行 `check`；可执行 hooks 仍交由 rd-infra。
- **任务运行层 skill**：新增 `nao-fleet-task-runtime`，统一 PM/角色对任务 brief、memory、依赖、worktree、会话恢复、audit 日志与合并队列的操作协议。
- **Workflow 执行 skill**：新增 `nao-fleet-workflow`，按内置 `feat` / `fix` / `iteration` 或自定义类型选择流程，核对角色、产物、门禁、`allow_code` 与 D-only 约束。
- **发布流程 skill**：新增 `nao-fleet-release`，规范版本号、文档同步、门禁、release notes、tag/GitHub Release 与发布后 npm 核验；`npm publish` 仍由用户执行。
- **文档站重构**：首页重写核心功能；教程分为「常规」4 章与「进阶」4 章，按章节渐进式串联，并补充自然语言配置与各操作 skill 的使用说明。
- **技能注册**：包内 skill 从 11 个增至 14 个；PM 角色卡补充各操作 skill 路由（版本 53）。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.54.0
pi update --extensions
```

## 技术细节

- 任务：T677 docs restructure · T678 nao-fleet-customize · T679 task-runtime skill · T680 workflow skill · T681 release skill。
- 门禁：`check` rc=0；`npm run check:agents`；`docs:build`；发布前全量 `npm run test:t4:full`（SKIP=0 · DEGRADE=0）。
