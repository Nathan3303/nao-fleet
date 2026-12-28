# 开工确认卡 · T725

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T725（Issue [#566](https://github.com/Nathan3303/nao-fleet/issues/566)） |
| 目标（一句话） | 把 QA 打回 → RD 修复 → QA 复验循环与阻塞升级制度化：补返工/复验/升级模板、缺陷台账模板、规程指针与协作文档。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：模板 + 指针 + 文档站 + 计数/用例同步 + 自查<br>3. **`qa`**：独立核对 AC1–AC4 与门禁 |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 四类模板齐全且与现有格式不冲突（不重复既有「派发/回执」正文，只增返工/复验/升级）；AC2 新增 `templates/task/defects.md.example` + `pm-operations.md`/`task-completion.md`/qa·rd 检查表指针（单一出处、同任务分支修复、复验范围、升级路径与权限域）；AC3 文档站 04-collab 增返工循环与阻塞升级用户可见说明（与规程一致）+ user-view-check；AC4 门禁全绿（含 files 计数联动）+ 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` / `--case 61`（及触达用例）PASS；全量归发版前 |
| 红线 | 纯文档/模板/规程/检查表/文档站（不改代码/脚本/工作台/角色卡 prompts；无需版本 bump）· 不改历史任务/讨论/发布说明/product.md · 单一事实不双写规则正文（规程写正文，检查表/文档只给指针或摘要）· 台账/归档行 PM 合前提交 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27「再迭代两个版本」；**待拍**：无 |
| 设计类 | 不适用：协作协议 |
| 发布节奏 | PATCH（docs/协议）→ 随 v0.64.0 |
| 用户确认结论 | **2026-12-27 用户确认「再迭代两个版本」** |

## 派单要点

1. **`.agents/checklists/comm-templates.md`** 追加四类模板（每条与既有标题层级/风格一致，简短可用；引用缺陷台账/回执三身份等既有约定，不复制正文）：
   - `## 返工通知（QA 不放行 / PM → RD）`：任务号/缺陷编号（`DEF-<T>-<n>` 或 defects.md 约定）/严重级别（P0/P1/P2/P3）/现象与判据（文件:行、命令输出）/期望修复与复验范围（缺陷项 + 回归用例）/原分支（同任务分支追加修复，不另开分支/任务；超范围另立任务）/回执要求（done(lite/full) + commit + 自检数字）。
   - `## 返工回执（RD → PM/QA）`：缺陷编号逐条（原因/改动文件:行/修复 commit）/自检命令与精确数字/影响面与未做范围/请 QA 复验；非法/未修须如实写。
   - `## 复验回执（QA → PM）`：逐缺陷结论（Closed/Fixed 或仍 Open + 复验证据 commit/命令/结果）/目标用例与全量口径（未跑说明归发版前）/缺陷台账状态更新/放行或不放行结论；`defects.md` 状态同步。
   - `## 阻塞升级（worker → PM → 用户）`：触发条件（缺权限/需跨仓/用户不可逆决定/需求矛盾/环境阻塞无法绕过）；格式：卡点一句话 + 已尝试（命令/输出）+ 需要谁定什么（1–2 项）+ 未阻塞部分（可继续/已暂停）+ 建议项；升级后不得自行越权（跨仓 issue/不可逆动作必须用户确认）；PM→用户用对话/ask-me，不代答权限域。
2. **新增 `.agents/templates/task/defects.md.example`**：缺陷台账骨架——任务/被测基线/更新；每条：`DEF-编号`（如 DEF-T724-01）/严重级别（P0–P3）/状态（Open/Fixed/Verified/Closed|Won't Fix）/owner/发现时点（QA/验收阶段）/现象与判据（文件:行或命令输出）/期望修复/关闭条件/复验证据（commit/命令/结果）；末尾状态流转说明（Open→Fixed（RD 回执）→Verified（QA 复验）→Closed（QA 报告/PM 验收））。
3. **规程/检查表指针**（单一出处，规则正文在 comm-templates 或 pm-operations；其它处只加指针/一句摘要）：
   - `.agents/skills/pm-operations.md`：补「返工循环与阻塞升级」要点（QA 不放行→原任务分支返工、缺陷入 defects.md、复验放行才验收；worker 阻塞走升级模板、PM 判定属项目/用户权限域；不代答用户权限域）；指向 `@.agents/checklists/comm-templates.md` 对应模板与 defects 模板。
   - `.agents/skills/task-completion.md`：补一句「不放行/返工走 comm-templates 返工/复验模板 + defects.md；同任务分支修复」指针（按其章节结构放置）。
   - `.agents/checklists/qa.md`：缺陷台账要求处补 `defects.md.example` 指针与复验回执模板指针；`.agents/checklists/rd-infra.md` / `rd-fe.md` / `rd-be.md` 各补一句返工回执/缺陷台账指针（如该清单有返工/验收段；无则放交付段一句）。
4. **文档站** `apps/document/content/basics/04-collab.md`：在 4.2 冲突与升级 / 4.4 常见异常 补「返工循环（QA 不放行 → RD 修复 → QA 复验）」「阻塞升级（worker→PM→用户）」用户可见说明（列表，简洁，与规程一致，不写内部文件名？文档站可提命令/角色；用户视角 `$NAO_SKILLS` 如引用路径）；`05-task-runtime.md` 如提 QA 报告/缺陷台账可补一句 defects 模板指针。
5. **计数/测试同步**：新增 1 个模板文件 ⇒ `check` files 134→135、`tests/t4/cases/06-contract-guards.sh` golden 同步；若文档站/规则载体用例（case 61/62 等）依赖具体数字/文案需同步；user-view-check 不报红（文档站不写裸机制路径）。
6. 自查门禁：`check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `bash tests/t4/run.sh --case 06` / `--case 62` / `--case 61` PASS（精确数字；触达其它用例一并给）。全量勿跑。
7. 开 Draft PR 到 main（正文含「文档同步」节与 `Closes #566`），回执给 PR 号。
