# 缺陷台账 · T743（更新产品基线并发布 v0.67.0）

- 任务：T743 · 更新：2026-12-31 · Owner：qa
- 被测基线：分支 `feat/603-release-v0.67.0` · 复验 HEAD `dd25fbc`（初始验收 `0f82087`）
- 关联产物：`kickoff.md` · `prd.md` · `qa-verify.md` · T744 `fix-note.md` / `qa-verify.md`

> 首轮发布前全量（`0f82087`）暴露 3 例失败（84/87 PASS，FAIL=3）；根因同属 T742（18af708）默认角色模型落地后既有全量用例未适配。已由 T744（Issue #605，fix P1）修复并合入 main（`947c322`，QA 复验 `92c5863`），T743 复验全量（`dd25fbc`）87/87 PASS，三条缺陷复验关闭。

## 缺陷清单

### DEF-T743-01

- 严重级别：P1
- 状态：Closed（Fixed `947c322` → Verified `92c5863` → T743 全量复验 `dd25fbc` 87/87）
- owner：rd-infra
- 发现时点：QA · 2026-12-31
- 现象与判据：首轮全量用例 24 FAIL（1 断言）——`tests/t4/cases/24-ensure-card-per-target.sh` AC2① 期望 `uiux-designer` 命令行不含新增参数，实际因 T742 包内默认模型多了 `--model qwen3.8-flash`。`--case 24` 可复现。
- 期望修复：测试期望同步 T742 默认模型口径（`uiux-designer` 带 `--model qwen3.8-flash`），不削弱 `--append-system-prompt`/路径通道断言。
- 关闭条件：用例 24 PASS 且回归全量 `test:t4:full` 绿；QA 复验。
- 复验证据：T744 修复 `947c322`（测试期望含 `--model qwen3.8-flash`，保留逐字重建/路径通道/变异）；QA 复验 `92c5863`（`--case 24` PASS · 79 断言 · FAIL=0）；T743 复验全量 `/tmp/t743-t4-full-rerun.log` rc=0 · 87/87 PASS（case 24 PASS）。**Closed**。

### DEF-T743-02

- 严重级别：P1
- 状态：Closed（Fixed `947c322` → Verified `92c5863` → T743 全量复验 `dd25fbc` 87/87）
- owner：rd-infra
- 发现时点：QA · 2026-12-31
- 现象与判据：首轮全量用例 18 FAIL（2 断言）——I2 设 `NAO_MODEL_WHITELIST='a,,b'` 期望 `warn=1` 且 `check rc=0`；T742 后 `check` 按既有 P3 校验默认模型白名单，3 个包内默认模型不在 `a,,b` ⇒ 输出 `✗ … 不在白名单` 并 `rc=1`（`.agents/scripts/fleet/lib/check.sh:1266-1274`）。
- 期望修复：用例 18 I2 白名单夹具纳入 3 个默认模型（或等价双态），保留 `warn=1` + `codegraph !` 不掩蔽 + `rc=0`；不改 check 语义。
- 关闭条件：用例 18 PASS 且回归全量 `test:t4:full` 绿；QA 复验。
- 复验证据：T744 修复 `947c322`（白名单夹具加入 3 个默认模型，保留原判据）；QA 复验 `92c5863`（`--case 18` PASS · 67 断言 · FAIL=0）；T743 复验全量 `/tmp/t743-t4-full-rerun.log` rc=0 · 87/87 PASS（case 18 PASS）。**Closed**。

### DEF-T743-03

- 严重级别：P1
- 状态：Closed（Fixed `947c322` → Verified `92c5863` → T743 全量复验 `dd25fbc` 87/87）
- owner：rd-infra
- 发现时点：QA · 2026-12-31
- 现象与判据：首轮全量用例 32 FAIL（19 断言）——真 herdr+真 pi 夹具私有 `PI_CODING_AGENT_DIR` 无凭据；T742 后 `ensure rd-fe`/`qa` 默认带 `--model`，pi 启动失败（独立复现 `No matching provider is authenticated`），就绪门超时并连带布局/幂等/忙闲/几何场断言。
- 期望修复：测试夹具预置私有测试凭据（不写用户 `~/.pi`、不联网）并按需关闭 pm 版本自检投递，保留真 herdr+pi 生命周期与布局断言；不改生产默认模型语义。
- 关闭条件：用例 32 PASS 且回归全量 `test:t4:full` 绿；QA 复验。
- 复验证据：T744 修复 `947c322`（私有 `settings.json`/`auth.json` 假 key + `NAO_UPDATE_ON_ENSURE=0`，纯新增 11 行，原断言零删改）；QA 复验 `92c5863`（`--case 32` PASS · 97 断言 · NOTE=1 白名单）；T743 复验全量 `/tmp/t743-t4-full-rerun.log` rc=0 · 87/87 PASS（case 32 PASS）。**Closed**。

## 观察（非缺陷）

- `.nao-fleet/product.md:54` 的 no-prose 审计总字节数字原为 T741 审计快照值 `139 文件 / 1,389,288 字节`（T741 审计报告原文一致；当前 `.agents/**` 因 T742 `roles.yaml` 7 行注释为 `1,389,649` 字节，差 361 字节；agent-facing `94 / 527,742` 一致）。**已解决**：`dd25fbc` 已将 product.md 该处标注为 `只读审计 T741 快照：139 文件 / 1,389,288 字节`（仍 105 行 / 10 章 / 无表格），语义准确，无需再改。

## 状态流转

| 状态 | 触发者 | 触发条件 | 证据 |
| :--- | :--- | :--- | :--- |
| Open | QA / PM | 发现缺陷并入库 | 现象与判据 |
| Fixed | RD | 同任务分支修复并回执 | 返工回执 + 修复 commit |
| Verified | QA | 复验通过 | 复验回执 + commit/命令/结果 |
| Closed | QA / PM | QA 报告或 PM 验收确认 | `qa-verify.md` / 验收记录 |
| Won't Fix | PM | 用户/范围确认不改 | 理由 + 确认人 |
