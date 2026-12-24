---
title: 第 8 章 · 维护与质量
---

# 第 8 章 · 维护与质量

> **前置阅读**：[第 5 章 · 任务运行层](/advanced/05-task-runtime)、[第 7 章 · 恢复、审计与多环境](/advanced/07-recovery)  
> **本章解决**：任务库长期维护、质量验证和发布流程  
> **读完你能**：维护任务库、解释门禁结果并参与发版

## 8.1 任务库维护与归档

- 活跃任务只在 `task-idx.md`；完成后移入 `task-archive.md`
- T/E/D 编号按前缀独立，不复用；Epic 状态由子任务推导，不手工抄
- 讨论 D 的结束状态：`open → decided / dropped / promoted`

## 8.2 质量门禁与 outcome eval

- `check` 负责机制静态/语义体检（配置、角色、overlay、workflow、任务索引）
- 机制用例保护命令行为；`tests/eval` 评估端到端交付结果
- 改机制前先确认：`check`、相关用例、必要的 eval 场景

## 发版交给 PM / rd-infra 的 release skill

准备版本、写 release notes、跑门禁、创建 tag/Release 以及发布后核验都按 `nao-fleet-release` skill 执行；`npm publish` 始终由你在本地执行，PM/rd-infra 只负责准备与核验。

## 发版交给 PM / rd-infra 的 release skill

准备版本、写 release notes、跑门禁、创建 tag/Release 以及发布后核验都按 `nao-fleet-release` skill 执行；`npm publish` 始终由你在本地执行，PM/rd-infra 只负责准备与核验。

你可以直接对 PM 说：

- “准备 v0.55.0 发版” → 汇总变更、确定 SemVer、写 release notes、核对文档同步、跑门禁
- “发布前检查都过了吗？” → 展示 `check` / 类型检查 / 文档构建 / 全量测试的真实结果；SKIP 或 DEGRADE 非 0 不会写成成功
- “v0.55.0 已发布到 npm” → 核验 `latest` 与 `dist.integrity`，回填「已核验」并归档发布任务

`nao-fleet-release` **不会**替你执行 `npm publish`，也不会删除已 push 的 tag；发布失败或核验不一致时只记录事实并提示你处理。

## 8.3 版本、发布与兼容

发版前核对版本号、发版说明、全量门禁、tag/Release；npm publish 由维护者执行。已发布版本要核验 `dist.integrity` 和 `latest`，再回填任务记录。

## 参考入口

- [常见问题](/faq) · [术语表](/glossary) · [七个角色](/roles/pm)

## 下一步

→ 回到[首页](/)或查阅[角色手册](/roles/pm)。
