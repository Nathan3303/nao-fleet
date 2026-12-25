# 开工确认卡 · T699

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T699（Issue [#512](https://github.com/Nathan3303/nao-fleet/issues/512)） |
| 目标（一句话） | 通用发布助手：`workbench release prep <任务号>` 发布前核对 + `workbench release verify <版本号>` 发布后核验，按 `.nao-fleet/config.yaml` 的 `release.kind`（auto/npm/tag/none/custom）工作，面向下游用户仓。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：PRD / AC、派单与验收<br>2. **`rd-infra`**：workbench release 两子模式 + config.sh `release:` 段 + 用例 + 文档/原则同步，跑自查<br>3. **`qa`**：独立验收 AC1–AC5（四形态 + 离线/失败态），给放行结论 |
| AC 指针 | `.nao-fleet/tasks/T699-release-assistant/prd.md` §七（AC1–AC5） |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 新用例 95 rc=0 · `--case 94` / `06` / `62` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · 全量 `npm test` 归发版前 |
| 红线 | 不执行 `npm publish`/不 `git tag`/不 `gh release create`/不改发版说明文件（只输出可粘贴回填行）· 未实测通过绝不输出「已核验」· 不改 `workbench acceptance/stale` 既有输出 · 不改 QA/PM 红线 · 不改 `checklists/pm.md` G1 计数段 |
| 待澄清 / 待拍 | **已拍**：D3 追加决策（2026-12-25 用户：通用发布助手 + 用户侧视角原则 + 「按口径更新 C 并立项」）；**待拍**：无 |
| 设计类 | 不适用：CLI 只读命令 + 配置键 + 文档 |
| 发布节奏 | MINOR（新子模式 + 配置键）→ 随下一版本 |
| 用户确认结论 | **2026-12-25 用户确认「按口径更新 C 内容进 D3 记录并立项」**（开工闸门：现在开工） |

## 变更记录（字段改动只追加，不改原文）

- 无
