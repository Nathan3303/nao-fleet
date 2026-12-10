---
title: 装前置
---

# 装前置

装不起来，九成是这一步缺东西。四条硬前提，缺一条舰队就跑不起来。

## 四条前提

- pi ≥ 1.4.0：nao 是「7 个 pi 会话」，不是外挂程序。版本低了体检直接报红。
- 终端后端（装角色会话的容器）：7 个角色得落在终端里，还要能可靠地找回来、收得掉。只有一条路：
  - herdr ≥ 0.9.1，唯一后端。每个角色一个 tab；身份与就绪由 herdr 的会话状态与集成钩子判定，不靠窗口标题。装完还要 `herdr integration install pi`，否则舰队看不见 pi 会话。
  - 旧 tmux 后端已在 0.28.0 移除；`NAO_TERMINAL=tmux` 会 rc=2 并给一行指路，不会静默换后端。
  - 后端不可用时不会自动切换。静默换后端会让同一条命令在别人机器上跑出另一种结果，所以宁可报错。
- Node.js ≥ 18：命令入口是 Node 脚本。
- git：每条分支、每个 PR 都要它。建议顺手装 GitHub CLI（`gh`）——没有也能跑，只是开 PR、发版这些步骤降级成手动。

## 只支持 pi

nao **只验证 pi**：它是唯一 `supported` 宿主。其他编程 Agent（Claude Code / Codex / Cursor / OpenCode …）未接入，标 `unsupported`，不承诺兼容，也不会静默回退成 pi。

机制里已留宿主适配缝（`hosts.yaml` 能力位 + 适配器），需要时按「新增宿主」立项；三档支持级别与证据矩阵见仓库 `docs/T641-test-matrix/support-matrix.md`。多会话派活、回执、回收整套机制当前都建立在 pi 之上。

## 30 秒自检

```bash
pi --version && node -v && git --version && herdr --version
```

四条都出版本号就齐了。缺哪个按提示装：pi 见 [pi.dev](https://pi.dev)，herdr 见 [herdr.dev](https://herdr.dev)，Node 用 nvm 或系统包管理器。

## 两个词先说清

- 终端后端：装角色会话的容器（现在只有 herdr）。不是「终端模拟器」，是你已经开着的那个终端里的可编程层。
- 门禁：能自动跑的检查，命令跑完返回 0 才算过。它不会替你想问题，只负责「不合规就红」。

下一步：[装机制](/quickstart/install)。
