# PRD · v1 设计验收闭环（截图证据 / 自检循环 / 独立视觉评审 / PM 门）

- 任务：**T753**（Issue [#623](https://github.com/Nathan3303/nao-fleet/issues/623)）· 分支 `feat/623-t753-uiux-acceptance-v1` · 类型：feat
- 状态：已定稿 · 更新：2027-01-01 · Owner：PM
- 来源：用户 2027-01-01 确认 D8 建议「按你建议来」：T753 + T754 立即做，T755/T756 后置；UIUX 默认模型保持 `qwen3.8-flash` 观察

## TL;DR

- **做什么**：把 D8 的多角色视觉验收闭环落成规程/模板/检查表（不改运行时/CLI/脚本/角色卡）：
  1. **放开绝对禁令**：`skills/test-design.md` 与 `checklists/qa.md` 不再写“本仓不做浏览器自动化/截图 diff”；改为：允许/鼓励用项目已有 Playwright 或 `webapp-testing` 无头截图作为自检与独立评审证据；像素/token diff 仅用于 baseline/参考回归，**不作为审美唯一裁判**；无浏览器/无截图能力按 BR4 降级，明确标「未验证实际视觉/未核」，不得假通过。
  2. **`skills/design-loop.md`**：保留 R1–R6 / S1–S5 / CP1–CP3 / 灰模 / 参考→概念 / 九遍；强化 S4「实现后截图自检循环」：截图矩阵（屏幕 × 状态：空/加载/错误/成功 + hover/focus/disabled × 视口 320/375/768/1280 或项目断点 × 主题亮/暗如适用）、对照设计契约自检、**最多 3 轮**截图→修复→重截、超限停下来列剩余差异且不得写“通过”、无浏览器降级标未核；强化 S5 外视评审材料信封加入截图矩阵/基线/未核项；把 D8 rubric 写进验收入口：硬阻断项 + 质量维度（层级焦点/排版/间距对齐/一致性与系统/响应式/内容文案/品牌特征与反默认/状态与无障碍）+ 问题格式（位置 + 证据 + 严重度提级 + 可执行修复）PASS/REJECT 规则；保留原四判据并衔接。
  3. **`skills/uiux-design.md`**：增加/明确 **compact design plan**（4–6 个命名色、字体角色与字阶、布局概念、设计原则、signature/富集点 + 参考→概念 + 防默认风格复核：Anthropic frontend-design 反模板提示，不新增外部依赖/文本逐字复制）；将 §项目/偏好口径升级为 **Design Baseline / design-preferences**（项目 tokens/组件/UX Playbook/关键屏已验收截图/选择·拒绝·例外；用户异步抽检更新；不复制多份）；报告 ≤80 行与 9 项骨架保持。
  4. **检查表/门**：`checklists/uiux-designer.md`（交付设计基线/compact plan/视觉契约/独立外视评审口径/登记偏好/用户异步抽检）；`checklists/rd-fe.md`（实现后截图矩阵自检≤3轮/证据落任务目录/不写通过/无浏览器降级/前端风格与 tokens）；`checklists/qa.md`（移除禁令；硬阻断与 rubric 检查、截图矩阵完整性、无证据/无看图=未核、用户验收清单并行）；`checklists/pm.md`（UI 呈现类验收/合并证据门：design.md + 视觉证据模板 + 独立视觉评审 PASS + QA 硬检查 + 用户清单/异步抽检；缺证据/未关 Critical·Major=打回；冲突保守/第三方；不要求用户每次在场）。
  5. **模板**：新增 `.agents/templates/task/visual-evidence.md.example`（视觉证据：任务/设计契约/截图矩阵逐屏-状态-视口-主题-路径/自检轮次与剩余差异/独立外视评审结论与缺陷清单/QA 硬阻断与用户异步抽检/未核项），`.agents/templates/README.md` 增索引；`skills/github-flow.md` 或 `templates/task/qa-verify.md.example` 补 UI 任务 PR/验收的「视觉证据」块要求（二选一或两者，最小不重复；PRD 允许按现状最小补齐）；可把 `qa-verify`/`user-acceptance` 指针指向 visual-evidence 模板。
  6. **D8 同步**：`.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md` status `open`→`decided`、`promoted-to：T753–T754`、追加 2027-01-01 用户确认 T753+T754 立即做/T755/T756 后置、UIUX 模型保持 qwen 观察；`task-idx` D8 行改 decided；保留 acceptance D8 必需节/词（`workbench acceptance D8` rc=0）。
  7. **测试/计数**：新增 1 个 `.agents` 模板文件 → files 144→**145**；同步 `tests/t4/cases/06-contract-guards.sh` CHECK_GOLD_LINE（+注释 T753 +1）与全 tests 硬编码 144；`tests/t4/cases/61-rule-carriers.sh` 加 T753 静态断言与 ≥2 组变异（如恢复“本仓不做浏览器自动化/截图 diff”禁令必红；删 S4 max 3 轮/截图矩阵/rubric/PM 证据门/visual-evidence 模板必红；D8 decided/promoted 或 template 缺失必红）；例数 87/functions 384 不变；不新增用例编号。
- **给谁**：NaoFleet 的 UIUX / RD-FE / QA / PM 与下游项目；UI 呈现类任务交付/验收者。
- **成功标准**：全部 AC PASS；`check` rc=0（files=145）· `check:agents` rc=0 · `workbench acceptance D8` rc=0 · case 06/61/98/42/74 等触及 PASS；无越界；T754 后接文档站指南；不发布。
- **不做什么**：不改运行时脚本/CLI/配置/workflow 类型/角色卡（不 bump version）/角色模型（UIUX 保持 qwen3.8-flash）；不做 D8 T-UIUX-3 工具化脚本或 T-UIUX-4 模型切换；不改 docs 站内容（归 T754）；不改 product.md/package/版本；不发布；不新增依赖；不逐字复制外部文本/不引入外部许可内容。

## 五、业务规则

- **截图是证据，不是审美裁判**：允许并鼓励无头截图（Playwright、`webapp-testing`、项目现有工具）与可选像素/token diff 作为自检/基线/参考回归；审美/层级/品牌匹配仍由独立视觉评审 rubric + 用户异步抽检判断；模型/独立评审不得把“自报/代码通过/无截图”当视觉 PASS；无截图/无看图能力时写「未验证实际视觉」+ 数值/结构判据，不判通过（BR4 降级口径保留，不阻塞环境限制但须显式未核）。
- **截图矩阵最低集**：关键屏 × 状态（空/加载/错误/成功 + hover/focus/disabled 如适用）× 视口（320/375/768/1280 或项目断点清单）× 主题（亮/暗如适用）；截图落任务目录 `visual/`（或项目约定路径，记录在视觉证据模板）；大文件可不入 git，但证据路径/附件须可访问；具体可执行/可降级（无浏览器）写清。
- **自检循环退出条件**：RD-FE 实现后最多 3 轮「截图→对照设计契约/tokens/断点/状态→修复→重截」；到上限仍有差异 ⇒ 停止并列出剩余差异与影响，回执/证据写未解决，不得宣称通过；功能/逻辑/AC 问题回 RD/PM，不得用视觉评审盖过。
- **独立视觉评审（沿用/强化 CP3）**：无上下文新会话（最好与作者/实现者不同模型家族），只看材料信封：路由/启动、视口清单、AC、design.md、截图矩阵/基线、禁改区；不给作者解释/结论；无图 => 只能数值/结构评审并写未验证实际视觉；必须输出问题格式（位置/证据/严重度/可执行修复）与 PASS/REJECT（REJECT 带 AC/可执行修改项）；只给信号不改稿不写代码。
- **硬阻断 vs 质量维度**：硬阻断 = AC/逻辑失败、遮挡/溢出/截断、主操作缺失/竞争、对比度不足、键盘/focus 不可达、关键状态缺失、目标视口崩坏、tokens/设计系统硬违规、无截图证据；质量维度 = 层级焦点（2秒/5秒/眯眼/灰度）、排版可读性、间距对齐节奏、一致性与系统、响应式、内容文案、品牌特征与反默认（换名测试）、状态/无障碍；锚点评分/通过门槛写进 rubric；无证据不 PASS；具体文案由 rd-infra 按 D8/PRD 落成清晰 checklist/表格（模板中可表格，用户-facing 文档不作为本次范围）。
- **PM 验收门**：UI 呈现类任务合并前必须核：design.md（设计契约）✅、visual-evidence（截图矩阵/自检轮次/未核项）✅、独立视觉评审 PASS/无未关 Critical·Major ✅、QA 硬检查与用户验收清单（或异步抽检安排）✅；缺视觉证据/未核项无理由不得按“已完成”验收；评审冲突保守打回或第三方独立复核；不要求用户每次在场（用户异步抽检/例外裁决；高风险新视觉方向才走 ask-me/CP1/CP2）。
- **D8 记录**：notes 头改 decided/promoted-to T753–T754；追加用户 2027-01-01 确认「按建议做 T753+T754，T755/T756 后置」；保留未决（v2 工具化/模型观察/试点范围/用户抽检频率等）。
- **来源与边界**：Anthropic frontend-design/Design2Code/DesignBench/Callstack/评审 rubric 来自 D8 research；本单只改写思想进现有规程/检查表/模板，不复制外部原文、不引入外部代码/依赖；pstack/许可若引用已有署名保留；本轮无新来源文本直接复制。

## 七、AC

验证接缝：`check` / `check:agents` / `workbench acceptance D8` / t4 case 06、61、98、42、74 / 文档 build·links（不改 docs 内容，若测试触及按实际）。

### 主路径

- **AC1**：`skills/test-design.md` 与 `checklists/qa.md` 绝对禁令「本仓不做浏览器自动化 / 截图 diff」已移除/改写为 D8 口径（允许无头截图证据；diff 仅基线/参考不作审美唯一裁判；无浏览器 BR4 降级未核；用户清单保留）；`design-loop.md` 含 S4 截图自检循环≤3 轮（超限列剩余差异不得写通过）+ 截图矩阵（屏幕×状态×视口×主题）+ S5 外视材料含截图/基线 + rubric 硬阻断/质量维度/问题格式/PASS-REJECT + 保留原四判据/R1–R6/CP1–CP3；`uiux-design.md` 含 compact design plan/防默认复核 + Design Baseline/design-preferences 口径；报告 ≤80 行与 9 项保留。
- **AC2**：`checklists/uiux-designer.md` / `rd-fe.md` / `qa.md` / `pm.md` 均含各自 D8 验收职责（设计基线/compact plan、自检循环≤3轮/截图证据、硬阻断/rubric/矩阵完整性/未核、PM 证据门/冲突保守/用户异步抽检）；无绝对禁令残留；`skills/github-flow.md` 或 `qa-verify.md.example` 至少一处明确 UI 任务 PR/验收「视觉证据」块（不双写重复，单源优先）。
- **AC3**：新增 `.agents/templates/task/visual-evidence.md.example`（含截图矩阵/自检轮次剩余差异/外视评审/QA 检查/未核项/用户异步抽检字段）并登记 `.agents/templates/README.md`；D8 notes status=decided、promoted-to=T753–T754、追加用户确认；`task-idx` D8 行 decided；`workbench acceptance D8` rc=0（notes/research ✅、三门 ✅、缺产物 0）。

### 异常/负向

- **AC4**：静态断言/变异：`tests/t4/cases/61-rule-carriers.sh` 覆盖 T753 关键标记与禁令清零、四检查表、模板/D8 decided、截图矩阵/rubric/自检≤3轮/PM 门；新增 ≥2 组变异（恢复禁令必红；删模板/删 max 3 轮/删 rubric/删 PM 门必红）并还原复绿；既有 T745–T749 断言/变异保持有效；同步 case 06 CHECK_GOLD_LINE files=145 及全 tests 144/相关内容；case 06/61/98/42/74 PASS；例数 87/functions 384 不变。

### 范围/文档

- **AC5**：diff 仅：`.agents/skills/{design-loop,uiux-design,test-design,github-flow?}.md`、`.agents/checklists/{uiux-designer,rd-fe,qa,pm}.md`、`.agents/templates/task/visual-evidence.md.example` + `templates/README.md`（+必要 `qa-verify.md.example`/`user-acceptance.md.example` 指针）、`.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md`、`task-idx.md`、`tests/t4/cases/{06,61,98（触及）}.sh`、T753 任务文件；不改角色卡（无 version bump）/角色模型/运行时脚本/CLI/config/workflow 定义/文档站/product/package/版本/历史任务/旧讨论；不发布；不改 UIUX 默认 qwen；不改 T755/T756 项；无外部内容复制/许可问题。

## 八、上线闭环

- **发布节奏**：不发布（随下次用户发版；版本保持 0.68.0）。
- **回滚**：未合并关 PR；已合并 revert。
- **台账/索引**：T753 行 + D8 decided + 归档行随 PR；T754 文档站任务后接。

## 九、变更治理

- **谁定**：用户已确认 D8 建议（T753+T754）；PM 细化边界；rd-infra 落盘；QA 独立验收。
- **怎么改**：v2 工具化/模型 A/B 按 D8 后置；本单不新增脚本/CLI/依赖/角色模型；有证据再另立任务。
- **ADR**：不需要 —— 规程/模板/检查表/测试同步，无结构性架构选型。
