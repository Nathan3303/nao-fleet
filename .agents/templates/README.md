# 模板目录索引

本目录给 PM / RD 复制用的骨架文件。**复制到目标位置后按任务改写，不要直接引用本目录路径**（除下面标注「常驻」的说明文件）。

| 文件 | 用途 | 什么时候用 |
| :--- | :--- | :--- |
| `prd.md.example` | PRD 9 模块骨架 | 立项写 PRD 前 |
| `task-docs/kickoff.md.example` | 开工确认卡 10 字段骨架 | PRD 定稿后出开工卡时 |
| `tasks-state.md.example` | 台账骨架（接续快照 / 队列 / 批次索引） | 新仓首次建立台账时 |
| `AGENTS.md.example` | 下游项目上下文骨架（含「nao 舰队接入」区块） | `init` 生成 AGENTS.md 时 |
| `adr.md.example` · `adr-index.md.example` | ADR 与决策时间线骨架 | 架构评审产出 ADR 时 |
| `release-notes.md.example` | 发布说明骨架（面向用户段 + 技术细节段） | 发版前 |
| `user-acceptance.md.example` | 用户验收单骨架 | 需要用户手动验收时 |
| `github/pull_request_template.md.example` | PR 模板（含「调用点清单」字段） | 新仓接 github-flow 时 |
| `frontend-ui/tokens.css.example` | UI token 起点（色/字/间距） | 设计类需求定视觉规范时 |
| `pi-subagents/README.md` | **说明文件**：子代理桥指令的安装与语义 | 接入 pi-subagents 桥时读 |

> 规则正文不在本目录：PRD/报告/卡片的写法单源在 `@.agents/checklists/deliverable-docs.md`，发布说明写法在 `@.agents/common/release-notes.md`。
