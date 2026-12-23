# v0.51.0

- 版本：v0.51.0 · 发布日：2026-12-23 · 状态：已核验
- npm：`latest=0.51.0` · `dist.integrity = sha512-qWi1Pb+Zn7Izdw94Sd6PsFIVVxZDCg62XrCpAmEye0G3DPzZxG0GMnP9f3OJVmh0qFIoKrK2XtL7xDW0YsgIgQ==`（与本地 tarball 逐字节一致）
- 说明：原定的 v0.50.0 未发布到 npm，本文包含 0.49.0 之后全部变更（v0.50.0 + v0.51.0 内容）。

## 本次更新

- **项目级 Overlay v1**（T662–T665）：`.nao-fleet/overlay/` 支持按相对路径覆盖 prompts / checklists / templates / skills；`overlay/roles.yaml` 支持自定义角色与内置角色卡覆盖；`check` 校验路径、符号链接、禁止顶层目录与角色卡边界。
- **Overlay 角色卡解析**：`ensure` 通过 resolver 取角色卡；无 overlay 时行为零变化。
- **任务类型与流程模板**（T666）：`overlay/workflow.yaml` + `tasks workflow <类型>`，定义角色链 / 必需产物 / 门禁。
- **有限 Hooks**（T667）：`overlay/hooks/task.beforeLand.sh` / `task.afterLand.sh`，失败阻断并写入 `.nao-fleet/local/hooks.log`。
- **角色工具权限**（T668）：`overlay/roles.yaml` 的 `tools` 字段映射到 pi `--tools`，无 tools 时启动命令不变。

## 升级说明

- 怎么升级：
  ```bash
  pi install --local npm:nao-fleet@0.51.0
  pi update --extensions
  ```
- overlay 示例：
  ```text
  .nao-fleet/overlay/
  ├── roles.yaml
  ├── workflow.yaml
  ├── prompts/
  ├── checklists/
  ├── templates/
  ├── skills/
  └── hooks/
  ```
- 兼容性：无 overlay 时与 0.49.0 保持兼容；0.50.0 未发布到 npm。

## 已知问题

- hooks 首批只支持 `task.beforeLand` / `task.afterLand`，不执行语义合并或替代 PM 验收。
- overlay skills 的宿主注册仍按后续计划推进；overlay 只覆盖内容层，不覆盖脚本/协议层。

## 技术细节

- 任务：T662 overlay 基础 · T663 自定义角色 · T664 模板清单 · T665 skills · T666 workflow · T667 hooks · T668 tools。
- 门禁：`check` rc=0；`npm run test:agents`；用例 06/24/62/70/88/89；全量 `npm test` 发布前 QA。
