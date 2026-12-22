# 开工确认卡 · T649

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T649（Issue [#426](https://github.com/Nathan3303/nao-fleet/issues/426)） |
| 目标（一句话） | 准备 v0.48.0：版本号 + 发版说明，覆盖 T639–T648。 |
| 角色链 | `pm` → `rd-infra` → `qa`（release）<br>1. **`pm`**：定版本/说明口径。<br>2. **`rd-infra`**：bump + 发版说明 + 门禁。<br>3. **`qa`**：full 门禁（发布前）。 |
| AC 指针 | `.nao-fleet/tasks/T649-release-v0.48.0/prd.md` §七（AC1–AC11） |
| 门禁 | `check` rc=0 · `--case 06/79/80` · `test:agents` · 全量 `npm test` 归 QA |
| 红线 | 不自动 publish；不动下游六仓；历史 docs 不改；状态未核验前不写已发布。 |
| 待澄清 / 待拍 | **已拍**：版本 0.48.0；发版说明放任务目录。**待拍**：tag/Release/npm 发布节点。 |
| 设计类 | 不适用 |
| 发布节奏 | MINOR（0.47.0 → 0.48.0） |
| 用户确认结论 | **2026-12-10 用户「按你建议执行」** |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 版本与说明 |
| rd-infra | pi | 默认 | bump 与门禁 |
| qa | pi | 默认 | full 复核 |

## 执行路线（可选 · 多角色）

1. `pm` → 版本/说明口径 → 用户确认
2. `rd-infra` → bump + 发版说明 + check → 自测绿
3. `qa` → full 门禁 → 放行
4. `pm` 验收 → tag/Release → 用户 publish → 回填
