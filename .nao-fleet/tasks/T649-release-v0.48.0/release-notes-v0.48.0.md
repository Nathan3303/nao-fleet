# v0.48.0

- 版本：v0.48.0 · 发布日：2026-12-22 · 状态：已核验
- npm：`latest=0.48.0` · `dist.integrity = sha512-/WeYx0kg/cVLvnFnivv3jDB2SRbSjl/+JweqiVf6h+VOEgAO+Bb7q5h0W1CkaBhvctq7+6+CJnyREoGhevLaJQ==`（与本地 tarball 逐字节一致）

## 本次更新

- **按角色选模型** —— 可以在 `roles.yaml` 设默认模型，拉起时用 `ensure --role-model <角色>=<模型>` 覆盖；优先级：按角色 > 全局 `-m` > `roles.yaml`。
- **协议入口技能 `nao-fleet-protocol`** —— 新成员或非 pi 宿主先读这一个入口，角色卡/协议/邮箱/清单按指针进。
- **支持级别与测试矩阵** —— 明确 `supported` / `experimental` / `unsupported`；当前只有 pi 是 `supported`，其他宿主显式拒绝。
- **插件管理归宿主** —— 舰队核心只声明能力；pi 的插件清单与安装归 pi 适配器，通用文档不再出现包名。
- **项目运行配置** —— `.nao-fleet/config.yaml` 可设角色子集、别名、模型、`start` 档案、就绪超时、台账路径；旧 `.agents/fleet.config.yaml` 仍兼容。
- **任务层 `.nao-fleet/`** —— 任务/Epic/讨论文档离开项目 `docs/`；`task-idx.md` 一行一条；开工卡可选「执行路线」。
- **worktree 任务工作区** —— `nao-worktree.sh create/list/path/remove`；`ensure <角色> --task <T>` 自动进入任务 worktree。
- **文档站** —— 首页新增「舰队形态」，术语、安装、FAQ、宿主/插件页同步当前口径。

## 升级说明

- **怎么升级**：
  ```bash
  pi install --local npm:nao-fleet@0.48.0
  pi update --extensions
  ```
- **需要做什么**：
  - 旧 `.agents/fleet.config.yaml` 可继续用（有弃用提示）；建议移到 `.nao-fleet/config.yaml`。
  - 新任务用 `.nao-fleet/`；旧 `docs/tasks-state.md` 继续兼容只读。
  - 已装插件不需要重装；`nao-fleet plugins ...` 仍可用。
- **不兼容变化**：
  - 没有硬性不兼容；配置路径与任务目录都有 legacy 兼容。
  - 插件文档改为宿主准备页；通用文档不再列 pi 包名。

## 已知问题

- worktree 暂不支持自动 `setup` / 共享依赖目录 / `status` 展示；需要手动装依赖。
- 历史 `docs/` 任务目录不迁移，新任务只在 `.nao-fleet/`。

## 技术细节（可略过）

- 任务：T639 角色模型 · T640 协议 SKILL · T641 支持矩阵 · T642 文档站形态 · T643 宿主插件 · T644 运行配置 · T645 任务模型 · T646 切 `.nao-fleet` · T647 worktree · T648 配置路径。
- 门禁：`check` rc=0（`roles=7 · files=118`）；用例 06/18/53/54/67/70/72/74/75/76/77/78/79/80；文档站三检。
- 发版前置：QA 跑全量 `npm test`；tag/Release 后由用户执行 `npm publish`。
