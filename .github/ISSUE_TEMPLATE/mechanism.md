---
name: 机制缺陷
about: 下游仓发现舰队机制缺陷（须经用户确认后提交；本仓问题直接用本仓模板）
title: "[机制] "
labels: mechanism
---

<!--
提交前两件事（缺一不可）：
1. 去重：gh issue list -R Nathan3303/nao-fleet --search "<关键词>" --state open
   —— 命中就补评论，不要新开。
2. 用户确认：本仓 issue 一律经该仓 PM 提交，且须用户确认。worker 只能在本仓内自行开单。
   —— 可用 `nao-fleet.sh workbench draft feedback [<任务号>]` 只读生成对齐本模板的草稿（仍须用户确认后由源仓 PM 提交）。
-->

## 现象（期望 vs 实际）

<!-- 一句话说清「应该怎样」和「实际怎样」。 -->

## 复现（命令 + 输出）

```text
# 实际执行过的机制命令（粘贴原样，不要转述）
```

```text
# 其真实输出（含 exit code）
```

- **机制版本**：X.Y.Z（`./.pi/nao-fleet.sh --version` 或 `.pi/settings.json` 的 pin）

## 影响面

<!-- 哪个角色 / 哪条流程被卡住；是否影响已发布版本（影响则记 tag）。 -->

## 环境

- 宿主：herdr（TUI / app 联动仓）
- pi 版本：
- OS：

**提交前自检**：只填机制命令与输出，不含下游业务代码、凭证、绝对家目录路径。
