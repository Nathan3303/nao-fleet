---
name: nao-fleet-workflow
description: 当用户提出新功能、修 bug、方向探索、纯文档、维护发布清账或结构改造，需要选择并执行 NaoFleet 任务 workflow 时加载：读取内置与 overlay 工作流，判定 feat/fix/iteration/docs/chore/refactor，核对角色、产物、门禁、交付类型与 allow_code 约束，必要时引导走 D 型讨论而不是直接改代码。
---

# NaoFleet Workflow 执行

workflow 是**声明式交付契约**，不是自动调度器。先选择类型，再由 PM 按角色链派发、按产物/门禁验收；不要在命令失败或类型不匹配时自行发明流程。

## 何时加载

- 用户说“加个功能 / 修一个 bug / 探索一下方向 / 做架构调研 / 改纯文档 / 做发布准备或清账 / 只改结构不改行为”。
- PM 在工作流预设与自定义类型之间选择，或确认交付物/门禁。
- 需要检查某个任务类型的角色链、必需产物、门禁与 `deliverable`。

## 先查可用类型

```bash
.pi/nao-fleet.sh tasks workflow --list
.pi/nao-fleet.sh tasks workflow <类型>
```

来源：包内 `.agents/workflows.yaml` + 项目 `.nao-fleet/overlay/workflow.yaml`（overlay 可新增或整块覆盖）。`check` 会校验未知角色、重复类型和 `deliverable/allow_code` 约束。

## 类型选择规则

- **fix**：能写出「期望行为 vs 实际行为」且可复现的缺陷。
- **feat**：新增或变更产品行为/能力，需要 PRD/AC/开工卡。
- **iteration**：方向探索、头脑风暴、架构调研、方案对比；**只产出 D 型讨论，不允许改代码**。
- **docs**：纯文档/文案/文档站内容（不含产品代码行为变更）；产物 `kickoff.md` + `qa-verify.md`，门禁含 `docs-build`。
- **chore**：维护/发布准备/配置迁移/台账清账（无产品行为变更）；产物 `kickoff.md` + `qa-verify.md`。
- **refactor**：结构改造（不改外部行为）；需 `prd.md` 与 `regression-test` 回归自证；按下方「refactor 契约固定与等价证明」执行。
- **自定义类型**：只使用已存在且有 `description` 的类型；不匹配时先说明差异，不要硬套。

若用户要求与 workflow 冲突（例如让 `iteration` 直接实现代码、让 `docs` 夹带产品代码行为变更，或让 `feat` 跳过 QA 门禁），停止执行并让用户二选一：改交付目标，或按 `nao-fleet-customize` 修改 workflow 定义并确认。

## 执行顺序

若项目存在 `.nao-fleet/product.md` 先读（产品方向与约束的理论基础）。

1. 读取类型定义：`roles` / `artifacts` / `gates` / `deliverable` / `allow_code`。
2. 创建对应台账实体：`T` 任务或 `D` 讨论；D 讨论不创建 T 分支/worktree/PR。
3. PM 写 `kickoff.md`，把角色链、必需产物、门禁、用户确认结论落到文件；并把当前任务类型写入任务目录 `workflow.txt`（单行类型名，供 `tasks brief`/`ensure --task` 按 `workflows.yaml` 的 artifacts 判必需产物，以及 `workbench` 核对 artifacts/gates）。声明了合法类型时，`tasks brief`/`ensure --task` 只要求该类型 `artifacts` ∩ 启动期产物 {`kickoff.md`, `prd.md`, `notes.md`, `research.md`}（`feat`/`refactor` 要 kickoff+prd，`docs`/`chore` 只要 kickoff，`iteration` 要 notes+research）；完成期产物（`qa-verify.md`/`fix-note.md` 等）不归 brief，由 `workbench acceptance`/`stale` 的 workflow 契约节按完整 artifacts 核对。`prd.md` 不属于 brief 必需产物时（如 `docs`/`chore`）不要求 `prd.md` 与 `## 七、AC`（AC 显示「—（workflow: <type> 无 prd.md）」）；属于时（`feat`/`refactor` 等）仍要求存在且 AC 可解析；未声明/未知类型保持旧口径（要求 `prd.md` + AC）。
4. 按角色链派发；只有 `allow_code: true` 才允许实现代码；D-only workflow 只产出
   `discussions/D<编号>-<slug>/notes.md` 与 `research.md`（骨架：@.agents/templates/discussion/notes.md.example / research.md.example）。
5. 交付前核对必需产物与门禁；缺产物/门禁未过不得进入验收。`workbench acceptance` 的 workflow 契约节 `gates：` 行按规则逐项标 `✅` / `❌` / `未核（人工）`（只读解析任务目录与 `qa-verify.md`，不执行门禁）：`qa-verify.md` 看文件存在；`repro` 看 `repro.*`；`check`/`docs-build` 解析 `qa-verify.md` 文本中的 exit/rc；`regression-test` 看文本含「回归」或 regression；`iteration` 三项（`options-and-tradeoffs` / `recommendation` / `open-questions`）读 `notes.md` 关键字（选项/options · 倾向/推荐/决策/recommendation · 未决/待决/open questions），缺关键字或未知/自定义 gate 恒 `未核（人工）`。`workbench acceptance D<编号>` 对 `.nao-fleet/discussions/D<编号>-*` 按 iteration artifacts（`notes.md`/`research.md`）与上述三条 gate 输出契约；未找到目录提示 rc=0。
   - **DDD 按需触发（PM 触发；PM 判 workflow / PRD 时）**：领域复杂、多上下文、长期演进或项目已有 `.nao-fleet/domain/` 时，由 PM 在 kickoff / PRD 决定是否启用；启用时读 `@.agents/skills/ddd-strategic.md`，PRD 写领域语言与不变量 delta。简单 CRUD / 小脚本 / 纯 UI 微调 / 原型不启用；DDD 不新增 gate / config / workflow / 脚本 / CLI，项目已有领域产物优先沿用。
6. 启用 DDD 的任务：在 PRD / kickoff 记录触发决策与人工确认结论；不把 LLM 草稿当领域权威，不默认生成 `.nao-fleet/domain/`。
7. 需要从 D 型讨论转为代码任务时，先写 `promoted-to` 并新建 T 任务，再切换到 feat/fix/docs/chore/refactor 等相关类型。

## refactor 契约固定与等价证明（T740 · 改写自 pstack）

- **先固定行为契约**：既有测试 / characterization（记录现状行为）/ 等价夹具；契约未固定前不改结构。
- **小步改结构与等价证明**：每步保持契约绿；用旧 vs 新输出对比 / 记录基线回放 / 真实冒烟证明行为等价，不只看单测绿。
- **无收益就回退**：读者 / 维护者心智负担（reader-load）未下降或无明确收益 ⇒ 回退；清理死代码 / 单调用 wrapper 先减后加（减法优先，指针 @.agents/common/engineering-defaults.md）。

> 参考：pstack（cursor/plugins · poteto-mode/playbooks/refactoring.md）· 作者 poteto（Lauren Tan）· MIT

## 常见检查

- `feat`：kickoff.md、prd.md、qa-verify.md 是否齐？角色链是否包含 QA？
- `fix`：repro/回归测试/QA 验证是否齐？是否只改修复路径？
- `iteration`：是否仍停留在讨论层？是否误建 T 任务/分支/worktree/PR？
- `docs`：kickoff.md、qa-verify.md 是否齐？`check` / `docs-build` 是否过？是否未夹带产品代码行为变更？
- `chore`：kickoff.md、qa-verify.md 是否齐？`check` 是否过？是否无产品行为变更？
- `refactor`：kickoff.md、prd.md、qa-verify.md 是否齐？`regression-test` / `check` 是否过？是否固定行为契约并给出等价证明？是否自证不改外部行为？
- 自定义类型：`check` 是否通过？`tasks workflow <类型>` 能否读取？

## 红线

- 不跳过 workflow 的产物与门禁；不把 `allow_code: false` 当成建议。
- 不自行修改 workflow 定义；需要新增/覆盖类型时转 `nao-fleet-customize`。
- 不把 workflow 当作自动派活系统；派发仍由 PM 按唯一调度者身份执行。
