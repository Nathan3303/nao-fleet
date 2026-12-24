# T694 缺陷台账

## T694-QA-01 · case27 并行两份互扫孤儿夹具导致假红

| 字段 | 内容 |
| :--- | :--- |
| 状态 | Open |
| 严重度 | 严重 |
| 优先级 | P1（阻塞 T694 AC4 放行） |
| 发现者 / 归属 | qa / rd-infra |
| 环境版本 | 分支 `feat/500-observation-cleanup` · 提交 `332a496` · 2026-12-25 |
| 关联 AC | PRD §七 AC4 |

**复现步骤**

1. 在同一主机先后同时启动两份：`bash tests/t4/run.sh --case 27`。
2. 等待两份结束，查看各份 rc 与子进程日志（`$T4_CACHE_DIR/mut27-m5-*.log` / `mut27-r3-*.log`）。

**预期**：两份均 rc=0、PASS=135/FAIL=0，无假红。

**实际**：连续 2 轮均出现一份假红（第 1 轮 0/1，第 2 轮 1/0）。子进程日志均命中：

```text
[FAIL] 孤儿 sweep③：sweep effect ≥ 1（实际 0；真停掉了死残留，不断绝对值）（期望>= 1 实际=0）
```

第 1 轮经由 AC5 M5 变异子进程放大成父例 2 条 FAIL；第 2 轮经由 R3 子进程放大成父例 3 条 FAIL。

**根因**

- case27 的孤儿 sweep 夹具建在 `/run/user/.../t4s.XXXXXX/nao-t4.sweep`（私有父目录，但仍是全局可见的 `nao-t4.*` 实验根）。
- `be_sweep_orphans` 会扫描**全部** `herdr` 实验根，只跳过 `_be_live_cache_dirs` 判为活的 cache；两份 case27 各自的孤儿夹具并非对方已知的活 cache。
- 因此 A 的 sweep 会先把 B 刚起好的孤儿 server 停掉；轮到 B 执行 sweep 时已无可停项，`BE_SWEEP_EFFECT=0`，与断言「effect ≥ 1」矛盾 → 假红。
- `332a496` 解决了原观察里的「活 cache 正控 `sleep 5` 超时」问题（变异自证已验证），但未隔离并行 run 之间的孤儿 sweep 作用域。

**建议修复方向（供 RD 参考，未由 QA 改动）**

- 让孤儿 sweep 夹具/断言与兄弟 run 不互相吃掉：例如给本次夹具在 sweep 判据中加显式隔离身份（而非依赖全局「死 run」扫描），或把并行下的 effect 判据改为对本次夹具的确定性观测，同时保持断言力度与变异必红。
