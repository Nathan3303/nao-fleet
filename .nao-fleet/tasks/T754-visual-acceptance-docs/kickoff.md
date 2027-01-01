# 开工确认卡 · T754

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T754（Issue [#625](https://github.com/Nathan3303/nao-fleet/issues/625)） |
| 目标（一句话） | 为 D8/T753 v1 视觉验收闭环补文档站用户向指南：新增 `/advanced/visual-acceptance`、导航/FAQ/术语/技能表指针，保持 20 份按需规程计数不变；不改机制/代码/版本/product。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/验收/归档行随 PR<br>2. **`rd-infra`**：文档站内容/导航/FAQ/术语改动 + docs build/check/user-view 自查<br>3. **`qa`**：独立核对 AC1–AC3 + 目标门禁 |
| AC 指针 | ——（docs 无 prd；AC 见下）<br>**AC1**：新增 `apps/document/content/advanced/visual-acceptance.md`（用户视角，按 user-guide-writing；可含表格/清单），内容准确对应 T753 已落地口径：<br> - 何时需要（UI 呈现/设计类任务；纯逻辑/API 不适用）；核心原则：截图是证据不是审美唯一裁判、diff 仅基线/参考回归、人工不要求每次在场（多角色互验+用户异步抽检/baseline）；<br> - 角色分工：UIUX 设计基线/compact plan/design.md；RD-FE 实现+截图自检（≤3 轮；截图矩阵：关键屏×状态空/加载/错误/成功+hover/focus/disabled 如适用×视口 320/375/768/1280 或项目断点×主题亮/暗如适用；证据落任务目录 visual/ 或项目约定；超限列剩余差异不得写通过）；独立视觉评审（新无上下文 UIUX 会话、盲评材料包、有图才判、无图只标未核、问题格式=位置+证据+严重度+可执行修复、PASS/REJECT、只读不改稿）；QA（功能/AC/四态/无障碍/tokens/截图矩阵完整性/硬阻断与质量维度）；PM 证据门（design.md + visual-evidence + 外视 PASS + QA 硬检查 + 用户验收清单/异步抽检；缺证据/未关 Critical·Major 打回；冲突保守/第三方）；用户异步抽检与 baseline/design-preferences；<br> - 降级：无浏览器/无看图能力 ⇒ BR4 标「未验证实际视觉/未核」，不假通过；高风险新视觉方向仍可能需要用户；<br> - 产物与指针：`$NAO_SKILLS/.agents/templates/task/visual-evidence.md.example`、`design.md`、`user-acceptance.md`；完整规则看 `$NAO_SKILLS/.agents/skills/design-loop.md` / `uiux-design.md`；可用 `webapp-testing`/项目现有 Playwright；无新 CLI/脚本；<br> - 常见问题（用户不在场怎么办/截图无法生成/视觉评审与 QA 分工/像素 diff 作用/改版回归）；不编造未实现功能（v2 工具化/模型切换未做，写「后续/可选」）。<br>**AC2**：`.vitepress/config.mts` 高级侧栏加入 `/advanced/visual-acceptance`（如 `视觉验收与视觉证据`）；`faq.md` 增加「视觉验收需要我每次在场吗？」问答（不需要每次；多角色截图证据+独立视觉评审+PM 门+异步抽检；高风险新视觉/无截图降级另说；链 `/advanced/visual-acceptance`）；`glossary.md` 增术语「视觉验收」「视觉证据」（一句话/用户可读）；`skills.md` 相关按需规程描述（design-loop/uiux-design/qa? 按实际）提到截图证据/视觉验收口径；按需规程计数保持 20 份/表格不改；全站模型/DDD/显式技能等既有内容不受影响。<br>**AC3**：实跑 `npm --prefix apps/document run build` rc=0；`npm --prefix apps/document run check:links` rc=0（精确文件/html/属性/外链）；`node apps/user-view-check/check.mjs` rc=0（41→42 文件按实际，无裸机制路径）；`check` rc=0（roles=7 files=145）· `npm run check:agents` rc=0；`git diff main...HEAD --stat` 仅允许文件。 |
| 门禁 | docs build / check:links / user-view-check / `check` rc=0（roles=7 · files=145）· `check:agents` rc=0；不跑全量 |
| 红线 | 只改 `apps/document/content/**` + `apps/document/.vitepress/config.mts` + 任务目录/task-idx；不改机制 `.agents/**`/代码/脚本/角色卡/技能/模板/测试/README/docs/INSTALL/product/版本/历史任务；不发布；不新增/改机制功能（v2 工具化/模型切换只写后续）；用户视角/少内部术语；不复制外部原文 |
| 设计类 | 不适用：文档内容指南（不新增视觉页面组件；文档站可含表格/清单） |
| 用户确认结论 | **2027-01-01 用户确认 D8 建议：T753+T754 立即做，T755/T756 后置；完成后用户回来发版** |

## 交付要点（用户视角文档，别堆内部黑话）

1. 新页 `apps/document/content/advanced/visual-acceptance.md`（frontmatter title/description；建议 80–140 行，可按内容调整；章节：为什么需要/何时用 → 角色怎么配合（表）→ 验收流程（设计契约→截图自检≤3轮→独立视觉评审→QA/PM门→用户异步抽检）→ 截图矩阵与证据放哪 → 视觉评审看什么（硬阻断/质量维度/问题格式/PASS）→ 没有浏览器/截图怎么办（降级未核）→ 用户不在场怎么保证质量（多角色互验+基线+异步抽检）→ 模板与更多规则指针 → FAQ/常见误解）。避免内部任务号/旧路径；`$NAO_SKILLS` 路径按用户口径（指南可链接 `/skills`、`/advanced/ddd`?不必须）。
2. 导航 config.mts 高级侧栏加入；确认顺序合理（DDD 附近或 Taste 前）。
3. FAQ 新问答；术语表新术语；skills.md 仅必要描述更新（20 份计数/表结构/15 个技能不变）。
4. 自查回执（精确数字）：docs build rc=0；check:links rc=0（文件/html/属性/外链/图标）；user-view-check rc=0（文件数）；check rc=0（roles=7 files=145）；check:agents rc=0；diff 仅允许文件；旧路径/内部黑话 grep 佐证；新页链接可达（FAQ↔指南、术语↔指南、skills↔指南按实际）。
5. 开 Draft PR 到 main（标题用户可读；正文含「文档同步」节列出改动页 + `Closes #625`），回执 PR 号 + commit + 精确数字。
省 token：先读 D8 notes/T753 已落地技能要点、现有 FAQ/glossary/skills/config 相关段，再写页面与定点改。
三身份（可否/范围外/发现）与派单三段（数据通道/各态断言/作用域+变异）按要求回执。
回执经 intercom 发本会话；写在自己会话里的文字我看不到。
