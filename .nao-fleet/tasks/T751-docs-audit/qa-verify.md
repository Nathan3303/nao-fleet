# QA 独立验收报告 · T751（文档站整体审计与优化）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T751-docs-audit/kickoff.md`（AC1–AC5；docs 无 prd.md）
- 被测：分支 `docs/619-t751-docs-audit` · 提交 `dee7d66`
- 派单范围：独立验收 T751（Issue #619，docs，PR #620 Draft）：文档站模型推荐说明、旧路径修正、DDD/显式触发技能说明、/skills 用法、术语/FAQ；只跑文档站在范围内的门禁，不跑全量；不改文档/代码/机制/测试（除新增本报告）；不合并、不发布。
- 派单作用域与变异：断言作用域为 `apps/document/content/**` 全文与门禁脚本全量输出（精确行/计数/文件数）。变异自证：临时夹具写入 `docs/prds/x.md` 后旧路径 grep 必红（`MUTATION_RED=yes`），当前仓 `docs/(prds|reports|research)` 命中 0；`docs/tasks-state` 命中 5 行且 5/5 带 `legacy` 标注。

## 门禁结果

- 门禁结果：check=0 · docs-build=0 · repro=na · regression-test=na

## 测试计划

- 测什么：AC1 模型默认组合/推荐理由/覆盖优先级与 `roles.models` 示例口径（对照 `.agents/roles.yaml`）；AC2 旧路径全量 grep 与 FAQ/troubleshoot/fleet-config/nao-fleet 当前路径；AC3 DDD/显式技能问答、术语、`/skills` 说明与 15/20 计数；AC4 文档站 build / check:links / user-view-check / check / check:agents 实跑；AC5 diff 范围与未发布/未合并边界。
- 不测什么：全量测试套件（`npm test` / `test:t4:full`）——docs 任务派单明确不跑；运行时行为与功能代码（本次未改动）；视觉呈现（无新增/改动视觉页面）。
- 风险评估：主要风险为文档口径与代码/配置事实漂移，及改写引入死链或旧路径残留；以 `roles.yaml` 只读对照、全量 grep、links/build/user-view 门禁缓解。

## 分层对齐

- 文档内容层（Markdown 内容与交叉链接）→ build + check:links 全量校验（130 文件/html 42/335 属性/外链 0）；用户仓视角 → user-view-check（41 文件）；机制自检 → `check` + `check:agents`。
- 各态断言：成功态 = 全部门禁 rc=0 且 check:links 精确数字达标；失败态（有输出）= 旧路径变异夹具 grep 命中变红；失败态（无输出）/无凭据/超时 = 不适用（纯本地文档静态校验，无鉴权与外网）。
- 数据通道：被测实现为静态 Markdown/HTML 文件与校验脚本读取文件系统（`apps/document/content/**` → build dist → check-links.mjs；内容文件 → user-view-check.mjs）；无子 shell 数据传递依赖，门禁命令均已实跑。

## ① 跑了什么命令（逐字）

```bash
git show --stat dee7d66
git diff main...HEAD --stat
git show dee7d66 -- apps/document/content/
grep -rnE 'docs/(prds|tasks-state|reports|research)' apps/document/content
grep -rn 'docs/tasks-state' apps/document/content
grep -rnE 'deepseek-v4\.1-flash|glm-5\.3-flash|qwen3\.8-flash' README.md INSTALL.md docs/INSTALL.md apps/document/content
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
git diff --name-only main...HEAD
gh pr view 620 --json number,title,state,isDraft,headRefName,body
# 变异自证（临时夹具，已清理）：
# printf '需求文档在 docs/prds/x.md\n' > /tmp/qa751-mut/mut.md && grep -rqE 'docs/(prds|tasks-state|reports|research)' /tmp/qa751-mut
```

## ② 实测数字

- `check`：rc=0 / `check: OK · roles=7 · files=144`
- `npm run check:agents`：rc=0
- `npm --prefix apps/document run build`：rc=0（vitepress build complete in 4.40s）
- `npm --prefix apps/document run check:links`：rc=0 / `✓ AC7 通过：扫描 130 个文件（html 42）· 校验 335 个资源属性 · 外链 0 处 · 图标 84 条 / 2 个唯一文件（前缀与文件成对）`
- `node apps/user-view-check/check.mjs`：rc=0（`扫描 41 个文件，未发现裸写机制路径`）
- 旧路径 grep：`docs/(prds|reports|research)` = 0 条；`docs/tasks-state` = 5 行，5/5 均明确标注 legacy（`advanced/fleet-config.md:37,59`、`quickstart/troubleshoot.md:60`、`faq.md:92`、`advanced/nao-fleet.md:137`）
- 范围 diff：`dee7d66` = 7 个 `apps/document/content/**` 文件（+49/−14）；`main...HEAD` = 上述 7 文件 + `.nao-fleet/task-idx.md` + `.nao-fleet/tasks/T751-docs-audit/{kickoff.md,workflow.txt}`，范围外 0 文件；`.vitepress/config.mts` 无 diff
- 页面数：130 文件 / html 42（未增）；`skills.md` 按需规程行数 20、随包技能 15（8+7）不变
- PR #620：OPEN / Draft / head `docs/619-t751-docs-audit` / body 含 `Closes #619`

## 缺陷（闭环）

- 无

## ③ 逐 AC 结论

- **AC1**：PASS —— `reference/model-recommendations.md` 明确「包内默认组合 = 推荐组合」：`qa→deepseek-v4.1-flash`、`rd-fe→glm-5.3-flash`、`uiux-designer→qwen3.8-flash`，其余 4 角色继承 pi 默认；新增「为什么这样搭」5 条理由（QA 独立验证/严格指令、RD-FE 编码/工具调用、UIUX 视觉/多模态/中文设计、三家族降低共同盲区、其余继承默认）；provider/覆盖方式/优先级（`--role-model` > `-m` > config > roles.yaml > pi）未变；对照 `.agents/roles.yaml` 三个 `model` 字段一致。`advanced/fleet-config.md` 示例 `pm: deepseek-v4.1-flash` 已加注释与正文标注为可选覆盖示例非 pm 默认。`faq.md` 模型问答与推荐页口径一致。README.md/docs/INSTALL.md 未改动，角色默认模型映射一致、无事实矛盾（其全局「推荐配合 deepseek-v4.1-flash」为既有产品措辞）。
- **AC2**：PASS —— 全量 grep `apps/document/content`：`docs/(prds|reports|research)` 0 条；`docs/tasks-state` 仅 5 行且全部显式 legacy（旧仓兼容/迁移），非当前默认。`faq.md`「聊久了会不会丢事」改为 `.nao-fleet/tasks/<任务号>-<slug>/`、`.nao-fleet/task-idx.md`、`.nao-fleet/task-archive.md`、`.nao-fleet/product.md`；上网回答改任务目录 `research.md`；`quickstart/troubleshoot.md` 当前台账+任务目录并保留 legacy 迁移说明；`advanced/fleet-config.md` 台账示例改 `.nao-fleet/task-idx.md` 并注明 legacy；`advanced/nao-fleet.md` legacy 标注清楚。
- **AC3**：PASS —— `faq.md` 新增 DDD 按需问答（何时启用/默认不启/零强制门禁/如何触发/链 `/advanced/ddd`）与显式技能问答（不自动/不设门禁/触发方式/输出内容/只读与 v1 不经 intercom 主动请求/链 `/skills`）；`glossary.md` 新增「按需读规程」「显式触发技能」两条术语（15 个自动发现随包技能 vs 20 份按需规程、显式触发不自动不设门禁、保留 `/skills` 链接）；`skills.md` 按需节新增「显式触发技能怎么用」（触发/默认不自动/PM 复述与工作汇报边界/MIT 署名），20 份表格与 15 个计数未变；`/advanced/ddd` 与 `/skills` 均存在且 nav 可达。
- **AC4**：PASS —— build rc=0；check:links rc=0（130 文件/html 42/335 属性/外链 0/图标 84 条）；user-view-check rc=0（41 文件无裸机制路径）；`check` rc=0（roles=7 files=144）；`check:agents` rc=0；页面数未增（130/42）；未改 `.vitepress/config.mts`；新链接可达；中文用户口径无内部黑话。
- **AC5**：PASS —— `dee7d66` 仅 7 个 `apps/document/content/**` 文件（+49/−14）；`main...HEAD` 仅多出任务目录立项文件（kickoff.md/workflow.txt）与 `.nao-fleet/task-idx.md`；未改 README/docs/INSTALL/product/版本/角色卡/技能/模板/测试/历史任务；未发布、未合并；未跑全量。

## ④ 未覆盖项与理由

- 全量测试套件（`npm test` / `test:t4:full`）：不适用——docs 文档任务，派单明确「不跑全量」，留待批次收尾/发版前。
- 运行时/交互与浏览器视觉验证：不适用——本次仅文档内容修改，无功能代码与视觉页面改动。
- 外链可达性：check:links 报告外链 0 处，无外链可测。

## 结论（放行 / 不放行）

放行。AC1–AC5 全部 PASS，五条门禁实跑全绿且数字与交付一致，范围与红线均守住；无已知残留缺陷（全量测试按任务边界未跑，归发版前批次门禁）。
