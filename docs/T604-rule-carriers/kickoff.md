# 开工确认卡 · T604（Issue #286）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | **T604**（Issue [#286](https://github.com/Nathan3303/nao-fleet/issues/286)）· 分支 `feat/286-rule-carriers` |
| 目标（一句话） | 给规则归宿一条**可判定分类线**（行为不变量→常驻/闸；程序细节→技能+**何时读**指针；参考清单→清单），把卡内指针改成触发式，并对最贵三条加机械闸；验收 = **载体覆盖率可机判** |
| 角色链 | `pm`（分类线正文 + 载体普查表 + 卡内指针重写）→ `rd-infra`（`check` 探针 + G-A/G-B/G-C 三闸 + 用例）→ `qa`（三闸正负控 + 全量 + 报表复核） |
| AC 指针 | `docs/T604-rule-carriers/prd.md` §七（AC1–AC8：主路径 AC1–AC3 · 异常 AC4 · 边界 AC5–AC6 · 负向 AC7–AC8） |
| 门禁 | `check` rc=0 且**探针 warn-only 不改 rc** · 三闸各「改坏 ⇒ 必红」+ 真件正控 · 普查表给出**分母与取数命令** · 卡体积逐文件实测增量（对照 ≤+40 行）· `npm test` + `full` 由 QA 空载全量 · 变异自证（探针恒真 ⇒ 必红） |
| 红线 | PM **不改**探针/用例（归 `rd-infra`）· **零** `fleet/lib` `bin/` 改动（`ensure`/`status`/`close` 语义逐字不变）· 历史文档（`docs/adr`/`prds`/`reports`/`tasks-archive`）不追溯不改写 · **不删任何规则**（属 T583-C）· **不做 A/B 违规率实测**（用户裁定）· 非卡 112 处指针本批**不清零**、只登记 + 定「新增即须触发式」 |
| 待澄清 / 待拍 | **① 验证接缝待 QA 确认**（PM 候选：`check` 新探针 `check_rule_carriers()` + 新建 `cases/61` / 复用 `cases/06` 静态契约面 / 复用 `cases/60` 追加组）—— 派发前必须 QA 确认；② 闸的形状 = **warn-only（本批）**，是否升级为红留待运行一批后回看；③ 分类线正文本落点（`deliverable-docs.md` 新节 vs 新技能文件）由 PM 在 PR 内定，须保持「单一正文」 |
| 设计类 | **不适用**：无 UI / 无视觉产物（显式声明） |
| 发布节奏 | **不单独发版**（机制文本 + 探针/用例）；随下一个 feat/fix 发布时写进 notes |
| 用户确认结论 | **待确认** —— 已拍 3 项（2026-11-30）：① 成功标准 = **载体覆盖率可机判**（不做 A/B）② 范围 = 分类线 + 触发式指针 + **3 条机械闸** ③ 卡体积**不设硬限、按需**（PR 报实测增量）。开工时点待你一句话 |

## DoD（四类 · 本任务实例化）

- **产物路径**：分类线单一正文（`checklists/deliverable-docs.md` 新节或等价）· `docs/T604-rule-carriers/carrier-audit.md`（普查表，含分母与取数命令）· `prompts/*.md` 卡内指针重写 · `fleet/lib/check.sh` 新探针 + `tests/t4/cases/61`（或 QA 确认的接缝）· `docs/reports/T604-qa.md`
- **可执行验证判据**：三闸正控/负控命令与输出 · 探针 warn-only 证明（rc 不变）· 变异自证（探针恒真 ⇒ 必红）· 卡体积逐文件 `git diff --numstat` 实测 · QA 全量数字（例数/断言数/FAIL 集合）
- **遗留项**：三出口（关闭 / 接受含到期 / 转办并进 `tasks-state` 待派发队列）；零遗留写「无」
- **交接**：合并后台账收行（完成即收）+ `docs/README.md` 已有行 + 会话回收 `close --task T604 <角色>`
