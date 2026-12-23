---
title: 第 2 章 · 安装与体检
---

# 第 2 章 · 安装与体检

> **前置阅读**：[第 1 章 · 认识舰队](/basics/01-fleet)  
> **本章解决**：把机制装进项目、确认前置环境、通过体检  
> **读完你能**：在一个新项目里装好 NaoFleet 并让 `check` 返回 0

## 2.1 前置环境

需要 pi ≥ 1.4.0、herdr ≥ 0.9.1（唯一终端后端）、Node ≥ 18、git。30 秒自检：

```bash
pi --version && node -v && git --version && herdr --version
```

herdr 有两种形态：TUI（默认）和 desktop app；它们不共享会话。详见[装前置](/quickstart/prereq)。

## 2.2 安装机制

```bash
cd 你的项目
pi install --local npm:nao-fleet@<版本>
npx nao-fleet init
```

`.pi/settings.json` 只在本机记录版本 pin，不进仓库；`.pi/nao-fleet.sh` 是转发入口。`init` 会生成 `.nao-fleet/` 骨架和 `AGENTS.md`。

## 2.3 宿主准备

舰队只声明能力需求，宿主负责补齐。当前 pi 是唯一 `supported` 宿主；其他宿主按[宿主与能力](/host)处理。pi 的插件准备见[pi 插件](/plugins)。

## 2.4 体检、升级与排错

```bash
.pi/nao-fleet.sh check
```

看返回码：`0` 是过，`1` 是体检失败，`2` 是用法/配置错误，`3` 是前提不满足。有提示行加 `-v` 看明细；升级时改 `.pi/settings.json` 的版本并 `pi update --extensions`。

## 下一步

→ [第 3 章 · 完成第一次交付](/basics/03-first-delivery)
