# P0b 实施清单（已实施）

- 状态：已实施 · 更新：2026-12-10 · Owner：rd-infra
- 前置：P0a（PR [#387](https://github.com/Nathan3303/nao-fleet/pull/387)）已合并（squash `4e9de8c`）；本分支已落到 main。
- 依据：`prd.md` §七（AC2/AC4/AC5/AC6/AC8/AC9）· `adr-host-adapter.md`（D3 / D4）
- 目标：就绪与忙闲判据去 pi 化；双档（strict 默认 / `NAO_READY_LENIENT` 显式降级）；pi 行为零漂移。

## 0. 前置检查

- `hosts.yaml` 已含 `hook_authority`（P0a 落）。
- P0b 不新增 `.agents` 文件 ⇒ `check` 的 `files=103` 不变。
- `functions.txt` 294 → 297（新增 3 个私有函数）。
- 回归红线：`--case 29 / 30 / 31 / 41 / 69` 必须逐字通过。

## 1. 就绪判据（`term-herdr.sh`）

- `_term_herdr_ready_state` 新增状态位：
  - `_TR_KIND`：从 `agent list` 对象取 `agent_session.agent`（`_term_json_str "$obj" agent`）；空则回落前台进程名。
  - `_TR_LABEL`：目标 pane 的 label（由调用方传入，见下条）。
  - `_TR_AUTH`：`agent_session` 非空**且** `screen_detection_skipped == true`。
- 谓词改为四个问题：
  - `_host_kind_matches "$HOST" "$_TR_KIND" "$_TR_FG"`
  - `_host_name_evidence "$HOST" "$_TR_ARGV" "$_TR_LABEL" "$want"`
  - `_TR_STAT == idle` 且 `_TR_SEQ >= 1`
  - strict：再加 `_TR_SESS == 1 && _TR_SKIP == 1`；lenient：跳过这两条，**不跳过 seq**。
- 身份证据（D4）：
  - pi：沿用 argv `--name`（现状）。
  - 非 pi：用 label == `want`（fleet 起会话时已写 label）。
  - 实现优先「传参」：`_term_herdr_wait_ready` / `_term_herdr_spawn` 已有 label，向下传一层；不改 `term.sh` 对外签名。
- 诊断文案（`_term_herdr_wait_ready`）：
  - 期望 kind 从 `HOST_CAP["$HOST.kind"]` 取，不再写死 pi。
  - strict 缺 hook ⇒ 给 `herdr integration install <integration>`。
  - lenient 成功 ⇒ 恰一条 warn，并把 `ready_mode=lenient` 写入 sidecar。
- `_term_herdr_trust_hint`：仅当 `HOST_CAP["$HOST.kind"] == pi` 时探测。

## 2. 在线 / 忙闲（`term-herdr.sh`）

- `_term_herdr_facts`：`pname == "pi"` 改成宿主 binary/kind 匹配；保留原始前台名用于诊断。
- 统一谓词：`_term_herdr_project5` / `_term_herdr_liveness` / `_term_herdr_row_verdict` 三处共用「本宿主 agent 在」的判断，避免「status 说 alive、close 说 dead」。
- 忙闲：`CLOSE_BUSY_PATTERN`（`core.sh`，目前只定义未引用）删除；`intercom_status_for` 第二信号仅当宿主 `structured_reply=native` 时启用，否则只认 `agent_status`。
- `status -v`：显示 `host=<kind>` 与 `ready_mode`；5 列投影不变。

## 3. app 后端（`term-app.sh`）

- `_term_app_wait_ready`：`status.app == "pi"` → `_host_kind_matches`；保留 `state=finished` / `exit_code` 立即失败（T635 成果）。
- `_term_app_project5` / `_term_app_liveness`：同上统一谓词。
- 夹具 `hc-double` 已有 `status_app` 旋钮，无需改。

## 4. 宿主辅助（`host.sh` · 新增 3 个私有函数）

- `_host_kind_matches <host> <detected> <fg>`：`detected == kind` 或 `fg == binary` ⇒ 0。
- `_host_name_evidence <host> <argv> <label> <expected>`：argv 非空 ⇒ 比 argv；否则比 label。
- `_host_ready_lenient_enabled`：`NAO_READY_LENIENT ∈ {1,true,yes}` ⇒ 0。
- 实施偏差：未新增 `host_ready_strategy`；`hook_authority=false` 的拒绝逻辑内联在 `cmd_ensure`（少一个函数）。
- `hosts.yaml` 新增 `name_evidence: argv | none`。**非 pi 的身份证据在 P0b 暂不做**（`none`）：就绪门已有
  pane id + kind + session + idle + seq；label 交叉校验留到 P2 评估（避免每轮多一次 `pane list`）。

## 5. 夹具与用例

- `herdr-double.cjs`：
  - 新增 `agent_kind`（默认 `pi`）⇒ 驱动 `agent_session.agent`。
  - 缺 hook 用既有 `pi_skip=false` 模拟；宿主侧 `hook_authority=false` 由测试内改 `hosts.yaml` 提供。
  - 保留 `pi_*` 旧旋钮别名，不破 29/30/31。
- 新增用例（实际：合并为一例 `tests/t4/cases/71-host-ready-modes.sh`，减少重复起场；运行器登记在 `FAST_SKIP_DOUBLE`）：
  - **① kind mismatch**：`agent_kind=claude` + host=pi ⇒ 红，点名「期望 pi / 实际 claude」。
  - **② lenient 双态**：`hook_authority=false`；未开 ⇒ 拒绝拉起；开 ⇒ 绿 + 恰一条 warn。
  - **③ 防假在线**：lenient + `seq=0` ⇒ 仍然红。
  - **④ 静态面**：`ensure` 零内联 `exec pi`；`term-*` 的 `== "pi"` 只剩 pi 专属分支。

## 6. 闸门

```bash
bash tests/t4/run.sh --case 29 --case 30 --case 31 --case 41 --case 69
bash tests/t4/run.sh --case 71 --case 72 --case 73 --case 74
bash .agents/scripts/nao-fleet.sh check
npm run test:agents
```

- 静态面：`grep -rn '"pi"' .agents/scripts/fleet/lib/term-*.sh` 只剩能力查表 / pi 专属文案分支；`grep -c 'exec pi' ensure.sh` = 0。
- `functions.txt` total 297；`cases/06` 断言同步 297（files 仍 103）。
- 全量 `npm test` 归 QA。

## 7. 风险

- lenient **不得**放松 `state_change_seq >= 1`（T635 假在线的根因）。
- 非 pi 无 argv 交叉校验，身份证据弱化；`status -v` 必须明示。
- `done` 在不同宿主语义不同，不能当终态。
- 不改 `term.sh` 的对外签名：label 走参数或 sidecar，避免影响后端门面契约。

## 8. 不做

- 不接真实第二宿主（P2）。
- 不改 `roles.yaml` / 开工卡派驻（P3）。
- 不改 `AGENTS.md` 的「仅 pi」红线。
