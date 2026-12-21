# PRD · 配置迁入 `.nao-fleet/config.yaml`（T648）

- 任务：T648（Issue [#423](https://github.com/Nathan3303/nao-fleet/issues/423)）· 分支 `feat/648-config-path` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：配置规范路径改为 `.nao-fleet/config.yaml`；旧 `.agents/fleet.config.yaml` 兼容读取。
- **成功标准**：新路径生效；旧路径可读并提示弃用；双路径新优先；`init` 生成新文件。
- **不做什么**：不改字段/优先级；不迁移任务文档；不新增配置项。

## 一、问题证据

- `.agents/fleet.config.yaml` 与 roles/hosts/prompts/skills 混住；下游 `.agents` 可能只是 shim。
- `init` 只生成 `.nao-fleet` 骨架，不生成配置；文档/模板全指旧路径。

## 二、目标指标

- 读取顺序：`.nao-fleet/config.yaml` > `.agents/fleet.config.yaml`（弃用）。
- 两者并存：新优先 + `check` warn；不双写。
- `init` 生成 `.nao-fleet/config.yaml`（已存在不覆盖）。
- 模板：`.agents/templates/nao-fleet/config.yaml.example`。
- `check -v` 摘要显示配置文件名。

## 三、范围 / 非范围

- **范围内**：路径、兼容、init、模板、文档、用例 78。
- **非范围**：字段/优先级变更；配置迁移工具（旧文件保留即可）。
- **非范围**：`.agents/fleet.yaml`（联动仓 manifest）不改。

## 四、用户场景

- **新项目**：`init` 后 `.nao-fleet/config.yaml` 直接可改。
- **老项目**：旧 `.agents/fleet.config.yaml` 继续生效，看到弃用提示后自行移动。
- **团队**：配置与任务文档同目录，clone 即同款。

## 五、业务规则

- **新路径优先**：`.nao-fleet/config.yaml` 存在时忽略旧路径，并 warn。
- **旧路径兼容**：只在新路径不存在时读取；仍按原优先级。
- **不覆盖**：init 不覆盖已有 config.yaml。
- **不双写**：同一配置不得同时维护两份。

## 六、NFRs

- 零网络；只改路径与模板。
- 无配置文件 ⇒ 行为不变。
- 旧路径提示只 warn，不改 rc。

## 七、AC

### 主路径

- **AC1**：Given `.nao-fleet/config.yaml`，When load，Then 生效。
- **AC2**：Given 旧路径，When load，Then 生效 + 弃用提示。
- **AC3**：Given init，When 运行，Then 生成 `.nao-fleet/config.yaml`。
- **AC4**：Given check -v，When 有配置，Then 摘要显示文件名。

### 负向闭环

- **AC5**：Given 双路径，When load，Then 新路径生效 + warn。
- **AC6**：Given init 已有 config.yaml，When 运行，Then 不覆盖。

### 异常

- **AC7**：Given 新路径非法，When load，Then fail loud（不回退旧路径）。
- **AC8**：Given 旧路径非法且新路径不存在，When load，Then fail loud。

### 边界

- **AC9**：Given 无配置，When load，Then 默认。
- **AC10**：Given `.nao-fleet/local/`，When git status，Then 不出现。

### 设计一致性

- **AC11**：Given `check`，When 跑，Then rc=0 且计数不变。
- **AC12**：Given `cases/78`，When 跑，Then 覆盖双路径/init/摘要。

## 八、上线闭环

- **发布节奏**：MINOR（路径变更 + 兼容）。
- **回滚**：删除新文件即回旧路径；或 revert。
- **台账 / 索引**：`.nao-fleet/task-idx.md` + 本目录。

## 九、变更治理

- **谁定**：PM 定路径/兼容；RD 实现；QA 复核。
- **怎么改**：配置字段仍按 T644 PRD；位置变更只改本单。
- **ADR**：不需要。
