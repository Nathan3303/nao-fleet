---
title: 第 6 章 · 项目配置与角色扩展
---

# 第 6 章 · 项目配置与角色扩展

> **前置阅读**：[第 2 章 · 安装与体检](/basics/02-install)、[第 5 章 · 任务运行层](/advanced/05-task-runtime)  
> **本章解决**：按项目裁剪角色、配置运行参数、覆盖内容与工作流  
> **读完你能**：不改机制包源码，完成项目级自定义

## 让 PM 代你写配置

你不需要直接学 YAML。对 PM 说清楚「要一个什么 workflow / 角色 / 规则」，PM 会加载 `nao-fleet-customize` skill 执行：

1. 识别改哪一层（config / overlay / workflow / 角色卡）
2. 只问必要的缺口（交付类型、角色、门禁、tools、是否覆盖）
3. 先给你看变更草案与 diff
4. 你确认后写入 `.nao-fleet/` 并运行 `check`
5. 汇报改了什么、校验结果和下一步

例如：

- “加一个 `security-review` workflow，参与角色 pm、arch-designer、rd-be、qa，先审查再实现”
- “新增一个只读角色 `data-reviewer`，只允许 read/grep”
- “把 QA 的模型换成 xxx，其余角色不变”

PM 只写声明式配置；涉及 `overlay/hooks/*.sh`、`$NAO_SKILLS/.agents/scripts/` 等可执行代码时，会先说明边界并交 `rd-infra` 实现，不静默越权。

配置写好之后，执行阶段由 PM 加载 `nao-fleet-workflow` skill 选择 `feat` / `fix` / `iteration` / `docs` / `chore` / `refactor` 或自定义类型，并核对必需产物和门禁。

## PM 的四个操作技能

NaoFleet 把用户最常让 PM 做的舰队操作打包成[四个专有 skill](/skills)；它们是 PM 的自然语言操作协议，不是让你背参数的命令表：

| Skill | 负责什么 | 典型说法 |
| --- | --- | --- |
| `nao-fleet-customize` | 定义/修改 config、overlay、workflow、角色卡与 tools | “加一个 security-review workflow”“新增只读角色” |
| `nao-fleet-workflow` | 按 `feat` / `fix` / `iteration` / `docs` / `chore` / `refactor` 或自定义类型执行流程，核对产物/门禁/D-only | “这个走 fix 还是 feat？”“这个方向先做 iteration 调研”“纯文档走 docs” |
| `nao-fleet-task-runtime` | 任务 brief / memory / 依赖 / worktree / 恢复 / audit / 合并队列 | “T650 卡在哪？”“恢复上次会话”“任务收尾” |
| `nao-fleet-release` | 发版准备、release notes、门禁、tag/Release 与 npm 核验 | “准备 v0.55.0 发版”“核验 0.55.0” |

这些 skill 的共同原则：

- **先草案，后落盘**：配置/角色/workflow 修改前展示 diff 或完整草案，用户确认后才写文件。
- **写后必检**：`.pi/nao-fleet.sh check` 必须通过；失败就修复或回滚。
- **边界清晰**：PM 只写 `.nao-fleet/` 下的声明式配置和文档；`hooks/*.sh`、`$NAO_SKILLS/.agents/scripts/`、`$NAO_SKILLS/.agents/common/` 等可执行代码交给 `rd-infra`，不静默越权。
- **用户保留最后闸门**：`npm publish` 由用户执行，PM/rd-infra 只准备和核验。

## 6.1 项目运行配置

在 `.nao-fleet/config.yaml` 配置角色子集、别名、模型、`layout.start`、超时、任务台账和 `worktree`。优先级：CLI > 环境变量 > config > 包默认。详见[项目运行配置](/advanced/fleet-config)。

## 6.2 自定义角色卡

用 `ensure --card <卡路径>` 拉起一次性下游角色卡；卡正文就是系统提示。详见[自定义角色卡](/advanced/custom-cards)。

## 6.3 Overlay 基础

`.nao-fleet/overlay/` 覆盖 `prompts / checklists / templates / skills`；同相对路径整文件替换。禁止覆盖 `scripts/`、`common/` 和宿主协议。详见[项目 Overlay](/advanced/overlay)。

## 6.4 声明式角色与工具权限

`overlay/roles.yaml` 可新增自定义角色或 `base: override` 覆盖内置角色卡；`tools` 映射到 pi `--tools`：

```yaml
version: 1
roles:
  security-reviewer:
    card: prompts/security-reviewer.md
    tools: read,grep
    base: custom
```

## 6.5 自定义 workflow

内置 `feat [T]`、`fix [T]`、`iteration [D]`、`docs [T]`、`chore [T]`、`refactor [T]`；`workflow.yaml` 支持 `deliverable` / `allow_code`、`roles` / `artifacts` / `gates`。`iteration` 只产出 D 型讨论，不允许改代码；`docs` / `chore` 免 9 模块 PRD（产物为 `kickoff.md` + `qa-verify.md`），`refactor` 需 `prd.md` 与 `regression-test` 回归自证。

```bash
.pi/nao-fleet.sh tasks workflow --list
.pi/nao-fleet.sh tasks workflow iteration
.pi/nao-fleet.sh tasks workflow --validate
```

## 6.6 Hooks 与 Gates

`overlay/hooks/task.beforeLand.sh` / `task.afterLand.sh` 会在 `tasks land` 前后执行；默认 60s 超时，失败阻断并记入 `.nao-fleet/local/hooks.log`。hooks 不替代 PM 验收。

## 下一步

→ [第 7 章 · 恢复、审计与多环境](/advanced/07-recovery)
