# 开工确认卡 · T733

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T733（Issue [#583](https://github.com/Nathan3303/nao-fleet/issues/583)） |
| 目标（一句话） | 把 2026-12-28 与用户关于 taste 决策习惯记忆的讨论落成新 D 型讨论 D4（notes.md + research.md + task-idx Discussions 登记）。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：写 D4 notes/research + 索引登记 + 自查<br>3. **`qa`**：独立核对 AC1–AC3 与 `workbench acceptance D4` |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 `.nao-fleet/discussions/D4-taste-memory/notes.md` 与 `research.md` 按模板齐全（notes: 编号/状态/关联/背景/候选选项/倾向/决策/未决；research: 编号/状态/关联/结论摘要/来源/适配三栏/未检索到）且忠实记录讨论；AC2 `task-idx.md` Discussions 段登记 D4 行（`- D4 · Taste 决策习惯记忆（用户与 PM） · open · pm · — · discussions/D4-taste-memory/`）且 `workbench acceptance D4` rc=0（产物 notes/research ✅ · 缺产物 0 · 三 gate ✅）；AC3 门禁全绿（check/docs-build/user-view-check/06·62）+ 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` PASS · `workbench acceptance D4` rc=0；全量归发版前 |
| 红线 | 只新增 `.nao-fleet/discussions/D4-taste-memory/{notes.md,research.md}` + `task-idx.md`（PM 台账行/归档行 PM 合前提交）· 不改代码/脚本/测试/角色卡/workflow/历史任务/讨论/发布说明/product.md · 页面无表格？D3 讨论 notes 依法可用列表承载（默认列表；research 适配三栏按模板可列表承载）· 不编造未讨论结论 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-28「把讨论的内容记下来，作为一个新的 D」；**待拍**：D4 内未决项（见 kickoff 要点） |
| 设计类 | 不适用：讨论记录 |
| 发布节奏 | PATCH（文档/讨论）→ 随下一批 |
| 用户确认结论 | **2026-12-28 用户指示记录为新 D** |

## 派单要点（忠实落盘以下讨论内容）

1. **notes.md**（`.nao-fleet/discussions/D4-taste-memory/notes.md`，按 `templates/discussion/notes.md.example`）：
   - 头：编号 D4；状态 `open`（方向讨论达成共识，尚未立项/排期）；关联：2026-12-28 用户讨论「Worker 跨会话偏好记忆 / taste」；`promoted-to：—`；类型可注 iteration · D-only。
   - 背景：常驻多角色会话，用户可直接与 PM/worker 聊；PM 有 `product.md`、`task-idx.md` 接续快照与本会话上下文，worker 只有当前任务 `brief.md`/PRD/kickoff、新任务 `ensure --task` 往往新会话 ⇒ 用户直接对 worker 说的长期偏好、纠正、决策习惯与 PM 的协作习惯在会话回收/压缩后丢失，导致重复叮嘱/行为不一致；参考用户提过的 coding agent「taste 系统」（从用户交互总结纠正与决策习惯）；NaoFleet 需要轻量仓内 taste 载体 + 唤醒可读 + 提炼闭环，同时不碰记忆系统 MCP/向量/跨机。
   - 候选选项（含权衡，至少 A–E）：
     - A 纯手动偏好文件（`.nao-fleet/taste/` 或类似，由用户/PM 手写）——简单可控但依赖自觉、易漏提取；
     - B 自动提炼候选 + 确认/重复升生效 + brief/ensure 注入（推荐）——低摩擦、可审阅、可控噪音；成本中（协议+解析注入+用例）；风险：模型写太多/误提炼 → 用候选隔离+配额+证据门槛+退役压住；
     - C 全自动抽取/向量库/记忆 MCP/跨仓跨机同步——非目标（隐私/成本/越界，product.md 非目标：记忆系统 MCP；9C 暂不立项）；
     - D 写进 AGENTS.md/角色卡/检查表——适合硬规则/团队约定，不适合软偏好与角色差异；作为 taste 的「上升通道」，硬规则不留在 taste；
     - E 不做（只靠会话上下文/task brief）——不解决跨会话失忆与重复纠正。
   - 倾向与已达成共识（讨论记录，非已立项）：
     - 方向：**推荐 B（轻量 taste 闭环）**，D 作为上升通道，C 不做；
     - 载体：`.nao-fleet/taste/_shared.md`（PM 维护：用户跨角色偏好 + PM 通用协作习惯/流程约定）与 `.nao-fleet/taste/<role>.md`（各角色维护：该角色观察到的用户/PM 偏好与自身风格）；仓内文本随仓库提交可审阅；一文档一写者；
     - 双来源：用户决策习惯 + PM 决策/协作习惯（worker 也可提取 PM 或用户的决策习惯落 taste）；来源标注 `用户|PM`；
     - 候选/生效分离：候选默认不注入不生效；生效条件 = 用户明确「记住/以后都这样」、同类纠正 2–3 次带证据、PM 验收确认；一次性情绪/本轮范围决定不入 taste（进 brief/PRD 并同步 PM）；已有硬规则不重复写（上升 AGENTS/卡片/检查表/门禁并删 taste 条目）；
     - 读取：`tasks brief` / `ensure --task` 上下文包自动附加生效 taste（角色专属 + shared，限额截断）；常驻会话角色卡/环境锚点提示开工先读；阶段不改角色卡（需 bump 广播，留到立项 PRD 再定）；
     - 优先级/红线：`用户当前明确指令 > 任务 PRD/AC/门禁/安全红线 > 生效用户 taste > 生效 PM taste > 默认风格`；taste 只影响怎么做/详略/优先级/审美取舍，不能削弱必交产物/门禁/回执/安全；不能因 taste 隐藏风险/异议（三身份「可否/发现」不缩水）；PM taste 与用户偏好冲突按用户执行并告 PM；
     - 防滥用（针对大模型容易什么都写/写太多）：写入门槛四问（跨任务、有证据、可影响未来行为、非已有规则）；候选区不生效 + 条数/字数硬配额（如 `_shared.md` 生效 ≤10、`<role>.md` 生效 ≤5、每角色候选 ≤3、单条 ≤约 60 字；注入总预算截断；具体数值待拍）；单写者 + 受控写入（worker 收尾回执只报候选 0–1 条、可省略；PM 汇总 shared；后续可选受控命令）；格式固定（来源/日期/证据/一句话偏好）；`check`/测试校验格式/配额/重复/冲突；批次复盘合并/退役/清理过期；
     - 与产品重心关系：属主线「协作协议/角色交接 + 机制沉淀与自迭代」，不是记忆系统 MCP/向量/跨机；
     - 讨论中确认的价值：补充 worker 不足（跨会话失忆、偏好对齐、同类纠正反复、PM↔worker 信息不对称、跨角色一致性）；不替代模型能力/硬门禁/仓内事实/任务 AC。
   - 未决问题（待拍板）：1) 是否近期立项/排期；2) 配额与注入预算具体数值；3) 生效阈值（2 vs 3 次）与用户确认方式；4) 首期是否提供受控命令（如 `tasks taste add/show/promote/retire`）还是先文件+check+注入；5) worker 观察到的跨角色 PM/用户偏好是写本角色文件还是汇总 `_shared.md`（避免重复/冲突）；6) 多用户/团队共享仓归属（首版按单用户项目仓，9C 暂不立项）；7) 是否默认随仓库 git 提交（默认是）与是否允许本地私有覆盖。
   - 下一步：用户确认是否立项 → PRD/任务（协议 + taste 文件结构 + brief/ensure 注入 + 角色卡指针（改卡 bump 广播）+ 收尾候选字段 + 用例 + 文档）。
2. **research.md**（`.nao-fleet/discussions/D4-taste-memory/research.md`，按 `templates/discussion/research.md.example`）：
   - 结论摘要：仓内已有记忆层是硬规则（AGENTS/product/卡片）、任务级 brief/memory、PM 接续快照（仅 PM），缺仓级角色级长期偏好与唤醒注入；外部 taste 自动总结可借鉴但全自动/向量/MCP/跨机不做；建议轻量文件+候选/生效+注入+配额。
   - 来源：仓内指针（`.agents/skills/pm-operations.md`、`task-completion.md`、`mechanism-evolution.md`、`tasks brief`/`ensure --task`、`.nao-fleet/task-idx.md`、`.nao-fleet/product.md`、任务目录 `brief.md`/`kickoff.md`/`prd.md`、`.agents/prompts/` 角色卡）；对话：2026-12-28 用户关于 coding agent「taste 系统」经验与本仓多角色场景讨论；**未做外部联网检索**（如实写）。
   - 适配三栏（列表/表格按模板）：现有各记忆层（角色卡/AGENTS/product.md；brief/tasks memory；task-idx 快照）与缺口（仓级角色 taste）；候选方案（手动文件/自动候选+生效/全自动 MCP）的本仓适配点、代价/风险；上升通道（taste → 卡片/检查表/门禁）。
   - 未检索到：未做外部项目/论文检索；如需外部对照另开调研（不编造来源）。
3. **`task-idx.md`**：Discussions 段追加一行 `- D4 · Taste 决策习惯记忆（用户与 PM） · open · pm · — · discussions/D4-taste-memory/`（放在 D3 后；不动 Tasks/Epics/快照区）。
4. 自查门禁：`check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `user-view-check` rc=0 · `bash tests/t4/run.sh --case 06` / `--case 62` PASS（精确数字）· `bash .agents/scripts/nao-fleet.sh workbench acceptance D4` rc=0（notes ✅ research ✅ 缺产物 0 三 gate ✅）· `workbench acceptance T733` 缺 qa-verify 属预期。全量勿跑。
5. 开 Draft PR 到 main（正文含「文档同步」节（仅讨论文档+索引）与 `Closes #583`），回执给 PR 号。
