---
title: 项目运行配置
description: 用 .nao-fleet/config.yaml 定义本项目的角色子集、别名、模型、start 档案、就绪超时与台账路径。
---

# 项目运行配置

`nao-fleet` 的默认行为可以不改。想让舰队按**本项目**的方式跑，在仓库根写：

```text
.nao-fleet/config.yaml
```

这份文件随仓库提交，团队 clone 后行为一致；不写 = 与默认完全相同。它不替代 `.pi/settings.json`（版本 pin）、`.nao-fleet/collaborations.yaml`（联动仓清单）或 `AGENTS.md`（项目约定）。

## 一个例子

```yaml
version: 1
host: pi

roles:
  enabled: [pm, rd-be, qa]
  aliases:
    be: rd-be
  models:
    # 可选覆盖示例：给 pm 指定模型会覆盖 pi 默认，它不是 pm 的包内默认
    pm: deepseek-v4.1-flash

layout:
  start: [pm, rd-be]

runtime:
  ready_timeout_ms: 20000

docs:
  # 默认台账即 .nao-fleet/task-idx.md；旧仓迁移前才用 legacy 的 docs/tasks-state.md
  tasks_state: .nao-fleet/task-idx.md

worktree:
  setup: npm ci
  shared_dirs: [node_modules, data]
  include: [.env]

release:
  kind: auto

feedback:
  source_repo: owner/repo
```

## 字段

- `roles.enabled`：本项目的常驻角色子集；不写 = 全部 7 个。`ensure` 未启用角色会直接报错，不静默过滤。
- `roles.aliases`：额外别名，不能与现有角色/别名冲突。
- `roles.models`：按角色覆盖默认模型；包内 `roles.yaml` 的默认组合就是推荐组合——`qa` / `rd-fe` / `uiux-designer` 分别用 `deepseek-v4.1-flash` / `glm-5.3-flash` / `qwen3.8-flash`，其余角色继承 pi 默认。这里写同角色会覆盖它们，也可以给其它角色指定模型；示例里的 `pm` 只是可选覆盖示例，不是 `pm` 的包内默认。优先级仍是 `--role-model` > `-m` > 本文件 > `roles.yaml` 默认 > pi 默认。各角色能力画像、配置方式与踩坑见[角色与模型推荐搭配](/reference/model-recommendations)。
- `layout.start`：`start` 拉起的角色集；不写 = `[pm]`，且必须是已启用角色。
- `runtime.ready_timeout_ms`：宿主就绪等待上限（1000–600000）；环境变量优先。
- `docs.tasks_state`：任务台账路径，默认 `.nao-fleet/task-idx.md`（旧仓兼容 legacy 的 `docs/tasks-state.md`，仅在旧仓未迁移时使用）；环境变量优先。
- `worktree.setup`：创建 worktree 后 `nao-worktree.sh setup <T>` 执行的命令（在 worktree 内）。
- `worktree.shared_dirs`：从主仓软链进 worktree 的目录列表。
- `worktree.include`：从主仓复制进 worktree 的文件列表（仅目标不存在时复制）。
- `release.kind`：发布形态，`auto`（默认，按仓根 `package.json` 自动判断 npm 或 tag）/ `npm` / `tag` / `none` / `custom`；非法值会在加载配置时点名文件与行报错。
- `release.verify`：`kind: custom` 时发布的核验命令；缺失时 `workbench release verify` 返回 rc=2 标「未核」。
- `feedback.source_repo`：机制反馈源仓，格式 `owner/repo`（非空、恰一个 `/`、两侧仅 `[A-Za-z0-9_.-]`、无空格）；不写 = 默认 `Nathan3303/nao-fleet`。供 `workbench draft feedback` 的去重命令与提交示例使用；加载配置时校验格式，空值/多斜杠/空格/非法字符会 `文件:行: 原因` fail loud（rc=1，与其它配置校验一致），`check` 同样报错。

## 发布形态示例（按你的仓库选一种）

```yaml
# npm 发布包（默认 auto 命中；也可显式写 npm）
release:
  kind: npm
```

```yaml
# 只打 tag / GitHub Release 的项目
release:
  kind: tag
```

```yaml
# 部署类项目：发布后跑自己的核验命令（rc=0 通过，非 0 不通过）
release:
  kind: custom
  verify: "curl -fsS https://example.com/health"
```

没有发布环节的项目写 `kind: none`（`workbench release verify` 输出「不适用」并返回 0）。发布前后分别用
`bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench release prep <任务号>` 与
`... workbench release verify <版本号>` 核对；两者只读，不会替你 publish、打 tag 或建 Release。

## 优先级

```
CLI 参数 > 环境变量 > .nao-fleet/config.yaml > 包内默认
```

所以临时排障可以照旧：

```bash
NAO_HERDR_READY_TIMEOUT_MS=30000 .pi/nao-fleet.sh ensure rd-be
```

## 校验与查看

- 配置在**拉起任何会话之前**解析；未知键、Tab、越界值、别名冲突、未启用角色都会 `文件:行: 原因` 报错。
- `check -v` 会显示一行生效摘要，例如：`config.yaml（.nao-fleet/config.yaml）：host=pi · roles=3/7 · start=pm,rd-be`。
- 配置文件只在**调用方仓根**读取；不向上查找，也不读联动仓自己的配置。

## 不放在这里的东西

- 角色卡正文、checklist、PRD 模板 —— 属于内容层，放到 `.nao-fleet/overlay/`（见 [任务目录 .nao-fleet](/advanced/nao-fleet)）。
- 门禁档位（strict/light）—— 单独设计，不能关掉回执、验收、台账。
- 版本 pin —— 仍在 `.pi/settings.json`。
