# v0.69.0

- 版本：v0.69.0 · 发布日：2027-01-01 · 状态：已核验
- npm：`latest=0.69.0` · `dist.integrity = sha512-hdFruXa0dqkumHP2QZv8bxAu5AQgYqwWoZP2r3bdbdCc54hEo/oJIYo+Edxifhy4YmKma3iIPYeIscBRuc+Ewg==`（与本地 tarball 逐字节一致 · 530869 字节）

## 本次更新

- **视觉验收闭环（v1）**：UI 呈现/设计类任务新增多角色视觉验收流程：设计基线/设计契约前置；实现后用 Playwright 或项目已有浏览器工具做截图自检（关键屏 × 状态 × 视口 × 主题的截图矩阵，最多 3 轮，超限列剩余差异且不得写通过）；独立无上下文视觉评审（盲评截图与设计契约；rubric 区分硬阻断与质量维度，问题带位置/证据/严重度/可执行修复；有图才判、无图只标未核）；QA 负责功能/AC/四态/无障碍/tokens 与截图矩阵完整性检查；PM 验收需齐设计契约、视觉证据、独立评审 PASS、QA 检查与用户验收清单/异步抽检；用户不必每次在场，可异步抽检并维护项目设计基线；无浏览器环境按降级标「未验证实际视觉」不假通过。
- **文档站视觉验收指南**：新增「视觉验收与视觉证据」指南页并加入导航；FAQ 新增「视觉验收需要我每次在场吗？」；术语表补「视觉验收」「视觉证据」；技能页同步相关说明与模板指针（视觉证据模板）。
- **文档站整体优化**：角色与模型推荐页明确「包内默认组合 = 推荐组合」（`qa=deepseek-v4.1-flash` / `rd-fe=glm-5.3-flash` / `uiux-designer=qwen3.8-flash`）及推荐理由，配置示例标注可选覆盖；修正 FAQ/故障排查/配置/旧仓说明中的过期台账与任务路径（改为当前默认的任务目录与台账口径，旧路径仅作兼容说明）；补齐 DDD 按需、显式触发技能（需求复述确认/工作汇报）的用户向 FAQ、术语与技能页说明。
- **角色卡同步**：QA 角色卡升级至 v23，清除旧「不做浏览器自动化/截图对比」禁令措辞，对齐新视觉验收口径并已按纪律广播；其余角色卡版本不变。
- **后续观察项**：UIUX 默认模型保持 `qwen3.8-flash` 观察；视觉验收 v2 工具化（自动基线/token diff/可访问性扫描等）与模型 A/B 后置，待真实使用证据再评估。

## ⚠️ 请留意

- **流程变化（无破坏性 API）**：UI 呈现类任务验收新增截图证据、独立视觉评审与视觉证据模板，并纳入 PM 验收/合并门；不新增 CLI、脚本、配置字段或运行时依赖，不改变默认模型。
- 像素/token diff 仅用于基线/参考回归，不代替独立评审与用户判断；没有浏览器或无法看图时按降级明确标「未核」，不会假通过；高风险新视觉方向仍建议用户确认。
- QA 角色卡版本递增（v23），已按纪律广播；升级后请启动新会话以加载新角色卡。
- 视觉验收 v2 工具化与 UIUX 模型切换未在本版实现；用户可异步抽检已验收关键屏/基线，不必每次任务在场。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.69.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T751 文档站整体审计（模型推荐理由、过期路径修正、DDD/显式触发技能 FAQ/术语/技能页、高级导航）· T752 记录讨论 D8（LLM UI/UX 设计与多角色视觉验收闭环，`.nao-fleet/discussions/D8-uiux-visual-acceptance/`）· T753 视觉验收闭环 v1（`test-design.md`/`qa.md` 放开无头截图证据口径；`design-loop.md` S4 自检≤3轮+截图矩阵、S5 截图材料+rubric；`uiux-design.md` compact design plan/Design Baseline；四检查表；`templates/task/visual-evidence.md.example` + 模板索引；`qa-verify.md.example` 视觉证据块；D8 decided/promoted-to T753–T754；静态断言与 6 组变异）· T754 文档站 `/advanced/visual-acceptance` 指南 + 导航/FAQ/术语/skills 同步 · T755 QA 角色卡 v23 旧禁令措辞同步 + 广播 · T756 本发布。
- 主要文件：`.agents/skills/{design-loop,uiux-design,test-design}.md`；`.agents/checklists/{uiux-designer,rd-fe,qa,pm}.md`；`.agents/templates/task/{visual-evidence.md.example,qa-verify.md.example}`；`.agents/templates/README.md`；`.agents/prompts/test-engineer.md`（v23，updated 2027-01-01）；`apps/document/content/{advanced/visual-acceptance.md,faq.md,glossary.md,skills.md,reference/model-recommendations.md,advanced/fleet-config.md,quickstart/troubleshoot.md,advanced/nao-fleet.md}`；`apps/document/.vitepress/config.mts`；`.nao-fleet/product.md`；文档站旧路径修正涉及 `.nao-fleet/tasks/...`、`.nao-fleet/task-idx.md`、`.nao-fleet/task-archive.md`、`.nao-fleet/product.md`；`.nao-fleet/discussions/D8-uiux-visual-acceptance/`。
- 计数：`.agents` files=145（T753 +visual-evidence 模板）；functions=384；注册用例 87（含 97 CRLF、98 Taste）；角色卡版本 pm v58/arch v19/qa v23/rd-fe v22/rd-be v21/uiux v11/rd-infra v13；文档站 133 文件/html 43/343 资源属性/外链 0/图标 86 条；user-view-check 42 文件；case 61 PASS=227（T753 6 组变异 + T755 3 组变异）；case 06 PASS=401（NOTE=2 白名单）、case 98 PASS=169、case 42 PASS=45、case 74 PASS=39。
- 门禁：`check` rc=0（roles=7 · files=145）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（87 例全 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
- 许可/来源：D8 调研来源与局限记录在讨论 research；Anthropic frontend-design 仅参考方法、未复制原文；已有 pstack 署名与 MIT 声明保持不变。
