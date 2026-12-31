# v0.67.0

- 版本：v0.67.0 · 发布日：2026-12-31 · 状态：已核验
- npm：`latest=0.67.0` · `dist.integrity = sha512-Hew5x6cDBpf1QjkQXp1FY9qQWT3UcMXO0Tp9j4b88n81aA9+CvtMHfOcrsQBRmG+Uc7igP/hrO19KFp4wCUBzQ==`（与本地 tarball 逐字节一致 · 516632 字节）

## 本次更新

- **角色卡内核更统一、更通用了**：新增一份所有角色共用的「协作内核」（上下文与优先级、Taste 用法、对话/派单双模式、输入/输出与升级信封、信任边界与降级），7 张角色卡都以常驻指针接入，不再各自重复；前端、后端、架构角色卡去掉写死的 Vue/Golang/DDD/99.99% 等默认预设，改为「项目现有技术栈、架构与约定优先，技能只作默认参考」；每张卡补充了具体「常见反模式」，并做了瘦身。7 张角色卡版本已递增并广播。
- **机制沉淀与复盘有了固定做法**：同类问题重复出现或被反复纠正时，优先走「结构修复阶梯」（架构/类型约束 → 检查/断言 → 测试 → 文档最后），并要求新增检查先在真实历史错误上证明会红；任务收尾/复盘按「采纳 / 驳回 / 待办」提炼教训，未经用户或 PM 批准不直接改动已有规程与技能。
- **验证与评审要求更硬**：强调对真实产物验证（跑起来、读实际值、看 diff），自报、编译通过、缓存等代理指标不算；修 bug 有便宜测试路径时先写会失败的测试再修，不便宜不硬造；重构先固定行为契约并做等价证明、读者负担不降就回退；评审补「影响面不止 diff」与对抗式复核（只保留被运行或测试证明的发现）。
- **上下文纪律与减法**：新增上下文预算约定（大输出、长文件、重复读取、大范围并行交给子代理或摘要，主线程保留结论与指针）；工程默认补「先减后加、最小改动」与「降低读者负载」；新增面向 agent 的文本审计方法（`no-prose` 轻量法，本轮只出只读统计报告、不做全仓清理）。
- **默认角色模型随包下发**：`qa` → `deepseek-v4.1-flash`、`rd-fe` → `glm-5.3-flash`、`uiux-designer` → `qwen3.8-flash`（OpenCode Go 订阅的中低端档）；其余角色继续继承 pi 默认模型。模型推荐页、项目配置文档、FAQ、README、安装说明已同步。
- **文档与讨论**：文档站维护/运行/模型页面同步；`model-recommendations` 默认策略改为「包内默认 + 可覆盖」；内部设计讨论记录已归档。

## ⚠️ 请留意

- **行为变更（MINOR）**：`qa` / `rd-fe` / `uiux-designer` 现在默认会带上述模型 id 启动。如果你的 provider 没有这些模型，请在项目运行配置的 `roles.models`（或命令行 `--role-model` / `-m`）覆盖为你的可用模型，否则拉起可能失败；其它角色仍继承 pi 默认模型；优先级仍为 `--role-model` > `-m` > 项目配置 > 包内默认 > pi 默认。
- 7 张角色卡版本递增（内核/栈解耦/反模式/瘦身），已按纪律广播；Taste、工作台、任务台账等既有行为不变。
- `no-prose` 文本审计本轮只出只读统计报告，未清理现有文档。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.67.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T736 角色卡内核优化 · T737 记录 D5 pstack 调研 · T738 记录 D6 Pi 压缩调研 · T739–T741 D5 落地 A/B/C（机制沉淀与复盘、验证与评审证据、上下文/减法/no-prose 只读审计）· T742 包内默认角色模型下发与文档站同步 · T743 产品基线同步 + 本发布。
- 实现要点：新增 `.agents/common/role-kernel.md`（7 卡常驻指针接入；card version pm57/arch19/qa22/rd-fe20/rd-be19/uiux11/rd-infra13，updated 2026-12-30）；`.agents/roles.yaml` 默认 model（qa=deepseek-v4.1-flash、rd-fe=glm-5.3-flash、uiux-designer=qwen3.8-flash）；`mechanism-evolution.md` 结构修复阶梯/复盘提炼/no-prose 轻量法；`output-format.md` 上下文预算；`engineering-defaults.md` 先减后加/降低读者负载；`checklists/qa.md`、`pm.md`、`architecture-designer.md`、`skills/test-design.md`、`nao-fleet-workflow/SKILL.md`、`github-flow.md`、`templates/task/fix-note.md.example`；文档站 `reference/model-recommendations.md`、`advanced/fleet-config.md`、`faq.md`、`advanced/08-maintenance.md`、`05-task-runtime.md`；D5/D6 讨论（`.nao-fleet/discussions/D5-pstack-skills/`、`D6-pi-compaction/`）；`files=139`、`functions=384`、注册用例 87（含 97 CRLF、98 Taste）；`tests/t4/cases/61` 增 T736–T741 断言与变异；`no-prose-audit.md` 只读统计（139 文件/1,389,288 字节；agent-facing md+example 94/527,742）。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T736–T742（角色卡内核/栈解耦/反模式；机制沉淀与复盘；验证与评审证据；上下文与减法/no-prose 只读审计；包内默认角色模型）；已发布版本与事实源指针更新（v0.67.0 核验后回填）。
- 文档同步：`apps/document/content/reference/model-recommendations.md`、`advanced/fleet-config.md`、`faq.md`、`advanced/08-maintenance.md`、`advanced/05-task-runtime.md`、`README.md`、`docs/INSTALL.md`。
- 门禁：`check` rc=0（roles=7 · files=139）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（87 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
