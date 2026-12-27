---
title: 角色与模型推荐搭配
description: 默认继承 pi 的默认模型；按角色配置模型的优先级、各角色能力画像与选型建议，以及常见坑。
---

# 角色与模型推荐搭配

NaoFleet 不自带、也不硬编码任何模型默认值。不配置模型时，所有角色都继承 pi 当前使用的默认模型；provider、认证和可用模型列表都由 pi 管理。开箱即用。

相关：[项目运行配置](/advanced/fleet-config) · [常见问题](/faq) · [拉队开工](/quickstart/fleet)。

## 默认策略

- 不配置模型 = 所有角色继承 pi 的默认模型，NaoFleet 拉起时不传 `--model`。
- NaoFleet 不写死模型或品牌默认值；模型 id 以 pi 实际展示的可用列表为准。
- provider、认证和模型列表归 pi 管，不归 NaoFleet 管。

## 按角色配置模型

### 写进项目配置

在仓库根的 `.nao-fleet/config.yaml` 里写：

```yaml
version: 1
roles:
  models:
    pm: <模型 id>
    qa: <模型 id>
```

- 键写角色 id（`pm` / `arch-designer` / `uiux-designer` / `rd-fe` / `rd-be` / `qa` / `rd-infra`，推荐）；写别名会被归一到角色 id。
- 没写的角色回退到下一层；不用每个角色都写。
- 文件随仓库提交，团队共享。

### 拉起时用命令行覆盖

```bash
.pi/nao-fleet.sh ensure --role-model pm=<模型 id> --role-model qa=<模型 id> pm qa
.pi/nao-fleet.sh ensure -m <模型 id> pm qa
```

- `--role-model <角色>=<模型>`：按角色指定，可重复；适合只给个别角色换模型。
- `-m <模型>`：本次拉起的全部目标角色都用这个模型。
- 机制包内路径等价：`bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" ensure ...`。

### 优先级

1. `--role-model`（按角色）
2. `-m`（本次全局）
3. `.nao-fleet/config.yaml` 的 `roles.models`
4. 包内 `roles.yaml` 的 `model`
5. pi 的默认模型（以上都没有时，不传 `--model`）

### 可选白名单 `NAO_MODEL_WHITELIST`

- 不设置（空）时不校验。
- 设置后是逗号分隔的模型名或通配模式（支持 `*` 等 glob）；每项首尾空白会去掉，空项忽略。
- `-m` 与 `--role-model` 在命令行解析阶段就校验；配置文件与 `roles.yaml` 里的模型由 `check` 校验。
- 它只是可选的校验闸，不是必需项。

### 拉起时怎么生效

解析出模型时，pi 的启动命令会追加 `--model <模型 id>`；解析不到就完全不传 `--model`，由 pi 用默认模型。

## 角色能力画像与推荐方向

下面只描述每个角色需要什么能力，不指定具体品牌或型号。到 pi 里实际可用的模型列表中，按同类能力挑一个，把模型 id 填进上面的配置或命令即可；你的 provider 可以是任意 pi 支持的 provider。

- **pm**：强推理、规划、长上下文、指令遵循；负责拆需求、派单、验收、抓遗漏与证据。
- **arch-designer**：系统设计、强推理、读代码需要长上下文。
- **uiux-designer**：审美判断 + 前端代码能力；provider 支持时，多模态/视觉理解更合适。
- **rd-fe / rd-be**：编码能力、工具调用、长上下文。
- **qa**：强推理偏挑错、严格指令遵循、证据化输出；可选与 RD 用不同模型，减少同一个模型带来的共同盲区（非硬性）。
- **rd-infra**：shell 与工具使用严谨、长上下文、低幻觉。

组合原则：

- 默认统一用同一个模型就够了。
- 资源有限时，优先给 PM、QA、arch-designer 配强推理模型。
- 想提高独立性，可选让 PM 与 QA 分用不同模型；这不是硬性要求。

## 踩坑与建议

- 模型 id 的写法以 pi 实际展示的可用列表为准；不同 provider 下同名模型的效果与配额可能不同。
- 共享仓库的 `.nao-fleet/config.yaml` 不要提交个人或供应商绑定的模型 id：成员 provider 不同时可能起不来。个人换模型优先用 CLI 覆盖，团队要统一再写进配置。
- 换模型后先验证 tool-calling、长上下文与指令遵循，可以先用小任务试跑。
- `NAO_MODEL_WHITELIST` 是可选校验，不设置就不校验，不必为了跑起来先配它。
- NaoFleet 不管理 provider 和密钥；这些属于 pi 的配置。
