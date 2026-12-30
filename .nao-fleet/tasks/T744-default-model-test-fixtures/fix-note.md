# 修复说明 · T744（T742 默认角色模型落地后全量用例 18/24/32 夹具/期望未适配）

- 状态：待 QA 复验 · 更新：2026-12-31 · Owner：rd-infra
- 指针：`kickoff.md` · 缺陷依据 `.nao-fleet/tasks/T743-release-v0.67.0/defects.md`（DEF-T743-01/02/03）

## 现象

T742（包内默认角色模型 qa=deepseek-v4.1-flash / rd-fe=glm-5.3-flash / uiux-designer=qwen3.8-flash）落地后，发布前全量测试用例 18/24/32 失败（分别 2 / 1 / 19 项断言），与 T743 改动无关。

## 根因

- **case 24**：AC2① 逐字重建 `uiux-designer` 命令行仍按旧口径期望无 `--model`，实际新增 `--model qwen3.8-flash`。
- **case 18**：I2 的 `NAO_MODEL_WHITELIST='a,,b'` 未包含 3 个包内默认模型；`check` 按既有 P3 校验输出默认模型不在白名单并 `rc=1`，`warn=1` 与 `rc=0` 断言连带失败（校验语义本身正确，无需改）。
- **case 32**：真 herdr + 真 pi 夹具使用私有空 `PI_CODING_AGENT_DIR`（无 provider 凭据），包内默认模型在 pi 解析为 ambiguous / 未认证，`rd-fe` / `qa` 启动失败就绪门超时，连带 19 项生命周期与布局断言失败；无默认模型的 `pm` 原本正常。

## 改动点

- `tests/t4/cases/18-codegraph-state.sh`：I2 白名单同步加入 3 个包内默认模型（`a,,b,deepseek-v4.1-flash,glm-5.3-flash,qwen3.8-flash`），保留空条目恰 1 条真 warn 与 `codegraph !` 不掩蔽原判据；不改产品校验语义。
- `tests/t4/cases/24-ensure-card-per-target.sh`：`expected_inner` 增可选 `model` 参数（位置与 `host-pi.sh` 一致：`--name` 后）；AC2① 显式断言并逐字重建 `--model qwen3.8-flash`；保留 `--append-system-prompt` 文件存在、提示正文与目标卡逐字一致、`--card` 路径通道与 AC3 变异负控。
- `tests/t4/cases/32-real-herdr-roundtrip.sh`：私有 `PI_CODING_AGENT_DIR` 预置测试 provider 凭据（仅 opencode-go 假 key，不联网、不写用户 `~/.pi`）并加夹具自检断言；60×20 / 40×8 几何场同样预置；测试环境关闭 `NAO_UPDATE_ON_ENSURE`（避免假凭据消费 pm 版本自检提示导致会话结束）。保留真 herdr + 真 pi 生命周期、布局、幂等、close 忙闲与负控断言。

## 为何不改别处

- 生产默认模型语义（`roles.yaml`）、`check` 白名单校验、`ensure`/spawn 命令拼接均不改；仅改测试夹具/期望，避免为测试绕过真实产品行为。
- 未改文档/版本号/product.md/历史任务/notes；未放宽任何既有断言。

## 回归证据（先红后绿）

- **修复前（当前分支基线）**：
  - `bash tests/t4/run.sh --case 18` → FAIL（2 项断言未过；SKIP=0 · DEGRADE=0 · NOTE=0）
  - `bash tests/t4/run.sh --case 24` → FAIL（1 项断言未过；SKIP=0 · DEGRADE=0 · NOTE=0）
  - `bash tests/t4/run.sh --case 32` → FAIL（19 项断言未过；SKIP=0 · DEGRADE=0 · NOTE=1 白名单）
- **修复后**：
  - `--case 18` → PASS（67 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0）
  - `--case 24` → PASS（79 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0）
  - `--case 32` → PASS（97 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=1 白名单 `backend-gate`）
  - `--case 74` → PASS（39 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=0，默认模型语义不变）
  - `--case 06` → PASS（401 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=2 白名单，files=139 / functions=384 守恒）
  - `bash .agents/scripts/nao-fleet.sh check` → rc=0 · `check: OK · roles=7 · files=139`
  - `npm run check:agents` → rc=0
- **变异/反证**：
  - case 24：临时副本去掉 `--model` 拼接（不改真脚本）⇒ 用例翻红 2 项（`--model` 显式断言 + 逐字重建 diff），恢复后复绿。
  - case 18：白名单退回 `a,,b` ⇒ I2 两条断言翻红（warn=1 缺失、rc=1），恢复后复绿。
  - case 32：无测试凭据时旧红复现（19 项失败）；补凭据后真 herdr+真 pi 启动 `rd-fe`（glm-5.3-flash）与 `qa`（deepseek-v4.1-flash）通过，原有 T584 无 settings 反证与桩 pi 不就绪反证仍红/通过。
  - 全量 `npm run test:t4:full` 留给 T743 复验轮（QA，只跑一次不并行）。

## 回滚与影响面

- 回滚：revert 本任务提交即可恢复旧测试夹具/期望（生产行为零影响）。
- 影响面：仅 `tests/t4/` 三个用例文件；无生产代码/脚本/角色卡/文档/版本变更。
