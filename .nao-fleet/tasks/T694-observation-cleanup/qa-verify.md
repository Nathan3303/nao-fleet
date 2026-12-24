# QA 验收报告 · T694 观察清账与文档站收尾

- 验收对象：提交 `332a496`（`feat/500-observation-cleanup`）· 日期：2026-12-25
- 范围：PRD §七 AC1–AC5 + PM 派单门禁清单（全量 `npm test` 按派单留发版前）
- 结论：**AC1 PASS · AC2 PASS · AC3 PASS · AC4 FAIL · AC5 PASS ⇒ 不放行**

## ① 跑了什么命令（逐字）

```bash
grep -c '^## 发版交给 PM / rd-infra 的 release skill$' apps/document/content/advanced/08-maintenance.md
ls -l .agents/templates/project/github/pull_request_template.md.example .github/pull_request_template.md
diff <(sed -n '/^## 需求/,$p' .github/pull_request_template.md) <(sed -n '/^## 需求/,$p' .agents/templates/project/github/pull_request_template.md.example)
git show 332a496 -- package-lock.json
grep -n '"version": "0.56.0"' package-lock.json | head -2
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 27
bash tests/t4/run.sh --case 27   # 与上一条同时启动（并行两份），共复跑 2 轮
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 62
# 变异自证：临时副本（符号链接仓 + 复制 tests）在 tests/t4/lib-backend.sh 末尾注入
#   _be_live_cache_dirs() { :; }
T4_T603_MUT=1 bash "$TMP/tests/t4/run.sh" --case 27
```

## ② 实测数字

| 门禁 / 用例 | rc | 结果数字 |
| :--- | ---: | :--- |
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=127` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 无错 |
| `npm run build --prefix apps/document` | 0 | `build complete in 3.80s` |
| `npm run check:links --prefix apps/document` | 0 | 118 文件（html 38）· 303 属性 · 外链 0 · 图标 76 条/2 个唯一文件 |
| `node apps/user-view-check/check.mjs` | 0 | 扫描 37 个文件，未发现裸写机制路径 |
| `bash tests/t4/run.sh --case 27`（单跑） | 0 | PASS=135 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| case27 并行两份（第 1 轮） | 0 / **1** | 一份 PASS 135/0；另一份 FAIL=2（PASS 133） |
| case27 并行两份（第 2 轮） | **1** / 0 | 一份 FAIL=3（PASS 132）；另一份 PASS 135/0 |
| case27 变异自证（活 cache 判据掏空） | **1** | FAIL=8（首条：`活 cache 判据正控 … 期望=1 实际=0`）· SKIP=0 · DEGRADE=0 · NOTE=0 |
| `bash tests/t4/run.sh --case 06` | 0 | PASS · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2） |
| `bash tests/t4/run.sh --case 61` | 0 | PASS · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `bash tests/t4/run.sh --case 62` | 0 | PASS · SKIP=0 · DEGRADE=0 · NOTE=0 |

### 逐 AC 判定

- **AC1 · PASS**：`grep -c '^## 发版交给 PM / rd-infra 的 release skill$'` = `1`；该小节段落/操作示例/`npm publish` 说明均保留，仅删去重复的同名小节与重复段。
- **AC2 · PASS**：头注释指向 `.agents/templates/project/github/pull_request_template.md.example`（文件存在，1229 字节）；从 `## 需求` 起正文 `diff` rc=0（完全一致）。
- **AC3 · PASS**：`package-lock.json` 第 3 行（顶层）与第 9 行（`packages[""]`）均为 `0.56.0`，与 `package.json` 一致；`git show 332a496 -- package-lock.json` 仅有这 2 行版本号变动，依赖版本未动。
- **AC4 · FAIL**：活 cache 正控本身已修好且变异自证成立（掏空 `_be_live_cache_dirs` ⇒ 正控断言红，rc=1）；但**并行两份 `--case 27` 两轮均出现一份假红**，同一根因：
  - 第 1 轮：子进程日志 `mut27-m5-*.log` 出现 `[FAIL] 孤儿 sweep③：sweep effect ≥ 1（实际 0）`，导致父例 AC5 M5 反例锚 2 条连带红；
  - 第 2 轮：子进程日志 `mut27-r3-tui-undecidable-*.log` 出现同一行 `孤儿 sweep③：sweep effect ≥ 1（实际 0）`，导致 R3 3 条连带红；
  - 根因：case27 的孤儿 sweep 夹具建在全局目录 `/run/user/.../t4s.*/nao-t4.sweep`，而 `be_sweep_orphans` 扫描全部实验根。两份并行时，A 的 sweep 先把 B 刚造的孤儿 server 停掉；轮到 B 执行 sweep 时 `BE_SWEEP_EFFECT` 只能为 0，而断言要求 ≥1。RD 本次只修了旧「活 cache 正控 sleep 5 / 50×0.1s」时序，未消除并行 sweep 互扫。缺陷见 `defects.md`（T694-QA-01）。
- **AC5 · PASS**：3 处新增 `/skills` 链接（`faq.md`、`advanced/06-customization.md`、`quickstart/install.md`，均在既有词上挂链未改语义）；构建产物对应页面含 `<a href="/skills">…</a>`，`dist/skills.html` 存在；`build` / `check:links` / `user-view-check` / `check` / `check:agents` 全 rc=0。

## ③ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：**未跑**，按 PM 派单「全量归发版前，本轮不跑」；本轮跑了逐任务门禁 + 相关用例 06/61/62 + case27 单跑/并行/变异。
- 视觉/UI 呈现验证：**不适用**——本任务无视觉样式改动，仅 Markdown 交叉链接；链接可点由构建产物 href 与 `check:links` 覆盖，未做浏览器自动化。
- 全量并发/runner 重写：**未做**（PRD 非范围，属 T696）；仅按 AC4 做两份 case27 并行。
- 造数/业务表回滚：**不适用**——无数据库/业务表造数，测试夹具均在 `/tmp` 与 `XDG_RUNTIME_DIR`，本次失败与变异产生的临时缓存已清理。

## ④ 放行 / 不放行

**不放行**。AC1/AC2/AC3/AC5 与所有静态/文档门禁通过；**AC4 未过**：case27 并行两份仍假红（2 轮均 1 红 1 绿，根因 = 孤儿 sweep 互扫兄弟 run 的夹具），需 RD 修复后由 QA 复跑「并行两份均 rc=0」再验收。已知残留：无其他；活 cache 正控变异自证已通过、无需重做。

- 检查清单未过项：无（不放行系被测 AC4 未过，非 QA 执行遗漏；全量 `npm test` 按 PM 范围豁免）。
