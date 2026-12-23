# v0.50.0

- 版本：v0.50.0 · 发布日：2026-12-22 · 状态：未发布（已跳过 npm publish，由 v0.51.0 取代）

## 本次更新

- **项目级 Overlay v1**：新增 `.nao-fleet/overlay/`，允许按相对路径覆盖 `prompts/`、`checklists/`、`templates/`、`skills/`。
- **声明式自定义角色**：`.nao-fleet/overlay/roles.yaml` 可新增自定义角色或覆盖内置角色卡；有效角色表纳入 `config.yaml` 的 enabled/aliases/models/start。
- **Overlay 校验**：`check` 校验路径、符号链接、禁止顶层目录、角色卡大小与引用；无 overlay 时行为零变化。
- **角色卡解析**：`ensure` 通过 overlay resolver 取角色卡；`check` 的角色卡检查同步走 resolver。
- **Skills / 模板 / 清单**：overlay 内对应目录参与统一 resolver 与校验，为后续任务类型/流程模板打底。

## 升级说明

- 怎么升级：
  ```bash
  pi install --local npm:nao-fleet@0.50.0
  pi update --extensions
  ```
- 使用 overlay（可选）：
  ```text
  .nao-fleet/overlay/
  ├── roles.yaml
  ├── prompts/
  ├── checklists/
  ├── templates/
  └── skills/
  ```
- 兼容性：无 overlay 时行为与 0.49.0 保持一致；现有 `.agents/fleet.config.yaml` / `docs/tasks-state.md` 兼容不变。

## 已知问题

- overlay skills 的 pi 宿主注册和任务类型/流程模板尚未在本版开放，后续按计划推进。
- overlay 只覆盖内容层，不允许覆盖 `.agents/scripts/`、`.agents/common/` 或宿主协议。

## 技术细节

- 任务：T662 overlay 基础/校验 · T663 自定义角色 · T664 模板/清单 · T665 skills。
- 门禁：`check` rc=0；`npm run test:agents`；用例 06/24/88；全量 `npm test` 发布前 QA。
