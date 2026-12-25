---
title: 第 7 章 · 恢复、审计与多环境
---

# 第 7 章 · 恢复、审计与多环境

> **前置阅读**：[第 3 章 · 完成第一次交付](/basics/03-first-delivery)、[第 5 章 · 任务运行层](/advanced/05-task-runtime)  
> **本章解决**：会话丢失、跨仓、多项目和宿主差异下如何继续工作  
> **读完你能**：用审计与恢复找回任务现场，并知道多项目边界

## 7.1 会话记录与审计

```bash
.pi/nao-fleet.sh logs rd-infra
.pi/nao-fleet.sh logs --audit
.pi/nao-fleet.sh logs rd-infra --raw
```

记录按仓存放；`--audit` 输出时间/角色/任务/结果；正常 24h、异常 7 天保留。详见[翻会话记录](/quickstart/logs)。

## 7.2 现场恢复

```bash
.pi/nao-fleet.sh tasks brief T650
.pi/nao-fleet.sh logs --audit --task T650
.pi/nao-fleet.sh ensure --resume --task T650 rd-be
```

`ensure --resume` 显式恢复该任务最近会话；无记录/缺任务号会失败，不静默新建。

## 7.3 多项目与联动仓

一个仓一套机制；联动仓用 `.nao-fleet/collaborations.yaml` 声明（旧 `.agents/fleet.yaml` 兼容并提示迁移），`ensure rd-be@api` 选中目标仓。详见[多项目布局](/advanced/multi-project)。

## 7.4 宿主能力与插件

舰队核心只声明能力位，宿主适配器负责补齐。当前 pi 是唯一 supported；其他宿主 unsupported。详见[宿主与能力](/host)与[pi 插件](/plugins)。

## 7.5 手机上看舰队

通过 herdr-core 在手机上看会话、回复终端；不暴露公网、无第三方中转。详见[手机上看舰队](/advanced/mobile)。

## 下一步

→ [第 8 章 · 维护与质量](/advanced/08-maintenance)
