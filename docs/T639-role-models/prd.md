# PRD · 按角色模型（P3 · pi-only）

- 任务：T639（Issue [#397](https://github.com/Nathan3303/nao-fleet/issues/397)）· 分支 `feat/639-role-models` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：pi 单宿主下，按角色指定模型：`roles.yaml` 默认、全局 `-m`、`--role-model` 覆盖；开工卡用表格留痕。
- **给谁**：PM 在开工时向用户确认每个角色的模型；用户可逐角色修改。
- **成功标准**：三层优先级可验证；非法角色 / 白名单不命中 fail loud；开工卡「角色派驻」表可读。
- **不做什么**：不接第二个 agent（P2 观察项）；不做项目级 roles overlay；`start` 仍不接受 `-m`。

## 一、问题证据

- 现状：`ensure -m` 是全局模型，所有目标共用；`roles.yaml` 无模型字段。
- 具体反例：PM 想让 `qa` 用便宜模型、`arch` 用强模型，只能分两次 `ensure`，且开工卡没有留痕位置。
- 一条反证：单角色 / 单模型时现有 `-m` 足够；本批只补「按角色」这一维。

## 二、目标指标

- 优先级：`--role-model` > 全局 `-m` > `roles.yaml` 的 `model` > 宿主默认（空）。
- 校验：`--role-model` 角色须存在；模型在白名单存在时须命中；`roles.yaml` 的模型由 `check` 校验。
- 留痕：开工卡新增可选 `## 角色派驻` 表（角色 / agent / model / 说明）。

## 三、范围 / 非范围

- **范围内**：`roles.yaml` 的 `model` 字段；CLI `--role-model <角色>=<模型>`；`ensure` 按目标解析；`check` 校验；模板/文档；用例 74。
- **非范围**：按角色选 agent —— 理由：P2 观察项，非 pi 宿主待验证。
- **非范围**：项目级 `roles.yaml` overlay —— 理由：配置分层属后续任务；当前用 `--role-model` 覆盖。
- **非范围**：`start` 接受 `-m` / `--role-model` —— 理由：`start` 固定只起 pm；需要时用 `ensure`。

## 四、用户场景

- **PM**：开工时输出「角色派驻」表，逐角色给默认模型与理由；用户改哪行就传对应的 `--role-model`。
- **RD**：`ensure` 命令与输出不变；只有需要时多一个按角色开关。
- **QA**：白名单与非法角色有用例；开工卡表格结构有静态断言。
- **三个月后回看**：`roles.yaml` 是包级默认，任务级差异在开工卡表里。

## 五、业务规则

- **agent 固定 pi**：`角色派驻` 表的 agent 只能写 pi；其他 agent 标「待验证」。
- **模型白名单**：`NAO_MODEL_WHITELIST` 存在时，`--role-model` 与 `roles.yaml.model` 都须命中；未设时不校验。
- **按角色覆盖可重复**：同一角色重复给 `--role-model` ⇒ 后者胜（与 CLI 习惯一致）。
- **不继承 PM 模型**：未给 `--role-model` / `-m` 且 `roles.yaml` 无 model ⇒ 不传 `--model`（宿主默认）。
- **开工卡可选段**：不改变 10 字段集；缺省时按 `roles.yaml` 与 `-m` 解析。

## 六、NFRs

- **零新依赖**：复用既有严格子集解析与白名单校验。
- **可回滚**：删字段/开关即可；无数据迁移。
- **零静默**：未知角色、白名单不命中、非法格式均 fail loud。
- **兼容**：既有 `-m` 与 `ensure` 调用逐字不变；旧开工卡仍有效（可选段）。

## 七、AC

### 主路径

- **AC1**：Given `roles.yaml` 给 `qa.model`，When `ensure qa`，Then 后端收到 `--model <该值>`。
- **AC2**：Given 同一角色，When `ensure -m global qa`，Then 后端收到 `--model global`（覆盖默认）。
- **AC3**：Given 同一角色，When `ensure -m global --role-model qa=role qa`，Then 后端收到 `--model role`。

### 负向闭环

- **AC4**：Given `--role-model nope=x`，When `ensure`，Then rc≠0 且点名未知角色，不拉起。
- **AC5**：Given `NAO_MODEL_WHITELIST=allowed` 且 `--role-model qa=bad`，When `ensure`，Then rc≠0 且点名白名单。

### 异常

- **AC6**：Given `--role-model` 缺 `=` 或空角色/空模型，When 解析，Then rc=2 + 用法指路。
- **AC7**：Given `roles.yaml.model` 不在白名单，When `check`，Then rc=1 并点名角色。

### 边界

- **AC8**：Given 无 `roles.yaml.model` / 无 `-m`，When `ensure`，Then 不传 `--model`（宿主默认）。
- **AC9**：Given 旧开工卡（仅 10 字段），When `check`，Then 仍通过（可选段不强制）。

### 设计一致性

- **AC10**：Given 模板与 §十一，When `grep`，Then 两处「角色派驻」表头逐字一致。
- **AC11**：Given `ensure -h`，When 读取，Then 列出 `--role-model`。

## 八、上线闭环

- **发布节奏**：MINOR（新增开关与配置字段）。
- **回滚**：回退字段与开关；既有调用不变。
- **台账 / 索引**：本目录 + `docs/tasks-state.md` + `docs/README.md`。

## 九、变更治理

- **谁定**：PM 定表与字段；RD 实现；QA 复核。
- **怎么改**：新增模型来源须同批改 `roles.yaml` 解析、`ensure` 解析、`check`、本文 §五。
- **ADR**：不需要 —— 决策在 `docs/T636-host-adapter/adr-host-adapter.md` D7 与本文；无新的架构取舍。
