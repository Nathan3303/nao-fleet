# QA 验收报告 · T694 观察清账与文档站收尾

- 首次验收：提交 `332a496` · 结论 AC4 FAIL（缺陷 T694-QA-01）
- **复验对象：提交 `d5b0c48`（`feat/500-observation-cleanup`，修复 T694-QA-01）· 日期：2026-12-25**
- 范围：PRD §七 AC1–AC5 + PM 派单门禁清单（全量 `npm test` 按派单留发版前）
- **最终结论：AC1 PASS · AC2 PASS · AC3 PASS · AC4 PASS · AC5 PASS ⇒ 放行**

## ① 跑了什么命令（逐字）

```bash
# 静态核验（首次验收在 332a496，d5b0c48 未改这些文件）
grep -c '^## 发版交给 PM / rd-infra 的 release skill$' apps/document/content/advanced/08-maintenance.md
ls -l .agents/templates/project/github/pull_request_template.md.example .github/pull_request_template.md
diff <(sed -n '/^## 需求/,$p' .github/pull_request_template.md) <(sed -n '/^## 需求/,$p' .agents/templates/project/github/pull_request_template.md.example)
git show 332a496 -- package-lock.json
grep -n '"version": "0.56.0"' package-lock.json | head -2

# 复验门禁 / 用例（d5b0c48）
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
npm run build --prefix apps/document
npm run check:links --prefix apps/document
node apps/user-view-check/check.mjs
bash tests/t4/run.sh --case 27
# 并行两份：同一条命令同时启动两次，连跑 2 轮
bash tests/t4/run.sh --case 27 & bash tests/t4/run.sh --case 27 &
bash tests/t4/run.sh --case 06
bash tests/t4/run.sh --case 61
bash tests/t4/run.sh --case 62
# 变异自证：临时副本（符号链接仓 + 复制 tests）在 tests/t4/lib-backend.sh 末尾注入
#   _be_live_cache_dirs() { :; }
T4_T603_MUT=1 bash "$TMP/tests/t4/run.sh" --case 27
```

## ② 实测数字（d5b0c48 复验，QA 独立亲跑）

| 门禁 / 用例 | rc | 结果数字 |
| :--- | ---: | :--- |
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=127` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 无错 |
| `npm run build --prefix apps/document` | 0 | `build complete in 3.93s` |
| `npm run check:links --prefix apps/document` | 0 | 118 文件（html 38）· 303 属性 · 外链 0 · 图标 76 条/2 个唯一文件 |
| `node apps/user-view-check/check.mjs` | 0 | 扫描 37 个文件，未发现裸写机制路径 |
| case27 单跑 | 0 | PASS=135 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| case27 并行两份 · 第 1 轮 | 0 / 0 | 两份均 PASS=135 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| case27 并行两份 · 第 2 轮 | 0 / 0 | 两份均 PASS=135 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| case27 变异自证（活 cache 判据掏空） | **1** | FAIL=1（`活 cache 判据正控 … 期望=1 实际=0`）· PASS=82；原件未动单跑复绿 |
| `bash tests/t4/run.sh --case 06` | 0 | PASS=399 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2（白名单 2） |
| `bash tests/t4/run.sh --case 61` | 0 | PASS=85 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |
| `bash tests/t4/run.sh --case 62` | 0 | PASS=185 · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0 |

### 逐 AC 判定（重判）

- **AC1 · PASS**：`grep -c '^## 发版交给 PM / rd-infra 的 release skill$'` = `1`；该小节段落/操作示例/`npm publish` 说明均保留，仅删去重复的同名小节与重复段（d5b0c48 未触及该文件）。
- **AC2 · PASS**：头注释指向 `.agents/templates/project/github/pull_request_template.md.example`（文件存在，1229 字节）；从 `## 需求` 起正文 `diff` rc=0（完全一致）。
- **AC3 · PASS**：`package-lock.json` 第 3 行（顶层）与第 9 行（`packages[""]`）均为 `0.56.0`，与 `package.json` 一致；`git show 332a496 -- package-lock.json` 仅有这 2 行版本号变动，依赖版本未动。
- **AC4 · PASS（复验）**：`d5b0c48` 新增 `BE_SWEEP_ROOT_FILTER`，case27 两次 sweep 限定在本 run 的 `$SWEEP_LAB/config`（未设时 run.sh 全局清扫语义不变）。复验：
  - 并行两份 case27 连跑 2 轮，4 次运行全部 rc=0、PASS=135/FAIL=0、SKIP=0、DEGRADE=0、NOTE=0（首次验收的两轮 0/1、1/0 假红已消失）；
  - 活 cache 正控保持 `sleep 300` + 轮询 + 行内变异自证；QA 临时副本掏空 `_be_live_cache_dirs` ⇒ rc=1 且点中正控断言（期望=1 实际=0），还原（原件未动）单跑 rc=0 复绿。
- **AC5 · PASS**：3 处新增 `/skills` 链接（`faq.md`、`advanced/06-customization.md`、`quickstart/install.md`，均在既有词上挂链未改语义）；构建产物对应页面含 `<a href="/skills">…</a>`，`dist/skills.html` 存在；`build` / `check:links` / `user-view-check` / `check` / `check:agents` 全 rc=0。

## ③ 未覆盖项与理由

- 全量 `npm test` / `npm run test:t4:full`：**未跑**，按 PM 派单「全量归发版前，本轮不跑」；本轮跑了逐任务门禁 + 相关用例 06/61/62 + case27 单跑/并行/变异。
- 视觉/UI 呈现验证：**不适用**——本任务无视觉样式改动，仅 Markdown 交叉链接；链接可点由构建产物 href 与 `check:links` 覆盖，未做浏览器自动化。
- 全量并发/runner 重写：**未做**（PRD 非范围，属 T696）；仅按 AC4 做两份 case27 并行。
- 造数/业务表回滚：**不适用**——无数据库/业务表造数，测试夹具均在 `/tmp` 与 `XDG_RUNTIME_DIR`，本次失败与变异产生的临时缓存已清理。

## ④ 放行 / 不放行

**放行**。T694-QA-01 已由 `d5b0c48` 修复并经 QA 独立复验关闭：AC1–AC5 全 PASS，全部门禁 rc=0，case27 并行两份 ×2 轮全绿且变异必红成立。已知残留：无。

- 检查清单未过项：无（全量 `npm test` 按 PM 范围豁免至发版前）。
