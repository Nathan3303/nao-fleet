# QA 独立验收报告 · T754（文档站视觉验收指南）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T754-visual-acceptance-docs/kickoff.md`（AC1–AC3）· `.nao-fleet/tasks/T753-uiux-acceptance-v1/prd.md` / `qa-verify.md`（T753 已落地口径）
- 被测：分支 `docs/625-t754-visual-acceptance-docs` · 提交 `cbcec01`（交付 `cbcec01`；本报告同分支追加提交）
- 派单范围：独立验收 T754 AC1–AC3（文档站新页 + 导航/FAQ/术语/技能表指针 + 目标门禁）；只跑 docs build / check:links / user-view-check / `check` / `check:agents`，**不跑全量**，不改文档/配置/代码/机制/测试，不合并、不发布。
- 派单作用域与变异：作用域 = `git diff main...HEAD` 8 文件（新页 91 行 + config 1 行 + faq 6 行 + glossary 2 行 + skills 2 行 + task-idx/kickoff/workflow）+ 新页口径逐项对照 T753 `design-loop.md` / `uiux-design.md` / `visual-evidence.md.example` / checklists；变异 = docs 任务无测试用例变异（不适用；以实跑门禁 + 范围 diff + 页面口径逐项核对取代）。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · check-links=0 · user-view-check=0 · check-agents=0 · repro=na · regression-test=na

> docs 任务：repro=na（无复现脚本）；regression-test=na（验收轮不跑全量 `npm test`，归口至发版前全量）。附加 docs 门禁 `check:links` 与 `user-view-check` 均 rc=0。

## 测试计划

- 测什么：AC1 新页 `/advanced/visual-acceptance` 用户视角、内容与 T753 已落地口径一致（何时需要 / 核心原则 / 角色分工 / 流程 / 截图矩阵 / 视觉评审硬阻断与质量维度与问题格式 / 降级 / 用户异步抽检与 baseline / 模板与规则指针 / FAQ / 风险不编造）；AC2 导航、FAQ、术语、`skills.md` 指针与互通、计数/表结构/15 随包技能不变、既有内容无误改；AC3 实跑门禁 + 范围红线 + 无内部任务号/绝对家目录/旧路径。
- 不测什么：全量 `npm test` / `test:t4:full`（不跑）；机制/测试/版本/product（本任务未改，范围外）；浏览器视觉呈现（文档站文案改动，非 UI 呈现交付）。
- 风险评估：最高风险为「新页对 T753 口径走样/夸大（把 v2 后续能力写成已实现）」与「漏改或误改 skills 计数、链接不可达」；已以逐段对照 T753 技能/模板原文 + 实跑 build/check:links（133 文件）+ range diff + grep 覆盖。

## 视觉证据

- 不适用：本任务为文档站用户指南文案与导航/FAQ/术语/技能表文字改动，不新增/改视觉页面组件，不产出 `design.md` / `visual/` 截图；用户验收清单不适用（无 UI 呈现交付）。

## 分层对齐

- 单元：文本口径逐项对照 T753 原文（`design-loop.md` §四–§七、`uiux-design.md` 基线/偏好、`visual-evidence.md.example`、`checklists/pm.md` 证据门）。
- 集成：文档站 `build` + `check:links`（新页与 FAQ/术语/skills/侧栏链接可达）；`user-view-check`（用户视角无裸机制路径）；机制 `check` + `check:agents`。
- 端到端：`git diff main...HEAD --stat` 范围核对 + 内部任务号/绝对路径 grep 清零。
- 夹具：只读真仓，未造数；无临时夹具。
- 各态断言（成功 / 失败有输出 / 失败无输出 / 无凭据 / 超时）：成功＝各门禁 rc=0 且有精确摘要（PASS）；失败有输出＝链接/路径校验器在有缺链时会报错（由 `check:links` / `user-view-check` 承担，本次实跑通过，未注入故障，不适用变异）；失败无输出＝不适用（文档站工具按扫描结果输出）；无凭据＝不适用（本地静态构建/校验，无凭据路径）；超时＝不适用（无网络外链，外链 0 处）。

## 数据通道

- 被测实现为 Markdown/MTS 文本承载的文档内容与配置；`build` 读 `content/**` 与 `.vitepress/config.mts`，产物落文档站构建目录；`check:links` 扫描构建产物（html 43）经 stdout 返回计数；`user-view-check` 扫描 42 个文档文件经 stdout 返回结果；`check` 读 `.agents/**` 与配置经 stdout 返回 `roles=7 · files=145`。
- 跨子进程场景均为独立命令执行，无子 shell 全局变量传值；未新增脚本/CLI/代码，无需额外数据通道验证。

## ① 跑了什么命令（逐字）

```bash
git status --short && git log --oneline -1 && git diff main...HEAD --stat
git diff main...HEAD -- .nao-fleet/task-idx.md apps/document/.vitepress/config.mts apps/document/content/faq.md apps/document/content/glossary.md apps/document/content/skills.md
sed -n 1,110p .agents/skills/design-loop.md; cat .agents/templates/task/visual-evidence.md.example
grep -nE "T[0-9]{3}|#62[0-9]|/home/|/Users/|nao-fleet|D8|BR4|CP[123]|S[1-5] " apps/document/content/advanced/visual-acceptance.md
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
grep -n "visual-acceptance\|视觉验收" apps/document/content/faq.md apps/document/content/glossary.md apps/document/content/skills.md
git diff main...HEAD --name-only
awk '/## 二、按需读规程/,0' apps/document/content/skills.md | grep -c '^| `\$NAO_SKILLS/.agents/skills/'
```

## ② 实测数字

- 环境：HEAD `cbcec01`；跑门禁前工作区静默（`git status --porcelain` 0 行）；之后仅新增本报告并提交。
- `npm --prefix apps/document run build`：rc=0（`build complete in 4.16s`）。
- `npm --prefix apps/document run check:links`：rc=0 → `✓ AC7 通过：扫描 133 个文件（html 43）· 校验 343 个资源属性 · 外链 0 处 · 图标 86 条 / 2 个唯一文件（前缀与文件成对）`。
- `node apps/user-view-check/check.mjs`：rc=0 → `✓ 扫描 42 个文件，未发现裸写机制路径（rc=0）`。
- `bash .agents/scripts/nao-fleet.sh check`：rc=0 → `check: OK · roles=7 · files=145`。
- `npm run check:agents`：rc=0（`tsc -p tsconfig.agents.json` 无输出）。
- `git diff main...HEAD --stat`：8 文件 / +130 −4 —— `apps/document/.vitepress/config.mts`(+1)、`apps/document/content/advanced/visual-acceptance.md`(+91)、`apps/document/content/faq.md`(+6)、`apps/document/content/glossary.md`(+2)、`apps/document/content/skills.md`(+2−2)、`.nao-fleet/task-idx.md`(+5−1)、`.nao-fleet/tasks/T754-visual-acceptance-docs/kickoff.md`(+23)、`workflow.txt`(+1)；未触及 `.agents/**` / 代码 / 脚本 / 角色卡 / 模板 / 测试 / README / docs / INSTALL / product / 版本 / 历史任务。
- 内部任务号/绝对路径/旧路径 grep（新页）：命中 0（rc=1 → 无匹配）。
- `skills.md` 计数：按需读规程表行 20 条；表结构/15 随包技能未改（diff 仅 2 行描述替换）。
- 链接互通：FAQ→指南（faq.md:100）、术语 2 条→指南（glossary.md:21–22）、skills→指南（skills.md:149）、指南→`/skills` 与 `/faq`（visual-acceptance.md:83）均在构建产物中可达（check:links rc=0）。

## 缺陷（闭环）

- 无。

## ③ 逐 AC 结论

- **AC1**：PASS —— `apps/document/content/advanced/visual-acceptance.md` 91 行，frontmatter 齐（title/description），用户视角中文、无内部任务号/旧路径/绝对家目录（grep 0 命中）；逐项对照 T753 已落地口径一致：何时需要（UI 呈现/设计类；纯逻辑/接口/脚本/文档不适用）、核心原则（截图是证据非审美唯一裁判 / diff 仅基线参考回归 / 用户不每次在场 + 高风险新视觉仍需确认）、角色表（UIUX 设计契约与 baseline、RD-FE 截图自检≤3 轮、独立评审无上下文盲评/只读/有图才判/无图标未核/PASS-REJECT/位置+证据+严重度+可执行修复、QA 功能/AC/四态/无障碍/tokens/矩阵完整性、PM 证据门/缺证据或未关阻断·应改打回/冲突保守或第三方、用户异步抽检）、流程 6 步、四维矩阵（状态空/加载/错误/成功+hover/focus/disabled；视口 320/375/768/1280；主题亮/暗；证据落 `visual/` 或约定路径）、降级（未验证实际视觉/未核，不假通过）、产物/规则指针（`$NAO_SKILLS/.agents/templates/task/visual-evidence.md.example`、design.md、user-acceptance.md、design-loop/uiux-design、webapp-testing/项目 Playwright，无新 CLI；v2 工具化/模型切换写明「后续可选（尚未实现）」）、5 条常见问题（含用户不在场/截不出图/评审与 QA 分工/diff 作用/改版回归）；链接可达（build/check:links rc=0）。
- **AC2**：PASS —— `config.mts` 高级侧栏末尾新增 `{ text: '视觉验收与视觉证据', link: '/advanced/visual-acceptance' }`（DDD/Taste 后，顺序合理）；`faq.md:97–101` 新增「视觉验收需要我每次在场吗？」（结论不需要每次 + 多角色证据/PM 门/异步抽检 + 高风险/降级另说 + 链指南）；`glossary.md:21–22` 新增「视觉验收」「视觉证据」各一句并链指南；`skills.md:149`（design-loop）补「截图自检（≤3 轮）、视觉验收 + 链指南」，`skills.md:150`（uiux-design）补「compact design plan 与设计基线」；按需规程 20 份、15 随包技能、表结构不变；FAQ↔指南、术语↔指南、skills↔指南、指南→skills/faq 互通；diff 仅上述 4 文件相关行，既有模型/DDD/显式技能内容未被改。
- **AC3**：PASS —— 实跑：build rc=0；check:links rc=0（133 文件 / html 43 / 343 属性 / 外链 0 / 图标 86 条）；user-view-check rc=0（42 文件，无裸机制路径）；`check` rc=0（roles=7 · files=145）；`check:agents` rc=0；range diff 8 文件全部在允许集（config.mts + content 4 文件 + task-idx/kickoff/workflow）；未改 `.agents/**`/代码/脚本/角色卡/模板/测试/README/docs/INSTALL/product/版本/历史任务；未发布；未跑全量。

## ④ 未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：未跑，docs 文档站验收轮不跑全量，归口至批次收尾/发版前（PM 统一安排）。
- T753 静态断言/回归用例：本任务未改 `.agents/**` 与 `tests/**`，未重复跑；机制 `check` files=145 与 T753 报告一致，交叉未变。
- 浏览器/视觉呈现验证：不适用（无 UI 呈现交付）。

## 结论（放行 / 不放行）

**放行**。AC1–AC3 全部 PASS，门禁 rc 全 0（build / check:links / user-view-check / check / check:agents），范围 8 文件全在红线允许集，无缺陷、无未核项；已知残留仅「全量 `npm test` / `test:t4:full` 归口发版前」，不阻塞文档站任务验收。不合并、不发布，待 PM 授权 RD 按 github-flow 处理。

## 三身份与补充

- **可否**：可以放行（docs 文档站任务，AC1–AC3 证据齐、门禁全绿、范围合规）。
- **范围外**：全量测试、发版/发布、合并（RD 在 PM 授权后执行）、机制/代码/版本/product 未改不验。
- **发现**：文档站内新页与 T753 规程/模板/检查表口径一致，未发现口径漂移、内部黑话泄漏或计数/表结构改动；`$NAO_SKILLS` 指针为用户口径且路径真实存在。
