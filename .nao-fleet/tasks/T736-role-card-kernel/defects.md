# 缺陷台账 · T736（角色卡内核优化）

> 状态流转：Open → Fixed（RD 回执）→ Verified（QA 复验）→ Closed（QA 报告/PM 验收）。

- 任务：T736 · 更新：2026-12-30 · Owner：qa
- 被测基线：分支 `feat/589-t736` · 提交 `daaa6eb`（初验 `c1bfa48`）
- 关联产物：`kickoff.md` · `prd.md` · `qa-verify.md`

## 缺陷清单

### DEF-T736-01

- 严重级别：P1
- 状态：Closed
- owner：rd-infra
- 发现时点：QA 独立验收 · 2026-12-30
- 现象与判据：uiux 卡节号重排（原 §二输入/§三交付物/§四降级/§五闸门/§六原型/§七红线/§八清单 → 现 §二交付物/§三降级/§四闸门/§五原型/§六红线/§七清单）后 5 处引用失配：
  1. `.agents/checklists/uiux-designer.md:7` 写 `uiux-designer.md §七`（应为 §六 硬性红线）。
  2. `.agents/checklists/deliverable-docs.md:155` 写 `uiux-designer.md §五`（应为 §四 BR2/BR2a 闸门）。
  3. `.agents/skills/uiux-design.md:24` 写 `uiux-designer.md §三`（应为 §二 交付物/图源信息）。
  4. `.agents/prompts/product-manager.md:74` 写 `uiux-designer.md §五`（应为 §四）。
  5. `.agents/prompts/uiux-designer.md:23` 卡内 `（§五）`（应为 §四）。
- 期望修复：5 处引用改为新节号；按角色卡纪律 bump PM/uiux version 并广播；case 61 版本期望同步；全仓 `uiux-designer.md §` 无遗留失配。
- 关闭条件：5 处引用核对正确 + case 61/06/17/75/98 与门禁全绿，由 QA 复核。
- 复验证据：`daaa6eb`（6 files +9 −9）修复 5 处引用；PM version 56→57、uiux 10→11（updated 2026-12-30、role 不变），case 61 期望同步 57/11；grep 全仓 `uiux-designer.md §` 仅余 6 处均指向正确章节（checklist §六、deliverable-docs §四、pm-routing §一、uiux-design §二、PM 卡 §四、uiux 卡内 §四）；广播 `card pm v57` / `card uiux-designer v11` 已发本仓在线 pm（PM 已收到）；复验门禁：check rc=0（roles=7 files=139）· check:agents rc=0 · docs build rc=0 / check:links rc=0（127/327）· user-view-check rc=0（40）· case 61 PASS=90 · 06 PASS=401/NOTE=2 · 17 PASS=49 · 75 PASS=27 · 98 PASS=169 · 触达 42 PASS=45 / 18 PASS=67 / 24 PASS=78 / 60 PASS=36（全 FAIL=0）；行数 pm142 / uiux80 达标。

## 状态流转

| 状态 | 触发者 | 触发条件 | 证据 |
| :--- | :--- | :--- | :--- |
| Open | QA | 独立验收发现 5 处引用失配 | `qa-verify.md` 初验（`73e06a2`）· 文件:行 |
| Fixed | rd-infra | 同任务分支修复并回执 | `daaa6eb`（6 files +9 −9）+ 广播回执 |
| Verified | QA | 逐条核对 5 处 + 全仓 grep + 门禁/用例复跑通过 | 本文件复验证据 + `qa-verify.md` 复验段 |
| Closed | QA | QA 复验报告确认放行 | `qa-verify.md`（放行） |
