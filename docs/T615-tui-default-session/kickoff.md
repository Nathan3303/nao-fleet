# 修复卡 · T615（herdr TUI 默认会话下 ensure 必失败）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T615 · Issue [#324](https://github.com/Nathan3303/nao-fleet/issues/324) · 分支 `fix/324-tui-default-session` |
| 目标（一句话） | herdr TUI 默认会话（无 `HERDR_SESSION` + socket 在配置根）下 `ensure/status` 可用；命名会话、非 pane、非法名、越界 socket 仍 fail loud |
| 现象 | herdr TUI **默认会话** pane 里 `ensure pm` ⇒ exit 3「需要 herdr 会话：HERDR_SESSION=<空>」 |
| 复现 | 该 pane 的 `env \| grep HERDR`：`HERDR_ENV=1` · `HERDR_PANE_ID=w8:p1` · `HERDR_SOCKET_PATH=~/.config/herdr/herdr.sock` · **无 `HERDR_SESSION`**；`herdr --version` 0.9.5；`herdr session list` 的 default 会话 socket 就在配置根 |
| 回退 | `git revert` 合并提交；期间绕过 = 用 `herdr --session <名>` 命名会话，或切 app 后端 |
| 要修的判据 | ① `HERDR_SESSION` 缺失/空 ⇒ 视为 default（现在直接 exit 3）② default 的 socket 判据应接受 `<root>/herdr.sock`（现在只认 `<root>/sessions/<s>/*`）③ 拼 `herdr --session` 的地方在 default 时要省略该参数（空值传 CLI 会炸） |
| AC 指针 | Issue [#324](https://github.com/Nathan3303/nao-fleet/issues/324) 正文「## AC」；用例 `tests/t4/cases/66-herdr-default-session.sh` |
| 待澄清 / 待拍 | **已拍（用户 2026-12-02）**：批准开工（按实测修默认会话判据）· **待拍**：无 |
| 设计类 | 不适用（CLI 判据对齐，无界面/交互/视觉） |
| 用户确认结论 | **2026-12-02 用户批准开工** |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 arch：改动是把既有判据对齐 herdr 实测行为，无选型）<br>1. **`pm`**：写清三处判据与期望、定「先红后绿」与回退口径<br>2. **`rd-infra`**：先加用例见红，再改 `term-herdr.sh` / `core.sh` 的会话取值，最后文档同步<br>3. **`qa`**：核红→绿两次运行、命名会话与 app 后端无回归、非 herdr 环境仍 fail loud |
| 门禁 | `check` rc=0 · 新用例「先红后绿」两次运行记录 · 目标用例（新 + 既有 herdr 前提类）· 发版前全量 |
| 红线 | 不改 app 后端行为 · 不放宽「非 herdr 环境」与「非法会话名」的 fail loud · 不夹带重构（只碰修复路径）· 不 push main |
| 发布节奏 | 随下一个 PATCH（或下批 feat 一起） |
