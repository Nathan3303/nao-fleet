# T686 QA 独立验收报告

- 任务：T686 · worker 省 token 纪律写入派发模板与检查清单
- 分支：`feat/481-worker-token-discipline`
- 被验收提交：`0522495 docs(686): worker 省 token 纪律单源与 PM 派发指针`
- 变更面：仅 `.agents/checklists/comm-templates.md`（+9）与 `.agents/skills/pm-operations.md`（+1）
- 验收方式：独立核对局部 diff + 亲跑门禁；未修改任何被测文件

## 一、跑了什么命令（逐字）

```bash
bash .agents/scripts/nao-fleet.sh check
npm run check:agents
bash tests/t4/run.sh --case 06
```

AC4 单源自证（只读）：

```bash
for p in "不整段" "同轮已查" "一次写对" "新文件一次写对"; do grep -rc -- "$p" .agents/; done
grep -n "省 token" .agents/skills/pm-operations.md
git diff --name-only ca49fb9..0522495
```

## 二、实测数字

| 门禁 | rc | 关键数字 |
|---|---|---|
| `bash .agents/scripts/nao-fleet.sh check` | 0 | `check: OK · roles=7 · files=125` |
| `npm run check:agents` | 0 | `tsc -p tsconfig.agents.json` 通过 |
| `bash tests/t4/run.sh --case 06` | 0 | PASS 399 · SKIP 0 · DEGRADE 0 · NOTE 2（NOTEWHITE 命中 2，均为 `06:static-contract`） · `RESULT: PASS` |

## 三、逐条 AC 判定

- **AC1 PASS**：`comm-templates.md` 派发模板在既有 `数据通道/各态断言/作用域+变异` 三段字段之后新增 `省 token：` 一行（既有三段字段名未改）；新增「worker 省 token 纪律（读 / 搜 / 写）」小节含三条：读（先定位再取行段，不整段/整文件 read/全量 diff）、搜（先 `-l`/`-c` 看命中面再窄化、同轮已查不重复）、写（新文件一次写对、后续 edit 增量不整体重写）。
- **AC2 PASS**：用例 06 rc=0（PASS 399 · SKIP=0 · DEGRADE=0 · NOTE=2）；`nao-fleet.sh check` rc=0。
- **AC3 PASS**：`pm-operations.md` §一「派发协议」新增恰 1 条指针（第 19 行），要求派发默认附 `省 token：` 行并指向 `@.agents/checklists/comm-templates.md` 与同文件「worker 省 token 纪律」；不复制三条正文（仅 1 条指针 + 已有小节内「省 token」字样，无纪律正文）。
- **AC4 PASS**：三条纪律措辞全 `.agents/` 仅命中 `comm-templates.md` 1 次（`不整段`=1、`同轮已查`=1、`一次写对`=1、`新文件一次写对`=1）；`pm-operations.md` 只出现指针名「worker 省 token 纪律」，未复制正文。
- **AC5 PASS**：`git diff --name-only ca49fb9..0522495` 仅两个机制文件；角色卡 `version/updated`、测试与脚本均未触碰；`check:agents` 与 `check` 均 rc=0。

## 四、未覆盖项与理由

- 全量 `npm test` / `test:t4:full`：按 AGENTS.md「全量放批次收尾/发版前，验收轮不跑」，PM 派单亦明确本轮不跑全量，故未跑；风险由用例 06 专项 + check 覆盖本次文档改动。
- 视觉/UI 验收：不适用（非 UI 交付）。
- 无其他未覆盖项。

## 五、放行 / 不放行

**放行**。AC1–AC5 全绿，三道门禁 rc=0 数字与 RD 自报一致（PASS 399 / SKIP 0 / DEGRADE 0 / NOTE 2）。已知残留：无阻塞残留；全量回归留待发版前按流程执行。
