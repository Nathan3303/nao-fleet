---
name: nao-fleet-customize
description: 当用户用自然语言要求新增或修改 NaoFleet 的 workflow、角色、角色覆盖、模板/清单/技能、项目配置、联动仓清单或 hooks 时加载：先澄清并给出变更草案，经用户确认后写入 .nao-fleet/config.yaml、.nao-fleet/collaborations.yaml 或 overlay，再运行 check 校验并汇报。
---

# NaoFleet 配置操作（PM 专用）

用户不应为了改舰队去背 YAML 字段。用户负责说「舰队要怎么运转」，PM 负责把意图翻译成配置、校验并汇报。

## 适用范围

| 用户意图 | 写入位置 |
| --- | --- |
| 改角色子集 / 别名 / 模型 / start 档案 / 超时 / worktree 配置 | `.nao-fleet/config.yaml` |
| 新增 / 修改 / 删除联动仓（关联仓）清单 | `.nao-fleet/collaborations.yaml` |
| 新增或覆盖角色、限制角色 tools | `.nao-fleet/overlay/roles.yaml` + `overlay/prompts/<角色>.md` |
| 新增 / 覆盖 workflow 类型 | `.nao-fleet/overlay/workflow.yaml` |
| 覆盖角色卡 / 清单 / 模板 / 技能 | `.nao-fleet/overlay/{prompts,checklists,templates,skills}/` |
| 任务类型、产物、门禁约束 | `.nao-fleet/overlay/workflow.yaml` |
| 落地前后 hook（可执行脚本） | **交 rd-infra**；PM 只写需求/验收并确认草案 |

禁止直接改：`.agents/scripts/`、`.agents/common/`、`.agents/hosts/`、`.github/`、任何宿主协议/安全策略/核心不变量。需要改这些时按需求/任务派给对应角色，不当作普通配置覆盖。

## 固定流程

1. **识别层**：先读现有 `.nao-fleet/config.yaml`、`overlay/`、内置 workflow 与相关文档，确认用户要改哪一层；不要把 workflow 需求误写成角色覆盖。
2. **最少澄清**：只问决定配置结果的缺口。
   - workflow：类型名、交付 T/D、`allow_code`、角色、产物、门禁、是否覆盖内置
   - 角色：id、`base: custom|override`、卡片路径、description、`tools`、是否需要 `roles.enabled/models/aliases`
   - 配置：具体键、作用范围、是否影响已有常驻会话
   - 若用户已说清，直接起草，不重复追问。
3. **草案先行**：写入前给用户看：
   - 将新增/修改/删除哪些文件
   - 关键 YAML/卡片内容或 diff
   - 是否覆盖已有 overlay
   - 将运行的校验命令
4. **用户确认后才写入**：用户没有确认、或要求只是讨论/评估时，只产出草案，不碰文件。已存在同名 overlay 必须展示 diff 并明确覆盖关系。
5. **写入并校验**：
   ```bash
   bash .pi/nao-fleet.sh check
   bash .pi/nao-fleet.sh tasks workflow --validate
   bash .pi/nao-fleet.sh tasks workflow --list
   bash .pi/nao-fleet.sh tasks workflow <类型>
   ```
   `check` 或 `tasks workflow --validate` 非 0 时修复或回滚，不能把坏配置留给用户；`--validate` 的 `⚠` 未知 gate 为 warn-only（不改 rc），确认拼写或改用已知 gate 后再汇报。
6. **汇报**：列出改动文件、新增/覆盖/删除、`check` 结果、验证方式、是否需要提交；涉及可执行 hook 时明确说明已交 rd-infra 或仍待实现。

## 联动仓配置场景

用户说「把 `../api` / `../web` 加为联动仓，代号 `api` / `web`」这类需求时，按固定流程写 `.nao-fleet/collaborations.yaml`（仓库根，不是机制包内）：

1. **识别并核对事实**：读现有 `.nao-fleet/collaborations.yaml`（没有则新建；若只有旧 `.agents/fleet.yaml`，草案里一并提议迁移到新路径）。核对每个路径存在且是目录（相对仓库根或绝对路径）；核对代号必填、不重复、不为 `main`、≤16 且匹配 `^[a-z0-9][a-z0-9_-]*$`；`default_branch` 可选（默认 `main`，写则须是合法分支名）；可选 `description` 只作人读说明。
2. **给草案**：展示将写入/修改的完整 YAML（含 `version: 1` 与现有 `repos` 条目，不能丢掉未提到的仓），标出新增/修改/删除的字段。**不得静默添加默认仓**。
3. **用户确认后才写入**：路径不存在、代号非法或字段未知时先报错并给修法，不写坏文件。写入文件只限 `.nao-fleet/collaborations.yaml`（旧 `.agents/fleet.yaml` 迁移时删除旧文件也须在草案中明示）。
4. **校验并汇报**：运行 `bash .pi/nao-fleet.sh check`（非 0 先修复或回滚），汇报改动内容与校验结果。

最小结构：

```yaml
version: 1
repos:
  - code: api
    path: ../api
    description: 可选人读说明
    default_branch: main
  - code: web
    path: ../web
```

顶层只接受 `version`（省略默认 1，仅接受 1）与 `repos`（必填非空列表；旧 `slug:` 仅弃用兼容）；`repos` 每项只接受 `code`、`path`、`description`、`default_branch`，未知键会 fail loud。

## 配置速查

最小 workflow（`overlay/workflow.yaml`）：

```yaml
version: 1
types:
  security-review:
    description: 安全审查后实现
    deliverable: T
    allow_code: true
    roles: [pm, arch-designer, rd-be, qa]
    artifacts: [kickoff.md, security-review.md, qa-verify.md]
    gates: [security-review.md, qa-verify.md]
```

最小角色（`overlay/roles.yaml`）：

```yaml
version: 1
roles:
  data-reviewer:
    card: prompts/data-reviewer.md
    description: 只读数据审查
    base: custom
    tools: read,grep
```

`iteration` 类 workflow 必须 `deliverable: D`、`allow_code: false`，只产出讨论文档，不写代码。`tools` 会映射到 pi `--tools`；不写表示宿主默认工具集。

## 红线

- 不猜测 schema；先读现有配置/内置 workflow/文档与 `.nao-fleet/collaborations.yaml`。
- 不静默覆盖已有 overlay 或配置；必须展示 diff 并获得确认。
- 不写可执行脚本/hook；不绕过 `check`，不把 `check` 改成通过后再报完成。
- 不把配置操作包装成代码实现任务；若改动必须跨出 `.nao-fleet/` 配置面，按任务流程派发。
- 联动仓配置只写 `.nao-fleet/collaborations.yaml`；不得静默添加默认仓，未确认不落盘。
