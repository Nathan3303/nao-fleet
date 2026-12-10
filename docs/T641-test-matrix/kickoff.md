# 开工确认卡 · T641

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T641（Issue [#403](https://github.com/Nathan3303/nao-fleet/issues/403)） |
| 目标（一句话） | 把「支持」写成三档 + pi 可跑矩阵，并用契约测试钉住未支持宿主的显式拒绝。 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer`：分层已在 T636 ADR 定界）<br>1. **`pm`**：定三档与矩阵口径。<br>2. **`rd-infra`**：落 `SUPPORT.md` / 用例 76 / 双轨文档。<br>3. **`qa`**：复核矩阵证据可跑与未知宿主拒绝。 |
| AC 指针 | `docs/T641-test-matrix/prd.md` §七（AC1–AC12） |
| 门禁 | `check` rc=0 · `--case 76` · `--case 06/62/75` 不回归 · 全量 `npm test` 归 QA |
| 红线 | 不接第二个宿主；不把 `experimental` 写成 `supported`；不改运行时行为。 |
| 待澄清 / 待拍 | **已拍**：pi-only；三档英文键 + 中文释义；`resume` 标 `experimental`。**待拍**：真实宿主接入（P2）。 |
| 设计类 | 不适用（文档 + 契约测试，无界面） |
| 发布节奏 | MINOR（新增支持级别承诺层） |
| 用户确认结论 | **2026-12-10 用户「先做 P5 吧」**（按路线进入 P5） |

## 变更记录（字段改动只追加，不改原文）

- 无

## 角色派驻（可选 · 本次任务）

> agent 只能是 `pi`；model 留空 = 宿主默认。

| 角色 | agent | model | 说明 |
| :--- | :--- | :--- | :--- |
| pm | pi | 默认 | 三档与矩阵 |
| rd-infra | pi | 默认 | 实现与测试 |
| qa | pi | 默认 | 独立复核 |
