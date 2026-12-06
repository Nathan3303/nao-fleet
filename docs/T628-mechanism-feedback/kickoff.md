# 开工确认卡 · T628（机制缺陷回流：下游 → 源仓）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T628（Issue：待你确认开工后由 PM 创建，摘要 + 指针，正文留 PRD） |
| 目标（一句话） | 把「下游撞到机制缺陷 → 源仓有可追踪落点」正式化：一个 Issue 模板承载格式，一句权限域边界承载通道。 |
| 角色链 | `pm` → `rd-infra` → `qa`（不派 `arch-designer` / `uiux-designer`）<br>1. **`pm`**：`.github/ISSUE_TEMPLATE/mechanism.md`（仓库治理面）+ `mechanism` 标签 + PRD/验收 + Issue 立项<br>2. **`rd-infra`**：仅 `pm-operations.md` §一 半句（域边界，B 口径）<br>3. **`qa`**：独立验收（`cases/06` + 全量 + 放行结论） |
| AC 指针 | `docs/T628-mechanism-feedback/prd.md` §七（AC1–AC11，五组齐备） |
| 门禁 | `check` rc=0 · **`cases/06` 进验收目标集**（它锚定 `pm-operations.md` 与 `.github`）· 全量 `npm test` 归 QA · 载体闸分母必须保持 **pm=5 / TOTAL=34**（变了即越界） |
| 红线 | **不新增技能文件** · **不新增 `cases/67`** · **不改 PM 卡任何条款**（故无 bump、无载体闸分母变更、无 carrier-audit 同步）· 不改 `check` 探针与 rc · 不碰 `.agents/common/release-notes.md` · 下游仓不做任何改动 · 不新增运行时网络调用 |
| 待澄清 / 待拍 | **已拍**：① 2026-12-03「仅 PM 提 + 须用户确认后提交」② **2026-12-06 裁定 B —— 权限域边界**：worker 发现者开单权 = **本仓**；跨仓 / 源仓一律走该仓 PM + 用户确认。无待拍项。 |
| 设计类 | 不适用（纯机制文档与流程，无界面 / 交互 / 视觉变更；故「灰模 or 上色」与本单无关） |
| 发布节奏 | MINOR（**0.45.0**）—— 下游 PM 新增职责 + 新模板，属能力新增；0.44.0 已被 T629 / T630 占用（初稿写 0.44.0 已过期）。 |
| 用户确认结论 | **已确认开工（2026-12-06，用户回「开工」）** · 范围 = 本版二文件版；PM 已于同日建分支并落 `.github/ISSUE_TEMPLATE/mechanism.md` + `mechanism` 标签 |

## 范围对比（第二版砍了什么）

| 项 | 初稿 | 第二版 | 省下的成本 |
| :--- | :--- | :--- | :--- |
| 新技能 `mechanism-feedback.md` | 做 | **砍**（由 Issue 模板承载） | 少一个文档漂移源 |
| PM 卡新增红线 | 做 | **砍** | 免载体闸 pm 5→6 / TOTAL 34→35 + carrier-audit 同步 |
| 新用例 `cases/67` | 做 | **砍** | 免新用例维护；既有 `cases/06` 覆盖 |
| AC 条数 | 11（含上述三件） | 11（重分配到新范围） | AC 数量不变但每条更轻 |
| 落盘文件数 | 4 载体 | **2 文件**（1 PM + 1 rd-infra） | 工作量 ≈ 0.25 人天 |

## 变更记录（字段改动只追加，不改原文）

- 2026-12-06 第二版：裁定 B 落定（§五 权限域）· 范围砍至两文件 · 发布版本改 0.45.0 · 证据口径改实测（六仓台账零自报 + intercom 跨仓已可用）· 优先级 Must→Should、RICE 重算 ≈25。
- 2026-12-06 开工：用户确认 · 分支 `feat/t628-mechanism-feedback`（自 `origin/main` `d5844f3` 切）· PM 交付面已落（模板 + `mechanism` 标签）· 余下仅 `pm-operations.md` §一 半句派 `rd-infra`。
