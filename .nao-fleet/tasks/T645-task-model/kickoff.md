# 开工确认卡 · T645

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T645（Issue [#414](https://github.com/Nathan3303/nao-fleet/issues/414)） |
| 目标（一句话） | 建立 `.nao-fleet` 任务层与 T/E/D 索引，让任务文档离开项目 docs、为 worktree 提供稳定语义。 |
| 角色链 | `pm` → `rd-infra` → `qa`（结构已由方案定界，跳过 `arch-designer`）<br>1. **`pm`**：定布局/编号/索引/双根规则。<br>2. **`rd-infra`**：解析器/校验/init/模板/用例。<br>3. **`qa`**：复核新布局、legacy 兼容、双根优先级。 |
| AC 指针 | `docs/T645-task-model/prd.md` §七（AC1–AC14） |
| 门禁 | `check` rc=0 · `--case 79` · `--case 06/53/54/67` 不回归 · 全量 `npm test` 归 QA |
| 红线 | 无 `.nao-fleet` 时 legacy 零漂移；索引不写正文；角色不打卡；历史 docs 不搬。 |
| 待澄清 / 待拍 | **已拍**：T645 自身落 legacy；T646 起切新布局；T647 做 worktree。**待拍**：无。 |
| 设计类 | 不适用（CLI + 文档结构） |
| 发布节奏 | MINOR（新增布局，legacy 兼容） |
| 用户确认结论 | **2026-12-10 用户「放行执行」**（方案已批准） |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 布局与索引 |
| rd-infra | pi | 默认 | 实现与测试 |
| qa | pi | 默认 | 独立复核 |

## 执行路线（可选 · 多角色）

1. `pm` → PRD / 索引契约 / 模板 → 用户确认
2. `rd-infra` → 解析器 / check / init / 用例 → 自测绿
3. `qa` → 新布局 + legacy 双跑 → 放行
4. `pm` 验收 → `rd-infra` 合并 → 合并闸门
