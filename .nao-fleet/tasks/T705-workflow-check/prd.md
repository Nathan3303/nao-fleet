# PRD · workflow 可检查（任务声明类型 + workbench 按 workflow 契约核对）

- 任务：**T705**（Issue [#525](https://github.com/Nathan3303/nao-fleet/issues/525)）· 分支 `feat/525-workflow-check` · 类型：feat
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：用户 2026-12-26「同意，按你建议规划任务并完成」（建议 B）

## TL;DR

- **做什么**：让 workflow 从声明变成可检查——任务在任务目录用 `workflow.txt` 声明类型（如 `docs`/`chore`/`feat`）；`workbench acceptance` 增「workflow 契约」节（类型 + 必需产物存在性 + gates 清单）；`workbench stale` 报进行中任务缺必需产物；`workbench draft` 带类型与契约提示。
- **给谁**：PM（验收时不用人肉对照 artifacts/gates）；QA/用户（缺产物可被点名）。
- **成功标准**：声明/未声明/未知类型三态口径清晰；acceptance/stale/draft 均按 `workflows.yaml` 契约工作；只读不变；文档/用例/门禁 rc=0。
- **不做什么**：不自动写产物/skipped 补文件、不自动判定 gate 通过、不改 workflows.yaml 定义、不改角色卡。

## 一、问题证据

- `workflows.yaml` 定义了每类 workflow 的 `artifacts`/`gates`，但实际核对靠人肉（T704 前更是只有三类）；`workbench acceptance` 只查固定 7 节，不看任务属于哪类 workflow、缺不缺 `kickoff.md`/`prd.md`/`qa-verify.md` 等。
- 任务类型没有显式落盘：PRD 头部「类型」写法不一（`feat` / `docs / feat` / `feat / 机制约定`），机读不可靠。

## 二、目标指标

- 任务类型声明：任务目录 `workflow.txt`（单行类型名）— 新增约定；缺省不阻断、按「未声明」口径。
- acceptance 新增 1 节「workflow 契约」：类型 + 每项 artifact 的 ✅/❌（文件存在性）+ gates 清单（可解析项标数字/指针）。
- stale 增一类本地发现：声明了类型的进行中/待验收任务缺必需产物 ⇒ 逐条点名（任务号 + 缺哪个文件）。
- 结论：优先级筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 1 人天 = 2。

## 三、范围 / 非范围

- **范围内**：workbench 实现（`acceptance`/`stale`/`draft` 增 workflow 契约处理）；`workflow.txt` 约定写入 `deliverable-docs.md §十`（任务目录文件清单）+ `nao-fleet-workflow/SKILL.md` 执行顺序（落 `workflow.txt`）+ `05-task-runtime.md` workbench 用法 + README；用例扩展（`94`/`95`/`96` 或新 `97`，按契约最小改动）；计数同步（06/62/functions 等若受影响）。
- **非范围**：不改 `workflows.yaml` 定义；不自动创建/猜测产物；不自动判定 gate 语义（gates 只列清单+可解析项如 qa-verify 存在/门禁数字已在既有节）；不改角色卡（product-manager.md 指针仍旧三类 → 另立小任务同步）；不改台账结构；不做自动写文件。
- **非范围**：不改既有 acceptance 7 节顺序与语义（新增节追加在末尾/用量后）。

## 四、用户场景

- **PM 验收**：`workbench acceptance T705` 输出新增「workflow 契约」节：`类型：feat`（来自 `workflow.txt`）、artifacts 三项各 ✅/❌、gates 清单；缺 `qa-verify.md` 直接 ❌。
- **PM 巡检**：`workbench stale` 对进行中任务（有声明类型）查 artifacts，缺则列候选修补项。
- **PM 草稿**：`workbench draft kickoff T705` 输出带「workflow：feat + 必需产物/门禁」提示（来自 workflows.yaml）。
- **异常**：未声明 `workflow.txt` ⇒ 输出「未声明 workflow（不核对契约）」不阻断；`workflow.txt` 写了未知类型 ⇒ 标「未核（未知 workflow 类型: xxx）」不写成通过；rc 仍 0（用法错误仍 2）。

## 五、业务规则

- **声明**：任务目录 `workflow.txt`（UTF-8，单行类型名；忽略首尾空白与空行；多余空白/多行/非已知类型 → 见异常口径；不自动写）。类型名必须在 `.agents/workflows.yaml`（含 overlay 可覆盖/新增）存在。
- **acceptance**：既有 7 节保持不变并在其后追加「workflow 契约」节：
  - 声明了合法类型：`类型：<type>`；逐 artifact 列 `<文件>：✅ 存在 / ❌ 缺失`（任务目录内文件存在性）；列 `gates：<gate1>, <gate2>...`（来自 workflows.yaml；可解析项如 `qa-verify.md` 存在性即可见，`check` 门禁数字属性从既有 QA 门禁节读，不重复执行）；缺 artifact 时该节汇总 `缺产物：<n> 个`，**不阻断 rc=0**（报告事实，不写成通过/失败判定）；
  - 未声明：输出「workflow：未声明（跳过契约核对）」；
  - 未知类型：输出「workflow：未核（未知 workflow 类型：<值>）」，不写成通过。
- **stale**：对台账进行中/待验收任务，若任务目录有合法 `workflow.txt` 且缺必需 artifact ⇒ 输出一条候选修补项（点名任务号 + 缺的文件）；未声明类型的不报（不猜）；未知类型报「未知 workflow 类型」一条。
- **draft**：`draft kickoff|issue|dispatch <任务号>` 若任务目录有合法 `workflow.txt` ⇒ 输出带 `workflow：<type>`（及该类型 artifacts/gates 提示）；未声明/未知 ⇒ 维持现状/标未核；不写文件。
- **只读**：全部只 stdout；不改文件/不调平台写操作；既有 acceptance 7 节顺序/内容与 stale/verify/draft 既有输出不变。
- **文档**：`deliverable-docs.md §十` 任务目录文件清单增 `workflow.txt`（可选声明）；`nao-fleet-workflow/SKILL.md` 执行顺序加「当前任务类型可写入任务目录 `workflow.txt`」；`05-task-runtime.md`/README 的 workbench 用法补 workflow 契约一句（用户视角路径）。

## 六、NFRs

- **离线**：不联网。
- **可测**：夹具任务目录（有无 workflow.txt / 未知类型 / 缺 artifact）；断言 stdout 行与 rc；只读自证（前后 git status 空）。
- **兼容**：既有 workbench/acceptance/stale/draft 输出与退出码除新增节/提示外不变；`check`/`check:agents`/文档站门禁不回归。
- **可回滚**：单条 revert。

## 七、AC

验证接缝候选：扩展 `tests/t4/cases/94`/`95`/`96` 或新增 `97`（按契约最小改动）+ `bash .agents/scripts/nao-fleet.sh check` + `npm run check:agents`（待 QA 确认）。

### 主路径

- **AC1**：Given 夹具任务目录含 `workflow.txt`（合法类型，如 `docs` 或 `feat`），When `workbench acceptance <编号>`，Then 输出在原 7 节后新增「workflow 契约」节：类型正确、逐 artifact 标 ✅/❌（存在/缺失与夹具一致）、gates 列出；缺 artifact 时汇总缺产物数；rc=0。

### 异常

- **AC2**：Given `workflow.txt` 缺失 / 内容为未知类型，When acceptance，Then 缺失 ⇒「未声明（跳过契约核对）」、未知 ⇒「未核（未知 workflow 类型：x）」，均不写成通过、rc=0（用法错误仍 rc=2）。

### 边界

- **AC3**：Given 夹具任务目录缺必需产物（如 `docs` 类型缺 `qa-verify.md`、`feat` 缺 `prd.md` 等）且台账「进行中」，When `workbench stale`，Then 输出候选修补项点名任务号与缺失文件；未声明类型的任务不报缺失、未知类型报一条「未知 workflow 类型」。`workbench draft kickoff <编号>` 在声明类型时输出 `workflow：<type>` 与契约提示，未声明时维持原骨架/不误报。

### 负向闭环

- **AC4**：Given 运行 acceptance/stale/draft 前后，When 检查 `git status --porcelain` 与平台动作，Then 工作区不变、不写文件/不调 gh 写操作；既有 acceptance 7 节、stale、release verify、draft 既有输出字段不回归（各态用例断言，必须 PASS 或 SKIP，不得中止）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `check` · `check:agents` · 新/受影响用例（94/95/96/06/62 或新增 97）· 文档站 `build`/`check:links` · `user-view-check`，Then 均 rc=0；`deliverable-docs.md §十` / `nao-fleet-workflow/SKILL.md` / `05-task-runtime.md` / README 同步；未改角色卡与 workflows.yaml 定义。

## 八、上线闭环

- **发布节奏**：MINOR（workbench 行为扩展 + 任务目录新增可选声明文件）→ 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）；本任务在任务目录落 `workflow.txt`（`feat`）作 self-dogfood。

## 九、变更治理

- **谁定**：PM（B 建议口径）。
- **怎么改**：改 `workflow.txt` 约定须同步 `deliverable-docs.md §十` + `nao-fleet-workflow` skill + 用例；改 acceptance 节须同步 help 自篇与用例。
- **ADR**：不需要 —— 理由：读侧检查扩展 + 可选声明文件，无架构取舍。
