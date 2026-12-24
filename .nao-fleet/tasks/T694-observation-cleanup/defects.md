# T694 缺陷台账

## T694-QA-01 · case27 并行两份互扫孤儿夹具导致假红

| 字段 | 内容 |
| :--- | :--- |
| 状态 | **Closed**（Fixed → Verify → Closed） |
| 严重度 | 严重 |
| 优先级 | P1（阻塞 T694 AC4 放行） |
| 发现者 / 归属 | qa / rd-infra |
| 环境版本 | 分支 `feat/500-observation-cleanup` · 发现于 `332a496` · 修复于 `d5b0c48` · 2026-12-25 |
| 关联 AC | PRD §七 AC4 |

**复现步骤**

1. 在同一主机先后同时启动两份：`bash tests/t4/run.sh --case 27`。
2. 等待两份结束，查看各份 rc 与子进程日志（`$T4_CACHE_DIR/mut27-m5-*.log` / `mut27-r3-*.log`）。

**预期**：两份均 rc=0、PASS=135/FAIL=0，无假红。

**实际（修复前 332a496）**：连续 2 轮均出现一份假红（第 1 轮 0/1，第 2 轮 1/0）。子进程日志均命中：

```text
[FAIL] 孤儿 sweep③：sweep effect ≥ 1（实际 0；真停掉了死残留，不断绝对值）（期望>= 1 实际=0）
```

第 1 轮经由 AC5 M5 变异子进程放大成父例 2 条 FAIL；第 2 轮经由 R3 子进程放大成父例 3 条 FAIL。

**根因**

- case27 的孤儿 sweep 夹具建在 `/run/user/.../t4s.XXXXXX/nao-t4.sweep`（私有父目录，但仍是全局可见的 `nao-t4.*` 实验根）。
- `be_sweep_orphans` 会扫描**全部** `herdr` 实验根，只跳过 `_be_live_cache_dirs` 判为活的 cache；两份 case27 各自的孤儿夹具并非对方已知的活 cache。
- 因此 A 的 sweep 会先把 B 刚起好的孤儿 server 停掉；轮到 B 执行 sweep 时已无可停项，`BE_SWEEP_EFFECT=0`，与断言「effect ≥ 1」矛盾 → 假红。

**修复（RD `d5b0c48`）**

- `be_sweep_orphans` 新增可选作用域 `BE_SWEEP_ROOT_FILTER`（未设 = 全局扫描，run.sh 起跑前行为不变）。
- case27 的两次 sweep 限定在本 run 的 `$SWEEP_LAB/config`，两份并行 / M5·R3 子进程互不干扰。

**Verify（QA 独立复验，2026-12-25）**

- 并行两份 `bash tests/t4/run.sh --case 27` 连跑 2 轮：4 次运行全部 rc=0、PASS=135 / FAIL=0 / SKIP=0 / DEGRADE=0 / NOTE=0。
- 单跑 case27：rc=0、PASS=135 / FAIL=0。
- 变异自证：临时副本掏空 `_be_live_cache_dirs` ⇒ rc=1、`活 cache 判据正控 … 期望=1 实际=0`；原件未动单跑复绿。
- 相关用例：06 rc=0（PASS=399，NOTE=2 白名单 2）· 61 rc=0（PASS=85）· 62 rc=0（PASS=185）。
- 结论：缺陷关闭。
