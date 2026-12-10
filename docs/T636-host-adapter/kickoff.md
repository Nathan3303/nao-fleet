# 开工确认卡 · T636（草案）

> 本卡为**草案**：用户 2026-12-09 只要求先落 Issue / PRD / 路线，尚未确认开工。
> 字段集与正文见 @.agents/checklists/deliverable-docs.md §十一。

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T636（Issue [#386](https://github.com/Nathan3303/nao-fleet/issues/386)） |
| 目标（一句话） | 插入宿主适配层，把 pi 收成第一个实现；P0a 抽 spawn/prompt/logs，P0b 就绪与忙闲判据去 pi 化，pi 行为零漂移。 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer` 须写理由）<br>1. **`pm`**：定 PRD/AC/门禁，维护台账与索引，验收。<br>2. **`rd-infra`**：实现 P0a/P0b，给可复现自查命令；不改产品定位。<br>3. **`qa`**：独立复核零漂移与新增用例，跑放行门禁。<br>跳过 arch：本批是接口抽取与判据归一，不涉及选型或分层变更；ADR 已单独落盘。 |
| AC 指针 | `docs/T636-host-adapter/prd.md` §七（AC1–AC11） |
| 门禁 | `check` rc=0 · `--case 06/29/30/31/41/69` · 新增 70–74 · 全量 `npm test` 归 QA |
| 红线 | 不改 `AGENTS.md`「仅 pi」红线；不改 `roles.yaml` 与角色卡；历史 `docs/{prds,reports,adr,designs,research,releases}/` 只读；不在 P0 接第二个宿主。 |
| 待澄清 / 待拍 | **已拍**：P0a/P0b 拆两个 PR；就绪双档（strict 默认 + `NAO_READY_LENIENT` 显式降级）。**待拍**：产品定位与支持级别（阻塞 P2，不阻塞 P0）。 |
| 设计类 | 不适用（内部机制改造，无界面与交互变更） |
| 发布节奏 | MINOR（新增能力位与环境变量，pi 行为向后兼容） |
| 用户确认结论 | **2026-12-09 用户「可以开工了」**（先做 P0a；P0b 待 A 合并后另起） |

## 变更记录（字段改动只追加，不改原文）

- 无
