# QA 验收报告 · T719（固化产品重心与迭代偏离口径）

- 验收对象：`defaeb9`（分支 `feat/554-t719`，PR #555 Draft），仅文档变更 `.nao-fleet/product.md`
- 验收范围：开工卡 AC1–AC3 / AC5（PR 正文）；全量测试按口径归发版前，本轮未跑
- 结论：**放行**

## 一、跑了什么命令（逐字）

```
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm run docs:build
npm --prefix apps/document run check:links
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 62
git show --stat defaeb9
git show defaeb9 -- .nao-fleet/product.md
git diff --stat main...HEAD
wc -l .nao-fleet/product.md
grep -n '^## ' .nao-fleet/product.md
grep -cE '^\s*\|' .nao-fleet/product.md
gh pr view 555 --json title,isDraft,body,headRefName,baseRefName
```

（外加逐字口径断言脚本逐条比对开工卡 8 条关键文本；以及 `git show defaeb9^:.nao-fleet/product.md` 对 `范围与非目标` 段落前后 diff。）

## 二、实测数字

| 命令 | rc | 结果 |
| :--- | :--- | :--- |
| `check` | 0 | `check: OK · roles=7 · files=130` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过 |
| `docs:build` | 0 | `build complete in 5.31s.` |
| `check:links` | 0 | 扫描 121 文件（html 39）· 校验 311 资源属性 · 外链 0 处 · 图标 78 条 / 2 唯一文件 |
| `user-view-check` | 0 | 扫描 38 个文件，未发现裸写机制路径 |
| `--case 06` | 0 | `PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` |
| `--case 62` | 0 | `PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` |

静态核对数字：
- `.nao-fleet/product.md` 行数：**85**（≤120）；固定章节 **10**（`^## ` 计数 10）；表格行 **0**（`^\s*\|` 计数 0）。
- `git show --stat defaeb9`：仅 `.nao-fleet/product.md`，`+8/-3`（1 file changed）。
- 已发布 npm 版本：`0.62.0`（未回退）。
- `## 范围与非目标` 段落前后 diff 为空（非目标清单未改实质）。
- 分支累计改动（`main...HEAD`）：`.nao-fleet/product.md`、`.nao-fleet/task-idx.md`、task 目录 `kickoff.md` + `workflow.txt`（无功能代码/脚本/测试/文档站越界）。

## 三、逐 AC 判定

- **AC1 PASS**：开工卡四处逐字口径全部命中（一句话定位补目的 1 处；核心问题 + 我们解决的 2 条；方向与优先级 4 条「产品重心 / 衍生边界 / 立项三问 / 近期优先」；变更记录追加 1 行含「确认人：用户确认（2026-12-27）」）。措辞与开工卡逐字一致、无夸大；非目标清单未改；已发布版本 0.62.0 未回退；已落地方向 / 下一步方向 / 9B·9C 原文保留。85 行 ≤120、10 固定章、无表格。
- **AC2 PASS**：`git show --stat defaeb9` 仅 `.nao-fleet/product.md`；无其它文件越界。
- **AC3 PASS**：`check` rc=0 · `check:agents` rc=0 · `docs:build` rc=0 · `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` PASS（SKIP=0/DEGRADE=0/NOTE=2） · `--case 62` PASS（SKIP=0/DEGRADE=0/NOTE=0）。
- **AC5 / PR PASS（待 PM 合前归档）**：PR #555 正文含 `Closes #554` 与交付/改动行/门禁数字，且门禁数字与本次实测一致；归档行/快照按分工待 PM 合并前提交。

## 四、未覆盖项与理由

- 全量测试（`npm test` / `test:t4:full`）：按项目口径归发版前，本轮按派单不跑。
- 归档行/快照提交：非 QA 职责，按开工卡由 PM 合前提交。

## 五、放行结论

**放行**。无未决缺陷；唯一残留为 PM 合前提交归档行/快照（非阻塞 QA 侧）。
