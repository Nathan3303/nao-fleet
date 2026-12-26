# PRD · 参考页措辞 + stale 扫发布说明待核验 + 快照刷新

- 任务：**T713**（Issue [#542](https://github.com/Nathan3303/nao-fleet/issues/542)）· 分支 `feat/542-t713-cleanup` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：对话结论（2026-12-26 用户「继续」；含 T712 QA 非阻断观察）

## TL;DR

- **做什么**：① 文档站 `/reference/workbench` 中「workflow 契约」节说明精确化：无论是否声明 `workflow.txt` 都会输出该节标题；未声明时标「未声明（跳过契约核对）」（D<n> 按 iteration 契约输出）；② `workbench stale` 本地巡检增扫「发布说明待核验」：`.nao-fleet/tasks/*/release-notes-v*.md` 头部状态为「待核验」且本地已存在对应 tag `v<版本>` → 列入候选修补项（发布后忘回填）；tag 未建（尚未发布）不报；状态「已核验」不报；无匹配零输出；`--all` 复用同一本地函数自然生效；③ `task-idx.md` 顶部 PM 接续快照刷新（立项时进行中态、合并前归档提交时回到空闲态并指向 T713）。
- **给谁**：使用 workbench stale 的 PM 与用户；文档读者。
- **成功标准**：参考页措辞与实际输出一致；stale 夹具三态（待核验+tag 存在→报；待核验+无 tag→不报；已核验→不报）稳定；本仓（v0.60.0 已回填已核验）零新噪音；既有 stale 输出节/rc 不变；用例 94/95/62 + 文档站 + user-view-check 绿。
- **不做什么**：不改 `acceptance`/`release`/`draft` 行为；不跨仓调 gh；不改 workflow 定义/角色卡；不改历史发布说明；不改 product.md（另行确认）。

## 五、业务规则

- 发布说明状态判定：读文件头部行 `- 状态：待核验`（允许其后空白/标点；不含「已核验」）；版本从文件名 `release-notes-v<X.Y.Z>.md` 提取；对应 tag `v<X.Y.Z>` 用调用仓本地 git 判定（`git -C <仓根> rev-parse -q --verify refs/tags/v<X.Y.Z>` 成功即存在；无 git/非仓不报不崩）。
- findings 格式与既有候选修补项一致：`<任务号>\t发布说明待核验（<相对路径>；tag v<X.Y.Z> 已存在）`；输出到既有「候选修补项」节，不新增输出节；不改变 rc。
- `--all` 时在联动仓各自仓根内判定各自 tag（复用 `workbench_stale_local_lines` 子 shell 机制），不跨仓调 gh。
- 参考页改动只动措辞，不改变既有字段/用法/示例。
- 新增函数（如适用）同步 `.agents/scripts/fleet/functions.txt`；回归用例放 `tests/t4/cases/94-workbench.sh`（并在 95 若涉及发布说明目录语义则最小同步）；含失败演练/变异。

## 七、AC

验证接缝候选：`tests/t4/run.sh --case 94` + `--case 95` + `--case 62` + `check` + 文档站 build/check:links + user-view-check（待 QA 确认）。

### 主路径

- **AC1**：Given `/reference/workbench`，When 查「workflow 契约」说明与 `workbench acceptance` 实跑，Then 页面与实现一致（未声明 workflow 也输出该节标题并标「未声明（跳过契约核对）」；有声明按契约核对；D<n> 按 iteration 契约）；措辞不误导。

### 异常

- **AC2**：Given 夹具 `.nao-fleet/tasks/T9xx-x/release-notes-v9.9.9.md` 头部 `- 状态：待核验` 且本地已有 tag `v9.9.9`，When `workbench stale`，Then 候选修补项点名该任务「发布说明待核验」；Given 同状态但无 tag `v9.9.9`，Then 不报；Given 状态「已核验」+ tag 存在，Then 不报；Given 本仓现状（v0.60.0 已核验、未发布 tag 无待核验 notes），Then 零新噪音；`--case 94` PASS（PASS/SKIP/DEGRADE/NOTE 精确数字）。

### 边界

- **AC3**：Given `task-idx.md`，When 本任务立项与归档提交，Then 顶部「PM 接续快照」反映当前（立项 commit = 进行中 T713；归档 commit = 空闲、上一批 T713 已收尾）；正文不参与索引解析（check rc=0）。

### 负向闭环

- **AC4**：Given 门禁，When 跑 `check` / `check:agents` / `--case 94` / `--case 95` / `--case 62` / 文档站 `build`·`check:links` / `user-view-check`，Then 全 rc=0（全量归发版前）；`--all` 联动仓夹具含发布说明待核验可点名、他仓无 git 不崩。

### 设计一致性

- **AC5**：Given 交付，When 检查，Then PR 正文含「文档同步」节与 `Closes #542`；参考页/文档同步；归档行随本 PR（PM 合前提交）。

## 八、上线闭环

- **发布节奏**：PATCH（文档 + 工作台小增强）→ 攒批后再发版。
- **回滚**：revert 本 PR 即可（无数据迁移）。
- **台账 / 索引**：task-idx 本批行 + 归档行随本 PR。

## 九、变更治理

- **谁定**：PM；细节按实现对 RD 授权对齐。
- **怎么改**：后续走新任务 PR。
- **ADR**：不需要 —— 沿用既有 stale/workbench 约定。
