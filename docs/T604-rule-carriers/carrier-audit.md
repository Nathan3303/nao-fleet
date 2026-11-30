# 载体普查表 · T604（行为不变量 → 载体）

> 分类判据单一正文 = `.agents/checklists/deliverable-docs.md` §十二。
> **口径经 QA 复核修订（2026-11-30）**：原「分母 = 带标注的行」是**自派生**⇒覆盖率恒 100%，已废弃；改用**结构位置**分母。

## 一、分母与取数命令（唯一口径，不写死数字）

```bash
# 分母 A（覆盖率用，唯一口径）：段头【先剥括号】后含四词的 ## 段内 bullet 行
for f in .agents/prompts/*.md; do
  awk -v F="$f" '
    /^## /{ t=$0; gsub(/（[^）]*）/,"",t); on=(t ~ /硬性红线|铁律|不变量|底线/) ? 1 : 0; next }
    on && /^- /{ c++ }
    END{ printf "%s %d\n", F, c+0 }' "$f"
done | awk '{s+=$2; print} END{print "TOTAL", s}'

# 分母 B（参考清单类载体，不计入覆盖率）：各清单「硬性红线」段的 `- [ ]` 条目
```

**快照（2026-11-30 实测，数字随内容漂，以命令为准）**：分母 A = **34**（arch 3 / rd-be 3 / rd-fe 6 / infra 2 / pm 5 / qa 8 / uiux 7）· 分母 B = **73**（12/18/6/9/19/9，段头声明与实际逐卡一致）。QA 曾报 38 已作废（根因：其正则未剥括号，命中 arch `## 二、角色边界（零代码红线）` 的 4 条）。

### 已知未覆盖面（显式登记，**不计入** AC2 的 100%）

- 卡内**非红线类段**（角色边界 / 职责边界 / 纪律 / 调研边界 / 不许碰 / 无人值守）中语义同为「行为不变量」的 bullet，本批**不逐条标注**。
- 原因：语义判定不可机判（同一段里既有不变量也有说明性条款），且数量随内容漂。
- 起点命令（只作人工复核的起点、**不作断言**、**不写段数/条数**——会漂）：\`grep -nE '^#{2,3} .*(边界|纪律|不许碰|无人值守)' .agents/prompts/*.md\`
  - 必须含 `###` 级：否则漏掉 pm 卡 `### 仍不许碰（无人值守不豁免）`（正是「无人值守仍不许碰」那 3 条）。**漏段的后果 = 转下一批时「按表扫过 = 已覆盖」的假象**（与 34 修正同类的错法，只是少登记而非多算）。
- 转下一批条件：先人工逐段确认「该段是否全为不变量」⇒ 是则整段纳入分母；否则拆条。

## 二、分母 A（覆盖率分母 · 34 条，须逐条标注 `载体:`）

标注值域 = `卡`（卡内常驻行本身）/ `闸:<case 编号>`（有机械断言）/ `清单`（仅靠清单勾选）。初版判定为 PM 关键词筛查（`grep` 命 `tests/t4` ⇒ 闸候选），**待 QA 复核**。

## 三、分母 B（参考清单类载体 · 73 条，不计入覆盖率）

分卡统计

- **architecture-designer**：分母 12 · 闸候选 5 · 仅清单 7
- **pm**：分母 18 · 闸候选 17 · 仅清单 1
- **qa**：分母 6 · 闸候选 1 · 仅清单 5
- **rd-be**：分母 9 · 闸候选 5 · 仅清单 4
- **rd-fe**：分母 19 · 闸候选 10 · 仅清单 9
- **rd-infra**：分母 9 · 闸候选 8 · 仅清单 1

**合计**：分母 **73** · 闸候选 **46** · 仅清单 **27**。

## 四、「仅清单」条目（= 待转闸候选池，逐条列行号）

### architecture-designer（7 条）

- `.agents/checklists/architecture-designer.md:24` · 技术选型缺决策依据与风险评估？
- `.agents/checklists/architecture-designer.md:25` · 架构图缺关键组件和交互关系？
- `.agents/checklists/architecture-designer.md:26` · 实施计划缺分阶段里程碑？
- `.agents/checklists/architecture-designer.md:27` · 风险清单缺应对措施？
- `.agents/checklists/architecture-designer.md:28` · 架构文档缺变更管理流程？
- `.agents/checklists/architecture-designer.md:29` · 性能指标不可量化/不可监控？
- `.agents/checklists/architecture-designer.md:31` · 承接实现类派发或直接修改代码？（应回退 PM）

### pm（1 条）

- `.agents/checklists/pm.md:34` · **未经用户开工确认**就派发？

### qa（5 条）

- `.agents/checklists/qa.md:12` · 私自修改现有功能代码？
- `.agents/checklists/qa.md:13` · 未经用户确认就执行测试？（执行前先列清单，经用户 / PM 开工确认卡圈定范围）
- `.agents/checklists/qa.md:14` · 测试未通过就允许发布？（含回归：冒烟 + 受影响用例；未过未放行）
- `.agents/checklists/qa.md:15` · 使用生产数据测试？（须脱敏/测试数据；**环境版本须记录**）
- `.agents/checklists/qa.md:16` · 未跑**全范围门禁**（不是子目录）并回执精确数字？（PM 不重复跑，回执数字即验收唯一依据；全范围口径见项目 `AGENTS.md`；**

### rd-be（4 条）

- `.agents/checklists/rd-be.md:14` · HTTP 控制器不直调 Repository（必经 Application）
- `.agents/checklists/rd-be.md:16` · 聚合根更新带乐观锁 Version
- `.agents/checklists/rd-be.md:17` · 业务逻辑禁 `panic`（仅哨兵错误）
- `.agents/checklists/rd-be.md:18` · VO 用工厂函数（`NewMoney`），禁裸结构体

### rd-fe（9 条）

- `.agents/checklists/rd-fe.md:14` · Domain 零框架；用例仅依赖端口
- `.agents/checklists/rd-fe.md:16` · Store 存聚合根实例（非裸 DTO）
- `.agents/checklists/rd-fe.md:25` · 禁 Store 调仓储编排
- `.agents/checklists/rd-fe.md:30` · 业务/UI Store 分离
- `.agents/checklists/rd-fe.md:32` · 禁 `watch` 路由直改 Store
- `.agents/checklists/rd-fe.md:33` · 禁 `reactive` 直改属性
- `.agents/checklists/rd-fe.md:34` · 使用 `storeToRefs` 选择器
- `.agents/checklists/rd-fe.md:40` · 禁 JSX 直接用用例
- `.agents/checklists/rd-fe.md:41` · 使用 `useShallow`/选择器

### rd-infra（1 条）

- `.agents/checklists/rd-infra.md:16` · **不自验自己的守卫**（验收由 `qa`/`pm` 独立执行）

## 五、首批三条闸覆盖了本表哪部分

- **G-A（载体覆盖率）**：覆盖**全部 73 条**的归属完整性（行数 == 分母、载体值 ∈ 枚举），不判断「该不该上闸」。
- **G-B（触发式指针）**：覆盖 `prompts/*.md` 内指针（现状 72 处），与红线条目正交。
- **G-C（判据反例）**：覆盖「变更类任务是否给调用点清单」，属流程闸，不落在红线条目上。

⇒ 本表**不承诺**把 27 条「仅清单」全部转闸：那需要逐条判「违反能否被一条命令判出」，属后续批次（本批只给候选池与判据）。
