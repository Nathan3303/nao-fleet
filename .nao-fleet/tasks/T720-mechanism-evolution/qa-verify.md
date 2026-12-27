# QA 验收报告 · T720（机制沉淀自迭代闭环 + 机制沉淀规程）

- 验收对象：`72da21a`（分支 `feat/556-t720`，PR #557 Draft），改动范围 `.nao-fleet/product.md`、`.agents/skills/mechanism-evolution.md`、`.agents/skills/pm-operations.md`、`.agents/skills/task-completion.md`、`apps/document/content/skills.md`、`tests/t4/cases/06-contract-guards.sh`
- 验收范围：开工卡 AC1–AC4；全量测试按口径归发版前，本轮未跑
- 结论：**放行**

## 一、跑了什么命令（逐字）

```
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm --prefix apps/document run build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 75
git diff 72da21a^ 72da21a -- .nao-fleet/product.md
git diff 72da21a^ 72da21a -- .agents/skills/pm-operations.md .agents/skills/task-completion.md apps/document/content/skills.md tests/t4/cases/06-contract-guards.sh
wc -l .nao-fleet/product.md .agents/skills/mechanism-evolution.md
grep -n '^## ' .nao-fleet/product.md
grep -cE '^\s*\|' .nao-fleet/product.md .agents/skills/mechanism-evolution.md
grep -n '^## ' .agents/skills/mechanism-evolution.md
grep -F -c <开工卡 6 条关键口径原文> .nao-fleet/product.md
git diff --name-only main...HEAD
gh pr view 557 --json number,title,isDraft,headRefName,baseRefName
```

（另对 `范围与非目标` 做前后 diff 核对；对两处指针句做逐字计数。）

## 二、实测数字

| 命令 | exit/rc | 结果 |
| :--- | :--- | :--- |
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=131` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过 |
| `npm --prefix apps/document run build` | 0 | `build complete in 4.53s.` |
| `npm --prefix apps/document run check:links` | 0 | ✓ 扫描 121 个文件（html 39）· 校验 311 个资源属性 · 外链 0 处 · 图标 78 条 / 2 个唯一文件 |
| `node apps/user-view-check/check.mjs` | 0 | ✓ 扫描 38 个文件，未发现裸写机制路径 |
| `bash tests/t4/run.sh --case 06` | 0 | `PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` |
| `bash tests/t4/run.sh --case 62` | 0 | `PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` |
| `bash tests/t4/run.sh --case 61` | 0 | `PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` |
| `bash tests/t4/run.sh --case 75` | 0 | `PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` |

静态核对数字：
- `.nao-fleet/product.md`：**89 行**（≤120）· 固定章 **10**（`^## ` 计数 10）· 表格行 **0**；开工卡 6 条关键口径（主线补句 / 四规则 / 双循环 / 规程指针 / 下一步方向 / 变更记录行）逐字命中各 **1** 处；已发布 npm 版本保持 **0.62.0**；`范围与非目标` 前后 diff 为空。
- `.agents/skills/mechanism-evolution.md`：**61 行**（≤120）· 表格行 **0** · **7 块内容齐全**（目的与适用 / 触发来源 / 判断与证据门槛 / 最小载体顺序 / 落地与可达性 / 退役合并 / 外循环边界与禁止项）。
- 指针：`pm-operations.md` 与 `task-completion.md` 各 **+1 句**同文指针，未复制规则正文（逐字命中各 1 处）。
- 文档站：`apps/document/content/skills.md` 新增 `mechanism-evolution.md` 条目 1 行；声明计数 **15 → 16**（description / 导语 / 小节标题共 3 处 + 页内条目）；`16` 相关命中 4 处（含新增条目行）。
- 用例同步：`06-contract-guards.sh` `files=130 → 131`，附 `T720：+skills/mechanism-evolution.md（130 → 131）` 注释；case 06 实测真仓 `files=131` PASS。
- 分支累计改动（`main...HEAD`）：9 个文件均为文档 / 规程 / 文档站 / 契约用例 / 任务立项与报告，无功能脚本行为改动。

## 三、逐 AC 判定

- **AC1 PASS**：`product.md` 主线补句、三条 bullet（机制沉淀四规则 / 自迭代双循环 / 机制沉淀规程指针）、下一步方向整合、变更记录 1 行（含「确认人：用户确认（2026-12-27）」）均与开工卡口径逐字一致；89 行 ≤120、10 固定章、无表格；已发布 0.62.0 未回退；非目标段未改。
- **AC2 PASS**：`mechanism-evolution.md` 7 块内容齐全；与 `product.md` 四规则 / 双循环口径一致无矛盾（证据门槛、最小载体五层、外循环边界对应，正文展开在规程、`product.md` 保留摘要 + 指针，无冲突）；61 行 ≤120、无表格；触发来源、证据门槛、五层载体落点、可达性检查、退役触发/做法/记录、外循环权限与禁止项均具体可执行。
- **AC3 PASS**：两处规程只加指针不复制正文；`/skills` 页新增条目且 15 → 16 计数一致；受影响契约用例与 `check` `files=131` 同步且不回归；`user-view-check` rc=0 不报红。
- **AC4 PASS**：`check` rc=0（roles=7 · files=131）· `check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `62` / `61` / `75` 全 PASS（SKIP=0 / DEGRADE=0，NOTE 仅 case 06 白名单 2 条）。

## 四、未覆盖项与理由

- 全量测试（`npm test` / `test:t4:full`）：按项目口径归发版前，本轮按派单要求未跑。
- PR 评论贴数字：派单标注为「可贴」，非必项，数字以本报告为准。
- 归档行 / 接续快照：非 QA 职责，按开工卡由 PM 合前提交。

## 五、放行结论

**放行**。AC1–AC4 全部 PASS，无未决缺陷；唯一残留为 PM 合前提交归档行/快照（非阻塞 QA 侧）。
