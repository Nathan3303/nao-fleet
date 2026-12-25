# T700 缺陷台账

## DEF-700-01 · 用例 23 旧网络守卫未豁免用户显式 release verify，发布前全量门禁假红

| 字段 | 内容 |
| :--- | :--- |
| 状态 | **Closed**（Fixed → Verify → Closed） |
| 严重度 | 严重 |
| 优先级 | P1（阻塞 T700 发布放行） |
| 发现者 / 归属 | qa / rd-infra |
| 环境版本 | 分支 `feat/514-release-v0.58.0` · 发现于 `fc7cd94` · 修复于 `dbb97ec` · 2026-12-25 |
| 关联 AC | PRD §七 AC4（负向闭环）；T548 AC7 静态守卫 |

**复现步骤**

1. 在 HEAD `fc7cd94` 运行全量 `npm run test:t4:full`（T4_ALLOW_MISSING=0 T4_REQUIRE_FULL=1）。
2. 查看用例 23 输出与汇总。

**预期**：全量 84/84 PASS、SKIP=0、DEGRADE=0、FAIL=0。

**实际（修复前 `fc7cd94`）**：84 例中 83 PASS / 1 FAIL（用例 23），`RESULT: FAIL（存在 FAIL / MISSING / NOT_RUN / 未识别状态）`。失败断言：

```text
[FAIL] AC7 fleet 内除常量块外无网络/外部命令（npm view / gh release / curl / wget）（期望= 实际=11679:    latest="$(npm view "$pkg" dist-tags.latest 2>/dev/null | tr -d '\r\n' || true)"
```

**根因**

- `tests/t4/cases/23-ensure-pm-update-check.sh:236` 的 T548 AC7 静态守卫按整份 fleet bundle 扫描 `npm view|gh release|curl|wget`，仅排除 `NAO_UPDATE_MSG` 常量块。
- T699 新增 `workbench release verify`（用户显式调用的核验命令）在 `.agents/scripts/fleet/lib/workbench.sh` 合法使用 `npm view` / `gh release`（L822/L823/L825/L899/L909），被旧守卫误判为静默联网。
- 用例 23 的守卫未随 T699 增量收窄作用域（T699 验收仅跑目标用例，全量由 QA 在发版前执行）。

**修复（RD `dbb97ec`）**

- `tests/t4/cases/23-ensure-pm-update-check.sh`：按函数体精确提取 `workbench_release_verify()` 并仅豁免该函数体内的 `npm view` / `gh release`；其它文件/函数仍禁；`curl` / `wget` 仍全局禁止（含该函数体）；只扫非注释代码行；补作用域正控（函数体内确有 npm view / gh release、curl/wget=0、锚点非空）。
- `.agents/scripts/fleet/lib/workbench.sh`：函数上方补 2 行注释说明 T699 契约与守卫指针（无行为改动）。

**Verify（QA 独立复验，2026-12-25，HEAD `dbb97ec`）**

- 作用域静态复核：非注释 `npm view|gh release` 仅在 `workbench_release_verify` 函数体（5 处）；其它 lib 0 处；非注释 `curl|wget` 全域 0 处。
- 变异正控（QA 自行注入/还原，注入后 `git diff` 已还原为空）：
  - `status.sh` 注入 `npm view` ⇒ 用例 23 失败（命中「除常量块与 workbench_release_verify 外无 npm view / gh release」断言）；还原复绿。
  - `workbench_release_verify` 内注入 `curl` ⇒ 用例 23 失败（命中全局 `curl/wget` 与作用域内 `curl/wget` 两条断言）；还原复绿。
- 用例基线：`--case 23` rc=0 · 断言 109 通过 / 0 失败 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=0 · NOTE白名单=0）`。
- 全量重跑 1 次：`npm run test:t4:full` rc=0 · 84/84 PASS · FAIL=0 · SKIP=0 · DEGRADE=0 · NOTE=17（白名单 17/17）· 断言 4626 通过 / 0 失败 · `RESULT: PASS（SKIP=0 · DEGRADE=0 · NOTE=17 · NOTE白名单=17）` · 墙钟 876s。
- 其余门禁：`check` rc=0（roles=7 · files=128）· `check:agents` rc=0 · `user-view-check` rc=0（37 文件）· 文档站 build rc=0 / check:links rc=0（118 文件 / 303 属性）· `--case 95` rc=0（235 通过）· `--case 94` rc=0（316 通过）· `--case 06` rc=0（715 通过，NOTE=2）· `--case 62` rc=0（911 通过）。
- 结论：修复有效且未放宽红线，缺陷关闭。
