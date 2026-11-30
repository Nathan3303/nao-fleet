# T605 帮助文案（PM 交付物 · RD 按此逐字实现，禁自拟措辞）

> 约束：渲染行（`awk 'END{print NR}'`）**顶层 ≤25 / 每子命令 ≤20** · 一句话描述 ≤1 行 · 示例可直接粘贴（占位符 `<别名>` / `<编号>` / `<名>`）· 不使用表格 · 全局前提只在顶层给指针。
> **本文不标注各篇行数**（标注易被实现/复核误当断言依据）；以 RD 落地后的实测渲染行为准。

## 一、顶层 `nao-fleet.sh -h`

```
nao-fleet.sh — 按角色拉起与管理 pi 会话（nao 团队工具箱）

用法
  nao-fleet.sh <命令> [参数]        加 -h 看该命令的用法与示例

命令
  check          静态体检：配置、角色卡、交叉引用、端前提（不改任何东西）
  status         角色的会话是否在线 / 忙闲 / 归属哪个仓（可机读）
  ensure         拉起角色会话（可指定目标仓、模型、任务、自定义卡）
  close          回收已完成的会话（含忙闲与台账闸门）
  logs           查看与清理会话记录（不建会话、不调后端）
  cleanup        拆掉专用 herdr session（stop + delete）
  session-start  起专用 herdr session 的 server

示例
  nao-fleet.sh ensure qa
  nao-fleet.sh ensure qa@main
  nao-fleet.sh logs qa --list

退出码
  0 成功 · 1 已执行但失败 · 2 用法守卫 · 3 前提不满足（命令未执行）

详细前提（herdr / pi 版本、后端形态取值）与环境变量：README「前置环境」· docs/INSTALL.md
```

## 二、`check -h`

```
nao-fleet.sh check — 静态体检：配置、角色卡、交叉引用、端前提（不改任何东西）

用法
  nao-fleet.sh check [--strict] [-v]

  --strict  警告也当作失败
  -v        展开完整报告（默认只打 2–3 行摘要）

示例
  nao-fleet.sh check
  nao-fleet.sh check --strict -v

注意
  失败时始终展开，不需要 -v；退出码 0 = 通过（有警告仍为 0）。
```

## 三、`status -h`

```
nao-fleet.sh status — 角色的会话是否在线 / 忙闲 / 归属哪个仓（可机读）

用法
  nao-fleet.sh status [--json]

  --json  机读输出（schema:1）；文本输出逐字不变，另出 JSON

示例
  nao-fleet.sh status
  nao-fleet.sh status --json

注意
  在线判定只取结构化事实（pane 标签 + agent 状态），不读终端标题。
  证据异常（残留 / 归属不可判定）会单列，不会当成「未运行」。
```

## 四、`ensure -h`

```
nao-fleet.sh ensure — 拉起角色会话（可指定目标仓、模型、任务、自定义卡）

用法
  nao-fleet.sh ensure <别名>[@<仓>] [更多...]        可一次给多个目标
  nao-fleet.sh ensure --task <编号> <别名>           任务派生：名字 <别名>[N]，任务号只进元数据
  nao-fleet.sh ensure -m <模型> <别名>...            显式模型（须命中白名单）
  nao-fleet.sh ensure --card <卡路径> [--as <名>]    下游仓自定义角色（一次性）
  常用开关：--force（忽略「已在运行」判重）· --trust-project（本次启动带免确认）
  --trust-project 等价环境变量 NAO_TRUST_NEW_REPO=1（只影响本次 spawn，不写持久配置）

示例
  nao-fleet.sh ensure qa
  nao-fleet.sh ensure --task T605 rd-infra
  nao-fleet.sh ensure pm@main qa@/path/to/repo

说明
  幂等：同仓同角色已在运行 ⇒ 跳过（--force 越）。
  @<仓> 只选目标仓，不进会话名；会话名契约 = <角色>[槽位 2..9]。
  目标解析为 pm 时，就绪后会投递一条「机制包版本自检」提示（NAO_UPDATE_ON_ENSURE=0 关闭）。
```

## 五、`close -h`

```
nao-fleet.sh close — 回收已完成的会话（含忙闲与台账闸门）

用法
  nao-fleet.sh close <别名|派生会话名> [--task <编号>] [--force]

  --task    按任务匹配（同角色跑多个任务时用）
  --force   跳过闸门（在跑 turn / 台账未推进 / 忙闲）

示例
  nao-fleet.sh close qa
  nao-fleet.sh close --task T605 rd-infra
  nao-fleet.sh close --force qa

注意
  默认 fail-closed：忙闲、在跑 turn、台账未推进都**拒绝**，force 才越。
  回收的是「程序已退出、终端还在」的会话；程序仍在跑时不回收。
  常驻不在而其派生在场 ⇒ 判歧义拒绝，先收派生。
```

## 六、`logs -h`

```
nao-fleet.sh logs — 查看与清理会话记录（不建会话、不调后端）

用法
  nao-fleet.sh logs <角色> [--task <编号>] [--raw|--list|--purge [--days N]]

  默认     按 turn 摘要：用户首行 + 回复首行 + 工具名
  --raw    原样输出
  --list   列出该角色 / 该仓的记录文件
  --purge  按结果分级清理：正常 24h、异常 7 天；--days N 统一保质期

示例
  nao-fleet.sh logs qa --list
  nao-fleet.sh logs qa --raw
  nao-fleet.sh logs qa --purge --days 3

注意
  记录按仓分目录存放；没有记录时打印一行提示且退出码 0（不是错误）。
```

## 七、`cleanup -h`

```
nao-fleet.sh cleanup — 拆掉专用 herdr session（stop + delete）

用法
  nao-fleet.sh cleanup --session <名>

示例
  nao-fleet.sh cleanup --session nao-fleet
  nao-fleet.sh close --task T605 qa && nao-fleet.sh cleanup --session nao-fleet

注意
  --session 必填且不能是 default；判的是效果（stop 非幂等），不看返回码。
  旧 tmux 时代的 -S 已移除：任一子命令带 -S 会退出 2 并指路 --session。
```

## 八、`session-start -h`

```
nao-fleet.sh session-start — 起专用 herdr session 的 server

用法
  nao-fleet.sh session-start --session <名>

示例
  nao-fleet.sh session-start --session nao-fleet
  NAO_HERDR_READY_TIMEOUT_MS=10000 nao-fleet.sh session-start --session nao-fleet

注意
  --session 必填且不能是 default；起 server 前会清宿主终端句柄并枚举清后端相关变量。
  就绪最长等 5s（NAO_HERDR_READY_TIMEOUT_MS 可调），超时直接失败并说明。
  起好后在它的 pane 内跑 ensure / status / close / cleanup。
```
