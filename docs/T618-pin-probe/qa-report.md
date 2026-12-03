# T618 QA 验收报告 —— check「声明缺失 / 未物化」探针（Issue #333）

- 状态：已定稿（待 PM 验收） · 更新：2026-12-03 · Owner：qa
- 被验对象：`fix/333-pin-probe-rd @ 1bbd2bd`（返工后；首轮 e6b2d2e 的 S6 缺陷已修）
- 指针：Issue #333 · `docs/T618-pin-probe/kickoff.md`

## 结论

**放行**。S6（非舰队仓仅编辑器 `.pi/.gitignore`）已由「误报 2 条」修到 **0 条**；S1–S4 三态回归正常；承重变异（把「.gitignore 存在」加回判据）会使 S6 重新变 2 条、新增 A10f **FAIL 2 项**。`check` rc=0 · files=76（当前分支实测）。

## 三态 + 零输出（自造仓，未复用 RD 夹具）

- **S6（首轮打回项）PASS**：git 仓 + `.pi/.gitignore` 内容 `*.log`、无其它痕迹 ⇒ `.pi` warn **0**、`check` 全文 `grep -c nao-fleet` = **0**、rc=0。
- **S1 PASS**：机制块、无 settings ⇒ `warn=1`（「缺失或未声明…重装：pi install --local npm:nao-fleet@<版本>」）；rc=0。
- **S2 PASS**：声明 9.9.9、无 `.pi/npm` ⇒ `warn=1`（「未物化…运行：pi update --extensions」）；rc=0。
- **S3 PASS**：声明 9.9.9 / 实得 0.0.1 ⇒ `warn=1`（版本不符），**未物化=0**；rc=0。
- **S4 PASS**：正常仓 ⇒ `.pi` warn **0**、rc=0。
- **S5（回归）PASS**：普通 git 仓（无 `.pi`） ⇒ 0 条、全文无 `nao-fleet`、rc=0。
- 根因闭环：`declared` 仅在 ①`npm:nao-fleet` 声明 ②机制标记块 ③`.pi/nao-fleet.sh` ④`.pi/npm` 物化 时置 1；`.pi/.gitignore` **存在本身不再算证据**。

## 承重自证（变异）

- 副本把「`.pi/.gitignore` 存在即 `declared=1`」加回 ⇒ S6 重新出现 2 条（「声明缺失」+「未覆盖」）；`--case 65` 的 **A10f FAIL 2 项**（`warn 0 期望=0 实际=2`、全文不得出现 `nao-fleet` 期望 0 实际 2）⇒ 新用例承重、非空转。
- （首轮另两条变异 M1「任何仓都报」/ M2「永不报」仍成立，分别咬住 A10e/A10a。）

## 门禁与文档

- `check`：rc=**0** · roles=7 · **files=76**（当前分支；PM 合并前 rebase 后以届时实测为准）。
- `--case 65` PASS（27.1s，含 A10a–f）· `--case 06` PASS（88.3s，NOTE=2 白名单）· `--case 53` PASS（30.5s）。
- `README.md:79` 与 `docs/INSTALL.md:68–70` 仍完整写明「settings 被删/换机/新 clone ⇒ 重装一次；缺它时入口仍可跑，但技能与扩展不加载；check 给 warn」。
- 改动面：`check.sh` 7 行（谓词收紧）+ `cases/65` +6（A10f）；无归档改动。

## 未覆盖与理由

- 真 `pi` 会话验证「缺声明时技能不加载」：以探针语义 + T617 的 `pi skills list` 事实链覆盖，未再起会话。
- 不跑全量（按派单；改动仅 warn-only 探针 + 用例）。

- 修订：2026-12-03 首版（S6 打回）；2026-12-03 二版（1bbd2bd 复验：S6 关闭、放行）。
