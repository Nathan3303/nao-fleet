# 缺陷台账 · T743（更新产品基线并发布 v0.67.0）

- 任务：T743 · 更新：2026-12-31 · Owner：qa
- 被测基线：分支 `feat/603-release-v0.67.0` · 提交 `0f82087`
- 关联产物：`kickoff.md` · `prd.md` · `qa-verify.md`

> 本轮三条均来自发布前全量 `npm run test:t4:full`（rc=1，84/87 例 PASS，FAIL=3）。根因同属 **T742（18af708）默认角色模型落地后既有全量用例未适配**，非 T743 三文件（package/package-lock/product.md）引入；按 T743 红线 QA 不改测试，修复归口待 PM 指派。

## 缺陷清单

### DEF-T743-01

- 严重级别：P1
- 状态：Open
- owner：rd-infra
- 发现时点：QA · 2026-12-31
- 现象与判据：`npm run test:t4:full` 用例 24 FAIL（1 断言）——`tests/t4/cases/24-ensure-card-per-target.sh` AC2① 期望 `uiux-designer` 命令行不含新增参数，实际因 T742 包内默认模型多了 `--model qwen3.8-flash`：
  `< cd … && export CODEGRAPH_TELEMETRY=0 && exec pi --name uiux-designer --model qwen3.8-flash --append-system-prompt …`（期望行无 `--model`）。`bash tests/t4/run.sh --case 24` 可复现（1 项断言未过）。
- 期望修复：测试期望同步 T742 默认模型口径（`uiux-designer` 带 `--model qwen3.8-flash`，或无默认角色用于该逐字重建断言；不削弱 `--append-system-prompt`/路径通道断言）。
- 关闭条件：用例 24 PASS 且回归全量 `test:t4:full` 绿；QA 复验。
- 复验证据：待复验。

### DEF-T743-02

- 严重级别：P1
- 状态：Open
- owner：rd-infra
- 发现时点：QA · 2026-12-31
- 现象与判据：`npm run test:t4:full` 用例 18 FAIL（2 断言）——I2 设 `NAO_MODEL_WHITELIST='a,,b'` 期望仅一条空白项 warn、`warn=1` 且 `check rc=0`；自 T742 `.agents/roles.yaml` 写入 3 个包内默认模型后，`check` 按既有 P3 校验默认模型是否在白名单（`.agents/scripts/fleet/lib/check.sh:1266-1274`）判 3 个默认模型不在白名单，输出 `✗ … 不在白名单` 并 `rc=1`，故 `warn=1` 缺失且 rc=1。`bash tests/t4/run.sh --case 18` 可复现（2 项断言未过）。
- 期望修复：同步用例 18 I2 夹具/期望——白名单包含 3 个包内默认模型（或明确覆盖白名单校验用例的双态），保留「codegraph ! 不掩蔽真 warn、warn=1、rc=0」原判据；不改产品校验语义。
- 关闭条件：用例 18 PASS 且回归全量 `test:t4:full` 绿；QA 复验。
- 复验证据：待复验。

### DEF-T743-03

- 严重级别：P1
- 状态：Open
- owner：rd-infra
- 发现时点：QA · 2026-12-31
- 现象与判据：`npm run test:t4:full` 用例 32 FAIL（19 断言）——真 herdr+真 pi 夹具使用私有 `PI_CODING_AGENT_DIR`（仅预置 `defaultProjectTrust=always`、无 provider 凭据）；T742 后 `ensure rd-fe` / `ensure qa` 默认追加 `--model glm-5.3-flash` / `--model deepseek-v4.1-flash`，pi 在该私有 agent-dir 启动失败（独立复现：`PI_CODING_AGENT_DIR=<tmp> pi -p --model glm-5.3-flash …` → rc=1，stderr `Error: Model "glm-5.3-flash" is ambiguous across providers … No matching provider is authenticated.`），就绪门 5s 超时（`ensure` 摘要非 2/0/0、rd-fe 未拉起、幂等/close 忙闲/60×20 与 40×8 场连带失败）；无默认模型的 pm 正常。`bash tests/t4/run.sh --case 32`（及 `T4_KEEP_CACHE=1`）可复现（19 项断言未过）。
- 期望修复：测试夹具适配默认模型（如在私有 agent-dir 预置测试 auth/provider 或按测试目标覆盖模型），保留真 herdr+真 pi 生命周期与布局断言；不改生产默认模型语义。
- 关闭条件：用例 32 PASS 且回归全量 `test:t4:full` 绿；QA 复验。
- 复验证据：待复验。

## 观察（非缺陷，不阻断，供 PM 决定是否顺手刷新）

- `.nao-fleet/product.md:54` 引用 T741 只读审计数字「139 文件 / 1,389,288 字节」；T741 审计报告（`.nao-fleet/tasks/T741-context-subtract-no-prose/no-prose-audit.md`）原文即此值，但 T742 向 `.agents/roles.yaml` 增 7 行注释（+361 字节），当前 `.agents/**` 实为 139 文件 / 1,389,649 字节（`find .agents -type f -printf '%s\n' | awk '{s+=$1} END {print s}'`）；agent-facing `94 文件 / 527,742 字节` 与当前一致。数字属审计快照引用、非当前值主张，建议下次基线更新时改为当前值或标注快照日期。

## 状态流转

| 状态 | 触发者 | 触发条件 | 证据 |
| :--- | :--- | :--- | :--- |
| Open | QA / PM | 发现缺陷并入库 | 现象与判据 |
| Fixed | RD | 同任务分支修复并回执 | 返工回执 + 修复 commit |
| Verified | QA | 复验通过 | 复验回执 + commit/命令/结果 |
| Closed | QA / PM | QA 报告或 PM 验收确认 | `qa-verify.md` / 验收记录 |
| Won't Fix | PM | 用户/范围确认不改 | 理由 + 确认人 |
