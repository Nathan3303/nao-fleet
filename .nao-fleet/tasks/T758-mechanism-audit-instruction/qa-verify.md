# QA 独立验收报告 · T758（源头仓机制内容审计动作指令 + AGENTS 指针 + source-only 静态断言）

- 状态：已定稿 · 更新：2027-01-01 · Owner：qa
- 指针：`.nao-fleet/tasks/T758-mechanism-audit-instruction/kickoff.md`（AC1–AC3）· Issue #633 · PR #634
- 被测：分支 `docs/633-t758-mechanism-audit` · 提交 `e28b0ac`
- 派单范围：独立验收 AC1–AC3 + 目标门禁（`check` · `check:agents` · `--case 61/06/42/98`）· 不跑全量 · 不发布 · 不改文档/AGENTS/测试/任务文件（除本报告）· 不删分支。

## 三身份与派单三段

- **三身份·可否**：**可验收（放行）** —— AC1–AC3 全 PASS，目标门禁全 rc=0，无阻断缺陷。
- **三身份·范围外**：全量 87 例未跑（派单红线，仅目标门禁）· 文档站 `docs:build`/`check:links` 未跑（`apps/document/**` 零改动，不适用）· 发布/tag/合并/分支移除不在范围 · 视觉验收不适用（纯文档 + 静态断言）· 未改 `.agents/**`/package.json/文档站/product/版本/历史/legacy。
- **三身份·发现**（均非阻断、未改）：
  1. `docs/mechanism-audit.md` §二② 说明「字符数 / KB / 粗估 tokens」，所附 `python3` 示例只打印 chars 与 tokens（未打印 KB）—— 说明与示例的轻微落差，不影响只读审计用途与 AC；记录备查。
  2. `AGENTS.md` +1 行属**源头仓项目上下文**（仅本仓会话加载的 project context），不进 npm `files`（`package.json` files 仅 `bin/` `.agents/` `README.md` `LICENSE`）、不进 `pi.skills`（15 项不变）、不改变下游注入或角色卡/common。
  3. 文档「范围外」与护栏均明确「不做分支修剪/删除」，与用户口径一致；本单 diff 及 QA 动作均未做任何分支修剪/删除。
- **派单三段·数据通道**：`docs/mechanism-audit.md` / `AGENTS.md` 为静态文件；case61 的 `t758_scan` 直接读文件（`grep -qF` 标记、`wc -l`、`python3` 读 `package.json`、`find .agents` 计数），经整副本夹具 + 文件变异驱动，子 shell 实跑通过。
- **派单三段·各态断言**：真仓态（`T758 真仓：文档关键标记/AGENTS 指针/package 边界/.agents 145 不变全过` PASS）· 夹具基线正控（整副本必绿 PASS）· 失败态变异 A/B/C 均必红并点名（PASS）· 还原复绿三态全 PASS；无凭据/超时态不适用（纯静态文件断言，无网络/凭据）。
- **派单三段·作用域+变异**：断言作用域 = 文件级 + 精确 token/整行锚（`docs/mechanism-audit.md` 27 个关键标记、行数 80..170；`AGENTS.md` 指针三要素；`package.json` files/pi.skills 数量=15；`.agents` files=145 且 `grep -rqF mechanism-audit` 零命中）；**变异自证**（case61 实跑）：A 删 AGENTS 指针 ⇒ `AGENTS.md:缺机制内容审计指针`；B 删文档「不做分支修剪」⇒ `docs/mechanism-audit.md:缺标记(不做分支修剪)`；C `files` 追加 `docs/` + `pi.skills` 登记 mechanism-audit ⇒ 同时点名 `package.json:files含docs` 与 `pi.skills含mechanism-audit`；A/B/C 还原均复绿。

## 门禁结果

- 门禁结果：check=0 · docs-build=na · repro=na · regression-test=0

## 测试计划

- 测什么：
  - AC1：`docs/mechanism-audit.md` 全文核对（源头仓专用/不是随包技能、触发与默认只读、范围与范围外、六步审计流程、五分类报告字段、确认后清理流程与护栏、2027-01-01 已核依据、无外部未核来源、行数 80–170/实际 104）。
  - AC2：`AGENTS.md` 单行指针三要素；`package.json` files 不含 docs、`pi.skills` 15 项且无 mechanism-audit；`.agents/**` 无改动/无引用、files=145；`apps/document/**` 无改动；启动注入内容边界。
  - AC3：case61 T758 断言与三变异、既有断言保留；`check`/`check:agents`/case61/06/42/98 全 PASS；例数 87 / functions 384 / files 145 不变；diff 范围仅允许 6 文件；未做分支修剪/删除；不跑全量/不发布。
- 不测什么：全量 87 例（派单红线）；文档站 build/links（无 `apps/document` 改动）；发布/合并/分支操作（范围外）；视觉（无 UI 变更）。
- 风险评估：最高风险 = 文档被误当作随包技能泄漏进 npm/pi.skills 或 `.agents` 被改动；缓解 = 实读 `package.json` 与 `.agents` 计数/全目录 grep + case61 变异 C 必红自证 + 实跑 diff 范围核对。

## 视觉证据（UI 呈现类任务必填；非 UI 任务写「不适用：<理由>」）

- 不适用：本单为源头仓维护文档 + AGENTS 指针 + 静态断言，无 UI 呈现变更。

## 分层对齐

- 单元/集成/端到端/夹具：本单为 source-only 文档与静态契约，由 case61（T758 静态扫描 + 3 组变异自证）、case06（契约与 files=145/functions=384/例数 87 守恒）、case42/98（设计循环契约 / Taste 回归）承担。
- 各态断言：见上「派单三段·各态断言」，均实跑 PASS。

## 数据通道

- 见上「派单三段·数据通道」；`check` 读 `.agents/**` 与 `roles.yaml`；均走文件/参数/退出码通道，子 shell 实跑通过。

## ① 跑了什么命令（逐字）

```bash
git status --short
git branch --show-current
git log --oneline -4
git diff main...HEAD --stat
git diff main...HEAD --name-status
git diff main...HEAD -- AGENTS.md .nao-fleet/task-idx.md
git diff main...HEAD -- tests/t4/cases/61-rule-carriers.sh
git diff main...HEAD --name-only -- apps/document .agents package.json
wc -l docs/mechanism-audit.md
python3 - <<'PY'
import json
p=json.load(open('package.json',encoding='utf-8'))
print('files=',p.get('files'))
sk=(p.get('pi') or {}).get('skills',[])
print('skills_count=',len(sk))
print('has_audit=',any('mechanism-audit' in s for s in sk))
print('files_has_docs=',any('docs' in f for f in p.get('files',[])))
PY
grep -rn 'mechanism-audit' .agents/
export NAO_SKILLS="$PWD"
bash .agents/scripts/nao-fleet.sh check; echo "RC=$?"
npm run check:agents; echo "RC=$?"
bash tests/t4/run.sh --list | tail -n +2 | wc -l
grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt
find .agents -type f | wc -l
for c in 61 06 42 98; do bash tests/t4/run.sh --case "$c"; done
```

## ② 实测数字

- `bash .agents/scripts/nao-fleet.sh check`：rc=0 · `check: OK · roles=7 · files=145`（`find .agents -type f | wc -l` → 145，一致）。
- `npm run check:agents`：rc=0（tsc 无错误）。
- 例数：`bash tests/t4/run.sh --list | tail -n +2 | wc -l` → **87**；functions：`grep -vcE '^[[:space:]]*(#|$)' .agents/scripts/fleet/functions.txt` → **384**。
- `wc -l docs/mechanism-audit.md` → **104**（在 80–170 与开工卡约 100–150 范围内）。
- `package.json` 边界：`files=['bin/', '.agents/', 'README.md', 'LICENSE']`（不含 docs）· `pi.skills` 数量 = **15** · `has_audit=False` · `files_has_docs=False`。
- `.agents` 边界：`grep -rn 'mechanism-audit' .agents/` → 无命中（rc=1）；`files=145` 不变；`git diff main...HEAD --name-only -- apps/document .agents package.json` → 空。
- 目标用例（均实跑、独立 cache 清理）：
  - `--case 61`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS=244 · FAIL=0（T758 真仓 / 夹具基线 / 变异 A、B、C 及还原全 PASS）。
  - `--case 06`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=2 · NOTE白名单=2）` · PASS=401 · FAIL=0 · NOTE=`06:static-contract`×2（白名单）；files=145 / functions=384 / 例数 87 守恒。
  - `--case 42`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS=45 · FAIL=0。
  - `--case 98`：rc=0 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）` · PASS=169 · FAIL=0。
- diff 范围：`git diff main...HEAD --stat` → **6 files changed, 210 insertions(+), 2 deletions(-)**：`docs/mechanism-audit.md`(新,+104) · `AGENTS.md`(+1) · `tests/t4/cases/61-rule-carriers.sh`(+84) · `.nao-fleet/task-idx.md`(+3/−3) · T758 `kickoff.md`/`workflow.txt`（新增）。无 `.agents/**`、`package.json`、`apps/document/**`、product、版本、角色卡、历史/legacy 说明改动。
- 分支：`git branch --show-current` = `docs/633-t758-mechanism-audit`；本单未做分支修剪/删除；QA 提交前工作区 `git status --short` 为空。

## 缺陷（闭环）

- 无（未发现阻断/一般缺陷；三身份·发现 3 条为非阻断观察，未改文件）。

## ③ 逐 AC 结论

- **AC1**：PASS —— `docs/mechanism-audit.md` 104 行；明确定位 NaoFleet 源头仓专用、不是随包技能、不进 `pi.skills`/文档站 `/skills`/npm `files`、不改下游注入与角色卡/common；触发（用户/PM 明确要求，不自动、不设门禁）与默认只读；范围覆盖 `.agents/prompts`/`common`/`skills`（directory+flat）/`checklists`/`templates`/`roles.yaml`/`workflows.yaml`，范围外含 docs 历史、legacy/legacy-ok、apps/document、tests 夹具、下游、明确不做分支修剪/删除、发布/全量；步骤含 ① 基线 `git status --short` + `git pull --ff-only` + `check` + 审计期不改 ② 注入引用图（roles→cards→常驻 `@`→按需 checklist/skill、四分类、`.example`/简写/brace 防误报、可选注入大小盘点含字符/KB/tokens 说明，公共部分另记） ③ 过期活内容扫描（旧路径/命令/名称、死链、重复、过期计数/版本、live-stale/legacy-ok/误报） ④ 只读报告字段（文件:行+证据+分类+建议动作+风险与注入影响+建议任务，含可复制表模板与五分类/四动作） ⑤ 确认后清理流程（审阅→另立 fix/chore/docs 任务→分支/PR/QA、无引用≠必删、补索引/入口、确认后删除、计数同步） ⑥ 护栏（只读不自动删、不删引用规则/历史/legacy/tags/分支/worktree/他仓、不自动 PR/发布/全量、证据不编造、只改确认项）；含 2027-01-01 已核依据（epic 模板索引、ensure start 路径、pm-routing 路径）且声明仅记录本仓已核事实、无外部未核来源。
- **AC2**：PASS —— `AGENTS.md` 新增 1 行位于「与 nao 机制衔接」，含读 `docs/mechanism-audit.md`、源头仓专用/不是随包技能/不进 npm 包/文档站、只读审计→报告→确认后另立任务、不做分支修剪；`.agents/**` 无 mechanism-audit 引用（grep rc=1）且 files=145；`package.json` files 不含 docs、`pi.skills` 15 项且无 mechanism-audit；`apps/document/**` 零改动；`AGENTS.md` 仅源头仓 project context，不改变 npm 包与下游注入内容。
- **AC3**：PASS —— case61 新增 T758 静态断言（文档存在/行数 80..170/27 标记；AGENTS 指针三要素；package files/pi.skills/数量 15；`.agents` files=145 且无引用）与 3 组变异（A 删 AGENTS 指针 / B 删文档关键段 / C docs 进 files + 登记 pi.skills）必红+还原复绿，实跑全 PASS；既有断言保留（diff 仅追加 +84 行，无删改既有）；`check` rc=0（roles=7 · files=145）· `check:agents` rc=0 · `--case 61/06/42/98` 全 PASS（PASS=244/401/45/169）；例数 87 / functions=384 / files=145 不变；`docs:build`/`check:links` 未触及（`apps/document/**` 无改动）；diff 仅允许 6 文件；未做分支修剪/删除；未改 `.agents`/package/文档站/product/版本/历史/legacy；未跑全量/未发布。

## ④ 未覆盖项与理由

- 全量 87 例回归未跑：派单红线「不跑全量」；已按攒批口径跑目标 4 例（61/06/42/98）。
- 文档站 `docs:build` / `check:links` 未跑：`apps/document/**` 零改动，不适用（记 `docs-build=na`）。
- `repro` 门禁未单独跑：docs 任务无独立 `repro.md`；静态断言 + 三组变异自证已承担先红后绿证据（记 `repro=na`）。
- 发布/tag/Release/合并/分支移除：范围外，未执行。
- 视觉/UI：不适用（无 UI 呈现变更）。
- 已知非阻断观察：`docs/mechanism-audit.md` §二② 文字提 KB 而示例脚本只输出 chars/tokens；AGENTS.md 行属源头仓 project context 边界已在三身份·发现说明。

## 结论（放行 / 不放行）

**放行**。T758 AC1–AC3 全部 PASS：源头仓机制内容审计动作指令内容完备且明确不是随包技能，`AGENTS.md` 指针与 `package.json`/`.agents`/`apps/document` 边界全守住（files=145 · pi.skills=15 · 零 `.agents` 引用），case61 含 T758 三向变异必红+还原复绿，目标门禁 `check`（rc=0 · roles=7 · files=145）、`check:agents`（rc=0）、`--case 61/06/42/98`（全 PASS，FAIL=0）均通过，例数 87 / functions=384 / files=145 不变，diff 严格限定允许 6 文件，未做分支修剪/删除、未跑全量、未发布。
