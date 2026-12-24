# PRD · Issue 收尾闭环与 user-view-check 两处小修

- 任务：**T688**（Issue [#486](https://github.com/Nathan3303/nao-fleet/issues/486)）· 分支 `feat/486-issue-close-and-user-view-fixes` · 类型：feat
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「全部做了吧，按你说的先 1+2 然后 3+4 最后 5」）

## TL;DR

- **做什么**：把「合并后关 Issue」写进 PM 检查清单（两通道中立）；修 `apps/user-view-check` 的 `fail()` 清理与 `--verbose` 夹具说明两处小问题。
- **给谁**：PM（别再漏关 Issue）；文档维护者（`user-view-check` 输出不误导、不残留临时目录）。
- **成功标准**：清单含该条目；异常退出后 /tmp 夹具被清理；`--verbose` 区分预置与 init 产出；判定逻辑不放宽。
- **不做什么**：不改角色卡、不加联网 check 探针、不改白名单/判定语义。

## 一、问题证据

- T684/T685/T686 合并后 Issue #477/#479/#481 仍是 Open，2026-12-24 才手动补关并订正评论；`github-flow.md` 阶段 8 虽写「关 Issue」，但 `checklists/pm.md` 没有对应核对项，实际漏做。
- T685 QA 非阻塞观察：① `check.mjs` 的 `fail()` 直接 `process.exit(2)`，在 try 内被调用时会跳过 finally 的临时夹具清理（/tmp 残留）；② `--verbose` 报「夹具 24 项」含 3 项夹具预置（`.pi/settings.json`、物化 shim、`.git/`），易误读成 init 产出。
- 反证（不是问题）：`github-flow.md` 阶段 8 已有「关 Issue」文字，不需要再改流程；痛点只是 PM 侧没有核对条目。

## 二、目标指标

- 合并后漏关 Issue 数：3 → 0（清单条目 + 合并后 `gh issue list --state open` 复核）。
- `user-view-check` rc=2 异常路径残留临时目录数：>0（存在）→ 0。
- `--verbose` 输出明确标注夹具预置项（3 项）与 init 产出项数。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 0.5 人天 = 4。

## 三、范围 / 非范围

- **范围内**：`.agents/checklists/pm.md` 增 1 条两通道中立核对项；`apps/user-view-check/check.mjs` 两处小修 + `apps/user-view-check/README.md` 同步。
- **非范围**：不改角色卡（版本 bump 与广播成本不划算）—— 理由：清单条目足够；不改 `github-flow.md` —— 理由：阶段 8 已有文字。
- **非范围**：不新增 `check` 的 Issue 探针 —— 理由：`gh` 需联网，`check` 离线；改为清单 + 复核命令。
- **非范围**：不放宽任何判定（fail-closed 与白名单语义不变）。

## 四、用户场景

- **PM 合并后**：按 `checklists/pm.md` 条目在 Issue 上同步并关闭，跑 `gh issue list --state open` 复核。
- **维护者**：跑 `user-view-check --verbose` 能看懂哪些是夹具预置、哪些是 init 产出；异常时不留 /tmp 残留。
- **状态清单**：命令行工具，退出码 0/1/2 语义不变。

## 五、业务规则

- 新核对条目放 `checklists/pm.md` 独立段 `## 收尾核对（两通道中立 · 完整 1 项）`（位于 `## 硬性红线（完整 18 项）` 段之后、交付检查清单之前；不增红线 18 项计数；G1 清单计数闸要求该段声明 1 项 = 实际 1 个 `- [ ]`），文案含「合并后同步并关闭 Issue」与复核命令 `gh issue list --state open`，并写「两通道中立」。
- `fail()` 不得跳过 finally 清理：异常路径仍 rc=2、stderr 仍一行错误；临时夹具目录必须被删除。
- `--verbose` 输出区分「夹具预置」与「init 产出」（如标注预置 N 项），判定基准仍是 init 产出 + 白名单，不得放松。
- README 与实现保持同一口径。

## 六、NFRs

- **可回滚**：两份文件小改，单条 revert 可退。
- **零残留**：异常退出不残留 /tmp 夹具。
- **兼容**：`user-view-check` 默认输出与退出码不变（除 verbose 的说明与异常路径清理）。
- **可测**：QA 可用单条命令触发异常路径与 verbose 核对。

## 七、AC

验证接缝候选：`node apps/user-view-check/check.mjs`（正常/反例）+ 异常路径复现命令 + `bash .agents/scripts/nao-fleet.sh check`（待 QA 确认）。

### 主路径

- **AC1**：Given `.agents/checklists/pm.md`，When 查看，Then 有独立段 `## 收尾核对（两通道中立 · 完整 1 项）`，段内含恰 1 条「合并后关闭 Issue」`- [ ]` 核对项（含 `gh issue list --state open` 复核命令），红线 18 项编号/计数未变，G1 计数闸不报。

### 异常

- **AC2**：Given 触发 `user-view-check` 的异常路径（环境/夹具/参数错误，rc=2），When 命令结束，Then 退出码 2 且临时夹具目录已删除（无 /tmp 残留）。

### 边界

- **AC3**：Given `node apps/user-view-check/check.mjs --verbose`，When 查看输出，Then 夹具预置项（`.pi/settings.json` / 物化 shim / `.git/`）与 init 产出项被明确区分或标注，不再合称 24 项产出。

### 负向闭环

- **AC4**：Given 现有判定，When 把 `skills.md` 的 `$NAO_SKILLS/.agents/skills/pm-operations.md` 改回裸写，Then `check.mjs` 仍 rc=1 并点名 `文件:行: 命中路径`；恢复后 rc=0（小修不得放宽）。

### 设计一致性

- **AC5**：Given 改动后的仓库，When `bash .agents/scripts/nao-fleet.sh check` · `npm run check:agents` · `node apps/user-view-check/check.mjs`，Then 均 rc=0；README 与实现口径一致。

## 八、上线闭环

- **发布节奏**：PATCH → 随本迭代 v0.55.0。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；全量 `npm test` 归发版前。

## 九、变更治理

- **谁定**：PM；条目文案与 app 行为变更同批更 README/用例。
- **怎么改**：新增白名单/判定规则须另立任务（本次不动）；清单条目编号不新增红线。
- **ADR**：不需要 —— 理由：小修与清单条目，无架构取舍。
