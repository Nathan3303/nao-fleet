# v0.64.0

- 版本：v0.64.0 · 发布日：2026-12-28 · 状态：已核验
- npm：`latest=0.64.0` · `dist.integrity = sha512-fL+l6tBalvgPtnhajPJlo6WmbCZHRZakzEldJDD6B3ugTwIpza2doustcja8GhQfV/0kFE9d/Bp2Sn3QJgUi+A==`（与本地 tarball 逐字节一致 · 497352 字节）

## 本次更新

- **返工与阻塞升级有章可循了**：把「QA 不放行 → RD 修复 → QA 复验」循环和「worker → PM → 用户」阻塞升级制度化——新增返工通知、返工回执、复验回执、阻塞升级四类沟通模板，以及缺陷台账模板（缺陷编号、严重级别、状态流转、复验证据）；PM 操作、任务完成规程与各角色检查表只补指针，文档站「日常协作规则」同步说明。同任务分支修复、超范围另立任务、跨仓/不可逆动作必须用户确认等边界写清。
- **自定义工作流写错不再静默**：
  - 新增 `tasks workflow --validate`：校验内置与项目 overlay 的任务类型定义——合法时通过；结构错误（缺字段、未知角色、非法交付类型、重复任务类型/产物/门禁等）列出原因并失败退出；未知门禁名称给出警告（不阻断）。
  - `check` 增未知门禁的提示行（只提醒，不计失败、不影响通过）；`tasks workflow <类型>` 输出不变。
  - 已知门禁名称与验收工具同源（验收/构建/复现/回归测试/讨论三门槛等），artifacts 仍允许自定义文件名；文档站「项目 Overlay 与自定义 workflow」补「校验与常见错误」，自定义技能写入后建议先跑校验。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.63.0 → 0.64.0。
- 校验全部只读；未知门禁只是警告（验收时该项仍会标「未核（人工）」，不会自动当通过）。
- 既有六类内置流程与既有 `tasks workflow <类型>` 行为不受影响。
- 返工/升级模板与缺陷台账是约定与模板：不改变既有回执格式（`done(lite)` / `done(full)`），只是补上返工与升级场景的标准写法。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.64.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T725 返工循环、缺陷台账与阻塞升级协议 · T726 自定义/overlay workflow 契约校验与 `tasks workflow --validate` · T727 产品基线同步 + 本发布。
- 实现要点：`comm-templates.md` 四类模板 + `templates/task/defects.md.example`；`overlay_validate_workflow` 增重复 artifact/gate 报错、未知 gate warn-only、已知 gate 词表单源；`tasks workflow --validate`（合法/警告 rc=0、结构错 rc=1、用法错 rc=2）；`check` warn-only 摘要 + `-v` 明细；`functions.txt` 377；`files=135`；用例 88 扩至 83 PASS、06 golden 同步。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T725/T726（协作协议、workflow 校验）、已发布版本与事实源指针更新（v0.64.0 核验后回填）。
- 文档同步：`apps/document/content/basics/04-collab.md`、`advanced/overlay.md`、`advanced/06-customization.md`、`README.md`、`docs/INSTALL.md`、`nao-fleet-customize` 技能、`help.sh`。
- 门禁：`check` rc=0（roles=7 · files=135）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
