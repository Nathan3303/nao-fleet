---
title: 第 3 章 · 完成第一次交付
---

# 第 3 章 · 完成第一次交付

> **前置阅读**：[第 2 章 · 安装与体检](/basics/02-install)  
> **本章解决**：从拉起舰队到验收、收尾的一条完整任务链  
> **读完你能**：用 PM 完成一次可验收的小任务，并知道产物落在哪

## 3.1 拉起舰队，跟 PM 说话

```bash
.pi/nao-fleet.sh start                 # 先体检，再拉起 PM
.pi/nao-fleet.sh ensure pm arch rd-fe rd-be qa rd-infra uiux
```

`start` 只起 `layout.start`（默认 PM）；按需用 `ensure` 拉起其他角色。你只在 PM 会话里说需求。

## 3.2 一个需求的完整旅程

需求 → PM 追问/写 PRD → 开工卡确认 → 角色执行 → QA 复核 → PM 验收 → 合并/归档。完整八站见[一个需求的旅程](/how/task-journey)。

## 3.3 开工卡与验收标准

- `kickoff.md`：目标、角色链、门禁、红线、执行路线
- `prd.md`：背景、范围/非范围、业务规则、AC
- 验收条件要可判定：主路径、异常、边界、负向、设计一致性

## 3.4 回执、门禁与验收

回执是交付依据：写清做了什么、命令与结果、未过项、遗留项。门禁看自动检查返回码，闸门看是否有人（PM/用户）书面放行。详见[验收与回执](/how/acceptance)。

## 3.5 收尾与归档

任务完成后归档，派生会话回收：

```bash
.pi/nao-fleet.sh close --task T1 rd-be
.pi/nao-fleet.sh cleanup --session <名>
```

`logs` 可回看会话记录；任务产物留在 `.nao-fleet/`。

## 下一步

→ [第 4 章 · 日常协作规则](/basics/04-collab)
