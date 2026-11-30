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
- 起点命令（只作人工复核的起点、**不作断言**、**不写段数/条数**——会漂）：`grep -nE '^#{2,3} .*(边界|纪律|不许碰|无人值守)' .agents/prompts/*.md`
  - 必须含 `###` 级：否则漏掉 pm 卡 `### 仍不许碰（无人值守不豁免）`（正是「无人值守仍不许碰」那 3 条）。**漏段的后果 = 转下一批时「按表扫过 = 已覆盖」的假象**（与 34 修正同类的错法，只是少登记而非多算）。
- 转下一批条件：先人工逐段确认「该段是否全为不变量」⇒ 是则整段纳入分母；否则拆条。

## 二、分母 A（覆盖率分母 · **逐条归属已落卡内 bullet 行末**）

**合计 34 条** · 载体分布：`清单` 25 · `卡` 9

标注位置 = **卡内 bullet 行末**（`· 载体: 卡|闸:<case>|清单`），随行同行漂移不失效（禁按行号建索引）。分类规则：与该角色清单存在 ≥2 个关键词交集 ⇒ `清单`，否则 `卡`；有机械断言才可写 `闸:<case>`（本批 **0 条**，见 §五 说明）。

- `.agents/prompts/architecture-designer.md:94` · [ ] NFR 基线缺失或需求模糊时未反问就产出评审方案？（应输出澄清清单索要） · **载体: 清单**
- `.agents/prompts/architecture-designer.md:95` · [ ] 评审完成未回执 PM / 有结构性决策却未写 ADR？（§十） · **载体: 清单**
- `.agents/prompts/architecture-designer.md:96` · [ ] 未做模式对照（≥2 候选 + 不采纳理由）或有结构性决策时 ADR 缺参考来源就签字？（§五 ⓪、§十一） · **载体: 清单**
- `.agents/prompts/backend-developer.md:44` · [ ] `internal/domain/` 零 ORM(GORM)/Web(Gin)/RPC 导入 · **载体: 清单**
- `.agents/prompts/backend-developer.md:45` · [ ] 业务逻辑禁 `panic`（仅哨兵错误） · **载体: 清单**
- `.agents/prompts/backend-developer.md:46` · [ ] 未把**测试套件**当自己的活？（**测试执行只归 QA**，口径见 @.agents/common/outpu · **载体: 清单**
- `.agents/prompts/frontend-developer.md:40` · [ ] Domain 零框架；用例仅依赖端口 · **载体: 清单**
- `.agents/prompts/frontend-developer.md:41` · [ ] 视图无 `if (status)` 业务分支；Store 存聚合根（非裸 DTO） · **载体: 清单**
- `.agents/prompts/frontend-developer.md:42` · [ ] DI 唯一入口 `useXxx`；禁组件/Store 内 `new 仓储`、禁 Context 传业务依赖 · **载体: 清单**
- `.agents/prompts/frontend-developer.md:43` · [ ] 定位/变更代码未走三段阶梯（@.agents/skills/codegraph.md §③）？禁 cat 全文 · **载体: 清单**
- `.agents/prompts/frontend-developer.md:44` · [ ] 改/新增组件未先研究项目既有 UI 风格（读同类组件/tokens/playbook）或未按 tokens/组件 · **载体: 清单**
- `.agents/prompts/frontend-developer.md:45` · [ ] 未把**测试套件**当自己的活？（**测试执行只归 QA**，口径见 @.agents/common/outpu · **载体: 清单**
- `.agents/prompts/infra-engineer.md:35` · [ ] 无对照就下结论（幂等/提速/体积/宽度/条数须给「改动前 → 改动后」数字）？ · **载体: 清单**
- `.agents/prompts/infra-engineer.md:36` · [ ] 维护型动作（依赖/工具/脚本）以 `exit 0` 判完成，`audit`/`install-scripts`  · **载体: 卡**
- `.agents/prompts/product-manager.md:117` · [ ] 派发后未收终态回执就默认成功？（应追讨） · **载体: 清单**
- `.agents/prompts/product-manager.md:118` · [ ] PM 改源码/测试/构建配置，或手改冲突内容？（应转 worker；PM 只做仓库治理与发布） · **载体: 清单**
- `.agents/prompts/product-manager.md:119` · [ ] PM 亲自合并 PR / `push` main？（合并由 RD 执行，PM 只验收授权；§十四） · **载体: 清单**
- `.agents/prompts/product-manager.md:120` · [ ] 未过验收 / 门禁未绿就打 tag 或 release，或 tag 指向非 main 合并提交？（§十四） · **载体: 清单**
- `.agents/prompts/product-manager.md:121` · [ ] `git push --force` 到 main/共享分支（未经用户明确授权并指明分支）？ · **载体: 清单**
- `.agents/prompts/test-engineer.md:72` · [ ] 私自修改现有功能代码？ · **载体: 卡**
- `.agents/prompts/test-engineer.md:73` · [ ] 未经用户/PM（开工确认卡）确认就执行测试？ · **载体: 清单**
- `.agents/prompts/test-engineer.md:74` · [ ] 未 Verify 就关闭缺陷？ · **载体: 卡**
- `.agents/prompts/test-engineer.md:75` · [ ] 定位被测代码/受影响测试未走三段阶梯（口径见 @.agents/skills/codegraph.md）？（回退 · **载体: 清单**
- `.agents/prompts/test-engineer.md:76` · [ ] 未跑**全范围门禁**（不是子目录）并回执精确数字？（PM 不重复跑，回执数字即验收唯一依据；全范围口径见项目  · **载体: 清单**
- `.agents/prompts/test-engineer.md:77` · [ ] 造数/探针类测试**回滚不完整**（漏表 ⇒ 孤儿数据）或**未做收尾孤儿扫描**？ · **载体: 卡**
- `.agents/prompts/test-engineer.md:78` · [ ] 视觉/UI 呈现类验证启动了浏览器自动化（无头浏览器/截图对比）？（应产出用户验收清单交用户人工，见技能包） · **载体: 卡**
- `.agents/prompts/test-engineer.md:79` · [ ] 含 UI 呈现的交付未产出用户验收清单（测什么/怎么操作/预期结果/对应 AC）？ · **载体: 清单**
- `.agents/prompts/uiux-designer.md:64` · [ ] 产出/修改了源码、测试或构建配置？ · **载体: 卡**
- `.agents/prompts/uiux-designer.md:65` · [ ] 设计报告缺 9 项之一且未写「不适用 + 理由」？ · **载体: 卡**
- `.agents/prompts/uiux-designer.md:66` · [ ] PASS / REJECT 无 AC 编号，或 REJECT 只给主观评价？ · **载体: 清单**
- `.agents/prompts/uiux-designer.md:67` · [ ] 上色前未做组织确认（灰模或组织方案，CP2），或报告缺屏幕角色句？ · **载体: 卡**
- `.agents/prompts/uiux-designer.md:68` · [ ] 缺工具 / 缺实例就报阻塞、挂起任务（应走 §四 降级阶梯）？ · **载体: 清单**
- `.agents/prompts/uiux-designer.md:69` · [ ] 报告/卡/回执含绝对家目录路径、token、真实实例 URL？ · **载体: 清单**
- `.agents/prompts/uiux-designer.md:70` · [ ] 未回执 PM 就结束（§五）？ · **载体: 卡**
### 载体强度注释（QA 2026-11-30 独立复核细化 · **禁**再简化成「闸 = 0」）

- **0 条**能判违规的**完整**机械闸。
- **1 条局部闸**：`cases/16` 的 `/home/<user>` 扫描只覆盖 `.agents/templates/pi-subagents/README.md` + 2 个模板文件，而规则面是「报告 / 卡 / 回执」⇒ 对应 `uiux-designer.md` 的敏感值那条，**局部成立、非全闸**。
- **2 处文本在位断言**（只证「这句话还在」，不判行为）：`cases/42` 断言 uiux 卡含「灰模先行」与「屏幕角色句」两句模板（命中卡 §三 交付物 L37，非红线 bullet L67）；`cases/42` 断言 `checklists/qa.md` 视觉验收四判据小节恰 4 条。
- ⇒ 正确表述 = **「34 条红线里 0 条有完整机械闸，1 条有局部闸，2 条有文本在位断言」**；`闸:<case>` 标注形态**真仓 0 实例**（域内合法但未使用，由 `cases/61` 用夹具覆盖）。

### 分类规则与复算命令（可全量复核，非抽样）

```bash
# 规则：① **先剥标注后缀**（否则「清单」二字参与切词，短 bullet 会自证判「清单」）
#       ② 按非字母数字/中文边界切词，保留长度 ≥3 的 token（前 6）
#       ③ 与该角色清单按子串命中，命中 ≥2 个 ⇒ 清单，否则 卡
#       ④ **同时输出最佳匹配行**（最长命中 token 在清单里的首个命中行），复核看证据不看计数
#       ⑤ 有完整机械闸才可写 `闸:<case>`（本批 0 条）
python3 - <<'PY2'
import re,pathlib
M={'architecture-designer':'architecture-designer','backend-developer':'rd-be','frontend-developer':'rd-fe',
   'infra-engineer':'rd-infra','product-manager':'pm','test-engineer':'qa','uiux-designer':'uiux-designer'}
for p in sorted(pathlib.Path('.agents/prompts').glob('*.md')):
    cl=pathlib.Path('.agents/checklists')/f'{M[p.stem]}.md'
    cll=cl.read_text().split('\n') if cl.exists() else []
    on=False
    for i,l in enumerate(p.read_text().split('\n'),1):
        if l.startswith('## '):
            on=bool(re.search(r'硬性红线|铁律|不变量|底线',re.sub(r'（[^）]*）','',l))); continue
        if not(on and l.startswith('- ')): continue
        body=re.sub(r'·\s*载体:.*$','',l)                    # ① 剥标注
        toks=[w for w in re.split(r'[^\u4e00-\u9fa5A-Za-z0-9_-]+',re.sub(r'[*（）()【】「」/]',' ',body)) if len(w)>=3][:6]
        hits=[t for t in toks if any(t in x for x in cll)]
        best=(max(hits,key=len) if hits else '')
        bl=next((n for n,x in enumerate(cll,1) if best and best in x), 0)
        print(f'{p.stem}:{i}', '清单' if len(hits)>=2 else '卡', f'best={best}@{cl.name}:{bl}', '| hits=', len(hits))
PY2
```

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
