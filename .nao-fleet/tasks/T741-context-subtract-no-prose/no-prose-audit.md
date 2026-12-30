# T741 · `.agents/**` agent-facing 文本只读审计（no-prose 轻量法）

- 状态：只读统计报告（2026-12-30）· 本轮**只做统计与候选分类，不做清理 / 不删改任何 `.agents/**` 文本**。
- 口径来源：@.agents/skills/mechanism-evolution.md「十、agent-facing 文本审计（no-prose 轻量法）」。
- 范围：`.agents/**` 全量文件与其中面向 agent 的文本；不含 `docs/`、`apps/`、`tests/`。
- 方法：盘点文件数与字节 → 按目录分布 → 抽样复核候选；候选仅基于本仓实际抽样，不编造。删除测试 / 盲测留待另立清理任务执行。

## 一、统计（命令可复跑）

复跑命令（在仓库根执行）：

```bash
# 全量文件数与总字节
find .agents -type f | wc -l
find .agents -type f -printf '%s\n' | awk '{s+=$1} END {print s}'

# 按目录分布（全部文件）
for d in common skills checklists templates prompts extensions scripts; do
  n=$(find ".agents/$d" -type f | wc -l)
  b=$(find ".agents/$d" -type f -printf '%s\n' | awk '{s+=$1} END {print s+0}')
  echo "$d files=$n bytes=$b"
done

# 根目录文件
find .agents -maxdepth 1 -type f | wc -l
find .agents -maxdepth 1 -type f -printf '%s\n' | awk '{s+=$1} END {print s}'

# 面向 agent 的文本（md / example，五个主目录）
for d in common skills checklists templates prompts; do
  n=$(find ".agents/$d" -type f \( -name '*.md' -o -name '*.example' \) | wc -l)
  b=$(find ".agents/$d" -type f \( -name '*.md' -o -name '*.example' \) -printf '%s\n' | awk '{s+=$1} END {print s+0}')
  echo "$d text_files=$n text_bytes=$b"
done
```

当前结果（2026-12-30 实测）：

- **全量**：`139` 个文件，`1,389,288` 字节。
- **按目录（全部文件）**：
  - `common`：6 文件 / 41,262 字节
  - `skills`：49 文件 / 347,566 字节
  - `checklists`：9 文件 / 86,099 字节
  - `templates`：34 文件 / 54,030 字节
  - `prompts`：7 文件 / 62,690 字节
  - `extensions`：2 文件 / 19,679 字节
  - `scripts`：27 文件 / 770,647 字节
  - 根目录（`roles.yaml` / `hosts.yaml` / `workflows.yaml` / `README.md`）：4 文件 / 6,716 字节
- **面向 agent 的 `.md` + `.example`（五个主目录）**：`94` 文件 / `527,742` 字节
  - `common`：6 / 41,262
  - `skills`：38 / 283,661
  - `checklists`：9 / 86,099
  - `templates`：34 / 54,030
  - `prompts`：7 / 62,690
- 其他文本参照：含 `*.txt` / `*.yaml` 的文本共 `106` 文件 / `611,172` 字节；其中上游许可 `LICENSE.txt` 7 文件 / 56,769 字节；`scripts/fleet/functions.txt` 19,945 字节（机械清单，非 prose）。
- `no-prose-audit.md` 本身位于任务目录 `.nao-fleet/tasks/T741-context-subtract-no-prose/`，**不进** `.agents/**` 文件计数（`check` 的 `files=` 仍为 139）。

## 二、候选分类（实际抽样；本轮均未改动）

1. **角色卡尾部「沟通规范」复述（复述 / 删除测试候选）**：7 张角色卡末尾均有 `**沟通规范**` 行（如 `.agents/prompts/architecture-designer.md:97`、`backend-developer.md:87`、`frontend-developer.md:93`、`infra-engineer.md:71`、`product-manager.md:142`、`test-engineer.md:86`、`uiux-designer.md:80`）；其中 `关键决策附理由` 在 6 个文本文件中出现（output-format + 5 张卡），`交付前…检查清单` 在 6 张卡中出现。公共口径已在 `common/output-format.md`；可评估收敛为指针（需保留角色特有部分，属需判断）。
2. **`product-manager.md` / `pm-operations.md` / `checklists/pm.md` 流程重叠（复述 / 需判断）**：三份体量分别为 20,302 / 24,241 / 19,436 字节；抽样命中 `文档随任务 PR` 同时在 `checklists/pm.md` 与 `prompts/product-manager.md`，PM 流程条款存在跨载体复述，适合逐条做删除测试后收敛指针。
3. **`checklists/deliverable-docs.md` 结构规则可机械化（可机械强制 + 需判断）**：28,797 字节，为全仓最大文本文件；其中 PRD 正文禁表格等规则已由 `check` 探针执行（见 `fleet/lib/check.sh` 相关检查），其余如章节/长度建议仍需判断。可把已可机检部分收敛到检查提示，保留判断类口径。
4. **模板头部使用说明重复（复述 / 可机械强制）**：`templates/task/*.example` 共 11 个任务模板，多个以「用法：复制到任务目录…」开头（如 `qa-verify.md.example:3`、`fix-note.md.example:3`、`prd.md.example:3`、`defects.md.example:3`、`report.md.example:3`）；这些命名/落点约定已在 `deliverable-docs.md` §十 与 `workflows.yaml`，可按删除测试精简。
5. **QA canonical 门禁行规则双写（可机械强制 / 复述）**：`checklists/qa.md:57` 用整行长句定义 canonical 格式与映射，`templates/task/qa-verify.md.example:14` 再给同一条示例；解析语义实际由 `fleet/lib/workbench.sh` 与用例守护。正文可评估压缩为格式示例 + 代码/测试指针（需同步评审，避免丢失解析边界）。
6. **`skills/README.md` 清单靠手写（可机械强制）**：2,621 字节，手写「随包技能合计 15 个 / 外部 7 个」与逐条来源；`package.json` 的 `pi.skills` 是注册技能单源，但当前 `check` 与用例未校验 README 清单一致性（grep 0 命中）。可考虑加机器校验后再精简文字。
7. **`skills/*/LICENSE.txt` 多份许可全文（需判断 · 法务保留，不建议删）**：7 个文件 / 56,769 字节，其中 5 份 Apache 许可约 10–11 KB 重复；属分发许可要求，不按 no-prose 清理，避免误删法务文本。
8. **`scripts/fleet/functions.txt` 机械清单（可机械强制，非 prose）**：19,945 字节 / 391 行（含注释），由 `tests/t4/cases/06` 的函数清单校验守护；它不是给模型读的 prose，更像需要生成/校验的机器清单，不纳入文本删减。
9. **`common/intercom-protocol.md` 与 `checklists/comm-templates.md` 回执格式（需判断）**：21,039 / 10,855 字节；抽样看协议以指针为主、模板承载格式，重复度低于角色卡尾部，先列为低优先候选，清理前需确认引用面。

## 三、边界与下一步

- 本轮**只读统计**：未删除、未改写任何 `.agents/**` 文本（仅按 T741 AC1/AC2 增补本报告之外的口径与规程条款）。
- 全仓 no-prose 清理必须**另立任务并经用户批准**；实施时再对上述候选执行删除测试 / 盲测，并验证行为不变。
