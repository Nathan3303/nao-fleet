# PRD · 测试套件健康与提速

- 任务：**T690**（Issue [#490](https://github.com/Nathan3303/nao-fleet/issues/490)）· 分支 `feat/490-test-suite-health` · 类型：feat / 维护
- 状态：已定稿 · 更新：2026-12-24 · Owner：PM
- 来源：对话结论（2026-12-24 用户「先做 1+3 吧」→ 方向 1 工程健康与测试效率）

## TL;DR

- **做什么**：修宿主导出 `NAO_SKILLS` 导致的测试假红；补齐 `--fast` 在 81–91 用例上的分类缺失；测全量耗时基线并落地低风险提速。
- **给谁**：QA / RD / PM（每次发布都要跑全量，健康度直接影响发版周期）。
- **成功标准**：导出 `NAO_SKILLS` 时全量 81 例仍全绿；`run.sh --fast` 不再报未分类；给出全量耗时基线与提速对照。
- **不做什么**：不改产品脚本行为、不放宽任何用例断言、不重写 runner。

## 一、问题证据

- T689 发布准备 QA 实测：首轮带宿主 `NAO_SKILLS` 跑 `npm run test:t4:full` 时用例 06/18 读真仓假红；清空 `NAO_SKILLS` 后 81/81 全 PASS、SKIP=0、DEGRADE=0。`tests/t4/lib.sh` 启动只 `unset NAO_FLEET`（`T4_NAO_UNSET_ARGS` 含两变量但启动未清 `NAO_SKILLS`）。
- T687 rd-infra 发现：`bash tests/t4/run.sh --fast` 报 81–91 未分类（`CASE_IDS` 有 81–92，FAST 列表有 80 与 92，缺 81–91），快档无法运行。
- T689 QA 全量跑耗时较长（派单 04:35 → 回执 05:53，含等待；需要 per-case 基线与总墙钟数据才能判断）。
- 反证（不是问题）：81 例在干净环境下全部通过，功能本身无缺陷。

## 二、目标指标

- 带 `NAO_SKILLS` 导出的全量结果：假红 >0 → 0（81/81 PASS、rc=0）。
- `run.sh --fast`：硬错 → rc=0 且输出跳过清单与未覆盖清单（分类完备）。
- 全量耗时：给出 per-case 计时与总墙钟基线的具体数字（改动前 → 改动后对照，若实施提速）。
- 优先级结论：战略筛子通过；MoSCoW = Must；RICE = (Reach 1 × Impact 2 × Confidence 100%) / 1 人天 = 2。

## 三、范围 / 非范围

- **范围内**：`tests/t4/lib.sh` 等初始化处的 `NAO_SKILLS` 隔离（与 `NAO_FLEET` 同族）；`tests/t4/run.sh` 的 81–91 快档分类（逐例登记 + 依据）；全量 `-t` 基线记录（`tests/README.md` 或任务报告）+ 低风险提速（如可行）。
- **非范围**：不改产品脚本/机制行为 —— 理由：本任务只治测试基础设施。
- **非范围**：不为提速删减用例或放宽断言 —— 理由：门禁保真优先。
- **非范围**：重写 runner 架构 —— 理由：先给基线与小步优化；大改另立任务。

## 四、用户场景

- **QA 跑全量**：不管 shell 里有没有导出 `NAO_SKILLS`，结果一致可信。
- **开发跑快档**：`run.sh --fast` 一眼看到跑了哪些、跳过哪些（含 81–91 归类与依据）。
- **发布准备**：拿到全量耗时数字，判断是否需要提速或排队。

## 五、业务规则

- 测试默认 hermetic：宿主导出的 `NAO_FLEET` / `NAO_SKILLS` 一律中和（启动时清），需要测优先级的用例显式 `env NAO_SKILLS=…`；与 #381 正负控同族。
- `--fast` 分类互斥且穷尽：81–91 每例必须登记进 `FAST_CASES` 或 `FAST_SKIP_REAL`/`FAST_SKIP_DOUBLE`/`FAST_SKIP_PRICE` 之一，并附实测/理由注释；不改既有用例编号。
- 全量/快档结果语义不变（同输入同 PASS/SKIP/DEGRADE 数字）；任何提速不得改变输出判定。
- 基线数字与对照数字必须来自真实命令输出（贴命令 + 数字）。

## 六、NFRs

- **可回滚**：测试基建小改，单条 revert 可退。
- **一致性**：改动前后全量数字相同（除隔离假红修复）。
- **零放宽**：既有断言不改；新增正负控覆盖隔离行为。
- **可复现**：报告给命令 + 精确数字。

## 七、AC

验证接缝候选：`bash tests/t4/run.sh --fast`（rc）、`npm run test:t4:full`（rc 与 PASS/SKIP/DEGRADE 数字）、`bash tests/t4/run.sh -t`（计时输出）与 `bash .agents/scripts/nao-fleet.sh check`（待 QA 确认）。

### 主路径

- **AC1**：Given 宿主导出 `NAO_SKILLS=<真仓路径>`（与不导出两种），When 跑 `npm run test:t4:full`，Then 两种结果一致：81/81 PASS、rc=0、SKIP=0、DEGRADE=0，无假红。

### 异常

- **AC2**：Given 运行 `bash tests/t4/run.sh --fast`，When 启动，Then 不再出现「未分类用例 81–91」硬错；rc=0 并打印跳过清单与未覆盖清单；且分类自检（并集 = CASE_IDS、无重叠）通过。

### 边界

- **AC3**：Given 全量跑带 `-t` 计时，When 完成，Then 给出 per-case 耗时与总墙钟基线数字（落 `tests/README.md` 或任务报告 `report.md`）；若实施提速，给提速前后对照数字且两次数值结论一致。

### 负向闭环

- **AC4**：Given 隔离改动，When 做反向验证（`NAO_SKILLS` 指向不存在目录 / 指向真仓），Then 测试结果均不受影响；且不导出时原结果不变。

### 设计一致性

- **AC5**：Given 改动后仓库，When `bash .agents/scripts/nao-fleet.sh check` 与 `npm run check:agents`，Then rc=0；`tests/README.md` 与新分类/隔离口径一致；无既有断言放宽（diff 可核）。

## 八、上线闭环

- **发布节奏**：PATCH（测试基建）→ 随下一版本发布。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：`.nao-fleet/task-idx.md` 本批行；全量门禁归 QA。

## 九、变更治理

- **谁定**：PM；快档分类新增须按判据写依据。
- **怎么改**：新增用例必须同时登记快档分类（`run.sh` 已有自检）；隔离规则改动须同步 `tests/README.md`。
- **ADR**：不需要 —— 理由：测试基建小改，无架构取舍。
