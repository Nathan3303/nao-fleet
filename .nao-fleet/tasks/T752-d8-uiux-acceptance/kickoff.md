# 开工确认卡 · T752

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T752（Issue [#621](https://github.com/Nathan3303/nao-fleet/issues/621)） |
| 目标（一句话） | 将 LLM UI/UX 设计与多角色视觉验收闭环的调研/讨论落成 D8 记录（notes.md + research.md + index），状态 open，不先做实现；任务拆分建议留待用户确认。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档行随 PR<br>2. **`rd-infra`**：写 D8 notes/research + 索引登记 + 自查<br>3. **`qa`**：独立核对 AC1–AC3 与 `workbench acceptance D8` |
| AC 指针 | 本卡（docs 无 prd）：<br>**AC1**：`.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md` 与 `research.md` 按模板齐全、忠实记录本轮调研/讨论（来源链接/日期/局限/方案对比/待确认任务列表），不编造；<br>**AC2**：`task-idx.md` Discussions 段 D7 后登记 `- D8 · LLM UI/UX 设计与多角色视觉验收闭环 · open · pm · — · discussions/D8-uiux-visual-acceptance/`，`workbench acceptance D8` rc=0（notes/research ✅ · 三门 ✅ · 缺产物 0）；<br>**AC3**：`check` rc=0（roles=7 files=144）· `check:agents` rc=0 · docs build/check:links rc=0 · user-view-check rc=0（41 文件）· `--case 06` / `--case 62` PASS · 归档行/空闲快照随 PR；仅允许文件改动。 |
| 门禁 | `check` rc=0（roles=7 · files=144）· `npm run check:agents` rc=0 · docs build/check:links rc=0 · user-view-check rc=0（41 文件）· `--case 06` / `--case 62` PASS · `workbench acceptance D8` rc=0；不跑全量 |
| 红线 | 只新增 D8 notes/research + task-idx Discussions 行（+ PM 任务行/快照；必要 files 计数断言如触及）；不改代码/脚本/角色卡/技能/模板/检查表/文档站/product/角色模型/历史讨论/发布说明；D8 保持 open（只记录/建议，不实现）；**不把任务列表当已立项** |
| 待澄清 / 待拍 | **已拍**：用户 2027-01-01 同意先落 D8 记录并出任务列表（确认后开始）；**保持** UIUX 默认模型 `qwen3.8-flash` 观察，不先切回 deepseek；**待拍**：任务列表由用户确认 |
| 设计类 | 不适用：讨论记录 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2027-01-01 用户：「我同意，先落成讨论记录，然后出任务列表，我确认后开始。另外 uiux 的默认模型还是先保持 qwen 吧，再看看基于这个新流程的效果怎么样。」** |

## 派单要点（忠实落盘以下调研与讨论；引用附链接/日期，不编造）

1. **notes.md**（`.nao-fleet/discussions/D8-uiux-visual-acceptance/notes.md`，按 `templates/discussion/notes.md.example`）：
   - 头：编号 D8；状态 **open**；关联：2027-01-01 用户「LLM 如何设计出好看的 UIUX 界面/设计，如何增强 NaoFleet 在这方面的缺陷，最好有一套明确验收工作流」+ 人工难以每次在场、靠多角色互相验收；promoted-to：—。
   - 背景：NaoFleet 已有 `design-loop.md`（R1–R6 路由、S1–S5、CP1/CP2/CP3、灰模先行、参考→概念黄金律、无上下文外视评审、视觉验收四判据、九遍修法）、`uiux-design.md`（9 项报告/降级阶梯/可用性无障碍基线/反 AI 味清单）、Anthropic `frontend-design` 技能、`webapp-testing` 技能、QA 视觉四判据/用户验收清单、`ui-tokens-check.sh`；但 `qa.md`/`test-design.md` 明确「不做浏览器自动化/截图 diff」，缺渲染证据、截图矩阵、自检退出条件、系统化 rubric、实现后独立视觉门、baseline 回归；用户说明人工验收难每次在场，主要靠多角色互验；UIUX 默认模型暂时保持 `qwen3.8-flash` 观察（不先切换；Penpot MCP 强弱无实测结论）。
   - 候选选项（含代价/权衡）：
     - **A · 保持现状（人工四判据+用户清单为主）**：零改动成本；但依赖人每次在场/截图描述，缺渲染证据与独立视觉评审，模型自评风险高。
     - **B · 最小多角色截图验收闭环（推荐 v1，先规程/模板/检查表）**：设计基线/契约前置 + 允许无头截图（Playwright/`webapp-testing`）作证据 + RD 自检循环（最多 3 轮）+ 独立无上下文视觉评审 rubric + QA 硬阻断检查 + PM 证据验收 + 用户异步抽检/baseline；不改运行时/CLI/依赖；缺浏览器按 BR4 降级标未核。
     - **C · 完整视觉回归/工具化（v2 候选）**：Storybook/Playwright 全量截图 baseline、token resolved diff、axe/Lighthouse、自动门禁脚本；证据强但依赖/维护/噪声成本高；按机制沉淀四规则待真实失败再扩展（先 token diff + 1–2 关键屏基线）。
     - **D · 仅让 UIUX 模型换回 deepseek**：已讨论：Penpot MCP 优势无实测证据；用户决定先保持 qwen 观察，不在本轮变更（后续可按真实任务 A/B 再定）。
   - 倾向/决策：
     - 用户 2027-01-01 同意方向：**先做 B 最小闭环**，保留人工作为异步抽检/例外裁决，不要求每次在场；UIUX 默认模型 **保持 `qwen3.8-flash`** 观察。
     - 多角色互相验收设计：把「好看」前移为**项目设计基线/设计契约**；角色分工：UIUX 作者（方向/compact plan/灰模/design.md/tokens/UX Playbook）→ RD-FE 实现 + 截图自检≤3 轮（超限列剩余差异，不得写通过）→ 独立无上下文 UIUX 视觉评审（盲评材料包，有图才判，无图/无证据=未核）→ QA 功能/AC/四态/可访问性/tokens/截图矩阵完整性检查 → PM 证据门（缺证据/有未关 Critical·Major=打回；意见冲突保守/第三方复核）→ 用户异步抽检与 baseline 更新；差异化模型/新会话降低同源盲点。
     - 视觉 rubric：硬阻断（AC/遮挡溢出截断/主操作缺失/对比度/键盘 focus/关键状态/响应式崩/无证据/token 违规）+ 质量维度（层级焦点/排版/间距对齐/一致性与系统/响应式/内容文案/品牌特征与反默认/状态与无障碍；锚点评分，无证据不 PASS）；问题格式=位置+证据+严重度+可执行修复；无证据赞美/差评无效。
     - 截图矩阵：屏幕 × 状态（空/加载/错误/成功 + hover/focus/disabled）× 视口（320/375/768/1280 或项目断点）× 主题（亮/暗如适用）；落任务目录 visual/，PR/qa-verify 固定「视觉证据」块；像素 diff 仅用于 baseline/参考回归，不作审美唯一裁判；无头截图作为证据需修改当前绝对禁令，人/独立评审仍需看图，环境无浏览器按降级标未核。
     - 待确认任务列表（写进 notes「下一步/任务拆分建议」但明确【待用户确认，不立项】）：
       1. **T-UIUX-1（v1 规程/模板/检查表）**：修改 `test-design.md`/`qa.md` 口径（允许无头截图证据、diff 仅基线/参考）；`design-loop.md` S4 截图自检循环≤3轮 + S5 材料包含截图矩阵；`uiux-design.md` compact design plan/防默认复核与 design baseline；`uiux-designer`/`rd-fe`/`qa`/`pm` 检查表；新增视觉证据模板（`visual-evidence.md.example` 或并入 qa-verify/user-acceptance）；静态断言/tests 计数；不改运行时/CLI。
       2. **T-UIUX-2（文档站/用户视角说明）**：新增视觉验收指南页（如 `/advanced/visual-acceptance` 或合适导航）与 FAQ/术语/技能说明更新；含「无截图不验收、盲评、用户异步抽检、降级」说明；docs build/links/user-view。
       3. **T-UIUX-3（v2 证据驱动工具化，后置观察）**：可选截图/基线脚本、token resolved diff、axe/Lighthouse、diff 阈值；先不启动，待 v1 真实使用失败证据再评估。
       4. **T-UIUX-4（模型/效果观察，后置）**：新流程试点后评估 `qwen3.8-flash` UIUX 表现（可做 A/B vs deepseek），当前不改默认模型。
     - 注：最终任务编号/拆分以用户确认后的新任务为准；本记录不创建这些任务。
   - 未决/待用户确认：① 任务列表确认（拆分/是否合并）；② 试点范围（哪个下游或本仓设计任务）；③ 无浏览器/无看图环境的降级门是否允许合并（建议明确标未核+用户清单，不假通过）；④ v2 工具化是否/何时启动；⑤ qwen 默认观察结论（与 UIUX 流程效果一起看）；⑥ 用户异步抽检频率/载体（contact sheet/基线）。
   - 下一步：待用户确认任务列表后拆任务/立项。
2. **research.md**（`.nao-fleet/discussions/D8-uiux-visual-acceptance/research.md`，按 `templates/discussion/research.md.example`）：编号 D8 / 状态 open / 关联；结论摘要；来源（带链接/日期/要点，明确只据已读/摘要，不编造）：
   - Anthropic《Improving frontend design through Skills》(2025-11-12) https://claude.com/resources/articles/improving-frontend-design-through-skills 与 `frontend-design` SKILL.md https://github.com/anthropics/skills/blob/main/skills/frontend-design/SKILL.md：distributional convergence（Inter/紫渐变等 AI slop）；compact token plan/按 brief 复核；防默认风格；截图自检；质量底线（响应式/键盘/focus/reduced motion/可访问）；参考→概念/ restraint。
   - Design2Code（NAACL 2025 / arXiv:2403.03163）https://arxiv.org/html/2403.03163v3 或 https://aclanthology.org/2025.naacl-long.199/：截图指标/元素匹配/CLIP/位置/颜色/文本；模型弱在视觉元素与布局；self-revision 收益有限；人类评审。
   - DesignBench（arXiv:2506.06251）https://arxiv.org/abs/2506.06251：900 样本；编译与视觉不准；最佳 CLIP 0.596–0.632；框架复杂度影响。
   - Callstack《Building Reliable AI Figma-to-Code Loops》(2026-10-08) https://www.callstack.com/blog/building-reliable-ai-design-to-code-loops：设计系统/token map + 整屏截图比较；<2% 像素差或仅抗锯齿/亚像素；最多 3 轮验证，超限列剩余差异不算通过；Storybook 760 baselines/0.1% CI；噪声治理（关动效、等字体、失焦、移指针、固定环境）；局限（小 diff、语义 token、跨架构）。
   - Visual regression/AI：Augment https://www.augmentcode.com/guides/visual-regression-testing-ai-generated-uis ；The Screenshot Is the Missing Test https://themotiondesign.com/writing/screenshot-is-missing-test-for-ai-ui （baseline→diff→triage；Playwright toHaveScreenshot；320/375/768/1280；人工复核 baseline）；CSS architecture token drift https://www.css-architecture.com/token-scaling-validation-ci-pipelines/visual-regression-token-drift/ （resolved token diff 先行、按影响选组件、baseline 同 PR 更新、避免大基础设施先行）。
   - 设计评审 rubric：nano.design critique https://nano.design/guide/critique （5s/眯眼/灰度/换名；Broken→Hierarchy→System→Character→Polish；问题格式）；rubric https://mikereams.com/ai-files/ui-critique/references/rubric.md （截图不看代码；14 项检查）；设计评审维度 https://denisstritar.com/skills/raw/design-review/workflows/design-review.md ；UI audit rubric https://github.com/ranjanthangjam/ui-audit-rubric-skill （遮挡/主 CTA 竞争/严重度/可测修复）。
   - 现状仓内依据：`design-loop.md`（R1–R6/S1–S5/CP1–3/四判据）、`uiux-design.md`（9项/反AI味）、`checklists/{qa,uiux-designer,rd-fe,pm}.md`、`test-design.md`（现明确不做浏览器自动化/截图 diff）、`ui-tokens-check.sh`、`webapp-testing`、`frontend-design`。
   - 适配三栏/列表：调研发现 | NaoFleet 缺口/适配 | 代价/风险/局限：
     * 设计前移/compact plan/anti-slop → 强化 uiux compact plan + project design baseline/preferences + 固定 rubric；成本低；主观维度仍需锚点。
     * 截图证据/自检循环 → 修改禁止口径，允许 Playwright/`webapp-testing` 截图；3 轮上限；无浏览器降级未核；需要浏览器/环境/截图存储。
     * 独立视觉评审 rubric → 新无上下文 UIUX 会话盲评 + QA 硬检查 + PM 门；模型审美有限/共享盲点；引入用户异步抽检/baseline；不能保证大师级创意。
     * baseline/token diff/自动化 → 后置 v2；先 token resolved diff + 关键屏 baseline；避免噪声/维护/跨架构问题；按真实失败再扩展。
     * 模型：三个默认模型 models-store 均支持 image input；qwen 在 Penpot MCP 无实测优势；用户决定保持 qwen 观察；后续 A/B。
   - 局限：网页资料部分为工程博客/单团队经验，非严格实验；Design2Code/DesignBench 衡量的是图生代码相似度，不等于产品审美/可用性；未做本轮模型或 Penpot MCP 实测；像素阈值/评分权重需后续试点校准；未逐字审阅所有引用全文（如实写核对范围）。
3. `task-idx.md`：Discussions 段 D7 后追加 `- D8 · LLM UI/UX 设计与多角色视觉验收闭环 · open · pm · — · discussions/D8-uiux-visual-acceptance/`；Tasks 保持 PM 已提交 T752 进行态；归档行/空闲快照 PM 合前提交。
4. 自查门禁：`check` rc=0（roles=7 files=144）· `check:agents` rc=0 · `workbench acceptance D8` rc=0（notes/research ✅ · 三门 ✅ · 缺产物 0）· docs build/check:links rc=0（精确数字）· user-view-check rc=0（41 文件）· `--case 06` / `--case 62` PASS；不跑全量。
5. 开 Draft PR 到 main（正文含「文档同步」节：仅讨论记录+索引 + `Closes #621`），回执 PR 号 + commit + acceptance D8 摘要 + 数字。
