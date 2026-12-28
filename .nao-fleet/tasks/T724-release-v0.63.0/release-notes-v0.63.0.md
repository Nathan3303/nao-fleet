# v0.63.0

- 版本：v0.63.0 · 发布日：2026-12-27 · 状态：已核验
- npm：`latest=0.63.0` · `dist.integrity = sha512-XgeGu43EM08AJ7odul91zetalKcn9Rx692UodoeGXn57aj/YMOneKtaYtq0ZsaEVsnYa9NRolEcd3p5BlnERjQ==`（与本地 tarball 逐字节一致 · 493459 字节）

## 本次更新

- **发布说明有正文体检了**：`workbench release prep` 新增「notes 用户正文核对」——发版说明的用户正文（本次更新 / 请留意）若混入内部文件名、路径、内部任务号或实现术语，会按行号提醒（不阻断，移入技术细节节即可；清零显示 ✅）。
- **验收评论有草稿了**：`workbench draft acceptance-comment <任务号>` 只读输出验收评论草稿：结论行二选一、逐条 AC 位、门禁数字、证据提交状态、归档行提示、`Closes` 编号与固定末句，复制后改结论即可。
- **门禁结果可机读了**：QA 报告支持标准「门禁结果」行（`- 门禁结果：check=0 · docs-build=0 · repro=0 · regression-test=0`，按任务 workflow 取适用项，不适用写 `na`）。`workbench acceptance` 优先按该行判门禁（0 通过、非 0 失败、未跑/未适用标未核），缺项或旧写法仍兼容；`acceptance --json` 新增门禁证据明细字段（旧字段不变，向后兼容）。
- **六类工作流的产物都有模板了**：新增 QA 报告、缺陷修复记录、复现记录模板；`tasks brief` 末尾新增「模板与门禁」段，直接列出当前任务必交产物、门禁与对应模板路径（未声明 workflow 时按旧口径提示）；相关检查表与文档已互链。
- **角色怎么选模型有参考页了**：文档站参考手册新增「角色与模型推荐搭配」——默认继承 pi 默认模型（机制不硬编码模型/品牌默认值）；按角色配置项目级模型、命令行覆盖、优先级与可选白名单；七个角色的能力画像与踩坑说明。
- **机制沉淀有了正式规程**：产品主线补「机制沉淀与自迭代闭环」（证据门槛、最小载体顺序、单一事实与可达性、退役合并、内外双循环边界）；新增规程并接入任务收尾自检与文档站技能页。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.62.0 → 0.63.0。
- `workbench` 全部是只读命令；`acceptance --json` 仅新增字段，既有字段与语义不变。
- 「门禁结果」标准行是新增推荐写法，旧的门禁数字写法仍兼容。
- 模型推荐页只是能力画像与配置说明，不绑定任何 provider 或品牌；实际模型 id 以你 pi 里显示/可用的为准，共享仓库配置不要提交个人绑定 id。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.63.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T718 发布说明正文体检 + draft acceptance-comment · T719/T720 产品重心、机制沉淀与自迭代闭环 + 机制沉淀规程 · T721 QA 门禁标准行与 acceptance 门禁可核解析 · T722 workflow 产物模板 + tasks brief 模板指针 · T723 角色与模型推荐页 · T724 产品基线同步 + 本发布。
- 实现要点：`workbench_notes_lint`（扫 notes 用户节内部痕迹，词表单源）；`workbench_draft_acceptance_comment`；`workbench_gates_line` canonical 行优先（`- 门禁结果：…`）+ 缺项回退启发式，`--json` 增 `gates_evidence`（status/value/source/file/line/raw）；模板 `templates/task/{qa-verify,fix-note,repro}.md.example`；`tasks_brief_render` 末尾增 `## 模板与门禁`；`functions.txt` 375；用例 81/94/95/62/74/06 有增补。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T718/T721/T722/T723、已发布版本与事实源指针更新（v0.63.0 核验后回填）。
- 文档同步：`apps/document/content/reference/workbench.md`、`reference/model-recommendations.md`、`advanced/05-task-runtime.md`、`advanced/fleet-config.md`、`README.md`、`docs/INSTALL.md`、`skills.md`（16 份按需规程）。
- 门禁：`check` rc=0（roles=7 · files=134）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
