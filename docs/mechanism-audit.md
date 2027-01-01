# 机制内容审计（NaoFleet 源头仓维护动作指令）

> 只读审计 `.agents/**` 里的无引用、过期活口径、重复冗余与死链，产出报告；确认后另立任务清理。
> 这是 **NaoFleet 源头仓专用** 的维护动作说明，**不是随包技能**：不进 `pi.skills`、不进文档站 `/skills`、不进 npm `package.json` 的 `files`；不改变下游注入内容，也不改变角色卡 / common。

## 一、触发与边界

- **触发**：仅当用户 / PM 明确要求「机制内容审计 / 检查无引用或过期内容 / 清理机制注入内容 / 保持注入干净」时执行。**不自动运行、不设为门禁**。
- **默认只读**：审计过程只读仓库，不改文件、不删内容；报告先经用户 / PM 审阅。
- **审计范围**：`.agents/prompts`、`.agents/common`、`.agents/skills`（directory + flat）、`.agents/checklists`、`.agents/templates`、`.agents/roles.yaml`、`.agents/workflows.yaml`，以及它们的注入引用链。
- **目的**：保持角色启动注入与按需注入干净，减少无引用内容、过期口径和重复规则。
- **范围外**：
  - `docs/` 下的历史记录与过往任务文档；
  - 明确标注 legacy / 旧仓兼容的说明（报告中标 `legacy-ok`，不误报为过期）；
  - `tests/` 仅作为测试夹具引用的内容；
  - `apps/document` 用户站（另任务处理）；
  - 下游项目仓库；
  - **分支修剪 / 删除**（本指令**不做分支修剪**；分支清理是单独的手工 / 运维动作）；
  - 发布、全量测试与其他仓库治理动作。

## 二、审计步骤（只读，不新增脚本）

### ① 基线

```bash
git status --short          # 期望干净工作区
git pull --ff-only          # 与远端同步
bash .agents/scripts/nao-fleet.sh check   # 记下基线 rc 与 roles/files 计数
```

工作区不干净或 `check` 未过时先停下；审计期间不修改仓库。

### ② 注入 / 引用图

按 `roles.yaml` → 角色卡 → 角色卡常驻 `@` 指针（common/role-kernel 等）→ 按需引用的 checklist / skill 建立引用关系，再扫描 `.agents/**` 的引用方并分四类：

1. 启动常驻（角色卡与常驻指针）
2. 按需引用（checklist / skill / template）
3. 仅测试或文档引用
4. 无引用

```bash
rg -n '\.agents/[A-Za-z0-9_./-]+\.md' .agents
rg -n '@\.agents/|见 ?`?[A-Za-z0-9_./-]+\.(md|example)' .agents
```

注意：`.example` 模板、简写引用（如 `@...foo.md`）与 brace 展开要按真实路径归一后再计数，避免误报无引用。

可选：测量各角色启动注入大小（角色卡 + 常驻指针的字符数 / KB / 粗估 tokens；公共部分单独记），供清理前后对比：

```bash
python3 - <<'PY'
from pathlib import Path
for card in sorted(Path('.agents/prompts').glob('*.md')):
    text = card.read_text(encoding='utf-8')
    print(f'{card.name}: {len(text)} chars ≈ {len(text) // 2} tokens')
PY
```

### ③ 过期活内容扫描

扫描旧路径 / 旧命令 / 旧名称、死链、重复规则或复制段落、过期计数 / 版本 / 卡片引用：

```bash
rg -n 'docs/(prds|reports|research|tasks-state|designs|queue)' .agents
rg -n 'version: [0-9]+|updated: [0-9-]+' .agents/prompts
```

逐条判断为 live-stale、`legacy-ok` 或误报；重点检查角色卡、common、常驻指针，以及被引用的 skills / checklists / templates。

### ④ 只读报告字段

报告输出到 stdout 或任务目录报告文件（不自动改仓库）。每条至少含以下字段：

| 位置（文件:行） | 证据 | 分类 | 建议动作 | 风险与注入影响 | 建议任务 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `.agents/...:12` | 引用 0 处 / 命中旧路径 | 无引用候选 | 补索引或入口 | 不改变注入内容 | 另立 docs / chore |

- 分类取值：`无引用候选` / `注入内过期` / `重复冗余` / `legacy-ok` / `误报`。
- 建议动作：补索引或入口 / 更新指针 / 确认后删除 / 保留。

### ⑤ 确认后清理流程

1. 用户 / PM 审阅只读报告并确认条目。
2. 另立 `fix` / `chore` / `docs` 任务，走正常分支 / PR / QA。
3. **无引用 ≠ 必删**：仍受支持但缺入口的模板 / 文档应补索引或入口；确实过期的内容经确认后才删除，且不删仍有引用的规则。
4. 涉及 `.agents` 文件增删改计数时，随任务同步 tests / 文档 / product。

### ⑥ 护栏

- 审计默认只读：不改文件、不删模板 / 规则 / 历史 / legacy 记录。
- 不删 tags、分支、worktree、他仓内容；**不做分支修剪**。
- 不自动开 PR、不发布、不跑全量。
- 结论必须带证据，不编造；确认后的清理只改确认项。

## 三、来源 / 依据

本指令依据 2027-01-01 NaoFleet 源头仓内容审计已核发现整理：

- `.agents/templates/task/epic.md.example` 无引用且缺索引 → 已在 `.agents/templates/README.md` 补 `nao-fleet/` 模板索引；
- `.agents/scripts/fleet/lib/ensure.sh` 的 start 下一步提示写死 `docs/tasks-state.md` 旧路径 → 已按当前任务层 layout 输出；
- `.agents/skills/pm-routing.md` 含旧 `docs/prds` 口径 → 已改为当前决策留痕路径。

仅记录本仓已核事实，不引用外部未核内容。
