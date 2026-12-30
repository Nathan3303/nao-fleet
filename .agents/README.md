# 机制包总览（`.agents/`）

本目录是 nao 舰队的**单一事实来源**：角色卡、清单、技能、协议、模板、脚本都在这里；下游项目只装包、不放机制副本。

## 目录

- `prompts/` 角色卡（一角色一张，frontmatter `role`/`version`/`updated` 是权威）。**角色卡一律常驻，不需要额外标记**（用户 2026-12-03 口径）
- `checklists/` 各角色交付清单与通用清单（`deliverable-docs.md` 是文档骨架单源）
- `skills/` 技能与参考文档（两种形态语义见 `skills/README.md`）
- `common/` 跨角色协议（`role-kernel.md` 共用协作内核 · `intercom-protocol.md` 通信 · `output-format.md` 输出与测试口径 · `release-notes.md` 发布说明 · `engineering-defaults.md` 工程默认参考）
- `templates/` 复制用骨架（索引见 `templates/README.md`）
- `scripts/` 舰队脚本（`nao-fleet.sh` 入口 + `fleet/lib/*` 模块）
- `extensions/` pi 扩展（角色注册、入口铺设）
- `roles.yaml` 角色清单与别名

## 角色卡版本纪律（硬约束）

改 `.agents/prompts/<card>.md` 必须同时：① bump frontmatter `version`；② 更新 `updated`；③ 经 intercom 广播 `card <role> v<N+1>` 与变更摘要。

- `version` 是唯一事实，`roles.yaml` 不重复维护版本。
- **无「同批订正免 bump」例外**：纯 typo / 措辞订正同样 bump —— 同一 version 对应两份内容即违规，事后无法分辨谁对。

## 测试执行口径

`tests/` 与 `npm test` **只由 QA 执行**；分工、攒批与全量时机见 `@.agents/common/output-format.md`「测试执行只归 QA」。
