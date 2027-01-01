# 开工确认卡 · T753

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T753（Issue [#623](https://github.com/Nathan3303/nao-fleet/issues/623)） |
| 目标（一句话） | 按 D8 落地 v1 多角色视觉验收闭环：放开截图自动化禁令、`design-loop`/`uiux-design` 规程、四检查表、`visual-evidence` 模板、D8 decided/promoted 与静态断言计数（不改运行时/CLI/角色卡/模型）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD/验收/归档行随 PR<br>2. **`rd-infra`**：规程/检查表/模板/测试/D8/task-idx 改动 + Draft PR（`Closes #623`）+ 合并<br>3. **`qa`**：独立验收 AC1–AC5 + 目标门禁/变异 |
| AC 指针 | `.nao-fleet/tasks/T753-uiux-acceptance-v1/prd.md` §五/§七（AC1–AC5） |
| 门禁 | `check` rc=0（roles=7 · files=145）· `npm run check:agents` rc=0 · `workbench acceptance D8` rc=0 · `--case 06`/`61`/`98`/`42`/`74`（及触及）PASS · 不跑全量；不改 docs 内容（docs build/links 可选抽验，T754 文档站后接） |
| 红线 | 不改运行时脚本/CLI/config/workflow/角色卡（无 version bump）/角色模型（UIUX 保持 qwen3.8-flash）/文档站/product/package/版本/历史任务/旧讨论；不做 T755/T756；不发布；不新增依赖/外部文本复制；不双写重复规则；报告 ≤80 行/9 项保持 |
| 设计类 | 不适用：机制规程/模板/检查表改造 |
| 用户确认结论 | **2027-01-01 用户确认 D8 建议：T753 + T754 立即做，T755/T756 后置；UIUX 默认模型保持 qwen3.8-flash 观察** |

## 交付要点（以 PRD 为准）

1. **口径翻转**（`skills/test-design.md` + `checklists/qa.md`）：
   - 移除/改写绝对句「本仓不做浏览器自动化 / 截图 diff」；明确：允许/鼓励 Playwright/`webapp-testing`/项目已有工具无头截图作为自检与独立评审**证据**；像素/token diff 仅用于 baseline/参考回归，**不作审美唯一裁判**；无浏览器/无看图 => BR4 降级并标「未验证实际视觉/未核」，不得假通过；用户验收清单（`user-acceptance.md`）继续作为人/异步层。
2. **`skills/design-loop.md`**：
   - S4：实现后截图自检循环：截图矩阵（关键屏 × 状态空/加载/错误/成功 + hover/focus/disabled 如适用 × 视口 320/375/768/1280 或项目断点 × 主题亮/暗如适用）；对照设计契约/tokens/断点/状态自检；**最多 3 轮**截图→修复→重截；超限停下来列剩余差异且不得写通过；无浏览器降级标未核。
   - S5 外视评审：材料信封加截图矩阵/基线；盲评（不先解释/不给结论）；无图只做数值/结构并写未验证实际视觉。
   - 视觉验收：保留原四判据（声明视口/截图或降级理由/三态/2秒）并补 rubric：硬阻断项（AC/逻辑失败、遮挡/溢出/截断、主操作缺失或竞争、对比度不足、键盘/focus、关键状态缺失、目标视口崩坏、tokens/设计系统硬违规、无截图证据）+ 质量维度（视觉层级焦点 2秒/5秒/眯眼/灰度、排版可读性、间距对齐节奏、一致性与系统、响应式、内容文案、品牌特征与反默认/换名测试、状态与无障碍）+ 问题格式（位置+证据+严重度+可执行修复）+ PASS/REJECT 规则；保留 R1–R6/CP1–CP3/九遍/偏好节。
3. **`skills/uiux-design.md`**：
   - 增 compact design plan：4–6 命名色、字体角色/字阶、逐断点/布局概念（一句话/ASCII）、设计原则、signature/富集点 + 参考→概念三行 + 防默认风格复核（对齐 Anthropic frontend-design：默认字体/紫渐变/等宽圆角卡片墙/无意义 eyebrow 编号/装饰动效等；不复制原文）；
   - Design Baseline/design-preferences 口径：项目 tokens/组件/UX Playbook/已验收关键屏截图/选择·拒绝·例外；单源；用户异步抽检更新；不复制多份；保留 9 项报告 ≤80 行。
4. **四检查表**：
   - `uiux-designer.md`：设计基线/compact plan/视觉契约/参考→概念/外视评审（实现后盲评）口径/偏好/异步抽检登记/证据规范；
   - `rd-fe.md`：实现后截图自检≤3轮/截图矩阵/证据落任务目录 `visual/`（或项目约定并在证据记录）/对照设计契约/超限列剩余差异/无浏览器降级/tokens/ui-tokens-check；
   - `qa.md`：移除禁令；硬阻断/rubric/截图矩阵完整性/独立评审确认/无证据无看图=未核/用户验收清单并行/硬检查；
   - `pm.md`：UI 呈现类验收与合并证据门：design.md + visual-evidence + 独立视觉评审 PASS + QA 硬检查 + 用户清单/异步抽检；缺证据/未关 Critical·Major=打回；冲突保守/第三方；不要求用户每次在场。
   - `skills/github-flow.md` 或 `templates/task/qa-verify.md.example` 至少一处补 UI 任务 PR/验收「视觉证据」块（单源，不重复写）。
5. **模板**：新增 `.agents/templates/task/visual-evidence.md.example`（任务/设计契约/截图矩阵列屏-状态-视口-主题-路径/自检轮次与剩余差异/独立外视评审结论+缺陷/QA 硬阻断/用户异步抽检/未核项/降级）；`templates/README.md` 索引；必要时 `qa-verify.md.example`/`user-acceptance.md.example` 加指针（不重复正文）。
6. **D8 同步**：`.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md` status `open`→`decided`、`promoted-to：T753–T754`、追加用户 2027-01-01 确认 T753+T754 立即做、T755/T756 后置、UIUX 模型保持 qwen 观察；保留 acceptance D8 必需节/词；`task-idx` D8 行 status=decided。
7. **测试/计数**：files 144→145（+visual-evidence 模板）；`tests/t4/cases/06-contract-guards.sh` CHECK_GOLD_LINE 改 files=145（注释 T753 +1）；全 tests grep 144/旧句（`本仓不做浏览器自动化` 等）同步；`tests/t4/cases/61-rule-carriers.sh` 加 T753 断言（D8 decided、四检查表、design-loop/uiux-design/test-design、visual-evidence 模板、禁令清零、自检≤3轮/矩阵/rubric/PM 门）+ ≥2 变异（恢复禁令必红；删模板/删≤3轮/删 rubric/删 PM 门必红）+ 还原复绿；保留 T745–T749 既有断言/变异；例数 87/functions 384 不变；不新增用例编号。
8. 自查回执（精确数字）：`check` rc=0（roles=7 files=145）· `check:agents` rc=0 · `workbench acceptance D8` rc=0（notes/research ✅、三门 ✅、缺产物 0）· `--case 06` / `61` / `98` / `42` / `74` PASS（断言/NOTE/变异）· grep 旧禁令清零/D8 decided/模板存在 · `git diff main...HEAD --stat` 范围核对（仅 PRD 允许文件）· 两关键文档行数/报告 ≤80 行等；不跑全量、不发布。
9. 开 Draft PR 到 main（标题用户可读；正文含「文档同步」节：说明本次机制规程/模板/检查表/测试，无文档站改动（T754 后接）+ `Closes #623`），回执 PR 号 + commit + 精确数字。
红线：不改运行时脚本/CLI/config/workflow/角色卡（无 version bump）/角色模型/文档站/product/package/版本/历史任务/旧讨论；不做 T755/T756；不发布；不跑全量；不双写重复；不复制外部原文；报告 ≤80 行/9 项保持。
省 token：先定位 test-design/qa/design-loop/uiux-design/checklists/D8/case06/61 相关段，再定点 edit；模板一次写对。
三身份（可否/范围外/发现）与派单三段（数据通道/各态断言/作用域+变异）按要求回执。
回执经 intercom 发本会话；写在自己会话里的文字我看不到。
