# 调研 · LLM UI/UX 设计与多角色视觉验收闭环

> 产物归属：iteration workflow（artifacts `notes.md` / `research.md`，gates 见 `$NAO_SKILLS/.agents/workflows.yaml`）。

- 编号：D8
- 状态：open
- 关联：2027-01-01 用户调研请求 + 人工难每次在场 / 多角色互验（Issue #621 / T752）

## 结论摘要

- LLM 前端设计的典型失败是 **distributional convergence（AI slop）**：默认落到常见字体 / 紫渐变等模板化风格；应通过 references→concept、compact token plan、按 brief 复核、截图自检与可访问性底线来约束（来源：Anthropic `frontend-design` 文章与技能）。
- 截图 / 渲染反馈是当前 LLM 前端能力的关键短板：Design2Code 与 DesignBench 显示模型视觉元素与布局匹配较弱、self-revision 收益有限、编译与视觉准确度不足（来源：Design2Code、DesignBench）；工程实践把整屏截图比对加入实现循环（来源：Callstack）。
- 多角色互验需要一个**可判定的视觉验收闭环**：设计基线 / 契约前置 + RD 截图自检循环（≤3 轮）+ 独立无上下文盲评 rubric + QA 硬阻断 + PM 证据门 + 用户异步抽检 / baseline（来源：仓内 `design-loop.md` / `uiux-design.md` 现状 + 设计评审 rubric 资料）。
- 像素 diff 适合 baseline / 参考回归与噪声治理，不宜作审美唯一裁判；v2 工具化（截图 baseline、token resolved diff、axe/Lighthouse）成本与噪声较高，应按真实失败证据后置（来源：Callstack、CSS architecture token drift、Augment、The Screenshot Is the Missing Test）。
- 模型：`opencode-go` models-store 中三个包内默认模型（`deepseek-v4.1-flash` / `glm-5.3-flash` / `qwen3.8-flash`）均声明支持 image input；`qwen` 在 Penpot MCP 上无实测优势结论；用户决定 **保持 `qwen3.8-flash` 观察**，后续再按真实任务评估 / A/B（来源：本机 models-store 只读、用户 2027-01-01 决定）。

## 来源

调研整理日期：2027-01-01（外部资料只据已读页面 / 摘要与派单调研记录，核对范围见「局限」）。

- **Anthropic《Improving frontend design through Skills》**（2025-11-12）
  - https://claude.com/resources/articles/improving-frontend-design-through-skills
  - 要点：distributional convergence（Inter / 紫渐变等 AI slop）；compact token plan 与按 brief 复核；防默认风格；截图自检；响应式 / 键盘 / focus / reduced motion / 可访问性质量底线。
- **Anthropic `frontend-design` SKILL.md**
  - https://github.com/anthropics/skills/blob/main/skills/frontend-design/SKILL.md
  - 要点：参考→概念 / restraint、避免默认风格、token 计划与按 brief 复核；本仓已同步该技能。
- **Design2Code**（NAACL 2025 / arXiv:2403.03163）
  - https://arxiv.org/html/2403.03163v3 或 https://aclanthology.org/2025.naacl-long.199/
  - 要点：截图指标（元素匹配 / CLIP / 位置 / 颜色 / 文本）；模型弱在视觉元素与布局；self-revision 收益有限；人类评审重要性。
- **DesignBench**（arXiv:2506.06251）
  - https://arxiv.org/abs/2506.06251
  - 要点：900 样本；编译与视觉准确度不足；最佳 CLIP 0.596–0.632；框架复杂度影响表现。
- **Callstack《Building Reliable AI Figma-to-Code Loops》**（2026-10-08）
  - https://www.callstack.com/blog/building-reliable-ai-design-to-code-loops
  - 要点：设计系统 / token map + 整屏截图比较；<2% 像素差或仅抗锯齿 / 亚像素；最多 3 轮验证，超限列剩余差异不算通过；Storybook 760 baselines / 0.1% CI；噪声治理（关动效、等字体、失焦、移指针、固定环境）；局限（小 diff、语义 token、跨架构）。
- **Augment · Visual regression for AI-generated UIs**
  - https://www.augmentcode.com/guides/visual-regression-testing-ai-generated-uis
  - 要点：baseline → diff → triage 流程；视觉回归纳入 AI 生成 UI 的验证闭环。
- **The Screenshot Is the Missing Test for AI UI**
  - https://themotiondesign.com/writing/screenshot-is-missing-test-for-ai-ui
  - 要点：截图作为缺失的测试证据；Playwright `toHaveScreenshot`；320 / 375 / 768 / 1280 视口；人工复核 baseline。
- **CSS architecture · Visual regression & token drift**
  - https://www.css-architecture.com/token-scaling-validation-ci-pipelines/visual-regression-token-drift/
  - 要点：resolved token diff 先行；按影响选组件；baseline 同 PR 更新；避免大基础设施先行。
- **nano.design critique 指南**
  - https://nano.design/guide/critique
  - 要点：5 秒测试 / 眯眼 / 灰度 / 换名测试；Broken → Hierarchy → System → Character → Polish；问题格式 = 位置 + 证据 + 可执行修复。
- **UI critique rubric（mikereams）**
  - https://mikereams.com/ai-files/ui-critique/references/rubric.md
  - 要点：只看截图不看代码；14 项检查清单。
- **Design review workflow（denisstritar）**
  - https://denisstritar.com/skills/raw/design-review/workflows/design-review.md
  - 要点：设计评审维度与分步工作流。
- **UI audit rubric skill（ranjanthangjam）**
  - https://github.com/ranjanthangjam/ui-audit-rubric-skill
  - 要点：遮挡 / 主 CTA 竞争 / 严重度分级 / 可测修复建议。
- **仓内现状依据**：
  - `.agents/skills/design-loop.md`（R1–R6 / S1–S5 / CP1–CP3 / 四判据 / 九遍修法）
  - `.agents/skills/uiux-design.md`（9 项骨架 / BR4 降级 / 无障碍基线 / 反 AI 味）
  - `.agents/checklists/{qa,uiux-designer,rd-fe,pm}.md`
  - `.agents/skills/test-design.md`（现明确不做浏览器自动化 / 截图 diff）
  - `.agents/scripts/ui-tokens-check.sh`
  - `.agents/skills/webapp-testing/SKILL.md`、`.agents/skills/frontend-design/SKILL.md`
  - `.agents/roles.yaml`（`uiux-designer=qwen3.8-flash`、`rd-fe=glm-5.3-flash`、`qa=deepseek-v4.1-flash`）
  - 本机 `~/.pi/agent/models-store.json` 只读：三个默认模型 `input`/`modalities` 均含 `text`、`image`。

## 适配三栏

| 调研发现 | NaoFleet 缺口 / 适配 | 代价 / 风险 / 局限 |
| :--- | :--- | :--- |
| 设计前移 / compact token plan / 反默认风格（Anthropic、nano.design、换名 / 灰度测试） | 强化 `uiux-design.md` 的 compact design plan、项目 design baseline / preferences 与固定 rubric；补防默认复核 | 成本低；主观维度仍需锚点，模型审美上限有限 |
| 截图证据 + 自检循环（Callstack、The Screenshot Is the Missing Test） | 修改 `test-design.md` / `qa.md` 禁止口径，允许 Playwright / `webapp-testing` 截图作证据；S4 自检 ≤3 轮上限，超限列差异不得写通过；无浏览器按 BR4 降级标「未核」 | 需要浏览器 / 环境与截图存储；截图矩阵有维护成本 |
| 独立无上下文视觉评审 rubric（nano.design、mikereams、ui-audit-rubric、denisstritar） | 新无上下文 UIUX 会话盲评 + QA 硬阻断 + PM 证据门；材料信封、有图才判、问题格式（位置/证据/严重度/可执行修复）；用户异步抽检 / baseline | 模型审美有限、共享盲点仍可能存在；引入用户异步确认成本；不能保证大师级创意 |
| baseline / token diff / 自动化（CSS architecture、Callstack、Augment） | 后置 v2：先 token resolved diff + 1–2 关键屏 baseline，按真实失败再扩展；像素 diff 仅 baseline / 参考回归，不作审美唯一裁判 | 噪声 / 维护 / 跨架构问题；阈值需试点校准；大基础设施不宜先行 |
| 模型与多模态能力（models-store、用户决定） | 三个默认模型均支持 image input；UIUX 默认模型保持 `qwen3.8-flash` 观察；Penpot MCP 无实测优势；后续按真实任务 A/B | 未做本轮模型 / Penpot MCP 实测；结论待试点数据 |
| 屏幕 × 状态 × 视口 × 主题截图矩阵 + PR/qa-verify 视觉证据块 | 落任务目录 `visual/`，PR 与 `qa-verify.md` 固定「视觉证据」块；缺证据 / 未关 Critical·Major 打回 | 证据量大需约定命名与抽样；用户抽检频率待定 |

## 未检索到

- 无。外部来源中未验证 / 未实测的项目（模型与 Penpot MCP 对比、阈值与权重）已列入「局限」与 `notes.md` 未决。

## 局限

- 网页资料部分为工程博客 / 单团队经验（Callstack、Augment、themotiondesign 等），**非严格对照实验**；像素阈值与噪声结论来自其自有项目环境。
- Design2Code / DesignBench 衡量的是**图生代码相似度 / 匹配度**，不等于产品级审美、可用性或用户价值；人类评审仍不可省。
- 本轮**未做模型实测**（`qwen3.8-flash` vs `deepseek-v4.1-flash` 的 UI/UX 效果、Penpot MCP 强弱均无本轮实测数据）。
- 像素 diff 阈值、rubric 权重与评分锚点需后续试点校准，当前按经验值记录为建议。
- **未逐字审阅所有引用全文**：部分来源仅据页面摘要 / 已读段与派单调研整理；本文不编造未核对的数据。
