# 任务状态（PM 维护，运行时事实）

> 每次派发 / 回执 / 验收 / 抢占后更新本文件；PM 会话重开（`ensure --force`）后**先读本文件重建状态**再继续调度。
> 历史见 `docs/tasks-archive.md`；权威来源 = `docs/prds/` 与 `docs/releases/`；本文件只记**运行时**状态，保持精简。
> 归档动作 = 从「进行中」**删除** + 归档墙**新增**（同一 id 同时出现在两处会因 `arch` 优先被判 **`closed`**，`close` 闸门保护静默消失）。

> **结构（T629 起）**：`## 批次索引` 一行对应一条归档批次；**活批次**各自一个 `## <任务号> · <slug>` 段，内含 5 列看板表（`| 任务号 | 状态 | 持有者 | 卡点 | 分支 |`）；任务进入 `已合并`/`已发布`/`已关闭` ⇒ **完成即收**：删看板行，只留索引一行（`kickoff.md` 本体保留）。
> **台账不存可派生事实**：sha / ahead 数 / 最后提交时间一律现算（`nao-fleet.sh tasks status`），不写进表格。
> 正文（字段集 / 表头 / 状态值域 / 完成即收 / 归档规则）单源：`.agents/checklists/deliverable-docs.md` §十一；`check` 台账探针 warn-only，「删一行必须红」由 `tests/t4/cases/54` 承载，`tasks` 三子命令由 `tests/t4/cases/67` 承载。

## PM 接续快照（会话重开后**先读本区**）

- **当前阶段**：**v0.47.0 待发布**（2026-12-10）——发版材料已合入（宿主适配层 P0 + 文件邮箱 P1）；tag / Release 后由用户执行 `npm publish`。上一版：**v0.46.1 已发布并核验**（2026-12-09）——tag `v0.46.1` → main `6007f76`。更早：**v0.46.0 已发布并核验**（2026-12-08）——tag `v0.46.0` → main `83b2b64` · Release 已建 · `latest = 0.46.0` · `dist.integrity` 与本地 tarball 逐字节一致（`sha512-KiykkCQ…Bbg==` · 389,293 B）。本版内容 = **T634**（新命令 `start`：先 `check` 红即停，再 `ensure pm`；固定只起 pm）+ **T633**（t4 基建五件修复 + runner 认 `BLOCKED`）+ 删除「上下文超 40% 重开」触发点。QA 门禁 full-2 `PASS · SKIP=0 · DEGRADE=0 · NOTE=17` 全白名单；full-1 唯一红（`cases/32` ⑧）已判环境假红并登记观察项 `M20261208-t4-homepath-flake`。本批收口（状态行回填 + 归档 + 索引 + 观察项）**已在工作区未提交**（本机 ssh-agent 失效，SSH push 不通；改用 HTTPS 同步）。**未做**：下游六仓未升版；Issue #373/#375 待发布节点关闭。上一版 **v0.45.0 已发布并核验**（tag → `d0162ec` · `latest=0.45.0` · integrity 与本地 tarball 逐字节一致 `sha512-Nj4p…K2qUw==` · 387,811 B）。**2026-12-07 会话全灭一次**（RD 进程被杀），本快照已按 git 重建。上一版：**v0.44.0 已发布并核验**（tag `v0.44.0` → main `19c164b`；`dist-tags.latest = 0.44.0`；`dist.integrity` 与本地 tarball **逐字节一致** · `sha512-zSOVbQ…Wjw==` · 387,749 B）。本版两单：**T629** 台账收窄为 5 列看板 + 只读 `tasks` 命令（git 作进度证据层）+ 断电战况重建规程；**T630** 修 t4 仿真 app 形态未清宿主 `HERDR_*`（默认后端下发布闸门此前不可达）。
- **下游仓**：**六仓已于 2026-12-06 升至 0.44.0**（`nao-guesthouse` / `nao-omarchy-plugins` / `nao-poker` / `nao-todo` / `nao-todo-server` / `nue-ui`；走 `pi install -l npm:nao-fleet@0.44.0`，pin 在 `.pi/.gitignore` 覆盖内 ⇒ **零提交**；六仓 `check` 全 rc=0）。**`nao-poker`（5 会话）与 `nao-todo`（1 会话）仍是旧卡**，重开才载入 0.44。同日清掉 3 个空壳 `.agents/`（`nao-guesthouse` / `nao-omarchy-plugins` / `nao-todo-server`）；`nao-todo` 与 `nue-ui` 的 `.agents/` 是项目自有技能，**不得删**。
- **当前 PRD**：无进行中。
- **进行中**：**T644**（`feat` 通道 · Issue #412）—— 项目级运行配置 v1；**T645**（`feat` 通道 · Issue #414）—— 任务模型收敛与 `.nao-fleet`。
- **流程收口（2026-12-09）**：**M20261209-reflow-rules**（`fix` 通道 · 无 Issue · 降级分支 `nao/2026-12-09-reflow-rules` · PR #385 squash）—— 补「评审改范围回流闸」+ 八阶段表「角色参与点」，纯机制文档 +3 行，无运行时代码。
- **最新合并（2026-12-10）**：**T643**（`feat` 通道 · Issue #408 已 CLOSED · PR #410 squash `7e9dfc3`）—— 插件管理下沉宿主层（pi-only）：能力位 + 插件清单 + 文档分轨。**未发版**。
- **上一合并（2026-12-10）**：**T642**（`docs` 通道 · Issue #406 已 CLOSED · PR #407 squash `01cb5a8`）—— 理清舰队形态：首页形态段 + 文档站口径统一 + dev NODE_ENV 修复。**未发版**。
- **更早合并（2026-12-10）**：**T641**（`feat` 通道 · Issue #403 已 CLOSED · PR #404 squash `41b4a29`）—— P5 支持级别与测试矩阵（pi-only）：三档定义 + 10 行证据矩阵 + 未支持宿主显式拒绝。**未发版**。
- **更早合并（2026-12-10）**：**T640**（`feat` 通道 · Issue #400 已 CLOSED · PR #401 squash `f8dc700`）—— P4 知识层 SKILL 化（pi-only）：协议入口 SKILL + 首条读卡降级脚本 + 宿主接入指南。**未发版**。
- **更早合并（2026-12-10）**：**T639**（`feat` 通道 · Issue #397 已 CLOSED · PR #398 squash `dd570a6`）—— P3 按角色模型（pi-only）：`roles.yaml.model` + `--role-model`（按角色 > 全局 `-m` > roles.yaml）+ 开工卡「角色派驻」表。**未发版**。
- **更早合并（2026-12-10）**：**T638**（`fix` 通道 · Issue #381 已 CLOSED · PR #395 squash `a9c2afb`）—— T4 夹具同时清 `NAO_FLEET` / `NAO_SKILLS`（单点数组 + 回归用例 73）；顺手修 `cases/65` 路径名假红。**未发版**。
- **更早合并（2026-12-10）**：**T637**（`feat` 通道 · Issue #390 · PR #391 squash `36fbb09`）—— 文件邮箱基线（P1）：`nao-mail.sh` + 协议 + 用例 72；无唤醒、需轮询。**未发版**。
- **更早合并（2026-12-10）**：**T636**（`feat` 通道 · Issue #386 · P0a PR #387 squash `4e9de8c` · P0b PR #388 squash `0195444`）—— 宿主适配层：`hosts.yaml` 能力位 + spawn/prompt/logs 抽取 + 就绪判据去 pi 化 + 双档降级。**未发版**。
- **更早合并（2026-12-09）**：**T635**（`fix` 通道 · Issue #379 已 CLOSED · PR #380 squash `bb640e3`）—— `start` 判据改 `term_liveness` verdict（残留窗口不再算在线）· 就绪门识别 `state=finished`/`exit_code` 并打 `hc read` 末 10 行（检测 93ms）· `_term_app_reclaim` 候选按仓锚过滤。用例 69：修前 36/24 红 → 修后 56/0（M1–M4 四条变异实跑变红）。**未发版**（v0.46.1 待裁）。
- **未决决策**：v0.47.0 npm 发布（用户执行）；发布后回填 integrity 并升级下游六仓。
- **支持级别（2026-12-10 已拍）**：**pi 已验证**（唯一支持宿主）；其他 agent（claude / codex / opencode / commandcode / …）一律**待验证**，未接入、不承诺兼容；**P2 转观察项**，P3–P5 基于 pi 继续（P3 先做 model-only，`agent` 固定 pi）。
- **待办（发版后）**：① `M20261204-t4-cache-wipe`（t4 长跑缓存被清空的诊断）待派 ② `待立项-A`（`ensure --resume`）与 **`待立项-B`（`logs` 作接续/审计入口）** 等用户决定是否立项 ③ ~~v0.45.0 发版链~~ **已收口（2026-12-06）**：发版合并 `d0162ec` · QA 在最终 main 跑 `test:t4:full`（**用户真实 herdr TUI 实测** `RESULT: PASS · SKIP=0 · DEGRADE=0 · NOTE=17` 全白名单）· tag `v0.45.0`（annotated → `d0162ec`）· `npm publish` 由用户执行 · **核验通过** `latest=0.45.0` + integrity 与本地 tarball 逐字节一致（`sha512-Nj4p…K2qUw==` · 387,811 B） ④ 观察项 `M20261204-t4-sim-residual`（相邻未清 `HERDR_*` 的仿真入口）到期回看 ⑤ GitHub #357 对应 T630 已发版但仍 OPEN，收尾漏关。
- **下次唤醒条件**：用户执行 v0.47.0 `npm publish` 并回填核验；或要推 `T632` / `T598` / `待立项-A–D` / 发版材料。
- **收工记录（2026-12-08）**：本批已收口 —— v0.46.0 发布并核验 · 收口合并 `6832d32` · 远端分支清零 · 本轮关 Issue 3 个（#373 / #375 / #370）；**会话已回收**（`qa` / `rd-infra`，用户指示，非「常驻不回收」口径）。**台账收口仍有未提交改动**（收工后工作区保留，随下个任务 PR 入库）。**环境**：`ssh.github.com:443` 首轮连接易失败、次轮成（VPN 下稳定）；若想摆脱 ssh-agent 可用 `gh auth setup-git` 改走 token。Open Issue 只剩 #303。
- **本批拍板留痕（2026-12-04）**：① 下游升级**暂不做**（用户）② PM 会话**不重开** —— 批次终态默认重开这条本次记「不执行 + 理由：上下文仍低，重开收益低于打断成本」③ `docs/T628-mechanism-feedback/`（PRD + 开工卡）**不单独开 PR**，随任务 PR 入库 —— **已于 2026-12-06 随 T628 分支入库**（`272e1ad`）。
- **本批拍板留痕（2026-12-06）**：**台账外置方案放弃** —— 用户「如果网络出现问题，没法干活了」⇒ 台账保持「本地 md + git」为唯一事实源、**零网络依赖**（与 T629 拒「状态文件 + 渲染器」同源理由：断电/服务不可用时必须仍能读出「干到哪」）。NaoTodo 侧候选 `C20261031-agent-access` 未经处理，属**那个仓**的候选区，不在本仓推进。
- **会话体检（2026-12-03 收尾）**：`pm` 上下文约 **60%**（600k/1000k，**已超 40% 重开线**，下次开工前建议 `ensure --force pm`）；`rd-infra` ≈ 44%、`qa` ≈ 24% 常驻可复用。
- **流程纪律（本日新增/强化）**：① 开分支前确认 base、PR 前核对改动面（曾误把未验收代码带进 main）② 改到「被断言锚定」的行 ⇒ 相关用例必须进验收目标集（`cases/34` 与 `cases/28` 各踩一次）③ 分诊 ≠ 授权：仅报障不等于批准修 ④ force 类操作**先报备后执行**（RD 一次事后补报已记违规）⑤ 不得为凑预算/口径删信息，也不得用「解释句豁免」绕过 grep 判据 ⑥ 全量只在最终 HEAD 跑一次（今日作废两次，成本 45–55 min/次）⑦ **判据面覆盖 ≠ 变更类型覆盖**（T628 教训，QA 两次纠正 PM）：「只改文档/只改版本号」不是免检理由，要看**哪些用例读了这个文件** —— `docs/README.md` 被 `cases/53` 读、`prd.md` 被 `cases/36`、发版提交被 `cases/53`/`60` 读 ⇒ 放行后任何提交都触发增量复核；**放行即冻结分支**为主，例外走增量五例（≈6 min）。
- **迁移副作用备忘**：`nao-todo` 的 `npx nao-fleet@<ver>` 被该仓 `devEngines`（要求 pnpm）挡住 ⇒ 用物化包 CLI：`node .pi/npm/node_modules/nao-fleet/bin/nao-skill.js <cmd>`。

## 批次索引（已完成批次 → 归档锚点）

| 任务号 | 归档锚点 | 状态 | 完成日期 |
| :--- | :--- | :--- | :--- |
| T643 | `docs/tasks-archive.md#T643` | 已合并 | 2026-12-10 |
| T642 | `docs/tasks-archive.md#T642` | 已合并 | 2026-12-10 |
| T641 | `docs/tasks-archive.md#T641` | 已合并 | 2026-12-10 |
| T640 | `docs/tasks-archive.md#T640` | 已合并 | 2026-12-10 |
| T639 | `docs/tasks-archive.md#T639` | 已合并 | 2026-12-10 |
| T638 | `docs/tasks-archive.md#T638` | 已合并 | 2026-12-10 |
| T637 | `docs/tasks-archive.md#T637` | 已合并 | 2026-12-10 |
| T636 | `docs/tasks-archive.md#T636` | 已合并 | 2026-12-10 |
| M20261209-reflow-rules | `docs/tasks-archive.md#M20261209-reflow-rules` | 已合并 | 2026-12-09 |
| T635 | `docs/tasks-archive.md#T635` | 已合并 | 2026-12-09 |
| T634 | `docs/tasks-archive.md#T634` | 已发布 | 2026-12-08 |
| T633 | `docs/tasks-archive.md#T633` | 已发布 | 2026-12-08 |
| T631 | `docs/tasks-archive.md#T631` | 已发布 | 2026-12-07 |
| M20261204-t4-cache-wipe | `docs/tasks-archive.md#M20261204-t4-cache-wipe` | 已合并 | 2026-12-07 |
| T628 | `docs/tasks-archive.md#T628` | 已发布 | 2026-12-06 |
| T629 | `docs/tasks-archive.md#T629` | 已发布 | 2026-12-04 |
| T630 | `docs/tasks-archive.md#T630` | 已发布 | 2026-12-04 |
| T627 | `docs/tasks-archive.md#T627` | 已合并 | 2026-12-03 |
| T626 | `docs/tasks-archive.md#T626` | 已关闭 | 2026-12-03 |
| T623 | `docs/tasks-archive.md#T623` | 已发布 | 2026-12-03 |
| T622 | `docs/tasks-archive.md#T622` | 已发布 | 2026-12-03 |
| T621 | `docs/tasks-archive.md#T621` | 已发布 | 2026-12-03 |
| T620 | `docs/tasks-archive.md#T620` | 已发布 | 2026-12-03 |
| T619 | `docs/tasks-archive.md#T619` | 已发布 | 2026-12-03 |
| T618 | `docs/tasks-archive.md#T618` | 已发布 | 2026-12-03 |
| T617 | `docs/tasks-archive.md#T617` | 已发布 | 2026-12-03 |
| T616 | `docs/tasks-archive.md#T616` | 已发布 | 2026-12-02 |
| T615 | `docs/tasks-archive.md#T615` | 已发布 | 2026-12-02 |
| T613 | `docs/tasks-archive.md#T613` | 已发布 | 2026-12-02 |
| T607 | `docs/tasks-archive.md#T607` | 已合并 | 2026-12-02 |
| T612 | `docs/tasks-archive.md#T612` | 已发布 | 2026-12-02 |
| T609 | `docs/tasks-archive.md#T609` | 已发布 | 2026-12-01 |
| T606 | `docs/tasks-archive.md#T606` | 已发布 | 2026-12-01 |
| T605 | `docs/tasks-archive.md#T605` | 已发布 | 2026-12-01 |
| T604 | `docs/tasks-archive.md#T604` | 已发布 | 2026-11-30 |
| T603 | `docs/tasks-archive.md#T603` | 已发布 | 2026-11-30 |
| T602 | `docs/tasks-archive.md#T602` | 已合并 | 2026-11-29 |
| T583-C | `docs/tasks-archive.md#T583` | 已发布 | 2026-11-30 |
| T600 | `docs/tasks-archive.md#T600` | 已合并 | 2026-11-28 |
| T597 | `docs/tasks-archive.md#T597` | 已合并 | 2026-11-28 |
| T583 | `docs/tasks-archive.md#T583` | 已合并 | 2026-11-28 |
| T595 | `docs/tasks-archive.md#T595` | 已发布 | 2026-11-28 |
| T596 | `docs/tasks-archive.md#T596` | 已发布 | 2026-11-28 |
| T586 | `docs/tasks-archive.md#T586` | 已发布 | 2026-11-28 |
| T589 | `docs/tasks-archive.md#T589` | 已发布 | 2026-11-28 |
| T582 | `docs/tasks-archive.md#T582` | 已发布 | 2026-11-28 |
| T592 | `docs/tasks-archive.md#T592` | 已发布 | 2026-11-28 |
| T584 | `docs/tasks-archive.md#T584` | 已发布 | 2026-11-28 |
| T591 | `docs/tasks-archive.md#T591` | 已发布 | 2026-11-28 |
| T593 | `docs/tasks-archive.md#T593` | 已发布 | 2026-11-28 |
| T594 | `docs/tasks-archive.md#T594` | 已发布 | 2026-11-27 |
| T590 | `docs/tasks-archive.md#T590` | 已发布 | 2026-11-27 |
| T588 | `docs/tasks-archive.md#T588` | 已发布 | 2026-11-27 |
| T587 | `docs/tasks-archive.md#T587` | 已发布 | 2026-11-27 |
| T585 | `docs/tasks-archive.md#T585` | 已发布 | 2026-11-27 |
| T580 | `docs/tasks-archive.md#T580` | 已发布 | 2026-11-27 |
| T579 | `docs/tasks-archive.md#T579` | 已发布 | 2026-11-27 |
| T581 | `docs/tasks-archive.md#T581` | 已发布 | 2026-11-27 |
| I96 | `docs/tasks-archive.md#I96` | 已发布 | 2026-11-11 |
| M20261109-queue-slim | `docs/tasks-archive.md#M20261109-queue-slim` | 已关闭 | 2026-11-09 |
| I93 | `docs/tasks-archive.md#I93` | 已关闭 | 2026-11-09 |
| M20261107-discipline-doc | `docs/tasks-archive.md#M20261107-discipline-doc` | 已合并 | 2026-11-07 |
| I90 | `docs/tasks-archive.md#I90` | 已合并 | 2026-11-06 |
| I88 | `docs/tasks-archive.md#I88` | 已合并 | 2026-11-06 |
| HIST-01 | `docs/tasks-archive.md#HIST-01` | 已关闭 | 2026-11-06 |
| HIST-02 | `docs/tasks-archive.md#HIST-02` | 已关闭 | 2026-11-18 |
| HIST-03 | `docs/tasks-archive.md#HIST-03` | 已关闭 | 2026-11-18 |
| T543 | `docs/tasks-archive.md#T543` | 已关闭 | 2026-11-18 |
| T547 | `docs/tasks-archive.md#T547` | 已合并 | 2026-11-17 |
| HIST-04 | `docs/tasks-archive.md#HIST-04` | 已关闭 | 2026-11-17 |
| HIST-05 | `docs/tasks-archive.md#HIST-05` | 已关闭 | 2026-11-17 |
| T546 | `docs/tasks-archive.md#T546` | 已合并 | 2026-11-17 |
| HIST-06 | `docs/tasks-archive.md#HIST-06` | 已关闭 | 2026-11-06 |
| I86 | `docs/tasks-archive.md#I86` | 已合并 | 2026-11-05 |
| I84 | `docs/tasks-archive.md#I84` | 已合并 | 2026-11-05 |
| I82 | `docs/tasks-archive.md#I82` | 已合并 | 2026-11-05 |
| T538 | `docs/tasks-archive.md#T538` | 已关闭 | 2026-11-05 |
| I79 | `docs/tasks-archive.md#I79` | 已合并 | 2026-11-03 |
| HIST-07 | `docs/tasks-archive.md#HIST-07` | 已关闭 | 2026-11-03 |
| I77 | `docs/tasks-archive.md#I77` | 已合并 | 2026-11-03 |
| I75 | `docs/tasks-archive.md#I75` | 已关闭 | 2026-11-03 |
| M20261103-update-check | `docs/tasks-archive.md#M20261103-update-check` | 已合并 | 2026-11-03 |
| M20261103-fix-channel | `docs/tasks-archive.md#M20261103-fix-channel` | 已合并 | 2026-11-03 |
| M20261103-readme-polish | `docs/tasks-archive.md#M20261103-readme-polish` | 已合并 | 2026-11-03 |
| M20261103-readme-refresh | `docs/tasks-archive.md#M20261103-readme-refresh` | 已合并 | 2026-11-03 |
| T539 | `docs/tasks-archive.md#T539` | 已合并 | 2026-11-02 |
| T533 | `docs/tasks-archive.md#T533` | 已关闭 | 2026-11-02 |
| T535 | `docs/tasks-archive.md#T535` | 已关闭 | 2026-11-02 |
| M20261101-status-pane-cwd-key | `docs/tasks-archive.md#M20261101-status-pane-cwd-key` | 已关闭 | 2026-11-01 |
| T537 | `docs/tasks-archive.md#T537` | 已关闭 | 2026-11-01 |
| T567 | `docs/tasks-archive.md#T567` | 已关闭 | 2026-11-25 |
| T568 | `docs/tasks-archive.md#T568` | 已关闭 | 2026-11-25 |
| HIST-08 | `docs/tasks-archive.md#HIST-08` | 已合并 | 2026-11-24 |
| T555 | `docs/tasks-archive.md#T555` | 已关闭 | 2026-11-23 |
| T563 | `docs/tasks-archive.md#T563` | 已合并 | 2026-11-24 |
| I121 | `docs/tasks-archive.md#I121` | 已关闭 | 2026-11-14 |
| HIST-09 | `docs/tasks-archive.md#HIST-09` | 已关闭 | 2026-11-14 |
| M20261114-t4-cache | `docs/tasks-archive.md#M20261114-t4-cache` | 已关闭 | 2026-11-14 |
| M20261113-cleanup-checklist | `docs/tasks-archive.md#M20261113-cleanup-checklist` | 已关闭 | 2026-11-13 |
| HIST-10 | `docs/tasks-archive.md#HIST-10` | 已关闭 | 2026-11-13 |
| M20261113-gate-source | `docs/tasks-archive.md#M20261113-gate-source` | 已关闭 | 2026-11-13 |
| HIST-11 | `docs/tasks-archive.md#HIST-11` | 已关闭 | 2026-11-14 |
| I118 | `docs/tasks-archive.md#I118` | 已关闭 | 2026-11-13 |
| T544 | `docs/tasks-archive.md#T544` | 已合并 | 2026-11-13 |
| HIST-12 | `docs/tasks-archive.md#HIST-12` | 已关闭 | 2026-11-13 |
| HIST-13 | `docs/tasks-archive.md#HIST-13` | 已关闭 | — |
| T542 | `docs/tasks-archive.md#T542` | 已发布 | 2026-11-13 |
| HIST-14 | `docs/tasks-archive.md#HIST-14` | 已关闭 | 2026-11-13 |
| T541 | `docs/tasks-archive.md#T541` | 已关闭 | 2026-11-13 |
| I109 | `docs/tasks-archive.md#I109` | 已关闭 | 2026-11-13 |
| T545 | `docs/tasks-archive.md#T545` | 已关闭 | 2026-11-13 |
| HIST-15 | `docs/tasks-archive.md#HIST-15` | 已关闭 | 2026-11-13 |
| T536 | `docs/tasks-archive.md#T536` | 已关闭 | 2026-11-01 |
| HIST-16 | `docs/tasks-archive.md#HIST-16` | 已关闭 | — |
| T534 | `docs/tasks-archive.md#T534` | 已关闭 | 2026-10-31 |
| HIST-17 | `docs/tasks-archive.md#HIST-17` | 已关闭 | — |
| T532 | `docs/tasks-archive.md#T532` | 已合并 | 2026-10-28 |
| HIST-18 | `docs/tasks-archive.md#HIST-18` | 已关闭 | — |
| T530 | `docs/tasks-archive.md#T530` | 已关闭 | 2026-10-28 |
| T531 | `docs/tasks-archive.md#T531` | 已合并 | 2026-10-28 |
| T529 | `docs/tasks-archive.md#T529` | 已关闭 | 2026-10-28 |
| T528 | `docs/tasks-archive.md#T528` | 已关闭 | 2026-10-27 |
| T527 | `docs/tasks-archive.md#T527` | 已合并 | 2026-10-27 |
| T526 | `docs/tasks-archive.md#T526` | 已发布 | 2026-10-14 |
| T525 | `docs/tasks-archive.md#T525` | 已关闭 | 2026-10-14 |
| T524 | `docs/tasks-archive.md#T524` | 已关闭 | 2026-10-14 |
| T523 | `docs/tasks-archive.md#T523` | 已关闭 | 2026-10-14 |
| T522 | `docs/tasks-archive.md#T522` | 已关闭 | 2026-10-14 |
| T521 | `docs/tasks-archive.md#T521` | 已关闭 | 2026-10-14 |
| T520 | `docs/tasks-archive.md#T520` | 已关闭 | 2026-10-14 |
| HIST-19 | `docs/tasks-archive.md#HIST-19` | 已关闭 | 2026-11-11 |
| HIST-20 | `docs/tasks-archive.md#HIST-20` | 已关闭 | 2026-11-02 |
| T512 | `docs/tasks-archive.md#T512` | 已关闭 | 2026-10-14 |
| M20261014-F1 | `docs/tasks-archive.md#M20261014-F1` | 已关闭 | 2026-11-14 |
| HIST-21 | `docs/tasks-archive.md#HIST-21` | 已关闭 | — |
| T548 | `docs/tasks-archive.md#T548` | 已合并 | 2026-11-17 |
| T549 | `docs/tasks-archive.md#T549` | 已合并 | 2026-11-18 |
| M20261118-card-trim | `docs/tasks-archive.md#M20261118-card-trim` | 已合并 | 2026-11-18 |
| M20261118-prd-structure | `docs/tasks-archive.md#M20261118-prd-structure` | 已合并 | 2026-11-18 |
| M20261118-test-hygiene | `docs/tasks-archive.md#M20261118-test-hygiene` | 已合并 | 2026-11-18 |
| T551 | `docs/tasks-archive.md#T551` | 已合并 | 2026-11-18 |
| HIST-22 | `docs/tasks-archive.md#HIST-22` | 已关闭 | — |
| T553 | `docs/tasks-archive.md#T553` | 已关闭 | 2026-11-20 |
| T552 | `docs/tasks-archive.md#T552` | 已关闭 | 2026-11-19 |
| T562 | `docs/tasks-archive.md#T562` | 已合并 | 2026-11-24 |
| T564 | `docs/tasks-archive.md#T564` | 已关闭 | 2026-11-24 |
| T559 | `docs/tasks-archive.md#T559` | 已关闭 | 2026-11-23 |
| T560 | `docs/tasks-archive.md#T560` | 已关闭 | 2026-11-20 |
| T561 | `docs/tasks-archive.md#T561` | 已关闭 | 2026-11-20 |
| T557 | `docs/tasks-archive.md#T557` | 已关闭 | 2026-11-23 |
| T558 | `docs/tasks-archive.md#T558` | 已关闭 | — |
| T554 | `docs/tasks-archive.md#T554` | 已关闭 | 2026-11-20 |
| M20261116-final-audit | `docs/tasks-archive.md#M20261116-final-audit` | 已关闭 | — |
| M20261116-backlog-sweep | `docs/tasks-archive.md#M20261116-backlog-sweep` | 已关闭 | 2027-02-14 |
| I128 | `docs/tasks-archive.md#I128` | 已关闭 | 2026-11-15 |
| I126 | `docs/tasks-archive.md#I126` | 已关闭 | — |
| I124 | `docs/tasks-archive.md#I124` | 已关闭 | — |
| I123 | `docs/tasks-archive.md#I123` | 已关闭 | 2026-11-14 |

## T644 · fleet-config

| 任务号 | 状态 | 持有者 | 卡点 | 分支 |
| :--- | :--- | :--- | :--- | :--- |
| T644 | 进行中 | rd-infra | 无 | `feat/644-fleet-config` |

> 交付记录：Issue [#412](https://github.com/Nathan3303/nao-fleet/issues/412) · PR [#413](https://github.com/Nathan3303/nao-fleet/pull/413)（Draft）· PRD `docs/T644-fleet-config/prd.md` · 解析器 `fleet/lib/config.sh` · 用例 `78`。

## T645 · task-model

| 任务号 | 状态 | 持有者 | 卡点 | 分支 |
| :--- | :--- | :--- | :--- | :--- |
| T645 | 进行中 | rd-infra | 无 | `feat/645-task-model` |

> 交付记录：Issue [#414](https://github.com/Nathan3303/nao-fleet/issues/414) · PR [#415](https://github.com/Nathan3303/nao-fleet/pull/415)（Draft · base T644）· PRD `docs/T645-task-model/prd.md` · `.nao-fleet` 解析/校验 · 用例 `79`。

## 活约束与遗留跟踪（长期有效 · 不下沉）

- 待用户裁量的后续项（均不阻塞、**未开单**）：① **O1** nao-todo `AGENTS.md:131` 仍把 `.nao-migrated` 列为「0.12.0 起入库面」→ 收敛 ② ✅ **B8 接受（2026-11-25 · 不改）** —— `close` 同名跨仓不可定向：现状已是 fail-closed + 指路，T551/T552 已明确裁定「同名多仓不猜」是**设计**；加定向会推翻既定决策，收益仅「少复制一条命令」⇒ 维持现状，靠使用纪律（仓级唯一任务号）覆盖③ **D6** `failWarn` 文案措辞（PRD §8.1）④ ✅ **B1 已做（2026-11-25）** —— 迁移/初始化新增 `--dry-run` 预演（清单逐条 + 盘面零写入 + 与 `--force` 互斥 + 清单==真跑动作）；仍按目录名判定，`docs/INSTALL.md` 已写已知边界⑤ 三仓 `.agents/.nao-version` 仍 `0.12.0`（0.13.0 无读取方，版本权威 = pin）⑥ ✅ **已收口（T525 / v0.18.3）** —— `subagent-*` 已显式排除：`status` 只汇总计数（不列名）· `close subagent-*` 显式拒绝且不触 pane（父 pane 存活）· E2 孤儿 pane 告警回归 · `check` 保留前缀校验 · 新增用例 15（T1–T10）。⑦ ✅ **已收口（T526 / v0.18.4）** —— nao 版桥指令模板 + 协议「会话内子代理（授权与回执归属）」小节 + 只读探针 `cases/16`。**关键更正**：T512「自动桥整条死」的前提**在 pi-subagents 0.78.0 已过期**（零配置下 `bridge: active` · `mode: always` · target = 父会话名；`subagent_supervisor`/`contact_supervisor` 均不依赖 pi-intercom）⇒ 本批实际补的是 **G1 回执归属 / G2 身份禁令 / G3 证据契约** 三个语义差距。⑧ ✅ **T512-③ 已收口（0.18.5）** —— `.agents/extensions/nao-role-agents.mjs` 在 `session_start` 注册 6 张角色卡为 `nao-<role-id>` agent（nao-todo AGENTS.md 同记）⑨ **T512 附录** pi-subagents 引入目标流程 A/B —— **无动作**（报告附录已标「候选 · 未立项 · 未落地」）⑩ **宿主检测 ⇒ 已交付（T513 / 0.14.0，见上）**；原问题：`detect_host` 不识别 foot / Hyprland；用户 2026-10-12 拍 **D1–D5**（D1 默认开可见窗口 · D2 非 tmux 宿主 close 支持 / status turn 判定明确降级 · D3 tmux 内仍优先 · D4 无图形会话必须显式 `--background` 否则 exit 2 · **D5 tmux 可用但当前不在 tmux 时可用 tmux，但必须前台可见、禁静默后台会话**）。**D5 使阶梯③保留完整 tmux 句柄 ⇒ 回归面大幅缩小**。P3/P4 已实测（127 裸中断 / rc0 假成功）。PRD：`docs/prds/2026-10-12-non-tmux-host-spawn.md`。⑪ ✅ **npm 发布已执行（2026-10-13）**：只发 `0.16.0`（`latest → 0.16.0`，不补发 0.12.1–0.15.0）· 用户执行 · 已验 tarball sha512 与 dist.integrity 一致。 ⑫ **`nao-fleet.sh` 体量与职责混装**（**`4326` 行 / `136` 函数 / `cmd_check` 281 行**（as-of 2026-11-15 · 本批 HEAD 实测；⚠️ **数字必漂 ⇒ 一律以命令为准**：`wc -l < .agents/scripts/nao-fleet.sh` · `grep -cE '^[a-zA-Z_][A-Za-z0-9_]*\(\) *\{' .agents/scripts/nao-fleet.sh` · `awk '/^cmd_check\(\)/{s=NR} s&&/^}$/{print NR-s+1; exit}' .agents/scripts/nao-fleet.sh`（现 281）；历史：1874/72/228（2026-10）· 4298/135/277（`705fd69`），均过期） · 占机制文本 58.6%）—— **「`tests/t4` 未接入 `npm test`」半条已收口（T522 / v0.18.0）**：t4 已串入 `npm test` + 默认严格 + `test:t4:full` 发布前置（见 `docs/releases/v0.18.0.md`）；**脚本拆分/减重半条保留**（仍未立项，待 arch 评审后再议）。**新增待裁量项**：⑭ ✅ **已收口（T523 / v0.18.1）** —— `close` 末段「无法确认在线状态」静默语义已有回归护栏（新增用例 13 · 6 组 15 条双侧断言 · 三变异均被拦）；⑮ ✅ **已收口（T524 / v0.18.2）** —— `/tmp/nao-t4.*` 存量 129 → **0**，且新增自洽生命周期（成功即清 / 失败保留 / 用户目录永不删 / 只读命令不建目录 / `mktemp` 失败非 0）。· ⑯ ✅ **已收口（T524 / v0.18.2）** —— `nao-fleet.sh:1676` 已删净「或用 `--force` 跳过闸门」（用例 13 双向断言钉住）。· ⑰ ✅ **npm 0.18.2 重发已核验（2026-10-14 · 用户执行）**：`dist-tags.latest = 0.18.2` + `dist.integrity` 与本地 `npm pack` tarball **逐字节一致**（`sha512-pXgAgzq…` · 129,985 B）—— 发布→元数据可见约 2 分钟延迟、tarball 再延约 2–3 分钟（本次实测），**早于此刻的 404 属预期**。⑲ ✅ **npm 0.18.3 重发已核验（2026-10-14 · 用户执行）**：`latest = 0.18.3` + `dist.integrity` 与本地 tarball **逐字节一致**（`sha512-UjGFdSG…` · 131,465 B）—— 节奏同前（元数据约 2 分钟、tarball 随后）。⑳ ✅ **npm 0.18.4 重发已核验（2026-10-14 · 用户执行）**：`latest = 0.18.4` + `dist.integrity` 与本地 tarball **逐字节一致**（`sha512-rzP9tuEu…` · 134,484 B）—— 本次实测**落地很快**（元数据与 tarball 首次查询即得，无延迟）。**观察项 O-1（非缺陷）**：连续跑批可能出现**负载性 SKIP**（用例 02 真 `pi` 启动 rc=124 超时 · 用例 07 registry 不可达；该次 rc=0 · 用例 13 仍 PASS，空载单独复跑均 PASS）⇒ **发布判据须空载跑 `npm run test:t4:full``。**观察项 O-2（T526 发布期实测 · 非缺陷）**：v0.18.4 发布前置闸门首跑出现 **case 11（T513 冻结实体）AC12 F1- 两条断言 FAIL**（`rc=1（期望 0；正常路径被 F1 闸门误伤）` + `未命中 %42`），**同环境立即单跑 `--case 11` rc=0**、**空载重跑全量 rc=0**（1m34s）⇒ 属**负载/时序偶发**（夹具会话/ pane 定位竞态），非回归；失败证据保留于 `/tmp/nao-t4.KFffxp`（已引用入台账，可清理）。**口径**：发布前置闸门遇 FAIL 必须**先复现单例再重跑全量**，不得直接放行。 ⑬ ✅ **npm 0.17.3 重发已核验（2026-10-14 · 用户执行）**：`dist-tags.latest = 0.17.3` + `dist.integrity` 与本地 `npm pack` tarball 逐字节一致（`sha512-xKitNAZbPhphS+…`）。
- 既定口径（长期有效）：**README 视角 = 纯舰队机制，不写具体上下游应用信息（应用仓名/迁移操作细节不入 README；用户 2026-10-13 拍板，已删除「下游仓库迁移」节并中和泛化措辞）**；迁移命令从**仓外**执行；`.pi/settings.json` pin 入库；`.agents/.nao-obsolete/` 加 gitignore；迁移判据 = 机制类归零 + 自有资产保留；历史归档文档不改；不碰源码/测试/构建配置
- **PM 交互约定（用户 2026-10-14 拍板，长期有效）**：**需要用户确认 / 拍板的问题一律用 `ask-me` 提问**（不用自由文本提问）；本约定写入项目 `AGENTS.md` 项目约束（T518 范围内）。
- ⚠️ **合并纪律（T511 教训，已落 `.agents/skills/github-flow.md`）**：PR 只有 1 条提交时 `gh pr merge --squash` 取**该提交 subject**（非 PR 标题）⇒ **必须显式 `--subject "<用户可读主题>"`**，否则 `wip()` 进主干
- ⚠️ **同仓协作纪律**：nao-fleet 本仓工作（如 T509/T510）——RD 持有分支期间 PM 不做本仓 git 写操作；台账提交只在「派发前」「合并后」两个时点
- ⚠️ 环境注意：`nao-fleet.sh` 别名解析已修（0.12.1）· `ensure` 会真拉 pane，未信任目录会停在 pi Trust 提示（D7）· `close` 以 intercom 名册为权威在线判定 · `status` 残留识别要求表格内**裸批次号**单元格
- ⚠️ **本仓 remote（2026-11-09 起）**：origin = `ssh://git@ssh.github.com:443/Nathan3303/nao-fleet.git`。本机实测：`github.com:443`（HTTPS）不通、`github.com:22` 不稳定、**`ssh.github.com:443` 两边都通** ⇒ fetch/pull/push 一律走 SSH-over-443（旧口径「2026-10-13 起改 HTTPS」已作废）。
- ⚠️ **npm 发布教训（v0.16.1 首次 + v0.16.2 首次均中招，同型）**：`npm publish` 若 `~/.npmrc` 的 `_authToken` 无发布权限 ⇒ `PUT 401` → CLI 转浏览器 web auth → **`PUT 202` + `exit 0` + "being processed" = 假成功**，registry 永远无该版本。**成功判据 = 输出出现 `+ nao-fleet@<ver>`**（或几秒后 `npm view ... dist-tags` 已是新版）；修复 = `npm login` 重授权 **或** 换含 Publish 权限的 Granular Access Token（必要时勾 bypass 2FA）。
- 📌 **台账写法约定（T519 订正）**：`status` 残留识别按**单元格全等**匹配 ⇒ 进行中行须有**裸批次号**单元格（如 `T508`）；带后缀单元格（`T508-QA`/`T508-RD`）实测判 **`absent`**（非「仅散文提及」）。
- **通用既定口径（T506 · 留档见 `docs/tasks-archive.md` §9）**：`.pi/*` + `!.pi/settings.json`；迁移判据 = 机制类归零 + 自有资产保留；旧脚本调用改 `$NAO_SKILLS/…`。

### 上游遗留单（**已收敛** · 2026-10-14 刷新）

- **#19 / #21 已闭环**：分别由 **T509（v0.12.1）/ T510（v0.13.0）** 交付，原「待用户确认开工」状态作废（原文见 `docs/tasks-archive.md` §1）。
- 原候选「`close` 跨仓派生会话回收宿主定位假阴性（报「未运行」但 pane 存活）」→ 与「待用户裁量的后续项」**② B8** 重复，已合并登记、不再单列。
- 结论：**当前无待开工的上游遗留单**。

## 待派发队列（真待办 · 需写代码或改文本）

> 下方为手写台账（原队列工具的渲染块已于 2026-11-26 随编排器下线移除，改为手写维护）。

| 任务编号 | 目标会话 | 概要 | 排队原因 |
| :--- | :--- | :--- | :--- |
| **待立项-A** | rd-infra | `ensure <角色> --resume <session-id\|latest>`：从某条 Pi 会话记录拉起 worker。**建议内核 = `--fork`**（原记录一字不动 + sidecar 记 `forked_from`；不用 `--session` 真追加，避免双写坏档）。四个前置判据：① 目标会话是否被活会话占用（查 herdr sidecar + intercom 名册，占用即 fail loud）② cwd 一致性（`--session` 语义是「在它的工作目录恢复」，不一致会静默转 fork）③ 角色卡版本漂移（旧上下文含旧卡条款 ⇒ 投递作废声明或直接拒）④ 上下文体积（实测一份 1068K ⇒ 恢复即触发有损压缩）。**实现面很小**：`ensure.sh:90` argv 已有 `--session-dir` 指向舰队目录，同族开关直接拼 | 用户 2026-12-04「先记着，到时候再决定要不要立项」；未决：默认 fork vs 默认追加 |
| **待立项-B** | 待立项 | **`logs` 作接续 / 审计入口**（**只读侦察层，非契约**）。三形态：① **规程一行** —— 接手前 `logs <角色> --task <编号>` 看上一代时间线，再读 git 判断点（进 `pm-operations.md` §三 战况重建第 3 步与派单协议，零成本）② **`close` 时自动抽 3–5 行摘要追加回执** —— 「工作记录」自动落地，不依赖 worker 走时手写断点，代码面小，归 rd-infra ③ 可选：回执加结构化「断点」三行（做到哪 / 下一步 / 踩过的坑）。**实测依据**（2026-12-06 · 本仓 15 条记录）：assistant 轮 6230，其中有文本 857（86% 是纯工具轮 ⇒ 摘要天然滤噪），857 里 **278 轮首行含交付标记（32%，≈每会话 10–20 行里程碑）**；原始记录中位 1.1MB / 最大 9.6MB ⇒ **`--raw` 不可作交接手段**（与 `--resume` 同型的上下文爆炸）。**明确不做**：不升格为交接契约（记录 24h/7d 保留期会静默失效）、不改保留策略、不复用 `--resume` 的四判据 | 用户 2026-12-06「先记录到待立项里」。**定位 = 顺手做、不专门做**：作为契约值 2/10（分辨率只到里程碑、不含「为什么放弃某路」），作为只读侦察入口值 6/10（PM 事后审计 worker 不需重放工具轮；同角色重开时第一手时间线）；中等价值 × 低频率 ⇒ 总收益有限。**改判条件**：返修稳定 ≥2 轮/单，或断电重开从偶发变每周多次 ⇒ 形态 ② 直接进主动流程 |
| **待立项-C** | 待立项 | **herdr agent 语义融合（三层，必须分层裁）**。**实测依据**（2026-12-06）：herdr 对 13+ agent 有统一集成面，本机 `herdr integration status` ⇒ pi / claude / codex / copilot 均 current；`herdr agent` 提供 `prompt`/`wait`/`read`/`list`/`explain`（对 agent 类型无关的编排 API）；而 fleet 目前**只吃了 pane / session / 放置 / worktree 下层**，`status` 靠 intercom 名册 + pane 推断，**对非 pi 会话是瞎的**。**①观测层（推荐、不破边界）**：`status`/残留判定改用 `herdr agent list` 的 `agent_status` + `explain`，替代名册猜测；不改宿主身份，只换探测手段。**②子代理层（有收益、须立项）**：角色在自己 turn 内用 pi-subagents 起外部 CLI 子代理（pi 有 external-cli-agent-profiles）；机制已预留分层口径「常驻会话归 fleet · 会话内子代理归 pi-subagents」+ 默认只读 / 写入须 `worktree:true` + 单一集成者 ⇒ **不破红线精神**。**③角色宿主层（不做，撞红线）**：让 codex/claude 当常驻角色 ⇒ 破三处：`--append-system-prompt` 注入面无等价物（角色卡纪律落不了地）· 回执/三身份/验收闸门整套重写 · 56 例全假设 pi 单宿主。**④跨机轴（本行不展开）**：herdr `--remote`/`--machine` 现成，但 `$FLEET_STATE_ROOT`（台账 / session 记录 / sidecar）是本地文件 ⇒ 跨机会打断 `status`/`tasks`/台账聚合，属重构级 | 用户 2026-12-06「可以」（登记，未立项）。**定位 = 先做 ①、②单独评估、③不做**；红线依据 `AGENTS.md`「仅 pi 宿主 … 需要时按「新增宿主」立项」。**顺序：等 v0.45.0 发版链收口 + app 形态 full 不可达单之后**。⚠️ 本行当前为**工作区未提交**（main 在 `d0162ec`，PM 不 push main）⇒ 随下一个任务 PR 入库 |
| **待立项-D** | 待立项 | **舰队边界从「每仓一份」改为「一个父目录（如 `~/Projects`）一份」**（用户 2026-12-08 提出，**先不做**）。**三个痛点同源 = 舰队边界就是仓库**：① 多仓同时开工 ⇒ 常驻 pi 过多（实测 2026-12-08：6 会话 882 MB / 单会话 ~160 MB；3 仓 × 7 岗 ≈ 3.3 GB，全机 15 GB 已用 10 GB）② 多仓 = 多个 PM，每次 ensure 麻烦 ③ **「指定工作区」不构成边界** —— `cwd` 只影响相对路径解析，模型用绝对路径仍可改别处（pi 行为，非 nao 缺陷）；nao 现有护栏是「角色卡纪律 + 验收闸门」，不是技术隔离 ⇒ 为「边界」拆舰队的**前提不成立**。**用户底线（明示）**：**7 个岗位不可再瘦**（一人一岗是红线可遵守的前提）。**拟议形态**：7 个一级岗常驻父目录（固定 ~1.1 GB，与项目数无关；`pm`/`arch`/`uiux`/`qa` 不写码，天然成立）+ 需要并行时派生 worker（`ensure --task` / `close --task` 现成，即「招人/裁人」）。**待裁岔路（未决）**：写码三岗（`rd-fe`/`rd-be`/`rd-infra`）走 **A 父目录常驻 + `cd` 干活**（省启动，但 pi 只在启动时按 cwd 加载项目 `AGENTS.md` ⇒ 项目约束靠派单读文件 = 软约束，且上下文会混项目）还是 **B 按项目派生**（项目上下文天生正确、用完即关不占内存，代价 = 启动开销 + 无跨次记忆）。**立项后必须改的三处**：台账归属单位（仓 vs 父目录）· 跨仓任务号唯一性 · `check`/脚本对 repo-root 的假设。**可零代码先验**：在 `~/Projects` 起 PM，用 `ensure rd-fe@<repo>` 往各仓派角色跑一周，看切换项目的上下文损失 | 用户 2026-12-08「加进待立项，先不做」。**参考模型** = Grok Bot（角色全局唯一 + 共享一台机器 + 一条队列串行；无 per-workspace 隔离；群聊是 pi-messenger 的定位，pi-intercom 明确只做 1:1） |
| **Issue #381（T4 夹具漏清 NAO_FLEET）** | rd-infra | `core.sh:16` 包根解析 **NAO_FLEET 优先**（T594/#262 兼容层），但 `cases/06`（E1×3 / P3-1×2 / E2-2×2）与 `cases/63`（E10 pin 校验）只 `env -u NAO_SKILLS`、不清 `NAO_FLEET` ⇒ **宿主导出 `NAO_FLEET` 时 06 假红 7 条 / 63 假红 2 条**（清洁 env 全绿），反向还有**假绿**风险（夹具读到真仓数据）。同类缺口：01/03/04/05/08/64/65。修法（QA 建议）：`lib.sh` 派生 `T4_NAO_UNSET_ARGS=(-u NAO_FLEET -u NAO_SKILLS)` 单点化 + 回归（导出 NAO_FLEET 跑 06/63 必绿） | T635 QA 范围外发现（2026-12-09）；**基线已有，非本单引入**；优先级高：任何在导出 NAO_FLEET 的终端跑全量会白跑一次 |
| **M20261207-t4-sweep-residue** | rd-infra | `cases/27` 在**真实** `$T4_CACHE_PARENT` 建兄弟目录 `nao-t4.sweep-$$` 冒充「死 run 残留」，中断即留残留（2026-12-07 实测出现过 `nao-t4.sweep-2370353`，后自行收掉）。改法须保住「兄弟形态」语义（落私有 `TMPDIR` 子目录再建兄弟） | 诊断单 M20261204-t4-cache-wipe 的范围外发现（rd-infra 2026-12-07）；与缓存可信性修复**同族但独立**，不并入本批 |
| **M20261207-t4-cwd-artifact** | rd-infra | **缓存目录消失时旧路径在 cwd 造出以报错文本命名的目录**（实测目录名 = `[FAIL] 前置缺失（strict 模式）：无法创建临时夹具目录\nRESULT: FAIL (1 项断言未过)`）⇒ 疑似某处 `mkdir -p` 吃到了捕获输出；现场已清。判据：在 pristine HEAD 可复现，**非 #365 引入** | rd-infra #365 回执的范围外发现（2026-12-07）；与本批同族但独立，不并入 |
| **M20261207-t4-fast-broken** | rd-infra | **`npm run test:fast` 当前不可用**：`bash tests/t4/run.sh --fast`（及 `--list --fast`）直接参数错误「快档分类缺失用例 67 —— 新增用例必须在 FAST_CASES 或 FAST_SKIP_* 中登记」。来源 `e7bceff`（T629 把 `67` 加进 `CASE_IDS` 未登记快档）⇒ **在 base `960e6a4` 上同样复现，与 #365 无关**；影响「批次攒批」路径 | QA 验收 #365 时的范围外观察（2026-12-07） |
| **T632** | rd-infra | **新增 `dsh-compact-pi` 为「可选」上下文压缩插件 + 文档全面更新**。npm 实况（2026-12-07 实测）：`dsh-compact-pi@0.2.3-b7-a4`，自述 “DeepSeek Harness context compaction for pi: upstream engine, policy, token meter and pruner”，上游 `github.com/HanqingTony/dsh-compact-pi`。**原需求写的 `pi-compact@0.9.1` 已按用户 2026-12-07 变更作废**。落点（实测 scan）：① `bin/nao-skill.js:100` 的 `PI_PLUGINS`（现 5 个：intercom / ask-me / subagents / web-access / codegraph）——**且需新增「可选」语义**：现 `plugins install-all` = 装全部已知插件（`all ? Object.keys(PI_PLUGINS)`），与「可选」字面冲突 ② `README.md` ③ `docs/INSTALL.md` ④ 文档站三处 `apps/document/content/{plugins.md, quickstart/fleet.md, index.md}` ⑤ `.agents/skills/nao-fleet/SKILL.md` 插件清单句。**开工前三问（我提出，待裁）**：① **可选语义** = 不随 `install-all` 安装（建议，符合「可选」字面），还是随装但文档标注可选 ② 与既有「上下文超 ~40% 重开」纪律的关系——压缩若**可审计**则重开线可放宽，若**不可审计**必须写死「压缩 ≠ 接续快照」，否则与 T629 拒「双副本」同型地造出「整齐但已损」假象 ③ 文档站独立页 vs 并入 `plugins.md`。**另两条风险须在本单处理**：(a) 该版本是**预发布**（`0.2.3-b7-a4` 带 prerelease 段）⇒ 下游 `pi install` 会拿到 prerelease，须定 pin 策略或要求稳定版；(b) **第三方作者**（HanqingTony）依赖，且与同名不同包 `dsh-compact`（leesher · 遥测类）极易混淆 ⇒ 文档必须写全包名，不得简称 | 用户 2026-12-07「改成新增可选插件 dsh-compact-pi」。**未开工**；排在前序之后（T631 实现 → 本单）|
| **T598** | 待立项 | 槽位扩容 2..99：属命名契约变更（`fleet_core_build`/`parse` + 名长预算 + `cases/28` + 文档） | 按需（当前 2..9 够用） |

> **T556 候选已划销（2026-11-24 · PM）**：目标「舰队机制配合 herdr desktop app」已被 T562（app 第二后端 · 合并 `bc6c0c3` · v0.30.0）与 T565（app 后端放置验证修复 · v0.31.1）交付覆盖 ⇒ 不再单独立项。

> **队列已清空（2026-11-19 · T552 合并闭环）**：`#151` 已随 v0.25.2 合并 `fe96718` 闭环，陈旧行已划销 ⇒ 本表**数据行 = 0**（合法状态，不是漏更新）。其余在做的事见「进行中」。

> **队列已清空（2026-11-16 · M20261116-backlog-sweep）**：批次 A/B/C 与 T543-O2 全部合并闭环，划销行已移除；本表**空 = 无真待办**是合法状态，不是漏更新（判据：本表数据行数 = 0，其余仍在做的事在「进行中」）。历史上本表曾混入「已接受 / 观察 / 已关闭」行（14 行里 9 行不需动作）⇒ 2026-11-09 起纪律：**只放需要动作的项**。
>
> **队列口径（2026-11-09 起，用户提出「怎么越做越多了」后立）**：本表**只放需要动作的项**。「已接受 / 观察等复现 / 定时重评」一律进下一节 —— 那些不是任务，到期看一眼即可，不进待办计数。P3 级问题的默认处置 = **当批修**（#93 起实证：4 项 P3 全当批改、遗留 0；M20261109 批 3 项 P3 全当批收）。**2026-11-10 更新：本表已清空（真待办 0）** —— 最后一条 `T536-O1` 经实测早已由 T539 交付（三态 `0/2/3` + 只有成功分支打印 `[tmux] 已拉起 …` + 摘要三计数；`cases/22` 33 条断言覆盖），属陈旧行，已关闭。

## 观察 / 定时 / 已接受（无需动作 · 到期只回看）

> **准入原则（L2 · 2026-11-14 批次 B 落地）**：本表**只收两类** —— ① **接受项**（明确「不修/不改」，必带**到期日**）② **定时/观察项**（带到期日，到期只看一眼即可判）。**不收**：已在队列里的转办项（转办 ⇒ 队列）· 决策轨迹（改判/立项留痕 ⇒ 写在批次行，另给指针）· 已完成项（⇒ 已归档表）。**每条必须能独立判定**：到期时只需读该行 + 一个命令即可决定关闭/续期，不需要回溯批次行；**真机/人工类无法机械判的**，须显式标「**人工判定型** + 判定要点」，**禁止用恒真或恒假的假命令充当判据**（反例：本条曾写 `grep -c 未验 herdr.txt` = 0 恒真）**处置三出口**：关闭（写证据）· 接受含到期（写理由 + 到期日）· 转办（**必须同时在「待派发队列」出现一行**，本条只留指针）。

| 编号 | 类别 · 到期 | 内容 | 来源 |
| :--- | :--- | :--- | :--- |
| P2-first-host | 观察 · 2027-06-30 | **第二个宿主验证推迟（P2 转观察项）**：当前只验证 pi；其他 agent 待验证。触发/判定：用户明确要求第二宿主（完成安装/登录 + herdr 集成），或出现 pi 覆盖不了的真实需求（人工判定型；`herdr integration status` 可查对应集成是否 current） | 用户 2026-12-10 拍板（先验证 pi） |
| M20261208-t4-homepath-flake | 观察 · 2027-03-08 | **`cases/32` ⑧「用户 `~/.pi` 路径集合前后一致」对活跃 intercom/pi 会话敏感**：v0.46.0 发布门禁 full-1 唯一红，同 HEAD 单例 32 `96/0/0` + full-2 全绿 ⇒ 环境假红（full-1 期间 `~/.pi/agent/intercom/pending-asks` 有活跃 ask 创建/过期，而该断言快照的是**整个用户 `~/.pi` 路径集**）。判定要点：到期回看该断言是否已改为「只看本用例相关子树」或「先断言无活跃 intercom 写」；若下个发布期再因它红一次即升待派发 | QA v0.46.0 发布门禁（2026-12-08） |
| M20261207-t4-warn-flake | 观察 · 2027-03-07 | **`cases/54`/`60`/`61` 的「摘要不得出现 `warn=`」守卫对真实仓库瞬时告警敏感**：v0.45.1 发布门禁 full-1 出 3 红（恰为这三个用例的 `warn=` 断言），同 HEAD 单例复跑均绿、手工构造夹具态输出无 `warn=`、full-2 全绿 ⇒ **不可复现的环境假红**（依据：两轮间零改动）。判定要点：到期回看是否已把 fixture 内 `check` 的 `NAO_FLEET`/`NAO_STASH_ROOT`/`NAO_SKILLS` 固定到夹具根，或先断言真实仓无 stash；若下个发布期再因它红一次即升待派发 | QA v0.45.1 发布门禁（2026-12-07） |
| M20261204-t4-sim-residual | 观察 · 2027-06-30 | **相邻仍有未清 `HERDR_*` 的仿真入口**：`cases/44:255`、`cases/45:359`、`cases/28` 三处、`cases/06:986` —— T630 只修了本轮红的 3 处，这些在更富的 TUI 环境下可能同样渗漏。判定：在 herdr TUI 宿主跑 `npm run test:t4:full`，若 `RESULT: PASS` 且 `SKIP=0` ⇒ 关闭；若红且失败点是「两族变量并存」⇒ 按 T630 同法补 | T630 QA 复核 §⑤（2026-12-04） |
| M20261203-ledger-live-count | 观察 · 2027-03-03 | **`check` 摘要里的「活批次 N 个」实际是开工卡目录数**（真活批次段 = `## T### · slug` 段数；2026-12-03 实测 2 而报 14）⇒ 读数误导，非缺陷。判定：到期回看两数是否已分列或标签已改；`bash .agents/scripts/nao-fleet.sh check -v \| grep 台账` 与 `grep -c "^## T[0-9]\{3\} · " docs/tasks-state.md` 两数不等即仍成立 | T629 QA 回执后 PM 实测（2026-12-03） |
| M20261130-case27-runtime | 观察 · 2027-02-28 | **`cases/27` 单价 34.4s → 104.4s（≈3.0×，全量 +70s/+5.7%）**：成因 = AC8 的 M1/M2 各跑一遍**完整用例**。QA 判「可接受」（该例在 `FAST_SKIP_REAL`、`FAST_CASES` 未变 ⇒ 快档零影响）。优化方向（本轮不实现）：① M1/M2 拆独立最小用例（预计回 ~40s）② M2 换只 source 谓词块的最小探针（~1s）③ 不推荐给子进程跳过 labs/sweep（削弱行为面语义）。判定要点：到期回看单例调试频次是否已成痛点，是则按方向①立项 | T603 QA 报告 §六（`c0c1281`） |
| M20261130-abs-paths | 接受 · 2027-05-31 | **历史文档含绝对家目录路径 21 处**（`git grep -c '/home/nathan' -- docs .agents tests bin` 实测、14 个文件，全在 `docs/adr`/`docs/prds`/`docs/reports`/`docs/tasks-archive.md`；RD 口径曾报「5 处」，**以命令为准**）。口径 = 「历史归档文档不改」⇒ 接受；**新产物必须合规**（T603 的 `docs/T603-env-predicate/test-plan.md` 已清零，含 `cd` 改 `git rev-parse --show-toplevel`）。判定要点：到期重跑该 grep，**命中数 > 21 即新增违规**（不是看是否存在） | T603 敏感面（QA 脱敏 `test-plan.md:38` 时发现） |
| M20261116-pkgver-classified | 观察 · 2027-05-09 | **`#132` 完备性判据会把包版本判「未归类」**（`pi-subagents 0.x` 这类；现仓 0 命中）。处置口径已定（写 `≥` 或加「截至」），到期回看是否需要开特例。判定命令：`grep -rnE "pi-[a-z]+[[:space:]]+[0-9]+\.[0-9]+" $(git ls-files "*.md" \| grep -vE "^docs/(adr\|prds\|releases\|reports)/")` | 批次 E QA P3-3(c) |
| M20261028-F5 | 定时 · 2026-12-28 | **到期重评** 插件 0.1.0 × CLI 1.6.2 版本耦合（工具集合/行为无版本承诺）；期间观察上游 | 定时：**2026-12-28** |
| M20261014-F1 | 定时 · **续期 2027-02-14** | `pi-ask-me` 旧 SDK 子树 12 high（已接受）。**2026-11-16 复核**：上游仍 **0.1.1**（`npm view pi-ask-me version`），8 个月未发版 ⇒ 续期，期间观察上游升版；台账 `docs/reports/M20261014-pi-ext-update-followups.md` | 定时项续期 |
| M20261102-F1 | 观察 · 2026-12-31 | **`check` 对 legacy 全量安装的同名机制卡副本跳过冲突检查**（T537 RD 范围外稳健性增补）：跳过逻辑若过宽，会漏报「下游卡与机制卡同名」这类人为异常；首次真实使用后决定是否文档化/加断言 | T537 观察项（PM 登记） |
| M20261102-F2 | 观察 · 2026-12-31 | **`test:t4:full` 用例 02 真 `pi` 动态注册超时 flake**：RD 一次 5 跑中 2 次 `rc=124`（`timeout 120`，stdout 已出 82,900 B，非无凭据）；同批 QA 7 次运行（full ×3 + `--case 02` ×3 + `npm test` ×1）全 PASS、单跑 8–15 s ⇒ 量级差约 10× = 既有 O-1 类网络/负载抖动，非代码引入。候选处置：超时上调 /「真 pi 慢」与「无凭据」分开计数，独立任务做 | RD 转办（M20261102 报告 §四）· **复现率 ≈20 跑 3 次 ≈15%**（RD 5 跑 2 · QA 7 跑 0 + 本轮 2 跑 1 · PM 2 跑 0）⇒ 升级待派发候选 |
| M20261109-install-scripts | 已接受 · 2027-05-09 | **`pi update --extensions` 报 3 条 install-scripts 未授权**（`protobufjs@1.6.6`/`1.6.5` postinstall 生成代码、`@google/genai@1.52.0` preinstall 为 no-op）：均为上游依赖脚本，`pi-subagents` 功能实测正常 ⇒ **不 approve**（维持默认安全姿态），到期动作 = 若 pi-subagents 出异常再回看 | PM 裁决（2026-11-09，用户报障输出） |
| T552-asym | 接受 · 2027-05-09 | **`close` 两条入口对「名册同 cwd 重复条目」非对称**（T552 明示设计）：全名分支去重后**采用**（用户显式键）；裸名分支去重后**仍 die**（只修文案）。理由 = 裸名多一层「本仓同名多 pane」风险，采用会走到句柄层而 tmux 按标题取首条 = 猜（T551 要堵的形态）。判定要点：到期回看是否已把「同名多 pane」在 fleet 层做成显式拒绝（若已做 ⇒ 两分支可统一为采用）| T552 判据 v3 · `docs/reports/151-lite-spec.md` §二 |
| T555-legacy-lint | 接受 · 2026-12-31 | **`t4_scan_term_bare_calls` 第 2 参与 `fixtures/term-legacy-allowlist.txt`（baseline 0 条）单后端后已成壳**：本批不删（避免同批既删后端又删 lint 的连带面）。到期动作 = 若 allowlist 仍 0 条 ⇒ 删该参数与夹具 + `cases/06` 对应 4 条负控 | T555 实施回执 · `docs/reports/555-impl-rd-infra.md` |
| T552-nits | 观察 · 2027-05-09 | **`cases/38` 两处弱耦合**（QA 终检 P3，均自曝不假绿）：① m 态「不说『N 个仓』」是对**全输出**的子串扫描，日后别的路径打印「个仓」会假红；② 负控⑦ 锚落在 `_term_herdr_reclaim` 文案上，该文案合法改写会让 38 红（自检点名「锚未命中」）。判定要点：到期回看 38 是否已改用结构化判据（如 JSON 字段）而非子串 | T552 QA 报告 §追加二 |
| T551-R2R6 | 接受 · 2027-05-09 | **`close` 裸名归属的两个既有边界**（T551/#146 三态决策留下的，非回归）：① **R2** 名册条目缺 `cwd` 时该条目对仓过滤不可见（`intercom_roster` 逐行 awk 需 name/cwd 成对）；② **R6** herdr 后端 + 名册缺该名 `cwd` ⇒ 采用候选后 repo 无法校正，仍可能报「未运行（无需回收）」rc=0。**明示不修**：R2 只能靠 pane cwd 兜底，而 arch 否定条件明禁「pane cwd 充当名册唯一判据」（第二事实源）；R6 只能把 0 命中改 die ⇒ 破 D1/⑤ 兼容面（旧会话将不可回收）。判定要点：到期回看 herdr 名册是否已稳定给出 `cwd`（有 ⇒ 两条同时失效）| T551 QA 报告 §八 · v0.25.1 |
| T545-O1 | 接受 · 2027-01-31 | **卡会话跨仓同 core 不判重**（旧行为延续、非回归）；到期重评是否加 `@scope` 强制。判定命令：`grep -n "fleet_scope_slug" .agents/scripts/nao-fleet.sh` —— 若结果只出现在放置键/显示名、未参与**判重**，则本条仍成立 | #96 全链路终态行 |
| 96-未验三项 | 观察 · 2027-06-30 | **真机 attach 重排 / pi TUI 最小行列 / `pane move` 后长稳** —— PRD 标注「未验」。**人工判定型**（无机械命令：真机行为类；`grep` 只能命中设计/实现报告里的**提及**，不能当已验证据 —— 实测 8 处命中全为提及）。判定要点：到期时在 `docs/reports/` 找**真机实测结论**（有 ⇒ 关闭并回填该报告指针；无 ⇒ 续期）| #96 全链路终态行 |
| T545-same-slug | 接受 · 2027-01-31 | **同 slug 两仓共用 workspace**（label=slug 兜底）；到期重评是否加仓标识。判定：`grep -n "fleet_scope_slug" .agents/scripts/nao-fleet.sh` 看放置键是否已含仓后缀 | T545 验收行 · 方案行 |

**本批关闭（三出口 = 关闭，2026-11-09 · `M20261109-queue-slim`）**：`T535-O2` —— 早已由 T536 B 项修好（`t4_cli_supports` 现用 here-string，`grep -n 'printf .*| *grep' tests/t4/lib.sh` = 0），台账行陈旧 ⇒ 关闭 · `T536-O2` —— 纪律本已存在（`AGENTS.md:23` 改卡必须 bump `version`+`updated`），本批补「无同批例外」半句 ⇒ 关闭 · `T529-D3` —— 本批交付（`MIN_PI_VERSION` 单一事实）⇒ 关闭 · `M20261102-F3` —— 早已标注关闭却仍占行 ⇒ 删除。

## 已回执待验收

| 任务编号 | 回执摘要（≤150字） | 详情路径 | 待办 |
| :--- | :--- | :--- | :--- |

## 挂起（被抢占 / 降级）

| 任务编号 | 挂起原因 | 恢复方式 |
| :--- | :--- | :--- |
| T628 | 用户 2026-12-03「先不开工，暂定」；且待裁：`pm-operations.md` §一「worker 发现者开单权」（直接开 Issue、无确认、未限仓）与「仅 PM 提 + 须用户确认」冲突 | 用户说继续 ⇒ 先裁该冲突再开工；PRD 与开工卡已就绪 |
