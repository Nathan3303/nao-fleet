# PRD · workbench 小增强（acceptance --json + stale --all）

- 任务：**T709**（Issue [#533](https://github.com/Nathan3303/nao-fleet/issues/533)）· 分支 `feat/533-workbench-mini` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：用户 2026-12-26「做 workbench 小增强」

## TL;DR

- **做什么**：① `workbench acceptance <任务号> --json` 输出机读 JSON（事实与文本版一致）；② `workbench stale --all` 按 `.nao-fleet/collaborations.yaml` 只读聚合联动仓的本地 stale 发现。
- **给谁**：PM/脚本（机读验收事实）；多仓场景（只读提醒）。
- **成功标准**：JSON 合法且字段/数值与文本 acceptance 事实一致；`stale --all` 逐仓分组只读输出，无联动/缺路径/无 stale 各态口径清晰；既有 acceptance/stale 输出不回归。
- **不做什么**：不改 acceptance 文本版既有 7 节+契约节；不写文件、不调 gh 写操作；不自动跨仓执行修复；不改 workflows.yaml/角色卡。

## 五、业务规则

- **acceptance --json**：与文本 acceptance 同输入同事实；输出为单个合法 JSON 对象到 stdout（含 schema 版本字段 e.g. `schema: 1`；含 task、workflow 类型与 artifacts/gates 状态、检查项/门禁数字、AC 列表/摘要、usage、验收评论草稿 draft 等，字段命名由实现自定但须自洽可解析）。`--json` 仅对 acceptance 生效；其他子命令/未知旗标按用法守卫 rc=2；加 `--json` 时 stdout 只有 JSON（无杂行），rc 语义不变（0；用法错 2）。缺失/未核项在 JSON 中如实标未核，不伪造通过。
- **stale --all**：读调用方仓根 `.nao-fleet/collaborations.yaml`（旧 `.agents/fleet.yaml` 兼容 + 弃用 warn，同 manifest 口径）；对 `repos[]` 的每个 `path`（存在目录）只读扫描该仓的 `.nao-fleet/` 本地 stale（与单仓 stale 本地规则同口径：台账/任务/分支/缺产物/未知 workflow 等），逐仓分组输出 `仓 <code>（<path>）` + 发现项（无发现打印「无残留」/0 项）；某仓路径不存在 ⇒ 标「未核（路径不存在）」不阻断；无 collaborations/空列表 ⇒ 提示「无联动仓（--all 无可扫）」rc=0；不跨仓调 gh（本地只读）；不写文件。
- **兼容**：`workbench acceptance <编号>`（无 --json）与 `workbench stale`（无 --all）既有输出/rc 不变；只读自证（前后 git status 空）；help workbench 自篇补 `--json` 与 `--all` 用法；文档站 `05-task-runtime.md`/README 同步 1 处（用户视角路径）。

## 七、AC

验证接缝候选：扩展用例 94/95（或新增 98）+ `check` + `check:agents` + 文档站 build/links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务（工作流+artifacts+gates+用量等事实），When `workbench acceptance <编号> --json`，Then stdout 可被 JSON 解析，关键字段（task/workflow/artifacts/gates/门禁数字/usage/draft）与文本版事实一致；rc=0；stdout 不含非 JSON 杂讯。

### 异常

- **AC2**：Given `--json` 与未知子模式/非法参数，When 运行，Then stderr 提示 + rc=2；缺文件/未核项在 JSON 中如实标未核（不伪造通过）。

### 边界

- **AC3**：Given 夹具仓有 `.nao-fleet/collaborations.yaml` 列出 2+ 仓（一仓有 stale 夹具项、一仓干净、一仓路径不存在），When `workbench stale --all`，Then 逐仓分组输出：有 stale 仓逐条点名、干净仓「无残留/0 项」、缺路径仓「未核（路径不存在）」；无 collaborations 夹具 ⇒ 「无联动仓」rc=0；rc 全 0；全程只读（前后 git status 空）。

### 负向闭环

- **AC4**：Given 运行前后，When `git status --porcelain`，Then 工作区不变；无 gh 写操作；既有 `acceptance`（无 --json）文本 7 节+workflow 契约节与 `stale`（无 --all）输出/rc 不回归；变异自证（如伪造通过或漏仓必被断言抓）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `check` · `check:agents` · 扩展/新增用例 · `--case 06/62` · 文档站 build/check:links · user-view-check，Then 均 rc=0；help workbench 自篇含 `--json`/`--all`；05-task-runtime/README 同步；未改 workflows.yaml/角色卡。
