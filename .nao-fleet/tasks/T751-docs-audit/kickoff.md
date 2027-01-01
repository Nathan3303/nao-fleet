# 开工确认卡 · T751

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T751（Issue [#619](https://github.com/Nathan3303/nao-fleet/issues/619)） |
| 目标（一句话） | 文档站整体审计与优化：模型推荐页/配置页默认组合说明、修正 FAQ/troubleshoot 旧路径、补齐 DDD/显式触发技能对用户说明，保持文档门禁全绿。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：审计结论/口径/验收/归档行随 PR<br>2. **`rd-infra`**：文档站内容修改 + 自查（按用户文风，不改机制/代码/版本/product）<br>3. **`qa`**：独立核对 AC1–AC5 + docs build/check:links/user-view-check |
| AC 指针 | ——（docs 无 prd；AC 见下）<br>**AC1 模型推荐**：`reference/model-recommendations.md` 明确呈现「包内默认组合=推荐组合」：`qa=deepseek-v4.1-flash`、`rd-fe=glm-5.3-flash`、`uiux-designer=qwen3.8-flash`，其余角色继承 pi 默认；补推荐理由（QA 独立验证/严格指令；RD-FE 编码/工具调用；UIUX 视觉/多模态/中文设计；三者不同模型家族降低共同盲区；pm/arch/rd-be/rd-infra 继承默认），并说明 provider 不同/覆盖方式/优先级不变；`advanced/fleet-config.md` 示例中 `pm: deepseek-v4.1-flash` 明确标注为「按项目可选覆盖示例，不是 pm 包内默认」或改为不误导示例；`faq` 模型问答与页面一致无矛盾。<br>**AC2 旧路径/过期描述**：全量 grep `apps/document/content` 中 `docs/prds|docs/tasks-state|docs/reports|docs/research` 等旧路径与过期说法；当前 NaoFleet 默认产物路径为 `.nao-fleet/tasks/<任务号>-<slug>/`（含 kickoff/prd/qa-verify/fix-note/design/research 等）、`.nao-fleet/task-idx.md`（含接续快照）、`.nao-fleet/task-archive.md`、`.nao-fleet/product.md`；更新 `faq.md`「聊久了会不会丢事」与 `quickstart/troubleshoot.md` 旧引用为当前路径/说法（旧 `docs/tasks-state.md` 仅作为兼容/旧仓迁移说明时保留并明确标注 legacy）；`advanced/nao-fleet.md` 等明确 legacy 的兼容说明保留；不把旧路径当当前默认。<br>**AC3 DDD/显式技能用户说明**：`faq.md` 增加两条用户向问答（① DDD 按需技能是什么/何时启用/不默认加门禁/怎么触发，链接 `/advanced/ddd`；② `in-your-own-words` / `show-me-your-work` 是否自动调用/怎么触发/输出什么/只读与 v1 边界（不通过 intercom 请求 worker），链接 `/skills`）；`glossary.md` 补术语「按需读规程」「显式触发技能」（解释随包 15 个自动发现 vs 按需 20 份扁平规程；显式触发技能不自动/不设门禁）并保持 `/skills` 链接/计数一致；`skills.md`「按需读规程」节补一段「显式触发技能怎么用」（自然语言/技能名触发、默认不自动、PM 复述与工作汇报的边界、pstack MIT 署名/来源），保持 20 份计数与表格。<br>**AC4 健康度**：`npm --prefix apps/document run build` rc=0；`npm --prefix apps/document run check:links` rc=0（文件/属性/外链数按实际报告）；`node apps/user-view-check/check.mjs` rc=0（41 文件或实际）；用户视角/中文文风（按 `@.agents/skills/user-guide-writing`）无内部黑话/裸机制路径；模型/DDD/显式技能/术语/FAQ 交叉链接可达；`grep` 旧路径/旧计数/矛盾说法清零（允许明确 legacy 标注）；不改文档站文件数（除非新增必要页，如新增需说明并同步 nav/计数；优先改现有页）。<br>**AC5 范围**：仅改 `apps/document/content/**`（及必要时 `apps/document/.vitepress/config.mts`）+ 任务目录/task-idx；不改 `.agents/**`/scripts/bin/package.json/README/docs/INSTALL/product.md/版本号；不发布；不跑全量（docs 任务）。 |
| 门禁 | docs build / check:links / user-view-check / `check` rc=0（roles=7 files=144）· `npm run check:agents` rc=0；不跑全量 |
| 红线 | 不改机制/代码/脚本/角色卡/技能/模板/product/版本/历史任务；不新增/改测试断言（除非文档站自身测试/计数必须，先报 PM）；不发布；不触碰其它页面范围外内容；用户视角，不堆内部术语 |
| 设计类 | 不适用：文档内容审计优化（不新增页面视觉设计） |
| 用户确认结论 | **2026-12-31 用户「对于这个建议模型，文档站点有相关的描述吗？然后顺便看看文档站整体是否还符合要求，优化一下。」** |

## 审计已发现（供落盘对照）

- 已有模型描述：`reference/model-recommendations.md`（完整默认/优先级/能力画像/踩坑）、`advanced/fleet-config.md`、`faq.md`、`quickstart/fleet.md`、`quickstart/troubleshoot.md`、README/INSTALL（仓外）。
- 旧路径：`faq.md:92`（docs/prds、docs/tasks-state.md、docs/reports）、`faq.md:78`（docs/research）、`quickstart/troubleshoot.md:53/60`（docs/tasks-state.md）；`advanced/nao-fleet.md:137` 与 `docs/INSTALL.md` 的 legacy 兼容说明保留/标注。
- `/skills` 已含 20 份按需规程表与 in-your-own-words/show-me-your-work 行；`advanced/ddd.md` 已存在并已加入导航。
- 当前门禁基线：docs build rc=0；check:links 扫描 130 文件/335 属性/外链 0；user-view-check 41 文件 rc=0。

## 变更记录（字段改动只追加，不改原文）

- 无
