# PRD · 显式触发技能：in-your-own-words 与 show-me-your-work（D7 推进）

- 任务：**T749**（Issue [#615](https://github.com/Nathan3303/nao-fleet/issues/615)）· 分支 `feat/615-t749-explicit-skills` · 类型：feat
- 状态：已定稿 · 更新：2026-12-31 · Owner：PM
- 来源：用户 2026-12-31 确认「讨论记录更新完了就安排推进做 inyourownwords 和 showmeyourwoek」；依据 D7 讨论记录（`D7-pstack-followup-skills`，用户已拍板设计边界）

## TL;DR

- **做什么**：新增两个**按需扁平规程**（不复制 pstack 原文、不新建独立 pstack skill 目录）：
  1. `.agents/skills/in-your-own-words.md`：**仅显式触发**的 PM 复述确认技能——用户明确要求「复述 / 确认理解 / in-your-own-words」或明确告知 PM「你需要复述」时，PM 用自己的话复述目标/问题/约束/不确定点并请用户确认；不每次需求/开工自动复述、不设固定门禁；引用署名 pstack MIT。
  2. `.agents/skills/show-me-your-work.md`：方案 A **只读汇报层**——显式触发；默认范围=当前会话本次请求之前的最后一条用户消息/确认（含“继续/确认”）之后变更，可任务号/时间窗/只报阻塞覆盖，无锚点/首次对话标「当前任务/会话全量」；全角色可用（worker 自汇报 5–12 行；PM 汇总 60–80 行）；PM 只读持久证据/worker 日志/任务产物汇总，**v1 不通过 intercom 向 worker 发显式汇报请求**；不新增 TSV/运行时/CLI/持久 cursor；只读不编造/关键决策带出处/缺失标未核未记录/不泄露敏感值/不贴大段原文；引用署名 pstack MIT。
- **给谁**：PM（复述确认、汇报汇总）与所有角色（汇报自己的工作）；最终用户（无需翻日志即可看关键决策与证据）。
- **成功标准**：两技能内容忠实 D7、触发边界写死；D7 状态 decided/promoted-to T749 且 `workbench acceptance D7` rc=0；PM 卡 v58 指针 + role-kernel 全角色指针可达；文档站 `/skills` 更新为 20 份按需规程；product 基线同步；静态断言/计数同步；全部门禁绿。
- **不做什么**：不做方案 B 决策轨迹 TSV / 持久 cursor / 新 CLI / 新脚本 / 新运行时/配置字段/新 gate/新 workflow；v1 不做 PM 通过 intercom 主动请求 worker 汇报；不复制 pstack 原文/整包搬运；不改 `roles.yaml`/`workflows.yaml`/scripts/bin/package.json/版本号；不发布；不改历史任务/讨论 D1–D6；不实现 D7 其它观察候选（why/how 等）。

## 五、业务规则

- **显式触发是硬约束**：两技能只能由显式请求触发（用户/PM），不得写成“每次需求/开工/收尾自动调用”，不得设为门禁；`in-your-own-words` 仅在用户明确要求复述/确认理解或明确告知 PM 需要复述时调用；普通对话/写 PRD/派单不自动复述。
- **in-your-own-words 的 PM 口径**：用自己的话复述（非照抄原话）用户目标、要解决的问题、关键约束/非目标、当前不确定点；只请用户确认，不进入实现/派单/PRD；等用户确认后再继续；输出精炼（建议 ≤15–20 行），用户语言，不编造用户未说的内容；归属 PM 范围（其它角色不按本技能默认复述）。
- **show-me-your-work 的范围/角色口径**：
  - 默认锚点：当前会话本次请求之前的最后一条用户消息/确认（含“继续/确认”）的时间点；用户指定任务号 / 时间窗 / 只报阻塞时按覆盖；无锚点/首次对话标「当前任务/会话全量」，不假装“自上次以来”。
  - 证据源（只读）：任务目录 `kickoff.md`/`prd.md`/`qa-verify.md`/`fix-note.md`/`defects.md`、`task-idx.md`/`task-archive.md`、`logs`（`--audit` / `--raw`）、`workbench acceptance`、PR/commit（gh/git）、QA 报告、usage、会话上下文。
  - 全角色可用：worker 自汇报 5–12 行（结论 / 关键决策+原因 / 证据 / 阻塞或未核 / 下一步）；PM 汇总 60–80 行（一句话结论+范围锚点 / 关键决策+为什么+证据指针 / 交付与验证（门禁/QA 数字、失败/SKIP/降级/未核）/ 需决定/风险/阻塞 / 证据索引）；PM 可从持久任务产物/日志/worker 汇报文本汇总 worker 结论并保留来源；v1 **不**用 intercom 主动向 worker 发汇报请求，不打断在线 worker；证据缺失写「未记录/未核」。
  - 纪律：只读；不编造/不把计划当完成；关键决策带出处（任务号/commit/PR/报告/日志时间点）；不泄露敏感值；不贴大段原始 JSON/日志（给路径/命令/行段指针）；用户可读少内部黑话。
  - v1 不做 TSV/持久 cursor/CLI/脚本/运行时记录；方案 B 后置待真实问题再议。
- **来源与署名**：两个文件内保留 `来源：cursor/plugins · pstack（skills/<name>）· 作者 poteto（Lauren Tan）· MIT`；本仓为改写/汇报层适配，不逐字复制 pstack 原文；MIT 许可声明保留。
- **可达性与 D7 同步**：
  - `in-your-own-words`：在 `.agents/prompts/product-manager.md` 按需技能列表加一行显式触发指针（不自动调用）；**PM 卡 version 57→58、updated 2026-12-31**，≤180 行；PM 验收后广播 `card pm v58`。
  - `show-me-your-work`：在 `.agents/common/role-kernel.md` 加一行全角色指针（用户显式要求汇报工作/查进展时读；显式触发、不自动）；不改任何角色卡 version（common 无卡版本）。
  - `skills/README.md` 登记两技能与显式触发/署名；D7 `notes.md` 更新为 `decided`、`promoted-to：T749`，追加 2026-12-31 推进决策（用户确认实现；立项范围/落点）；保留 `未决` 节与 D7 acceptance 必需节/标记（`workbench acceptance D7` rc=0）；`task-idx.md` Discussions D7 行 status 改 `decided`（格式与 D5 一致，promoted 列保持现状约定）。
- **文档站与 product 基线**：
  - `apps/document/content/skills.md`：按需读规程 18→20（description、intro、标题、下面 N 份全部同步），按需表格补两行（给谁/何时读/讲什么；显式触发口径；`$NAO_SKILLS` 路径），用户视角/无内部黑话；`apps/document` build/check:links 通过。
  - `.nao-fleet/product.md`：现状能力补 1 条 T749（两显式技能边界/落点）；按需读规程 18→20（相关引用计数同步）；变更记录追加 1 行（2026-12-31、T749、确认人用户确认 2026-12-31、版本保持 0.67.0）；10 固定章/无表格/≤120 行（当前 108，预计 ≤112）；不改已发布 npm 版本 0.67.0；非目标段不变。
- **测试与计数**：
  - 新增 2 个 `.agents` 文件 → files 142→**144**：同步 `tests/t4/cases/06-contract-guards.sh` `CHECK_GOLD_LINE`（附 T749 注释 +2）；搜索其它硬编码 142/18 份/PM v57/updated 等并同步（含 case 61/98 的 product/skills/pm 断言与 T745/T747 扫描 token）。
  - 在既有静态 case（优先 case 61）补 T749 断言与 ≥2 组变异：两技能关键标记/触发边界/署名/范围/输出/v1 限制；PM 卡 v58 指针/updated/行数；role-kernel 指针；D7 decided/promoted-to；skills 20 份；product 20 份/事实；files=144、functions=384、例数 87 不变；D7 acceptance rc=0。
  - 不改功能脚本/CLI/运行时；不新增用例编号（仍 87）。
- **发布/版本**：本单不发布、不改 package.json/package-lock 版本；product 只刷事实与已发布版本保持 0.67.0；发版留后续任务。

## 七、AC

验证接缝：`check` / `check:agents` / `workbench acceptance D7` / t4 case 06、61、98（及触及）/ 文档站 build+links / user-view-check。

### 主路径

- **AC1（in-your-own-words）**：`in-your-own-words.md` 存在且含显式触发硬约束（仅用户明确要求复述/确认理解或明确告知 PM 需要复述；不每次/自动/门禁）、PM 复述步骤（用自己的话复述目标/问题/约束/不确定点→请用户确认→确认后再继续）、输出精炼与不编造、pstack MIT 署名；`product-manager.md` 按需技能列表新增指针（显式触发、不自动），PM 卡 version=58 / updated=2026-12-31 / ≤180 行且无其它删改；`skills/README.md` 登记。
- **AC2（show-me-your-work）**：`show-me-your-work.md` 存在且含：显式触发（用户明确要求/PM 显式要求 worker；不自动）；默认范围锚点（本次请求前最后一条用户消息/确认后；可任务/时间窗/只报阻塞覆盖；无锚点标全量）；证据源清单；全角色可用（worker 5–12 行 / PM 60–80 行模板）；PM 只读持久证据/日志汇总 worker、**v1 不通过 intercom 主动请求 worker**、缺失标未核未记录；不新增 TSV/运行时/CLI/持久 cursor；只读/不编造/证据指针/不泄露敏感值/不贴原文；pstack MIT 署名；`role-kernel.md` 加短指针（全角色可达、不自动）；`skills/README.md` 登记。

### 异常/边界

- **AC3（D7 同步）**：`D7-pstack-followup-skills/notes.md` 状态 `decided`、`promoted-to：T749`，追加推进决策（用户 2026-12-31 确认实现、范围/落点），保留未决（why/how 等后置、方案 B 后置、效果观察）；`research.md` 如补记署名/日期一致；`workbench acceptance D7` rc=0（notes/research ✅、三门 ✅、缺产物 0）；`task-idx.md` D7 行 status=decided、Tasks 本任务行 + 归档行（PM 合前提交）。

### 一致性/文档

- **AC4（文档站/基线/测试）**：`skills.md` 按需规程 20 份（description/intro/标题/表格 4 处一致）+ 两行新表项（`$NAO_SKILLS` 路径/显式触发/给谁/讲什么），无旧 18 份残留；docs build/check:links rc=0；user-view-check rc=0（41 文件）；`product.md` ≤120 行/10 章/无表格/按需 20 份/T749 现状条目/变更记录/已发布 0.67.0；case 06 期望 files=144 及 61/98 计数/版本/措辞同步；T749 静态断言与变异有效；`check` rc=0（roles=7 · files=144）· `check:agents` rc=0 · case 06/61/98/42 等触及用例 PASS；functions=384/例数 87 不变。

### 负向闭环

- **AC5（范围/广播）**：diff 仅：两新技能 + `product-manager.md` + `role-kernel.md` + `skills/README.md` + `tasks/T749` + `tests/t4/cases/{06,61,98（及必须同步）}` + `product.md` + D7 notes（+可选 research）+ `skills.md` + task-idx/task-archive；无 roles/workflows/scripts/bin/package/版本/其它角色卡/其它技能/模板/检查表/历史讨论改动；不发布；广播 `card pm v58` 由 PM 验收后执行（QA 报告注明待 PM，不代广播）。

## 八、上线闭环

- **发布节奏**：不发布（随下个版本发出；版本号保持 0.67.0）。
- **回滚**：未合并关 PR；已合并 revert。
- **台账/索引**：task-idx 本任务行 + D7 行 status decided + 归档行随 PR；product 事实已刷新。

## 九、变更治理

- **谁定**：PM / 用户（D7 决策已定；本 PRD 落地边界）；两技能文案由 rd-infra 按 D7/PRD 编写，QA 独立验收。
- **怎么改**：后续新技能/自动触发/门禁/TSV 需按机制沉淀四规则另立任务或 D 讨论；不改本单边界。
- **ADR**：不需要 —— 按需规程/文档/指针/静态断言，无结构性架构选型。
