---
title: 项目 Overlay 与自定义 workflow
description: 用 .nao-fleet/overlay 覆盖角色、模板、技能，并定义任务类型 workflow、hooks 与角色工具权限。
---

# 项目 Overlay 与自定义 workflow

项目可以把内容、角色和有限流程覆盖放在仓库根：

```text
.nao-fleet/overlay/
├── roles.yaml       # 自定义/覆盖角色（card / description / base / tools）
├── workflow.yaml    # 任务类型：roles / artifacts / gates
├── hooks/           # task.beforeLand.sh / task.afterLand.sh
├── prompts/         # 角色卡覆盖
├── checklists/      # 清单覆盖
├── templates/       # 文档模板覆盖
└── skills/          # 技能覆盖（校验与引用）
```

没有 `.nao-fleet/overlay/` 时行为与旧版一致。

## 内置 workflow 预设（v0.53.0）

机制包内置六类流程，项目 overlay 可按类型覆盖或新增：

| 类型 | deliverable | allow_code | 用途 |
| :--- | :--- | :--- | :--- |
| `feat` | `T` | `true` | 新功能：需求 → 方案 → 实现 → QA → 验收 |
| `fix` | `T` | `true` | 缺陷修复：复现 → 修复 → 回归 → 验收 |
| `iteration` | `D` | `false` | 方向探索/架构调研，**只产出 D 型讨论** |
| `docs` | `T` | `true` | 纯文档/文案/文档站内容（不含产品代码行为变更）；免 9 模块 PRD |
| `chore` | `T` | `true` | 维护/发布准备/配置迁移/台账清账（无产品行为变更） |
| `refactor` | `T` | `true` | 结构改造（不改外部行为），需既有用例回归自证 |

`iteration` 流程：PM 按用户方向头脑风暴 → `arch-designer` 做架构调研（`research.md`）→ PM 汇总 `discussions/D<编号>-<slug>/notes.md`。D 的状态可走 `open → decided / dropped`；决定实施时 `promoted` 并在 `notes.md` 写 `promoted-to: T/E`，再进入 feat/fix。iteration 不创建 T 任务、分支、worktree 或 PR，也不改业务代码。

## 自定义 workflow 的完整流程

### 1. 定义任务类型

写 `.nao-fleet/overlay/workflow.yaml`：

```yaml
version: 1
types:
  feat:
    description: 新功能开发：需求、实现、测试与验收
    deliverable: T
    allow_code: true
    roles: [pm, arch-designer, rd-be, qa]
    artifacts: [kickoff.md, prd.md, qa-verify.md]
    gates: [qa-verify.md]
  release:
    roles: [pm, rd-infra, qa]
    artifacts: [release-notes-v1.0.0.md]
    gates: [check]
```

每个类型描述：

- `description`：可选，人类可读说明（`tasks workflow <类型>` 会展示）
- `deliverable`：`T`（任务）或 `D`（讨论）；缺省 `T`（兼容旧 overlay）
- `allow_code`：`true/false`；`deliverable: D` 时必须为 `false`
- `roles`：这类任务建议参与的角色链
- `artifacts`：任务目录应产出的文档
- `gates`：验收前应满足的门禁/产物

### 2. 需要自定义角色时声明 roles.yaml

```yaml
version: 1
roles:
  security-reviewer:
    card: prompts/security-reviewer.md
    description: 安全审查角色
    tools: read,grep
    base: custom
  pm:
    card: prompts/product-manager.md
    base: override
```

- 新 id = 自定义角色；内置 id + `base: override` = 覆盖卡片
- 自定义角色的启用/别名/模型仍写 `.nao-fleet/config.yaml` 的 `roles` 段
- `tools` 会映射到 pi 的 `--tools` 参数；不写则使用宿主默认工具集

### 3. 查看有效流程

```bash
.pi/nao-fleet.sh tasks workflow feat
```

输出该类型的描述、交付类型、是否允许改代码、角色链、必需产物和门禁；`tasks workflow --list` 列出全部类型（并标注 `[T]/[D]`）。`workflow.yaml` 不存在、类型不存在或引用未知角色会直接报错；`check` 会在 `load_manifest` 后校验 workflow 语义。

### 4. 任务执行时怎么用

当前 v0.51.0 里，workflow 是**声明式流程契约 + 查询 + hooks**，不是自动调度器：

1. PM 选一个任务类型，按 `tasks workflow <类型>` 查看角色/产物/门禁
2. 用 `tasks brief <T>` / `tasks memory <T>` 维护任务上下文
3. 按角色链派活；角色卡/模板/清单自动走 overlay resolver
4. 任务验收后 `tasks land <T>` 入队
5. `tasks land --next` 前执行 `hooks/task.beforeLand.sh`；失败即阻断
6. `tasks land --done <T>` 后执行 `hooks/task.afterLand.sh`
7. hook 结果写入 `.nao-fleet/local/hooks.log`

### 5. 当前边界

- workflow 目前**不会自动创建任务、不会自动拉起角色、不会自动执行门禁**
- hooks 首批只支持 `task.beforeLand` / `task.afterLand`，不替代 PM 验收、不执行 git merge；默认 60s 超时（`NAO_HOOK_TIMEOUT_SEC` 可调），日志记录耗时与 timeout
- workflow 语义校验已接入 `check`（角色存在、roles/artifacts/gates 齐备、description 非空）；尚未自动执行 roles/artifacts/gates
- overlay 只覆盖内容层，禁止覆盖 `$NAO_SKILLS/.agents/scripts/`、`$NAO_SKILLS/.agents/common/` 和宿主协议
